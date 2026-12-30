import NuitHistoireDepliage
import YM.Copies.Pont

/-!
Specialization of Etalement, Integrales and Pont to the 81 disjoint
components delivered by the square with no long translations.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators Topology
set_option maxHeartbeats 1500000
variable {n : Side}
/-- The field of the copies theory with SU(2) variables `Z` on the components of the covering. -/
def champ (s : Bool) (Z : Om × Lien (cube n.val) → S.El) : Config (groupe Om) n :=
  fun e => elt (spread s Z e) (seam n (holo s) e)

/-- One component. -/
def compo (Z : Om × Lien (cube n.val) → S.El) (c : Om) : Lien (cube n.val) → S.El := fun l => Z (c,l)

/-- **The lift to `ℤ⁴` of a field of a sector.** -/
theorem lift_form (s : Bool) (Z : Om × Lien (cube n.val) → S.El) (y : Site n) :
    ∃ (g : Cover → (groupe Om).El) (w : Links ℤ (Om → S.El)),
      Lattice.gauge g (expandAt y (champ s Z)) = (fun e => emb Om (w e)) ∧
      ∀ k : Om, ∃ t' : Cover → S.El, (fun e => w e k) = Lattice.gauge t'
        (translate (rep4 (idx (y,k)).2) (relief s (cube n.val) (compo Z (idx (y,k)).1))) := by
  obtain ⟨κ,hκ0,hκ⟩ := primitive (seam_flat (n := n) (holo s)) y
  refine ⟨fun z => elt 1 (κ z), fun e k => el (sg (κ e.1) (seam n (holo s) (wrap n e.1 + y, e.2))) *
    spread s Z (wrap n e.1 + y, e.2) (k - (κ e.1).1), ?_, fun k => ?_⟩
  · funext ⟨z,i⟩
    change elt 1 (κ z) * elt (spread s Z (wrap n z + y, i)) (seam n (holo s) (wrap n z + y, i)) *
      (elt 1 (κ (z + step i)))⁻¹ = _
    rw [hκ]; exact elt_transport _ _ _
  · have hw (z : Cover) (j : Axis) : wrap n (z + step j) + y = wrap n z + y + step j := by rw [map_add, wrap_step]; abel
    have hk (z : Cover) (j : Axis) : k - (κ (z + step j)).1 = k - (κ z).1 - (seam n (holo s) (wrap n z + y, j)).1 := by
      rw [hκ, Prod.fst_add]; abel
    have hstep (z : Cover) (j : Axis) : idx (wrap n (z + step j) + y, k - (κ (z + step j)).1) =
        ((idx (wrap n z + y, k - (κ z).1)).1, (idx (wrap n z + y, k - (κ z).1)).2 + Pi.single j 1) := by
      rw [hw, hk]; exact idx_step s (wrap n z + y) j (k - (κ z).1)
    have hpl (z : Cover) : idx (wrap n z + y, k - (κ z).1) =
        ((idx (y,k)).1, (idx (y,k)).2 + modulo (cube n.val) z) := by
      have h1 := const_of_steps (fun z => ((idx (wrap n z + y, k - (κ z).1)).1,
          (idx (wrap n z + y, k - (κ z).1)).2 - modulo (cube n.val) z)) (fun z j => by
        rw [hstep, modulo_add, modulo_step]
        refine Prod.ext rfl ?_
        change _ + _ - (_ + _) = _ - _
        abel) z
      have m0 : modulo (cube n.val) 0 = 0 := by funext i; exact Int.cast_zero
      rw [map_zero, zero_add, hκ0, m0, sub_zero] at h1
      have h2 : k - (0 : Fin3 Om).1 = k := sub_zero k
      rw [h2] at h1
      have h4 : (idx (wrap n z + y, k - (κ z).1)).1 = (idx (y,k)).1 := (Prod.mk.inj h1).1
      refine Prod.ext h4 ?_
      have h3 : (idx (wrap n z + y, k - (κ z).1)).2 - modulo (cube n.val) z = (idx (y,k)).2 := (Prod.mk.inj h1).2
      change _ = (idx (y,k)).2 + modulo (cube n.val) z
      rw [← h3]; abel
    -- the two sign fields
    let L := cube n.val
    let c := (idx (y,k)).1
    let Y := (idx (y,k)).2
    have hL (i : Fin 4) : 0 < L i := Nat.pos_of_ne_zero (NeZero.ne _)
    let a : Cover → Axis → ℤ := fun z i => sg (κ z) (seam n (holo s) (wrap n z + y, i)) * eta s (wrap n z + y) i (k - (κ z).1)
    let a' : Cover → Axis → ℤ := fun z i => signeZ s L (z + rep4 Y) i
    let V : CoverConfig S := fun e => Z (c, (Y + modulo L e.1, e.2))
    have ha (z : Cover) (i : Axis) : a z i = 1 ∨ a z i = -1 := signe_deux (sg_or _ _) (eta_or ..)
    have ha' (z : Cover) (i : Axis) : a' z i = 1 ∨ a' z i = -1 := signeZ_or ..
    have hfa (z : Cover) (i j : Axis) (hij : i < j) : a z i * a (z + step i) j * a (z + step j) i * a z j =
        a' z i * a' (z + step i) j * a' (z + step j) i * a' z j := by
      have e1 := eta_face s (wrap n z + y) i j hij (k - (κ z).1)
      have e2 := signeZ_face s L hL (z + rep4 Y) i j hij
      have e3 := sg_transport (κ z) (seam n (holo s) (wrap n z + y, i)) (seam n (holo s) (wrap n z + y + step i, j))
        (seam n (holo s) (wrap n z + y + step j, i)) (seam n (holo s) (wrap n z + y, j))
        (seam_flat (n := n) (holo s) (wrap n z + y, ⟨(i,j),hij⟩))
      have h2 : a' z i * a' (z + step i) j * a' (z + step j) i * a' z j =
          if kap s i j = true ∧ (L i : ℤ) ∣ (z + rep4 Y) i ∧ (L j : ℤ) ∣ (z + rep4 Y) j then -1 else 1 := by
        rw [← e2]
        change signeZ s L (z + rep4 Y) i * signeZ s L (z + step i + rep4 Y) j * signeZ s L (z + step j + rep4 Y) i * signeZ s L (z + rep4 Y) j = _
        rw [show z + step i + rep4 Y = z + rep4 Y + step i by abel, show z + step j + rep4 Y = z + rep4 Y + step j by abel]
      have hm (i : Fin 4) : (L i : ℤ) ∣ (z + rep4 Y) i ↔ (Y + modulo L z) i = 0 := by
        rw [← modulo_zero, modulo_add, modulo_rep, add_comm]
      rw [h2]
      simp only [hm]
      rw [hpl z] at e1
      rw [← e1]
      change sg (κ z) (seam n (holo s) (wrap n z + y, i)) * eta s (wrap n z + y) i (k - (κ z).1) *
        (sg (κ (z + step i)) (seam n (holo s) (wrap n (z + step i) + y, j)) * eta s (wrap n (z + step i) + y) j (k - (κ (z + step i)).1)) *
        (sg (κ (z + step j)) (seam n (holo s) (wrap n (z + step j) + y, i)) * eta s (wrap n (z + step j) + y) i (k - (κ (z + step j)).1)) *
        (sg (κ z) (seam n (holo s) (wrap n z + y, j)) * eta s (wrap n z + y) j (k - (κ z).1)) = _
      rw [hk, hk, hw, hw, hκ, hκ]
      change _ = (sg (seam n (holo s) (wrap n z + y, i)) (seam n (holo s) (wrap n z + y + step i, j)) *
        sg (seam n (holo s) (wrap n z + y, j)) (seam n (holo s) (wrap n z + y + step j, i))) * _
      rw [← e3]; ring
    obtain ⟨t',ht⟩ := champs_jauge ha' ha (fun z i j hij => (hfa z i j hij).symm) V
    refine ⟨t', ?_⟩
    have g1 : (fun e : Cover × Axis => el (sg (κ e.1) (seam n (holo s) (wrap n e.1 + y, e.2))) *
        spread s Z (wrap n e.1 + y, e.2) (k - (κ e.1).1)) = fun e => el (a e.1 e.2) * V e := by
      funext ⟨z,i⟩
      change el (sg (κ z) _) * (el (eta s (wrap n z + y) i (k - (κ z).1)) * Z (linkE ((wrap n z + y, i), k - (κ z).1))) = _
      rw [linkE_apply, hpl, ← mul_assoc, el_mul (sg_or _ _) (eta_or ..)]
    have g2 : translate (rep4 Y) (relief s L (compo Z c)) = fun e => el (a' e.1 e.2) * V e := by
      funext ⟨z,i⟩
      change el (signeZ s L (z + rep4 Y) i) * Z (c, (modulo L (z + rep4 Y), i)) = el (signeZ s L (z + rep4 Y) i) * Z (c, (Y + modulo L z, i))
      rw [modulo_add, modulo_rep, add_comm (modulo L z) Y]
    change (fun e : Cover × Axis => el (sg (κ e.1) (seam n (holo s) (wrap n e.1 + y, e.2))) *
        spread s Z (wrap n e.1 + y, e.2) (k - (κ e.1).1)) = Lattice.gauge t' (translate (rep4 Y) (relief s L (compo Z c)))
    rw [g1, g2, ht]

/-- **A row of the density on a field of a sector.** -/
theorem ligne_champ {row : PlaqAxes → ℕ → (ℝ × Slot)} (hr : Sommable row) (s : Bool) (Z : Om × Lien (cube n.val) → S.El)
    (σ : Signed) (y : Site n) (q : PlaqAxes) :
    ‖ligneG row σ (expandAt y (champ s Z)) q‖^2 =
      (81:ℝ)⁻¹ * ∑ k : Om, ‖ligne row σ (relief s (cube n.val) (compo Z (idx (y,k)).1)) (rep4 (idx (y,k)).2) q‖^2 := by
  obtain ⟨g,w,h1,h2⟩ := lift_form s Z y
  rw [← ligneG_norm hr σ g, h1, ligneG_emb hr σ w q, card_Om]
  congr 1
  refine Finset.sum_congr rfl fun k _ => ?_
  obtain ⟨t',ht⟩ := h2 k
  rw [ht, ligneG_norm hr σ t']; rfl

/-- **The price of a plaquette of a field of a sector.** -/
theorem price_champ (s : Bool) (Z : Om × Lien (cube n.val) → S.El) (y : Site n) (q : PlaqAxes) :
    (groupe Om).price (faceValue (champ s Z) (y,q)) = (81:ℝ)⁻¹ * ∑ k : Om,
      S.price (coin s (idx (y,k)).2 q.val.1 q.val.2 * plaq (compo Z (idx (y,k)).1) (idx (y,k)).2 q.val.1 q.val.2) := by
  obtain ⟨⟨i,j⟩,hij⟩ := q
  have h1 : (groupe Om).price (faceValue (champ s Z) (y,⟨(i,j),hij⟩)) = (Fintype.card Om : ℝ)⁻¹ *
      ∑ k, priceZ (twist (seam n (holo s)) (y,⟨(i,j),hij⟩)) (coverPlaq (seam n (holo s)) (spread s Z) (y,⟨(i,j),hij⟩) k) := by
    unfold faceValue
    rw [face_eq]
    exact price_lift _ _ _ _ _ _ _ _ (seam_flat (n := n) (holo s) (y,⟨(i,j),hij⟩))
  rw [h1, card_Om]
  congr 1
  exact Finset.sum_congr rfl fun k _ => cover_plaq s Z y i j hij k

/-- Sites of the small torus with a copy, and sites of the components. -/
lemma somme_composantes (f : Om → PlanLean2.Site (cube n.val) → ℝ) :
    ∑ y : Site n, ∑ k : Om, f (idx (y,k)).1 (idx (y,k)).2 = ∑ c, ∑ Y, f c Y := by
  rw [← Fintype.sum_prod_type (fun p : Site n × Om => f (idx p).1 (idx p).2),
    ← Fintype.sum_prod_type (fun p : Om × PlanLean2.Site (cube n.val) => f p.1 p.2)]
  exact (Equiv.ofBijective (idx (n := n) ) (idx_bij)).sum_comp (fun p => f p.1 p.2)

/-- **The quadratic part is the mean of the forms of the components.** -/
theorem quad_champ (c : ℝ) {R : PathData (groupe Om)} (hr : Sommable R.row) (s : Bool) (Z : Om × Lien (cube n.val) → S.El) :
    quad c R (champ s Z) = (81:ℝ)⁻¹ * ∑ c', forme c R.row s (cube n.val) (compo Z c') := by
  let A : Om → PlanLean2.Site (cube n.val) → PlaqAxes → ℝ := fun c' Y q =>
    S.price (coin s Y q.val.1 q.val.2 * plaq (compo Z c') Y q.val.1 q.val.2)
  let B : Signed → Om → PlanLean2.Site (cube n.val) → PlaqAxes → ℝ := fun σ c' Y q =>
    ‖ligne R.row σ (relief s (cube n.val) (compo Z c')) (rep4 Y) q‖^2
  have h1 : energy (champ s Z) = (81:ℝ)⁻¹ * ∑ c', ∑ Y, ∑ q, A c' Y q := by
    unfold energy
    rw [Fintype.sum_prod_type, ← somme_composantes fun c' Y => ∑ q, A c' Y q, Finset.mul_sum]
    refine Finset.sum_congr rfl fun y _ => ?_
    rw [Finset.sum_comm, Finset.mul_sum]
    exact Finset.sum_congr rfl fun q _ => price_champ s Z y q
  have h2 (σ : Signed) : ∑ p : Face (Per n), ‖R.ell (pull σ 0 (champ s Z)) p‖^2 = (81:ℝ)⁻¹ * ∑ c', ∑ Y, ∑ q, B σ c' Y q := by
    rw [Fintype.sum_prod_type, ← somme_composantes fun c' Y => ∑ q, B σ c' Y q, Finset.mul_sum]
    rw [← Equiv.sum_comp (tourne n σ) fun y => (81:ℝ)⁻¹ * ∑ k : Om, ∑ q, B σ (idx (y,k)).1 (idx (y,k)).2 q]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [Finset.sum_comm, Finset.mul_sum]
    refine Finset.sum_congr rfl fun q _ => ?_
    rw [ell_ligne]; exact ligne_champ hr s Z σ (affine σ 0 x) q
  unfold quad
  rw [h1, Finset.sum_congr rfl fun σ _ => h2 σ]
  have h4 : ∑ c', forme c R.row s (cube n.val) (compo Z c') =
      c * ∑ c', ∑ Y, ∑ q, A c' Y q + (1/768) * ∑ σ, ∑ c', ∑ Y, ∑ q, B σ c' Y q := by
    have h5 : ∑ σ, ∑ c', ∑ Y, ∑ q, B σ c' Y q = ∑ c', ∑ Y, ∑ q, ∑ σ, B σ c' Y q := by
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun c' _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun Y _ => ?_
      exact Finset.sum_comm
    rw [h5]
    simp only [Finset.mul_sum, ← Finset.sum_add_distrib]
    unfold forme
    refine Finset.sum_congr rfl fun c' _ => Finset.sum_congr rfl fun Y _ => Finset.sum_congr rfl fun q _ => ?_
    rw [Finset.mul_sum]
  rw [h4, ← Finset.mul_sum]; ring

section Bounds
variable {R : PathData (groupe Om)}
lemma chord_champ (s : Bool) (Z : Om × Lien (cube n.val) → S.El) (y : Site n) (q : PlaqAxes) :
    (groupe Om).chord (faceValue (champ s Z) (y,q))^2 = (81:ℝ)⁻¹ * ∑ k : Om,
      S.chord (coin s (idx (y,k)).2 q.val.1 q.val.2 * plaq (compo Z (idx (y,k)).1) (idx (y,k)).2 q.val.1 q.val.2)^2 := by
  rw [Gauge.chord_price, price_champ]
  simp only [Gauge.chord_price, ← Finset.mul_sum]; ring

lemma sain_of_calme (s : Bool) (Z : Om × Lien (cube n.val) → S.El) {ρ : ℝ} (hρ : 0 ≤ ρ)
    (h : champ s Z ∈ Calme n ρ) (c : Om) : compo Z c ∈ Sain s (cube n.val) (9*ρ) := by
  intro Y q
  obtain ⟨⟨y,k⟩,hy⟩ := (idx_bij (n := n)).surjective (c,Y)
  refine (sq_le_sq₀ (S.chord_nonneg _) (by positivity)).mp ?_
  have h1 := pow_le_pow_left₀ ((groupe Om).chord_nonneg _) (h (y,q)) 2
  rw [chord_champ] at h1
  have h2 := Finset.single_le_sum (f := fun k : Om => S.chord (coin s (idx (y,k)).2 q.val.1 q.val.2 *
      plaq (compo Z (idx (y,k)).1) (idx (y,k)).2 q.val.1 q.val.2)^2) (fun k _ => sq_nonneg _) (Finset.mem_univ k)
  rw [hy] at h2
  nlinarith

/-- The product of the densities of the components, above. -/
lemma densQ_le_prod (hr : Sommable R.row) (s : Bool) (Z : Om × Lien (cube n.val) → S.El) {x c ρ : ℝ} (hρ : 0 ≤ ρ) :
    densQ x c ρ R n (champ s Z) ≤ ∏ c', densC (cube n.val) (x/81) c (9*ρ) R.row s (compo Z c') := by
  by_cases h : champ s Z ∈ Calme n ρ
  · have h1 := sain_of_calme s Z hρ h
    unfold densQ densC
    rw [indicator_of_mem h, Finset.prod_congr rfl fun c' _ => indicator_of_mem (h1 c') _, ← Real.exp_sum, quad_champ c hr s Z,
      ← Finset.mul_sum]
    apply le_of_eq; congr 1; ring
  · unfold densQ
    rw [indicator_of_notMem h]
    exact Finset.prod_nonneg fun c' _ => densC_nonneg ..

/-- The integral over the fields above the seam field, in the variables of the components. -/
lemma over_champ (s : Bool) {F : Config (groupe Om) n → ℝ} (hF : Measurable F) :
    ∫ U in Over Om (seam n (holo s)), F U ∂prior (groupe Om) n =
      (massK Om : ℝ) ^ Fintype.card (Edge (Site n)) *
        ∫ Z : Om × Lien (cube n.val) → S.El, F (champ s Z) ∂(Measure.pi fun _ => S.probHaar) := by
  rw [field_measure, haarE_eq]
  have hm : Measurable fun (x : Edge (Site n) → Om → S.El) (e : Edge (Site n)) => elt (x e) (seam n (holo s) e) := by
    refine measurable_pi_lambda _ fun e => ?_
    have : (fun x : Edge (Site n) → Om → S.El => elt (x e) (seam n (holo s) e)) = fun x => emb Om (x e) * elt 1 (seam n (holo s) e) :=
      funext fun x => elt_eq Om (x e) (seam n (holo s) e)
    rw [this]
    exact ((emb_cont Om).mul continuous_const).measurable.comp (measurable_pi_apply e)
  rw [integral_map hm.aemeasurable hF.aestronglyMeasurable, integral_smul_nnreal_measure]
  have hsp := spreadE_preserving (n := n) s
  have h5 : ∫ x : Edge (Site n) → Om → S.El, F (fun e => elt (x e) (seam n (holo s) e)) ∂(Measure.pi fun _ : Edge (Site n) => haarΩ Om) =
      ∫ Z : Om × Lien (cube n.val) → S.El, F (champ s Z) ∂(Measure.pi fun _ => S.probHaar) := by
    rw [← hsp.map_eq]
    exact integral_map hsp.measurable.aemeasurable (hF.comp hm).aestronglyMeasurable
  rw [h5, NNReal.smul_def, smul_eq_mul]
  push_cast; rfl

/-- The integral of a product over the components. -/
lemma prod_compo {f : (Lien (cube n.val) → S.El) → ℝ} :
    ∫ Z : Om × Lien (cube n.val) → S.El, ∏ c, f (compo Z c) ∂(Measure.pi fun _ => S.probHaar) =
      (∫ U, f U ∂(Measure.pi fun _ : Lien (cube n.val) => S.probHaar)) ^ Fintype.card Om := by
  have h3 := mesure_tableau S.probHaar Om (Lien (cube n.val))
  have h4 : ∫ Z : Om × Lien (cube n.val) → S.El, ∏ c, f (compo Z c) ∂(Measure.pi fun _ => S.probHaar) =
      ∫ X : Om → Lien (cube n.val) → S.El, ∏ c, f (X c) ∂(Measure.pi fun _ => Measure.pi fun _ => S.probHaar) :=
    h3.integral_comp' (g := fun X : Om → Lien (cube n.val) → S.El => ∏ c, f (X c))
  rw [h4, integral_fintype_prod_eq_prod (fun _ (X : Lien (cube n.val) → S.El) => f X), Finset.prod_const, Finset.card_univ]


lemma compo_meas (c : Om) : Measurable fun Z : Om × Lien (cube n.val) → S.El => compo Z c :=
  measurable_pi_lambda _ fun _ => measurable_pi_apply _

lemma prod_int (hr : Sommable R.row) (s : Bool) {β c : ℝ} (hβ : 0 ≤ β) (hc : 0 ≤ c) (ρ : ℝ) :
    Integrable (fun Z : Om × Lien (cube n.val) → S.El => ∏ c', densC (cube n.val) β c ρ R.row s (compo Z c'))
      (Measure.pi fun _ => S.probHaar) := by
  refine Integrable.of_bound (Finset.measurable_prod _ fun c' _ =>
    (densC_meas _ hr β c ρ s).comp (compo_meas c')).aestronglyMeasurable 1 (Filter.Eventually.of_forall fun Z => ?_)
  rw [Real.norm_of_nonneg (Finset.prod_nonneg fun c' _ => densC_nonneg ..)]
  exact Finset.prod_le_one (fun c' _ => densC_nonneg ..) fun c' _ => densC_le _ hβ hc ρ s _

lemma champ_meas (s : Bool) : Measurable fun Z : Om × Lien (cube n.val) → S.El => champ s Z := by
  refine measurable_pi_lambda _ fun e => ?_
  have : (fun Z : Om × Lien (cube n.val) → S.El => champ s Z e) =
      fun Z => emb Om (spread s Z e) * elt 1 (seam n (holo s) e) := funext fun Z => elt_eq Om _ _
  rw [this]
  have h1 : Measurable fun Z : Om × Lien (cube n.val) → S.El => spread s Z e :=
    (measurable_pi_apply e).comp (spreadE_preserving (n := n) s).measurable
  exact ((emb_cont Om).mul continuous_const).measurable.comp h1

lemma champ_int (hr : Sommable R.row) (s : Bool) {x c : ℝ} (hx : 0 ≤ x) (hc : 0 ≤ c) (ρ : ℝ) :
    Integrable (fun Z : Om × Lien (cube n.val) → S.El => densQ x c ρ R n (champ s Z)) (Measure.pi fun _ => S.probHaar) := by
  refine Integrable.of_bound ((densQ_meas hr x c ρ).comp (champ_meas s)).aestronglyMeasurable 1
    (Filter.Eventually.of_forall fun Z => ?_)
  rw [Real.norm_of_nonneg (densQ_nonneg x c ρ _)]; exact densQ_le hx hc ρ _

lemma secteur_eq (hr : Sommable R.row) (hn : 2 ≤ n.val) (s : Bool) {x c : ℝ} (hx : 0 ≤ x) (hc : 0 ≤ c) (ρ : ℝ) :
    ∫ U in Sector n (holo s), densQ x c ρ R n U ∂prior (groupe Om) n = facteur n *
      ∫ Z : Om × Lien (cube n.val) → S.El, densQ x c ρ R n (champ s Z) ∂(Measure.pi fun _ => S.probHaar) := by
  unfold Sector facteur
  rw [sector_mass (holo s) hn (fun t U => densQ_gauge hr x c ρ t U) (densQ_int hr hx hc ρ),
    over_champ s (densQ_meas hr x c ρ), mul_assoc]


/-- **Above.** -/
theorem secteur_max (hr : Sommable R.row) (hn : 2 ≤ n.val) (s : Bool) {x c ρ : ℝ} (hx : 0 ≤ x) (hc : 0 ≤ c) (hρ : 0 ≤ ρ) :
    ∫ U in Sector n (holo s), densQ x c ρ R n U ∂prior (groupe Om) n ≤
      facteur n * integrale (x/81) c R.row s (cube n.val) (9*ρ) ^ Fintype.card Om := by
  rw [secteur_eq hr hn s hx hc ρ, integrale_eq, ← prod_compo]
  exact mul_le_mul_of_nonneg_left (integral_mono (champ_int hr s hx hc ρ) (prod_int hr s (by positivity) hc (9*ρ))
    fun Z => densQ_le_prod hr s Z hρ) facteur_nonneg

end Bounds

section Density
variable {R : Rep (groupe Om) n} {σ C Λ δ w : ℝ}
/-- The mass of a sector above. -/
theorem masse_max (h : R.Lawful σ C Λ δ w) (hw : w ≤ 1) (hb : 0 ≤ R.beta) (hn : 2 ≤ n.val) (s : Bool) :
    massOf R (holo s) ≤ Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ) *
      (facteur n * integrale (R.beta/81) R.clip.direct R.path.row s (cube n.val) (9*R.p.threshold) ^ Fintype.card Om) +
      Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ - R.beta * (R.clip.linear * R.p.threshold^2)) := by
  have hr := Sommable.of_bounds h.paths
  have hc := R.clip.quadratic_pos.le
  have h1 := secteur_max (R := R.path) hr hn s hb hc R.p.threshold_pos.le
  have h2 := densQ_int (n := n) (R := R.path) hr hb hc R.p.threshold
  let E := Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ - R.beta * (R.clip.linear * R.p.threshold^2))
  have hE : 0 ≤ E := (Real.exp_pos _).le
  have h3 : ∫ U in Sector n (holo s), E ∂prior (groupe Om) n ≤ E := by
    rw [setIntegral_const, smul_eq_mul]
    exact mul_le_of_le_one_left hE measureReal_le_one
  unfold massOf
  let D := Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ)
  have i1 : Integrable (fun U => D * densQ R.beta R.clip.direct R.p.threshold R.path n U) ((prior (groupe Om) n).restrict (Sector n (holo s))) :=
    (h2.const_mul D).integrableOn
  have i2 : Integrable (fun _ : Config (groupe Om) n => E) ((prior (groupe Om) n).restrict (Sector n (holo s))) := integrable_const _
  have h4 : ∫ U in Sector n (holo s), R.eval U ∂prior (groupe Om) n ≤
      ∫ U in Sector n (holo s), (D * densQ R.beta R.clip.direct R.p.threshold R.path n U + E) ∂prior (groupe Om) n :=
    integral_mono (dens_integrable h).integrableOn (i1.add i2) fun U => dens_max h hw hb U
  rw [integral_add i1 i2, integral_const_mul] at h4
  exact h4.trans (add_le_add (mul_le_mul_of_nonneg_left h1 (Real.exp_pos _).le) h3)

end Density
#print axioms masse_max
end YM.Copies.Carre
