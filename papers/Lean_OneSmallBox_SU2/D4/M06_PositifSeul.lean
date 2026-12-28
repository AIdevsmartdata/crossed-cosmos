/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
Part of SmallBoxSU2D4.lean (doi of the deposit in NOTICE), put in the namespace `D4` and cut into modules; the proofs are unchanged.
-/
import D4.M05_Impair

namespace D4

-- ==== Part PositifSeul ====
section Module_PositifSeul

/-!
# Gram kernels and positivity

For the positivity of the Wilson transfer kernel on paper and in other Lean files, see `RELATED.md`.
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


/-!
# Positivity of the quadratic form of the transfer kernel

The kernel integrated over the temporal links acts on the second slice by the gauge transformation of the sites. The Gram integral is taken for the
product measure. The last step is Fubini's theorem, after a check of integrability for every real L¹ function.
-/

noncomputable section
namespace ChaineHaar.Haar

open MeasureTheory BoiteWilson

private theorem forme_iter_nonneg {X : Type*} [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Noyau.Borne k)
    {f : X → ℝ} (hf : Integrable f μ)
    (hp : 0 ≤ ∫ p : X × X, f p.1 * f p.2 * k p.1 p.2 ∂(μ.prod μ)) :
    0 ≤ ∫ x, f x * (∫ y, k x y * f y ∂μ) ∂μ := by
  obtain ⟨C,hC⟩ := hk.borne
  have hi : Integrable (fun p : X × X => f p.1 * f p.2) (μ.prod μ) := hf.mul_prod hf
  have hprod : Integrable (fun p : X × X => f p.1 * f p.2 * k p.1 p.2) (μ.prod μ) := by
    refine (hi.norm.mul_const C).mono' (hi.aestronglyMeasurable.mul
      hk.mes.aestronglyMeasurable) (Filter.Eventually.of_forall fun p => ?_)
    change ‖f p.1 * f p.2 * k p.1 p.2‖ ≤ ‖f p.1 * f p.2‖ * C
    rw [norm_mul, Real.norm_eq_abs (k p.1 p.2)]
    exact mul_le_mul_of_nonneg_left (hC p.1 p.2) (norm_nonneg _)
  refine hp.trans_eq ?_
  rw [integral_prod _ hprod]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  change (∫ y, f x * f y * k x y ∂μ) = f x * (∫ y, k x y * f y ∂μ)
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  change f x * f y * k x y = f x * (k x y * f y)
  ring

/-- La jauge de la tranche d'arrivée donne la plaquette temporelle orientée de Commun. -/
private theorem action_temporelle (β : ℝ) (a b c : ℕ)
    (x y : Lien3 a b c → unitary (Quaternion ℝ)) (g : Site3 a b c → unitary (Quaternion ℝ)) :
    (∏ l, WilsonQuat.wilsonW β (x l *
      (HaarPos.gaugeAct (slice3 a b c).src (slice3 a b c).dst g y l)⁻¹)) =
    TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) x g y := by
  unfold TransfertFini.temporal
  refine Finset.prod_congr rfl (fun l _ => ?_)
  simp only [HaarPos.gaugeAct, _root_.mul_inv_rev, inv_inv, mul_assoc]

/-- Positivité du noyau concret de Wilson, pour toute fonction réelle intégrable. -/
theorem psd_noyauT_integrable (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ)
    (f : (Lien3 a b c → unitary (Quaternion ℝ)) → ℝ)
    (hf : Integrable f (mesTranche a b c)) :
    0 ≤ ∫ x, f x * (∫ y, noyauT β a b c x y * f y ∂mesTranche a b c) ∂mesTranche a b c := by
  let D := TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β)
  let w := fun x => Real.sqrt (D x)
  have hc : Continuous D := continuous_poidsGen (pas3 a b c) β
  have hw : Continuous w := Real.continuous_sqrt.comp hc
  obtain ⟨W, hW⟩ := (isCompact_range hw.norm).bddAbove
  have hwB : ∀ x, |w x| ≤ W := fun x => by
    rw [← Real.norm_eq_abs]
    exact hW (Set.mem_range_self x)
  apply forme_iter_nonneg (mesTranche a b c) (noyauT_borne β a b c) hf
  simpa only [action_temporelle, noyauT, mesTranche, haarSU2, w, D] using
    HaarPos.wilson_transfer_haar_nonneg (slice3 a b c).src (slice3 a b c).dst
      w hw.measurable W hwB β hβ f hf

/-- Version bornée, sans hypothèse sur la parité des périodes. -/
theorem psd_noyauT (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ)
    (f : (BoiteWilson.Lien3 a b c → unitary (Quaternion ℝ)) → ℝ)
    (hf : Measurable f) (hb : ∃ B : ℝ, ∀ x, |f x| ≤ B) :
    0 ≤ ∫ x, f x * (∫ y, noyauT β a b c x y * f y ∂mesTranche a b c) ∂mesTranche a b c := by
  obtain ⟨B,hB⟩ := hb
  apply psd_noyauT_integrable β hβ a b c f
  refine (integrable_const B).mono' hf.aestronglyMeasurable (Filter.Eventually.of_forall fun x => ?_)
  simpa only [Real.norm_eq_abs] using hB x

end ChaineHaar.Haar
end


end Module_PositifSeul

-- ==== Part Physique ====
section Module_Physique

noncomputable section
namespace ChaineHaar.Haar
open MeasureTheory SeuilOptimal BoiteWilson

theorem profil_entier (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ) :
    ∃ R, AxeEntier.Profil (FHaar β a b c) R := by
  let μ := mesTranche a b c
  let k := noyauT β a b c
  letI : IsProbabilityMeasure μ := by dsimp [μ, mesTranche]; infer_instance
  have hk : Noyau.Borne k := noyauT_borne β a b c
  have hsym := noyauT_symm β a b c
  obtain ⟨φ, e, he⟩ := Noyau.existe_estPropre μ (k := k)
    (noyauT_continu β a b c) hsym (noyauT_pos β a b c)
  obtain ⟨hl, hp⟩ := Noyau.psd_residu μ hk hsym he (psd_noyauT β hβ a b c)
  let r := MassGap.KernelPower.rem k e φ
  have hr : Noyau.Borne r := (Noyau.rem_borne_symm μ hk hsym he).1
  have hsymr : ∀ x y, r x y = r y x := (Noyau.rem_borne_symm μ hk hsym he).2
  let R (i : ℕ) := Noyau.cyc μ r i / e^i
  have hn (i : ℕ) (hi : 2 ≤ i) : 0 ≤ R i :=
    div_nonneg (Noyau.cyc_nonneg_psd μ hr hsymr hp i hi) (pow_nonneg hl.le _)
  have hz (i : ℕ) (hi : 2 ≤ i) : ZHaar β a b c i = e^i * (1+R i) := by
    have hh := Noyau.cyc_retrait μ hk hsym he (i-1)
    rw [Nat.sub_add_cancel (by omega : 1 ≤ i)] at hh
    rw [ZHaar_cyc, hh, mul_add, mul_one]
    exact congrArg (fun x => e^i + x) (mul_div_cancel₀ _ (pow_pos hl i).ne').symm
  have hpair (i : ℕ) (hi : 1 ≤ i) :
      R (2*i) = Noyau.momentResiduel μ r e i := by
    unfold R Noyau.momentResiduel
    rw [Noyau.cyc_pair μ hr hsymr i hi]
  refine ⟨R, AxeEntier.intercaler hn ?_ ?_ ?_ ⟨Real.log e, ?_⟩⟩
  · intro i j m hi hj hm heq
    unfold R
    rw [div_pow, div_mul_div_comm, ← pow_add, heq, Nat.mul_comm 2 m, pow_mul]
    exact div_le_div_of_nonneg_right
      (Noyau.cyc_milieu μ hr hsymr hp i j m hi hj hm heq) (by positivity)
  · intro i hi
    have hf := Noyau.faitsPairs_of_estPropre_un μ hk hsym he
    have hcyc (j : ℕ) (hj : 1 ≤ j) :
        ZHaar β a b c (2*j) = Noyau.hs μ (Noyau.iter μ k (j-1)) :=
      (ZHaar_cyc β a b c (2*j)).trans (Noyau.cyc_pair μ hk hsym j hj)
    have h := (hf.2 i hi).2.1
    rw [← hcyc (i+1) (by omega), ← hcyc i hi, abs_of_pos hl,
        hz (2*(i+1)) (by omega), hz (2*i) (by omega),
        show 2*(i+1) = 2+2*i by omega, pow_add, ← mul_assoc] at h
    have hu := le_of_mul_le_mul_left h (show (0:ℝ) < e^2 * e^(2*i) by positivity)
    rw [show 2*(i+1) = 2+2*i by omega]
    linarith
  · intro i hi
    rw [hpair (2*i) (by omega), hpair i hi]
    exact Noyau.momentResiduel_double_le μ hr e hl i hi
  · intro i hi
    have h0 := hn i hi
    unfold FHaar
    rw [hz i hi, Real.log_mul (by positivity) (by positivity), Real.log_pow]

/- NOTE. For every β ≥ 0, log Z of the SU(2) Wilson theory has the form `Boite`: on every section it is d·a + log(1 + R d) for d ≥ 2, with an excess R
that is nonnegative, non-increasing and midpoint log-convex, with R(2d) ≤ R(d)², and it is symmetric in the four sides. No box test is needed. -/
theorem boite_entiere (β : ℝ) (hβ : 0 ≤ β) :
    ∃ R, AxeEntier.Boite (FHaar β) R := by
  choose r hr using profil_entier β hβ
  refine ⟨r, hr, ?_, FHaar_s34 β⟩
  intro a b c d
  rw [FHaar_s12 β a b c d, FHaar_s23 β b a c d]

end ChaineHaar.Haar
end
end Module_Physique

-- ==== Part Induction ====
section Module_Induction

noncomputable section
namespace AxeEntier
open AxePair (long facteur Avance avalB avalC invariant enlever)

def Controle (R : Table) (N M : ℕ) (σ : ℝ) : Prop :=
  ∃ t : ℝ, 0 ≤ t ∧ t^M ≤ σ ∧ R N N N N ≤ t^N

theorem lecture {σ : ℝ} {F R : Table} (h : Boite F R)
    {N n M : ℕ} (hn : 2 ≤ n) (hnN : n < N) {t : ℝ}
    (ht : 0 ≤ t) (ht1 : t < 1) (hm : t^M ≤ σ)
    (hc : Bon (F N N N) N n t) : Controle R N M σ := by
  have p := h.courbe N N N
  exact ⟨t, ht, hm, croissance _ p.nn p.carre p.milieu hn hnN.le ht
      (inverse p hn hnN ht ht1 hc)⟩


theorem pas_infini {F R : Table} (h : Boite F R) (hA : Avance)
    {t : ℝ} {L : ℕ} (h10 : 10 ≤ L) (ht : 0 ≤ t)
    (htp : t^L ≤ 1/8192) (hb : Bon (F L L L) L (long L) t) :
    let v := t * facteur L ^ 3
    Bon (F (L+1) (L+1) (L+1)) (L+1) (long (L+1)) v ∧
      0 ≤ v ∧ (4096 * v^(L+1))^L ≤ (4096 * t^L)^(L+1) := by
  let u := facteur L
  let v := t*u^3
  have hu : 1 ≤ u := by unfold u facteur; exact le_add_of_nonneg_right (by positivity)
  have hu0 : 0 ≤ u := by linarith
  have h1 : t ≤ t*u := le_mul_of_one_le_right ht hu
  have h2 : t*u ≤ t*u^2 := by rw [pow_two, ← mul_assoc]; exact le_mul_of_one_le_right (by positivity) hu
  have h3 : t*u^2 ≤ v := by
    unfold v
    rw [show u^3 = u^2 * u by ring, ← mul_assoc]
    exact le_mul_of_one_le_right (by positivity) hu
  obtain ⟨hv, hvj, hvp⟩ := hA L h10 t ht htp
  change v < 1 at hv
  change v ^ (L/2) ≤ 1/40 at hvj
  have he : L = long L + L/2 := by unfold long; omega
  have hj : L/2 ≤ long L := by unfold long; omega
  have hn : long L ≤ L/2 + 1 := by unfold long; omega
  have etape (x y : ℝ) (hx : 0 ≤ x) (hxy : x ≤ y) (hy : y ≤ v) (e : y=x*u) :
      (1+x^(long L))^(L+1)*(1+y^L)^(long L) ≤ (1+y^(long L))^L*(1+x^(L+1))^(long L) := by
    have hy1 := hy.trans hv.le
    have hyj := (pow_le_pow_left₀ (hx.trans hxy) hy (L/2)).trans hvj
    exact avalC hx hxy hy1 hyj he hj hn h10 e (avalB hx hxy hy1 hyj he hj hn h10)
  have h12 := h1.trans h2
  have h23 := h2.trans h3
  have h123 := h1.trans h23
  refine ⟨?_, ht.trans h123, hvp⟩
  exact quatre_axes h (show 2 ≤ long L by unfold long; omega) (by unfold long; omega)
    (Nat.le_succ L) (show long L ≤ long (L+1) by unfold long; omega) (by unfold long; omega)
    ht (ht.trans h1) (ht.trans h12) (ht.trans h123)
    (h123.trans_lt hv) (h23.trans_lt hv) (h3.trans_lt hv) hv hb
    (etape t (t*u) ht h1 h23 rfl)
    (etape (t*u) (t*u^2) (ht.trans h1) h2 h3 (by ring))
    (etape (t*u^2) v (ht.trans h12) h3 le_rfl (by unfold v; ring))


theorem perpetuer {F R : Table} (h : Boite F R) (hA : Avance)
    {M : ℕ} (hM : 10 ≤ M) {t σ : ℝ} (ht : 0 ≤ t) (hs : 0 ≤ σ) (hs1 : σ ≤ 1/2)
    (h0 : 4096*t^M ≤ σ) (hinit : Bon (F M M M) M (long M) t)
    (L : ℕ) (hL : M ≤ L) : Controle R L M σ := by
  have e : ∃ v : ℝ, 0 ≤ v ∧ (4096*v^L)^M ≤ σ^L ∧ Bon (F L L L) L (long L) v := by
    induction L, hL using Nat.le_induction with
    | base => exact ⟨t, ht, pow_le_pow_left₀ (by positivity) h0 M, hinit⟩
    | succ K hK ih =>
      obtain ⟨x, hx, hi, hb⟩ := ih
      have hh := invariant hM hK hs hs1 hx hi
      obtain ⟨hn, hy, hv⟩ := pas_infini h hA (by omega) hx hh.1 hb
      refine ⟨_, hy, ?_, hn⟩
      apply enlever (pow_nonneg hs (K+1)) (by omega : 1 ≤ K)
      rw [← pow_mul, Nat.mul_comm M K, pow_mul]
      apply le_trans (pow_le_pow_left₀ (by positivity) hv M)
      rw [← pow_mul, Nat.mul_comm (K+1) M, pow_mul, ← pow_mul σ, Nat.mul_comm (K+1) K, pow_mul σ]
      exact pow_le_pow_left₀ (by positivity) hi _
  obtain ⟨v,hv,hi,hb⟩ := e
  have hh := invariant hM hL hs hs1 hv hi
  exact lecture h (by unfold long; omega : 2 ≤ long L) (by unfold long; omega)
    hv hh.2.1 hh.2.2 hb


/-- La borne transporte aussi les petites sections déjà traversées. -/
def Jalons (F R : Table) (L n : ℕ) (t : ℝ) : Prop :=
  Bon (F L L L) L n t ∧ ∀ N, 8 ≤ N → N < L → R N N N N ≤ t^N

theorem court {F R : Table} (h : Boite F R)
    {d t c e j n : ℕ} (hd : 0 < d) (he : 0 < e) (hj : 0 < j) (hce : c < e*j)
    (ht : t < d) (hn : 4 ≤ n) (hn4 : n ≤ 8) (hi : Depart d t c e j)
    (hQ : 2*F 8 8 8 4 - F 8 8 8 8 ≤ (c:ℝ) / e) :
    Jalons F R 8 n (ratio d t) := by
  exact ⟨start h hd he hj hce ht hn hn4 hi hQ, fun N h1 h2 => by omega⟩

theorem extension {F R : Table} (h : Boite F R) {L n j d t u v w : ℕ}
    (hn : 2 ≤ n) (hnL : n < L) (hj : n ≤ j) (hjL : j ≤ L)
    (ht : t < d) (hu : u < d) (hv : v < d) (hw : w < d) (htw : t ≤ w)
    (hx : Jalons F R L n (ratio d t))
    (h1 : Ligne d L (L+1) n t u) (h2 : Ligne d L (L+1) n u v) (h3 : Ligne d L (L+1) n v w) :
    Jalons F R (L+1) j (ratio d w) := by
  have hd : 0 < d := by omega
  have hp : 0 ≤ ratio d t := by unfold ratio; positivity
  have hl : ratio d t < 1 :=
    (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast ht)
  have he : ratio d t ≤ ratio d w :=
    div_le_div_of_nonneg_right (by exact_mod_cast htw) (Nat.cast_nonneg _)
  refine ⟨pas h hn hnL (Nat.le_succ L) hj hjL ht hu hv hw hx.1 h1 h2 h3, ?_⟩
  intro N h4 hN
  apply le_trans _ (pow_le_pow_left₀ hp he _)
  by_cases hn' : N < L
  · exact hx.2 N h4 hn'
  · have hNL : N = L := by omega
    subst N
    have p := h.courbe L L L
    exact croissance _ p.nn p.carre p.milieu hn hnL.le hp (inverse p hn hnL hp hl hx.1)

theorem constant_fin {d t B M : ℕ} (hd : 0 < d) (hB : 2 ≤ B)
    (hc : 4096 * B * t^M ≤ d^M) :
    4096*(ratio d t)^M ≤ 1/(B:ℝ) := by
  have hBp : 0 < B := by omega
  have he : (4096:ℝ)*B*t^M ≤ (d:ℝ)^M := by exact_mod_cast hc
  unfold ratio
  rw [div_pow]
  field_simp
  linarith

theorem total {F R : Table} (h : Boite F R) (hA : Avance)
    {M d t B : ℕ} (hd : 0 < d) (hM : 10 ≤ M) (hB : 2 ≤ B)
    (hi : 4096 * B * t^M ≤ d^M) (hx : Jalons F R M (long M) (ratio d t))
    (N : ℕ) (hN : 8 ≤ N) : Controle R N M (1/(B:ℝ)) := by
  have ht : 0 ≤ ratio d t := by unfold ratio; positivity
  have hc := constant_fin hd hB hi
  by_cases hMN : M ≤ N
  · exact perpetuer h hA hM ht (by positivity)
      (one_div_le_one_div_of_le (by norm_num) (by exact_mod_cast hB)) hc hx.1 N hMN
  · exact ⟨_, ht, (le_mul_of_one_le_left (pow_nonneg ht M) (by norm_num : (1:ℝ) ≤ 4096)).trans hc,
      hx.2 N hN (by omega)⟩


end AxeEntier
end
end Module_Induction

-- ==== Part UnPas ====
section Module_UnPas

namespace AxePair

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Pour extraire le premier pas sur un vecteur, l'estimation au temps N sur ce
    seul vecteur suffit. La symétrie fournit la log-convexité aux temps voisins. -/
theorem un_pas {T : E →L[ℝ] E} (hT : ∀ u w, inner ℝ (T u) w = inner ℝ u (T w))
    {N : ℕ} (hN : 1 ≤ N) {t : ℝ} (ht : 0 ≤ t) (f : E)
    (hf : ‖(T^N) f‖^2 ≤ t^N * ‖T‖^(2*N) * ‖f‖^2) :
    ‖T f‖^2 ≤ t * ‖T‖^2 * ‖f‖^2 := by
  let a (n : ℕ) := ‖(T^n) f‖^2
  let s := t * ‖T‖^2
  have ha (n : ℕ) : 0 ≤ a n := sq_nonneg _
  have hs : 0 ≤ s := mul_nonneg ht (sq_nonneg _)
  have hc (j : ℕ) : a (j+1)^2 ≤ a j * a (j+2) := by
    have hu : ‖(T^(j+1)) f‖^2 ≤ ‖(T^j) f‖ * ‖(T^(j+2)) f‖ := by
      rw [← real_inner_self_eq_norm_sq ((T^(j+1)) f),
        show (T^(j+1)) f = T ((T^j) f) by rw [pow_succ', mul_apply_eq_comp],
        show (T^(j+2)) f = T (T ((T^j) f)) by
          rw [pow_succ' T (j+1), pow_succ' T j, mul_apply_eq_comp, mul_apply_eq_comp], hT]
      exact real_inner_le_norm _ _
    unfold a
    rw [← mul_pow]
    exact pow_le_pow_left₀ (sq_nonneg _) hu 2
  by_contra! hbad
  have hstart : s * a 0 < a 1 := by simpa [a, s] using hbad
  have step (j : ℕ) : s * a j < a (j+1) := by
    induction j with
    | zero => exact hstart
    | succ j ih =>
      have hp := (mul_nonneg hs (ha j)).trans_lt ih
      apply lt_of_mul_lt_mul_left _ (ha j)
      calc
        a j * (s * a (j+1)) = (s * a j) * a (j+1) := by ring
        _ < a (j+1)^2 := by rw [pow_two]; exact mul_lt_mul_of_pos_right ih hp
        _ ≤ a j * a (j+2) := hc j
  have stricte (j : ℕ) : s^(j+1) * a 0 < a (j+1) := by
    induction j with
    | zero => simpa using hstart
    | succ j ih =>
      rw [pow_succ' s (j+1), mul_assoc]
      exact (mul_le_mul_of_nonneg_left ih.le hs).trans_lt (step (j+1))
  have h := stricte (N-1)
  rw [Nat.sub_add_cancel hN] at h
  apply h.not_ge
  simpa only [s, a, pow_zero, one_apply_eq_self, mul_pow, ← pow_mul] using hf

/-- Une estimation de la puissance N sur l'orthogonal suffit pour toutes les
    puissances, sans restriction de parité ou de divisibilité. -/
theorem tous_pas {T : E →L[ℝ] E} (hT : ∀ u w, inner ℝ (T u) w = inner ℝ u (T w))
    {v : E} {c : ℝ} (hv : T v = c • v) {N : ℕ} (hN : 1 ≤ N)
    {t : ℝ} (ht : 0 ≤ t)
    (h : ∀ f : E, inner ℝ f v = 0 →
      ‖(T^N) f‖^2 ≤ t^N * ‖T‖^(2*N) * ‖f‖^2)
    (j : ℕ) (f : E) (hf : inner ℝ f v = 0) :
    ‖(T^j) f‖^2 ≤ t^j * ‖T‖^(2*j) * ‖f‖^2 := by
  induction j with
  | zero => simp
  | succ j ih =>
    have hj := MassGap.KernelGap.orth_pow hT hv j hf
    calc
      _ = ‖T ((T^j) f)‖^2 := by rw [pow_succ' T, mul_apply_eq_comp]
      _ ≤ t * ‖T‖^2 * ‖(T^j) f‖^2 := un_pas hT hN ht _ (h _ hj)
      _ ≤ t * ‖T‖^2 * (t^j * ‖T‖^(2*j) * ‖f‖^2) :=
        mul_le_mul_of_nonneg_left ih (by positivity)
      _ = t^(j+1) * ‖T‖^(2*(j+1)) * ‖f‖^2 := by
        rw [pow_succ t, Nat.mul_add, Nat.mul_one, pow_add]
        ring

end AxePair

end Module_UnPas

-- ==== Part UnPasHaar ====
section Module_UnPasHaar

noncomputable section
namespace AxePair
open MeasureTheory ChaineHaar

/-- Raccord sans choix de représentation du vecteur orthogonal.
    La puissance N peut être n'importe quel entier strictement positif. -/
theorem tous_pas_noyau {X : Type*} [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] {k : X → X → ℝ} (hsym : ∀ x y, k x y = k y x)
    {C : ℝ} (hkm : Measurable (Function.uncurry k)) (hC0 : 0 ≤ C)
    (hkb : ∀ x y, |k x y| ≤ C) {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c)
    {N : ℕ} (hN : 1 ≤ N) {t : ℝ} (ht : 0 ≤ t) :
    let K := MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ
    (∀ f : Lp ℝ 2 μ, (∫ y, φ y * (f : X → ℝ) y ∂μ) = 0 →
      ‖(K^N) f‖^2 ≤ t^N * ‖K‖^(2*N) * ‖f‖^2) →
    ∀ f : Lp ℝ 2 μ, (∫ y, φ y * (f : X → ℝ) y ∂μ) = 0 →
      ‖K f‖^2 ≤ t * ‖K‖^2 * ‖f‖^2 ∧
      ∀ j : ℕ, ‖(K^j) f‖^2 ≤ t^j * ‖K‖^(2*j) * ‖f‖^2 := by
  intro K h f hf
  have hsa : IsSelfAdjoint K :=
    MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm k C hkm hC0 hkb μ hsym
  have hT : ∀ u w : Lp ℝ 2 μ, inner ℝ (K u) w = inner ℝ u (K w) :=
    fun u w => hsa.isSymmetric u w
  refine ⟨un_pas hT hN ht f (h f hf), ?_⟩
  obtain ⟨hφm, ⟨B,hφb⟩, _, _, heig, _⟩ := hφ
  let v := MassGap.KernelGap.vac (μ := μ) hφm hφb
  have hKv : K v = c • v := MassGap.KernelGap.K_vac hkm hC0 hkb hφm hφb heig
  have hi (g : Lp ℝ 2 μ) : inner ℝ g v = ∫ y, φ y * (g : X → ℝ) y ∂μ :=
    MassGap.KernelGap.inner_vac hφm hφb g
  exact fun j => tous_pas hT hKv hN ht
    (fun g hg => h g ((hi g).symm.trans hg)) j f ((hi f).trans hf)

abbrev TrancheP (P : ℕ) := BoiteWilson.Lien3 P P P → unitary (Quaternion ℝ)

/-- Version concrète pour un cube de côté P, de parité quelconque. -/
theorem tous_pas_transfert {β : ℝ} {P : ℕ} {C : ℝ} (hC0 : 0 ≤ C)
    (hkb : ∀ x y, |Haar.noyauT β P P P x y| ≤ C)
    {φ : TrancheP P → ℝ} {c : ℝ}
    (hφ : Noyau.EstPropre (Haar.mesTranche P P P) (Haar.noyauT β P P P) φ c)
    {N : ℕ} (hN : 1 ≤ N) {t : ℝ} (ht : 0 ≤ t) :
    let K := transfertP β P C hC0 hkb
    (∀ f : Lp ℝ 2 (Haar.mesTranche P P P),
      (∫ y, φ y * (f : TrancheP P → ℝ) y ∂(Haar.mesTranche P P P)) = 0 →
      ‖(K^N) f‖^2 ≤ t^N * ‖K‖^(2*N) * ‖f‖^2) →
    ∀ f : Lp ℝ 2 (Haar.mesTranche P P P),
      (∫ y, φ y * (f : TrancheP P → ℝ) y ∂(Haar.mesTranche P P P)) = 0 →
      ‖K f‖^2 ≤ t * ‖K‖^2 * ‖f‖^2 ∧
      ∀ j : ℕ, ‖(K^j) f‖^2 ≤ t^j * ‖K‖^(2*j) * ‖f‖^2 :=
  tous_pas_noyau (Haar.mesTranche P P P) (Haar.noyauT_symm β P P P)
    (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β P P P)) hC0 hkb hφ hN ht

end AxePair
end

end Module_UnPasHaar

-- ==== Part Sortie ====
section Module_Sortie

noncomputable section
namespace AxeEntier
open MeasureTheory Real ChaineHaar SeuilOptimal
open AxePair (transfertP TrancheP)

/-- La lettre t désigne ici le rapport spectral par pas, et non son carré. -/
def Sortie (β : ℝ) (P M : ℕ) (σ : ℝ) : Prop :=
  ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β P P P x y| ≤ C)
      (φ : TrancheP P → ℝ) (c t : ℝ),
    let K := transfertP β P C hC0 hkb
    Noyau.EstPropre (Haar.mesTranche P P P) (Haar.noyauT β P P P) φ c ∧
    0 < c ∧ c = ‖K‖ ∧ 0 ≤ t ∧ t^M ≤ σ ∧
    ∀ f : Lp ℝ 2 (Haar.mesTranche P P P),
      (∫ y, φ y * (f : TrancheP P → ℝ) y ∂(Haar.mesTranche P P P)) = 0 →
      (∀ j : ℕ, ‖(K^j) f‖^2 ≤ t^(2*j) * ‖K‖^(2*j) * ‖f‖^2) ∧
      (∀ lam : ℝ, f ≠ 0 → K f = lam • f → |lam|^M ≤ σ * ‖K‖^M)

theorem paires {f r : ℕ → ℝ} (p : Profil f r) :
    AxePair.Profil (fun j => f (2*j)) (fun j => r (2*j)) := by
  obtain ⟨a,ha⟩ := p.forme
  refine ⟨fun i hi => p.nn _ (by omega), fun i j hi hj => p.mono _ _ (by omega) (by omega),
    fun i hi => p.carre _ (by omega),
    fun i j k hi hj hk hij => p.milieu _ _ _ (by omega) (by omega) (by omega) (by omega),
    2*a, ?_⟩
  intro i hi
  rw [ha (2*i) (by omega)]
  push_cast
  ring

theorem spectre (σ : ℝ) (hσ : 0 ≤ σ) (β : ℝ) (R : Table)
    (h : Boite (Haar.FHaar β) R)
    (P M : ℕ) (hP : 8 ≤ P) (hc : Controle R P M σ) : Sortie β P M σ := by
  obtain ⟨t, ht, htM, htP⟩ := hc
  have p := h.courbe P P P
  have hk := Haar.noyauT_borne β P P P
  have hsym := Haar.noyauT_symm β P P P
  obtain ⟨C, hC0, hkb, φ, c, hφ, hnorm⟩ :=
    existe_estPropre_norme (Haar.mesTranche P P P)
      (Haar.noyauT_continu β P P P) hsym (Haar.noyauT_pos β P P P)
  let A := Noyau.cyc (Haar.mesTranche P P P) (Haar.noyauT β P P P)
  have hfa := faitsPairs_cyc_of_estPropre (Haar.mesTranche P P P) hk hsym hφ
  have hA : ∀ i : ℕ, 3 ≤ i → Haar.FHaar β P P P (2*i) = log (A (2*i)) :=
    fun i _ => congrArg log (Haar.ZHaar_cyc β P P P (2*i))
  have hr := Pair.repSeq3_of_faitsPairs (F:=fun _ _ _ d => Haar.FHaar β P P P d)
      (a:=P) (b:=P) (c:=P) hfa hA
  have hexc : A (2*P) / |c|^(2*P) - 1 ≤ (t^2)^P := by
    refine le_trans (AxePair.compatibilite (paires p) _ hr.1 hr.2.1 hr.2.2.2 P (by omega)) ?_
    apply le_trans (p.carre P (by omega))
    rw [← pow_mul, Nat.mul_comm, pow_mul]
    exact pow_le_pow_left₀ (p.nn _ (by omega)) htP 2
  let K := transfertP β P C hC0 hkb
  have he : |c| = ‖K‖ := hnorm
  have hp := (signe_estPropre_SU2Haar β P P P hφ).1
  have hb (f : Lp ℝ 2 (Haar.mesTranche P P P))
      (hf : (∫ y, φ y * (f : TrancheP P → ℝ) y ∂(Haar.mesTranche P P P)) = 0) :
      ‖((K^P) f)‖^2 ≤ (t^2)^P * ‖K‖^(2*P) * ‖f‖^2 := by
    rw [← he]
    exact borne_operateur_orthogonal (Haar.mesTranche P P P) hk hsym
      (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β P P P)) hC0 hkb hφ
      (show 1 ≤ P by omega) hexc f hf
  refine ⟨C,hC0,hkb,φ,c,t,hφ,hp,(abs_of_pos hp).symm.trans he,ht,htM,?_⟩
  intro f hf
  have hn := AxePair.tous_pas_transfert hC0 hkb hφ (show 1 ≤ P by omega) (sq_nonneg t) hb f hf
  refine ⟨fun j => ?_, fun lam hf0 hfl => ?_⟩
  · rw [pow_mul t]
    exact hn.2 j
  · have hs : (t^2)^M ≤ σ^2 := by
      rw [← pow_mul, Nat.mul_comm, pow_mul]
      exact pow_le_pow_left₀ (by positivity) htM 2
    have hu := AxePair.puissance (sq_nonneg σ) (abs_nonneg _) (norm_nonneg _) (sq_nonneg t)
      (by omega : 1 ≤ P) hs (valeur_propre_le_of_borne K hf0 hfl (hb f hf))
    rw [Nat.mul_comm 2 M, pow_mul, pow_mul, ← mul_pow] at hu
    exact le_of_sq_le_sq hu (mul_nonneg hσ (pow_nonneg (norm_nonneg _) _))

end AxeEntier
end
end Module_Sortie

-- ==== Part Avance ====
section Module_Avance

namespace AxePair

/-- Bernoulli à droite puis à gauche de 1. -/
private theorem facteur_entier {k : ℕ} (hk : 1 ≤ k) :
    (1 + 27 / (10 * (k : ℝ))) ^ k ≤ 16 := by
  have hk1 : (1 : ℝ) ≤ k := by exact_mod_cast hk
  have hk0 : (0 : ℝ) < k := by linarith
  let z : ℝ := 27 / (1000 * (k : ℝ))
  have hz : 0 ≤ z := by unfold z; positivity
  have hmul : (k : ℝ) * z = 27 / 1000 := by unfold z; field_simp
  have hz1 : z ≤ 27 / 1000 := hmul ▸ le_mul_of_one_le_left hz hk1
  have hn : 0 ≤ 1 - z := by linarith
  have hu : 1 + 27 / (10 * (k : ℝ)) ≤ (1 + z)^100 := by
    calc
      _ = 1 + ((100 : ℕ) : ℝ) * z := by unfold z; push_cast; field_simp; ring
      _ ≤ _ := one_add_mul_le_pow (by linarith : -2 ≤ z) 100
  have hf : (973 : ℝ) / 1000 ≤ (1 - z)^k := by
    calc
      _ = 1 + (k : ℝ) * (-z) := by linarith
      _ ≤ (1 + -z)^k := one_add_mul_le_pow (by linarith : -2 ≤ -z) k
      _ = _ := by rw [sub_eq_add_neg]
  have hc : (1 + z)^k * (1 - z)^k ≤ 1 := by
    rw [← mul_pow]
    exact pow_le_one₀ (by positivity) (by nlinarith [sq_nonneg z])
  calc
    _ ≤ ((1 + z)^100)^k := pow_le_pow_left₀ (by positivity) hu k
    _ = ((1 + z)^k)^100 := by rw [← pow_mul, Nat.mul_comm 100, pow_mul]
    _ ≤ _ := by
      apply le_of_mul_le_mul_right _ (by norm_num : (0 : ℝ) < (973 / 1000 : ℝ)^100)
      calc
        _ ≤ ((1 + z)^k)^100 * ((1 - z)^k)^100 :=
          mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) hf 100) (by positivity)
        _ ≤ 1 := by rw [← mul_pow]; exact pow_le_one₀ (by positivity) hc
        _ ≤ _ := by norm_num

/-- Extraire le plafond commun aux trois étapes, y compris si L est impair. -/
private theorem plafond_entier {L : ℕ} (h10 : 10 ≤ L) {v : ℝ} (h0 : 0 ≤ v)
    (hh : (8192 * v ^ L) ^ (L + 1) ≤ 4096) :
    v < 1 ∧ v ^ (L/2) ≤ 1/40 := by
  have h11 : (8192 * v ^ L)^11 ≤ 4096 := by
    rcases le_total (8192 * v ^ L) 1 with h | h
    · exact (pow_le_one₀ (by positivity) h).trans (by norm_num)
    · exact (pow_le_pow_right₀ h (by omega : 11 ≤ L + 1)).trans hh
  have he : (v ^ L)^11 ≤ 4096 / 8192^11 := by
    apply (le_div_iff₀' (by norm_num : (0 : ℝ) < 8192^11)).mpr
    rwa [mul_pow] at h11
  have hv : v < 1 := by
    by_contra! h
    exact (by norm_num : ¬(1 : ℝ) ≤ 4096 / 8192^11)
      ((one_le_pow₀ (one_le_pow₀ h)).trans he)
  refine ⟨hv, enlever (by norm_num : (0 : ℝ) ≤ 1 / 40) (by norm_num : 1 ≤ 121) ?_⟩
  calc
    (v ^ (L/2))^121 = v ^ ((L/2) * 121) := (pow_mul _ _ _).symm
    _ ≤ v ^ (L * 11 * 5) := pow_le_pow_of_le_one h0 hv.le (by omega)
    _ = ((v ^ L)^11)^5 := by rw [pow_mul, pow_mul]
    _ ≤ ((4096 : ℝ) / 8192^11)^5 := pow_le_pow_left₀ (by positivity) he 5
    _ ≤ (1 / 40 : ℝ)^121 := by norm_num

/-- La progression après trois axes vérifie l'invariant de passage à la taille suivante. -/
theorem avance_entiere : Avance := by
  intro L h10 t ht htp
  let v := t * facteur L ^ 3
  have hk : 1 ≤ L * (L + 1) := Nat.mul_pos (by omega) (by omega)
  have hu : facteur L ^ (L * (L + 1)) ≤ 16 := by
    simpa [facteur, mul_assoc] using facteur_entier hk
  have hp : 0 ≤ facteur L := by unfold facteur; positivity
  have h0 : 0 ≤ v := by unfold v; positivity
  have hpow : (v ^ L)^(L + 1) ≤ 4096 * (t ^ L)^(L + 1) := by
    calc
      _ = (t * facteur L ^ 3) ^ (L * (L + 1)) := (pow_mul _ _ _).symm
      _ = (facteur L ^ (L * (L + 1)))^3 * (t ^ L)^(L + 1) := by
        rw [mul_pow, ← pow_mul (facteur L) 3, Nat.mul_comm 3, pow_mul _ _ 3, pow_mul t, mul_comm]
      _ ≤ (16 : ℝ)^3 * (t ^ L)^(L + 1) :=
        mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (by positivity) hu 3) (by positivity)
      _ = _ := by norm_num
  have hh : (8192 * v ^ L) ^ (L + 1) ≤ 4096 := by
    rw [mul_pow]
    calc
      _ ≤ (8192 : ℝ)^(L + 1) * (4096 * (t ^ L)^(L + 1)) :=
        mul_le_mul_of_nonneg_left hpow (by positivity)
      _ = 4096 * (8192 * t ^ L) ^ (L + 1) := by rw [mul_pow]; ring
      _ ≤ 4096 * 1 :=
        mul_le_mul_of_nonneg_left (pow_le_one₀ (by positivity) (by linarith)) (by norm_num)
      _ = _ := mul_one _
  obtain ⟨hv, hvj⟩ := plafond_entier h10 h0 hh
  refine ⟨hv, hvj, ?_⟩
  calc
    (4096 * v ^ (L + 1))^L = (4096 : ℝ)^L * (v ^ L)^(L + 1) := by
      rw [mul_pow, ← pow_mul v, Nat.mul_comm (L + 1) L, pow_mul v]
    _ ≤ (4096 : ℝ)^L * (4096 * (t ^ L)^(L + 1)) :=
      mul_le_mul_of_nonneg_left hpow (by positivity)
    _ = (4096 * t ^ L)^(L + 1) := by rw [mul_pow, pow_succ (4096 : ℝ) L]; ring

end AxePair


end Module_Avance

-- ==== Part Amorce ====
section Module_Amorce

noncomputable section
namespace AxeEntier
open Real

/-- b est un temps de référence situé strictement après la durée T et au plus à min(2T,L). -/
def Initiale (d t c e j b T : ℕ) : Prop :=
  (d^b + t^b)^(2*T) * (e*j)^j ≤ (d^T + t^T)^(2*b) * (e*j - b*c)^j

theorem normaliser {d t c e j b T : ℕ} (hd : 0 < d) (he : 0 < e)
    (hj : 0 < j) (hce : b*c < e*j) (hi : Initiale d t c e j b T) :
    (b:ℝ)*(c/e:ℝ) ≤
      2*b*log (1+ratio d t^T) - 2*T*log (1+ratio d t^b) := by
  have hd0 : (0:ℝ) < d := by positivity
  have h0 : (0:ℝ) < (e:ℝ)*j := by positivity
  have h1 : (b:ℝ)*c < (e:ℝ)*j := by exact_mod_cast hce
  have ht : 0 ≤ ratio d t := by unfold ratio; positivity
  have hh : ((d:ℝ)^b+t^b)^(2*T) * ((e:ℝ)*j)^j ≤
            ((d:ℝ)^T+t^T)^(2*b) * ((e:ℝ)*j-b*c)^j := by
    unfold Initiale at hi
    have hu := Nat.cast_le (α := ℝ) |>.mpr hi
    push_cast [Nat.cast_sub hce.le] at hu
    exact hu
  have hx (n : ℕ) : 1 + ratio d t ^ n = ((d:ℝ)^n+t^n)/(d:ℝ)^n := by
    unfold ratio
    rw [div_pow,add_div,div_self (by positivity)]
  have heq : ((d:ℝ)^b)^(2*T) = ((d:ℝ)^T)^(2*b) := by
    simp only [← pow_mul]
    congr 1
    ring
  have h2 : (1+ratio d t^b)^(2*T) * ((e:ℝ)*j)^j ≤
        (1+ratio d t^T)^(2*b) * ((e:ℝ)*j-b*c)^j := by
    rw [hx,hx,div_pow,div_pow,div_mul_eq_mul_div,div_mul_eq_mul_div,heq]
    exact div_le_div_of_nonneg_right hh (by positivity)
  have h3 : (1+ratio d t^b)^(2*T) ≤
        (1+ratio d t^T)^(2*b) * exp (-((b:ℝ)*(c/e:ℝ))) := by
    have hz : ((e:ℝ)*j-b*c)/((e:ℝ)*j) ≤ exp (-((b:ℝ)*(c/e:ℝ))/(j:ℝ)) := by
      rw [show ((e:ℝ)*j-b*c)/((e:ℝ)*j) = -((b:ℝ)*(c/e:ℝ))/(j:ℝ) + 1 by field_simp; ring]
      exact add_one_le_exp _
    have hv := pow_le_pow_left₀ (div_nonneg (sub_nonneg.mpr h1.le) h0.le) hz j
    rw [← Real.exp_nat_mul, show (j:ℝ) * (-((b:ℝ)*(c/e:ℝ))/(j:ℝ)) = -((b:ℝ)*(c/e:ℝ)) by field_simp,
        div_pow] at hv
    refine le_trans ?_ (mul_le_mul_of_nonneg_left hv (by positivity))
    rw [← mul_div_assoc,le_div_iff₀ (by positivity)]
    exact h2
  have hr := Real.log_le_log (by positivity) h3
  rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_exp, Real.log_pow] at hr
  push_cast at hr
  linarith

theorem amorce {f r : ℕ → ℝ} (p : Profil f r)
    {d t c e j b T L n : ℕ} (hd : 0 < d) (he : 0 < e)
    (hj : 0 < j) (hce : b*c < e*j) (ht : t < d) (hT : 2 ≤ T)
    (hTb : T < b) (hb : b ≤ 2*T) (hbL : b ≤ L) (hn : T ≤ n) (hnb : n ≤ b)
    (hi : Initiale d t c e j b T)
    (hQ : 2*f T - f (2*T) ≤ (c:ℝ) / e) :
    Bon f L n (ratio d t) := by
  have ht0 : 0 ≤ ratio d t := by unfold ratio; positivity
  have ht1 : ratio d t < 1 := (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast ht)
  apply borne_croisee p hT hTb hn hnb hbL ht0 ht1
  have h0 := ordonne p (by omega : 2 ≤ b) hb
  push_cast at h0
  have hh := normaliser hd he hj hce hi
  unfold Bon
  linarith only [h0,hh,mul_le_mul_of_nonneg_left hQ (Nat.cast_nonneg (α:=ℝ) b)]

end AxeEntier
end
end Module_Amorce

-- ==== Part Section ====
section Module_Section

noncomputable section
namespace AxeEntier
open MeasureTheory Real ChaineHaar SeuilOptimal
open AxePair (long facteur Avance transfertP TrancheP)

def Historique (S : ℕ) (F R : Table) (L n : ℕ) (t : ℝ) : Prop :=
  Bon (F L L L) L n t ∧ ∀ N, S ≤ N → N < L → R N N N N ≤ t^N


theorem prolonger {S : ℕ} {F R : Table} (h : Boite F R) {L n j d t u v w : ℕ}
    (hn : 2 ≤ n) (hnL : n < L) (hj : n ≤ j) (hjL : j ≤ L)
    (ht : t < d) (hu : u < d) (hv : v < d) (hw : w < d) (htw : t ≤ w)
    (hx : Historique S F R L n (ratio d t))
    (h1 : Ligne d L (L+1) n t u) (h2 : Ligne d L (L+1) n u v) (h3 : Ligne d L (L+1) n v w) :
    Historique S F R (L+1) j (ratio d w) := by
  have hd : 0 < d := by omega
  have hp : 0 ≤ ratio d t := by unfold ratio; positivity
  have hl : ratio d t < 1 :=
    (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast ht)
  have he : ratio d t ≤ ratio d w :=
    div_le_div_of_nonneg_right (by exact_mod_cast htw) (Nat.cast_nonneg _)
  refine ⟨pas h hn hnL (Nat.le_succ L) hj hjL ht hu hv hw hx.1 h1 h2 h3, ?_⟩
  intro N h4 hN
  apply le_trans _ (pow_le_pow_left₀ hp he _)
  by_cases hn' : N < L
  · exact hx.2 N h4 hn'
  · have hNL : N = L := by omega
    subst N
    have p := h.courbe L L L
    exact croissance _ p.nn p.carre p.milieu hn hnL.le hp (inverse p hn hnL hp hl hx.1)


theorem toutes {S : ℕ} {F R : Table} (h : Boite F R) (hA : Avance)
    {M d t B : ℕ} (hd : 0 < d) (hM : 10 ≤ M) (hB : 2 ≤ B)
    (hi : 4096 * B * t^M ≤ d^M) (hx : Historique S F R M (long M) (ratio d t))
    (N : ℕ) (hN : S ≤ N) : Controle R N M (1/(B:ℝ)) := by
  have ht : 0 ≤ ratio d t := by unfold ratio; positivity
  have hc := constant_fin hd hB hi
  by_cases hMN : M ≤ N
  · exact perpetuer h hA hM ht (by positivity)
      (one_div_le_one_div_of_le (by norm_num) (by exact_mod_cast hB)) hc hx.1 N hMN
  · exact ⟨_, ht, (le_mul_of_one_le_left (pow_nonneg ht M) (by norm_num : (1:ℝ) ≤ 4096)).trans hc,
      hx.2 N hN (by omega)⟩



theorem spectreLibre (σ : ℝ) (hσ : 0 ≤ σ) (β : ℝ) (R : Table)
    (h : Boite (Haar.FHaar β) R)
    (P M : ℕ) (hP : 4 ≤ P) (hc : Controle R P M σ) : Sortie β P M σ := by
  obtain ⟨t, ht, htM, htP⟩ := hc
  have p := h.courbe P P P
  have hk := Haar.noyauT_borne β P P P
  have hsym := Haar.noyauT_symm β P P P
  obtain ⟨C, hC0, hkb, φ, c, hφ, hnorm⟩ :=
    existe_estPropre_norme (Haar.mesTranche P P P)
      (Haar.noyauT_continu β P P P) hsym (Haar.noyauT_pos β P P P)
  let A := Noyau.cyc (Haar.mesTranche P P P) (Haar.noyauT β P P P)
  have hfa := faitsPairs_cyc_of_estPropre (Haar.mesTranche P P P) hk hsym hφ
  have hA : ∀ i : ℕ, 3 ≤ i → Haar.FHaar β P P P (2*i) = log (A (2*i)) :=
    fun i _ => congrArg log (Haar.ZHaar_cyc β P P P (2*i))
  have hr := Pair.repSeq3_of_faitsPairs (F:=fun _ _ _ d => Haar.FHaar β P P P d)
      (a:=P) (b:=P) (c:=P) hfa hA
  have hexc : A (2*P) / |c|^(2*P) - 1 ≤ (t^2)^P := by
    refine le_trans (AxePair.compatibilite (paires p) _ hr.1 hr.2.1 hr.2.2.2 P (by omega)) ?_
    apply le_trans (p.carre P (by omega))
    rw [← pow_mul, Nat.mul_comm, pow_mul]
    exact pow_le_pow_left₀ (p.nn _ (by omega)) htP 2
  let K := transfertP β P C hC0 hkb
  have he : |c| = ‖K‖ := hnorm
  have hp := (signe_estPropre_SU2Haar β P P P hφ).1
  have hb (f : Lp ℝ 2 (Haar.mesTranche P P P))
      (hf : (∫ y, φ y * (f : TrancheP P → ℝ) y ∂(Haar.mesTranche P P P)) = 0) :
      ‖((K^P) f)‖^2 ≤ (t^2)^P * ‖K‖^(2*P) * ‖f‖^2 := by
    rw [← he]
    exact borne_operateur_orthogonal (Haar.mesTranche P P P) hk hsym
      (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β P P P)) hC0 hkb hφ
      (show 1 ≤ P by omega) hexc f hf
  refine ⟨C,hC0,hkb,φ,c,t,hφ,hp,(abs_of_pos hp).symm.trans he,ht,htM,?_⟩
  intro f hf
  have hn := AxePair.tous_pas_transfert hC0 hkb hφ (show 1 ≤ P by omega) (sq_nonneg t) hb f hf
  refine ⟨fun j => ?_, fun lam hf0 hfl => ?_⟩
  · rw [pow_mul t]
    exact hn.2 j
  · have hs : (t^2)^M ≤ σ^2 := by
      rw [← pow_mul, Nat.mul_comm, pow_mul]
      exact pow_le_pow_left₀ (by positivity) htM 2
    have hu := AxePair.puissance (sq_nonneg σ) (abs_nonneg _) (norm_nonneg _) (sq_nonneg t)
      (by omega : 1 ≤ P) hs (valeur_propre_le_of_borne K hf0 hfl (hb f hf))
    rw [Nat.mul_comm 2 M, pow_mul, pow_mul, ← mul_pow] at hu
    exact le_of_sq_le_sq hu (mul_nonneg hσ (pow_nonneg (norm_nonneg _) _))


theorem initial {S : ℕ} {F R : Table} (h : Boite F R)
    {d t c e j b T n : ℕ} (hd : 0 < d) (he : 0 < e)
    (hj : 0 < j) (hce : b*c < e*j) (ht : t < d) (hT : 2 ≤ T)
    (hTb : T < b) (hb : b ≤ 2*T) (hbL : b ≤ S) (hn : T ≤ n) (hnb : n ≤ b)
    (hi : Initiale d t c e j b T)
    (hQ : 2*F S S S T - F S S S (2*T) ≤ (c:ℝ) / e) :
    Historique S F R S n (ratio d t) := by
  exact ⟨amorce (h.courbe S S S) hd he hj hce ht hT hTb hb hbL hn hnb hi hQ,
    fun N h1 h2 => by omega⟩

end AxeEntier
end
end Module_Section

-- ==== Part AxesLibres ====
section Module_AxesLibres

noncomputable section
namespace Rectangles
open AxeEntier Real

/-- Une seule longueur est augmentée si elle n'a pas encore atteint le côté voulu.
    La longueur temporelle de référence L reste la même pendant les trois passages. -/
theorem axe {F R : Table} (h : Boite F R) (a b c : ℕ)
    {n L : ℕ} (hn : 2 ≤ n) (hnL : n < L)
    {t v : ℝ} (ht : 0 ≤ t) (ht1 : t < 1) (hv : 0 ≤ v)
    (hx : Bon (F (min a L) b c) L n t)
    (htest : (1+t^n)^(L+1) * (1+v^L)^n ≤ (1+v^n)^L * (1+t^(L+1))^n) :
    Bon (F b c (min a (L+1))) L n v := by
  by_cases ha : L < a
  · rw [min_eq_right (by omega : L ≤ a)] at hx
    rw [min_eq_right (by omega : L+1 ≤ a)]
    exact un_axe h b c hn hnL (by omega) ht ht1 hv hx htest
  rw [min_eq_left (by omega : a ≤ L)] at hx
  rw [min_eq_left (by omega : a ≤ L+1)]
  have he : F b c a = F a b c := funext (fun i => (h.perm a b c i).symm)
  rw [he]
  have hlog := Real.log_le_log (show (0:ℝ) < (1+t^n)^(L+1) * (1+v^L)^n by positivity) htest
  rw [Real.log_mul (by positivity) (by positivity), Real.log_mul (by positivity) (by positivity),
    Real.log_pow, Real.log_pow, Real.log_pow, Real.log_pow] at hlog
  push_cast at hlog
  have h0 := Real.log_nonneg (show 1 ≤ 1+t^n by exact le_add_of_nonneg_right (by positivity))
  have h1 := Real.log_le_log (show 0 < 1+t^(L+1) by positivity)
    (add_le_add_right (pow_le_pow_of_le_one ht ht1.le (Nat.le_succ L)) 1)
  unfold Bon at hx ⊢
  linarith only [hx,hlog,h0,mul_le_mul_of_nonneg_left h1 (Nat.cast_nonneg (α:=ℝ) n)]

abbrev lire (F : Table) (U V W L : ℕ) := F (min U L) (min V L) (min W L)

theorem pas_libre (U V W : ℕ) {F R : Table} (h : Boite F R)
    {n L j : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hj : n ≤ j) (hjL : j ≤ L)
    {t u v w : ℝ} (ht : 0 ≤ t) (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w)
    (ht1 : t < 1) (hu1 : u < 1) (hv1 : v < 1) (hw1 : w < 1)
    (hx : Bon (lire F U V W L) L n t)
    (htu : (1+t^n)^(L+1) * (1+u^L)^n ≤ (1+u^n)^L * (1+t^(L+1))^n)
    (huv : (1+u^n)^(L+1) * (1+v^L)^n ≤ (1+v^n)^L * (1+u^(L+1))^n)
    (hvw : (1+v^n)^(L+1) * (1+w^L)^n ≤ (1+w^n)^L * (1+v^(L+1))^n) :
    Bon (lire F U V W (L+1)) (L+1) j w := by
  have h1 := axe h U (min V L) (min W L) hn hnL ht ht1 hu hx htu
  have h2 := axe h V (min W L) (min U (L+1)) hn hnL hu hu1 hv h1 huv
  have h3 := axe h W (min U (L+1)) (min V (L+1)) hn hnL hv hv1 hw h2 hvw
  exact borne_croisee (h.courbe _ _ _) hn hnL hj hjL (Nat.le_succ L) hw hw1 h3

end Rectangles
end
end Module_AxesLibres

end D4
