import NuitBandeLois

/-! Regularity of finite path weights and their marked products. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U] {r s : ℕ}

lemma good_wt {a : X → U → X → ℝ}
    (hm : Measurable (fun z : X × U × X => a z.1 z.2.1 z.2.2))
    (hb : ∃ c : ℝ, ∀ x u y, |a x u y| ≤ c) (n : ℕ) : Good (wt a : Read X U n) := by
  refine ⟨?_,?_⟩
  · change Measurable (fun p : (Fin (n+1) → X) × (Fin n → U) =>
      ∏ i : Fin n, a (p.1 i.castSucc) (p.2 i) (p.1 i.succ))
    exact Finset.measurable_prod _ fun i _ =>
      hm.comp (f := fun p : (Fin (n+1) → X) × (Fin n → U) =>
        (p.1 i.castSucc,p.2 i,p.1 i.succ)) (by fun_prop)
  · obtain ⟨c,hc⟩ := hb
    refine ⟨∏ _i : Fin n, c, fun x u => ?_⟩
    rw [wt,Finset.abs_prod]
    exact Finset.prod_le_prod (fun _ _ => abs_nonneg _) (fun _ _ => hc _ _ _)

lemma Good.mul {F G : Read X U r} (hF : Good F) (hG : Good G) : Good (F * G) := by
  obtain ⟨hf,c,hc⟩ := hF
  obtain ⟨hg,d,hd⟩ := hG
  refine ⟨hf.mul hg, c*d, fun x u => ?_⟩
  simp only [Pi.mul_apply, abs_mul]
  exact mul_le_mul (hc _ _) (hd _ _) (abs_nonneg _) ((abs_nonneg _).trans (hc x u))

lemma Good.cat {F : Read X U r} {G : Read X U s} (hF : Good F) (hG : Good G) :
    Good (cat F G) := by
  obtain ⟨hf,c,hc⟩ := hF
  obtain ⟨hg,d,hd⟩ := hG
  let A := (Fin (r+s+1) → X) × (Fin (r+s) → U)
  let p := fun z : A => ((fun i : Fin (r+1) => z.1 ⟨i.val,by omega⟩),
    (fun i : Fin r => z.2 ⟨i.val,by omega⟩))
  let q := fun z : A => ((fun i : Fin (s+1) => z.1 ⟨r+i.val,by omega⟩),
    (fun i : Fin s => z.2 ⟨r+i.val,by omega⟩))
  have hp : Measurable p := by unfold p A; fun_prop
  have hq : Measurable q := by unfold q A; fun_prop
  refine ⟨(hf.comp hp).mul (hg.comp hq),c*d,fun x u => ?_⟩
  rw [Path.cat, abs_mul]
  exact mul_le_mul (hc _ _) (hd _ _) (abs_nonneg _)
    ((abs_nonneg _).trans (hc (p (x,u)).1 (p (x,u)).2))

lemma Good.back [Inv U] {F : Read X U r} (hF : Good F)
    (hi : Measurable (fun u : U => u⁻¹)) : Good (back F) := by
  obtain ⟨hf,c,hc⟩ := hF
  refine ⟨hf.comp (f := fun p : (Fin (r+1) → X) × (Fin r → U) =>
    ((fun i : Fin (r+1) => p.1 i.rev),(fun i : Fin r => (p.2 i.rev)⁻¹))) ?_, c,fun x u => hc _ _⟩
  exact (measurable_pi_lambda _ fun i : Fin (r+1) =>
    (measurable_pi_apply i.rev).comp measurable_fst).prodMk
    (measurable_pi_lambda _ fun i : Fin r => hi.comp ((measurable_pi_apply i.rev).comp measurable_snd))

#print axioms Good.cat
#print axioms Good.back
end Tension.Strip.Path
