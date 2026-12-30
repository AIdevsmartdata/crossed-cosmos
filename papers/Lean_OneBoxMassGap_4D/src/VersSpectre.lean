/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import ProjectionOS
import Thermique
import YM.Slice.Segment
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set OS Spec Extraction Word
open scoped NNReal Topology InnerProductSpace
variable {G : Gauge} {L : Register G} {C : Family G} {f : Extraction.Order}
  {S : Table C.book}

/-- The order on the two limits is part of the statement. -/
def Rows {X : Type} [TopologicalSpace X] (f : Extraction.Order)
    (u : ℕ → ℕ → X) (x : X) : Prop :=
  ∃ v : ℕ → X, (∀ᶠ k in atTop, Tendsto (fun j => u (f.mesh j) (f.per k)) atTop (𝓝 (v k))) ∧
    Tendsto v atTop (𝓝 x)

structure Sample (L : Register G) where
  n : ℕ
  labels : Fin n → L.Token
  test : Test n

def Sample.grid (C : Family G) (a : Sample C.book) (j p : ℕ) :=
  Extraction.Order.smears C j p a.labels a.test

def Sample.limit (S : Table L) (a : Sample L) :=
  a.test.applyTo (fun x => S.read x a.labels)

theorem sample_rows (H : f.Ordered C S) (a : Sample C.book) :
    Rows f (Sample.grid C a) (a.limit S) := by
  obtain ⟨ht,v,hv,h⟩ := H.reads a.n a.labels a.test
  exact ⟨fun k => v (f.per k), ht.mono (fun k hk => hv _ hk), h⟩

/-- K can be a polynomial in any finite collection of smeared moments,
including products of several means for the centering. -/
structure Moment (L : Register G) where
  size : ℕ
  args : Fin size → Sample L
  read : (Fin size → ℂ) → ℝ
  cont : Continuous read

def Moment.grid (C : Family G) (a : Moment C.book) (j p : ℕ) :=
  a.read (fun i => Sample.grid C (a.args i) j p)

theorem moment_rows (H : f.Ordered C S) (a : Moment C.book) :
    Rows f (Moment.grid C a) (a.read (fun i => (a.args i).limit S)) := by
  choose v hv ht using fun i => sample_rows H (a.args i)
  refine ⟨fun k => a.read (fun i => v i k), ?_, a.cont.continuousAt.tendsto.comp
    (show Tendsto (fun k i => v i k) atTop (𝓝 _) from tendsto_pi_nhds.mpr ht)⟩
  filter_upwards [eventually_all.mpr hv] with k hk
  exact a.cont.continuousAt.tendsto.comp (show Tendsto
    (fun j i => Sample.grid C (a.args i) (f.mesh j) (f.per k)) atTop
      (𝓝 (fun i => v i k)) from tendsto_pi_nhds.mpr hk)

def cov (x y : ℂ) := x.re - ‖y‖^2

lemma cov_tendsto {a b : ℕ → ℂ} {x y : ℂ}
    (ha : Tendsto a atTop (𝓝 x)) (hb : Tendsto b atTop (𝓝 y)) :
    Tendsto (fun j => cov (a j) (b j)) atTop (𝓝 (cov x y)) :=
  (Complex.continuous_re.continuousAt.tendsto.comp ha).sub (hb.norm.pow 2)

def pairGrid (C : Family G) (p u : Sample C.book) (j k : ℕ) :=
  cov (Sample.grid C p j k) (Sample.grid C u j k)

lemma pair_rows (H : f.Ordered C S) (p u : Sample C.book) :
    Rows f (pairGrid C p u) (cov (p.limit S) (u.limit S)) := by
  obtain ⟨x,hx,ht⟩ := sample_rows H p
  obtain ⟨y,hy,hu⟩ := sample_rows H u
  exact ⟨fun k => cov (x k) (y k), (hx.and hy).mono fun _ h => cov_tendsto h.1 h.2,
    cov_tendsto ht hu⟩

/-- Joint tests. This permits tensor products of separated bumps and their
reflections, with the original word order on the tuple. -/
structure Peaks (w : L.Word) where
  test : ℕ → Test w.length
  mass (i : ℕ) : (∫ x, test i x) = 1
  norm (i : ℕ) : (∫ x, ‖test i x‖) = 1
  shrink (r : ℝ) : 0 < r → ∀ᶠ i in atTop, ∀ x, test i x ≠ 0 → dist x (positions w) < r

def Peaks.sample {w : L.Word} (u : Peaks w) (i : ℕ) : Sample L :=
  ⟨_,tokens w,u.test i⟩

lemma Peaks.tendsto {Z : Table L} (h : Z.Smooth) {w : L.Word} (hw : distinct w)
    (u : Peaks w) :
    Tendsto (fun i => (u.sample i).limit Z) atTop (𝓝 (Z.expect w)) := by
  let K := fun x => Z.read x (tokens w)
  have hc : ContinuousOn K (conf _) := (Z.smooth_read h _).continuousOn
  have ha := (hc _ hw).continuousAt ((conf_open _).mem_nhds hw)
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  obtain ⟨r, hr, hδ⟩ := Metric.continuousAt_iff.mp ha (ε/2) (by linarith)
  filter_upwards [u.shrink r hr] with i hi
  let t := u.test i
  have ht : Integrable (fun x => t x) volume :=
    t.continuous.integrable_of_hasCompactSupport t.hasCompactSupport
  let a := K (positions w)
  change dist (∫ x, t x * K x) a < ε
  rw [dist_eq_norm]
  calc
    _ = ‖∫ x, (t x * K x - t x * a)‖ := by
      rw [integral_sub (t.smearing hc) (ht.mul_const _), integral_mul_const, u.mass i,one_mul]
    _ ≤ ∫ x, ‖t x * K x - t x * a‖ := norm_integral_le_integral_norm _
    _ ≤ ∫ x, ‖t x‖ * (ε/2) := by
      apply integral_mono ((t.smearing hc).sub (ht.mul_const _)).norm (ht.norm.mul_const _)
      intro x
      change ‖t x * K x - t x * a‖ ≤ ‖t x‖ * (ε/2)
      rw [← mul_sub,norm_mul]
      by_cases hx : t x = 0
      · simp [hx]
      exact mul_le_mul_of_nonneg_left (by rw [← dist_eq_norm]; exact (hδ (hi x hx)).le) (norm_nonneg _)
    _ < ε := by rw [integral_mul_const,u.norm i,one_mul]; linarith

def defect (C : Family G) (m : ℝ) (p : ℕ) :=
  ((4:ℝ)/9)^3 * Real.exp (-(m * ((C.S.period p).val : ℝ)))

lemma defect_zero (f : Extraction.Order) (C : Family G) {m : ℝ} (hm : 0 < m) :
    Tendsto (fun k => defect C m (f.per k)) atTop (𝓝 0) := by
  have ht : Tendsto (fun k => ((C.S.period (f.per k)).val : ℝ)) atTop atTop :=
    tendsto_natCast_atTop_atTop.comp (C.S.period_strict.tendsto_atTop.comp f.per.cofinal)
  simpa only [defect,Function.comp_apply,mul_zero] using
    (Real.tendsto_exp_neg_atTop_nhds_zero.comp (ht.const_mul_atTop hm)).const_mul (((4:ℝ)/9)^3)


/-- What the finite thermal calculation still needs for one lattice packet.
A and v are unit kernel vectors, F is column evaluation at the vacuum.
The measured inputs a,b,k are specified by the public lattice smears below. -/
structure Columns (a b k e q : ℝ) where
  H : Hilbert
  E : Hilbert
  T : H →L[ℂ] H
  ψ : H
  r : ℝ
  s : ℕ
  gap : Thermal.Gap T ψ r
  rate : r^s ≤ q
  A : E
  v : E
  hA : ‖A‖ = 1
  hv : ‖v‖ = 1
  F : E →L[ℂ] H
  contraction : ∀ B, ‖F B‖ ≤ ‖B‖
  pairing : ∀ B, inner ℂ ψ (F B) = inner ℂ v B
  U : E
  Y : E
  X : H →L[ℂ] H
  d : ℕ
  column : F (Thermal.rem A U) = (inner ℂ v A) • X ψ
  second : F Y = (T^d) (X.adjoint ((T^s) (F (Thermal.rem A U))))
  Z : ℝ
  lower : 1 ≤ Z
  excess : Z - 1 ≤ e
  weight : ‖inner ℂ v A‖^2 = Z⁻¹
  pair : a = (inner ℂ A Y).re
  base : b = ‖Thermal.rem A U‖^2
  four : k = ‖Y‖^2

/-- Taking the positive part avoids any separate finite-lattice positivity requirement. -/
lemma Columns.estimate {a b k e q : ℝ} (D : Columns a b k e q) (hq₀ : 0 ≤ q) (hq : q ≤ 1) :
    0 ≤ b ∧ 0 ≤ k ∧ 0 ≤ max a 0 ∧ max a 0 ≤ (q + (1-q)*e)*b + Real.sqrt (e*k) := by
  have hb : 0 ≤ b := D.base.symm ▸ sq_nonneg _
  have hk : 0 ≤ k := D.four.symm ▸ sq_nonneg _
  refine ⟨hb,hk,le_max_right _ _,max_le ?_ ?positive⟩
  case positive =>
    have hp : 0 ≤ e := (sub_nonneg.mpr D.lower).trans D.excess
    exact add_nonneg (mul_nonneg (add_nonneg hq₀
      (mul_nonneg (sub_nonneg.mpr hq) hp)) hb) (Real.sqrt_nonneg _)
  have he := Thermal.defect_le D.lower D.excess D.weight
  simp only [D.pair,D.base,D.four]
  refine (Thermal.column_bound D.gap D.rate hq D.hA D.hv D.F D.contraction D.pairing
    D.U D.Y D.X D.d D.column D.second).trans ?_
  exact add_le_add (mul_le_mul_of_nonneg_right
    (add_le_add_right (mul_le_mul_of_nonneg_left he (sub_nonneg.mpr hq)) _) (sq_nonneg _))
    (Real.sqrt_le_sqrt (mul_le_mul_of_nonneg_right he (sq_nonneg _)))

lemma two_limits {u v w : ℕ → ℕ → ℝ} {a b k m q : ℝ} (hm : 0 < m) (hq₀ : 0 ≤ q) (hq : q ≤ 1)
    (hu : Rows f u a) (hv : Rows f v b) (hw : Rows f w k)
    (hf : ∃ᶠ i in atTop, ∃ᶠ j in atTop, Nonempty (Columns
      (u (f.mesh j) (f.per i)) (v (f.mesh j) (f.per i))
      (w (f.mesh j) (f.per i)) (defect C m (f.per i)) q)) :
    a ≤ q*b := by
  obtain ⟨x,hx,hx'⟩ := hu
  obtain ⟨y,hy,hy'⟩ := hv
  obtain ⟨z,hz,hz'⟩ := hw
  refine (le_max_left a 0).trans (Thermal.volume_limit
    (hx'.max (tendsto_const_nhds (x:=(0:ℝ)))) hy' hz' (defect_zero f C hm) ?_).2
  refine (hf.and_eventually (hx.and (hy.and hz))).mono ?_
  rintro i ⟨hr,ha,hb,hk⟩
  refine Thermal.row_limit (ε := fun _ => defect C m (f.per i)) hq (ha.max (tendsto_const_nhds (x:=(0:ℝ)))) hb hk ?_
  exact hr.mono fun _ h => ⟨le_rfl, h.some.estimate hq₀ hq⟩

def joined (w : Future L timeAxis) (n : ℕ) : L.Word :=
  reflect w.val timeAxis ++ (travel w n).val

def Success (f : Extraction.Order) (box : ℕ → ℕ → Prop) : Prop :=
  ∃ᶠ i in atTop, ∃ᶠ j in atTop, box (f.mesh j) (f.per i)

/-- The only packet input is a finite-volume statement. In particular no
limit of a fourth moment is required of the caller. -/
def Packets (C : Family G) (f : Extraction.Order) (m : ℝ)
    (box : ℕ → ℕ → Prop) : Prop :=
  ∀ (w : Future C.book timeAxis) (n : ℕ),
  ∃ (u : Peaks w.val) (p : Peaks (joined w n)) (z : Peaks (joined w 0)),
  ∀ᶠ i in atTop, ∃ K : Moment C.book, f.late fun j k => box j k →
    Nonempty (Columns (pairGrid C (p.sample i) (u.sample i) j k)
      (pairGrid C (z.sample i) (u.sample i) j k)
      (Moment.grid C K j k) (defect C m k) (Real.exp (-(n:ℝ)*m)))

theorem decay_of_packets {box : ℕ → ℕ → Prop} {m : ℝ}
    (hm : 0 < m) (H : f.Ordered C S) (hs : S.Smooth)
    (hb : Success f box) (h : Packets C f m box) : Decay S m := by
  intro w
  refine ⟨cov (S.expect (joined w 0)) (S.expect w.val), fun n => ?_⟩
  obtain ⟨u,p,z,hp⟩ := h w n
  let q := Real.exp (-(n:ℝ)*m)
  have hq : q ≤ 1 := Real.exp_le_one_iff.mpr
    (mul_nonpos_of_nonpos_of_nonneg (by simp) hm.le)
  have hw (n : ℕ) : distinct (joined w n) := twoSides w.property (travel w n).property
  have ht := u.tendsto hs w.property.1
  rw [mul_comm _ (Real.exp _)]
  refine le_of_tendsto_of_tendsto (cov_tendsto (p.tendsto hs (hw n)) ht)
    ((cov_tendsto (z.tendsto hs (hw 0)) ht).const_mul q) ?_
  filter_upwards [hp] with i hi
  obtain ⟨K,hK⟩ := hi
  refine (two_limits (C:=C) hm (Real.exp_pos _).le hq (pair_rows H (p.sample i) (u.sample i))
    (pair_rows H (z.sample i) (u.sample i)) (moment_rows H K) ?_)
  unfold Success at hb
  unfold Extraction.Order.late at hK
  exact (hb.and_eventually hK).mono fun _ he =>
    (he.1.and_eventually he.2).mono fun _ hj => hj.2 hj.1

theorem spectrum_of_packets {box : ℕ → ℕ → Prop} {m : ℝ}
    (F : Final C f S) (hm : 0 < m)
    (H : (Extraction.Order.mk .full f.per).Ordered C S)
    (hb : Success ⟨.full,f.per⟩ box) (h : Packets C ⟨.full,f.per⟩ m box) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band m) = 0 :=
  spectral F hm (decay_of_packets hm H F.room.kernel.smooth hb h)

#print axioms decay_of_packets
#print axioms spectrum_of_packets

/-- The diagonal of the public slab kernel with both ends glued.
There are t+1 steps, with unit insertion. -/
def rectangle (G : Gauge) (β : ℝ) (l : Lattice.Side) (t : ℕ) : ℝ :=
  (∫ x : Slice.Leaf G timeAxis l,
    Slice.testB β (fun _ : Slice.Sequence t G timeAxis l => (1:ℂ)) x x
      ∂Slice.trans l G timeAxis).re

/-- B on the public sequence, parametrized by n = 4*(t+1). -/
def Box (C : Family G) (b j p : ℕ) : Prop :=
  ∃ t : ℕ, 4*(t+1) ≤ 2*b*(C.S.denominator j).val ∧
    let l : Lattice.Side := ⟨8*(t+1),by positivity⟩
    rectangle G (C.beta j p) l (6*t+5) ^ 4 ≤
      1.01402 * rectangle G (C.beta j p) l (8*t+7) ^ 3

def mass (b : ℕ) : ℝ := 1/(10*(b:ℝ))

/-- Success on the chosen periods before refinement suffices, even if
the refinement skips all the successful mesh indices. -/
theorem spectrum_of_boxes {o g : Extraction.Order} (F : Final C (o.refine g) S)
    (H : (Extraction.Order.mk .full (o.refine g).per).Ordered C S)
    {b : ℕ} (hb : 0 < b)
    (hs : ∀ᶠ i in atTop, ∃ᶠ j in atTop, Box C b j (o.per i))
    (h : Packets C ⟨.full,(o.refine g).per⟩ (mass b) (Box C b)) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band (mass b)) = 0 := by
  apply spectrum_of_packets F (by unfold mass; positivity) H _ h
  exact (g.per.cofinal.eventually hs).frequently

#print axioms spectrum_of_boxes
end YM.OSGap
