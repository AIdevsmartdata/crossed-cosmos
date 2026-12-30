import NuitWilsonUnite
import NuitGazGramProjection

/-! Spectral realization on the two parity sectors of the Wilson measure
for all positive side lengths, including the first time step. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns
open TwistedSlab

theorem wilson_traces {β : ℝ} (hb : 0 < β) {N : ℕ} (hN : 0 < N) :
    ∃ S, WilsonTraces N β S := by
  apply sectors_of_gram hb hN
  intro M _ hL
  exact ⟨noyau_partie_nnKernel hb.le wall ![true,false,false] 1 (by norm_num),
    noyau_partie_nnKernel hb.le wall ![true,false,false] (-1) (by norm_num)⟩

theorem twist_all {β : ℝ} (hb : 0 < β) {N M t : ℕ} (hN : 0 < N)
    (hM : 0 < M) (ht : 0 < t) :
    boxZ β N true M t < boxZ β N false M t := by
  obtain ⟨S,hS⟩ := wilson_traces hb hN
  have ht' := S.odd.tail M t hM ht
  have h0 := ht'.nonneg fun i => pow_nonneg (S.odd.bounded M i hM).1 t
  have h1 := S.odd.top_pos M hM
  have h2 : 0 < S.odd.Y M t := by rw [S.odd.form M t hM ht]; positivity
  rw [(hS M t hM ht).1,(hS M t hM ht).2]
  linarith

#print axioms wilson_traces
#print axioms twist_all
end YM.Copies.TwoSigns
