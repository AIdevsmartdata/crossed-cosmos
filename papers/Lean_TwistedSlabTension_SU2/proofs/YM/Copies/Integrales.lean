import YM.Copies.Etalement

/-!
# NEW FILE. The integral of the quadratic density over a sector, in terms of the integrals of the components

`Calme n ρ` : the fields of the copies theory whose plaquettes are all at distance at most `ρ` from one. On the covering it
contains the product of the sets `Sain ρ` of the components, and it is contained in the product of the sets `Sain (9ρ)`.
`secteur_min`, `secteur_max` : the integral over the sector `holo s t` of `exp (-x * quad)` on `Calme n ρ` is between
`facteur * integrale(ρ) ^ |C|` and `facteur * integrale(9ρ) ^ |C|`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators

section general
variable {G : Gauge} {row : PlaqAxes → ℕ → (ℝ × Slot)}

lemma pull_cont (σ : Signed) : Continuous fun W : CoverConfig G => pull σ 0 W := by
  refine continuous_pi fun e => ?_
  obtain ⟨x,i⟩ := e
  unfold pull
  generalize (posDir i).rotate σ = d
  rcases d with ⟨j,b|b⟩
  · exact continuous_apply _
  · exact (continuous_apply (_ : Cover × Axis)).inv

lemma ligneG_cont (hr : Sommable row) (σ : Signed) (q : PlaqAxes) :
    Continuous fun W : CoverConfig G => ligneG row σ W q := by
  unfold ligneG
  refine continuous_tsum (fun i => ?_) ((hr q).mul_right 2) fun i W => ?_
  · have h : Continuous fun W : CoverConfig G => (row q i).2.eval (pull σ 0 W) := (row q i).2.cont.comp (pull_cont σ)
    exact h.const_smul (row q i).1
  · rw [norm_smul, Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left (Slot.eval_norm _ _) (abs_nonneg _)
end general

variable {n : Side}

/-- The fields of the copies theory whose plaquettes are all at distance at most `ρ` from one. -/
def Calme (n : Side) (ρ : ℝ) : Set (Config (groupe Om) n) :=
  {U | ∀ p : Face (Per n), (groupe Om).chord (faceValue U p) ≤ ρ}

lemma calme_closed (ρ : ℝ) : IsClosed (Calme n ρ) := by
  have : Calme n ρ = ⋂ p : Face (Per n), {U | (groupe Om).chord (faceValue U p) ≤ ρ} := by ext U; simp [Calme]
  rw [this]
  refine isClosed_iInter fun p => isClosed_le ?_ continuous_const
  exact (groupe Om).continuous_chord.comp (continuous_travel _ _)

lemma calme_gauge (ρ : ℝ) (t : Site n → (groupe Om).El) (U : Config (groupe Om) n) :
    Lattice.gauge t U ∈ Calme n ρ ↔ U ∈ Calme n ρ := by
  unfold Calme
  simp only [mem_setOf_eq, face_gauge, Gauge.chord_conj]

/-! ### The quadratic part -/

variable {R : PathData (groupe Om)}

lemma quad_cont (hr : Sommable R.row) (c : ℝ) : Continuous fun U : Config (groupe Om) n => quad c R U := by
  unfold quad energy
  refine (continuous_const.mul (continuous_finsetSum _ fun p _ => ?_)).add
    (continuous_const.mul (continuous_finsetSum _ fun σ _ => continuous_finsetSum _ fun p _ => ?_))
  · exact (groupe Om).continuous_price.comp (continuous_travel _ _)
  · obtain ⟨x,q⟩ := p
    simp only [ell_ligne]
    refine ((ligneG_cont hr σ q).comp ?_).norm.pow 2
    exact continuous_pi fun e => continuous_apply (wrap n e.1 + affine σ 0 x, e.2)

lemma quad_gauge (hr : Sommable R.row) (c : ℝ) (t : Site n → (groupe Om).El) (U : Config (groupe Om) n) :
    quad c R (Lattice.gauge t U) = quad c R U := by
  have h : ∑ σ : Signed, ∑ p : Face (Per n), ‖R.ell (pull σ 0 (Lattice.gauge t U)) p‖^2 =
      ∑ σ : Signed, ∑ p : Face (Per n), ‖R.ell (pull σ 0 U) p‖^2 := by
    refine Finset.sum_congr rfl fun σ _ => Finset.sum_congr rfl fun p _ => ?_
    obtain ⟨x,q⟩ := p
    rw [ell_ligne, ell_ligne, expandAt_gauge, ligneG_norm hr]
  unfold quad
  rw [energy_gauge, h]

lemma quad_nonneg {c : ℝ} (hc : 0 ≤ c) (U : Config (groupe Om) n) : 0 ≤ quad c R U := by
  unfold quad energy
  have h1 : 0 ≤ ∑ p : Face (Per n), (groupe Om).price (faceValue U p) :=
    Finset.sum_nonneg fun p _ => ((groupe Om).price_range _).1
  have h2 : 0 ≤ ∑ σ : Signed, ∑ p : Face (Per n), ‖R.ell (pull σ 0 U) p‖^2 :=
    Finset.sum_nonneg fun σ _ => Finset.sum_nonneg fun p _ => sq_nonneg _
  exact add_nonneg (mul_nonneg hc h1) (mul_nonneg (by norm_num) h2)

/-- The quadratic density on the healthy fields. -/
def densQ (x c ρ : ℝ) (R : PathData (groupe Om)) (n : Side) : Config (groupe Om) n → ℝ :=
  (Calme n ρ).indicator fun U => Real.exp (-x * quad c R U)

lemma densQ_gauge (hr : Sommable R.row) (x c ρ : ℝ) (t : Site n → (groupe Om).El) (U : Config (groupe Om) n) :
    densQ x c ρ R n (Lattice.gauge t U) = densQ x c ρ R n U := by
  unfold densQ
  by_cases h : U ∈ Calme n ρ
  · rw [indicator_of_mem h, indicator_of_mem ((calme_gauge ρ t U).mpr h), quad_gauge hr]
  · rw [indicator_of_notMem h, indicator_of_notMem fun h' => h ((calme_gauge ρ t U).mp h')]

lemma densQ_nonneg (x c ρ : ℝ) (U : Config (groupe Om) n) : 0 ≤ densQ x c ρ R n U :=
  indicator_nonneg (fun _ _ => (Real.exp_pos _).le) U

lemma densQ_le {x c : ℝ} (hx : 0 ≤ x) (hc : 0 ≤ c) (ρ : ℝ) (U : Config (groupe Om) n) : densQ x c ρ R n U ≤ 1 := by
  unfold densQ
  by_cases h : U ∈ Calme n ρ
  · rw [indicator_of_mem h]
    refine Real.exp_le_one_iff.mpr ?_
    have := mul_nonneg hx (quad_nonneg (R := R) hc U)
    linarith
  · rw [indicator_of_notMem h]; exact zero_le_one

lemma densQ_meas (hr : Sommable R.row) (x c ρ : ℝ) : Measurable (densQ x c ρ R n) :=
  (Real.continuous_exp.comp (continuous_const.mul (quad_cont hr c))).measurable.indicator (calme_closed ρ).measurableSet

lemma densQ_int (hr : Sommable R.row) {x c : ℝ} (hx : 0 ≤ x) (hc : 0 ≤ c) (ρ : ℝ) :
    Integrable (densQ x c ρ R n) (prior (groupe Om) n) := by
  refine Integrable.of_bound (densQ_meas hr x c ρ).aestronglyMeasurable 1 (Filter.Eventually.of_forall fun U => ?_)
  rw [Real.norm_of_nonneg (densQ_nonneg x c ρ U)]; exact densQ_le hx hc ρ U

/-! ### The components -/

section composantes
variable {row : PlaqAxes → ℕ → (ℝ × Slot)} (L : Fin 4 → ℕ) [∀ i, NeZero (L i)]

omit [∀ i, NeZero (L i)] in
lemma relief_cont (s : Bool) : Continuous fun U : Lien L → S.El => relief s L U := by
  refine continuous_pi fun e => ?_
  exact continuous_const.mul (continuous_apply _)

omit [∀ i, NeZero (L i)] in
lemma plaq_cont' {H : Type} [Group H] [TopologicalSpace H] [IsTopologicalGroup H] (Y : PlanLean2.Site L) (i j : Fin 4) :
    Continuous fun U : Lien L → H => plaq U Y i j := by
  unfold plaq
  have h (l : Lien L) : Continuous fun U : Lien L → H => U l := continuous_apply l
  exact (((h _).mul (h _)).mul (h _).inv).mul (h _).inv

omit [∀ i, NeZero (L i)] in
lemma coin_cont (s : Bool) (Y : PlanLean2.Site L) (i j : Fin 4) :
    Continuous fun U : Lien L → S.El => coin s Y i j * plaq U Y i j :=
  (continuous_const_mul (coin s Y i j)).comp (plaq_cont' L Y i j)

omit [∀ i, NeZero (L i)] in
lemma ligne_cont (hr : Sommable row) (s : Bool) (σ : Signed) (z : Cover) (q : PlaqAxes) :
    Continuous fun U : Lien L → S.El => ligne row σ (relief s L U) z q := by
  change Continuous ((fun W : CoverConfig S => ligneG row σ W q) ∘ fun U : Lien L → S.El => translate z (relief s L U))
  refine (ligneG_cont hr σ q).comp ?_
  exact continuous_pi fun e => (continuous_apply (e.1 + z, e.2)).comp (relief_cont L s)

lemma forme_cont (hr : Sommable row) (c : ℝ) (s : Bool) : Continuous fun U : Lien L → S.El => forme c row s L U := by
  unfold forme
  refine continuous_finsetSum _ fun Y _ => continuous_finsetSum _ fun q _ => ?_
  exact (continuous_const.mul (S.continuous_price.comp (coin_cont L s Y q.val.1 q.val.2))).add
    (continuous_const.mul (continuous_finsetSum _ fun σ _ => ((ligne_cont L hr s σ (rep4 Y) q).norm.pow 2)))

lemma forme_nonneg {c : ℝ} (hc : 0 ≤ c) (s : Bool) (U : Lien L → S.El) : 0 ≤ forme c row s L U := by
  unfold forme
  refine Finset.sum_nonneg fun Y _ => Finset.sum_nonneg fun q _ => ?_
  have h1 := (S.price_range (coin s Y q.val.1 q.val.2 * plaq U Y q.val.1 q.val.2)).1
  have h2 : 0 ≤ ∑ σ : Signed, ‖ligne row σ (relief s L U) (rep4 Y) q‖^2 := Finset.sum_nonneg fun σ _ => sq_nonneg _
  exact add_nonneg (mul_nonneg hc h1) (mul_nonneg (by norm_num) h2)

omit [∀ i, NeZero (L i)] in
lemma sain_closed (s : Bool) (ρ : ℝ) : IsClosed (Sain s L ρ) := by
  have : Sain s L ρ = ⋂ Y : PlanLean2.Site L, ⋂ q : PlaqAxes,
      {U : Lien L → S.El | S.chord (coin s Y q.val.1 q.val.2 * plaq U Y q.val.1 q.val.2) ≤ ρ} := by ext U; simp [Sain]
  rw [this]
  exact isClosed_iInter fun Y => isClosed_iInter fun q =>
    isClosed_le (S.continuous_chord.comp (coin_cont L s Y q.val.1 q.val.2)) continuous_const

/-- The density of one component. -/
def densC (β c ρ : ℝ) (row : PlaqAxes → ℕ → (ℝ × Slot)) (s : Bool) : (Lien L → S.El) → ℝ :=
  (Sain s L ρ).indicator fun U => Real.exp (-β * forme c row s L U)

lemma integrale_eq (β c ρ : ℝ) (s : Bool) : integrale β c row s L ρ =
    ∫ U, densC L β c ρ row s U ∂(Measure.pi fun _ : Lien L => S.probHaar) := by
  unfold integrale densC
  rw [integral_indicator (sain_closed L s ρ).measurableSet]

lemma densC_nonneg (β c ρ : ℝ) (s : Bool) (U : Lien L → S.El) : 0 ≤ densC L β c ρ row s U :=
  indicator_nonneg (fun _ _ => (Real.exp_pos _).le) U

lemma densC_le {β c : ℝ} (hβ : 0 ≤ β) (hc : 0 ≤ c) (ρ : ℝ) (s : Bool) (U : Lien L → S.El) : densC L β c ρ row s U ≤ 1 := by
  unfold densC
  by_cases h : U ∈ Sain s L ρ
  · rw [indicator_of_mem h]
    refine Real.exp_le_one_iff.mpr ?_
    have := mul_nonneg hβ (forme_nonneg (row := row) L hc s U)
    linarith
  · rw [indicator_of_notMem h]; exact zero_le_one

lemma densC_meas (hr : Sommable row) (β c ρ : ℝ) (s : Bool) : Measurable (densC L β c ρ row s) :=
  (Real.continuous_exp.comp (continuous_const.mul (forme_cont L hr c s))).measurable.indicator (sain_closed L s ρ).measurableSet
end composantes

/-! ### The sector on the covering -/

variable {r : ℕ} [NeZero r] {C : Type} [Fintype C] {t : ZMod 9} (Fe : Feuilles r C t)

lemma chord_champ (s : Bool) (Z : C × Lien (big n.val r) → S.El) (y : Site n) (q : PlaqAxes) :
    (groupe Om).chord (faceValue (champ Fe s Z) (y,q))^2 = (81:ℝ)⁻¹ * ∑ k : Om,
      S.chord (coin s (idx Fe (y,k)).2 q.val.1 q.val.2 * plaq (compo Z (idx Fe (y,k)).1) (idx Fe (y,k)).2 q.val.1 q.val.2)^2 := by
  rw [Gauge.chord_price, price_champ]
  simp only [Gauge.chord_price, ← Finset.mul_sum]; ring

lemma calme_of_sain (s : Bool) (Z : C × Lien (big n.val r) → S.El) {ρ : ℝ} (hρ : 0 ≤ ρ)
    (h : ∀ c, compo Z c ∈ Sain s (big n.val r) ρ) : champ Fe s Z ∈ Calme n ρ := by
  rintro ⟨y,q⟩
  refine (sq_le_sq₀ ((groupe Om).chord_nonneg _) hρ).mp ?_
  rw [chord_champ]
  have h1 : ∑ k : Om, S.chord (coin s (idx Fe (y,k)).2 q.val.1 q.val.2 *
      plaq (compo Z (idx Fe (y,k)).1) (idx Fe (y,k)).2 q.val.1 q.val.2)^2 ≤ ∑ _k : Om, ρ^2 :=
    Finset.sum_le_sum fun k _ => pow_le_pow_left₀ (S.chord_nonneg _) (h _ _ q) 2
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, card_Om] at h1
  linarith

lemma sain_of_calme (s : Bool) (Z : C × Lien (big n.val r) → S.El) {ρ : ℝ} (hρ : 0 ≤ ρ)
    (h : champ Fe s Z ∈ Calme n ρ) (c : C) : compo Z c ∈ Sain s (big n.val r) (9*ρ) := by
  intro Y q
  obtain ⟨⟨y,k⟩,hy⟩ := (idx_bij (n := n) Fe).surjective (c,Y)
  refine (sq_le_sq₀ (S.chord_nonneg _) (by positivity)).mp ?_
  have h1 := pow_le_pow_left₀ ((groupe Om).chord_nonneg _) (h (y,q)) 2
  rw [chord_champ] at h1
  have h2 := Finset.single_le_sum (f := fun k : Om => S.chord (coin s (idx Fe (y,k)).2 q.val.1 q.val.2 *
      plaq (compo Z (idx Fe (y,k)).1) (idx Fe (y,k)).2 q.val.1 q.val.2)^2) (fun k _ => sq_nonneg _) (Finset.mem_univ k)
  rw [hy] at h2
  nlinarith

/-- The product of the densities of the components, below. -/
lemma prod_le_densQ (hr : Sommable R.row) (s : Bool) (Z : C × Lien (big n.val r) → S.El) {x c ρ : ℝ} (hρ : 0 ≤ ρ) :
    ∏ c', densC (big n.val r) (x/81) c ρ R.row s (compo Z c') ≤ densQ x c ρ R n (champ Fe s Z) := by
  by_cases h : ∀ c', compo Z c' ∈ Sain s (big n.val r) ρ
  · have h1 := calme_of_sain Fe s Z hρ h
    unfold densQ densC
    rw [indicator_of_mem h1, Finset.prod_congr rfl fun c' _ => indicator_of_mem (h c') _, ← Real.exp_sum, quad_champ Fe c hr s Z,
      ← Finset.mul_sum]
    apply le_of_eq; congr 1; ring
  · push Not at h
    obtain ⟨c',hc⟩ := h
    have h0 : densC (big n.val r) (x/81) c ρ R.row s (compo Z c') = 0 := indicator_of_notMem hc _
    rw [Finset.prod_eq_zero (Finset.mem_univ c') h0]; exact densQ_nonneg ..

/-- The product of the densities of the components, above. -/
lemma densQ_le_prod (hr : Sommable R.row) (s : Bool) (Z : C × Lien (big n.val r) → S.El) {x c ρ : ℝ} (hρ : 0 ≤ ρ) :
    densQ x c ρ R n (champ Fe s Z) ≤ ∏ c', densC (big n.val r) (x/81) c (9*ρ) R.row s (compo Z c') := by
  by_cases h : champ Fe s Z ∈ Calme n ρ
  · have h1 := sain_of_calme Fe s Z hρ h
    unfold densQ densC
    rw [indicator_of_mem h, Finset.prod_congr rfl fun c' _ => indicator_of_mem (h1 c') _, ← Real.exp_sum, quad_champ Fe c hr s Z,
      ← Finset.mul_sum]
    apply le_of_eq; congr 1; ring
  · unfold densQ
    rw [indicator_of_notMem h]
    exact Finset.prod_nonneg fun c' _ => densC_nonneg ..

/-- The integral over the fields above the seam field, in the variables of the components. -/
lemma over_champ (s : Bool) {F : Config (groupe Om) n → ℝ} (hF : Measurable F) :
    ∫ U in Over Om (seam n (holo s t)), F U ∂prior (groupe Om) n =
      (massK Om : ℝ) ^ Fintype.card (Edge (Site n)) *
        ∫ Z : C × Lien (big n.val r) → S.El, F (champ Fe s Z) ∂(Measure.pi fun _ => S.probHaar) := by
  rw [field_measure, haarE_eq]
  have hm : Measurable fun (x : Edge (Site n) → Om → S.El) (e : Edge (Site n)) => elt (x e) (seam n (holo s t) e) := by
    refine measurable_pi_lambda _ fun e => ?_
    have : (fun x : Edge (Site n) → Om → S.El => elt (x e) (seam n (holo s t) e)) = fun x => emb Om (x e) * elt 1 (seam n (holo s t) e) :=
      funext fun x => elt_eq Om (x e) (seam n (holo s t) e)
    rw [this]
    exact ((emb_cont Om).mul continuous_const).measurable.comp (measurable_pi_apply e)
  rw [integral_map hm.aemeasurable hF.aestronglyMeasurable, integral_smul_nnreal_measure]
  have hsp := spreadE_preserving (n := n) Fe s
  have h5 : ∫ x : Edge (Site n) → Om → S.El, F (fun e => elt (x e) (seam n (holo s t) e)) ∂(Measure.pi fun _ : Edge (Site n) => haarΩ Om) =
      ∫ Z : C × Lien (big n.val r) → S.El, F (champ Fe s Z) ∂(Measure.pi fun _ => S.probHaar) := by
    rw [← hsp.map_eq]
    exact integral_map hsp.measurable.aemeasurable (hF.comp hm).aestronglyMeasurable
  rw [h5, NNReal.smul_def, smul_eq_mul]
  push_cast; rfl

/-- The integral of a product over the components. -/
lemma prod_compo {f : (Lien (big n.val r) → S.El) → ℝ} :
    ∫ Z : C × Lien (big n.val r) → S.El, ∏ c, f (compo Z c) ∂(Measure.pi fun _ => S.probHaar) =
      (∫ U, f U ∂(Measure.pi fun _ : Lien (big n.val r) => S.probHaar)) ^ Fintype.card C := by
  have h3 := mesure_tableau S.probHaar C (Lien (big n.val r))
  have h4 : ∫ Z : C × Lien (big n.val r) → S.El, ∏ c, f (compo Z c) ∂(Measure.pi fun _ => S.probHaar) =
      ∫ X : C → Lien (big n.val r) → S.El, ∏ c, f (X c) ∂(Measure.pi fun _ => Measure.pi fun _ => S.probHaar) :=
    h3.integral_comp' (g := fun X : C → Lien (big n.val r) → S.El => ∏ c, f (X c))
  rw [h4, integral_fintype_prod_eq_prod (fun _ (X : Lien (big n.val r) → S.El) => f X), Finset.prod_const, Finset.card_univ]

omit [NeZero r] [Fintype C] in
lemma compo_meas (c : C) : Measurable fun Z : C × Lien (big n.val r) → S.El => compo Z c :=
  measurable_pi_lambda _ fun _ => measurable_pi_apply _

lemma prod_int (hr : Sommable R.row) (s : Bool) {β c : ℝ} (hβ : 0 ≤ β) (hc : 0 ≤ c) (ρ : ℝ) :
    Integrable (fun Z : C × Lien (big n.val r) → S.El => ∏ c', densC (big n.val r) β c ρ R.row s (compo Z c'))
      (Measure.pi fun _ => S.probHaar) := by
  refine Integrable.of_bound (Finset.measurable_prod _ fun c' _ =>
    (densC_meas _ hr β c ρ s).comp (compo_meas c')).aestronglyMeasurable 1 (Filter.Eventually.of_forall fun Z => ?_)
  rw [Real.norm_of_nonneg (Finset.prod_nonneg fun c' _ => densC_nonneg ..)]
  exact Finset.prod_le_one (fun c' _ => densC_nonneg ..) fun c' _ => densC_le _ hβ hc ρ s _

lemma champ_meas (s : Bool) : Measurable fun Z : C × Lien (big n.val r) → S.El => champ Fe s Z := by
  refine measurable_pi_lambda _ fun e => ?_
  have : (fun Z : C × Lien (big n.val r) → S.El => champ Fe s Z e) =
      fun Z => emb Om (spread Fe s Z e) * elt 1 (seam n (holo s t) e) := funext fun Z => elt_eq Om _ _
  rw [this]
  have h1 : Measurable fun Z : C × Lien (big n.val r) → S.El => spread Fe s Z e :=
    (measurable_pi_apply e).comp (spreadE_preserving (n := n) Fe s).measurable
  exact ((emb_cont Om).mul continuous_const).measurable.comp h1

lemma champ_int (hr : Sommable R.row) (s : Bool) {x c : ℝ} (hx : 0 ≤ x) (hc : 0 ≤ c) (ρ : ℝ) :
    Integrable (fun Z : C × Lien (big n.val r) → S.El => densQ x c ρ R n (champ Fe s Z)) (Measure.pi fun _ => S.probHaar) := by
  refine Integrable.of_bound ((densQ_meas hr x c ρ).comp (champ_meas Fe s)).aestronglyMeasurable 1
    (Filter.Eventually.of_forall fun Z => ?_)
  rw [Real.norm_of_nonneg (densQ_nonneg x c ρ _)]; exact densQ_le hx hc ρ _

lemma secteur_eq (hr : Sommable R.row) (hn : 2 ≤ n.val) (s : Bool) {x c : ℝ} (hx : 0 ≤ x) (hc : 0 ≤ c) (ρ : ℝ) :
    ∫ U in Sector n (holo s t), densQ x c ρ R n U ∂prior (groupe Om) n = facteur n *
      ∫ Z : C × Lien (big n.val r) → S.El, densQ x c ρ R n (champ Fe s Z) ∂(Measure.pi fun _ => S.probHaar) := by
  unfold Sector facteur
  rw [sector_mass (holo s t) hn (fun t U => densQ_gauge hr x c ρ t U) (densQ_int hr hx hc ρ),
    over_champ Fe s (densQ_meas hr x c ρ), mul_assoc]

lemma facteur_nonneg : 0 ≤ facteur n := by unfold facteur; positivity

include Fe in
/-- **Below.** -/
theorem secteur_min (hr : Sommable R.row) (hn : 2 ≤ n.val) (s : Bool) {x c ρ : ℝ} (hx : 0 ≤ x) (hc : 0 ≤ c) (hρ : 0 ≤ ρ) :
    facteur n * integrale (x/81) c R.row s (big n.val r) ρ ^ Fintype.card C ≤
      ∫ U in Sector n (holo s t), densQ x c ρ R n U ∂prior (groupe Om) n := by
  rw [secteur_eq Fe hr hn s hx hc ρ, integrale_eq, ← prod_compo]
  exact mul_le_mul_of_nonneg_left (integral_mono (prod_int hr s (by positivity) hc ρ) (champ_int Fe hr s hx hc ρ)
    fun Z => prod_le_densQ Fe hr s Z hρ) facteur_nonneg

include Fe in
/-- **Above.** -/
theorem secteur_max (hr : Sommable R.row) (hn : 2 ≤ n.val) (s : Bool) {x c ρ : ℝ} (hx : 0 ≤ x) (hc : 0 ≤ c) (hρ : 0 ≤ ρ) :
    ∫ U in Sector n (holo s t), densQ x c ρ R n U ∂prior (groupe Om) n ≤
      facteur n * integrale (x/81) c R.row s (big n.val r) (9*ρ) ^ Fintype.card C := by
  rw [secteur_eq Fe hr hn s hx hc ρ, integrale_eq, ← prod_compo]
  exact mul_le_mul_of_nonneg_left (integral_mono (champ_int Fe hr s hx hc ρ) (prod_int hr s (by positivity) hc (9*ρ))
    fun Z => densQ_le_prod Fe hr s Z hρ) facteur_nonneg
end YM.Copies
