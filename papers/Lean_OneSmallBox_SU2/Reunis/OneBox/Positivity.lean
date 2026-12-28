/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Haar3

/-!
# Gram kernels and the positivity of the transfer form

Copied without change of the code from the file `SmallBoxSU2D4.lean` (lines 18591 to 19419) of an earlier deposit of the same depositor, doi 10.5281/zenodo.25628341, Apache-2.0. The main result used here is
`HaarPos.wilson_transfer_haar_nonneg`: for `β ≥ 0`, any finite graph and any bounded measurable weight `w` of the slice, the quadratic form of the kernel
`w(U) (∫ ∏ exp (β Re (U_l (g V)_l⁻¹)) dg) w(V)` is nonnegative on integrable functions.
-/

-- ===== Part: Gram kernels =====
section
noncomputable section

open MeasureTheory

namespace HaarPos

open Filter
open scoped BigOperators Topology

private def gramValue {X ι : Type*} [Fintype ι]
    (x : X → ι → ℝ) (p : X × X) : ℝ :=
  ∑ i, x p.1 i * x p.2 i

private def gramBound (ι : Type*) [Fintype ι] (R : ℝ) : ℝ :=
  (Fintype.card ι : ℝ) * (|R| * |R|)

private theorem gram_abs_sum_le {I : Type*} (s : Finset I) (u : I → ℝ) :
    |∑ i ∈ s, u i| ≤ ∑ i ∈ s, |u i| := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
      simp only [Finset.sum_insert hi]
      exact (abs_add_le _ _).trans (add_le_add (le_refl _) ih)

private theorem gram_value_bound {X ι : Type*} [Fintype ι]
    (x : X → ι → ℝ) (R : ℝ) (hR : ∀ a i, |x a i| ≤ R) (p : X × X) :
    |gramValue x p| ≤ gramBound ι R := by
  classical
  calc
    |gramValue x p| ≤ ∑ i, |x p.1 i * x p.2 i| :=
      gram_abs_sum_le Finset.univ _
    _ ≤ ∑ _i : ι, (|R| * |R|) := by
      refine Finset.sum_le_sum fun i _ => ?_
      rw [abs_mul]
      exact mul_le_mul ((hR p.1 i).trans (le_abs_self R))
        ((hR p.2 i).trans (le_abs_self R)) (abs_nonneg _) (abs_nonneg _)
    _ = gramBound ι R := by
      simp [gramBound, Finset.sum_const, nsmul_eq_mul]

private theorem gram_scaled_bound {X ι : Type*} [Fintype ι]
    (x : X → ι → ℝ) (R : ℝ) (hR : ∀ a i, |x a i| ≤ R)
    (β : ℝ) (hβ : 0 ≤ β) (p : X × X) :
    |β * gramValue x p| ≤ β * gramBound ι R := by
  rw [abs_mul, abs_of_nonneg hβ]
  exact mul_le_mul_of_nonneg_left (gram_value_bound x R hR p) hβ

private theorem gram_measurable_sum {Y I : Type*} [MeasurableSpace Y]
    (s : Finset I) (u : I → Y → ℝ) (hu : ∀ i, Measurable (u i)) :
    Measurable (fun y => ∑ i ∈ s, u i y) := by
  classical
  induction s using Finset.induction_on with
  | empty =>
      simpa only [Finset.sum_empty] using
        (measurable_const : Measurable (fun _ : Y => (0 : ℝ)))
  | @insert i s hi ih =>
      simp only [Finset.sum_insert hi]
      change Measurable (u i + (fun y => ∑ j ∈ s, u j y))
      exact (hu i).add ih

private theorem gram_measurable_pow {Y : Type*} [MeasurableSpace Y]
    {u : Y → ℝ} (hu : Measurable u) (k : ℕ) :
    Measurable (fun y => u y ^ k) := by
  induction k with
  | zero =>
      simpa only [pow_zero] using
        (measurable_const : Measurable (fun _ : Y => (1 : ℝ)))
  | succ k ih =>
      simp only [pow_succ]
      change Measurable ((fun y => u y ^ k) * u)
      exact ih.mul hu

private theorem gram_value_measurable {X ι : Type*} [MeasurableSpace X] [Fintype ι]
    (x : X → ι → ℝ) (hx : ∀ i, Measurable fun a => x a i) :
    Measurable (gramValue x) := by
  exact gram_measurable_sum Finset.univ (fun i (p : X × X) => x p.1 i * x p.2 i)
    (fun i => ((hx i).comp measurable_fst).mul ((hx i).comp measurable_snd))

private theorem gram_mul_bdd {Y : Type*} [MeasurableSpace Y]
    {ν : Measure Y} {g h : Y → ℝ} (hg : Integrable g ν)
    (hh : Measurable h) (C : ℝ) (hC : ∀ y, |h y| ≤ C) :
    Integrable (fun y => g y * h y) ν := by
  exact hg.mul_bdd hh.aestronglyMeasurable
    (Filter.Eventually.of_forall fun y => by simpa only [Real.norm_eq_abs] using hC y)

private theorem gram_integral_sum {Y I : Type*} [MeasurableSpace Y] {ν : Measure Y}
    (s : Finset I) (u : I → Y → ℝ) (hu : ∀ i, Integrable (u i) ν) :
    Integrable (fun y => ∑ i ∈ s, u i y) ν ∧
      (∫ y, (∑ i ∈ s, u i y) ∂ν) = ∑ i ∈ s, ∫ y, u i y ∂ν := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
      simp only [Finset.sum_insert hi]
      refine ⟨(hu i).add ih.1, ?_⟩
      rw [integral_add (hu i) ih.1, ih.2]

private theorem gram_integral_const_mul {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) (c : ℝ) (u : Y → ℝ) :
    (∫ y, c * u y ∂ν) = c * (∫ y, u y ∂ν) := by
  exact integral_const_mul c u

private theorem gram_moment_integrable {X ι : Type*} [MeasurableSpace X] [Fintype ι]
    (μ : Measure X) [IsFiniteMeasure μ]
    (x : X → ι → ℝ) (hx : ∀ i, Measurable fun a => x a i)
    (R : ℝ) (hR : ∀ a i, |x a i| ≤ R)
    (k : ℕ) (g : X → ℝ) (hg : Integrable g μ) :
    Integrable (fun p : X × X => g p.1 * g p.2 * gramValue x p ^ k) (μ.prod μ) := by
  refine gram_mul_bdd (hg.mul_prod hg)
    (gram_measurable_pow (gram_value_measurable x hx) k) (gramBound ι R ^ k) ?_
  intro p
  rw [abs_pow]
  exact pow_le_pow_left₀ (abs_nonneg _) (gram_value_bound x R hR p) k

private theorem gram_moment_nonneg {X ι : Type*} [MeasurableSpace X] [Fintype ι]
    (μ : Measure X) [IsFiniteMeasure μ]
    (x : X → ι → ℝ) (hx : ∀ i, Measurable fun a => x a i)
    (R : ℝ) (hR : ∀ a i, |x a i| ≤ R)
    (k : ℕ) (g : X → ℝ) (hg : Integrable g μ) :
    0 ≤ ∫ p : X × X, g p.1 * g p.2 * gramValue x p ^ k ∂(μ.prod μ) := by
  classical
  induction k generalizing g with
  | zero =>
      simp only [pow_zero, mul_one]
      rw [integral_prod_mul]
      exact mul_self_nonneg _
  | succ k ih =>
      let u (i : ι) (a : X) : ℝ := g a * x a i
      have hu (i : ι) : Integrable (u i) μ :=
        gram_mul_bdd hg (hx i) (|R|) (fun a => (hR a i).trans (le_abs_self R))
      let v (i : ι) (p : X × X) : ℝ := u i p.1 * u i p.2 * gramValue x p ^ k
      have hv (i : ι) : Integrable (v i) (μ.prod μ) :=
        gram_moment_integrable μ x hx R hR k (u i) (hu i)
      have heq :
          (fun p : X × X => g p.1 * g p.2 * gramValue x p ^ (k + 1)) =
            (fun p : X × X => ∑ i, v i p) := by
        funext p
        calc
          _ = (g p.1 * g p.2 * gramValue x p ^ k) * (∑ i, x p.1 i * x p.2 i) := by
            simp only [pow_succ, gramValue, mul_assoc]
          _ = _ := by
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl fun i _ => ?_
            dsimp only [v, u]
            ring
      rw [heq, (gram_integral_sum Finset.univ v hv).2]
      exact Finset.sum_nonneg fun i _ => ih (u i) (hu i)

open NormedSpace in
private theorem gram_exp_series (t : ℝ) :
    HasSum (fun k : ℕ => t ^ k / (k.factorial : ℝ)) (Real.exp t) := by
  rw [Real.exp_eq_exp_ℝ]
  exact expSeries_div_hasSum_exp t

private theorem gram_exp_partial_le {t : ℝ} (ht : 0 ≤ t) (N : ℕ) :
    (∑ n ∈ Finset.range N, t ^ n / (n.factorial : ℝ)) ≤ Real.exp t := by
  have hn (n : ℕ) : 0 ≤ t ^ n / (n.factorial : ℝ) :=
    div_nonneg (pow_nonneg ht n) (Nat.cast_nonneg _)
  rw [← (gram_exp_series t).tsum_eq]
  exact (gram_exp_series t).summable.sum_le_tsum (Finset.range N) (fun n _ => hn n)

private theorem gram_abs_exp_partial_le (t : ℝ) (N : ℕ) :
    |∑ n ∈ Finset.range N, t ^ n / (n.factorial : ℝ)| ≤ Real.exp |t| := by
  calc
    |∑ n ∈ Finset.range N, t ^ n / (n.factorial : ℝ)| ≤
        ∑ n ∈ Finset.range N, |t ^ n / (n.factorial : ℝ)| :=
      gram_abs_sum_le _ _
    _ = ∑ n ∈ Finset.range N, |t| ^ n / (n.factorial : ℝ) := by
      refine Finset.sum_congr rfl fun n _ => ?_
      have hn : 0 ≤ (n.factorial : ℝ) := Nat.cast_nonneg _
      rw [abs_div, abs_pow, abs_of_nonneg hn]
    _ ≤ Real.exp |t| := gram_exp_partial_le (abs_nonneg t) N

private theorem gram_exp_kernel_integrable {X ι : Type*} [MeasurableSpace X] [Fintype ι]
    (μ : Measure X) [IsFiniteMeasure μ]
    (x : X → ι → ℝ) (hx : ∀ i, Measurable fun a => x a i)
    (R : ℝ) (hR : ∀ a i, |x a i| ≤ R)
    (β : ℝ) (hβ : 0 ≤ β) (f : X → ℝ) (hf : Integrable f μ) :
    Integrable (fun p : X × X => f p.1 * f p.2 * Real.exp (β * gramValue x p))
      (μ.prod μ) := by
  have hm : Measurable (fun p => Real.exp (β * gramValue x p)) :=
    Real.continuous_exp.measurable.comp (measurable_const.mul (gram_value_measurable x hx))
  refine gram_mul_bdd (hf.mul_prod hf) hm (Real.exp (β * gramBound ι R)) ?_
  intro p
  rw [abs_of_pos (Real.exp_pos _)]
  exact Real.exp_le_exp.mpr
    ((le_abs_self _).trans (gram_scaled_bound x R hR β hβ p))

theorem exp_gram_integral_nonneg {X ι : Type*} [MeasurableSpace X] [Fintype ι]
    (μ : Measure X) [IsFiniteMeasure μ]
    (x : X → ι → ℝ) (hx : ∀ i, Measurable fun a => x a i)
    (R : ℝ) (hR : ∀ a i, |x a i| ≤ R)
    (β : ℝ) (hβ : 0 ≤ β) (f : X → ℝ) (hf : Integrable f μ) :
    0 ≤ ∫ p : X × X, f p.1 * f p.2 * Real.exp (β * ∑ i, x p.1 i * x p.2 i) ∂(μ.prod μ) := by
  classical
  let S (N : ℕ) (p : X × X) : ℝ :=
    ∑ n ∈ Finset.range N, (β * gramValue x p) ^ n / (n.factorial : ℝ)
  let F (N : ℕ) (p : X × X) : ℝ := f p.1 * f p.2 * S N p
  let A (n : ℕ) : ℝ := β ^ n / (n.factorial : ℝ)
  let H (n : ℕ) (p : X × X) : ℝ := A n * (f p.1 * f p.2 * gramValue x p ^ n)
  have hH (n : ℕ) : Integrable (H n) (μ.prod μ) := by
    have hi := gram_moment_integrable μ x hx R hR n f hf
    have hmul :
        Integrable (fun p : X × X => (f p.1 * f p.2 * gramValue x p ^ n) * A n)
          (μ.prod μ) :=
      gram_mul_bdd hi measurable_const (|A n|) (fun _ => le_rfl)
    simpa only [H, mul_comm (A n)] using hmul
  have hF_eq (N : ℕ) : F N = fun p => ∑ n ∈ Finset.range N, H n p := by
    funext p
    dsimp only [F, S, H, A]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun n _ => ?_
    rw [mul_pow]
    ring
  have hn (N : ℕ) : 0 ≤ ∫ p, F N p ∂(μ.prod μ) := by
    rw [hF_eq N, (gram_integral_sum (Finset.range N) H hH).2]
    refine Finset.sum_nonneg fun n _ => ?_
    change 0 ≤ ∫ p : X × X, A n * (f p.1 * f p.2 * gramValue x p ^ n) ∂(μ.prod μ)
    rw [gram_integral_const_mul]
    have ha : 0 ≤ A n := div_nonneg (pow_nonneg hβ n) (Nat.cast_nonneg _)
    exact mul_nonneg ha (gram_moment_nonneg μ x hx R hR n f hf)
  let D (p : X × X) : ℝ := |f p.1| * |f p.2| * Real.exp (β * gramBound ι R)
  have hD : Integrable D (μ.prod μ) := by
    have hfabs : Integrable (fun a => |f a|) μ := by
      simpa only [Real.norm_eq_abs] using hf.norm
    refine gram_mul_bdd (hfabs.mul_prod hfabs) measurable_const
      (Real.exp (β * gramBound ι R)) ?_
    intro p
    exact (abs_of_pos (Real.exp_pos _)).le
  have hlim : Tendsto (fun N => ∫ p, F N p ∂(μ.prod μ)) atTop
      (𝓝 (∫ p : X × X, f p.1 * f p.2 * Real.exp (β * gramValue x p) ∂(μ.prod μ))) := by
    refine tendsto_integral_of_dominated_convergence D ?_ hD ?_ ?_
    · intro N
      rw [hF_eq N]
      exact (gram_integral_sum (Finset.range N) H hH).1.aestronglyMeasurable
    · intro N
      exact Filter.Eventually.of_forall fun p => by
        change ‖f p.1 * f p.2 * S N p‖ ≤ D p
        rw [Real.norm_eq_abs, abs_mul, abs_mul]
        exact mul_le_mul_of_nonneg_left
          ((gram_abs_exp_partial_le (β * gramValue x p) N).trans
            (Real.exp_le_exp.mpr (gram_scaled_bound x R hR β hβ p)))
          (mul_nonneg (abs_nonneg _) (abs_nonneg _))
    · exact Filter.Eventually.of_forall fun p => by
        change Tendsto (fun N => f p.1 * f p.2 * S N p) atTop
          (𝓝 (f p.1 * f p.2 * Real.exp (β * gramValue x p)))
        exact tendsto_const_nhds.mul (gram_exp_series (β * gramValue x p)).tendsto_sum_nat
  exact ge_of_tendsto' hlim hn

theorem exp_gram_quadratic_nonneg {X ι : Type*} [MeasurableSpace X] [Fintype ι]
    (μ : Measure X) [IsFiniteMeasure μ]
    (x : X → ι → ℝ) (hx : ∀ i, Measurable fun a => x a i)
    (R : ℝ) (hR : ∀ a i, |x a i| ≤ R)
    (β : ℝ) (hβ : 0 ≤ β) (f : X → ℝ) (hf : Integrable f μ) :
    0 ≤ ∫ a, f a * (∫ b, Real.exp (β * ∑ i, x a i * x b i) * f b ∂μ) ∂μ := by
  have hker := gram_exp_kernel_integrable μ x hx R hR β hβ f hf
  have hiter :
      0 ≤ ∫ a, (∫ b, f a * f b * Real.exp (β * gramValue x (a, b)) ∂μ) ∂μ := by
    have hq : 0 ≤ ∫ p : X × X, f p.1 * f p.2 * Real.exp (β * gramValue x p) ∂(μ.prod μ) :=
      exp_gram_integral_nonneg μ x hx R hR β hβ f hf
    rwa [integral_prod _ hker] at hq
  calc
    0 ≤ ∫ a, (∫ b, f a * f b * Real.exp (β * gramValue x (a, b)) ∂μ) ∂μ := hiter
    _ = _ := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun a => by
        calc
          _ = ∫ b, f a * (Real.exp (β * ∑ i, x a i * x b i) * f b) ∂μ := by
            apply integral_congr_ae
            exact Filter.Eventually.of_forall fun b => by
              dsimp only [gramValue]
              ring
          _ = _ := gram_integral_const_mul μ (f a) _

theorem exp_gram_L2_nonneg {X ι : Type*} [MeasurableSpace X] [Fintype ι]
    (μ : Measure X) [IsFiniteMeasure μ]
    (x : X → ι → ℝ) (hx : ∀ i, Measurable fun a => x a i)
    (R : ℝ) (hR : ∀ a i, |x a i| ≤ R)
    (β : ℝ) (hβ : 0 ≤ β) (f : Lp ℝ 2 μ) :
    0 ≤ ∫ a, f a * (∫ b, Real.exp (β * ∑ i, x a i * x b i) * f b ∂μ) ∂μ := by
  exact exp_gram_quadratic_nonneg μ x hx R hR β hβ f ((Lp.memLp f).integrable one_le_two)

def CoeurGram : Prop :=
  ∀ (X ι : Type) [MeasurableSpace X] [Fintype ι] (μ : Measure X) [IsFiniteMeasure μ]
    (x : X → ι → ℝ), (∀ i, Measurable fun a => x a i) → ∀ R : ℝ, (∀ a i, |x a i| ≤ R) →
    ∀ β : ℝ, 0 ≤ β → ∀ f : X → ℝ, Integrable f μ →
    0 ≤ ∫ p : X × X, f p.1 * f p.2 * Real.exp (β * ∑ i, x p.1 i * x p.2 i) ∂(μ.prod μ)

theorem coeurGram : CoeurGram := by
  intro X ι _ _ μ _ x hx R hR β hβ f hf
  exact exp_gram_integral_nonneg μ x hx R hR β hβ f hf

end HaarPos
end
end
-- ===== Part: positivity of the transfer form =====
section
noncomputable section

open MeasureTheory

namespace HaarPos

open scoped BigOperators

private theorem aux_bounded_mul {S : Type*} [MeasurableSpace S] {m : Measure S}
    {g k : S → ℝ} (hg : Integrable g m) (hk : Measurable k)
    {C : ℝ} (hb : ∀ s, |k s| ≤ C) :
    Integrable (fun s => g s * k s) m := by
  have hm : Integrable (fun s => ‖g s‖ * C) m := by
    exact hg.norm.mul_const C
  refine hm.mono' (hg.aestronglyMeasurable.mul hk.aestronglyMeasurable) ?_
  exact Filter.Eventually.of_forall fun s => by
    change ‖g s * k s‖ ≤ ‖g s‖ * C
    rw [norm_mul, Real.norm_eq_abs (k s)]
    exact mul_le_mul_of_nonneg_left (hb s) (norm_nonneg _)

private theorem aux_integrable_prod {S T : Type*} [MeasurableSpace S] [MeasurableSpace T]
    {m : Measure S} {n : Measure T} [IsFiniteMeasure m] [IsFiniteMeasure n]
    {g : S → ℝ} {k : T → ℝ} (hg : Integrable g m) (hk : Integrable k n) :
    Integrable (fun z : S × T => g z.1 * k z.2) (m.prod n) := by
  exact hg.mul_prod hk

private def auxGram {S ι : Type*} [Fintype ι]
    (x : S → ι → ℝ) (β : ℝ) (U V : S) : ℝ :=
  Real.exp (β * ∑ i, x U i * x V i)

private theorem aux_gram_measurable {S ι : Type*} [MeasurableSpace S] [Fintype ι]
    (x : S → ι → ℝ) (hx : ∀ i, Measurable fun U => x U i) (β : ℝ) :
    Measurable (fun p : S × S => auxGram x β p.1 p.2) := by
  classical
  have hm (i : ι) : Measurable (fun p : S × S => x p.1 i * x p.2 i) :=
    ((hx i).comp measurable_fst).mul ((hx i).comp measurable_snd)
  have hs (s : Finset ι) : Measurable (fun p : S × S => ∑ i ∈ s, x p.1 i * x p.2 i) := by
    induction s using Finset.induction_on with
    | empty =>
        simpa only [Finset.sum_empty] using
          (measurable_const : Measurable (fun _ : S × S => (0 : ℝ)))
    | @insert i s hi ih =>
        have he :
            (fun p : S × S => ∑ j ∈ insert i s, x p.1 j * x p.2 j) =
              (fun p : S × S => x p.1 i * x p.2 i) +
                (fun p : S × S => ∑ j ∈ s, x p.1 j * x p.2 j) := by
          funext p
          simp only [Pi.add_apply, Finset.sum_insert hi]
        rw [he]
        exact (hm i).add ih
  exact Real.continuous_exp.measurable.comp (measurable_const.mul (hs Finset.univ))

private theorem aux_gram_bound {S ι : Type*} [Fintype ι]
    (x : S → ι → ℝ) (R : ℝ) (hR : ∀ U i, |x U i| ≤ R)
    (β : ℝ) (hβ : 0 ≤ β) (U V : S) :
    |auxGram x β U V| ≤ Real.exp (β * (∑ _i : ι, R ^ 2)) := by
  unfold auxGram
  rw [abs_of_pos (Real.exp_pos _)]
  apply Real.exp_le_exp.mpr
  apply mul_le_mul_of_nonneg_left _ hβ
  apply Finset.sum_le_sum
  intro i _
  calc
    x U i * x V i ≤ |x U i * x V i| := le_abs_self _
    _ = |x U i| * |x V i| := abs_mul _ _
    _ ≤ R ^ 2 := by
      rw [pow_two]
      exact mul_le_mul (hR U i) (hR V i) (abs_nonneg _) ((abs_nonneg _).trans (hR U i))

private theorem aux_mp_refl {S : Type*} [MeasurableSpace S] (m : Measure S) :
    MeasurePreserving (MeasurableEquiv.refl S) m m := by
  refine ⟨measurable_id, ?_⟩
  change Measure.map id m = m
  simp

private theorem aux_mp_symm {S T : Type*} [MeasurableSpace S] [MeasurableSpace T]
    {m : Measure S} {n : Measure T} {e : S ≃ᵐ T} (he : MeasurePreserving e m n) :
    MeasurePreserving e.symm n m := by
  refine ⟨e.symm.measurable, ?_⟩
  have hi : (e.symm : T → S) ∘ (e : S → T) = id := by
    funext s
    exact e.symm_apply_apply s
  rw [← he.map_eq, Measure.map_map e.symm.measurable e.measurable, hi, Measure.map_id]

private theorem aux_mp_trans {S T U : Type*}
    [MeasurableSpace S] [MeasurableSpace T] [MeasurableSpace U]
    {m : Measure S} {n : Measure T} {k : Measure U}
    {e : S ≃ᵐ T} {d : T ≃ᵐ U}
    (he : MeasurePreserving e m n) (hd : MeasurePreserving d n k) :
    MeasurePreserving (e.trans d) m k :=
  hd.comp he

private theorem aux_mp_prod {S S' T T' : Type*}
    [MeasurableSpace S] [MeasurableSpace S'] [MeasurableSpace T] [MeasurableSpace T']
    {m : Measure S} {m' : Measure S'} {n : Measure T} {n' : Measure T'}
    [IsFiniteMeasure m] [IsFiniteMeasure m'] [IsFiniteMeasure n] [IsFiniteMeasure n']
    {e : S ≃ᵐ S'} {d : T ≃ᵐ T'} (he : MeasurePreserving e m m')
    (hd : MeasurePreserving d n n') :
    MeasurePreserving (e.prodCongr d) (m.prod n) (m'.prod n') :=
  he.prod hd

private theorem aux_mp_assoc {S T U : Type*}
    [MeasurableSpace S] [MeasurableSpace T] [MeasurableSpace U]
    (m : Measure S) (n : Measure T) (k : Measure U)
    [IsFiniteMeasure m] [IsFiniteMeasure n] [IsFiniteMeasure k] :
    MeasurePreserving (MeasurableEquiv.prodAssoc : (S × T) × U ≃ᵐ S × (T × U))
      ((m.prod n).prod k) (m.prod (n.prod k)) := by
  exact measurePreserving_prodAssoc m n k

private theorem aux_mp_comm {S T : Type*} [MeasurableSpace S] [MeasurableSpace T]
    (m : Measure S) (n : Measure T) [IsFiniteMeasure m] [IsFiniteMeasure n] :
    MeasurePreserving (MeasurableEquiv.prodComm : S × T ≃ᵐ T × S)
      (m.prod n) (n.prod m) := by
  refine ⟨(MeasurableEquiv.prodComm : S × T ≃ᵐ T × S).measurable, ?_⟩
  change Measure.map Prod.swap (m.prod n) = n.prod m
  exact Measure.prod_swap

private def auxMiddle (X H : Type*) [MeasurableSpace X] [MeasurableSpace H] :
    X × (H × H) ≃ᵐ H × (X × H) :=
  ((MeasurableEquiv.prodAssoc : (X × H) × H ≃ᵐ X × (H × H)).symm.trans
    ((MeasurableEquiv.prodComm : X × H ≃ᵐ H × X).prodCongr
      (MeasurableEquiv.refl H))).trans
    (MeasurableEquiv.prodAssoc : (H × X) × H ≃ᵐ H × (X × H))

private def auxShuffle (X H : Type*) [MeasurableSpace X] [MeasurableSpace H] :
    (X × X) × (H × H) ≃ᵐ (X × H) × (X × H) :=
  ((MeasurableEquiv.prodAssoc : (X × X) × (H × H) ≃ᵐ X × (X × (H × H))).trans
    ((MeasurableEquiv.refl X).prodCongr (auxMiddle X H))).trans
    (MeasurableEquiv.prodAssoc : (X × H) × (X × H) ≃ᵐ X × (H × (X × H))).symm

private theorem aux_shuffle_preserving {X H : Type*} [MeasurableSpace X] [MeasurableSpace H]
    (μ : Measure X) (ν : Measure H) [IsFiniteMeasure μ] [IsFiniteMeasure ν] :
    MeasurePreserving (auxShuffle X H) ((μ.prod μ).prod (ν.prod ν))
      ((μ.prod ν).prod (μ.prod ν)) := by
  have hm : MeasurePreserving (auxMiddle X H) (μ.prod (ν.prod ν)) (ν.prod (μ.prod ν)) := by
    unfold auxMiddle
    exact aux_mp_trans
      (aux_mp_trans (aux_mp_symm (aux_mp_assoc μ ν ν))
        (aux_mp_prod (aux_mp_comm μ ν) (aux_mp_refl ν)))
      (aux_mp_assoc ν μ ν)
  unfold auxShuffle
  exact aux_mp_trans
    (aux_mp_trans (aux_mp_assoc μ μ (ν.prod ν)) (aux_mp_prod (aux_mp_refl μ) hm))
    (aux_mp_symm (aux_mp_assoc μ ν (μ.prod ν)))


theorem transfer_average_nonneg_of (hcore : CoeurGram) {X H ι : Type}
    [MeasurableSpace X] [MeasurableSpace H] [Fintype ι]
    (μ : Measure X) [IsFiniteMeasure μ] (ν : Measure H) [IsFiniteMeasure ν]
    (act : H → X → X) (hact : Measurable fun q : H × X => act q.1 q.2)
    (x : X → ι → ℝ) (hx : ∀ i, Measurable fun a => x a i)
    (R : ℝ) (hR : ∀ a i, |x a i| ≤ R)
    (w : X → ℝ) (hw : Measurable w) (W : ℝ) (hW : ∀ a, |w a| ≤ W)
    (β : ℝ) (hβ : 0 ≤ β) (f : X → ℝ) (hf : Integrable f μ) :
    0 ≤ ∫ p : X × X, f p.1 * f p.2 *
      (w p.1 * (∫ q : H × H, Real.exp (β * ∑ i, x (act q.1 p.1) i * x (act q.2 p.2) i) ∂(ν.prod ν))
        * w p.2) ∂(μ.prod μ) := by
  let a : X × H → X := fun y => act y.2 y.1
  have ha : Measurable a := hact.comp (measurable_snd.prodMk measurable_fst)
  let F : X × H → ℝ := fun y => f y.1 * w y.1
  have hfw : Integrable (fun U => f U * w U) μ := aux_bounded_mul hf hw hW
  have hF : Integrable F (μ.prod ν) := by
    simpa only [F, mul_one] using
      aux_integrable_prod hfw (integrable_const (μ := ν) (1 : ℝ))
  have hn := hcore (X × H) ι (μ.prod ν) (fun y i => x (a y) i)
    (fun i => (hx i).comp ha) R (fun y i => hR (a y) i) β hβ F hF
  let K : (X × H) × (X × H) → ℝ := fun z => auxGram x β (a z.1) (a z.2)
  have hKm : Measurable K :=
    (aux_gram_measurable x hx β).comp
      ((ha.comp measurable_fst).prodMk (ha.comp measurable_snd))
  let G : (X × H) × (X × H) → ℝ := fun z => F z.1 * F z.2 * K z
  have hG : Integrable G ((μ.prod ν).prod (μ.prod ν)) :=
    aux_bounded_mul (aux_integrable_prod hF hF) hKm
      (fun z => aux_gram_bound x R hR β hβ (a z.1) (a z.2))
  change 0 ≤ ∫ z, G z ∂((μ.prod ν).prod (μ.prod ν)) at hn
  let e := auxShuffle X H
  have he : MeasurePreserving e ((μ.prod μ).prod (ν.prod ν))
      ((μ.prod ν).prod (μ.prod ν)) := aux_shuffle_preserving μ ν
  have hGe : Integrable (fun pq => G (e pq)) ((μ.prod μ).prod (ν.prod ν)) := by
    exact (he.integrable_comp_emb e.measurableEmbedding).2 hG
  have heq : (∫ pq, G (e pq) ∂((μ.prod μ).prod (ν.prod ν))) =
      ∫ z, G z ∂((μ.prod ν).prod (μ.prod ν)) := by
    exact he.integral_comp' G
  have hprod : (∫ pq, G (e pq) ∂((μ.prod μ).prod (ν.prod ν))) =
      ∫ p : X × X, (∫ q : H × H, G (e (p, q)) ∂(ν.prod ν)) ∂(μ.prod μ) := by
    exact integral_prod _ hGe
  rw [← heq, hprod] at hn
  refine le_trans hn (le_of_eq ?_)
  refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
  change (∫ q : H × H, (f p.1 * w p.1) * (f p.2 * w p.2) *
      auxGram x β (act q.1 p.1) (act q.2 p.2) ∂(ν.prod ν)) =
    f p.1 * f p.2 *
      (w p.1 * (∫ q : H × H, auxGram x β (act q.1 p.1) (act q.2 p.2) ∂(ν.prod ν))
        * w p.2)
  rw [integral_const_mul]
  ring

theorem average_two_eq_one {X H : Type*} [MeasurableSpace X] [Group H] [MeasurableSpace H]
    [MeasurableMul₂ H] [MeasurableInv H] (ν : Measure H) [IsProbabilityMeasure ν]
    [ν.IsMulLeftInvariant] [MulAction H X] (hact : Measurable fun q : H × X => q.1 • q.2)
    (A : X → X → ℝ) (hA : Measurable fun p : X × X => A p.1 p.2) (C : ℝ)
    (hC : ∀ U V, |A U V| ≤ C) (hinv : ∀ (h : H) (U V : X), A (h • U) (h • V) = A U V)
    (U V : X) :
    ∫ q : H × H, A (q.1 • U) (q.2 • V) ∂(ν.prod ν) = ∫ g, A U (g • V) ∂ν := by
  have hU : Measurable (fun h : H => h • U) :=
    hact.comp (measurable_id.prodMk measurable_const)
  have hV : Measurable (fun h : H => h • V) :=
    hact.comp (measurable_id.prodMk measurable_const)
  have hm : Measurable (fun q : H × H => A (q.1 • U) (q.2 • V)) :=
    hA.comp ((hU.comp measurable_fst).prodMk (hV.comp measurable_snd))
  have hi : Integrable (fun q : H × H => A (q.1 • U) (q.2 • V)) (ν.prod ν) := by
    refine (integrable_const (μ := ν.prod ν) C).mono' hm.aestronglyMeasurable ?_
    exact Filter.Eventually.of_forall fun q => by
      change ‖A (q.1 • U) (q.2 • V)‖ ≤ C
      simpa only [Real.norm_eq_abs] using hC (q.1 • U) (q.2 • V)
  have hh (h : H) : (∫ k, A (h • U) (k • V) ∂ν) = ∫ g, A U (g • V) ∂ν := by
    calc
      _ = ∫ k, A U ((h⁻¹ * k) • V) ∂ν := by
        refine integral_congr_ae (Filter.Eventually.of_forall fun k => ?_)
        change A (h • U) (k • V) = A U ((h⁻¹ * k) • V)
        have hmul : (h⁻¹ * k) • V = h⁻¹ • (k • V) := by
          exact mul_smul _ _ _
        rw [hmul]
        simpa only [inv_smul_smul] using (hinv h⁻¹ (h • U) (k • V)).symm
      _ = _ := by
        change (∫ k, (fun g : H => A U (g • V)) (h⁻¹ * k) ∂ν) =
          ∫ g, A U (g • V) ∂ν
        exact integral_mul_left_eq_self (μ := ν) (fun g : H => A U (g • V)) h⁻¹
  calc
    _ = ∫ h : H, (∫ k : H, A (h • U) (k • V) ∂ν) ∂ν := by
      exact integral_prod _ hi
    _ = ∫ _ : H, (∫ g, A U (g • V) ∂ν) ∂ν :=
      integral_congr_ae (Filter.Eventually.of_forall hh)
    _ = _ := by
      rw [integral_const]
      rw [probReal_univ, one_smul]

theorem transfer_nonneg_of (hcore : CoeurGram) {X H ι : Type}
    [MeasurableSpace X] [Group H] [MeasurableSpace H] [MeasurableMul₂ H] [MeasurableInv H]
    [Fintype ι] [MulAction H X]
    (μ : Measure X) [IsFiniteMeasure μ] (ν : Measure H) [IsProbabilityMeasure ν]
    [ν.IsMulLeftInvariant] (hact : Measurable fun q : H × X => q.1 • q.2)
    (x : X → ι → ℝ) (hx : ∀ i, Measurable fun a => x a i)
    (R : ℝ) (hR : ∀ a i, |x a i| ≤ R)
    (hinv : ∀ (h : H) (U V : X), ∑ i, x (h • U) i * x (h • V) i = ∑ i, x U i * x V i)
    (w : X → ℝ) (hw : Measurable w) (W : ℝ) (hW : ∀ a, |w a| ≤ W)
    (β : ℝ) (hβ : 0 ≤ β) (f : X → ℝ) (hf : Integrable f μ) :
    0 ≤ ∫ p : X × X, f p.1 * f p.2 *
      (w p.1 * (∫ g, Real.exp (β * ∑ i, x p.1 i * x (g • p.2) i) ∂ν) * w p.2) ∂(μ.prod μ) := by
  have hAinv (h : H) (U V : X) :
      auxGram x β (h • U) (h • V) = auxGram x β U V := by
    simp only [auxGram, hinv h U V]
  have hp (p : X × X) :
      (∫ q : H × H, Real.exp (β * ∑ i, x (q.1 • p.1) i * x (q.2 • p.2) i) ∂(ν.prod ν)) =
        ∫ g, Real.exp (β * ∑ i, x p.1 i * x (g • p.2) i) ∂ν :=
    average_two_eq_one ν hact (auxGram x β) (aux_gram_measurable x hx β)
      (Real.exp (β * (∑ _i : ι, R ^ 2))) (aux_gram_bound x R hR β hβ) hAinv p.1 p.2
  have hn := transfer_average_nonneg_of hcore μ ν (fun h U => h • U) hact
    x hx R hR w hw W hW β hβ f hf
  refine le_trans hn (le_of_eq ?_)
  refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
  exact congrArg (fun t : ℝ => f p.1 * f p.2 * (w p.1 * t * w p.2)) (hp p)

end HaarPos
end
end

-- ===== Part: the Wilson weight of SU(2) =====
section
noncomputable section

open MeasureTheory

namespace HaarPos

def TransfertAbstrait : Prop :=
  ∀ (X H ι : Type) [MeasurableSpace X] [Group H] [MeasurableSpace H] [MeasurableMul₂ H]
    [MeasurableInv H] [Fintype ι] [MulAction H X] (μ : Measure X) [IsFiniteMeasure μ]
    (ν : Measure H) [IsProbabilityMeasure ν] [ν.IsMulLeftInvariant],
    (Measurable fun q : H × X => q.1 • q.2) →
    ∀ (x : X → ι → ℝ), (∀ i, Measurable fun a => x a i) → ∀ R : ℝ, (∀ a i, |x a i| ≤ R) →
    (∀ (h : H) (U V : X), ∑ i, x (h • U) i * x (h • V) i = ∑ i, x U i * x V i) →
    ∀ (w : X → ℝ), Measurable w → ∀ W : ℝ, (∀ a, |w a| ≤ W) →
    ∀ β : ℝ, 0 ≤ β → ∀ f : X → ℝ, Integrable f μ →
    0 ≤ ∫ p : X × X, f p.1 * f p.2 *
      (w p.1 * (∫ g, Real.exp (β * ∑ i, x p.1 i * x (g • p.2) i) ∂ν) * w p.2) ∂(μ.prod μ)

def gaugeAct {L S : Type} (s t : L → S) (g : S → unitary (Quaternion ℝ))
    (U : L → unitary (Quaternion ℝ)) : L → unitary (Quaternion ℝ) :=
  fun l => g (s l) * U l * (g (t l))⁻¹

open Matrix

private abbrev QUnit := unitary (Quaternion ℝ)

private def coords_h6 (q : Quaternion ℝ) : Fin 4 → ℝ :=
  ![q.re, q.imI, q.imJ, q.imK]

private theorem sum_coords_h6 (p q : Quaternion ℝ) :
    ∑ k, coords_h6 p k * coords_h6 q k =
      p.re * q.re + p.imI * q.imI + p.imJ * q.imJ + p.imK * q.imK := by
  rw [Fin.sum_univ_four]; rfl

private theorem re_mul_star_h6 (p q : Quaternion ℝ) :
    (p * star q).re = ∑ k, coords_h6 p k * coords_h6 q k := by
  rw [sum_coords_h6, Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star,
    Quaternion.imJ_star, Quaternion.imK_star]
  ring

private theorem re_mul_comm (p q : Quaternion ℝ) : (p * q).re = (q * p).re := by
  rw [Quaternion.re_mul, Quaternion.re_mul]
  ring

private theorem coe_mul_inv (u v : QUnit) :
    ((u * v⁻¹ : QUnit) : Quaternion ℝ) =
      (u : Quaternion ℝ) * star (v : Quaternion ℝ) := rfl

private theorem coords_pair (u v : QUnit) :
    (∑ k, coords_h6 (u : Quaternion ℝ) k * coords_h6 (v : Quaternion ℝ) k) =
      ((u * v⁻¹ : QUnit) : Quaternion ℝ).re := by
  rw [coe_mul_inv, re_mul_star_h6]

private theorem coords_abs_le_one (u : QUnit) (k : Fin 4) :
    |coords_h6 (u : Quaternion ℝ) k| ≤ 1 := by
  let a := coords_h6 (u : Quaternion ℝ)
  change |a k| ≤ 1
  have hs : (∑ j, a j * a j) = 1 := by
    calc
      _ = ((u : Quaternion ℝ) * star (u : Quaternion ℝ)).re :=
        (re_mul_star_h6 _ _).symm
      _ = 1 :=
        congrArg (fun p : Quaternion ℝ => p.re) (Unitary.coe_mul_star_self u)
  have hk : a k * a k ≤ 1 := by
    rw [← hs]
    exact Finset.single_le_sum (fun j _ => mul_self_nonneg (a j)) (Finset.mem_univ k)
  rw [abs_le]
  constructor
  · nlinarith only [hk, sq_nonneg (a k + 1)]
  · nlinarith only [hk, sq_nonneg (a k - 1)]

private theorem continuous_coord (k : Fin 4) :
    Continuous (fun u : QUnit => coords_h6 (u : Quaternion ℝ) k) := by
  fin_cases k
  · exact Quaternion.continuous_re.comp continuous_subtype_val
  · exact Quaternion.continuous_imI.comp continuous_subtype_val
  · exact Quaternion.continuous_imJ.comp continuous_subtype_val
  · exact Quaternion.continuous_imK.comp continuous_subtype_val

private theorem re_gauge_pair (a b u v : QUnit) :
    ((((a * u * b⁻¹) * (a * v * b⁻¹)⁻¹ : QUnit) : Quaternion ℝ)).re =
      ((u * v⁻¹ : QUnit) : Quaternion ℝ).re := by
  have h : (a * u * b⁻¹) * (a * v * b⁻¹)⁻¹ = a * (u * v⁻¹) * a⁻¹ := by
    simp only [_root_.mul_inv_rev, inv_inv, mul_assoc]
    rw [← mul_assoc b⁻¹ b, inv_mul_cancel, one_mul]
  rw [h]
  change (((a : Quaternion ℝ) * ((u * v⁻¹ : QUnit) : Quaternion ℝ)) *
    star (a : Quaternion ℝ)).re = _
  rw [re_mul_comm, ← mul_assoc, Unitary.coe_star_mul_self, one_mul]

private theorem measurable_unitary_mul [MeasurableSpace QUnit] [BorelSpace QUnit] :
    MeasurableMul₂ QUnit :=
  ⟨(continuous_mul : Continuous (fun p : QUnit × QUnit => p.1 * p.2)).measurable⟩

private theorem measurable_unitary_inv [MeasurableSpace QUnit] [BorelSpace QUnit] :
    MeasurableInv QUnit :=
  ⟨(continuous_inv : Continuous (fun u : QUnit => u⁻¹)).measurable⟩

theorem wilson_transfer_nonneg_of (htr : TransfertAbstrait) {L S : Type} [Fintype L] [Fintype S]
    (s t : L → S) [MeasurableSpace (unitary (Quaternion ℝ))] [BorelSpace (unitary (Quaternion ℝ))]
    (μ : Measure (L → unitary (Quaternion ℝ))) [IsFiniteMeasure μ]
    (ν : Measure (S → unitary (Quaternion ℝ))) [IsProbabilityMeasure ν] [ν.IsMulLeftInvariant]
    (w : (L → unitary (Quaternion ℝ)) → ℝ) (hw : Measurable w) (W : ℝ) (hW : ∀ a, |w a| ≤ W)
    (β : ℝ) (hβ : 0 ≤ β) (f : (L → unitary (Quaternion ℝ)) → ℝ) (hf : Integrable f μ) :
    0 ≤ ∫ p : (L → unitary (Quaternion ℝ)) × (L → unitary (Quaternion ℝ)), f p.1 * f p.2 *
      (w p.1 * (∫ g, ∏ l, WilsonQuat.wilsonW β (p.1 l * (gaugeAct s t g p.2 l)⁻¹) ∂ν) * w p.2)
      ∂(μ.prod μ) := by
  classical
  letI : MulAction (S → unitary (Quaternion ℝ)) (L → unitary (Quaternion ℝ)) :=
    { smul := gaugeAct s t
      one_smul := by
        intro U
        funext l
        change (1 : QUnit) * U l * (1 : QUnit)⁻¹ = U l
        simp only [one_mul, inv_one, mul_one]
      mul_smul := by
        intro g h U
        funext l
        change (g * h) (s l) * U l * ((g * h) (t l))⁻¹ =
          g (s l) * (h (s l) * U l * (h (t l))⁻¹) * (g (t l))⁻¹
        simp only [Pi.mul_apply, _root_.mul_inv_rev, mul_assoc] }
  have : MeasurableMul₂ QUnit := measurable_unitary_mul
  have : MeasurableInv QUnit := measurable_unitary_inv
  have : MeasurableMul₂ (S → QUnit) := ⟨by
    apply measurable_pi_lambda
    intro j
    change Measurable (fun p : (S → QUnit) × (S → QUnit) => p.1 j * p.2 j)
    exact ((measurable_pi_apply j).comp measurable_fst).mul
      ((measurable_pi_apply j).comp measurable_snd)⟩
  have : MeasurableInv (S → QUnit) := ⟨by
    apply measurable_pi_lambda
    intro j
    change Measurable (fun g : S → QUnit => (g j)⁻¹)
    exact (measurable_pi_apply j).inv⟩
  have hact : Measurable (fun p : (S → QUnit) × (L → QUnit) =>
      gaugeAct s t p.1 p.2) := by
    apply measurable_pi_lambda
    intro l
    change Measurable (fun p : (S → QUnit) × (L → QUnit) =>
      p.1 (s l) * p.2 l * (p.1 (t l))⁻¹)
    exact (((measurable_pi_apply (s l)).comp measurable_fst).mul
      ((measurable_pi_apply l).comp measurable_snd)).mul
      (((measurable_pi_apply (t l)).comp measurable_fst).inv)
  let x (U : L → QUnit) (i : L × Fin 4) : ℝ :=
    coords_h6 (U i.1 : Quaternion ℝ) i.2
  have hx (i : L × Fin 4) : Measurable (fun U => x U i) :=
    ((continuous_coord i.2).comp (continuous_apply i.1)).measurable
  have hR (U : L → QUnit) (i : L × Fin 4) : |x U i| ≤ 1 :=
    coords_abs_le_one (U i.1) i.2
  have hdot (U V : L → QUnit) :
      (∑ i : L × Fin 4, x U i * x V i) =
        ∑ l, ((U l * (V l)⁻¹ : QUnit) : Quaternion ℝ).re := by
    rw [Fintype.sum_prod_type]
    exact Finset.sum_congr rfl (fun l _ => coords_pair (U l) (V l))
  have hinv (g : S → QUnit) (U V : L → QUnit) :
      (∑ i : L × Fin 4, x (gaugeAct s t g U) i * x (gaugeAct s t g V) i) =
        ∑ i : L × Fin 4, x U i * x V i := by
    simp only [hdot]
    exact Finset.sum_congr rfl (fun l _ =>
      re_gauge_pair (g (s l)) (g (t l)) (U l) (V l))
  have hkernel (U V : L → QUnit) :
      (∏ l, WilsonQuat.wilsonW β (U l * (V l)⁻¹)) =
        Real.exp (β * ∑ i : L × Fin 4, x U i * x V i) := by
    calc
      _ = ∏ l, Real.exp (β * ((U l * (V l)⁻¹ : QUnit) : Quaternion ℝ).re) :=
        Finset.prod_congr rfl (fun _ _ => rfl)
      _ = _ := by rw [hdot, Finset.mul_sum, Real.exp_sum]
  have hk (U V : L → QUnit) :
      (∫ g : S → QUnit, Real.exp (β * ∑ i : L × Fin 4,
        x U i * x (gaugeAct s t g V) i) ∂ν) =
        (∫ g : S → QUnit, ∏ l, WilsonQuat.wilsonW β
          (U l * (gaugeAct s t g V l)⁻¹) ∂ν) := by
    apply integral_congr_ae
    exact Filter.Eventually.of_forall (fun g => (hkernel U (gaugeAct s t g V)).symm)
  calc
    0 ≤ ∫ p : (L → QUnit) × (L → QUnit), f p.1 * f p.2 *
        (w p.1 * (∫ g : S → QUnit, Real.exp (β * ∑ i : L × Fin 4,
          x p.1 i * x (gaugeAct s t g p.2) i) ∂ν) * w p.2) ∂(μ.prod μ) :=
      htr (L → QUnit) (S → QUnit) (L × Fin 4)
        μ ν hact x hx 1 hR hinv w hw W hW β hβ f hf
    _ = _ := by
      apply integral_congr_ae
      refine Filter.Eventually.of_forall ?_
      intro p
      exact congrArg (fun z : ℝ => f p.1 * f p.2 * (w p.1 * z * w p.2))
        (hk p.1 p.2)

theorem wilson_transfer_haar_nonneg_of (htr : TransfertAbstrait) {L S : Type} [Fintype L]
    [Fintype S] (s t : L → S) [MeasurableSpace (unitary (Quaternion ℝ))]
    [BorelSpace (unitary (Quaternion ℝ))] [CompactSpace (unitary (Quaternion ℝ))]
    (w : (L → unitary (Quaternion ℝ)) → ℝ) (hw : Measurable w) (W : ℝ) (hW : ∀ a, |w a| ≤ W)
    (β : ℝ) (hβ : 0 ≤ β) (f : (L → unitary (Quaternion ℝ)) → ℝ)
    (hf : Integrable f (Measure.pi fun _ : L =>
      Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ))))) :
    0 ≤ ∫ p : (L → unitary (Quaternion ℝ)) × (L → unitary (Quaternion ℝ)), f p.1 * f p.2 *
      (w p.1 * (∫ g, ∏ l, WilsonQuat.wilsonW β (p.1 l * (gaugeAct s t g p.2 l)⁻¹)
        ∂(Measure.pi fun _ : S =>
          Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ))))) * w p.2)
      ∂((Measure.pi fun _ : L =>
          Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ)))).prod
        (Measure.pi fun _ : L =>
          Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ))))) := by
  have : MeasurableMul₂ QUnit := measurable_unitary_mul
  have : MeasurableInv QUnit := measurable_unitary_inv
  haveI : IsProbabilityMeasure
      (Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts QUnit)) := by
    constructor
    simpa using
      (Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts QUnit)))
  exact wilson_transfer_nonneg_of htr s t
    (Measure.pi fun _ : L => Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts QUnit))
    (Measure.pi fun _ : S => Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts QUnit))
    w hw W hW β hβ f hf

end HaarPos

end

end
section
noncomputable section
open MeasureTheory
namespace HaarPos

theorem transfertAbstrait : TransfertAbstrait := by
  intro X H ι _ _ _ _ _ _ _ μ _ ν _ _ hact x hx R hR hinv w hw W hW β hβ f hf
  exact transfer_nonneg_of coeurGram μ ν hact x hx R hR hinv w hw W hW β hβ f hf

theorem wilson_transfer_nonneg {L S : Type} [Fintype L] [Fintype S]
    (s t : L → S) [MeasurableSpace (unitary (Quaternion ℝ))] [BorelSpace (unitary (Quaternion ℝ))]
    (μ : Measure (L → unitary (Quaternion ℝ))) [IsFiniteMeasure μ]
    (ν : Measure (S → unitary (Quaternion ℝ))) [IsProbabilityMeasure ν] [ν.IsMulLeftInvariant]
    (w : (L → unitary (Quaternion ℝ)) → ℝ) (hw : Measurable w) (W : ℝ) (hW : ∀ a, |w a| ≤ W)
    (β : ℝ) (hβ : 0 ≤ β) (f : (L → unitary (Quaternion ℝ)) → ℝ) (hf : Integrable f μ) :
    0 ≤ ∫ p : (L → unitary (Quaternion ℝ)) × (L → unitary (Quaternion ℝ)), f p.1 * f p.2 *
      (w p.1 * (∫ g, ∏ l, WilsonQuat.wilsonW β (p.1 l * (gaugeAct s t g p.2 l)⁻¹) ∂ν) * w p.2)
      ∂(μ.prod μ) := by
  exact wilson_transfer_nonneg_of transfertAbstrait s t μ ν w hw W hW β hβ f hf

theorem wilson_transfer_haar_nonneg {L S : Type} [Fintype L]
    [Fintype S] (s t : L → S) [MeasurableSpace (unitary (Quaternion ℝ))]
    [BorelSpace (unitary (Quaternion ℝ))]
    (w : (L → unitary (Quaternion ℝ)) → ℝ) (hw : Measurable w) (W : ℝ) (hW : ∀ a, |w a| ≤ W)
    (β : ℝ) (hβ : 0 ≤ β) (f : (L → unitary (Quaternion ℝ)) → ℝ)
    (hf : Integrable f (Measure.pi fun _ : L =>
      Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ))))) :
    0 ≤ ∫ p : (L → unitary (Quaternion ℝ)) × (L → unitary (Quaternion ℝ)), f p.1 * f p.2 *
      (w p.1 * (∫ g, ∏ l, WilsonQuat.wilsonW β (p.1 l * (gaugeAct s t g p.2 l)⁻¹)
        ∂(Measure.pi fun _ : S =>
          Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ))))) * w p.2)
      ∂((Measure.pi fun _ : L =>
          Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ)))).prod
        (Measure.pi fun _ : L =>
          Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ))))) := by
  exact wilson_transfer_haar_nonneg_of transfertAbstrait s t w hw W hW β hβ f hf

end HaarPos
end
end
