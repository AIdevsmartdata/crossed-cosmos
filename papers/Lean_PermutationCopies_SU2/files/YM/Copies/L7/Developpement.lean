import YM.Copies.Contrat
import Mathlib

/-! Quadratic expansion of the actual rows on the infinite cover.
The norm on matrices is Frobenius, on colours it is the physical norm.
All bounds below are per plaquette, allowing one volume factor at the end. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Dev
open YM.Lattice YM.Wilson YM.RG
open scoped Matrix.Norms.Frobenius BigOperators

variable {G : Gauge} {r : ℝ}

/-- The radius bounds a link in Frobenius norm before colour normalization. -/
structure Link (G : Gauge) (u : G.El) (a : G.Color) (r : ℝ) : Prop where
  chord : ‖G.mat u - 1‖ ≤ r
  linear : ‖G.colorMat a‖ ≤ r
  error : ‖G.mat u - 1 - G.colorMat a‖ ≤ r^2

theorem Link.inv {u : G.El} {a : G.Color} (h : Link G u a r) :
    Link G u⁻¹ (-a) r := by
  refine ⟨?_, ?_, ?_⟩
  · simpa only [star_sub, star_one, G.mat_inv, norm_star] using
      (show ‖star (G.mat u - 1)‖ ≤ r by rw [norm_star]; exact h.chord)
  · simpa only [map_neg, norm_neg] using (show ‖G.colorMat (-a)‖ ≤ r by
      rw [map_neg, norm_neg]; exact h.linear)
  · have H : ‖star (G.mat u - 1 - G.colorMat a)‖ ≤ r^2 := by rw [norm_star]; exact h.error
    rw [star_sub, star_sub, star_one, G.colorMat_skew] at H
    rw [G.mat_inv, map_neg]
    exact H

theorem Link.mul {u v : G.El} {a b : G.Color} {s : ℝ}
    (hu : Link G u a r) (hv : Link G v b s) : Link G (u*v) (a+b) (r+s) := by
  have hr := (norm_nonneg _).trans hu.chord
  have hs := (norm_nonneg _).trans hv.chord
  refine ⟨?_, ?_, ?_⟩
  · rw [G.mat_mul, show G.mat u * G.mat v - 1 =
        (G.mat u - 1) + G.mat u * (G.mat v - 1) by rw [mul_sub,mul_one]; abel]
    refine (norm_add_le ..).trans (add_le_add hu.chord ?_)
    rw [Gauge.mul_frob_eq _ _ (G.mat_star_mul u)]
    exact hv.chord
  · rw [map_add]
    exact (norm_add_le ..).trans (add_le_add hu.linear hv.linear)
  · rw [G.mat_mul, map_add, show G.mat u * G.mat v - 1 - (G.colorMat a + G.colorMat b) =
        (G.mat u - 1 - G.colorMat a) + (G.mat v - 1 - G.colorMat b) +
        (G.mat u - 1) * (G.mat v - 1) by rw [sub_mul,mul_sub,mul_one,one_mul]; abel]
    refine (norm_add_le ..).trans ?_
    have h := (norm_add_le ..).trans (add_le_add hu.error hv.error)
    have k := (norm_mul_le ..).trans (mul_le_mul hu.chord hv.chord (norm_nonneg _) hr)
    exact (add_le_add h k).trans (by nlinarith [mul_nonneg hr hs])

abbrev Form (G : Gauge) := Edge Cover → G.Color

def read (A : Form G) (d : Step) (x : Cover) : G.Color :=
  if d.neg then - A (d.used x) else A (d.used x)

def along (A : Form G) (x : Cover) : Walk → G.Color
  | [] => 0
  | d::w => read A d x + along A (x + d.vec) w

def channel (A : Form G) (σ : Signed) (z : Cover) : Form G :=
  fun e => read A ((posDir e.2).rotate σ) (affine σ z e.1)

def curl (A : Form G) (z : Cover) (q : PlaqAxes) : G.Color :=
  along A z (square q.val.1 q.val.2)

variable {U : CoverConfig G} {A : Form G}

theorem read_link (h : ∀ e, Link G (U e) (A e) r) (d : Step) (x : Cover) :
    Link G (d.read U x) (read A d x) r := by
  unfold Step.read read
  split
  · exact (h _).inv
  · exact h _

theorem channel_link (h : ∀ e, Link G (U e) (A e) r) (σ : Signed) (z : Cover) :
    ∀ e, Link G (pull σ z U e) (channel A σ z e) r :=
  fun _ => read_link h _ _

theorem travel_link (h : ∀ e, Link G (U e) (A e) r) (x : Cover) (w : Walk) :
    Link G (travel U x w) (along A x w) (w.length * r) := by
  induction w generalizing x with
  | nil => constructor <;> simp [travel, along]
  | cons d w ih =>
    rw [travel, along, List.length_cons, Nat.cast_add, Nat.cast_one, add_mul, one_mul, add_comm (_ * r) r]
    exact (read_link h d x).mul (ih _)

theorem face_link (h : ∀ e, Link G (U e) (A e) r) (x : Cover) (q : PlaqAxes) :
    Link G (faceValue U (x,q)) (curl A x q) (4*r) := by
  simpa only [faceValue, curl, show (square q.val.1 q.val.2).length = 4 from rfl, Nat.cast_ofNat] using
    (travel_link h x (square q.val.1 q.val.2))

theorem scale_one (G : Gauge) : 1 ≤ G.colorScale := by
  have hh : (1:ℝ) ≤ G.repDim := by exact_mod_cast G.dimPos
  nlinarith [G.colorScale_sq, G.colorScale_pos]

variable {u : G.El} {a : G.Color}

theorem Link.norm (h : Link G u a r) : ‖a‖ ≤ r :=
  (le_mul_of_one_le_left (norm_nonneg a) (scale_one G)).trans
    ((G.colorMat_norm a).symm.trans_le h.linear)

theorem Link.dist (h : Link G u a r) : G.chord u ≤ r :=
  (div_le_self (norm_nonneg _) (scale_one G)).trans h.chord

theorem Link.curv (h : Link G u a r) : ‖G.curvature u - a‖ ≤ r^2 := by
  let e := G.mat u - 1 - G.colorMat a
  have hid : G.curvature u - a = G.projectColor ((1/2:ℝ) • (e - star e)) := by
    have ee : e - star e = G.mat u - G.mat u⁻¹ - (2:ℝ) • G.colorMat a := by
      unfold e
      rw [star_sub, star_sub, star_one, G.colorMat_skew, G.mat_inv, two_smul]
      abel
    rw [ee, smul_sub, smul_smul, show (1/2:ℝ)*2=1 by norm_num, one_smul,
      map_sub, G.project_colorMat]
    rfl
  rw [hid]
  refine (G.project_norm _).trans ((div_le_self (norm_nonneg _) (scale_one G)).trans ?_)
  rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0:ℝ) ≤ 1/2)]
  have he : ‖e‖ ≤ r^2 := h.error
  have hsub := norm_sub_le e (star e)
  rw [norm_star] at hsub
  linarith

theorem Link.price (h : Link G u a r) : |G.price u - ‖a‖^2/2| ≤ r^3 := by
  have hd : |G.chord u - ‖a‖| ≤ r^2 := by
    have he := abs_norm_sub_norm_le (G.mat u - 1) (G.colorMat a)
    rw [G.colorMat_norm] at he
    change |‖G.mat u - 1‖ / G.colorScale - ‖a‖| ≤ _
    rw [div_sub' G.colorScale_pos.ne', abs_div, abs_of_pos G.colorScale_pos]
    exact (div_le_self (abs_nonneg _) (scale_one G)).trans (he.trans h.error)
  rw [show G.price u - ‖a‖^2/2 = (G.chord u - ‖a‖)*(G.chord u + ‖a‖)/2 by
    rw [mul_comm (G.chord u - ‖a‖), ← sq_sub_sq, G.chord_price]; ring, abs_div, abs_mul,
    abs_of_nonneg (add_nonneg (G.chord_nonneg u) (norm_nonneg a)),
    abs_of_pos (by norm_num : (0:ℝ)<2)]
  exact (div_le_div_of_nonneg_right
    (mul_le_mul hd (add_le_add h.dist h.norm)
      (add_nonneg (G.chord_nonneg u) (norm_nonneg a)) (sq_nonneg _))
    (by norm_num : (0:ℝ)≤2)).trans_eq (by ring)

theorem slot_norm (h : ∀ e, Link G (U e) (A e) r) (s : Slot) :
    ‖s.eval U‖ ≤ 4*r ∧ ‖curl A s.offset s.plaq‖ ≤ 4*r := by
  rw [Slot.eval, G.norm_adjoint]
  have hl := face_link h s.offset s.plaq
  exact ⟨(G.curvature_norm _).trans hl.dist, hl.norm⟩

theorem slot_error (h : ∀ e, Link G (U e) (A e) r) (s : Slot) :
    ‖s.eval U - curl A s.offset s.plaq‖ ≤ 4*(s.length:ℝ)^2*r^2 := by
  have ht := travel_link h 0 s.walk
  have ha := ((ht.mul (face_link h s.offset s.plaq)).mul ht.inv).curv
  rw [G.curvature_conjugate, add_comm (along A 0 s.walk), add_assoc, add_neg_cancel, add_zero] at ha
  refine ha.trans ?_
  unfold Slot.length
  push_cast
  ring_nf
  nlinarith [show 0 ≤ (s.walk.length : ℝ) * r^2 by positivity, sq_nonneg r]

/-- Paid by the exponential moment of the actual rows, independent of the side. -/
theorem length_sq_le (n : ℕ) {w : ℝ} (hw : 0 < w) :
    4 * (n:ℝ)^2 ≤ Real.exp (w*n) * (16/w^2) := by
  have h : w*(n:ℝ)/2 ≤ Real.exp (w*n/2) := by linarith [Real.add_one_le_exp (w*n/2)]
  have hh := pow_le_pow_left₀ (by positivity) h 2
  rw [sq (Real.exp _), ← Real.exp_add, add_halves] at hh
  rw [← mul_div_assoc, le_div_iff₀ (by positivity : 0 < w^2)]
  nlinarith

section rows

variable {row : Rangs} {w C : ℝ} {q : PlaqAxes}

/-- Matches the row budget of PathData.Bounds verbatim. -/
def Budget (row : Rangs) (w C : ℝ) (q : PlaqAxes) : Prop :=
  SumBudget (fun i => |(row q i).1| * Real.exp (w * (row q i).2.length)) C

theorem series {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
    {D : ℝ} (hd : 0 ≤ D) (hb : Budget row w C q) (f : Slot → E)
    (hf : ∀ s, ‖f s‖ ≤ Real.exp (w * s.length) * D) :
    Summable (fun i => (row q i).1 • f (row q i).2) ∧
    ‖∑' i, (row q i).1 • f (row q i).2‖ ≤ C*D := by
  let F (i : ℕ) := (row q i).1 • f (row q i).2
  let b (i : ℕ) := |(row q i).1| * Real.exp (w * (row q i).2.length)
  have he (i : ℕ) : ‖F i‖ ≤ b i * D := by
    unfold F b
    rw [norm_smul, Real.norm_eq_abs, mul_assoc]
    exact mul_le_mul_of_nonneg_left (hf _) (abs_nonneg _)
  have hx : Summable b := hb.2.1
  have hs : Summable (fun i => ‖F i‖) :=
    (hx.mul_right D).of_nonneg_of_le (fun _ => norm_nonneg _) he
  refine ⟨hs.of_norm, (norm_tsum_le_tsum_norm hs).trans ?_⟩
  refine (hs.tsum_mono (hx.mul_right D) he).trans ?_
  rw [tsum_mul_right]
  exact mul_le_mul_of_nonneg_right hb.2.2 hd

def linearSlot (A : Form G) (s : Slot) := curl A s.offset s.plaq
def linearRow (row : Rangs) (A : Form G) (q : PlaqAxes) : G.Color :=
  ∑' i, (row q i).1 • linearSlot A (row q i).2
def trueRow (row : Rangs) (U : CoverConfig G) (q : PlaqAxes) : G.Color :=
  ∑' i, (row q i).1 • (row q i).2.eval U

theorem row_error (hr : 0 ≤ r) (hw : 0 < w) (hb : Budget row w C q)
    (h : ∀ e, Link G (U e) (A e) r) :
    |‖trueRow row U q‖^2 - ‖linearRow row A q‖^2| ≤
      (128 * C^2 / w^2)*r^3 := by
  have hp (s : Slot) : 4*r ≤ Real.exp (w * s.length) * (4*r) :=
    le_mul_of_one_le_left (by positivity) (Real.one_le_exp (by positivity))
  obtain ⟨h₁,hf⟩ := series (by positivity : 0 ≤ 4*r) hb (fun s => s.eval U)
    (fun s => (slot_norm h s).1.trans (hp s))
  obtain ⟨h₂,hg⟩ := series (by positivity : 0 ≤ 4*r) hb (linearSlot A)
    (fun s => (slot_norm h s).2.trans (hp s))
  have hd : ‖trueRow row U q - linearRow row A q‖ ≤ C * (16/w^2*r^2) := by
    unfold trueRow linearRow
    rw [← h₁.tsum_sub h₂]
    simp only [← smul_sub]
    refine (series (by positivity : 0 ≤ 16/w^2*r^2) hb
      (fun s => s.eval U - linearSlot A s) ?_).2
    intro s
    rw [← mul_assoc]
    exact (slot_error h s).trans (mul_le_mul_of_nonneg_right (length_sq_le _ hw) (sq_nonneg _))
  rw [sq_sub_sq, abs_mul, abs_of_nonneg (add_nonneg (norm_nonneg _) (norm_nonneg _))]
  have hh := (abs_norm_sub_norm_le ..).trans hd
  refine (mul_le_mul (add_le_add hf hg) hh (abs_nonneg _)
    ((add_nonneg (norm_nonneg _) (norm_nonneg _)).trans (add_le_add hf hg))).trans_eq ?_
  ring

theorem trueRow_gauge (hw : 0 < w) (hb : Budget row w C q)
    (U : CoverConfig G) (t : Cover → G.El) :
    trueRow row (gauge t U) q = G.adjoint (t 0) (trueRow row U q) := by
  have h (s : Slot) : s.eval (gauge t U) = G.adjoint (t 0) (s.eval U) := by
    simp only [Slot.eval, travel_gauge, face_gauge, Gauge.curvature_conjugate]
    simp only [← G.adjoint_mul, Slot.offset, inv_mul_cancel_right]
  have hs := (series (by norm_num : (0:ℝ) ≤ 2) hb (fun s => s.eval U)
    (fun s => (s.eval_norm U).trans
      (le_mul_of_one_le_left (by norm_num) (Real.one_le_exp (by positivity))))).1
  let F := (G.adjoint (t 0)).toContinuousLinearMap
  have he i : (row q i).1 • (row q i).2.eval (gauge t U) =
      F ((row q i).1 • (row q i).2.eval U) := by rw [h, F.map_smul]; rfl
  unfold trueRow
  simp_rw [he]
  exact (F.map_tsum hs).symm

theorem pull_channel (σ : Signed) (z : Cover) (U : CoverConfig G) :
    pull σ 0 (translate z U) = pull σ z U := by
  rw [← pull_one, pull_pull, one_mul]
  simp [affine]

theorem pull_gauge (σ : Signed) (z : Cover) (U : CoverConfig G) (t : Cover → G.El) :
    pull σ z (gauge t U) = gauge (fun i => t (affine σ z i)) (pull σ z U) := by
  funext ⟨x,i⟩
  change ((posDir i).rotate σ).read (gauge t U) (affine σ z x) = _
  rw [Step.gauge_read]
  simp only [Lattice.gauge, Step.vec_rotate, Step.vec_pos, pull, affine, Signed.act_add]
  rw [add_right_comm]

end rows

open PlanLean2 hiding Site

section expansion

variable {row : Rangs} {w C c : ℝ} {L : Fin 4 → ℕ} [∀ i, NeZero (L i)]
  {s : Bool} {V : Lien L → S.El} {a : Form S} {g : Cover → S.El}

theorem ligne_gauge (hw : 0 < w) (hb : ∀ q, Budget row w C q)
    (U : CoverConfig S) (t : Cover → S.El) (σ : Signed) (z : Cover) (q : PlaqAxes) :
    ‖ligne row σ (Lattice.gauge t U) z q‖ = ‖ligne row σ U z q‖ := by
  change ‖trueRow row (pull σ 0 (translate z (Lattice.gauge t U))) q‖ =
    ‖trueRow row (pull σ 0 (translate z U)) q‖
  rw [pull_channel, pull_channel, pull_gauge, trueRow_gauge hw (hb q), S.norm_adjoint]

omit [∀ i, NeZero (L i)] in
theorem ligne_error (hr : 0 ≤ r) (hw : 0 < w) (hb : ∀ q, Budget row w C q)
    (h : ∀ e, Link S (Lattice.gauge g (relief s L V) e) (a e) r)
    (σ : Signed) (z : Cover) (q : PlaqAxes) :
    |‖ligne row σ (relief s L V) z q‖^2 - ‖linearRow row (channel a σ z) q‖^2|
      ≤ (128 * C^2 / w^2)*r^3 := by
  rw [← ligne_gauge hw hb _ g]
  unfold ligne
  rw [pull_channel]
  exact row_error hr hw (hb q) (channel_link h σ z)

def quadratic (c : ℝ) (row : Rangs) (L : Fin 4 → ℕ) [∀ i, NeZero (L i)] (a : Form S) : ℝ :=
  ∑ Y : PlanLean2.Site L, ∑ q : PlaqAxes,
    (c * (‖curl a (rep4 Y) q‖^2/2) +
      (1/768) * ∑ σ : Signed, ‖linearRow row (channel a σ (rep4 Y)) q‖^2)

def cubic (c C w : ℝ) :=
  (Fintype.card PlaqAxes : ℝ) *
    (|c| * 64 + (1/768) * (Fintype.card Signed : ℝ) * (128*C^2 / w^2))

theorem sum_error {I : Type*} [Fintype I] {F H : I → ℝ} {d : ℝ}
    (h : ∀ i, |F i - H i| ≤ d) :
    |(∑ i, F i) - ∑ i, H i| ≤ (Fintype.card I:ℝ) * d := by
  rw [← Finset.sum_sub_distrib]
  exact (Finset.abs_sum_le_sum_abs ..).trans
    ((Finset.sum_le_sum (fun i _ => h i)).trans_eq (by simp))

theorem expansion_of_faces (hr : 0 ≤ r) (hw : 0 < w) (hb : ∀ q, Budget row w C q)
    (h : ∀ e, Link S (Lattice.gauge g (relief s L V) e) (a e) r)
    (hf : ∀ (Y : PlanLean2.Site L) (q : PlaqAxes),
      faceValue (relief s L V) (rep4 Y,q) = coin s Y q.val.1 q.val.2 * plaq V Y q.val.1 q.val.2) :
    |forme c row s L V - quadratic c row L a| ≤
      (Fintype.card (PlanLean2.Site L):ℝ) * cubic c C w * r^3 := by
  unfold forme quadratic cubic
  rw [mul_assoc, mul_assoc (Fintype.card PlaqAxes : ℝ)]
  apply sum_error
  intro Y
  apply sum_error
  intro q
  rw [add_sub_add_comm, ← mul_sub, ← mul_sub]
  refine (abs_add_le ..).trans ?_
  have h₁ := (face_link h (rep4 Y) q).price
  rw [face_gauge, S.price_conj, hf] at h₁
  have h₂ := sum_error (fun σ => ligne_error hr hw hb h σ (rep4 Y) q)
  rw [abs_mul, abs_mul (1/768:ℝ), abs_of_pos (by norm_num : (0:ℝ)<1/768)]
  exact (add_le_add (mul_le_mul_of_nonneg_left h₁ (abs_nonneg c))
    (mul_le_mul_of_nonneg_left h₂ (by norm_num : (0:ℝ) ≤ 1/768))).trans_eq (by ring)
end expansion

section signs

variable {L : Fin 4 → ℕ} [∀ i, NeZero (L i)]

theorem rep_mod (Y : PlanLean2.Site L) : modulo L (rep4 Y) = Y := by
  funext i
  simp [modulo, rep4]

theorem rep_step_mod (Y : PlanLean2.Site L) (i : Axis) :
    modulo L (rep4 Y + step i) = Y + Pi.single i 1 := by
  funext j
  by_cases h : j=i
  · subst j; simp [modulo, rep4]
  · simp [modulo, rep4, h]

theorem rep_dvd (Y : PlanLean2.Site L) (i : Axis) :
    (L i:ℤ) ∣ rep4 Y i ↔ Y i = 0 := by
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
  simp [rep4]

theorem rep_pow (Y : PlanLean2.Site L) (i : Axis) :
    (-1:ℤ)^(plafond (rep4 Y i) (L i)).natAbs = if Y i = 0 then 1 else -1 := by
  by_cases h : Y i = 0
  · simp [plafond, rep4, h]
  · have hj := (Y i).val_lt
    have hk : (Y i).val ≠ 0 := fun e => h ((ZMod.val_eq_zero (Y i)).mp e)
    rw [if_neg h, plafond, rep4, Int.ediv_eq_neg_one_of_neg_of_le (by omega) (by omega)]
    norm_num

theorem rep_pow_add (Y : PlanLean2.Site L) (i : Axis) :
    (-1:ℤ)^(plafond (rep4 Y i + 1) (L i)).natAbs = -1 := by
  have hj := (Y i).val_lt
  rw [plafond, rep4, Int.ediv_eq_neg_one_of_neg_of_le (by omega) (by omega)]
  norm_num

omit [∀ i, NeZero (L i)] in
theorem sign_cases (s : Bool) (x : Cover) (i : Axis) :
    signeZ s L x i = 1 ∨ signeZ s L x i = -1 := by
  have pm (n : ℕ) : (-1:ℤ)^n = 1 ∨ (-1:ℤ)^n = -1 := by
    induction n with
    | zero => simp
    | succ n ih => rw [pow_succ]; rcases ih with h|h <;> simp [h]
  unfold signeZ
  split_ifs <;> first | exact pm _ | exact Or.inl rfl

omit [∀ i, NeZero (L i)] in
theorem sign_fixed (s : Bool) (x : Cover) {i j : Axis} (h : i < j) :
    signeZ s L (x + step j) i = signeZ s L x i := by
  unfold signeZ
  have hi : i ≠ 3 := (by decide : ∀ a b : Axis, a < b → a ≠ 3) i j h
  by_cases h1 : i = 1
  · have h0 : (0:Axis) ≠ j := (by decide : ∀ a b : Axis, a < b → 0 ≠ b) i j h
    have h1j : (1:Axis) ≠ j := h1 ▸ h.ne
    simp [h1,h0,h1j]
  · simp [hi,h1]

theorem sign_move (s : Bool) (Y : PlanLean2.Site L) {i j : Axis} (h : i < j) :
    signeZ s L (rep4 Y + step i) j * signeZ s L (rep4 Y) j =
      if kap s i j = true ∧ Y i = 0 ∧ Y j = 0 then -1 else 1 := by
  have aux (a b : Axis) (ha : a ≠ b) (p : Prop) [Decidable p] :
      (if p ∧ (L b : ℤ) ∣ (rep4 Y + step a : Cover) b then
          (-1:ℤ)^(plafond ((rep4 Y + step a : Cover) a) (L a)).natAbs else 1) *
      (if p ∧ (L b : ℤ) ∣ rep4 Y b then
          (-1:ℤ)^(plafond (rep4 Y a) (L a)).natAbs else 1)
        = if p ∧ Y a = 0 ∧ Y b = 0 then -1 else 1 := by
    simp only [Pi.add_apply, step_apply, if_neg ha.symm, add_zero,
      rep_pow, rep_dvd]
    by_cases hp : p <;> by_cases hy : Y a = 0 <;> by_cases hz : Y b = 0 <;> simp [hp,hy,hz] <;> simp [rep_pow_add]
  by_cases h1 : j = 1
  · subst j
    have : i = 0 := (by decide : ∀ a : Axis, a < 1 → a = 0) i h
    subst i
    simpa [signeZ, kap] using aux 0 1 (by decide) True
  by_cases h3 : j = 3
  · subst j
    by_cases h2 : i = 2
    · subst i
      simpa [signeZ, kap] using aux 2 3 (by decide) (s=true)
    · have h3i : (3:Axis) ≠ i := h.ne'
      have hs : signeZ s L (rep4 Y + step i) 3 = signeZ s L (rep4 Y) 3 := by
        simp [signeZ, Ne.symm h2, h3i]
      rw [hs]
      have hkap : kap s i 3 = false := by simp [kap, h2]
      rcases sign_cases (L:=L) s (rep4 Y) 3 with he|he <;> simp [he,hkap]
  · have hi : i ≠ 3 := (by decide : ∀ a b : Axis, a < b → a ≠ 3) i j h
    have hj : j ≠ 0 := (by decide : ∀ a b : Axis, a < b → b ≠ 0) i j h
    simp [signeZ, kap, hi, hj, h1, h3]

theorem relief_face (s : Bool) (V : Lien L → S.El) (Y : PlanLean2.Site L)
    (q : PlaqAxes) : faceValue (relief s L V) (rep4 Y,q) =
      coin s Y q.val.1 q.val.2 * plaq V Y q.val.1 q.val.2 := by
  rcases q with ⟨⟨i,j⟩,h⟩
  change i < j at h
  have he (U : CoverConfig S) (x : Cover) :
      travel U x (square i j) =
        U (x,i) * U (x + step i,j) * (U (x + step j,i))⁻¹ * (U (x,j))⁻¹ := by
    simp only [square, travel, Step.pos_read, Step.neg_read, Step.vec_pos, Step.vec_neg,
      show x + step i + step j - step i = x + step j by abel,
      show x + step i + step j + -step i - step j = x by abel, mul_one, mul_assoc]
  simp only [faceValue, he, relief, rep_mod, rep_step_mod]
  rw [el_four _ _ _ _ (sign_cases ..) (sign_cases ..) (sign_cases ..) (sign_cases ..),
    sign_fixed s _ h, mul_right_comm (signeZ s L (rep4 Y) i),
    ← mul_assoc, show signeZ s L (rep4 Y) i * signeZ s L (rep4 Y) i = 1 by
      rcases sign_cases (L:=L) s (rep4 Y) i with hi|hi <;> simp [hi],
    one_mul, sign_move s Y h]
  unfold el coin plaq
  split_ifs <;> simp_all [mul_assoc]

end signs

theorem expansion {J : Gauge} {P : PathData J} {p : Clip} {w C Λ : ℝ}
    {L : Fin 4 → ℕ} [∀ i, NeZero (L i)] {s : Bool} {V : Lien L → S.El}
    {a : Form S} {g : Cover → S.El}
    (hb : P.Bounds p w C Λ) (hr : 0 ≤ r)
    (h : ∀ e, Link S (Lattice.gauge g (relief s L V) e) (a e) r) :
    |forme p.direct P.row s L V - quadratic p.direct P.row L a| ≤
      (Fintype.card (PlanLean2.Site L):ℝ) * cubic p.direct C w * r^3 :=
  expansion_of_faces hr hb.width hb.rows h (relief_face s V)

section vacuum

variable {L : Fin 4 → ℕ} [∀ i, NeZero (L i)]

theorem plafond_add (z : ℤ) (n : ℕ) [NeZero n] :
    plafond (z+1) n = plafond z n + if (n:ℤ) ∣ z then 1 else 0 := by
  have hn : (0:ℤ) < n := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne n)
  by_cases hd : (n:ℤ) ∣ z
  · rw [if_pos hd]
    obtain ⟨k,rfl⟩ := hd
    unfold plafond
    have hu : -((n:ℤ)*k)/(n:ℤ) = -k := by
      apply (Int.ediv_eq_iff_of_pos hn).mpr
      rw [neg_mul, mul_comm k]
      omega
    have hv : -((n:ℤ)*k+1)/(n:ℤ) = -k-1 := by
      apply (Int.ediv_eq_iff_of_pos hn).mpr
      rw [sub_mul, neg_mul, mul_comm k, one_mul]
      omega
    rw [hu,hv]; omega
  · rw [if_neg hd, add_zero]
    unfold plafond
    congr 1
    have he := (Int.ediv_eq_iff_of_pos hn (x := -z) (y := -z / (n:ℤ))).mp rfl
    have hh : -z / (n:ℤ) * n ≠ -z := by
      intro heq
      apply hd
      exact ⟨-(-z/(n:ℤ)), by rw [mul_neg, mul_comm (n:ℤ), heq, neg_neg]⟩
    apply (Int.ediv_eq_iff_of_pos hn).mpr
    omega

theorem sign_power (k : ℤ) :
    el ((-1:ℤ)^k.natAbs) = negOne^k := by
  have en (n : ℕ) : el ((-1:ℤ)^n) = negOne^n := by
    induction n with
    | zero => simp [el]
    | succ n ih =>
      have hs : (-1:ℤ)^n = 1 ∨ (-1:ℤ)^n = -1 := by
        clear ih
        induction n with
        | zero => simp
        | succ m hm => rw [pow_succ]; rcases hm with he|he <;> simp [he]
      rw [pow_succ, ← el_mul hs (Or.inr rfl), ih, pow_succ]
      simp [el]
  cases k with
  | ofNat n => exact (en n).trans (zpow_natCast negOne n).symm
  | negSucc n =>
    change el ((-1:ℤ)^(n+1)) = negOne ^ (-(↑(n+1:ℕ):ℤ))
    rw [zpow_neg, zpow_natCast, ← en, el_inv]

/-- Short transition functions anticommute. -/
def vacuum (L : Fin 4 → ℕ) (u v : S.El) (e : Lien L) : S.El :=
  if e.2 = 0 ∧ e.1 0 = 0 then u else if e.2 = 1 ∧ e.1 1 = 0 then v else 1

def frame (L : Fin 4 → ℕ) (u v : S.El) (x : Cover) : S.El :=
  v ^ plafond (x 1) (L 1) * u ^ plafond (x 0) (L 0)

theorem swap_power {u v : S.El} (hu : v*u = u*(negOne*v)) (k : ℤ) :
    v*u^k = u^k * (el ((-1:ℤ)^k.natAbs) * v) := by
  have hc : Commute u negOne := (negOne_comm u).symm
  have he : MulAut.conj v u = u * negOne := by
    rw [MulAut.conj_apply, hu, ← mul_assoc, mul_inv_cancel_right]
  have hk := (map_zpow (MulAut.conj v) u k).symm
  rw [he, hc.mul_zpow, MulAut.conj_apply] at hk
  rw [sign_power, ← mul_assoc, hk, inv_mul_cancel_right]

omit [∀ i, NeZero (L i)] in
theorem mod_zero (x : Cover) (i : Axis) :
    modulo L x i = 0 ↔ (L i:ℤ) ∣ x i := ZMod.intCast_zmod_eq_zero_iff_dvd _ _

theorem frame_step {u v : S.El} (hu : v*u = u*(negOne*v)) (x : Cover) (i : Axis) :
    frame L u v (x + step i) = frame L u v x * relief false L (vacuum L u v) (x,i) := by
  fin_cases i
  · simp [frame, relief, signeZ, vacuum, mod_zero, plafond_add, el]
    split <;> simp [zpow_add, mul_assoc]
  · simp [frame, relief, signeZ, vacuum, mod_zero, plafond_add]
    by_cases h : (L 1:ℤ) ∣ x 1
    · simp [h, zpow_add, mul_assoc, swap_power hu]
    · simp [h, el]
  · simp [frame, relief, signeZ, vacuum, el]
  · simp [frame, relief, signeZ, vacuum, el]

theorem frame_vacuum {u v : S.El} (hu : v*u = u*(negOne*v)) :
    Lattice.gauge (frame L u v) (relief false L (vacuum L u v)) = 1 := by
  funext e
  rw [Lattice.gauge, frame_step hu]
  exact mul_inv_cancel _

end vacuum

section symmetry

open MeasureTheory
variable {L : Fin 4 → ℕ} [∀ i, NeZero (L i)] {V W : Lien L → S.El}
  {s : Bool} {g : Cover → S.El} {row : Rangs} {w C : ℝ}

theorem formes_eq (hw : 0 < w) (hb : ∀ q, Budget row w C q)
    (h : relief s L W = Lattice.gauge g (relief s L V)) (c : ℝ) :
    forme c row s L W = forme c row s L V := by
  unfold forme
  refine Finset.sum_congr rfl fun Y _ => Finset.sum_congr rfl fun q _ => ?_
  rw [← relief_face s V Y q, ← relief_face s W Y q, h, face_gauge, S.price_conj]
  simp_rw [ligne_gauge hw hb]

theorem sain_iff (h : relief s L W = Lattice.gauge g (relief s L V)) (ρ : ℝ) :
    W ∈ Sain s L ρ ↔ V ∈ Sain s L ρ := by
  simp only [Sain, Set.mem_setOf_eq]
  refine forall_congr' fun Y => forall_congr' fun q => ?_
  rw [← relief_face s V Y q, ← relief_face s W Y q, h, face_gauge, S.chord_conj]

def centre (L : Fin 4 → ℕ) (i : Axis) (e : Lien L) : S.El :=
  if e.2 = i ∧ e.1 i = 0 then negOne else 1

def centreGauge (L : Fin 4 → ℕ) (i : Axis) (x : Cover) : S.El :=
  negOne ^ plafond (x i) (L i)

theorem centreGauge_step (i j : Axis) (x : Cover) :
    centreGauge L i (x + step j) = centreGauge L i x * centre L i (modulo L x,j) := by
  by_cases h : j=i
  · subst j
    simp [centreGauge, centre, mod_zero, plafond_add]
    split <;> simp [zpow_add]
  · simp [centreGauge, centre, h, Ne.symm h]

theorem centre_relief (s : Bool) (V : Lien L → S.El) (i : Axis) :
    relief s L (centre L i * V) = Lattice.gauge (centreGauge L i) (relief s L V) := by
  funext e
  have hc : ∀ a : S.El, centreGauge L i e.1 * a = a * centreGauge L i e.1 := by
    intro a
    unfold centreGauge
    rw [← sign_power, el_comm]
  rw [Lattice.gauge, centreGauge_step, hc, mul_inv_rev]
  let a := relief s L V e
  have he : centre L i (modulo L e.1, e.2) = negOne ∨
      centre L i (modulo L e.1, e.2) = 1 := by unfold centre; split <;> simp
  change el _ * (centre L i (modulo L e.1,e.2) * V _) =
    a * centreGauge L i e.1 * ((centre L i (modulo L e.1,e.2))⁻¹ * (centreGauge L i e.1)⁻¹)
  rcases he with he|he
  · rw [he, show negOne⁻¹ = negOne from inv_eq_of_mul_eq_one_right negOne_sq,
      ← mul_assoc (a * _) negOne, mul_assoc a _ negOne, hc, ← mul_assoc a negOne, mul_inv_cancel_right]
    unfold a relief
    rw [mul_assoc, negOne_comm]
  · rw [he, one_mul, inv_one, one_mul, mul_inv_cancel_right]
    rfl

theorem centre_preserves (i : Axis) :
    MeasurePreserving (fun V => centre L i * V)
      (Measure.pi fun _ : Lien L => S.probHaar) (Measure.pi fun _ : Lien L => S.probHaar) :=
  measurePreserving_pi _ _ fun e => measurePreserving_mul_left S.probHaar (centre L i e)

end symmetry

#print axioms row_error
#print axioms expansion
#print axioms frame_vacuum
#print axioms centre_relief
end YM.Copies.L7.Dev
