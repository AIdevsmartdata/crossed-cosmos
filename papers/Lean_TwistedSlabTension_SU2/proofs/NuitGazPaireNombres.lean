import NuitHistoireTest

/-! Four measured sector probabilities suffice for both cubic tests.
A slack of 0.00003 in the even estimate absorbs the difference of the
two parity projections on the large square. -/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open YM.Copies
set_option maxHeartbeats 920000

def BothSeeds (S : Tension.Sectors) (N : ℕ) : Prop :=
  S.even.Y (9*N) (3*N) ^ 3 ≤ (1.00828:ℝ) * S.even.Y (9*N) (9*N) ∧
  S.odd.Y (9*N) (3*N) ^ 3 ≤ (1.00828:ℝ) * S.odd.Y (9*N) (9*N) ∧
  S.even.Y (9*N) (9*N) ≤ (1+1/10^13:ℝ) * S.odd.Y (9*N) (9*N)

lemma both_of_four {β κ w δ P₁ P₂ P₃ P₄ : ℝ} {S : Tension.Sectors} {N : ℕ}
    (hn : 1 ≤ N) (tr : WilsonTraces N β S) (hκ : 0 < κ) (hw : 0 < w)
    (hδ : δ ≤ 1/10^15 * w)
    (e1 : P₁ = κ * boxZ β N false (9*N) (9*N))
    (e2 : P₂ = κ * boxZ β N false (9*N) (3*N) ^ 3)
    (e3 : P₃ = κ * boxZ β N true (9*N) (3*N) ^ 3)
    (e4 : P₄ = κ * boxZ β N true (9*N) (9*N))
    (h1 : w - δ ≤ P₁) (h2 : P₂ ≤ 4.0328 * w + δ)
    (h3 : P₃ ≤ 1/10^15 * w + δ) (h4 : P₄ ≤ 1/10^15 * w + δ) :
    BothSeeds S N := by
  have hn3 : 1 ≤ 3*N := by omega
  have hn9 : 1 ≤ 9*N := by omega
  have hZ := boxZ_pos β hn hn9 hn9 false
  have ht := boxZ_pos β hn hn9 hn9 true
  have ha := boxZ_pos β hn hn9 hn3 false
  have hb := boxZ_pos β hn hn9 hn3 true
  have hsum := test_number (x := 0.00275) hκ hw (by norm_num : (0:ℝ) ≤ 4.0328)
    (by norm_num) hZ ha.le hb.le hδ e1 e2 e3 h1 h2 h3 (by norm_num)
  have hc : boxZ β N true (9*N) (9*N) ≤ 3/10^15 * boxZ β N false (9*N) (9*N) := by
    apply le_of_mul_le_mul_left _ hκ
    rw [mul_left_comm κ, ← e1, ← e4]
    linarith only [hδ,hw,h1,h4]
  have he : boxZ β N false (9*N) (3*N) + boxZ β N true (9*N) (3*N) =
      2 * S.even.Y (9*N) (3*N) := by
    rw [(tr _ _ hn9 hn3).1,(tr _ _ hn9 hn3).2]
    ring
  rw [he,mul_pow] at hsum
  have ho : S.odd.Y (9*N) (3*N) ^ 3 ≤ S.even.Y (9*N) (3*N) ^ 3 :=
    pow_le_pow_left₀ (S.odd.Y_pos hn9 hn3).le (S.lt _ _ hn9 hn3).le _
  rw [(tr _ _ hn9 hn9).1] at hsum hc hZ
  rw [(tr _ _ hn9 hn9).2] at hc ht
  refine ⟨?_,?_,?_⟩ <;> linarith only [hsum,ho,hc,hZ,ht]

#print axioms both_of_four
end TwistedSlab
