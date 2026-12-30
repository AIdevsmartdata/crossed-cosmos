import Mathlib

/-! # Ginibre's inequality with phases, and its consequences

`G` is a compact abelian group with Haar probability on which `(u,v) ↦ (u+v, u-v)` is onto
(a torus), `A k : G →+ ℝ/2πℤ` continuous characters, `K k ≥ 0` couplings, `a k` phases.
`Z K a = ∫ exp(Σ K_k cos(A_k θ + a_k)) dθ`. -/

open MeasureTheory Real Filter Topology Finset

namespace YM.Mur

/-- The circle `ℝ/2πℤ`. -/
abbrev T := AddCircle (2 * π)

noncomputable def cosT : T → ℝ := Real.cos_periodic.lift
noncomputable def sinT : T → ℝ := Real.sin_periodic.lift

lemma cosT_coe (t : ℝ) : cosT (t : T) = cos t := rfl
lemma sinT_coe (t : ℝ) : sinT (t : T) = sin t := rfl

lemma cont_cosT : Continuous cosT := continuous_coinduced_dom.2 continuous_cos
lemma cont_sinT : Continuous sinT := continuous_coinduced_dom.2 continuous_sin

lemma abs_cosT (x : T) : |cosT x| ≤ 1 := by
  induction x using QuotientAddGroup.induction_on
  exact abs_cos_le_one _

/-! ### The positive kernel -/

section Kernel
variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] (μ : Measure X) [IsFiniteMeasure μ]

lemma integrable_cont {Y : Type*} [TopologicalSpace Y] [CompactSpace Y] [MeasurableSpace Y]
    [OpensMeasurableSpace Y] (ν : Measure Y) [IsFiniteMeasure ν] {f : Y → ℝ} (hf : Continuous f) :
    Integrable f ν :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace f)

variable {κ : Type*} [Fintype κ] {c : κ → ℝ} {f : κ → X → ℝ} {g : X → ℝ}

/-- `0 ≤ ∫∫ exp(Σ c_k f_k(u) f_k(v)) g(u) g(v)` for `c ≥ 0`: expand the exponential. -/
theorem kernel_nonneg (hc : ∀ k, 0 ≤ c k) (cf : ∀ k, Continuous (f k)) (cg : Continuous g) :
    0 ≤ ∫ p : X × X, exp (∑ k, c k * f k p.1 * f k p.2) * (g p.1 * g p.2) ∂(μ.prod μ) := by
  classical
  set S := fun p : X × X => ∑ k, c k * f k p.1 * f k p.2 with hS
  have cS : Continuous S := continuous_finset_sum _ fun k _ =>
    (continuous_const.mul ((cf k).comp continuous_fst)).mul ((cf k).comp continuous_snd)
  have cgg : Continuous (fun p : X × X => g p.1 * g p.2) :=
    (cg.comp continuous_fst).mul (cg.comp continuous_snd)
  have term : ∀ n : ℕ, 0 ≤ ∫ p, S p ^ n * (g p.1 * g p.2) ∂(μ.prod μ) := by
    intro n
    set h := fun (w : Fin n → κ) (u : X) => (∏ i, f (w i) u) * g u with hh
    have ch : ∀ w, Continuous (h w) := fun w =>
      (continuous_finset_prod _ fun i _ => cf (w i)).mul cg
    have e : ∀ p : X × X, S p ^ n * (g p.1 * g p.2)
        = ∑ w : Fin n → κ, (∏ i, c (w i)) * (h w p.1 * h w p.2) := by
      intro p
      have : S p ^ n = ∑ w : Fin n → κ, ∏ i, (c (w i) * f (w i) p.1 * f (w i) p.2) := by
        rw [hS]
        simp only []
        rw [sum_pow']
        simp [Fintype.piFinset_univ]
      rw [this, Finset.sum_mul]
      refine sum_congr rfl fun w _ => ?_
      rw [prod_mul_distrib, prod_mul_distrib]
      simp only [hh]; ring
    simp only [e]
    rw [integral_finset_sum]
    swap
    · exact fun w _ => integrable_cont _ (continuous_const.mul
        (((ch w).comp continuous_fst).mul ((ch w).comp continuous_snd)))
    refine sum_nonneg fun w _ => ?_
    rw [integral_const_mul, integral_prod_mul (h w) (h w)]
    exact mul_nonneg (prod_nonneg fun i _ => hc _) (mul_self_nonneg _)
  obtain ⟨C, hC⟩ := (isCompact_univ (X := X × X)).exists_bound_of_continuousOn cS.continuousOn
  obtain ⟨D, hD⟩ := (isCompact_univ (X := X × X)).exists_bound_of_continuousOn cgg.continuousOn
  set F := fun (N : ℕ) (p : X × X) => (∑ n ∈ range N, S p ^ n / n.factorial) * (g p.1 * g p.2)
  have cF : ∀ N, Continuous (F N) := fun N =>
    (continuous_finset_sum _ fun n _ => (cS.pow n).div_const _).mul cgg
  have pos : ∀ N, 0 ≤ ∫ p, F N p ∂(μ.prod μ) := by
    intro N
    have e : ∀ p, F N p = ∑ n ∈ range N, (S p ^ n * (g p.1 * g p.2)) / n.factorial := by
      intro p
      simp only [F, Finset.sum_mul]
      exact sum_congr rfl fun n _ => by ring
    simp only [e]
    rw [integral_finset_sum]
    swap
    · exact fun n _ => integrable_cont _ (((cS.pow n).mul cgg).div_const _)
    refine sum_nonneg fun n _ => ?_
    rw [integral_div]
    exact div_nonneg (term n) (Nat.cast_nonneg _)
  have lim : Tendsto (fun N => ∫ p, F N p ∂(μ.prod μ)) atTop
      (𝓝 (∫ p, exp (S p) * (g p.1 * g p.2) ∂(μ.prod μ))) := by
    refine tendsto_integral_of_dominated_convergence (fun _ => exp C * D)
     (fun N => (cF N).aestronglyMeasurable) (integrable_const _) (fun N => ?_) ?_
    · refine Filter.Eventually.of_forall fun p => ?_
      have h1 := hC p (Set.mem_univ _)
      have h2 := hD p (Set.mem_univ _)
      show ‖_ * _‖ ≤ _
      rw [norm_mul]
      refine mul_le_mul ?_ h2 (norm_nonneg _) (exp_pos _).le
      refine (norm_sum_le _ _).trans ?_
      have e : ∀ n : ℕ, ‖S p ^ n / (n.factorial : ℝ)‖ = ‖S p‖ ^ n / n.factorial := by
        intro n; rw [norm_div, norm_pow, RCLike.norm_natCast]
      simp only [e]
      exact (sum_le_exp_of_nonneg (norm_nonneg _) N).trans (exp_le_exp.2 h1)
    · refine Filter.Eventually.of_forall fun p => ?_
      have h := (NormedSpace.expSeries_div_hasSum_exp (S p)).tendsto_sum_nat
      rw [← Real.exp_eq_exp_ℝ] at h
      exact h.mul_const _
  exact ge_of_tendsto' lim pos

end Kernel

/-! ### The model -/

section Model
variable {G : Type*} [AddCommGroup G] [TopologicalSpace G] [IsTopologicalAddGroup G]
  [CompactSpace G] [SecondCountableTopology G] [MeasurableSpace G] [BorelSpace G]
  (μ : Measure G) [IsProbabilityMeasure μ] [μ.IsAddHaarMeasure] [μ.IsNegInvariant]
  {κ : Type*} [Fintype κ] (A : κ → G →+ T)

/-- The energy `Σ K_k cos(A_k θ + a_k)`. -/
noncomputable def H (K a : κ → ℝ) (θ : G) : ℝ := ∑ k, K k * cosT (A k θ + (a k : T))

/-- The partition function. -/
noncomputable def Z (K a : κ → ℝ) : ℝ := ∫ θ, exp (H A K a θ) ∂μ

/-- Unnormalized mean of `cos(B θ + b)`. -/
noncomputable def N (K a : κ → ℝ) (B : G →+ T) (b : ℝ) : ℝ :=
  ∫ θ, cosT (B θ + (b : T)) * exp (H A K a θ) ∂μ

variable (cA : ∀ k, Continuous (A k))

include cA in
lemma cont_H (K a : κ → ℝ) : Continuous (H A K a) :=
  continuous_finset_sum _ fun k _ => continuous_const.mul
    (cont_cosT.comp ((cA k).add continuous_const))

lemma cont_shift {B : G →+ T} (cB : Continuous B) (b : ℝ) :
    Continuous (fun θ => cosT (B θ + (b : T))) :=
  cont_cosT.comp (cB.add continuous_const)

include cA in
lemma Z_pos (K a : κ → ℝ) : 0 < Z μ A K a := by
  apply (integral_pos_iff_support_of_nonneg (fun _ => (exp_pos _).le)
    (integrable_cont μ (cont_H A cA K a).rexp)).2
  rw [show Function.support (fun θ => exp (H A K a θ)) = Set.univ from
    Set.eq_univ_of_forall (fun _ => (exp_pos _).ne'), measure_univ]
  exact zero_lt_one

variable (hsurj : Function.Surjective fun p : G × G => (p.1 + p.2, p.1 - p.2))

include hsurj in
/-- The change of variables `θ = u+v`, `θ' = u-v` preserves Haar measure. -/
lemma integral_change {F : G × G → ℝ} (cF : Continuous F) :
    ∫ p, F p ∂(μ.prod μ) = ∫ p, F (p.1 + p.2, p.1 - p.2) ∂(μ.prod μ) := by
  let φ : G × G →+ G × G :=
    AddMonoidHom.prod (AddMonoidHom.fst G G + AddMonoidHom.snd G G)
      (AddMonoidHom.fst G G - AddMonoidHom.snd G G)
  have cφ : Continuous φ :=
    (continuous_fst.add continuous_snd).prodMk (continuous_fst.sub continuous_snd)
  have mp : MeasurePreserving φ (μ.prod μ) (μ.prod μ) :=
    φ.measurePreserving cφ hsurj rfl
  have h := integral_map (μ := μ.prod μ) (φ := φ) cφ.aemeasurable (f := F)
    cF.aestronglyMeasurable
  rw [mp.map_eq] at h
  exact h

/-- The reflection `v ↦ -v` in the second variable. -/
lemma integral_neg_snd {F : G × G → ℝ} (cF : Continuous F) :
    ∫ p, F (p.1, -p.2) ∂(μ.prod μ) = ∫ p, F p ∂(μ.prod μ) := by
  have c' : Continuous (fun p : G × G => F (p.1, -p.2)) :=
    cF.comp (continuous_fst.prodMk continuous_snd.neg)
  rw [integral_prod _ (integrable_cont _ c'), integral_prod _ (integrable_cont _ cF)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
  exact integral_neg_eq_self (fun v => F (u, v)) μ

lemma cos_add_cos_pm (x y : T) (a : ℝ) :
    cosT (x + y) + cosT (x - y + (a : T))
      = 2 * cosT (x + ((a / 2 : ℝ) : T)) * cosT (y - ((a / 2 : ℝ) : T)) := by
  induction x using QuotientAddGroup.induction_on with | _ x => ?_
  induction y using QuotientAddGroup.induction_on with | _ y => ?_
  show cos (x + y) + cos (x - y + a) = 2 * cos (x + a / 2) * cos (y - a / 2)
  rw [cos_add_cos]; congr 2 <;> ring_nf

lemma cos_sub_cos_pm (x y : T) (a : ℝ) :
    cosT (x + y) - cosT (x - y + (a : T))
      = -2 * sinT (x + ((a / 2 : ℝ) : T)) * sinT (y - ((a / 2 : ℝ) : T)) := by
  induction x using QuotientAddGroup.induction_on with | _ x => ?_
  induction y using QuotientAddGroup.induction_on with | _ y => ?_
  show cos (x + y) - cos (x - y + a) = -2 * sin (x + a / 2) * sin (y - a / 2)
  rw [cos_sub_cos]; congr 2 <;> ring_nf

lemma cos_neg_sub (x c : T) : cosT (-x - c) = cosT (x + c) := by
  induction x using QuotientAddGroup.induction_on with | _ x => ?_
  induction c using QuotientAddGroup.induction_on with | _ c => ?_
  show cos (-x - c) = cos (x + c)
  rw [← cos_neg]; congr 1; ring

lemma sin_neg_sub (x c : T) : sinT (-x - c) = -sinT (x + c) := by
  induction x using QuotientAddGroup.induction_on with | _ x => ?_
  induction c using QuotientAddGroup.induction_on with | _ c => ?_
  show sin (-x - c) = -sin (x + c)
  rw [← sin_neg]; congr 1; ring

include cA hsurj in
/-- **Ginibre with phases** (G1): `⟨cos(B + b)⟩_a ≤ ⟨cos B⟩_0`. -/
theorem ginibre_phase {K : κ → ℝ} (hK : ∀ k, 0 ≤ K k) (a : κ → ℝ) {B : G →+ T}
    (cB : Continuous B) (b : ℝ) :
    N μ A K a B b * Z μ A K 0 ≤ N μ A K 0 B 0 * Z μ A K a := by
  have c0 := (cont_H A cA K 0).rexp
  have ca := (cont_H A cA K a).rexp
  have cB0 := cont_shift cB 0
  have cBb := cont_shift cB b
  -- the difference as a double integral
  set F := fun p : G × G => exp (H A K 0 p.1 + H A K a p.2)
    * (cosT (B p.1) - cosT (B p.2 + (b : T))) with hF
  have cF : Continuous F :=
    (((cont_H A cA K 0).comp continuous_fst).add ((cont_H A cA K a).comp continuous_snd)).rexp.mul
      ((cont_cosT.comp (cB.comp continuous_fst)).sub (cBb.comp continuous_snd))
  have diff : ∫ p, F p ∂(μ.prod μ)
      = N μ A K 0 B 0 * Z μ A K a - N μ A K a B b * Z μ A K 0 := by
    have e : ∀ p : G × G, F p = (cosT (B p.1 + ((0 : ℝ) : T)) * exp (H A K 0 p.1))
          * exp (H A K a p.2)
        - exp (H A K 0 p.1) * (cosT (B p.2 + (b : T)) * exp (H A K a p.2)) := by
      intro p
      simp only [hF, exp_add, AddCircle.coe_zero, add_zero]; ring
    simp only [e]
    have i1 : Integrable (fun p : G × G => (cosT (B p.1 + ((0 : ℝ) : T)) * exp (H A K 0 p.1))
        * exp (H A K a p.2)) (μ.prod μ) :=
      integrable_cont _ (((cB0.mul c0).comp continuous_fst).mul (ca.comp continuous_snd))
    have i2 : Integrable (fun p : G × G => exp (H A K 0 p.1)
        * (cosT (B p.2 + (b : T)) * exp (H A K a p.2))) (μ.prod μ) :=
      integrable_cont _ ((c0.comp continuous_fst).mul ((cBb.mul ca).comp continuous_snd))
    rw [integral_sub i1 i2,
      integral_prod_mul (fun x => cosT (B x + ((0 : ℝ) : T)) * exp (H A K 0 x))
        (fun y => exp (H A K a y)),
      integral_prod_mul (fun x => exp (H A K 0 x))
        (fun y => cosT (B y + (b : T)) * exp (H A K a y))]
    unfold N Z
    ring
  -- change variables
  set f := fun (k : κ) (u : G) => cosT (A k u + ((a k / 2 : ℝ) : T)) with hf
  set g := fun u : G => sinT (B u + ((b / 2 : ℝ) : T)) with hg
  have cf : ∀ k, Continuous (f k) := fun k => cont_cosT.comp ((cA k).add continuous_const)
  have cg : Continuous g := cont_sinT.comp (cB.add continuous_const)
  have key : ∫ p, F p ∂(μ.prod μ)
      = 2 * ∫ p : G × G, exp (∑ k, (2 * K k) * f k p.1 * f k p.2) * (g p.1 * g p.2)
          ∂(μ.prod μ) := by
    rw [integral_change μ hsurj cF, ← integral_neg_snd μ, ← integral_const_mul]
    swap
    · exact cF.comp ((continuous_fst.add continuous_snd).prodMk
        (continuous_fst.sub continuous_snd))
    refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
    obtain ⟨u, v⟩ := p
    show F (u + -v, u - -v) = _
    have en : H A K 0 (u + -v) + H A K a (u - -v)
        = ∑ k, (2 * K k) * f k u * f k v := by
      unfold H
      rw [← sum_add_distrib]
      refine sum_congr rfl fun k _ => ?_
      have h := cos_add_cos_pm (A k u) (-(A k v)) (a k)
      have e1 : A k (u + -v) = A k u + -(A k v) := by rw [map_add, map_neg]
      have e2 : A k (u - -v) = A k u - -(A k v) := by rw [sub_neg_eq_add, sub_neg_eq_add, map_add]
      rw [e1, e2, Pi.zero_apply, AddCircle.coe_zero, add_zero, ← mul_add, h, cos_neg_sub]
      simp only [hf]; ring
    have diffB : cosT (B (u + -v)) - cosT (B (u - -v) + (b : T)) = 2 * (g u * g v) := by
      have h := cos_sub_cos_pm (B u) (-(B v)) b
      have e1 : B (u + -v) = B u + -(B v) := by rw [map_add, map_neg]
      have e2 : B (u - -v) = B u - -(B v) := by rw [sub_neg_eq_add, sub_neg_eq_add, map_add]
      rw [e1, e2, h, sin_neg_sub]
      simp only [hg]; ring
    simp only [hF]
    rw [en, diffB]; ring
  have pos := kernel_nonneg μ (c := fun k => 2 * K k) (f := f) (g := g)
    (fun k => mul_nonneg two_pos.le (hK k)) cf cg
  linarith

include cA hsurj in
/-- **First Griffiths inequality**: `⟨cos B⟩_0 ≥ 0`. -/
theorem griffiths_one {K : κ → ℝ} (hK : ∀ k, 0 ≤ K k) {B : G →+ T} (cB : Continuous B) :
    0 ≤ N μ A K 0 B 0 := by
  have h := ginibre_phase μ A cA hsurj hK 0 cB π
  have e : N μ A K 0 B π = -N μ A K 0 B 0 := by
    unfold N
    rw [← integral_neg]
    refine integral_congr_ae (Filter.Eventually.of_forall fun θ => ?_)
    have : cosT (B θ + (π : T)) = -cosT (B θ + ((0 : ℝ) : T)) := by
      rw [AddCircle.coe_zero, add_zero]
      induction B θ using QuotientAddGroup.induction_on with | _ x => exact cos_add_pi x
    show cosT (B θ + (π : T)) * _ = -(cosT (B θ + ((0 : ℝ) : T)) * _)
    rw [this, neg_mul]
  rw [e] at h
  have z := Z_pos μ A cA K 0
  nlinarith

include cA hsurj in
/-- **Ginibre / second Griffiths** (G2): `Cov_0(cos B, cos C) ≥ 0`. -/
theorem ginibre_cov {K : κ → ℝ} (hK : ∀ k, 0 ≤ K k) {B C : G →+ T} (cB : Continuous B)
    (cC : Continuous C) :
    N μ A K 0 B 0 * N μ A K 0 C 0
      ≤ (∫ θ, cosT (B θ) * cosT (C θ) * exp (H A K 0 θ) ∂μ) * Z μ A K 0 := by
  have c0 := (cont_H A cA K 0).rexp
  have cb : Continuous (fun θ => cosT (B θ)) := cont_cosT.comp cB
  have cc : Continuous (fun θ => cosT (C θ)) := cont_cosT.comp cC
  set F := fun p : G × G => exp (H A K 0 p.1 + H A K 0 p.2)
    * ((cosT (B p.1) - cosT (B p.2)) * (cosT (C p.1) - cosT (C p.2))) with hF
  have cF : Continuous F :=
    (((cont_H A cA K 0).comp continuous_fst).add ((cont_H A cA K 0).comp continuous_snd)).rexp.mul
      (((cb.comp continuous_fst).sub (cb.comp continuous_snd)).mul
        ((cc.comp continuous_fst).sub (cc.comp continuous_snd)))
  set W := ∫ θ, cosT (B θ) * cosT (C θ) * exp (H A K 0 θ) ∂μ with hW
  have eB : N μ A K 0 B 0 = ∫ θ, cosT (B θ) * exp (H A K 0 θ) ∂μ := by
    unfold N; simp only [AddCircle.coe_zero, add_zero]
  have eC : N μ A K 0 C 0 = ∫ θ, cosT (C θ) * exp (H A K 0 θ) ∂μ := by
    unfold N; simp only [AddCircle.coe_zero, add_zero]
  have diff : ∫ p, F p ∂(μ.prod μ) = 2 * (W * Z μ A K 0 - N μ A K 0 B 0 * N μ A K 0 C 0) := by
    set w := fun θ => exp (H A K 0 θ) with hw
    have e : ∀ p : G × G, F p
        = (((cosT (B p.1) * cosT (C p.1) * w p.1) * w p.2
          - (cosT (B p.1) * w p.1) * (cosT (C p.2) * w p.2))
          - (cosT (C p.1) * w p.1) * (cosT (B p.2) * w p.2))
          + w p.1 * (cosT (B p.2) * cosT (C p.2) * w p.2) := by
      intro p
      simp only [hF, hw, exp_add]; ring
    simp only [e]
    have m : ∀ (f1 f2 : G → ℝ), Continuous f1 → Continuous f2 →
        Integrable (fun p : G × G => f1 p.1 * f2 p.2) (μ.prod μ) := fun f1 f2 h1 h2 =>
      integrable_cont _ ((h1.comp continuous_fst).mul (h2.comp continuous_snd))
    have i1 := m (fun x => cosT (B x) * cosT (C x) * w x) w ((cb.mul cc).mul c0) c0
    have i2 := m (fun x => cosT (B x) * w x) (fun y => cosT (C y) * w y) (cb.mul c0) (cc.mul c0)
    have i3 := m (fun x => cosT (C x) * w x) (fun y => cosT (B y) * w y) (cc.mul c0) (cb.mul c0)
    have i4 := m w (fun x => cosT (B x) * cosT (C x) * w x) c0 ((cb.mul cc).mul c0)
    have i12 : Integrable (fun p : G × G => (cosT (B p.1) * cosT (C p.1) * w p.1) * w p.2
        - (cosT (B p.1) * w p.1) * (cosT (C p.2) * w p.2)) (μ.prod μ) := i1.sub i2
    have i123 : Integrable (fun p : G × G => ((cosT (B p.1) * cosT (C p.1) * w p.1) * w p.2
        - (cosT (B p.1) * w p.1) * (cosT (C p.2) * w p.2))
        - (cosT (C p.1) * w p.1) * (cosT (B p.2) * w p.2)) (μ.prod μ) := i12.sub i3
    rw [integral_add i123 i4, integral_sub i12 i3, integral_sub i1 i2,
      integral_prod_mul (fun x => cosT (B x) * cosT (C x) * w x) w,
      integral_prod_mul (fun x => cosT (B x) * w x) (fun y => cosT (C y) * w y),
      integral_prod_mul (fun x => cosT (C x) * w x) (fun y => cosT (B y) * w y),
      integral_prod_mul w (fun x => cosT (B x) * cosT (C x) * w x), ← hW, ← eB, ← eC]
    unfold Z
    ring
  set f := fun (k : κ) (u : G) => cosT (A k u) with hf
  set g := fun u : G => sinT (B u) * sinT (C u) with hg
  have cf : ∀ k, Continuous (f k) := fun k => cont_cosT.comp (cA k)
  have cg : Continuous g := (cont_sinT.comp cB).mul (cont_sinT.comp cC)
  have key : ∫ p, F p ∂(μ.prod μ)
      = 4 * ∫ p : G × G, exp (∑ k, (2 * K k) * f k p.1 * f k p.2) * (g p.1 * g p.2)
          ∂(μ.prod μ) := by
    rw [integral_change μ hsurj cF, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
    obtain ⟨u, v⟩ := p
    show F (u + v, u - v) = _
    have pm : ∀ (D : G →+ T), cosT (D (u + v)) - cosT (D (u - v))
        = -2 * sinT (D u) * sinT (D v) ∧
        cosT (D (u + v)) + cosT (D (u - v)) = 2 * cosT (D u) * cosT (D v) := by
      intro D
      have a := cos_sub_cos_pm (D u) (D v) 0
      have b := cos_add_cos_pm (D u) (D v) 0
      simp only [zero_div, AddCircle.coe_zero, add_zero, sub_zero] at a b
      rw [map_add, map_sub]
      exact ⟨a, b⟩
    have en : H A K 0 (u + v) + H A K 0 (u - v) = ∑ k, (2 * K k) * f k u * f k v := by
      unfold H
      rw [← sum_add_distrib]
      refine sum_congr rfl fun k _ => ?_
      simp only [Pi.zero_apply, AddCircle.coe_zero, add_zero]
      rw [← mul_add, (pm (A k)).2]
      simp only [hf]; ring
    simp only [hF]
    rw [en, (pm B).1, (pm C).1]
    simp only [hg]; ring
  have pos := kernel_nonneg μ (c := fun k => 2 * K k) (f := f) (g := g)
    (fun k => mul_nonneg two_pos.le (hK k)) cf cg
  linarith

/-! ### Consequences along segments of couplings -/

include cA in
/-- Derivative of an integral against the weight along `K + t D`. -/
lemma deriv_weighted {φ : G → ℝ} (cφ : Continuous φ) (K D a : κ → ℝ) (t : ℝ) :
    HasDerivAt (fun t => ∫ θ, φ θ * exp (H A (K + t • D) a θ) ∂μ)
      (∑ k, D k * ∫ θ, cosT (A k θ + (a k : T)) * φ θ * exp (H A (K + t • D) a θ) ∂μ) t := by
  have eH : ∀ (s : ℝ) θ, H A (K + s • D) a θ = H A K a θ + s * H A D a θ := by
    intro s θ
    unfold H
    rw [mul_sum, ← sum_add_distrib]
    exact sum_congr rfl fun k _ => by simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring
  have cH := cont_H A cA K a
  have cD := cont_H A cA D a
  have c2 : Continuous (fun x : ℝ × G => exp (H A K a x.2 + x.1 * H A D a x.2)) :=
    ((cH.comp continuous_snd).add (continuous_fst.mul (cD.comp continuous_snd))).rexp
  set F := fun (s : ℝ) θ => φ θ * exp (H A K a θ + s * H A D a θ) with hF
  set F' := fun (s : ℝ) θ => φ θ * (exp (H A K a θ + s * H A D a θ) * H A D a θ) with hF'
  have cF : Continuous (Function.uncurry F) := (cφ.comp continuous_snd).mul c2
  have cF' : Continuous (Function.uncurry F') :=
    (cφ.comp continuous_snd).mul (c2.mul (cD.comp continuous_snd))
  have d : ∀ s θ, HasDerivAt (fun s => F s θ) (F' s θ) s := by
    intro s θ
    have h := (((hasDerivAt_id s).mul_const (H A D a θ)).const_add (H A K a θ)).exp.const_mul (φ θ)
    simpa [hF, hF'] using h
  have slice : ∀ {f : ℝ → G → ℝ}, Continuous (Function.uncurry f) → ∀ s, Continuous (f s) :=
    fun h s => h.comp (Continuous.prodMk_right s)
  obtain ⟨C, hC⟩ := ((isCompact_closedBall t (1:ℝ)).prod
    (isCompact_univ (X := G))).exists_bound_of_continuousOn cF'.continuousOn
  have main := (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := μ) (F := F) (F' := F')
    (x₀ := t) (s := Metric.ball t 1) (bound := fun _ => C) (Metric.ball_mem_nhds _ one_pos)
    (Filter.Eventually.of_forall fun s => (slice cF s).aestronglyMeasurable)
    (integrable_cont μ (slice cF t)) (slice cF' t).aestronglyMeasurable
    (Filter.Eventually.of_forall fun θ s hs =>
      hC (s, θ) ⟨Metric.ball_subset_closedBall hs, Set.mem_univ _⟩)
    (integrable_const C) (Filter.Eventually.of_forall fun θ s _ => d s θ)).2
  have e0 : (fun t => ∫ θ, φ θ * exp (H A (K + t • D) a θ) ∂μ) = fun s => ∫ θ, F s θ ∂μ := by
    funext s; simp only [hF, eH]
  rw [e0]
  refine main.congr_deriv ?_
  have i : ∀ k, Integrable (fun θ => D k * (cosT (A k θ + (a k : T)) * φ θ
      * exp (H A (K + t • D) a θ))) μ := fun k =>
    integrable_cont _ (continuous_const.mul (((cont_shift (cA k) (a k)).mul cφ).mul
      (cont_H A cA _ a).rexp))
  simp_rw [← integral_const_mul]
  rw [← integral_finset_sum _ (fun k _ => i k)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun θ => ?_)
  simp only [hF', eH]
  conv_lhs => rw [show H A D a θ = ∑ k, D k * cosT (A k θ + (a k : T)) from rfl]
  rw [mul_sum, mul_sum]
  refine sum_congr rfl fun k _ => ?_
  rw [show H A D a θ = ∑ k, D k * cosT (A k θ + (a k : T)) from rfl]
  ring

include cA in
lemma deriv_Z (K D a : κ → ℝ) (t : ℝ) :
    HasDerivAt (fun t => Z μ A (K + t • D) a)
      (∑ k, D k * N μ A (K + t • D) a (A k) (a k)) t := by
  have h := deriv_weighted μ A cA (φ := fun _ => 1) continuous_const K D a t
  simp only [one_mul, mul_one] at h
  exact h

lemma seg_nonneg {K K' : κ → ℝ} (h0 : ∀ k, 0 ≤ K k) (h : ∀ k, K k ≤ K' k) {t : ℝ}
    (ht : t ∈ Set.Icc (0:ℝ) 1) : ∀ k, 0 ≤ (K + t • (K' - K)) k := by
  intro k
  simp only [Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul]
  exact add_nonneg (h0 k) (mul_nonneg ht.1 (sub_nonneg.2 (h k)))

include cA hsurj in
/-- `q = Z(a)/Z(0)` is nonincreasing in every coupling. -/
theorem ratio_antitone {K K' : κ → ℝ} (h0 : ∀ k, 0 ≤ K k) (h : ∀ k, K k ≤ K' k) (a : κ → ℝ) :
    Z μ A K' a / Z μ A K' 0 ≤ Z μ A K a / Z μ A K 0 := by
  set D := K' - K with hD
  set f := fun t : ℝ => Z μ A (K + t • D) a / Z μ A (K + t • D) 0 with hf
  have d := fun t => (deriv_Z μ A cA K D a t).fun_div (deriv_Z μ A cA K D 0 t)
    (Z_pos μ A cA _ 0).ne'
  have anti : AntitoneOn f (Set.Icc 0 1) := by
    refine antitoneOn_of_hasDerivWithinAt_nonpos (convex_Icc 0 1)
      (continuous_iff_continuousAt.2 fun t => (d t).continuousAt).continuousOn
      (fun t _ => (d t).hasDerivWithinAt) (fun t ht => ?_)
    rw [interior_Icc] at ht
    have pos := seg_nonneg h0 h (Set.Ioo_subset_Icc_self ht)
    refine div_nonpos_of_nonpos_of_nonneg ?_ (sq_nonneg _)
    rw [sub_nonpos, sum_mul, mul_sum]
    refine sum_le_sum fun k _ => ?_
    have g := ginibre_phase μ A cA hsurj pos a (cA k) (a k)
    have Dk : 0 ≤ D k := sub_nonneg.2 (h k)
    have := mul_le_mul_of_nonneg_left g Dk
    simp only [Pi.zero_apply]
    nlinarith
  have := anti (Set.left_mem_Icc.2 zero_le_one) (Set.right_mem_Icc.2 zero_le_one) zero_le_one
  simpa [hf, hD] using this

include cA hsurj in
/-- At zero phases, `⟨cos B⟩` is nondecreasing in every coupling. -/
theorem mean_monotone {K K' : κ → ℝ} (h0 : ∀ k, 0 ≤ K k) (h : ∀ k, K k ≤ K' k) {B : G →+ T}
    (cB : Continuous B) :
    N μ A K 0 B 0 / Z μ A K 0 ≤ N μ A K' 0 B 0 / Z μ A K' 0 := by
  set D := K' - K with hD
  set f := fun t : ℝ => N μ A (K + t • D) 0 B 0 / Z μ A (K + t • D) 0 with hf
  have cb : Continuous (fun θ => cosT (B θ)) := cont_cosT.comp cB
  have eN : ∀ L : κ → ℝ, N μ A L 0 B 0 = ∫ θ, cosT (B θ) * exp (H A L 0 θ) ∂μ := by
    intro L; unfold N; simp only [AddCircle.coe_zero, add_zero]
  have dN : ∀ t : ℝ, HasDerivAt (fun t => N μ A (K + t • D) 0 B 0)
      (∑ k, D k * ∫ θ, cosT (A k θ) * cosT (B θ) * exp (H A (K + t • D) 0 θ) ∂μ) t := by
    intro t
    simp only [eN]
    have h := deriv_weighted μ A cA cb K D 0 t
    simpa only [Pi.zero_apply, AddCircle.coe_zero, add_zero] using h
  have d := fun t => (dN t).fun_div (deriv_Z μ A cA K D 0 t) (Z_pos μ A cA _ 0).ne'
  have mono : MonotoneOn f (Set.Icc 0 1) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc 0 1)
      (continuous_iff_continuousAt.2 fun t => (d t).continuousAt).continuousOn
      (fun t _ => (d t).hasDerivWithinAt) (fun t ht => ?_)
    rw [interior_Icc] at ht
    have pos := seg_nonneg h0 h (Set.Ioo_subset_Icc_self ht)
    refine div_nonneg ?_ (sq_nonneg _)
    rw [sub_nonneg, sum_mul, mul_sum]
    refine sum_le_sum fun k _ => ?_
    have g := ginibre_cov μ A cA hsurj pos (cA k) cB
    have Dk : 0 ≤ D k := sub_nonneg.2 (h k)
    have := mul_le_mul_of_nonneg_left g Dk
    simp only [Pi.zero_apply]
    nlinarith
  have := mono (Set.left_mem_Icc.2 zero_le_one) (Set.right_mem_Icc.2 zero_le_one) zero_le_one
  simpa [hf, hD] using this

include cA hsurj in
/-- At zero phases `Z` is nondecreasing in the couplings. -/
theorem Z_monotone {K K' : κ → ℝ} (h0 : ∀ k, 0 ≤ K k) (h : ∀ k, K k ≤ K' k) :
    Z μ A K 0 ≤ Z μ A K' 0 := by
  set D := K' - K with hD
  have d := fun t => deriv_Z μ A cA K D 0 t
  have mono : MonotoneOn (fun t : ℝ => Z μ A (K + t • D) 0) (Set.Icc 0 1) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc 0 1)
      (continuous_iff_continuousAt.2 fun t => (d t).continuousAt).continuousOn
      (fun t _ => (d t).hasDerivWithinAt) (fun t ht => ?_)
    rw [interior_Icc] at ht
    have pos := seg_nonneg h0 h (Set.Ioo_subset_Icc_self ht)
    exact sum_nonneg fun k _ => mul_nonneg (sub_nonneg.2 (h k))
      (griffiths_one μ A cA hsurj pos (cA k))
  have := mono (Set.left_mem_Icc.2 zero_le_one) (Set.right_mem_Icc.2 zero_le_one) zero_le_one
  simpa [hD] using this

include cA hsurj in
/-- **Supermodularity** of `log Z` at zero phases. -/
theorem Z_supermodular {K0 a b : κ → ℝ} (h0 : ∀ k, 0 ≤ K0 k) (ha : ∀ k, 0 ≤ a k)
    (hb : ∀ k, 0 ≤ b k) :
    Z μ A (K0 + a) 0 * Z μ A (K0 + b) 0 ≤ Z μ A (K0 + a + b) 0 * Z μ A K0 0 := by
  set f := fun t : ℝ => Z μ A (K0 + b + t • a) 0 / Z μ A (K0 + t • a) 0 with hf
  have d := fun t => (deriv_Z μ A cA (K0 + b) a 0 t).fun_div (deriv_Z μ A cA K0 a 0 t)
    (Z_pos μ A cA _ 0).ne'
  have mono : MonotoneOn f (Set.Icc 0 1) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc 0 1)
      (continuous_iff_continuousAt.2 fun t => (d t).continuousAt).continuousOn
      (fun t _ => (d t).hasDerivWithinAt) (fun t ht => ?_)
    rw [interior_Icc] at ht
    have pos : ∀ k, 0 ≤ (K0 + t • a) k := fun k => by
      simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
      exact add_nonneg (h0 k) (mul_nonneg ht.1.le (ha k))
    have le : ∀ k, (K0 + t • a) k ≤ (K0 + b + t • a) k := fun k => by
      simp only [Pi.add_apply]; linarith [hb k]
    refine div_nonneg ?_ (sq_nonneg _)
    rw [sub_nonneg, sum_mul, mul_sum]
    refine sum_le_sum fun k _ => ?_
    have m := mean_monotone μ A cA hsurj pos le (cA k)
    rw [div_le_div_iff₀ (Z_pos μ A cA _ 0) (Z_pos μ A cA _ 0)] at m
    have := mul_le_mul_of_nonneg_left m (ha k)
    simp only [Pi.zero_apply]
    nlinarith
  have := mono (Set.left_mem_Icc.2 zero_le_one) (Set.right_mem_Icc.2 zero_le_one) zero_le_one
  simp only [hf, zero_smul, add_zero, one_smul] at this
  rw [div_le_div_iff₀ (Z_pos μ A cA _ 0) (Z_pos μ A cA _ 0)] at this
  have e : K0 + b + a = K0 + a + b := by abel
  rw [e] at this
  linarith

end Model

#print axioms kernel_nonneg
#print axioms ginibre_phase
#print axioms ginibre_cov
#print axioms ratio_antitone
#print axioms mean_monotone
#print axioms Z_supermodular

end YM.Mur
