import NuitAireDCadre

set_option autoImplicit false
noncomputable section
namespace Area
open Filter
open scoped Topology
set_option maxHeartbeats 480000
variable {T : Tension.Sector} {w : Readout} {L M u v t t' k : ℕ} {g : ℝ}

def decay (g : ℝ) := Real.exp (-g/4)

lemma decay_pos (g : ℝ) : 0 < decay g := Real.exp_pos _
lemma decay_lt (hg : 0 < g) : decay g < 1 := Real.exp_lt_one_iff.mpr (by linarith)

lemma r_small (ht : T.LightTail L g) (hg : 0 < g) (hm : L ≤ M)
    (hk : M ≤ k) (hx : k ≤ 2*t) : T.r M t ≤ 1/2 * (decay g ^ k)^2 := by
  apply (ht M hm t (by omega)).trans
  apply mul_le_mul_of_nonneg_left _ (by norm_num)
  rw [decay, ← Real.exp_nat_mul, ← Real.exp_nat_mul]
  apply Real.exp_le_exp.mpr
  have hp : (k:ℝ) ≤ 2*(t:ℝ) := by exact_mod_cast hx
  push_cast
  linarith only [mul_le_mul_of_nonneg_left hp hg.le]

lemma Compare.bound (h : Compare T w) (ht : T.LightTail L g) (hg : 0 < g)
    (hu : 0 < u) (hv : 0 < v) (hm : L ≤ M)
    (h1 : 2*u < M) (h2 : 4*v + 12 ≤ M)
    (hk : M ≤ k) (hx : k ≤ 2*t) (hy : k ≤ 2*t') :
    |w u v M t - w u v M t'| ≤ 3 * decay g ^ k := by
  let s := M / 4
  have h3 : 4*s ≤ M := Nat.mul_div_le M 4
  have h4 : M < 4*s + 4 := by unfold s; omega
  have a := r_small ht hg hm hk hx
  have b := r_small ht hg hm hk hy
  have c := r_small ht hg hm hk (by omega : k ≤ 2*(2*(t-s)))
  have d := r_small ht hg hm hk (by omega : k ≤ 2*(2*(t'-s)))
  have hr := ht M hm (2*s) (by omega)
  have he : Real.exp (-g * ((2*s:ℕ):ℝ)) ≤ 1 :=
    Real.exp_le_one_iff.mpr (mul_nonpos_of_nonpos_of_nonneg (by linarith) (by positivity))
  let x := decay g ^ k
  have hxp : 0 ≤ x := pow_nonneg (decay_pos g).le _
  have hx1 : x ≤ 1 := pow_le_one₀ (decay_pos g).le (decay_lt hg).le
  have hs : Real.sqrt ((1 + T.r M (2*s)) * (T.r M (2*(t-s)) + T.r M (2*(t'-s)))) ≤ 2*x := by
    apply Real.sqrt_le_iff.mpr
    refine ⟨by positivity,?_⟩
    have hr' : 1 + T.r M (2*s) ≤ 2 := by linarith
    have he' : 0 ≤ 1 + T.r M (2*s) := by
      have := T.r_nonneg (by omega : 1 ≤ M) (by omega : 1 ≤ 2*s)
      linarith
    have hx' : T.r M (2*(t-s)) + T.r M (2*(t'-s)) ≤ x^2 := by
      unfold x
      linarith only [c,d]
    exact (mul_le_mul_of_nonneg_left hx' he').trans
      ((mul_le_mul_of_nonneg_right hr' (sq_nonneg _)).trans (by nlinarith [sq_nonneg x]))
  refine (h u v M s t t' hu hv h1 (by omega) (by omega) (by omega)).trans ?_
  have hxx : (decay g ^ k)^2 ≤ decay g ^ k := by
    simpa only [x,sq,mul_one] using mul_le_mul_of_nonneg_left hx1 hxp
  unfold x at hs
  linarith only [a,b,hs,hxx]

#print axioms Compare.bound
end Area
