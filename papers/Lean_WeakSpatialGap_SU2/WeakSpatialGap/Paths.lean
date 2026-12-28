import WeakSpatialGap.KernelProducts

/-!
# Exchange, file 4: the kernel of `n + 1` steps as an integral over the paths of the links

`PathRep M σ n` is a representation of the kernel of `n + 1` steps: each link has its own path in a
probability space `Ω`, with weight `Q`, and each face has a weight `W` that reads only the paths of
its links. `σ` is a symmetry of the model (later: the exchange of two copies).
-/

set_option linter.unusedSectionVars false
open MeasureTheory
open scoped BigOperators

noncomputable section
namespace WeakSpatial.ExchangeIneq
universe u v w
variable {X : Type u} [TopologicalSpace X] [CompactSpace X] [T2Space X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {E : Type v} {F : Type w} [Fintype E] [Fintype F]

/-- A symmetry of the model that acts on all links at once. -/
structure Sym (M : Model X μ E F) (σ : X → X) : Prop where
  mp : MeasurePreserving σ μ μ
  q_inv : ∀ x y, M.q (σ x) (σ y) = M.q x y
  x_inv : ∀ p U, M.x p (fun e => σ (U e)) = M.x p U

structure PathRep (M : Model X μ E F) (σ : X → X) (n : ℕ) where
  Ω : Type u
  [top : TopologicalSpace Ω]
  [comp : CompactSpace Ω]
  [t2 : T2Space Ω]
  [sc : SecondCountableTopology Ω]
  [meas : MeasurableSpace Ω]
  [borel : BorelSpace Ω]
  P : Measure Ω
  [prob : IsProbabilityMeasure P]
  τ : Ω → Ω
  τ_mp : MeasurePreserving τ P P
  Q : X → X → Ω → ℝ
  Q_cont : Continuous fun a : X × X × Ω => Q a.1 a.2.1 a.2.2
  Q_nonneg : ∀ x y ω, 0 ≤ Q x y ω
  Q_inv : ∀ x y ω, Q (σ x) (σ y) (τ ω) = Q x y ω
  Q_int : ∀ x y, ∫ ω, Q x y ω ∂P = iter μ M.q n x y
  W : F → (E → X) → (E → X) → (E → Ω) → ℝ
  W_cont : ∀ p, Continuous fun a : (E → X) × (E → X) × (E → Ω) => W p a.1 a.2.1 a.2.2
  W_lb : ∀ p A A' γ, Real.exp (-((n + 1 : ℕ) * |M.b|)) ≤ W p A A' γ
  W_ub : ∀ p A A' γ, W p A A' γ ≤ Real.exp ((n + 1 : ℕ) * |M.b|)
  W_local : ∀ p A A' γ B B' η, (∀ e ∈ M.supp p, A e = B e ∧ A' e = B' e ∧ γ e = η e) →
    W p A A' γ = W p B B' η
  W_inv : ∀ p A A' γ, W p (fun e => σ (A e)) (fun e => σ (A' e)) (fun e => τ (γ e)) = W p A A' γ
  rep : ∀ A A', iter (Measure.pi fun _ : E => μ) M.step n A A' =
    ∫ γ, (∏ e, Q (A e) (A' e) (γ e)) * ∏ p, W p A A' γ ∂(Measure.pi fun _ : E => P)

attribute [instance] PathRep.top PathRep.comp PathRep.t2 PathRep.sc PathRep.meas PathRep.borel
  PathRep.prob

theorem step_eq (M : Model X μ E F) (U V : E → X) :
    M.step U V = (∏ e, M.q (U e) (V e)) *
      ∏ p, (Real.exp (M.b / 2 * M.x p U) * Real.exp (M.b / 2 * M.x p V)) := by
  rw [Finset.prod_mul_distrib, ← Real.exp_sum, ← Real.exp_sum, ← Finset.mul_sum, ← Finset.mul_sum]
  simp only [Model.step, Model.action]
  ring

theorem half_bound (M : Model X μ E F) (p : F) (U : E → X) :
    -(|M.b| / 2) ≤ M.b / 2 * M.x p U ∧ M.b / 2 * M.x p U ≤ |M.b| / 2 := by
  have : |M.b / 2 * M.x p U| ≤ |M.b| / 2 := by
    rw [abs_mul, abs_div, abs_two]
    have := M.x_bound p U
    have h2 : 0 ≤ |M.b| / 2 := by positivity
    nlinarith
  exact abs_le.1 this

/-- One step. -/
def PathRep.zero (M : Model X μ E F) (σ : X → X) (hσ : Sym M σ) : PathRep M σ 0 where
  Ω := PUnit
  P := Measure.dirac PUnit.unit
  τ := id
  τ_mp := MeasurePreserving.id _
  Q x y _ := M.q x y
  Q_cont := M.q_cont.comp (by fun_prop : Continuous fun a : X × X × PUnit => (a.1, a.2.1))
  Q_nonneg x y _ := (M.q_pos x y).le
  Q_inv x y _ := hσ.q_inv x y
  Q_int x y := by simp [iter]
  W p A A' _ := Real.exp (M.b / 2 * M.x p A) * Real.exp (M.b / 2 * M.x p A')
  W_cont p := by
    have := M.x_cont p
    fun_prop
  W_lb p A A' _ := by
    rw [← Real.exp_add]
    apply Real.exp_le_exp.2
    have h1 := half_bound M p A
    have h2 := half_bound M p A'
    push_cast
    linarith [h1.1, h2.1]
  W_ub p A A' _ := by
    rw [← Real.exp_add]
    apply Real.exp_le_exp.2
    have h1 := half_bound M p A
    have h2 := half_bound M p A'
    push_cast
    linarith [h1.2, h2.2]
  W_local p A A' γ B B' η h := by
    rw [M.x_local p A B fun e he => (h e he).1, M.x_local p A' B' fun e he => (h e he).2.1]
  W_inv p A A' _ := by rw [hσ.x_inv, hσ.x_inv]
  rep A A' := by simp [iter, step_eq]

/-- One more step. -/
def PathRep.succ {M : Model X μ E F} {σ : X → X} (hσ : Sym M σ) {n : ℕ} (R : PathRep M σ n) :
    PathRep M σ (n + 1) where
  Ω := R.Ω × X
  P := R.P.prod μ
  τ := Prod.map R.τ σ
  τ_mp := R.τ_mp.prod hσ.mp
  Q x y ω := R.Q x ω.2 ω.1 * M.q ω.2 y
  Q_cont := (R.Q_cont.comp
      (by fun_prop : Continuous fun a : X × X × (R.Ω × X) => (a.1, a.2.2.2, a.2.2.1))).mul
    (M.q_cont.comp (by fun_prop : Continuous fun a : X × X × (R.Ω × X) => (a.2.2.2, a.2.1)))
  Q_nonneg x y ω := mul_nonneg (R.Q_nonneg _ _ _) (M.q_pos _ _).le
  Q_inv x y ω := by simp [R.Q_inv, hσ.q_inv]
  Q_int x y := by
    have hc : Continuous fun ω : R.Ω × X => R.Q x ω.2 ω.1 * M.q ω.2 y :=
      (R.Q_cont.comp (by fun_prop : Continuous fun a : R.Ω × X => (x, a.2, a.1))).mul
        (M.q_cont.comp (by fun_prop : Continuous fun a : R.Ω × X => (a.2, y)))
    rw [integral_prod_symm _ (integrable_cont _ hc)]
    simp only [iter, integral_mul_const, R.Q_int]
  W p A A' γ := R.W p A (fun e => (γ e).2) (fun e => (γ e).1) *
    (Real.exp (M.b / 2 * M.x p fun e => (γ e).2) * Real.exp (M.b / 2 * M.x p A'))
  W_cont p := by
    have h1 := M.x_cont p
    have h2 := (R.W_cont p).comp (by fun_prop :
      Continuous fun a : (E → X) × (E → X) × (E → R.Ω × X) =>
        (a.1, (fun e => (a.2.2 e).2), fun e => (a.2.2 e).1))
    refine h2.mul ?_
    fun_prop
  W_lb p A A' γ := by
    have h1 := half_bound M p fun e => (γ e).2
    have h2 := half_bound M p A'
    calc Real.exp (-((n + 1 + 1 : ℕ) * |M.b|)) =
        Real.exp (-((n + 1 : ℕ) * |M.b|)) * Real.exp (-|M.b|) := by
          rw [← Real.exp_add]; congr 1; push_cast; ring
      _ ≤ _ := by
          rw [← Real.exp_add (M.b / 2 * _)]
          refine mul_le_mul (R.W_lb _ _ _ _) (Real.exp_le_exp.2 ?_) (Real.exp_pos _).le
            ((Real.exp_pos _).le.trans (R.W_lb _ _ _ _))
          linarith [h1.1, h2.1]
  W_ub p A A' γ := by
    have h1 := half_bound M p fun e => (γ e).2
    have h2 := half_bound M p A'
    calc _ ≤ Real.exp ((n + 1 : ℕ) * |M.b|) * Real.exp (|M.b|) := by
          rw [← Real.exp_add (M.b / 2 * _)]
          refine mul_le_mul (R.W_ub _ _ _ _) (Real.exp_le_exp.2 ?_) (Real.exp_pos _).le
            (Real.exp_pos _).le
          linarith [h1.2, h2.2]
      _ = _ := by rw [← Real.exp_add]; congr 1; push_cast; ring
  W_local p A A' γ B B' η h := by
    rw [R.W_local p A _ _ B (fun e => (η e).2) (fun e => (η e).1) fun e he =>
        ⟨(h e he).1, by rw [(h e he).2.2], by rw [(h e he).2.2]⟩,
      M.x_local p A' B' fun e he => (h e he).2.1,
      M.x_local p (fun e => (γ e).2) (fun e => (η e).2) fun e he => by
        rw [(h e he).2.2]]
  W_inv p A A' γ := by
    change R.W p (fun e => σ (A e)) (fun e => σ (γ e).2) (fun e => R.τ (γ e).1) *
      (Real.exp (M.b / 2 * M.x p fun e => σ (γ e).2) *
        Real.exp (M.b / 2 * M.x p fun e => σ (A' e))) = _
    rw [R.W_inv p A (fun e => (γ e).2) (fun e => (γ e).1), hσ.x_inv p fun e => (γ e).2, hσ.x_inv]
  rep A A' := by
    let f : (E → R.Ω) × (E → X) → ℝ := fun a =>
      ((∏ e, R.Q (A e) (a.2 e) (a.1 e)) * ∏ p, R.W p A a.2 a.1) * M.step a.2 A'
    have hQ := R.Q_cont
    have hq := M.q_cont
    have hstep : Continuous fun U : E → X => M.step U A' := by
      have h1 := M.x_cont
      have : ∀ e, Continuous fun U : E → X => M.q (U e) (A' e) := fun e =>
        hq.comp (by fun_prop : Continuous fun U : E → X => (U e, A' e))
      unfold Model.step Model.action
      fun_prop
    have hf : Continuous f := by
      refine (Continuous.mul ?_ ?_).mul (hstep.comp continuous_snd)
      · refine continuous_finsetProd _ fun e _ => ?_
        exact hQ.comp (by fun_prop :
          Continuous fun a : (E → R.Ω) × (E → X) => (A e, a.2 e, a.1 e))
      · refine continuous_finsetProd _ fun p _ => ?_
        exact (R.W_cont p).comp (by fun_prop :
          Continuous fun a : (E → R.Ω) × (E → X) => (A, a.2, a.1))
    have h1 := (measurePreserving_arrowProdEquivProdArrow R.Ω X E (fun _ => R.P)
      (fun _ => μ)).integral_comp' f
    have h2 := integral_prod_symm f (integrable_cont
      ((Measure.pi fun _ : E => R.P).prod (Measure.pi fun _ : E => μ)) hf)
    simp only [iter, R.rep]
    simp_rw [← integral_mul_const]
    rw [← h2, ← h1]
    refine integral_congr_ae (Filter.Eventually.of_forall fun γ => ?_)
    simp only [f, MeasurableEquiv.arrowProdEquivProdArrow, Equiv.arrowProdEquivProdArrow,
      MeasurableEquiv.coe_mk, Equiv.coe_fn_mk, step_eq, Finset.prod_mul_distrib]
    ring

theorem PathRep.exists {M : Model X μ E F} {σ : X → X} (hσ : Sym M σ) (n : ℕ) :
    Nonempty (PathRep M σ n) := by
  induction n with
  | zero => exact ⟨PathRep.zero M σ hσ⟩
  | succ n ih => exact ih.map (PathRep.succ hσ)

end WeakSpatial.ExchangeIneq
