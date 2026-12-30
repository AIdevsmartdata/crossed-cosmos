/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import YM.Next.BOUNDARY.Stage
import YM.Spec.Closed
import YM.Heat.Lift

noncomputable section
namespace YM.OSGap
open Boundary.Probe MeasureTheory Filter Set OS Spectral Boundary Next.BOUNDARY Spec
open scoped NNReal Topology InnerProductSpace

def low (m : ℝ) := {p : E4 | p timeAxis < m}
def band (m : ℝ) := {p : E4 | 0 < p timeAxis ∧ p timeAxis < m}
def zero := {p : E4 | p timeAxis = 0}
lemma low_m (m) : MeasurableSet (low m) :=
  (isOpen_lt Mink.clock_cont continuous_const).measurableSet
lemma band_m (m) : MeasurableSet (band m) :=
  (isOpen_lt continuous_const Mink.clock_cont).measurableSet.inter (low_m m)
lemma zero_m : MeasurableSet zero := (isClosed_eq Mink.clock_cont continuous_const).measurableSet

def weight (n : ℕ) (p : E4) := Real.exp (-(n:ℝ)*p timeAxis)
lemma integral_weight (μ : Measure E4) [IsFiniteMeasure μ]
    (hp : ∀ᵐ p ∂μ, 0 ≤ p timeAxis) (n : ℕ) : Integrable (weight n) μ := by
  refine (integrable_const (1:ℝ)).mono' (show Continuous (weight n) from by
    unfold weight; fun_prop).aestronglyMeasurable ?_
  filter_upwards [hp] with p h
  rw [Real.norm_eq_abs, weight, abs_of_nonneg (Real.exp_pos _).le, Real.exp_le_one_iff]
  exact mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr (by positivity)) h

lemma no_low {μ : Measure E4} [IsFiniteMeasure μ] {m C : ℝ}
    (hp : ∀ᵐ p ∂μ, 0 ≤ p timeAxis)
    (h : ∀ n : ℕ, (∫ p, weight n p ∂μ) ≤ C * Real.exp (-(n:ℝ)*m)) :
    μ (low m) = 0 := by
  have hc (a : ℝ) (ha : a < m) : μ (low a) = 0 := by
    have H (n : ℕ) : μ.real (low a) ≤ C * Real.exp (a-m)^n := by
      have hw := integral_weight μ hp n
      have hl : μ.real (low a) * Real.exp (-(n:ℝ)*a) ≤ ∫ p, weight n p ∂μ := by
        have hI : (∫ _ in low a, Real.exp (-(n:ℝ)*a) ∂μ) =
            μ.real (low a) * Real.exp (-(n:ℝ)*a) := by simp
        rw [← hI]
        refine le_trans ?_ (setIntegral_le_integral (s:=low a) hw
          (ae_of_all _ fun p => (Real.exp_pos _).le))
        apply integral_mono_ae (integrable_const _) hw.integrableOn
        filter_upwards [ae_restrict_mem (μ:=μ) (low_m a)] with p hpa
        exact Real.exp_le_exp.mpr (mul_le_mul_of_nonpos_left
          (show p timeAxis < a from hpa).le (by simp))
      apply (mul_le_mul_iff_of_pos_right (Real.exp_pos (-(n:ℝ)*a))).mp
      refine (hl.trans (h n)).trans_eq ?_
      rw [← Real.exp_nat_mul, mul_assoc, ← Real.exp_add]
      congr 2
      ring
    have ht := (tendsto_pow_atTop_nhds_zero_of_lt_one (Real.exp_pos (a-m)).le
      (Real.exp_lt_one_iff.mpr (sub_neg.mpr ha))).const_mul C
    rw [← measureReal_eq_zero_iff (measure_ne_top μ _)]
    exact le_antisymm (by simpa using le_of_tendsto_of_tendsto tendsto_const_nhds ht (Eventually.of_forall H)) measureReal_nonneg
  have hr : ∀ᵐ p ∂μ, ∀ a : ℚ, (a:ℝ) < m → ¬ p timeAxis < (a:ℝ) := by
    apply ae_all_iff.mpr
    intro a
    by_cases ha : (a:ℝ) < m
    · have he : ∀ᵐ p ∂μ, p ∉ low a := ae_iff.mpr (by simpa using hc a ha)
      exact he.mono fun _ h _ => h
    · exact ae_of_all _ fun _ h => (ha h).elim
  have hx : ∀ᵐ p ∂μ, p ∉ low m := by
    filter_upwards [hr] with p hq hp'
    obtain ⟨a,ha,hb⟩ := exists_rat_btwn (show p timeAxis < m from hp')
    exact hq a hb ha
  simpa using ae_iff.mp hx

-- The following identity specializes the heat calculation of
-- YM/EveryPhase/Projection.lean to integer times.
lemma heat {H : Hilbert} (T : OS.Semigroup H timeAxis) (x : H) (n : ℕ) :
    (inner ℂ x (T.E n x)).re = ∫ p, weight n p ∂T.ℚmeasure.diagonal x := by
  have hd : T.J 0 x x (Complex.I * ↑(n:ℝ))=inner ℂ x (T.E n x) := by
    unfold OS.Semigroup.J Semigroup.ray
    simp [Complex.mul_re,Complex.mul_im,T.birth,T.unit.origin]
  have he : inner ℂ x (T.E n x) =
      (↑(∫ p, weight n p ∂T.ℚmeasure.diagonal x) : ℂ) := by
    rw [← hd, T.heat 0 x (by simp [Paley.high]), ← integral_complex_ofReal]
    apply integral_congr_ae; filter_upwards with p
    rw [plane_zero, one_mul, show (((p timeAxis):ℂ)*(Complex.I*↑(n:ℝ)))*Complex.I=
      ↑(-(n:ℝ)*p timeAxis) from by push_cast; ring_nf; simp]
    exact (Complex.ofReal_exp _).symm
  rw [he, Complex.ofReal_re]

lemma fixed_zero {H : Hilbert} (T : OS.Semigroup H timeAxis) (x : H)
    (hx : x ∈ T.ground) : T.ℚmeasure.region zero x = x := by
  let μ := T.ℚmeasure.diagonal x
  have hp := T.bright x
  have h1 : (∫ p, weight 1 p ∂μ) = ‖x‖^2 := by
    rw [← heat, (T.fixed x).mp hx, inner_self_eq_norm_sq_to_K]
    change (((‖x‖:ℝ):ℂ)^2).re = _
    rw [← Complex.ofReal_pow, Complex.ofReal_re]
  have h0 : μ.real univ = ‖x‖^2 := by
    unfold μ
    rw [T.ℚmeasure.same MeasurableSet.univ,T.ℚmeasure.all]
    rfl
  have hn : ∀ᵐ p ∂μ, 0 ≤ (1:ℝ) - weight 1 p := by
    filter_upwards [hp] with p h
    exact sub_nonneg.mpr (Real.exp_le_one_iff.mpr (by simp [h]))
  have hi := integral_weight μ hp 1
  have hZ : (∫ p, 1 - weight 1 p ∂μ) = 0 := by
    rw [integral_sub (integrable_const _) hi, h1, integral_const, smul_eq_mul, mul_one,h0,sub_self]
  have hae := (integral_eq_zero_iff_of_nonneg_ae hn ((integrable_const _).sub hi)).mp hZ
  have hm : μ zero = μ univ := by
    apply measure_congr
    filter_upwards [hae] with p h
    have hz : p timeAxis = 0 := by
      have hh := (sub_eq_zero.mp h).symm
      simpa [weight,Real.exp_eq_one_iff] using hh
    exact propext ⟨fun _ => trivial,fun _ => hz⟩
  have hμ : μ.real zero = ‖x‖^2 := by rw [Measure.real,hm]; exact h0
  have hs : ‖T.ℚmeasure.region zero x‖^2 = ‖x‖^2 :=
    (T.ℚmeasure.same zero_m x).symm.trans hμ
  have he : inner ℂ x (T.ℚmeasure.region zero x) = (↑(‖x‖^2):ℂ) := by
    rw [← T.ℚmeasure.at_pair zero_m,hμ]
  symm
  apply sub_eq_zero.mp
  apply norm_eq_zero.mp
  apply sq_eq_zero_iff.mp
  rw [norm_sub_sq (𝕜 := ℂ), hs, he,
    show ∀ z : ℂ, RCLike.re z = z.re from fun _ => rfl, Complex.ofReal_re]
  ring

variable {G : Gauge} {L : Register G} {S : Table L}

def Decay (S : Table L) (m : ℝ) : Prop :=
  ∀ w : Future L timeAxis, ∃ C : ℝ, ∀ n : ℕ,
    (S.gram timeAxis w.val (travel w n).val).re - ‖S.expect w.val‖^2 ≤
      C * Real.exp (-(n:ℝ)*m)

lemma centered {H : Hilbert} (T : OS.Semigroup H timeAxis) {Ω : H}
    (hu : ‖Ω‖ = 1) (hf : Ω ∈ T.ground) (x : H) (n : ℕ) :
    (inner ℂ (x - inner ℂ Ω x • Ω) (T.E n (x - inner ℂ Ω x • Ω))).re =
      (inner ℂ x (T.E n x)).re - ‖inner ℂ Ω x‖^2 := by
  have he : inner ℂ Ω (T.E n (x - inner ℂ Ω x • Ω)) = 0 := by
    rw [← T.swing,(T.fixed Ω).mp hf]
    rw [inner_sub_right,inner_smul_right,inner_self_eq_norm_sq_to_K,hu]; simp
  rw [inner_sub_left, inner_smul_left,he,mul_zero,sub_zero,map_sub,map_smul,
    (T.fixed Ω).mp hf,inner_sub_right,inner_smul_right, ← inner_conj_symm x Ω,
    Complex.mul_conj,Complex.normSq_eq_norm_sq,Complex.sub_re,Complex.ofReal_re]

lemma os_projection (V : Chamber S timeAxis) (hS : S.Hierarchy)
    {m : ℝ} (hm : 0 < m) (h : Decay S m) :
    V.flow.ℚmeasure.region zero = (innerSL ℂ V.omega).smulRight V.omega ∧
    V.flow.ℚmeasure.region (band m) = 0 := by
  let Q := V.flow.ℚmeasure
  have hv := fixed_zero V.flow V.omega V.omega0.property
  have hb : Q.region (band m) V.omega = 0 := by
    have e : band m ∩ zero = ∅ := by
      ext p
      simp only [band,zero,mem_inter_iff,mem_setOf_eq,notMem_empty,iff_false]
      rintro ⟨⟨hp,_⟩,hp'⟩
      exact hp.ne hp'.symm
    rw [← hv, ← ContinuousLinearMap.comp_apply, Q.joins (band_m m) zero_m,e,Q.none]
    rfl
  have kill (w : Future L timeAxis) (B : Set E4) (hB : MeasurableSet B)
      (hs : B ⊆ low m) :
      Q.region B (V.GNS.plant w) = inner ℂ V.omega (V.GNS.plant w) • Q.region B V.omega := by
    let x := V.GNS.plant w
    let y := x - inner ℂ V.omega x • V.omega
    obtain ⟨C,hC⟩ := h w
    have hx : inner ℂ V.omega x = S.expect w.val := by
      unfold x Chamber.omega
      rw [V.GNS.measure]
      rfl
    have hn : Q.diagonal y (low m) = 0 := by
      apply no_low (C:=C) (V.flow.bright y)
      intro n
      unfold y
      rw [← heat, centered V.flow (Ω:=V.omega) (nil_norm V.GNS hS.laws) V.omega0.property, hx]
      unfold x
      rw [← V.atBirth, V.GNS.measure]
      exact hC n
    have hy := (Q.null_pair hB y).mp (measure_mono_null hs hn)
    unfold y x at hy
    rwa [map_sub,map_smul,sub_eq_zero] at hy
  constructor
  · apply Kernel.Gram.by_bud V.GNS
    intro w
    have hw := kill w zero zero_m (fun p hp => (show p timeAxis = 0 from hp).trans_lt hm)
    rw [hv] at hw
    exact hw
  · apply Kernel.Gram.by_bud V.GNS
    intro w
    have hw := kill w (band m) (band_m m) (fun _ hp => hp.2)
    rw [hb,smul_zero] at hw
    exact hw

theorem simple (V : Chamber S timeAxis) (hS : S.Hierarchy)
    {m : ℝ} (hm : 0 < m) (h : Decay S m) : V.UniqueHeat := by
  intro x
  have he := fixed_zero V.flow x.val x.property
  rw [(os_projection V hS hm h).1] at he
  exact ⟨inner ℂ V.omega x.val, Subtype.ext he⟩

lemma scalar_action (V : Chamber S timeAxis) (hS : S.Hierarchy) (h : V.UniqueHeat)
    (A : Spread V) (P : A.algebra) :
    P = (inner ℂ V.omega0 (P.val V.omega0)) • (1 : A.algebra) := by
  obtain ⟨a,ha⟩ := h (P.val V.omega0)
  rw [← ha,inner_smul_right,inner_self_eq_norm_sq_to_K,
    show ‖V.omega0‖ = 1 from nil_norm V.GNS hS.laws]
  simp only [one_pow,mul_one,RCLike.ofReal_one]
  apply Subtype.ext
  ext1 x
  obtain ⟨b,rfl⟩ := h x
  change P.val (b • V.omega0) = a • b • V.omega0
  rw [map_smul,← ha,smul_comm]

variable {C : Family G} {f : Extraction.Order} {Z : Table C.book}
theorem phases (F : Final C f Z) {m : ℝ} (hm : 0 < m) (h : Decay Z m)
    (i : F.α.space.X) (w : C.book.Word) (hw : Word.distinct w) :
    (F.α.ensemble i).expect w = Z.expect w := by
  obtain ⟨u,d,hd⟩ := Spread.Resolution.place_exists hw
  have hs := simple F.α.room F.room.kernel hm h
  have he := scalar_action F.α.room F.room.kernel hs F.α.unselected
    (F.α.unselected.slot _ _ hd)
  rw [F.α.unselected.insertValue _ d hd, invariance F.room.kernel.translations hw] at he
  rw [F.phase.phase.chosen i w hw u d hd,he,Algebra.smul_def,mul_one]
  exact (F.α.space.character i).toAlgHom.commutes _

lemma phase_decay (F : Final C f Z) {m : ℝ} (hm : 0 < m) (h : Decay Z m)
    (i : F.α.space.X) : Decay (F.α.ensemble i) m := by
  intro w
  obtain ⟨c,hc⟩ := h w
  refine ⟨c,fun n => ?_⟩
  unfold Table.gram
  rw [phases F hm h i _ (Word.twoSides w.property (travel w n).property),
    phases F hm h i _ w.property.1]
  exact hc n

theorem spectral (F : Final C f Z) {m : ℝ} (hm : 0 < m) (h : Decay Z m) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x = inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band m) = 0 := by
  have H := F.realization.qt
  have core : FieldCore F.A.world F.sector.turns F.room.kernel.spin F.action :=
    ⟨H.induced,H.letters,H.total,H.adj,H.meets,H.localPairs,H.faithful,H.covariance,H.spectral,H.forward⟩
  have hb := (YM.Next.BOUNDARY.both (s:=F.room) F.phase H.letters F.realization.allWorld F.realization.chosen).2
  obtain ⟨_,U,hu,_⟩ := hb.attachments F.action core
  have hi : Function.Injective U :=
    (⟨U.toLinearMap,hu.acts.scale⟩ : F.action.operators.H →ₗᵢ[ℂ] F.α.leaps.H).injective
  obtain ⟨hz,hb'⟩ := os_projection F.α.leaps (F.phase.phase.states _) hm (phase_decay F hm h _)
  constructor
  · intro x
    apply hi
    rw [hu.projections core _ zero_m,hz,map_smul,hu.acts.start]
    change inner ℂ F.α.leaps.omega (U x) • F.α.leaps.omega = _
    have he : inner ℂ F.α.leaps.omega (U x) = inner ℂ F.action.operators.vacuum x := by
      rw [← hu.acts.start]
      exact (⟨U.toLinearMap,hu.acts.scale⟩ : F.action.operators.H →ₗᵢ[ℂ] F.α.leaps.H).inner_map_map _ _
    rw [he]
  · ext1 x
    apply hi
    rw [hu.projections core _ (band_m m),hb']
    exact (map_zero U).symm

#print axioms spectral
#print axioms phases
end YM.OSGap
