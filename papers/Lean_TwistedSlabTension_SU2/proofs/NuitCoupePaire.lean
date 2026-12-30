import NuitCoupeTanh
import NuitCoupePente
import Contrats

/-!
The response is given in terms of actual traces. The directional
form uses the shorter side as the transfer width.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sectors
open Filter TwistedSlab
open scoped Topology
set_option maxHeartbeats 620000

variable {S : Sectors} {g σ : ℝ} {M t L : ℕ}

def Accuracy (S : Sectors) (L : ℕ) (g σ : ℝ) : Prop :=
  (∀ M : ℕ, L ≤ M →
    |S.gap M - (M:ℝ)*σ| ≤ Real.exp (-g*(M:ℝ))/(3*(M:ℝ))) ∧
  (∀ M t : ℕ, L ≤ M → M ≤ t →
    |S.odds M t - (t:ℝ)*S.gap M| ≤ (1/2:ℝ)*Real.exp (-g*(t:ℝ))) ∧
  ∀ M t : ℕ, L ≤ min M t →
    let u : ℝ := ((min M t : ℕ):ℝ)
    let v : ℝ := ((max M t : ℕ):ℝ)
    2 * |S.R M t - Real.tanh (σ*(M:ℝ)*(t:ℝ)/2)| ≤ |S.odds M t - σ*(M:ℝ)*(t:ℝ)| ∧
    |S.odds M t - σ*(M:ℝ)*(t:ℝ)| ≤
      v / (3*u) * Real.exp (-g*u) + (1/2:ℝ)*Real.exp (-g*v)

lemma area_error (hL : 1 ≤ L) (hg : 0 ≤ g) (ht : HasTension S σ)
    (he : S.even.LightTail L g) (ho : S.odd.LightTail L g) (hM : L ≤ M) :
    |S.gap M - (M:ℝ)*σ| ≤ Real.exp (-g*(M:ℝ))/(3*(M:ℝ)) := by
  obtain ⟨f,hf,ltF⟩ := S.even.slope
  obtain ⟨b,hb,ltB⟩ := S.odd.slope
  have heq : σ = f-b := tendsto_nhds_unique ht (by
    simpa only [gap,sub_div] using ltF.sub ltB)
  have hm := hL.trans hM
  have u := he.slope_error hg ltF hM hm
  have v := ho.slope_error hg ltB hM hm
  rw [gap,heq,abs_le]
  constructor <;> linarith only [hf M hm,hb M hm,u,v]

lemma long_error (hL : 1 ≤ L)
    (he : S.even.LightTail L g) (ho : S.odd.LightTail L g) (hM : L ≤ M) (hT : M ≤ t) :
    |S.odds M t - (t:ℝ)*S.gap M| ≤ (1/2:ℝ)*Real.exp (-g*(t:ℝ)) := by
  have hm := hL.trans hM
  have ht := hm.trans hT
  obtain ⟨he₀,he₁⟩ := he.log_bounds hM hm ht (by omega)
  obtain ⟨ho₀,ho₁⟩ := ho.log_bounds hM hm ht (by omega)
  rw [odds,S.even.log_form hm ht,S.odd.log_form hm ht,gap,abs_le]
  constructor <;> linarith only [he₀,he₁,ho₀,ho₁]


lemma ordered_error (hL : 1 ≤ L) (hg : 0 ≤ g) (ht : HasTension S σ)
    (he : S.even.LightTail L g) (ho : S.odd.LightTail L g) (hM : L ≤ M) (hT : M ≤ t) :
    |S.odds M t - σ*(M:ℝ)*(t:ℝ)| ≤
      (t:ℝ)/(3*(M:ℝ))*Real.exp (-g*(M:ℝ)) + (1/2:ℝ)*Real.exp (-g*(t:ℝ)) := by
  have ha := mul_le_mul_of_nonneg_left (area_error hL hg ht he ho hM) (Nat.cast_nonneg (α:=ℝ) t)
  have hc := long_error hL he ho hM hT
  rw [← abs_of_nonneg (Nat.cast_nonneg (α:=ℝ) t),← abs_mul] at ha
  have ht' : |(t:ℝ)| = (t:ℝ) := abs_of_nonneg (by positivity)
  rw [ht'] at ha
  rw [show S.odds M t - σ*(M:ℝ)*(t:ℝ) =
    (t:ℝ)*(S.gap M - (M:ℝ)*σ) + (S.odds M t - (t:ℝ)*S.gap M) by ring]
  refine (abs_add_le _ _).trans ((add_le_add ha hc).trans_eq ?_)
  ring

theorem accuracy (hL : 1 ≤ L) (hg : 0 ≤ g) (ht : HasTension S σ)
    (he : S.even.LightTail L g) (ho : S.odd.LightTail L g) : S.Accuracy L g σ := by
  refine ⟨fun _ h => area_error hL hg ht he ho h,fun _ _ h h' => long_error hL he ho h h',?_⟩
  intro M t h
  have hm := hL.trans (h.trans (min_le_left _ _))
  have ht' := hL.trans (h.trans (min_le_right _ _))
  refine ⟨S.odds_response hm ht' _,?_⟩
  rcases le_total M t with hu|hu
  · rw [min_eq_left hu,max_eq_right hu]
    exact ordered_error hL hg ht he ho (h.trans (min_le_left ..)) hu
  · rw [min_eq_right hu,max_eq_left hu]
    rw [odds,S.even.sym _ _ hm ht',S.odd.sym _ _ hm ht',
      show σ*(M:ℝ)*(t:ℝ) = σ*(t:ℝ)*(M:ℝ) by ring]
    exact ordered_error hL hg ht he ho (h.trans (min_le_right ..)) hu

#print axioms accuracy
end Tension.Sectors
