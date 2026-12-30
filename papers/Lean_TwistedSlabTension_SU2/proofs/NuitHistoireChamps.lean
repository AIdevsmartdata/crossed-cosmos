import NuitHistoireDepliage
import NuitDisqueTrial

/-!
Rebuild a fine field of the disjoint-sheet sector, in a fixed finite
gauge. Its 81 coordinates are in the order of the four disk readings.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators Topology Classical
set_option maxHeartbeats 2300000
set_option maxRecDepth 8192

variable {n : Side}
abbrev Input (n : Side) := Disk.Wilson.Field (Disk.Wilson.Square n.val) 81
abbrev Fine (n : Side) := Config (groupe Om) n

def restore (n : Side) {L : Fin 4 → ℕ} (h : cube n.val ∘ axesPerm = L) :
    (Lien L → S.El) → (Lien (cube n.val) → S.El) := by
  subst L
  exact fun U => U ∘ (liensPerm (cube n.val) axesPerm).symm

lemma restore_pres (n : Side) {L : Fin 4 → ℕ} [∀ i, NeZero (L i)] (h : cube n.val ∘ axesPerm = L) :
    MeasurePreserving (restore n h) (Measure.pi fun _ => haarP S.El)
      (Measure.pi fun _ => S.probHaar) := by
  subst L
  rw [haar_same]
  exact (measurePreserving_piCongrLeft (α := fun _ => S.El)
    (fun _ => S.probHaar) (liensPerm (cube n.val) axesPerm).symm).symm

lemma restore_dens (n : Side) {L : Fin 4 → ℕ} [∀ i, NeZero (L i)] (h : cube n.val ∘ axesPerm = L)
    (β : ℝ) (b : Bool) (U : Lien L → S.El) :
    dens (wt β) negOne (kap b) (restore n h U) = dens (wt β) negOne (flux b) U := by
  subst L
  have he := dens_perm (wt_poids β).inv negOne_comm negOne_sq (kap_symm b)
    axesPerm (restore n rfl U)
  have heq : restore n rfl U ∘ liensPerm (cube n.val) axesPerm = U := by
    funext l
    exact congrArg U ((liensPerm (cube n.val) axesPerm).symm_apply_apply l)
  rw [heq,show (fun i j => kap b (axesPerm i) (axesPerm j)) = flux b from
    funext fun i => funext (kap_perm b i)] at he
  exact he.symm

def sheetIndex : Om ≃ Fin 81 := Fintype.equivFinOfCardEq card_Om_nat

def wires (n : Side) (U : Input n) : Om × Lien (cube n.val) → S.El :=
  fun p => restore n (cube_sides n.val) (U (sheetIndex p.1)) p.2

lemma wires_pres (n : Side) :
    letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
    MeasurePreserving (wires n) (Disk.Wilson.du (Disk.Wilson.Square n.val) 81)
      (Measure.pi fun _ => S.probHaar) := by
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  have h₁ := measurePreserving_pi _ _ fun (_ : Fin 81) => restore_pres n (cube_sides n.val)
  have h₂ := (measurePreserving_piCongrLeft (α := fun _ => Lien (cube n.val) → S.El)
    (fun _ => Measure.pi fun _ => S.probHaar) sheetIndex).symm
  have h₃ := (mesure_tableau S.probHaar Om (Lien (cube n.val))).symm
  exact h₃.comp (h₂.comp h₁)

def fixed (n : Side) (b : Bool) (U : Input n) : Fine n :=
  fun e => elt (spread b (wires n U) e) (seam n (holo b) e)

lemma fixed_meas (n : Side) (b : Bool) : Measurable (fixed n b) := by
  have hm := (spreadE_preserving (n := n) b).measurable.comp (wires_pres n).measurable
  refine measurable_pi_lambda _ fun e => ?_
  have he : (fun U : Input n => fixed n b U e) =
      fun U => emb Om (spread b (wires n U) e) * elt 1 (seam n (holo b) e) :=
    funext fun U => elt_eq Om _ _
  rw [he]
  exact ((emb_cont Om).mul continuous_const).measurable.comp ((measurable_pi_apply e).comp hm)

def massLinks (n : Side) : NNReal := massK Om ^ Fintype.card (Edge (Site n))

lemma fixed_measure (n : Side) (b : Bool) :
    letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
    (prior (groupe Om) n).restrict (Over Om (seam n (holo b))) =
      massLinks n • (Disk.Wilson.du (Disk.Wilson.Square n.val) 81).map (fixed n b) := by
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  let put := fun (x : Edge (Site n) → Om → S.El) (e : Edge (Site n)) => elt (x e) (seam n (holo b) e)
  have hm : Measurable put := by
    refine measurable_pi_lambda _ fun e => ?_
    have he : (fun x => put x e) = fun x => emb Om (x e) * elt 1 (seam n (holo b) e) :=
      funext fun x => elt_eq Om _ _
    rw [he]
    exact ((emb_cont Om).mul continuous_const).measurable.comp (measurable_pi_apply e)
  have hh := (spreadE_preserving (n := n) b).comp (wires_pres n)
  rw [field_measure, haarE_eq, ← hh.map_eq, Measure.map_smul, Measure.map_map hm hh.measurable]
  rfl

set_option maxHeartbeats 160000 in
lemma fixed_weight (n : Side) (β : ℝ) (b : Bool) (U : Input n) :
    letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
    bare β (fixed n b U) = Disk.Wilson.density (β/81) b U := by
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  change Real.exp (-β * energy (G := groupe Om) fun e =>
    elt (spread b (wires n U) e) (seam n (holo b) e)) = _
  rw [energy_cover (seam_flat _),card_Om_nat]
  push_cast
  refine Eq.trans ?_ ((weight_split b (β/81) (wires n U)).trans ?_)
  · congr 1; ring
  · unfold Disk.Wilson.density
    refine Fintype.prod_equiv sheetIndex _ _ ?_
    intro i
    simp only [wires]
    exact restore_dens n (cube_sides n.val) (β/81) b (U (sheetIndex i))

/-! Each flat finite part is a translate of the seam. This uses the
flat gauge argument of YM.Copies.Orbites, retaining the gauge map. -/
def tags (n : Side) (b : Bool) :=
  (Set.toFinite (Flats Om n fun i => cls Om (holo b i))).toFinset

abbrev Tag (n : Side) (b : Bool) := ↥(tags n b)

lemma card_tags (n : Side) (hn : 2 ≤ n.val) (b : Bool) :
    Fintype.card (Tag n b) = orbits Om n := by
  rw [Fintype.card_coe]
  exact flats_card (holo b) hn

lemma orbit_pos (n : Side) (hn : 2 ≤ n.val) : 0 < orbits Om n := by
  rw [← card_tags n hn false]
  apply Fintype.card_pos_iff.mpr
  exact ⟨⟨_,by simpa only [tags,Set.Finite.mem_toFinset] using seam_flats (holo false) hn⟩⟩

lemma section_exists (n : Side) (hn : 2 ≤ n.val) (b : Bool) (i : Tag n b) :
    ∃ t : Site n → (groupe Om).El,
      gauge t ⁻¹' (Fib Om i.val) = Over Om (seam n (holo b)) := by
  let σ : Links (Per n) (Part Om) := fun e => cls Om (seam n (holo b) e)
  let σ' := i.val
  have hσ := seam_flats (holo b) hn
  have hσ' : σ' ∈ Flats Om n fun i => cls Om (holo b i) := by
    simpa only [tags,Set.Finite.mem_toFinset] using i.property
  obtain ⟨r,hr⟩ := pure_gauge (fun e => σ e * (σ' e)⁻¹)
    (fun p => by
      unfold faceValue; rw [travel_mul, travel_inv]
      have h1 : faceValue σ p = 1 := hσ.1 p
      have h2 := hσ'.1 p
      unfold faceValue at h1 h2
      rw [h1,h2]; simp)
    (fun j => by
      have he : travel σ 0 (List.replicate n.val (posDir j)) = cls Om (holo b j) := hσ.2 j
      rw [travel_mul, travel_inv, he, hσ'.2 j, mul_inv_cancel])
  choose t ht using fun x => QuotientGroup.mk'_surjective (K Om) (r x)
  refine ⟨t,?_⟩
  ext U
  change gauge t U ∈ Fib Om σ' ↔ U ∈ Fib Om σ
  refine forall_congr' fun e => ?_
  obtain ⟨x,j⟩ := e
  have h1 : proj Om (gauge t U (x,j)) = r x * proj Om (U (x,j)) * (r (x + step j))⁻¹ := by
    change proj Om (t x * U (x,j) * (t (x + step j))⁻¹) = _
    rw [map_mul,map_mul,map_inv]
    rw [show proj Om (t x) = r x from ht x, show proj Om (t (x + step j)) = r (x + step j) from ht _]
  rw [h1,← hr x j]
  exact gauge_solve _ _ _ _

def fiberGauge (n : Side) (hn : 2 ≤ n.val) (b : Bool) (i : Tag n b) :=
  (section_exists n hn b i).choose

def rebuild (n : Side) (hn : 2 ≤ n.val) (b : Bool) (i : Tag n b) (U : Input n) : Fine n :=
  gauge (fiberGauge n hn b i) (fixed n b U)

theorem rebuild_meas (n : Side) (hn : 2 ≤ n.val) (b : Bool) (i : Tag n b) :
    Measurable (rebuild n hn b i) :=
  (prior_gauge (G := groupe Om) (fiberGauge n hn b i)).measurable.comp (fixed_meas n b)

theorem rebuild_weight (n : Side) (hn : 2 ≤ n.val) (β : ℝ) (b : Bool) (i : Tag n b) (U : Input n) :
    letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
    bare β (rebuild n hn b i U) = Disk.Wilson.density (β/81) b U := by
  rw [rebuild,bare_gauge]
  exact fixed_weight n β b U

theorem rebuild_measure (n : Side) (hn : 2 ≤ n.val) (b : Bool) (i : Tag n b) :
    letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
    (prior (groupe Om) n).restrict (Fib Om i.val) =
      massLinks n • (Disk.Wilson.du (Disk.Wilson.Square n.val) 81).map (rebuild n hn b i) := by
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  let t := fiberGauge n hn b i
  have hm := prior_gauge (G := groupe Om) t
  have hh : gauge t ⁻¹' (Fib Om i.val) = Over Om (seam n (holo b)) :=
    (section_exists n hn b i).choose_spec
  have hsub : (prior (groupe Om) n).restrict (Fib Om i.val) =
      ((prior (groupe Om) n).restrict (Over Om (seam n (holo b)))).map (gauge t) := by
    ext E he
    rw [Measure.restrict_apply he,Measure.map_apply hm.measurable he,
      Measure.restrict_apply (hm.measurable he),← hh,← preimage_inter,
      ← Measure.map_apply hm.measurable (he.inter (fib_meas _ _)),hm.map_eq]
  rw [hsub,fixed_measure,Measure.map_smul,Measure.map_map hm.measurable (fixed_meas n b)]
  rfl

#print axioms rebuild_measure
#print axioms rebuild_weight
end YM.Copies.Carre
