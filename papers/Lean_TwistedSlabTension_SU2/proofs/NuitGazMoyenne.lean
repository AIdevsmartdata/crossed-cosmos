import NuitGazPeriode

/-!
One periodization by a hat function. The coefficient difference
on an edge costs the period discrepancy divided by the period.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.FrameGrid
set_option maxHeartbeats 600000
variable {M : Type} [NormedAddCommGroup M] [NormedSpace ℝ M]
  {v R : Pt} {i j : Dir} {δ C E : ℝ} {A : Action M} {f : Pt → M} {N : ℕ}

def mix (t : ℝ) (x y : M) := t • x + (1-t) • y

lemma mix_dist {t : ℝ} (ht : 0 ≤ t) (hu : t ≤ 1) {x y x' y' : M}
    (hx : dist x x' ≤ C) (hy : dist y y' ≤ C) :
    dist (mix t x y) (mix t x' y') ≤ C := by
  rw [dist_eq_norm,mix,mix,add_sub_add_comm,← smul_sub,← smul_sub]
  rw [dist_eq_norm] at hx hy
  refine (norm_add_le _ _).trans ?_
  rw [norm_smul,norm_smul,Real.norm_eq_abs,abs_of_nonneg ht,Real.norm_eq_abs,
    abs_of_nonneg (sub_nonneg.mpr hu)]
  nlinarith only [mul_le_mul_of_nonneg_left hx ht,mul_le_mul_of_nonneg_left hy
    (sub_nonneg.mpr hu)]

lemma mix_move (t s : ℝ) (x y : M) :
    dist (mix t x y) (mix s x y) = |t-s| * dist x y := by
  have he : mix t x y - mix s x y = (t-s) • (x-y) := by
    unfold mix
    rw [add_sub_add_comm,← sub_smul,← sub_smul,show 1-t-(1-s) = -(t-s) by ring,neg_smul,smul_sub]
    abel
  rw [dist_eq_norm,he,norm_smul,Real.norm_eq_abs,dist_eq_norm]

def blend (i : Dir) (N : ℕ) (f : Pt → M) (v : Pt) :=
  mix (v i / (N:ℝ)) (f v) (f (go v i N))

lemma blend_zero (i : Dir) (N : ℕ) (f : Pt → M) (v : Pt) (hv : v i = 0) :
    blend i N f v = f (go v i N) := by simp [blend,mix,hv]

lemma blend_top (i : Dir) (N : ℕ) (f : Pt → M) (v : Pt) (hv : v i = N) (hn : 0 < N) :
    blend i N f v = f v := by
  simp [blend,mix,hv,div_self (show (N:ℝ) ≠ 0 by positivity)]

lemma blend_same {v : Pt} (hn : 0 < N) (hv : v i = 0) :
    blend i N f (go v i N) = blend i N f v := by
  rw [blend_zero _ _ _ _ hv,blend_top _ _ _ _ (by simp [go,hv]) hn]

lemma blend_other {v : Pt} (hij : i ≠ j) (hv : f (go v i N) = f v)
    (hu : f (go (go v j N) i N) = f (go v j N)) :
    blend j N f (go v i N) = blend j N f v := by
  unfold blend
  rw [go_comm,hv,hu,show go v i N j = v j by simp [go,hij.symm]]

def Covariant (A : Action M) : Prop :=
  ∀ v i t x y, A v i (mix t x y) = mix t (A v i x) (A v i y)

lemma blend_close (hn : 0 < N) (hv : v i ≤ N)
    (he : dist (f (go v i N)) (f v) ≤ E) : dist (blend i N f v) (f v) ≤ E := by
  have h : (v i:ℝ)/N ≤ 1 := (div_le_one (by positivity)).mpr (by exact_mod_cast hv)
  have he' : dist (f v) (f v) ≤ E := (dist_self _).le.trans ((dist_nonneg).trans he)
  simpa [blend,mix,← add_smul] using mix_dist (by positivity) h he' he

lemma blend_err (hn : 0 < N) (hv : v i ≤ N) (hc : Covariant A)
    (hi : Periodic A i N)
    (h₁ : dist (A v j (f v)) (f (up v j)) ≤ C)
    (h₂ : dist (A (go v i N) j (f (go v i N))) (f (up (go v i N) j)) ≤ C)
    (he : dist (f (go (up v j) i N)) (f (up v j)) ≤ E) :
    dist (A v j (blend i N f v)) (blend i N f (up v j)) ≤ C + E / N := by
  have ht : (v i:ℝ)/N ≤ 1 := (div_le_one (by positivity)).mpr (by exact_mod_cast hv)
  rw [hi _ _,← go_up] at h₂
  rw [blend,blend,hc]
  refine (dist_triangle _ _ _).trans (add_le_add (mix_dist (by positivity) ht h₁ h₂) ?_)
  rw [mix_move,dist_comm (f (up v j)),div_eq_mul_inv E,mul_comm E]
  have hw : |(v i:ℝ)/N - (up v j i:ℝ)/N| ≤ (N:ℝ)⁻¹ := by
    by_cases h : j = i
    · subst j
      rw [up_val,Nat.cast_succ,← sub_div,show (v i:ℝ) - (v i + 1) = -1 by ring,
        abs_div,abs_neg,abs_one,abs_of_nonneg (by positivity),one_div]
    · rw [up_ne v h,sub_self,abs_zero]
      positivity
  exact mul_le_mul hw he dist_nonneg (by positivity)

#print axioms blend_err
end Disk.FrameGrid
