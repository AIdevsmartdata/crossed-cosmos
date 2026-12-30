import YM.Copies.L7.Developpement
import YM.Copies.L7.Interfaces

/-! Signed plaquette orientations and actual offsets before reduction. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Dev
open YM.Lattice YM.Wilson YM.RG
open scoped Matrix.Norms.Frobenius
variable {G : Gauge}

def direction (d : Step) : ℝ := if d.neg then -1 else 1

def axisSign (σ : Signed) (q : PlaqAxes) : ℝ :=
  if σ.perm q.val.1 < σ.perm q.val.2 then 1 else -1

def faceSign (σ : Signed) (q : PlaqAxes) : ℝ :=
  direction ((posDir q.val.1).rotate σ) * direction ((posDir q.val.2).rotate σ) * axisSign σ q

def offset (σ : Signed) (s : Slot) : Cover := Lattice.Face.lower (s.offset,s.plaq) σ 0

def shift (row : Rangs) (σ : Signed) (q : PlaqAxes) (n : ℕ) : Cover :=
  offset σ (row q n).2
def input (row : Rangs) (σ : Signed) (q : PlaqAxes) (n : ℕ) : PlaqAxes :=
  (row q n).2.plaq.rotate σ
def coeff (row : Rangs) (σ : Signed) (q : PlaqAxes) (n : ℕ) : ℝ :=
  (row q n).1 * faceSign σ (row q n).2.plaq

def rowSymbol (row : Rangs) (σ : Signed) (k : Mom) : Matrix PlaqAxes PlaqAxes ℂ :=
  fun q i => ∑' n, if input row σ q n = i then
    (coeff row σ q n : ℂ) * Complex.exp (Complex.I * (∑ j, k j * (shift row σ q n j : ℝ) : ℝ)) else 0

def symbol (c : ℝ) (row : Rangs) : Symbol :=
  fun k => (c:ℂ) • (1 : Matrix PlaqAxes PlaqAxes ℂ) +
    (1/384:ℂ) • ∑ σ : Signed, (rowSymbol row σ k).conjTranspose * rowSymbol row σ k

theorem faceSign_abs (σ : Signed) (q : PlaqAxes) : |faceSign σ q| = 1 := by
  unfold faceSign direction axisSign
  split_ifs <;> norm_num

theorem coeff_abs (row : Rangs) (σ : Signed) (q : PlaqAxes) (n : ℕ) :
    |coeff row σ q n| = |(row q n).1| := by
  rw [coeff, abs_mul, faceSign_abs, mul_one]

theorem coeff_summable {w C : ℝ} {row : Rangs} {q : PlaqAxes}
    (hw : 0 < w) (hb : Budget row w C q) (σ : Signed) :
    Summable (fun n => |coeff row σ q n|) := by
  refine Summable.of_nonneg_of_le (fun _ => abs_nonneg _) (fun n => ?_) hb.2.1
  rw [coeff_abs]
  exact le_mul_of_one_le_right (abs_nonneg _) (Real.one_le_exp (by positivity))

def delta (A : Form G) (x : Cover) (i j : Axis) :=
  A (x,i) + A (x + step i,j) - A (x + step j,i) - A (x,j)

theorem curl_eq (A : Form G) (x : Cover) (q : PlaqAxes) :
    curl A x q = delta A x q.val.1 q.val.2 := by
  rcases q with ⟨⟨i,j⟩,h⟩
  change A (x,i) + (A (x+step i,j) + (-A (x + step i + step j - step i,i) +
    (-A (x + step i + step j + -step i - step j,j) + 0))) = delta A x i j
  rw [show x + step i + step j - step i = x + step j by abel,
    show x + step i + step j + -step i - step j = x by abel, delta]
  abel

theorem delta_swap (A : Form G) (x : Cover) (i j : Axis) :
    delta A x i j = -delta A x j i := by
  unfold delta
  abel

def orient (A : Form G) (x : Cover) (d e : Step) :=
  read A d x + read A e (x + d.vec) - read A d (x + e.vec) - read A e x

theorem channel_curl (A : Form G) (x z : Cover) (σ : Signed) (q : PlaqAxes) :
    curl (channel A σ z) x q =
    orient A (affine σ z x) ((posDir q.val.1).rotate σ) ((posDir q.val.2).rotate σ) := by
  rw [curl_eq]
  simp only [orient, delta, channel, affine, Step.vec_rotate, Step.vec_pos, Signed.act_add]
  rw [add_right_comm (σ.act x) _ z, add_right_comm (σ.act x) (σ.act _) z]

theorem orient_delta (A : Form G) (x : Cover) (d e : Step) :
    orient A x d e = (direction d * direction e) • delta A (atFace x d e) d.dir e.dir := by
  rcases d with ⟨i,b|b⟩ <;> rcases e with ⟨j,c|c⟩ <;>
    simp [orient, direction, delta, atFace, read, Step.used, Step.vec, sub_eq_add_neg] <;>
    try abel_nf

theorem ordered_delta (A : Form G) (x : Cover) (σ : Signed) (q : PlaqAxes) :
    delta A x (σ.perm q.val.1) (σ.perm q.val.2) =
      axisSign σ q • curl A x (q.rotate σ) := by
  rw [curl_eq]
  rcases lt_or_gt_of_ne (σ.perm.injective.ne q.property.ne) with h|h
  · simp [axisSign, h, PlaqAxes.rotate, PlaqAxes.ordered, min_eq_left h.le, max_eq_right h.le]
  · simp [axisSign, h.not_gt, PlaqAxes.rotate, PlaqAxes.ordered, min_eq_right h.le, max_eq_left h.le]
    exact delta_swap ..

theorem linearSlot_eq (A : Form G) (z : Cover) (σ : Signed) (s : Slot) :
    linearSlot (channel A σ z) s =
      faceSign σ s.plaq • curl A (z + offset σ s) (s.plaq.rotate σ) := by
  unfold linearSlot
  rw [channel_curl, orient_delta]
  have hx : atFace (affine σ z s.offset) ((posDir s.plaq.val.1).rotate σ)
      ((posDir s.plaq.val.2).rotate σ) = z + offset σ s := by
    unfold offset Lattice.Face.lower atFace affine
    dsimp only
    abel
  rw [hx, faceSign, mul_smul (_ * _) (axisSign σ s.plaq)]
  exact congrArg (fun y => (direction ((posDir s.plaq.val.1).rotate σ) *
    direction ((posDir s.plaq.val.2).rotate σ)) • y) (ordered_delta A (z + offset σ s) σ s.plaq)

theorem linearRow_eq (row : Rangs) (A : Form G) (z : Cover) (σ : Signed) (q : PlaqAxes) :
    linearRow row (channel A σ z) q =
      ∑' n, coeff row σ q n • curl A (z + shift row σ q n) (input row σ q n) := by
  unfold linearRow coeff input shift
  simp_rw [linearSlot_eq, mul_smul]

#print axioms linearRow_eq
end YM.Copies.L7.Dev
