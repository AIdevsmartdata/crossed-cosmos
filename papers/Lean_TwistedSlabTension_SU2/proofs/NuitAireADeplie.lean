import NuitAireATranches
import NuitAireAMoyenne

/-! The two physical densities give the last projected transition.
This identifies arbitrary continuous insertions of prescribed parity
with their projected cycle integral. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 960000
set_option maxRecDepth 4096

variable {N M t : ℕ} [NeZero N] [NeZero M] [NeZero t]

lemma terminal (β : ℝ) (s : Fin t → ℝ) (F : Pair N M t → ℝ)
    (b : Pair N M t) :
    mixed β s (t-1) F b =
      (F b * bare β false b + s ⟨t-1,by have := NeZero.pos t; omega⟩ *
        (F b * bare β true b)) / 2 := by
  let k : Fin t := ⟨t-1,by have := NeZero.pos t; omega⟩
  let raw (r : Bool) (i : Fin t) :=
    step β (b.1 i) (b.2 i) (seam r i (b.1 (finRotate t i)))
  have he (r : Bool) : bare β r b =
      raw r k * ∏ i ∈ Finset.univ.erase k, edge β s (t-1) b i := by
    change (∏ i, raw r i) = _
    rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ k)]
    refine congrArg (_ * ·) (Finset.prod_congr rfl fun i hi => ?_)
    have hi' := (Finset.mem_erase.mp hi).1
    have hk : i.val ≠ t-1 := fun h => hi' (Fin.ext h)
    simp only [raw,seam,hk,false_and,if_false,edge,if_neg (by omega : ¬ t-1 ≤ i.val)]
  rw [mixed,he,he,← Finset.mul_prod_erase Finset.univ (edge β s (t-1) b)
    (Finset.mem_univ k)]
  have hk : edge β s (t-1) b k = (raw false k + s k * raw true k)/2 := by
    simp only [edge,show k.val = t-1 from rfl,le_refl,if_true,p,raw,seam,
      Bool.false_eq_true,and_false,if_false,and_self]
  rw [hk]
  change _ = (_ + s k * _) / 2
  ring

lemma weighted_eq (β : ℝ) (r : Bool) (f : Field N M t → ℝ) :
    weighted β N M t r f =
      ∫ U, f U * dens (wt β) negOne (flux r) U ∂law N M t := by
  rw [weighted,dif_pos ⟨NeZero.pos N,NeZero.pos M,NeZero.pos t⟩]
  rfl

lemma physical (β : ℝ) (s : Fin t → ℝ) (hs : ∀ i, s i * s i = 1)
    (f : Field N M t → ℝ) (F : Pair N M t → ℝ) (hF : Continuous F)
    (hp : Parity s F) (hf : ∀ U, F (pack U) = f U) :
    (weighted β N M t false f + s ⟨t-1,by have := NeZero.pos t; omega⟩ *
      weighted β N M t true f) / 2 = ∫ b, cycle β s b * F b ∂vol N M t := by
  have hc : Continuous (pack (N := N) (M := M) (t := t)) :=
    (continuous_pi fun i => continuous_pi fun l => continuous_apply _).prodMk
      (continuous_pi fun i => continuous_pi fun l => continuous_apply _)
  have hc' : Continuous f := (show f = F ∘ pack from (funext hf).symm) ▸ hF.comp hc
  have hi (r : Bool) : Integrable
      (fun U : Field N M t => f U * dens (wt β) negOne (flux r) U) (law N M t) :=
    (hc'.mul (dens_continue (wt_poids β).cont negOne (flux r))).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  rw [weighted_eq,weighted_eq,← integral_const_mul,← integral_add (hi false)
    ((hi true).const_mul _),← integral_div,
    ← project β hs hF hp (NeZero.pos t)]
  have hm := pack_preserves (N := N) (M := M) (t := t)
  have hi' := mixed_int β s (t-1) hF
  rw [← hm.map_eq] at hi' ⊢
  rw [integral_map hm.measurable.aemeasurable hi'.aestronglyMeasurable]
  refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
  dsimp only
  rw [terminal,hf,dens_pack,dens_pack]

#print axioms physical
end Area.Wilson
