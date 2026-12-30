import NuitLargeBWilson

/-! Interpolation of the actual twisted Wilson partition function. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open YM.Copies
set_option maxHeartbeats 650000

theorem crossing (β : ℝ) {N M t δ : ℕ} (hn : 0 < N) (hm : 0 < M)
    (ht : Even t) (hd : Even δ) (h : δ + 2 ≤ t) :
    boxZ β N true M t ^ 2 ≤
      4 * (boxZ β N true M (t+δ) * boxZ β N false M (t-δ)) := by
  letI : NeZero N := ⟨hn.ne'⟩
  letI : NeZero M := ⟨hm.ne'⟩
  obtain ⟨k,hk⟩ := ht
  obtain ⟨d,hδ⟩ := hd
  let n := k-d
  have hh : 0 < n := by unfold n; omega
  rw [(both_traces β N M (show 0 < t by omega)).2,
    (both_traces β N M (show 0 < t+δ by omega)).2,
    (both_traces β N M (show 0 < t-δ by omega)).1,
    show t+δ = 2*(n+d+d) by unfold n; omega,
    show t-δ = 2*n by unfold n; omega,
    show t = 2*(n+d) by unfold n; omega]
  exact Overlap.advance (μ N M) (plain_cont β) (plain_sym β) (plain_nn β)
    continuous_T T_measure hh

#print axioms crossing
end Area.Wilson
