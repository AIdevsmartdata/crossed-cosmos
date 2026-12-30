import NuitAireADeplie
import NuitAireAArc

/-! The two partition functions and the pair of transverse windings at
distance v. Their parity changes the sign on precisely v transitions. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 960000
set_option maxRecDepth 4096

variable {N M t v : ℕ} [NeZero N] [NeZero M] [NeZero t]

lemma weighted_const (β : ℝ) (r : Bool) (N M t : ℕ) [NeZero N] [NeZero M] [NeZero t] :
    weighted β N M t r (fun _ => 1) = boxZ β N r M t := by
  rw [weighted_eq,boxZ,dif_pos ⟨NeZero.pos N,NeZero.pos M,NeZero.pos t⟩]
  simp only [one_mul,Zt,law]

theorem even_cycle (β : ℝ) (N M t : ℕ) [NeZero N] [NeZero M] [NeZero t] :
    Yf β N M t = ∫ b, cycle β (fun _ => 1) b ∂vol N M t := by
  have he := physical β (fun _ : Fin t => 1) (fun _ => one_mul _)
    (fun _ : Field N M t => 1) (fun _ => 1) continuous_const
    (fun j hj b => by simp) (fun _ => rfl)
  simpa only [Yf,weighted_const,one_mul,mul_one] using he

theorem odd_cycle (β : ℝ) (N M t : ℕ) [NeZero N] [NeZero M] [NeZero t] :
    (boxZ β N false M t - boxZ β N true M t)/2 =
      ∫ b, cycle β (fun _ => -1) b ∂vol N M t := by
  have he := physical β (fun _ : Fin t => -1) (fun _ => by norm_num)
    (fun _ : Field N M t => 1) (fun _ => 1) continuous_const
    (fun j hj b => by norm_num) (fun _ => rfl)
  simpa only [weighted_const,neg_one_mul,mul_one,sub_eq_add_neg] using he

theorem width_cycle (β : ℝ) (N M t : ℕ) [NeZero N] [NeZero M] [NeZero t] :
    Yf β N M t = ∫ b, cycle β (fun _ => 1) b ∂vol N t M := by
  rw [← even_cycle,Yf,Yf,boxZ_symm β (NeZero.pos N) (NeZero.pos M)
    (NeZero.pos t) false,boxZ_symm β (NeZero.pos N) (NeZero.pos M) (NeZero.pos t) true]

def band (v : ℕ) (i : Fin t) : ℝ := if i.val < v then -1 else 1

def poles (a : Short N) (ht : v < t) (b : Pair N M t) :=
  pole a (b.1 ⟨0,by omega⟩) * pole a (b.1 ⟨v,ht⟩)

omit [NeZero N] [NeZero t] in
lemma poles_parity (a : Short N) (ht : v < t) :
    Parity (band v) (poles (M := M) a ht) := by
  intro j hj b
  have hk := fin_next j hj
  have h0 : (⟨0,by omega⟩ : Fin t) ≠ finRotate t j := by rw [Ne,Fin.ext_iff]; dsimp; omega
  by_cases h : j.val+1 = v
  · have h1 : (⟨v,ht⟩ : Fin t) = finRotate t j := by apply Fin.ext; dsimp; omega
    simp only [poles,toggle,if_neg h0,if_pos h1,pole_T,band,
      if_pos (by omega : j.val < v),if_neg (by omega : ¬ (finRotate t j).val < v)]
    ring
  · have h1 : (⟨v,ht⟩ : Fin t) ≠ finRotate t j := by rw [Ne,Fin.ext_iff]; dsimp; omega
    simp only [poles,toggle,if_neg h0,if_neg h1,band,
      show (j.val < v) ↔ ((finRotate t j).val < v) by omega]
    split <;> ring

omit [NeZero N] [NeZero M] in
lemma across_pack (a : Short N) (u j : ℕ) (h : j < t) (U : Field N M t) :
    arc a u ((pack U).1 ⟨j,h⟩) = across a u j U := by
  unfold arc across
  refine line_congr _ _ _ fun i _ => ?_
  simp only [pack,tranche,tick_val]
  rfl

theorem z_cycle (β : ℝ) (a : Short N) (hv : 0 < v) (ht : v < t) :
    z β a v M t * Yf β N M t =
    ∫ b, (∏ i : Fin t, if i.val < v then p β (-1) (b.1 i) (b.2 i) (b.1 (finRotate t i))
      else p β 1 (b.1 i) (b.2 i) (b.1 (finRotate t i))) *
      (pole a (b.1 ⟨0,by omega⟩) * pole a (b.1 ⟨v,ht⟩)) ∂vol N M t := by
  rw [z,div_mul_cancel₀ _ (Yf_pos β (NeZero.pos N) (NeZero.pos M) (hv.trans ht)).ne']
  have hc : Continuous (poles (M := M) a ht) :=
    ((continuous_pole (M := M) a).comp ((continuous_apply (⟨0,by omega⟩ : Fin t)).comp continuous_fst)).mul
      ((continuous_pole (M := M) a).comp ((continuous_apply (⟨v,ht⟩ : Fin t)).comp continuous_fst))
  have he := physical β (band v) (fun _ => by unfold band; split <;> norm_num)
    (loops (M := M) a v) (poles a ht) hc (poles_parity a ht)
    (fun U => by simp only [loops,poles,pole,across_pack])
  rw [show band v (⟨t-1,by omega⟩ : Fin t) = 1 from if_neg (by dsimp; omega),one_mul] at he
  rw [even,he]
  refine integral_congr_ae (Filter.Eventually.of_forall fun b => ?_)
  exact congrArg (· * poles a ht b) (Finset.prod_congr rfl fun i _ => by
    unfold band
    split <;> rfl)

#print axioms z_cycle
end Area.Wilson
