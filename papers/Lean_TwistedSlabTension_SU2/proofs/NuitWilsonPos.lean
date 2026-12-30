import NuitWilsonUn
import NuitWilsonCycle

/-! The Wilson odd sector is nonzero on every even rectangle for every
β > 0. First use a winding link of length one. Swap axes only once. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns
open MeasureTheory ChaineHaar PlanLean2 Matrix
open scoped BigOperators Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 600000

lemma odd_one_two {β : ℝ} (hb : 0 < β) {N : ℕ} (hN : 0 < N) :
    0 < oddY β N 1 2 := by
  haveI : ∀ i, NeZero (layout N 1 i) := by
    intro i; constructor; fin_cases i <;> simp [layout] <;> omega
  haveI : (haarP S.El).IsOpenPosMeasure := by unfold haarP; infer_instance
  rw [odd_cycle β hN (by decide : 0 < 1) (by decide : 1 ≤ 2)]
  apply cyc_pos_sq _ (kernel_cont β) (kernel_sym β) (1 : Lien (layout N 1) → S.El)
  have hc := kernel_strict (L := layout N 1) hb rfl wall
  have hs := noyau_sym (L := layout N 1) (wt_poids β) negOne wall
    (torsion negOne ![true,false,false] 1) 1
  unfold signedKernel Haar3.Aire.Flux.partie
  rw [hs]
  exact ne_of_gt (by rw [neg_one_mul, ← sub_eq_add_neg]; exact half_pos (sub_pos.mpr hc))

theorem odd_all_even {β : ℝ} (hb : 0 < β) {N M t : ℕ} (hN : 0 < N)
    (hM : 0 < M) (ht : 0 < t) : 0 < oddY β N (2*M) (2*t) := by
  apply (odd_all_even_iff β hN).mpr _ M t hM ht
  apply odd_two_of_one β hN (by decide)
  rw [odd_symm β hN (by decide) (by decide)]
  exact odd_one_two hb hN

theorem strict_twist {β : ℝ} (hb : 0 < β) {N M t : ℕ} (hN : 0 < N)
    (hM : 0 < M) (ht : 0 < t) :
    boxZ β N true (2*M) (2*t) < boxZ β N false (2*M) (2*t) := by
  have h := odd_all_even hb hN hM ht
  rw [odd_eq] at h
  linarith

#print axioms odd_all_even
#print axioms strict_twist
end YM.Copies.TwoSigns
