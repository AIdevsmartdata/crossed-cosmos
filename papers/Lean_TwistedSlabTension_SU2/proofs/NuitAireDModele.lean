import NuitAireBReflet
import NuitAireBCompare
import NuitAireDCadre

set_option autoImplicit false
noncomputable section
namespace Area
set_option maxHeartbeats 650000

structure RectangleKernels (S : Tension.Sectors) (w : Readout) (z : ℕ → ℕ → ℕ → ℝ) : Prop where
  width : ∀ v t, 0 < v → v < t →
    Model (fun M => S.even.Y M t)
      (fun u M => w u v M t * S.even.Y M t)
      (fun M => 4 * z v M t * S.even.Y M t)
  height : ∀ M, 0 < M →
    Model (S.even.Y M) (fun v t => z v M t * S.even.Y M t) (S.odd.Y M)
  bd : ∀ u v M t, 0 < u → 0 < v → u < M → v < t → |w u v M t| ≤ 1
  swap : ∀ u v M t, 0 < u → 0 < v → u < M → v < t → w u v M t = w v u t M

variable {S : Tension.Sectors} {w : Readout} {z : ℕ → ℕ → ℕ → ℝ}
    (h : RectangleKernels S w z)

private lemma divide_Y {a b y : ℝ} (hy : 0 < y)
    (hu : (a*y)^2 ≤ b*y*y) : a^2 ≤ b := by
  rw [mul_pow,mul_assoc,← sq] at hu
  exact le_of_mul_le_mul_right hu (sq_pos_of_pos hy)

include h in
theorem RectangleKernels.mirrors : Mirrors S w := by
  refine ⟨z,?_,?_,?_,?_⟩
  · intro u v M t hu hv ht hM he
    exact divide_Y (S.even.Y_pos (by omega) (by omega)) ((h.width _ _ hv ht).double hu hM he)
  · intro u v M t hu hv ht hM
    exact divide_Y (S.even.Y_pos (by omega) (by omega)) ((h.width _ _ hv ht).last hu hM)
  · intro v M t hv hm ht he
    exact divide_Y (S.even.Y_pos hm (by omega)) ((h.height M hm).double hv ht he)
  intro v M t hv hm ht
  have hp := S.even.Y_pos hm (by omega : 1 ≤ t)
  apply divide_Y hp
  rw [div_mul_cancel₀ _ hp.ne']
  exact (h.height M hm).last hv ht

include h in
theorem RectangleKernels.exchange : Exchange w :=
  fun u v M t hu hv hm ht => h.swap u v M t hu hv (by omega) (by omega)

include h in
theorem RectangleKernels.compare : Compare S.even w := by
  intro u v M s t t' hu hv hm hs ht ht'
  have hm' : 1 ≤ M := by omega
  have hn : u < M := by omega
  have hy (n : ℕ) (h1 : 0 < n) :
      S.even.Y n M = S.even.top M ^ n * (1 + S.even.r M n) :=
    (S.even.sym _ _ h1 hm').trans (S.even.form M n hm' h1)
  have hw (a n : ℕ) (ha : 0 < a) (hn' : a < n) :
      |w a u n M * S.even.Y n M| ≤ S.even.Y n M := by
    have hp := S.even.Y_pos (ha.trans hn') hm'
    rw [abs_mul,abs_of_pos hp]
    exact mul_le_of_le_one_left hp.le (h.bd _ _ _ _ ha hu hn' hn)
  have hh := (h.width u M hu hn).compare hv hs ht ht' (S.even.top_pos _ hm')
    (fun n h => S.even.r_nonneg hm' h) hy hw
  have hp := S.even.Y_pos (by omega : 1 ≤ t) hm'
  have hp' := S.even.Y_pos (by omega : 1 ≤ t') hm'
  rw [mul_div_cancel_right₀ _ hp.ne',mul_div_cancel_right₀ _ hp'.ne'] at hh
  rw [h.swap u v M t hu hv hn (by omega),h.swap u v M t' hu hv hn (by omega)]
  exact hh

#print axioms RectangleKernels.compare
#print axioms RectangleKernels.mirrors
end Area
