import Etirement
import Seuil

/-! Working in the length convention of OneBox4 (one unit is two links).
We subtract only one leading eigenvalue, allowing arbitrary degeneracies. -/

noncomputable section
namespace YM.TroisCylindres
open OneBox OneBox4
set_option autoImplicit false
set_option maxHeartbeats 650000


def twoU (P : Partition) (n : ℕ) :=
  Real.log (P (2*n) n n n) +
  (Real.log (P (2*n) (2*n) (2*n) (2*n)) -
   Real.log (P (4*n) (2*n) (2*n) (2*n))) / 8

def delta (P : Partition) (n : ℕ) :=
  (n:ℝ)^4 * (p0 P n - p0 P (2*n))

theorem splitU (P : Partition) {n : ℕ} (hn : 2 ≤ n) :
    twoU P n = 2 * delta P n + logZNorm P n (2*n) +
        (logZNorm P (2*n) (2*n) - logZNorm P (2*n) (4*n)) / 8 := by
  have hn' : (n:ℝ) ≠ 0 := by exact_mod_cast (show n ≠ 0 by omega)
  unfold twoU delta logZNorm p0
  push_cast
  field_simp
  <;> ring

/-- All the weights, including one distinguished unit weight. -/
theorem normTrace {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n : ℕ} (hn : 2 ≤ n) :
    ∃ (J : Type) (w : J → ℝ) (i : J), w i = 1 ∧ (∀ j, 0 ≤ w j) ∧
        (∀ j, w j ≤ 1) ∧ ∀ k : ℕ, 2 ≤ k →
        HasSum (fun j => w j ^ k) (Real.exp (logZNorm P n k)) := by
  obtain ⟨J,z,h0,hs,hz⟩ := h.power n n n
  have hne : ∃ j, 0 < z j := by
    by_contra! hbad
    have e : ∀ j, z j = 0 := fun j => le_antisymm (hbad j) (h0 j)
    have hpos := hp 2 n n n (by decide) hn hn hn
    have he := hz 2 (by decide)
    change P 2 n n n = _ at he
    simp [e] at he
    exact hpos.ne' he
  obtain ⟨i,hi,hmax⟩ := OneBox.exists_largest h0 (by decide : 1 ≤ 2) hs hne
  have hl := topLog_of_spectrum (f := fun k => P k n n n) h0 hs hz i hi hmax
  refine ⟨J, fun j => z j / z i, i, div_self hi.ne',
    fun j => div_nonneg (h0 j) hi.le, fun j => (div_le_one hi).mpr (hmax j), ?_⟩
  intro k hk
  have he : Real.exp (logZNorm P n k) = (∑' j, z j ^ k) / z i ^ k := by
    rw [logZNorm, hl, Real.exp_sub, Real.exp_nat_mul, Real.exp_log hi,
        Real.exp_log (hp k n n n hk hn hn hn)]
    exact congrArg (fun x => x / z i ^ k) (hz k hk)
  rw [he]
  simpa only [div_eq_mul_inv, mul_pow, inv_pow] using
    (OneBox.summable_powers h0 (by decide : 1 ≤ 2) hs hk).hasSum.mul_right ((z i ^ k)⁻¹)

theorem normBounds {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n p q : ℕ} (hn : 2 ≤ n) (hp' : 2 ≤ p) (hpq : p ≤ q) :
    0 ≤ logZNorm P n q ∧ logZNorm P n q ≤ logZNorm P n p := by
  obtain ⟨J,w,i,hi,h0,h1,hw⟩ := normTrace h hp hn
  have hq := hw q (hp'.trans hpq)
  constructor
  · rw [← Real.exp_le_exp, Real.exp_zero, ← hq.tsum_eq]
    simpa only [hi, one_pow] using
      hq.summable.le_tsum i (fun j _ => pow_nonneg (h0 j) q)
  · rw [← Real.exp_le_exp]
    exact hasSum_le (fun j => pow_le_pow_of_le_one (h0 j) (h1 j) hpq) hq (hw p hp')

theorem tailMass {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n t : ℕ} (hn : 2 ≤ n) (ht : 2 ≤ t) :
    ∃ (J : Type) (w : J → ℝ), (∀ j, 0 ≤ w j) ∧
      HasSum w (Real.exp (logZNorm P n (2*t)) - 1) ∧
      HasSum (fun j => w j ^ 3) (Real.exp (logZNorm P n (6*t)) - 1) := by
  classical
  obtain ⟨J,z,i,hi,h0,_,hz⟩ := normTrace h hp hn
  let e (j : J) : ℝ := if j = i then 1 else 0
  have hs : HasSum e 1 := by
    have he : HasSum e (e i) := hasSum_single i fun j hj => by simp [e,hj]
    simpa only [show e i = 1 by simp [e]] using he
  let w (j : J) := z j ^ (2*t) - e j
  refine ⟨J, w, ?_, (hz (2*t) (by omega)).sub hs, ?_⟩
  · intro j
    by_cases hj : j = i
    · simp [w,e,hj,hi]
    · simpa only [w,e,if_neg hj,sub_zero] using pow_nonneg (h0 j) (2*t)
  · have eq : (fun j => w j ^ 3) = (fun j => z j ^ (6*t) - e j) := by
      funext j
      by_cases hj : j = i
      · simp [w,e,hj,hi]
      · simp only [w,e,if_neg hj,sub_zero,← pow_mul,show 2*t*3 = 6*t by omega]
    rw [eq]
    exact (hz (6*t) (by omega)).sub hs

theorem short_to_wide {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n : ℕ} (hn : 2 ≤ n) (hu : twoU P n ≤ Real.log (11/10))
    (hd : delta P n ≤ 0.0000001)
    (hext : logZNorm P (8*n) (6*n) - logZNorm P n (6*n) ≤ 16464 * delta P n) :
    P (6*n) (8*n) (8*n) (8*n) ^ 4 ≤ 1.01402 * P (8*n) (8*n) (8*n) (8*n) ^ 3 := by
  have hp0 := hp n n n n hn hn hn hn
  have hd0 : 0 ≤ delta P n := mul_nonneg (by positivity)
    (sub_nonneg.mpr (p0_antitone h hn hp0 (by omega : n ≤ 2*n)))
  have hb := (normBounds h hp (by omega : 2 ≤ 2*n) (by omega : 2 ≤ 2*n)
    (by omega : 2*n ≤ 4*n)).2
  have hy := (normBounds h hp (by omega : 2 ≤ 8*n) (by omega : 2 ≤ 8*n)
    (le_refl (8*n))).1
  obtain ⟨J,w,hw,h₂,h₆⟩ := tailMass h hp hn hn
  apply wide_of_log (hp (6*n) (8*n) (8*n) (8*n) (by omega) (by omega) (by omega) (by omega))
    (hp (8*n) (8*n) (8*n) (8*n) (by omega) (by omega) (by omega) (by omega))
  refine (seuil (u := twoU P n / 2)
    (ratio := Real.exp (logZNorm P (2*n) (2*n) - logZNorm P (2*n) (4*n)))
    (y₆ := Real.exp (logZNorm P (8*n) (6*n))) (y₈ := Real.exp (logZNorm P (8*n) (8*n)))
    hw h₂ h₆ (Real.one_le_exp_iff.mpr (sub_nonneg.mpr hb)) hd0 ?_ ?_
    (Real.one_le_exp_iff.mpr hy) ?_ (by linarith only [hu]) hd).1
  · rw [Real.log_exp, Real.log_exp]
    linarith only [splitU P hn]
  · simpa only [Real.log_exp] using hext
  · rw [Real.log_exp, Real.log_exp]
    unfold logZNorm
    push_cast
    ring

#print axioms short_to_wide
end YM.TroisCylindres

