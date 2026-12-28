import WeakSpatialGap.Definitions

/-!
# Exchange, file 2: products of kernels on a compact probability space
-/

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.deprecated false
open MeasureTheory
open scoped BigOperators

noncomputable section
namespace WeakSpatial.ExchangeIneq
universe u v
variable {Z : Type u} [TopologicalSpace Z] [CompactSpace Z] [T2Space Z] [SecondCountableTopology Z]
  [MeasurableSpace Z] [BorelSpace Z] (ν : Measure Z) [IsProbabilityMeasure ν]

theorem integrable_cont {f : Z → ℝ} (hf : Continuous f) : Integrable f ν :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace f)

theorem continuous_int {P : Type v} [TopologicalSpace P] [FirstCountableTopology P] [LocallyCompactSpace P]
    {f : P → Z → ℝ} (hf : Continuous (Function.uncurry f)) : Continuous fun p => ∫ u, f p u ∂ν := by
  have := continuous_parametric_integral_of_continuous (μ := ν) hf isCompact_univ
  simpa using this

/-- The product of the kernels `K 0, …, K n`. -/
def chainK : (n : ℕ) → (Fin (n + 1) → Z → Z → ℝ) → Z → Z → ℝ
  | 0, K => K 0
  | n + 1, K => fun z z' =>
      ∫ u, chainK n (fun t => K t.castSucc) z u * K (Fin.last (n + 1)) u z' ∂ν

omit [TopologicalSpace Z] [CompactSpace Z] [T2Space Z] [SecondCountableTopology Z] [BorelSpace Z]
  [IsProbabilityMeasure ν] in
theorem chainK_const (B : Z → Z → ℝ) (n : ℕ) : chainK ν n (fun _ => B) = iter ν B n := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [chainK, iter, ih]

theorem chainK_cont (n : ℕ) (K : Fin (n + 1) → Z → Z → ℝ)
    (hK : ∀ t, Continuous (Function.uncurry (K t))) :
    Continuous (Function.uncurry (chainK ν n K)) := by
  induction n with
  | zero => exact hK 0
  | succ n ih =>
    have h1 := ih (fun t => K t.castSucc) (fun t => hK _)
    have h2 := hK (Fin.last (n + 1))
    refine continuous_int ν (P := Z × Z)
      (f := fun p u => chainK ν n (fun t => K t.castSucc) p.1 u * K (Fin.last (n + 1)) u p.2) ?_
    exact (h1.comp (by fun_prop : Continuous fun x : (Z × Z) × Z => (x.1.1, x.2))).mul
      (h2.comp (by fun_prop : Continuous fun x : (Z × Z) × Z => (x.2, x.1.2)))

theorem iter_cont (B : Z → Z → ℝ) (hB : Continuous (Function.uncurry B)) (n : ℕ) :
    Continuous (Function.uncurry (iter ν B n)) := by
  rw [← chainK_const]; exact chainK_cont ν n _ fun _ => hB

theorem cont_left {K : Z → Z → ℝ} (h : Continuous (Function.uncurry K)) (z : Z) :
    Continuous (K z) := h.comp (by fun_prop : Continuous fun x : Z => (z, x))

theorem cont_right {K : Z → Z → ℝ} (h : Continuous (Function.uncurry K)) (z : Z) :
    Continuous fun x => K x z := h.comp (by fun_prop : Continuous fun x : Z => (x, z))

omit [TopologicalSpace Z] [CompactSpace Z] [T2Space Z] [SecondCountableTopology Z] [BorelSpace Z]
  [IsProbabilityMeasure ν] in
theorem chainK_nonneg (n : ℕ) (K : Fin (n + 1) → Z → Z → ℝ) (hK : ∀ t z z', 0 ≤ K t z z')
    (z z' : Z) : 0 ≤ chainK ν n K z z' := by
  induction n generalizing z' with
  | zero => exact hK 0 z z'
  | succ n ih =>
    exact integral_nonneg fun u => mul_nonneg (ih (fun t => K t.castSucc) (fun t => hK _) u) (hK _ _ _)

theorem chainK_mono (n : ℕ) (K K' : Fin (n + 1) → Z → Z → ℝ)
    (hK : ∀ t, Continuous (Function.uncurry (K t))) (hK' : ∀ t, Continuous (Function.uncurry (K' t)))
    (h0 : ∀ t z z', 0 ≤ K t z z') (hle : ∀ t z z', K t z z' ≤ K' t z z')
    (z z' : Z) : chainK ν n K z z' ≤ chainK ν n K' z z' := by
  induction n generalizing z' with
  | zero => exact hle 0 z z'
  | succ n ih =>
    refine integral_mono (integrable_cont ν ?_) (integrable_cont ν ?_) fun u => ?_
    · exact (cont_left (chainK_cont ν n _ fun t => hK _) z).mul (cont_right (hK _) z')
    · exact (cont_left (chainK_cont ν n _ fun t => hK' _) z).mul (cont_right (hK' _) z')
    · exact mul_le_mul (ih _ _ (fun t => hK _) (fun t => hK' _) (fun t => h0 _) (fun t => hle _) u)
        (hle _ _ _) (h0 _ _ _) (chainK_nonneg ν n _ (fun t z z' => (h0 _ z z').trans (hle _ z z')) _ _)

omit [TopologicalSpace Z] [CompactSpace Z] [T2Space Z] [SecondCountableTopology Z] [BorelSpace Z]
  [IsProbabilityMeasure ν] in
theorem chainK_smul (n : ℕ) (c : Fin (n + 1) → ℝ) (K : Fin (n + 1) → Z → Z → ℝ) (z z' : Z) :
    chainK ν n (fun t z z' => c t * K t z z') z z' = (∏ t, c t) * chainK ν n K z z' := by
  induction n generalizing z' with
  | zero => simp [chainK]
  | succ n ih =>
    simp only [chainK]
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    simp only
    rw [ih (fun t => c t.castSucc) (fun t => K t.castSucc) u, Fin.prod_univ_castSucc (n := n + 1) c]
    ring

theorem chainK_sum {A : Type v} [Fintype A] [DecidableEq A] (n : ℕ)
    (H : Fin (n + 1) → A → Z → Z → ℝ)
    (hH : ∀ t a, Continuous (Function.uncurry (H t a))) (z z' : Z) :
    ∑ S : Fin (n + 1) → A, chainK ν n (fun t => H t (S t)) z z' =
      chainK ν n (fun t z z' => ∑ a, H t a z z') z z' := by
  induction n generalizing z' with
  | zero =>
    simp only [chainK]
    exact Fintype.sum_equiv (Equiv.funUnique (Fin 1) A) _ _ fun S => rfl
  | succ n ih =>
    have hc : ∀ S : Fin (n + 1) → A,
        Continuous (Function.uncurry (chainK ν n (fun t => H t.castSucc (S t)))) :=
      fun S => chainK_cont ν n _ fun t => hH _ _
    simp only [chainK]
    rw [← (Fin.snocEquiv (fun _ : Fin (n + 2) => A)).sum_comp, Fintype.sum_prod_type]
    have e1 : ∀ (a : A) (S : Fin (n + 1) → A),
        (∫ u, chainK ν n (fun t : Fin (n + 1) => H t.castSucc
            ((Fin.snocEquiv (fun _ : Fin (n + 2) => A)) (a, S) t.castSucc)) z u *
          H (Fin.last (n + 1)) ((Fin.snocEquiv (fun _ : Fin (n + 2) => A)) (a, S) (Fin.last (n + 1)))
            u z' ∂ν) =
        ∫ u, chainK ν n (fun t : Fin (n + 1) => H t.castSucc (S t)) z u *
          H (Fin.last (n + 1)) a u z' ∂ν := by
      intro a S
      simp [Fin.snocEquiv]
    simp_rw [e1]
    have hi : ∀ (a : A) (S : Fin (n + 1) → A), Integrable (fun u =>
        chainK ν n (fun t : Fin (n + 1) => H t.castSucc (S t)) z u *
          H (Fin.last (n + 1)) a u z') ν := fun a S =>
      integrable_cont ν ((cont_left (hc S) z).mul (cont_right (hH _ a) z'))
    simp_rw [← integral_finsetSum _ fun S _ => hi _ S]
    rw [← integral_finsetSum _ fun a _ => integrable_finsetSum _ fun S _ => hi a S]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    simp only
    rw [← ih (fun t => H t.castSucc) (fun t a => hH _ a) u, Finset.sum_mul_sum, Finset.sum_comm]

theorem chainK_cut (n : ℕ) (K : Fin (n + 1) → Z → Z → ℝ)
    (hK : ∀ t, Continuous (Function.uncurry (K t))) (φ : ℕ → Z → Z)
    (hφ : ∀ t, MeasurePreserving (φ t) ν ν)
    (h : ∀ (t : Fin (n + 1)) z z', K t (φ t z) (φ (t + 1) z') = K t z z') (z z' : Z) :
    chainK ν n K (φ 0 z) (φ (n + 1) z') = chainK ν n K z z' := by
  induction n generalizing z' with
  | zero => exact h 0 z z'
  | succ n ih =>
    simp only [chainK]
    have hc : Continuous fun u => chainK ν n (fun t => K t.castSucc) (φ 0 z) u *
        K (Fin.last (n + 1)) u (φ (n + 1 + 1) z') :=
      (cont_left (chainK_cont ν n _ fun t => hK _) _).mul (cont_right (hK _) _)
    have h1 := integral_map (μ := ν) (φ := φ (n + 1)) (hφ (n + 1)).measurable.aemeasurable
      hc.aestronglyMeasurable
    rw [(hφ (n + 1)).map_eq] at h1
    rw [h1]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    simp only
    rw [ih (fun t => K t.castSucc) (fun t => hK _) (fun t z z' => h t.castSucc z z') u]
    congr 1
    exact h (Fin.last (n + 1)) u z'

theorem iter_add (T : Z → Z → ℝ) (hT : Continuous (Function.uncurry T)) (a b : ℕ) (z z' : Z) :
    iter ν T (a + b + 1) z z' = ∫ u, iter ν T a z u * iter ν T b u z' ∂ν := by
  induction b generalizing z' with
  | zero => rfl
  | succ b ih =>
    have ca := iter_cont ν T hT a
    have cb := iter_cont ν T hT b
    change ∫ W, iter ν T (a + b + 1) z W * T W z' ∂ν =
      ∫ u, iter ν T a z u * (∫ W, iter ν T b u W * T W z' ∂ν) ∂ν
    simp_rw [ih, ← integral_mul_const, ← integral_const_mul]
    rw [integral_integral_swap]
    · simp_rw [mul_assoc]
    · refine integrable_cont (ν.prod ν) ?_
      exact (((cont_left ca z).comp continuous_snd).mul
        (cb.comp (by fun_prop : Continuous fun x : Z × Z => (x.2, x.1)))).mul
          ((cont_right hT z').comp continuous_fst)

theorem iter_iter (T : Z → Z → ℝ) (hT : Continuous (Function.uncurry T)) (d n : ℕ) :
    iter ν (iter ν T d) n = iter ν T ((n + 1) * (d + 1) - 1) := by
  induction n with
  | zero => simp [iter]
  | succ n ih =>
    ext z z'
    have : (n + 1 + 1) * (d + 1) - 1 = ((n + 1) * (d + 1) - 1) + d + 1 := by
      have : 1 ≤ (n + 1) * (d + 1) := Nat.one_le_iff_ne_zero.2 (by positivity)
      have h2 : (n + 1 + 1) * (d + 1) = (n + 1) * (d + 1) + (d + 1) := by ring
      omega
    rw [this, iter_add ν T hT, iter, ih]

end WeakSpatial.ExchangeIneq
