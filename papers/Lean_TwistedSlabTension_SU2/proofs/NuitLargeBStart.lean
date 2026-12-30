import NuitLargeB
import NuitLargeANorm
import NuitLargeC

/-! Transfer from a single ratio at time 9N to a band of even moments.
The normalization by the even radius cancels exactly between the three times. -/
set_option autoImplicit false
noncomputable section
namespace Tension.After

lemma crossing {S : Sectors} {N M t δ : ℕ} {β : ℝ} (hn : 1 ≤ N) (hm : 1 ≤ M)
    (hw : TwistedSlab.WilsonTraces N β S)
    (ht : Even t) (hd : Even δ) (h : δ + 2 ≤ t) :
    F S M t ^ 2 ≤ 4 * (F S M (t+δ) * Z S M (t-δ)) := by
  have hc := Area.Wilson.crossing β hn hm ht hd h
  rw [(hw M t hm (by omega)).2, (hw M (t+δ) hm (by omega)).2,
    (hw M (t-δ) hm (by omega)).1] at hc
  rw [F,F,Z,Sectors.Z,div_pow,div_mul_div_comm,← pow_mul,← pow_add,
    show t+δ+(t-δ) = t*2 by omega,← mul_div_assoc]
  exact div_le_div_of_nonneg_right hc (pow_pos (S.even.top_pos _ hm) _).le

theorem start (p : ℕ) (hp : 9 ≤ p) (ε : ℝ) (hε : 0 < ε) :
    ∃ η : ℝ, 0 < η ∧ ∀ {S : Sectors} {N : ℕ} {σ β : ℝ},
      1 ≤ N → Even N → TwistedSlab.WilsonTraces N β S → S.Doublet N σ →
      S.R (p*N) (9*N) ≤ η → ∀ t : ℕ, Even t → 6*N ≤ t → t ≤ 9*N →
      |F S (p*N) t| ≤ ε := by
  let U := 2 * (2:ℝ)^p
  have hU : 0 < U := by unfold U; positivity
  let η := ε^2 / (4 * (U*U))
  have hη : 0 < η := by unfold η; positivity
  refine ⟨η,hη,?_⟩
  intro S N σ β hn he hw hd hr t ht hlo hhi
  have hm : 1 ≤ p*N := Nat.mul_pos (by omega) hn
  let δ := 9*N-t
  have hδ : Even δ := by
    obtain ⟨k,hk⟩ := he
    obtain ⟨l,hl⟩ := ht
    exact ⟨9*k-l,by unfold δ; omega⟩
  have heq : t+δ = 9*N := by unfold δ; omega
  have h5 : 3*N ≤ t-δ := by unfold δ; omega
  have hc := crossing hn hm hw ht hδ (by unfold δ; omega)
  rw [heq] at hc
  have hz : Z S (p*N) (9*N) ≤ U := hd.uniform_Z hn hp (by omega)
  have hz' : Z S (p*N) (t-δ) ≤ U := hd.uniform_Z hn hp h5
  have hf : F S (p*N) (9*N) ≤ η * U := by
    rw [F_eq S hm (by omega)]
    exact mul_le_mul hr hz (zero_le_one.trans (one_le_Z S hm (by omega))) hη.le
  have hs : F S (p*N) t ^ 2 ≤ ε^2 := by
    calc
      _ ≤ 4 * (F S (p*N) (9*N) * Z S (p*N) (t-δ)) := hc
      _ ≤ 4 * (η * U * U) :=
        mul_le_mul_of_nonneg_left (mul_le_mul hf hz'
          (zero_le_one.trans (one_le_Z S hm (by omega))) (mul_pos hη hU).le) (by norm_num)
      _ = η * (4 * (U*U)) := by ring
      _ = ε^2 := div_mul_cancel₀ _ (by positivity)
  rw [abs_of_nonneg (F_nonneg S hm (by omega))]
  nlinarith only [hs,hε]

#print axioms crossing
#print axioms start
end Tension.After
