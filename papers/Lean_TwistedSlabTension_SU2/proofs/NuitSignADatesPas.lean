import NuitSignDFlip
import NuitSignBProba

/-! Rounding the absolute clock, with nonnegative delays supplied by the
caller. Adjacent integer steps telescope exactly when a reading is removed. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph.Dates
open Markov
open scoped InnerProductSpace
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

variable {d a b c t u : ℝ}

/-- The two arguments after the mesh are absolute dates. -/
def steps (d a b : ℝ) : ℕ := tick d b - tick d a

lemma monotone (hd : 0 < d) (hab : a ≤ b) : tick d a ≤ tick d b :=
  Nat.floor_mono (div_le_div_of_nonneg_right hab hd.le)

theorem fuse (hd : 0 < d) (hab : a ≤ b) (hbc : b ≤ c) :
    steps d a b + steps d b c = steps d a c := by
  have ha := monotone hd hab
  have hb := monotone hd hbc
  unfold steps
  omega

lemma residual (hd : 0 < d) (ha : 0 ≤ a) (hab : a ≤ b) :
    |d * (steps d a b : ℝ) - (b-a)| ≤ d := by
  rw [steps, Nat.cast_sub (monotone hd hab), mul_sub, abs_le]
  obtain ⟨hl,hu⟩ := tick_bounds hd ha
  obtain ⟨hl',hu'⟩ := tick_bounds hd (ha.trans hab)
  constructor <;> linarith

private lemma exp_order {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) :
    Real.exp (-x) - Real.exp (-y) ≤ y - x := by
  have hi := mul_le_mul_of_nonneg_right (Real.add_one_le_exp (x-y))
    (Real.exp_pos (-x)).le
  rw [← Real.exp_add,show x - y + -x = -y by ring] at hi
  have hz := mul_le_of_le_one_right (sub_nonneg.mpr hxy)
    (Real.exp_le_one_iff.mpr (neg_nonpos.mpr hx))
  linarith

lemma exp_bound {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    |Real.exp (-x) - Real.exp (-y)| ≤ |x-y| := by
  rcases le_total x y with h|h
  · rw [abs_of_nonneg (sub_nonneg.mpr (Real.exp_le_exp.mpr (neg_le_neg h))),
      abs_sub_comm x y,abs_of_nonneg (sub_nonneg.mpr h)]
    exact exp_order hx h
  · rw [abs_sub_comm,abs_of_nonneg (sub_nonneg.mpr (Real.exp_le_exp.mpr (neg_le_neg h))),
      abs_of_nonneg (sub_nonneg.mpr h)]
    exact exp_order hy h

lemma price (hd : 0 < d) (ha : 0 ≤ a) (ht : 0 ≤ t) :
    |factor d (steps d a (a+t)) - Real.exp (-t)| ≤ d := by
  rw [factor,neg_mul]
  refine (exp_bound (mul_nonneg hd.le (Nat.cast_nonneg _)) ht).trans ?_
  simpa only [add_sub_cancel_left] using residual hd ha (le_add_of_nonneg_right ht)

variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {P U : E →L[ℝ] E} {ψ φ : E} {η : ℝ}

/-- The list contains successive delays. The running date is updated in ℝ
before each floor, so each output date depends only on elapsed time. -/
def vec (P U : E →L[ℝ] E) (ψ : E) (d : ℝ) :
    ℝ → (ts : List ℝ) → Path ts.length → E
  | _, [], _ => ψ
  | a, t::ts, p => (P ^ steps d a (a+t)) (pick U (p 0) (vec P U ψ d (a+t) ts (tail p)))

def weight (P U : E →L[ℝ] E) (ψ : E) (d a : ℝ)
    (ts : List ℝ) (p : Path ts.length) : ℝ :=
  ⟪ψ,vec P U ψ d a ts p⟫_ℝ

/-- Deletion at the start of any suffix. All remaining signs stay fixed. -/
theorem marginal (P U : E →L[ℝ] E) (ψ : E) (hd : 0 < d) (a : ℝ) (ht : 0 ≤ t)
    (hu : 0 ≤ u) (ts : List ℝ) (p : Path (ts.length+1)) :
    ∑ y, vec P U ψ d a (t::u::ts) (push y p) =
      vec P U ψ d a ((t+u)::ts) p := by
  simp only [vec,push_zero,tail_push,← map_sum,sum_pick]
  have he := fuse hd (le_add_of_nonneg_right (a:=a) ht)
    (le_add_of_nonneg_right hu)
  rw [← add_assoc,← he,pow_add]
  rfl

theorem last (s : System P U ψ φ d η) (a t : ℝ) (p : Path 0) :
    ∑ y, vec P U ψ d a [t] (push y p) = ψ := by
  simp only [vec,push_zero,← map_sum,sum_pick,vacuum_power s]

/-- A continuous linear prefix can contain any earlier transfers and picks. -/
theorem marginal_prefix (P U W : E →L[ℝ] E) (ψ : E) (hd : 0 < d) (a : ℝ)
    (ht : 0 ≤ t) (hu : 0 ≤ u) (ts : List ℝ) (p : Path (ts.length+1)) :
    ∑ y, ⟪ψ,W (vec P U ψ d a (t::u::ts) (push y p))⟫_ℝ =
      ⟪ψ,W (vec P U ψ d a ((t+u)::ts) p)⟫_ℝ := by
  rw [← inner_sum,← map_sum,marginal P U ψ hd a ht hu]

lemma normalized (s : System P U ψ φ d η) (a : ℝ) (ts : List ℝ) :
    ∑ p, weight P U ψ d a ts p = 1 := by
  have h : ∑ p, vec P U ψ d a ts p = ψ := by
    induction ts generalizing a with
    | nil => simp [vec]
    | cons t ts ih =>
      refine (sum_vec_paths (n := ts.length) (vec P U ψ d a (t::ts))).trans ?_
      rw [Finset.sum_comm]
      simp only [vec,push_zero,tail_push,← map_sum,sum_pick,ih,vacuum_power s]
  unfold weight
  rw [← inner_sum,h,real_inner_self_eq_norm_sq,s.vacuum,one_pow]

/-- Reuse any positivity result for the integer-step matrix elements. -/
theorem nonneg (hd : 0 < d)
    (h : ∀ (ts : List ℝ) (p : Path ts.length), 0 ≤ pathWeight P U ψ d ts p)
    (a : ℝ) (ts : List ℝ) (p : Path ts.length) :
    0 ≤ weight P U ψ d a ts p := by
  have he : ∃ (ws : List ℝ) (q : Path ws.length),
      vec P U ψ d a ts p = pathVec P U ψ d ws q := by
    induction ts generalizing a with
    | nil => exact ⟨[],Fin.elim0,rfl⟩
    | cons t ts ih =>
      obtain ⟨ws,q,hq⟩ := ih (a+t) (tail p)
      let n := steps d a (a+t)
      have hn : tick d ((n:ℝ)*d) = n := by
        rw [tick,mul_div_cancel_right₀ _ hd.ne',Nat.floor_natCast]
      refine ⟨(n:ℝ)*d::ws,push (p 0) q,?_⟩
      rw [vec,pathVec,hn,hq,push_zero,tail_push]
  obtain ⟨ws,q,hq⟩ := he
  rw [weight,hq]
  exact h ws q

#print axioms fuse
#print axioms marginal_prefix
#print axioms normalized
#print axioms nonneg
end Tension.Telegraph.Dates
