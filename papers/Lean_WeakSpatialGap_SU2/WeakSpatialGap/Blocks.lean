import WeakSpatialGap.Combinatorics
import WeakSpatialGap.Paths

/-!
# Exchange, file 5: the marked block kernels of the model and their three properties

Objects are links and faces, `E ⊕ F`. In a block, a link splits its weight `Q` as
`(κ / k) Q + (1 - κ / k) Q`, a face splits its weight `W` as `ω + (W - ω)`.
-/

set_option linter.unusedSectionVars false
open MeasureTheory Finset
open scoped BigOperators

noncomputable section
namespace WeakSpatial.ExchangeIneq
universe u v w

/-! ### Two finite lemmas -/

theorem marks_sum {O : Type v} [Fintype O] [DecidableEq O] (f g : O → ℝ) (P : Finset O) :
    ∑ S : Finset O, (if P ⊆ S then ∏ o, (if o ∈ S then f o else g o) else 0) =
      ∏ o, (f o + if o ∈ P then 0 else g o) := by
  rw [Finset.prod_add, Finset.powerset_univ]
  refine sum_congr rfl fun S _ => ?_
  have h1 : ∏ o, (if o ∈ S then f o else if o ∈ P then 0 else g o) =
      (∏ o ∈ S, f o) * ∏ o ∈ univ \ S, (if o ∈ P then 0 else g o) := by
    rw [← prod_sdiff (subset_univ S), mul_comm]
    congr 1
    · exact prod_congr rfl fun o ho => by simp [ho]
    · exact prod_congr rfl fun o ho => by simp [(mem_sdiff.1 ho).2]
  rw [← h1]
  split_ifs with h
  · refine prod_congr rfl fun o _ => ?_
    by_cases ho : o ∈ S
    · simp [ho]
    · have : o ∉ P := fun h' => ho (h h')
      simp [ho, this]
  · obtain ⟨o, hoP, hoS⟩ := Finset.not_subset.1 h
    exact (prod_eq_zero (mem_univ o) (by simp [hoP, hoS])).symm

theorem marks_dom {O : Type v} [Fintype O] [DecidableEq O] (f g : O → ℝ) (ρ : ℝ)
    (hf : ∀ o, 0 ≤ f o) (hg : ∀ o, 0 ≤ g o) (hfg : ∀ o, f o ≤ ρ * (f o + g o)) (P : Finset O) :
    ∑ S : Finset O, (if P ⊆ S then ∏ o, (if o ∈ S then f o else g o) else 0) ≤
      ρ ^ P.card * ∏ o, (f o + g o) := by
  rw [marks_sum]
  have : ρ ^ P.card = ∏ o, (if o ∈ P then ρ else 1) := by simp
  rw [this, ← prod_mul_distrib]
  refine Finset.prod_le_prod₀ (fun o _ => ?_) fun o _ => ?_
  · have := hf o; have := hg o; split_ifs <;> linarith
  · split_ifs
    · simpa using hfg o
    · simp

theorem marks_total {O : Type v} [Fintype O] [DecidableEq O] (f g : O → ℝ) :
    ∑ S : Finset O, ∏ o, (if o ∈ S then f o else g o) = ∏ o, (f o + g o) := by
  simpa using marks_sum f g ∅

/-! ### Integration of the links that are not read -/

theorem int_unread {Ω : Type u} [MeasurableSpace Ω] (P : Measure Ω) [IsProbabilityMeasure P]
    {E : Type v} [Fintype E] (R : E → Prop) (H : (E → Ω) → ℝ)
    (hH : ∀ γ η : E → Ω, (∀ e, R e → γ e = η e) → H γ = H η)
    (φ φ' : E → Ω → ℝ) (h1 : ∀ e, R e → φ e = φ' e) (h2 : ∀ e, ∫ ω, φ e ω ∂P = ∫ ω, φ' e ω ∂P) :
    ∫ γ, (∏ e, φ e (γ e)) * H γ ∂(Measure.pi fun _ : E => P) =
      ∫ γ, (∏ e, φ' e (γ e)) * H γ ∂(Measure.pi fun _ : E => P) := by
  classical
  have : Nonempty Ω := P.nonempty_of_neZero
  obtain ⟨ω₀⟩ := this
  let ext : ({e // R e} → Ω) → E → Ω := fun a e => if h : R e then a ⟨e, h⟩ else ω₀
  have key : ∀ ψ : E → Ω → ℝ, ∫ γ, (∏ e, ψ e (γ e)) * H γ ∂(Measure.pi fun _ : E => P) =
      (∫ a : {e // R e} → Ω, (∏ e : {e // R e}, ψ e (a e)) * H (ext a)
        ∂(Measure.pi fun _ => P)) * ∏ e : {e // ¬ R e}, ∫ ω, ψ e ω ∂P := by
    intro ψ
    rw [← integral_fintype_prod_eq_prod (𝕜 := ℝ) (fun (e : {e // ¬ R e}) ω => ψ e ω),
      ← integral_prod_mul,
      ← (measurePreserving_piEquivPiSubtypeProd (fun _ : E => P) R).integral_comp']
    refine integral_congr_ae (Filter.Eventually.of_forall fun γ => ?_)
    simp only
    have e1 : H (ext (MeasurableEquiv.piEquivPiSubtypeProd (fun _ : E => Ω) R γ).1) = H γ := by
      refine hH _ _ fun e he => ?_
      simp [ext, he, MeasurableEquiv.piEquivPiSubtypeProd, Equiv.piEquivPiSubtypeProd]
    rw [e1, ← Fintype.prod_subtype_mul_prod_subtype R fun e => ψ e (γ e)]
    simp only [MeasurableEquiv.piEquivPiSubtypeProd, Equiv.piEquivPiSubtypeProd,
      MeasurableEquiv.coe_mk, Equiv.coe_fn_mk]
    ring
  rw [key φ, key φ']
  simp_rw [h2]
  congr 2
  funext a
  congr 1
  exact prod_congr rfl fun e _ => by rw [h1 e e.2]

/-! ### The marked kernels -/

variable {X : Type u} [TopologicalSpace X] [CompactSpace X] [T2Space X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {E : Type v} {F : Type w} [Fintype E] [DecidableEq E] [Fintype F] [DecidableEq F]
  {M : Model X μ E F} {σ : X → X} {n : ℕ}

/-- Marked part of an object. -/
def wM (R : PathRep M σ n) (κ : ℝ) (z z' : E → X) (γ : E → R.Ω) : E ⊕ F → ℝ
  | .inl e => (1 - κ / iter μ M.q n (z e) (z' e)) * R.Q (z e) (z' e) (γ e)
  | .inr p => R.W p z z' γ - Real.exp (-((n + 1 : ℕ) * |M.b|))

/-- Unmarked part of an object. -/
def wU (R : PathRep M σ n) (κ : ℝ) (z z' : E → X) (γ : E → R.Ω) : E ⊕ F → ℝ
  | .inl e => (κ / iter μ M.q n (z e) (z' e)) * R.Q (z e) (z' e) (γ e)
  | .inr _ => Real.exp (-((n + 1 : ℕ) * |M.b|))

/-- The kernel of a block whose marked objects are those of `S`. -/
def blockG (R : PathRep M σ n) (κ : ℝ) (S : Finset (E ⊕ F)) (z z' : E → X) : ℝ :=
  ∫ γ, ∏ o, (if o ∈ S then wM R κ z z' γ o else wU R κ z z' γ o) ∂(Measure.pi fun _ : E => R.P)

/-- The links that an object uses. -/
def foot (M : Model X μ E F) : E ⊕ F → Finset E
  | .inl e => {e}
  | .inr p => M.supp p

/-- Exchange on the links of `J`. -/
def swp {Y : Type u} (σ : Y → Y) (J : Finset E) (z : E → Y) : E → Y :=
  fun e => if e ∈ J then σ (z e) else z e

theorem swp_mp {Y : Type u} [MeasurableSpace Y] {P : Measure Y} [IsProbabilityMeasure P]
    {σ : Y → Y} (h : MeasurePreserving σ P P) (J : Finset E) :
    MeasurePreserving (swp σ J) (Measure.pi fun _ : E => P) (Measure.pi fun _ : E => P) := by
  refine measurePreserving_pi (f := fun e y => if e ∈ J then σ y else y) _ _ fun e => ?_
  by_cases he : e ∈ J
  · simpa [he] using h
  · simpa [he, Function.id_def] using MeasurePreserving.id P

section
variable (R : PathRep M σ n) (κ : ℝ)
  (hκ0 : 0 < κ) (hκ : ∀ x y, κ ≤ iter μ M.q n x y)
include hκ0 hκ

theorem wM_cont (o : E ⊕ F) : Continuous
    fun a : ((E → X) × (E → X)) × (E → R.Ω) => wM R κ a.1.1 a.1.2 a.2 o := by
  cases o with
  | inl e =>
    have h1 : Continuous fun a : ((E → X) × (E → X)) × (E → R.Ω) =>
        iter μ M.q n (a.1.1 e) (a.1.2 e) := (iter_cont μ M.q M.q_cont n).comp
      (by fun_prop : Continuous fun a : ((E → X) × (E → X)) × (E → R.Ω) => (a.1.1 e, a.1.2 e))
    have h2 := R.Q_cont.comp (by fun_prop : Continuous
      fun a : ((E → X) × (E → X)) × (E → R.Ω) => (a.1.1 e, a.1.2 e, a.2 e))
    exact (continuous_const.sub (continuous_const.div h1
      fun a => (hκ0.trans_le (hκ _ _)).ne')).mul h2
  | inr p =>
    exact ((R.W_cont p).comp (by fun_prop : Continuous
      fun a : ((E → X) × (E → X)) × (E → R.Ω) => (a.1.1, a.1.2, a.2))).sub continuous_const

theorem wU_cont (o : E ⊕ F) : Continuous
    fun a : ((E → X) × (E → X)) × (E → R.Ω) => wU R κ a.1.1 a.1.2 a.2 o := by
  cases o with
  | inl e =>
    have h1 : Continuous fun a : ((E → X) × (E → X)) × (E → R.Ω) =>
        iter μ M.q n (a.1.1 e) (a.1.2 e) := (iter_cont μ M.q M.q_cont n).comp
      (by fun_prop : Continuous fun a : ((E → X) × (E → X)) × (E → R.Ω) => (a.1.1 e, a.1.2 e))
    have h2 := R.Q_cont.comp (by fun_prop : Continuous
      fun a : ((E → X) × (E → X)) × (E → R.Ω) => (a.1.1 e, a.1.2 e, a.2 e))
    exact (continuous_const.div h1 fun a => (hκ0.trans_le (hκ _ _)).ne').mul h2
  | inr p => exact continuous_const

theorem term_cont (S : Finset (E ⊕ F)) : Continuous
    fun a : ((E → X) × (E → X)) × (E → R.Ω) =>
      ∏ o, (if o ∈ S then wM R κ a.1.1 a.1.2 a.2 o else wU R κ a.1.1 a.1.2 a.2 o) := by
  refine continuous_finsetProd _ fun o _ => ?_
  by_cases h : o ∈ S
  · simpa [h] using wM_cont R κ hκ0 hκ o
  · simpa [h] using wU_cont R κ hκ0 hκ o

theorem blockG_cont (S : Finset (E ⊕ F)) : Continuous (Function.uncurry (blockG R κ S)) :=
  continuous_int (Measure.pi fun _ : E => R.P) (P := (E → X) × (E → X))
    (f := fun p γ => ∏ o, (if o ∈ S then wM R κ p.1 p.2 γ o else wU R κ p.1 p.2 γ o))
    (term_cont R κ hκ0 hκ S)

theorem wM_nonneg (z z' : E → X) (γ : E → R.Ω) (o : E ⊕ F) : 0 ≤ wM R κ z z' γ o := by
  cases o with
  | inl e =>
    refine mul_nonneg (sub_nonneg.2 ?_) (R.Q_nonneg _ _ _)
    exact (div_le_one (hκ0.trans_le (hκ _ _))).2 (hκ _ _)
  | inr p => exact sub_nonneg.2 (R.W_lb _ _ _ _)

theorem wU_nonneg (z z' : E → X) (γ : E → R.Ω) (o : E ⊕ F) : 0 ≤ wU R κ z z' γ o := by
  cases o with
  | inl e => exact mul_nonneg (div_nonneg hκ0.le (hκ0.le.trans (hκ _ _))) (R.Q_nonneg _ _ _)
  | inr p => exact (Real.exp_pos _).le

theorem blockG_nonneg (S : Finset (E ⊕ F)) (z z' : E → X) : 0 ≤ blockG R κ S z z' := by
  refine integral_nonneg fun γ => prod_nonneg fun o _ => ?_
  split_ifs
  · exact wM_nonneg R κ hκ0 hκ z z' γ o
  · exact wU_nonneg R κ hκ0 hκ z z' γ o

theorem total_eq (z z' : E → X) :
    iter (Measure.pi fun _ : E => μ) M.step n z z' =
      ∫ γ, ∏ o, (wM R κ z z' γ o + wU R κ z z' γ o) ∂(Measure.pi fun _ : E => R.P) := by
  rw [R.rep]
  refine integral_congr_ae (Filter.Eventually.of_forall fun γ => ?_)
  simp only [Fintype.prod_sum_type, wM, wU]
  congr 1
  · exact prod_congr rfl fun e _ => by ring
  · exact prod_congr rfl fun e _ => by ring

theorem term_int (S : Finset (E ⊕ F)) (z z' : E → X) : Integrable
    (fun γ => ∏ o, (if o ∈ S then wM R κ z z' γ o else wU R κ z z' γ o))
    (Measure.pi fun _ : E => R.P) :=
  integrable_cont _ ((term_cont R κ hκ0 hκ S).comp
    (by fun_prop : Continuous fun γ : E → R.Ω => ((z, z'), γ)))

theorem blockG_sum (z z' : E → X) :
    ∑ S, blockG R κ S z z' = iter (Measure.pi fun _ : E => μ) M.step n z z' := by
  rw [total_eq R κ hκ0 hκ]
  unfold blockG
  rw [← integral_finsetSum _ fun S _ => term_int R κ hκ0 hκ S z z']
  refine integral_congr_ae (Filter.Eventually.of_forall fun γ => ?_)
  exact marks_total _ _

theorem blockG_dom (ρ : ℝ) (hρk : ∀ x y, iter μ M.q n x y - κ ≤ ρ * iter μ M.q n x y)
    (hρw : 1 - Real.exp (-(2 * ((n + 1 : ℕ) * |M.b|))) ≤ ρ)
    (P : Finset (E ⊕ F)) (z z' : E → X) :
    ∑ S : Finset (E ⊕ F), (if P ⊆ S then blockG R κ S z z' else 0) ≤
      ρ ^ P.card * iter (Measure.pi fun _ : E => μ) M.step n z z' := by
  have hI : ∀ S : Finset (E ⊕ F), Integrable (fun γ => if P ⊆ S then
      ∏ o, (if o ∈ S then wM R κ z z' γ o else wU R κ z z' γ o) else 0)
      (Measure.pi fun _ : E => R.P) := by
    intro S
    by_cases h : P ⊆ S
    · simpa [h] using term_int R κ hκ0 hκ S z z'
    · simp [h]
  have h1 : ∀ S : Finset (E ⊕ F), (if P ⊆ S then blockG R κ S z z' else 0) =
      ∫ γ, (if P ⊆ S then
        ∏ o, (if o ∈ S then wM R κ z z' γ o else wU R κ z z' γ o) else 0)
          ∂(Measure.pi fun _ : E => R.P) := by
    intro S
    split_ifs
    · rfl
    · simp
  simp_rw [h1]
  rw [← integral_finsetSum _ fun S _ => hI S, total_eq R κ hκ0 hκ, ← integral_const_mul]
  have hc : Continuous fun γ : E → R.Ω => ∏ o, (wM R κ z z' γ o + wU R κ z z' γ o) := by
    refine continuous_finsetProd _ fun o _ => ?_
    exact ((wM_cont R κ hκ0 hκ o).comp
      (by fun_prop : Continuous fun γ : E → R.Ω => ((z, z'), γ))).add
      ((wU_cont R κ hκ0 hκ o).comp
      (by fun_prop : Continuous fun γ : E → R.Ω => ((z, z'), γ)))
  refine integral_mono (integrable_finsetSum _ fun S _ => hI S)
    ((integrable_cont _ hc).const_mul _) fun γ => ?_
  refine marks_dom _ _ ρ (wM_nonneg R κ hκ0 hκ z z' γ) (wU_nonneg R κ hκ0 hκ z z' γ) ?_ P
  intro o
  cases o with
  | inl e =>
    have hk := hκ0.trans_le (hκ (z e) (z' e))
    simp only [wM, wU]
    have h2 : (1 - κ / iter μ M.q n (z e) (z' e)) ≤ ρ := by
      have := hρk (z e) (z' e)
      rw [sub_le_iff_le_add, ← sub_le_iff_le_add', le_div_iff₀ hk]
      linarith
    have := mul_le_mul_of_nonneg_right h2 (R.Q_nonneg (z e) (z' e) (γ e))
    linarith
  | inr p =>
    simp only [wM, wU]
    have h2 := R.W_ub p z z' γ
    have h3 : Real.exp (-(2 * ((n + 1 : ℕ) * |M.b|))) * Real.exp ((n + 1 : ℕ) * |M.b|) =
        Real.exp (-((n + 1 : ℕ) * |M.b|)) := by
      rw [← Real.exp_add]; congr 1; ring
    have h4 : 0 ≤ R.W p z z' γ := (Real.exp_pos _).le.trans (R.W_lb p z z' γ)
    have h5 := mul_le_mul_of_nonneg_left h2
      (Real.exp_pos (-(2 * ((n + 1 : ℕ) * |M.b|)))).le
    have h6 := mul_le_mul_of_nonneg_right hρw h4
    rw [h3] at h5
    linarith

set_option maxHeartbeats 2000000 in
theorem blockG_cut (S : Finset (E ⊕ F)) (J J' : Finset E)
    (hJ : Compat (foot M) S J J') (z z' : E → X) :
    blockG R κ S (swp σ J z) (swp σ J' z') = blockG R κ S z z' := by
  classical
  -- read links
  let Rd : E → Prop := fun e => ∃ p, Sum.inr p ∈ S ∧ e ∈ M.supp p
  have hRd : ∀ e, Rd e ∨ Sum.inl e ∈ S → (e ∈ J ↔ e ∈ J') := by
    rintro e (⟨p, hp, he⟩ | he)
    · rcases hJ _ hp with ⟨a, b⟩ | ⟨a, b⟩
      · exact ⟨fun _ => b he, fun _ => a he⟩
      · exact ⟨fun h => (Finset.disjoint_left.1 a he h).elim,
          fun h => (Finset.disjoint_left.1 b he h).elim⟩
    · have hm : e ∈ foot M (Sum.inl e : E ⊕ F) := by simp [foot]
      rcases hJ _ he with ⟨a, b⟩ | ⟨a, b⟩
      · exact ⟨fun _ => b hm, fun _ => a hm⟩
      · exact ⟨fun h => (Finset.disjoint_left.1 a hm h).elim,
          fun h => (Finset.disjoint_left.1 b hm h).elim⟩
  let c : Prop → ℝ → ℝ := fun P k => by classical exact if P then 1 - κ / k else κ / k
  let φ : (E → X) → (E → X) → E → R.Ω → ℝ := fun z z' e ω =>
    c (Sum.inl e ∈ S) (iter μ M.q n (z e) (z' e)) * R.Q (z e) (z' e) ω
  let H : (E → X) → (E → X) → (E → R.Ω) → ℝ := fun z z' γ => ∏ p : F,
    if Sum.inr p ∈ S then R.W p z z' γ - Real.exp (-((n + 1 : ℕ) * |M.b|))
      else Real.exp (-((n + 1 : ℕ) * |M.b|))
  have hsplit : ∀ z z' (γ : E → R.Ω),
      ∏ o, (if o ∈ S then wM R κ z z' γ o else wU R κ z z' γ o) =
        (∏ e, φ z z' e (γ e)) * H z z' γ := by
    intro z z' γ
    rw [Fintype.prod_sum_type]
    congr 1
    refine prod_congr rfl fun e _ => ?_
    simp only [φ, c, wM, wU]
    split_ifs <;> rfl
  have hkinv : ∀ x y, iter μ M.q n (σ x) (σ y) = iter μ M.q n x y := by
    intro x y
    rw [← R.Q_int, ← R.Q_int]
    have hcQ : Continuous fun ω => R.Q (σ x) (σ y) ω := R.Q_cont.comp
      (by fun_prop : Continuous fun ω : R.Ω => (σ x, σ y, ω))
    have h1 := integral_map (μ := R.P) (φ := R.τ) R.τ_mp.measurable.aemeasurable
      hcQ.aestronglyMeasurable
    rw [R.τ_mp.map_eq] at h1
    rw [h1]
    simp_rw [R.Q_inv]
  unfold blockG
  have hmp := swp_mp (E := E) R.τ_mp J
  have hc : Continuous fun γ : E → R.Ω => ∏ o,
      (if o ∈ S then wM R κ (swp σ J z) (swp σ J' z') γ o else
        wU R κ (swp σ J z) (swp σ J' z') γ o) := (term_cont R κ hκ0 hκ S).comp
    (by fun_prop : Continuous fun γ : E → R.Ω => ((swp σ J z, swp σ J' z'), γ))
  have h1 := integral_map (μ := Measure.pi fun _ : E => R.P) (φ := swp R.τ J)
    hmp.measurable.aemeasurable hc.aestronglyMeasurable
  rw [hmp.map_eq] at h1
  rw [h1]
  simp_rw [hsplit]
  -- the faces see a full exchange or nothing
  have hHinv : ∀ γ : E → R.Ω, H (swp σ J z) (swp σ J' z') (swp R.τ J γ) = H z z' γ := by
    intro γ
    refine prod_congr rfl fun p _ => ?_
    split_ifs with hp
    · congr 1
      rcases hJ _ hp with ⟨a, b⟩ | ⟨a, b⟩
      · rw [← R.W_inv p z z' γ]
        refine R.W_local p _ _ _ _ _ _ fun e he => ?_
        have h1 : e ∈ J := a he
        have h2 : e ∈ J' := b he
        simp [swp, h1, h2]
      · refine R.W_local p _ _ _ _ _ _ fun e he => ?_
        have h1 : e ∉ J := Finset.disjoint_left.1 a he
        have h2 : e ∉ J' := Finset.disjoint_left.1 b he
        simp [swp, h1, h2]
    · rfl
  simp_rw [hHinv]
  refine int_unread R.P Rd (H z z') ?_
    (fun e ω => φ (swp σ J z) (swp σ J' z') e (if e ∈ J then R.τ ω else ω)) (φ z z') ?_ ?_
  · intro γ η h
    refine prod_congr rfl fun p _ => ?_
    split_ifs with hp
    · congr 1
      exact R.W_local p _ _ _ _ _ _ fun e he => ⟨rfl, rfl, h e ⟨p, hp, he⟩⟩
    · rfl
  · intro e he
    have hJe := hRd e (Or.inl he)
    funext ω
    by_cases h : e ∈ J
    · simp [φ, swp, h, hJe.1 h, hkinv, R.Q_inv]
    · have h' : e ∉ J' := fun h' => h (hJe.2 h')
      simp [φ, swp, h, h']
  · intro e
    by_cases he : Sum.inl e ∈ S
    · have hJe := hRd e (Or.inr he)
      refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
      by_cases h : e ∈ J
      · simp [φ, swp, h, hJe.1 h, hkinv, R.Q_inv]
      · have h' : e ∉ J' := fun h' => h (hJe.2 h')
        simp [φ, swp, h, h']
    · have hval : ∀ x y, (∫ ω, c (Sum.inl e ∈ S) (iter μ M.q n x y) * R.Q x y ω ∂(R.P)) = κ := by
        intro x y
        rw [integral_const_mul, R.Q_int]
        simp only [c, he, ite_false]
        exact div_mul_cancel₀ _ (hκ0.trans_le (hκ _ _)).ne'
      have h2 : (∫ ω, φ z z' e ω ∂(R.P)) = κ := hval _ _
      rw [h2]
      by_cases h : e ∈ J
      · simp only [h, ite_true]
        have hcQ : Continuous fun ω => φ (swp σ J z) (swp σ J' z') e ω :=
          continuous_const.mul (R.Q_cont.comp
            (by fun_prop : Continuous fun ω : R.Ω => (swp σ J z e, swp σ J' z' e, ω)))
        have h1 := integral_map (μ := R.P) (φ := R.τ) R.τ_mp.measurable.aemeasurable
          hcQ.aestronglyMeasurable
        rw [R.τ_mp.map_eq] at h1
        rw [← h1]
        exact hval _ _
      · simp only [h, ite_false]
        exact hval _ _

end
end WeakSpatial.ExchangeIneq
