import WeakSpatialGap.MarkedKernels
import WeakSpatialGap.Blocks

/-!
# Exchange, file 6: two copies, and the exchange inequality

Two copies of a model form one model with spins in `X × X`, energies `(x¹ + x²) / 2` and coupling
`2 b`. The exchange of the copies is a symmetry of this model.
-/

set_option linter.unusedSectionVars false
open MeasureTheory Finset
open scoped BigOperators

noncomputable section
namespace WeakSpatial.ExchangeIneq
universe u v w
variable {X : Type u} [TopologicalSpace X] [CompactSpace X] [T2Space X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {E : Type v} {F : Type w} [Fintype E] [DecidableEq E] [Fintype F] [DecidableEq F]

/-- An object meets at most `(r + 1) (s + 1)` objects of its block. -/
theorem card_foot (M : Model X μ E F) (r s : ℕ) (hr : ∀ p, (M.supp p).card ≤ r)
    (hs : ∀ e, (Finset.univ.filter fun p => e ∈ M.supp p).card ≤ s) (o : E ⊕ F) :
    (univ.filter fun o' => ¬ Disjoint (foot M o) (foot M o')).card ≤ (r + 1) * (s + 1) := by
  have h1 : univ.filter (fun o' => ¬ Disjoint (foot M o) (foot M o')) ⊆
      (foot M o).biUnion fun e => univ.filter fun o' => e ∈ foot M o' := by
    intro o' h
    rw [mem_filter, Finset.not_disjoint_iff] at h
    obtain ⟨e, he, he'⟩ := h.2
    exact mem_biUnion.2 ⟨e, he, mem_filter.2 ⟨mem_univ _, he'⟩⟩
  have h2 : ∀ e, (univ.filter fun o' => e ∈ foot M o').card ≤ s + 1 := by
    intro e
    have : (univ.filter fun o' => e ∈ foot M o') ⊆
        insert (Sum.inl e) ((univ.filter fun p => e ∈ M.supp p).image Sum.inr) := by
      intro o' h
      have h := (mem_filter.1 h).2
      cases o' with
      | inl e' =>
        have : e = e' := by simpa [foot] using h
        simp [this]
      | inr p =>
        have : e ∈ M.supp p := h
        simp [this]
    refine (card_le_card this).trans ((card_insert_le _ _).trans ?_)
    exact Nat.add_le_add_right (card_image_le.trans (hs e)) 1
  have h3 : (foot M o).card ≤ r + 1 := by
    cases o with
    | inl e => simp [foot]
    | inr p => exact (hr p).trans (Nat.le_succ r)
  calc _ ≤ _ := card_le_card h1
    _ ≤ ∑ e ∈ foot M o, (s + 1) := card_biUnion_le.trans (sum_le_sum fun e _ => h2 e)
    _ = (foot M o).card * (s + 1) := by simp
    _ ≤ _ := Nat.mul_le_mul_right _ h3

/-- The exchange inequality for one model with a symmetry `σ`. -/
theorem exchange_model (M : Model X μ E F) (σ : X → X) (hσ : Sym M σ)
    (d : ℕ) (κ ρ : ℝ) (hκ0 : 0 < κ) (hκ : ∀ x y, κ ≤ iter μ M.q d x y) (hρ : 0 ≤ ρ)
    (hρk : ∀ x y, iter μ M.q d x y - κ ≤ ρ * iter μ M.q d x y)
    (hρw : 1 - Real.exp (-(2 * ((d + 1 : ℕ) * |M.b|))) ≤ ρ)
    (r s : ℕ) (hr : ∀ p, (M.supp p).card ≤ r)
    (hs : ∀ e, (Finset.univ.filter fun p => e ∈ M.supp p).card ≤ s)
    (hρd : ρ * (3 * ((r + 1) * (s + 1))) ≤ 1 / 2) (n : ℕ) (z z' : E → X)
    (hstep : Continuous (Function.uncurry M.step)) :
    iter (Measure.pi fun _ : E => μ) M.step ((n + 1) * (d + 1) - 1) z z' -
      iter (Measure.pi fun _ : E => μ) M.step ((n + 1) * (d + 1) - 1) z (fun e => σ (z' e)) ≤
      (Fintype.card E + Fintype.card F) * (1 / 2) ^ (n + 1) *
        iter (Measure.pi fun _ : E => μ) M.step ((n + 1) * (d + 1) - 1) z z' := by
  obtain ⟨R⟩ := PathRep.exists hσ d
  have h := exchange_core (Measure.pi fun _ : E => μ) (foot M) (swp σ) (swp_mp hσ.mp)
    (fun z => by funext e; simp [swp]) (blockG R κ) (iter (Measure.pi fun _ : E => μ) M.step d) ρ hρ
    (blockG_cont R κ hκ0 hκ) (iter_cont _ _ hstep d) (blockG_nonneg R κ hκ0 hκ)
    (blockG_sum R κ hκ0 hκ) (blockG_dom R κ hκ0 hκ ρ hρk hρw)
    (blockG_cut R κ hκ0 hκ) ((r + 1) * (s + 1)) (Nat.one_le_iff_ne_zero.2 (by positivity))
    (card_foot M r s hr hs) (by push_cast; exact hρd) n z z'
  rw [iter_iter _ _ hstep] at h
  have e1 : swp σ univ z' = fun e => σ (z' e) := by funext e; simp [swp]
  rw [e1] at h
  simpa using h

/-- Two copies of a model. -/
def double (M : Model X μ E F) : Model (X × X) (μ.prod μ) E F where
  q a c := M.q a.1 c.1 * M.q a.2 c.2
  q_cont := (M.q_cont.comp (by fun_prop :
      Continuous fun a : (X × X) × (X × X) => (a.1.1, a.2.1))).mul
    (M.q_cont.comp (by fun_prop : Continuous fun a : (X × X) × (X × X) => (a.1.2, a.2.2)))
  q_pos a c := mul_pos (M.q_pos _ _) (M.q_pos _ _)
  q_symm a c := by rw [M.q_symm a.1, M.q_symm a.2]
  q_mass a := by
    rw [integral_prod_mul (fun y => M.q a.1 y) fun y => M.q a.2 y, M.q_mass, M.q_mass, one_mul]
  supp := M.supp
  x p U := (M.x p (fun e => (U e).1) + M.x p (fun e => (U e).2)) / 2
  x_cont p := by
    have := M.x_cont p
    fun_prop
  x_local p U V h := by
    rw [M.x_local p (fun e => (U e).1) (fun e => (V e).1) fun e he => by rw [h e he],
      M.x_local p (fun e => (U e).2) (fun e => (V e).2) fun e he => by rw [h e he]]
  x_bound p U := by
    have h1 := abs_le.1 (M.x_bound p fun e => (U e).1)
    have h2 := abs_le.1 (M.x_bound p fun e => (U e).2)
    exact abs_le.2 ⟨by linarith [h1.1, h2.1], by linarith [h1.2, h2.2]⟩
  b := 2 * M.b

theorem double_sym (M : Model X μ E F) : Sym (double M) (Prod.swap : X × X → X × X) where
  mp := Measure.measurePreserving_swap
  q_inv x y := mul_comm _ _
  x_inv p U := by
    change (M.x p (fun e => (U e).2) + M.x p (fun e => (U e).1)) / 2 =
      (M.x p (fun e => (U e).1) + M.x p (fun e => (U e).2)) / 2
    ring

theorem double_step (M : Model X μ E F) (z z' : E → X × X) :
    (double M).step z z' = M.step (fun e => (z e).1) (fun e => (z' e).1) *
      M.step (fun e => (z e).2) (fun e => (z' e).2) := by
  have h : ∀ U : E → X × X, (double M).b / 2 * (double M).action U =
      M.b / 2 * M.action (fun e => (U e).1) + M.b / 2 * M.action (fun e => (U e).2) := by
    intro U
    simp only [Model.action, double, ← sum_div, sum_add_distrib]
    ring
  simp only [Model.step, h, Real.exp_add]
  simp only [double, prod_mul_distrib]
  ring

theorem double_q (M : Model X μ E F) (n : ℕ) (a c : X × X) :
    iter (μ.prod μ) (double M).q n a c = iter μ M.q n a.1 c.1 * iter μ M.q n a.2 c.2 := by
  induction n generalizing c with
  | zero => rfl
  | succ n ih =>
    simp only [iter, ih]
    rw [← integral_prod_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    simp only [double]
    ring

theorem double_iter (M : Model X μ E F) (n : ℕ) (z z' : E → X × X) :
    iter (Measure.pi fun _ : E => μ.prod μ) (double M).step n z z' =
      iter (Measure.pi fun _ : E => μ) M.step n (fun e => (z e).1) (fun e => (z' e).1) *
      iter (Measure.pi fun _ : E => μ) M.step n (fun e => (z e).2) (fun e => (z' e).2) := by
  induction n generalizing z' with
  | zero => exact double_step M z z'
  | succ n ih =>
    simp only [iter, ih, double_step]
    rw [← integral_prod_mul, ← (measurePreserving_arrowProdEquivProdArrow X X E (fun _ => μ)
      (fun _ => μ)).integral_comp']
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    simp only [MeasurableEquiv.arrowProdEquivProdArrow, Equiv.arrowProdEquivProdArrow,
      MeasurableEquiv.coe_mk, Equiv.coe_fn_mk]
    ring

theorem step_cont (M : Model X μ E F) : Continuous (Function.uncurry M.step) := by
  have h1 := M.x_cont
  have h2 : ∀ e, Continuous fun a : (E → X) × (E → X) => M.q (a.1 e) (a.2 e) := fun e =>
    M.q_cont.comp (by fun_prop : Continuous fun a : (E → X) × (E → X) => (a.1 e, a.2 e))
  unfold Function.uncurry Model.step Model.action
  fun_prop

end WeakSpatial.ExchangeIneq

universe u v w
open WeakSpatial WeakSpatial.ExchangeIneq

/-- For weakly coupled faces and links that mix in `D` steps, exchanging the final
points of two copies costs at most `(|E| + |F|) 2 ^ (- N)` at the time `N D`. -/
theorem WeakSpatial.crossRatio_of_small {X : Type u} [TopologicalSpace X] [CompactSpace X]
    [T2Space X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X]
    (μ : Measure X) [IsProbabilityMeasure μ] {E : Type v} {F : Type w}
    [Fintype E] [DecidableEq E] [Fintype F] [DecidableEq F] (M : Model X μ E F)
    (D : ℕ) (hD : 1 ≤ D) (r s : ℕ) (hr : ∀ p, (M.supp p).card ≤ r)
    (hs : ∀ e, (Finset.univ.filter fun p => e ∈ M.supp p).card ≤ s)
    (δ : ℝ) (hδ : ∀ x y, |iter μ M.q (D - 1) x y - 1| ≤ δ)
    (hδ' : 8 * (3 * (r + 1) * (s + 1)) * δ ≤ 1)
    (hb : 8 * (3 * (r + 1) * (s + 1)) * (D * |M.b|) ≤ 1) :
    CrossRatio (Measure.pi fun _ : E => μ) M.step D (Fintype.card E + Fintype.card F) := by
  obtain ⟨d, rfl⟩ : ∃ d, D = d + 1 := ⟨D - 1, by omega⟩
  intro N hN U V U' V'
  obtain ⟨n, rfl⟩ : ∃ n, N = n + 1 := ⟨N - 1, by omega⟩
  simp only [Nat.add_sub_cancel] at hδ
  have hX : Nonempty X := μ.nonempty_of_neZero
  obtain ⟨x₀⟩ := hX
  have hδ0 : 0 ≤ δ := (abs_nonneg _).trans (hδ x₀ x₀)
  set c : ℝ := 3 * (r + 1) * (s + 1) with hc
  have hc3 : 3 ≤ c := by
    have h1 : (0 : ℝ) ≤ r := Nat.cast_nonneg r
    have h2 : (0 : ℝ) ≤ s := Nat.cast_nonneg s
    rw [hc]; nlinarith [mul_nonneg h1 h2]
  have hδ1 : δ ≤ 1 / 24 := by nlinarith
  have hk : ∀ x y, 1 - δ ≤ iter μ M.q d x y ∧ iter μ M.q d x y ≤ 1 + δ := fun x y => by
    have := abs_le.1 (hδ x y)
    exact ⟨by linarith [this.1], by linarith [this.2]⟩
  have hρc : 1 / (2 * c) * (3 * ((r + 1) * (s + 1))) ≤ 1 / 2 := by
    have : (3 * (((r : ℝ) + 1) * (s + 1))) = c := by rw [hc]; ring
    rw [this]
    exact le_of_eq (by field_simp)
  have hδρ : 4 * δ ≤ 1 / (2 * c) := by
    rw [le_div_iff₀ (by positivity)]; linarith
  have h := exchange_model (double M) Prod.swap (double_sym M) d ((1 - δ) ^ 2) (1 / (2 * c))
    (by have : 0 < 1 - δ := by linarith
        positivity)
    (fun x y => by
      rw [double_q, sq]
      exact mul_le_mul (hk _ _).1 (hk _ _).1 (by linarith) (by linarith [(hk x.1 y.1).1]))
    (by positivity)
    (fun x y => by
      rw [double_q]
      have h1 := hk x.1 y.1
      have h2 := hk x.2 y.2
      have h3 : iter μ M.q d x.1 y.1 * iter μ M.q d x.2 y.2 ≤ (1 + δ) * (1 + δ) :=
        mul_le_mul h1.2 h2.2 (by linarith [h2.1]) (by linarith)
      have h4 : 0 ≤ iter μ M.q d x.1 y.1 * iter μ M.q d x.2 y.2 :=
        mul_nonneg (by linarith [h1.1]) (by linarith [h2.1])
      have h5 := mul_le_mul_of_nonneg_right hδρ h4
      refine le_trans ?_ h5
      have h6 := mul_le_mul_of_nonneg_left h3 (by linarith : 0 ≤ 1 - 4 * δ)
      nlinarith [mul_nonneg hδ0 hδ0, mul_nonneg (mul_nonneg hδ0 hδ0) hδ0])
    (by
      have h1 := Real.add_one_le_exp (-(2 * ((d + 1 : ℕ) * |(double M).b|)))
      have h2 : |(double M).b| = 2 * |M.b| := by simp [double, abs_mul]
      rw [h2] at h1 ⊢
      have h3 : 4 * (((d + 1 : ℕ) : ℝ) * |M.b|) ≤ 1 / (2 * c) := by
        rw [le_div_iff₀ (by positivity)]; linarith
      linarith)
    r s hr hs hρc n (fun e => (U e, V e)) (fun e => (U' e, V' e)) (step_cont _)
  simp only [double_iter, Prod.fst_swap, Prod.snd_swap] at h
  linarith
