import NuitSignAPositif
import NuitSignDPath

/-! Each finite path has a nonnegative weight, even before taking the
limit. Transfer and pointwise multiplication preserve the same cone. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory Area.Wilson Telegraph Telegraph.Markov
open scoped InnerProductSpace
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

variable {N M : ℕ} [NeZero N] [NeZero M] {β : ℝ} {S : Sectors}
  {ψ φ : Lp ℝ 2 (μ N M)} {u : Observable (Slice N M)}

lemma pick_positive (u : Observable (Slice N M)) (x : Bool) {f : Lp ℝ 2 (μ N M)}
    (hf : ∀ᵐ X ∂μ N M, 0 ≤ f X) :
    ∀ᵐ X ∂μ N M, 0 ≤ pick (u.act (μ N M)) x f X := by
  let A := u.act (μ N M)
  unfold pick
  filter_upwards [Lp.coeFn_smul (1/2:ℝ) (f + val x • A f),
    Lp.coeFn_add f (val x • A f),Lp.coeFn_smul (val x) (A f),u.act_ae f,hf]
    with X h1 h2 h3 h4 h5
  change 0 ≤ ((1/2:ℝ) • (f + val x • A f)) X
  rw [h1,Pi.smul_apply,h2,Pi.add_apply,h3,Pi.smul_apply,smul_eq_mul,smul_eq_mul]
  change A f X = _ at h4
  rw [h4,← mul_assoc (val x),← one_add_mul]
  have hw : |val x * u.val X| ≤ 1 := by rw [abs_mul,abs_val,one_mul]; exact u.bound X
  exact mul_nonneg (by norm_num) (mul_nonneg (by linarith only [(abs_le.mp hw).1]) h5)

lemma transfer_pow_positive (β : ℝ) (S : Sectors) (n : ℕ) {f : Lp ℝ 2 (μ N M)}
    (hf : ∀ᵐ X ∂μ N M, 0 ≤ f X) :
    ∀ᵐ X ∂μ N M, 0 ≤ (transfer β S N M ^ n) f X := by
  induction n with
  | zero => rw [pow_zero]; exact hf
  | succ n ih =>
    rw [pow_succ']
    exact transfer_positive β S ih

lemma path_pos (β : ℝ) (S : Sectors) (u : Observable (Slice N M))
    (hψ : ∀ᵐ X ∂μ N M, 0 ≤ ψ X)
    (d : ℝ) (ts : List ℝ) (p : Path ts.length) :
    0 ≤ pathWeight (transfer β S N M) (u.act (μ N M)) ψ d ts p := by
  have he : ∀ᵐ X ∂μ N M, 0 ≤ pathVec (transfer β S N M) (u.act (μ N M)) ψ d ts p X := by
    induction ts with
    | nil => exact hψ
    | cons t ts ih =>
      rw [pathVec]
      exact transfer_pow_positive β S _ (pick_positive u _ (ih (tail p)))
  rw [pathWeight,MassGap.SlabTransferAdjoint.real_inner_Lp]
  refine integral_nonneg_of_ae ?_
  filter_upwards [hψ,he] with X hx hy
  exact mul_nonneg hx hy

lemma path_neg {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (P U : E →L[ℝ] E) (v : E) (d : ℝ) (ts : List ℝ) (p : Path ts.length) :
    pathWeight P U (-v) d ts p = pathWeight P U v d ts p := by
  have he : pathVec P U (-v) d ts p = -pathVec P U v d ts p := by
    induction ts with
    | nil => rfl
    | cons t ts ih =>
      rw [pathVec,pathVec,ih]
      simp only [pick,map_neg,smul_neg,← neg_add]
  rw [pathWeight,pathWeight,he,inner_neg_left,inner_neg_right,neg_neg]

theorem Detected.path_nonneg (h : Detected β S N M ψ φ u)
    (ts : List ℝ) (p : Path ts.length) {d : ℝ} :
    0 ≤ pathWeight (transfer β S N M) (u.act (μ N M)) ψ d ts p := by
  rcases h.vacuum with he|he
  · exact path_pos β S u he d ts p
  · rw [← path_neg]
    exact path_pos β S u he d ts p

#print axioms Detected.path_nonneg
end Tension.Detect
