import Mathlib
/-!
Twisted periodic torus in any dimension. Adapted from the project's three- and four-dimensional files for this version of Mathlib. The definitions from Appendix A1 retain their namespace `PlanLean2`. The theorem `symetrie_des_axes` proves (S). Slicing along axis 0 prepares the proof of (T). Neither step uses spectral positivity.
-/
open MeasureTheory
open scoped BigOperators
noncomputable section
namespace PlanLean2

abbrev Site {d : ℕ} (L : Fin d → ℕ) := (i : Fin d) → ZMod (L i)
abbrev Lien {d : ℕ} (L : Fin d → ℕ) := Site L × Fin d

section Jauge
variable (G : Type) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
/-- Haar measure of total mass one. -/
def haarP : Measure G := Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts G)
variable {G} {d : ℕ} {L : Fin d → ℕ}

def plaq (U : Lien L → G) (x : Site L) (i j : Fin d) : G := U (x, i) * U (x + Pi.single i 1, j) * (U (x + Pi.single j 1, i))⁻¹ * (U (x, j))⁻¹
/-- In the twisted density, `ζ` multiplies the plaquettes in plane `(i,j)` based at `x i = x j = 0` when `κ i j = true`. -/
def dens [∀ i, NeZero (L i)] (w : G → ℝ) (ζ : G) (κ : Fin d → Fin d → Bool) (U : Lien L → G) : ℝ :=
  ∏ x : Site L, ∏ i : Fin d, ∏ j : Fin d, if i < j then w ((if κ i j = true ∧ x i = 0 ∧ x j = 0 then ζ else 1) * plaq U x i j) else 1
def Zt (w : G → ℝ) (ζ : G) (κ : Fin d → Fin d → Bool) (L : Fin d → ℕ) [∀ i, NeZero (L i)] : ℝ := ∫ U : Lien L → G, dens w ζ κ U ∂(Measure.pi fun _ => haarP G)

/-- Plaquette weight. For SU(N) the Wilson weight is `w g = exp (-β (1 - Re tr g / N))`. -/
structure Poids (w : G → ℝ) : Prop where
  cont : Continuous w
  pos : ∀ g, 0 < w g
  centrale : ∀ g h, w (h * g * h⁻¹) = w g
  inv : ∀ g, w g⁻¹ = w g
def sgn (h x : Bool) : ℝ := if h && x then -1 else 1

variable (G) in
/-- (S) Permute the axes, side lengths and twists together. -/
def SymetrieDesAxes : Prop :=
  ∀ (w : G → ℝ) (ζ : G), Poids w → (∀ g, ζ * g = g * ζ) → ζ * ζ = 1 → ∀ (d : ℕ) (σ : Equiv.Perm (Fin d)) (κ : Fin d → Fin d → Bool), (∀ i j, κ i j = κ j i) →
    ∀ (L : Fin d → ℕ) [∀ i, NeZero (L i)] [∀ i, NeZero ((L ∘ σ) i)], Zt w ζ (fun i j => κ (σ i) (σ j)) (L ∘ σ) = Zt w ζ κ L

variable (G) in
/-- (T) Axis 0 is time. Even time periods allow `t ≥ 0` without assuming positivity of the transfer operator. The choice `ζ = 1` gives the untwisted case. -/
def Transfert : Prop :=
  ∀ (w : G → ℝ) (ζ : G), Poids w → (∀ g, ζ * g = g * ζ) → ζ * ζ = 1 → ∀ (d : ℕ) (M : Fin d → ℕ) [∀ i, NeZero (M i)] (m : Fin d → Fin d → Bool),
    ∃ (J : Type) (t : J → ℝ) (p : J → Fin d → Bool), (∀ j, 0 ≤ t j) ∧ Summable (fun j => t j ^ 2) ∧
      ∀ (a : ℕ), Even a → 0 < a → ∀ (s : Fin d → Bool) (κ : Fin (d + 1) → Fin (d + 1) → Bool), (∀ j, κ 0 j.succ = s j) → (∀ i j, κ i.succ j.succ = m i j) →
        ∀ [∀ i, NeZero ((Fin.cons a M : Fin (d + 1) → ℕ) i)], Zt w ζ κ (Fin.cons a M : Fin (d + 1) → ℕ) = ∑' j, (∏ i, sgn (p j i) (s i)) * t j ^ a
end Jauge

variable {d : ℕ} {L : Fin d → ℕ} {G : Type}

section Axes
/-- Read the new coordinates in the order given by `σ`. -/
def sitesPerm (L : Fin d → ℕ) (σ : Equiv.Perm (Fin d)) : Site (L ∘ σ) ≃ Site L :=
  Equiv.piCongrLeft (fun i => ZMod (L i)) σ

def liensPerm (L : Fin d → ℕ) (σ : Equiv.Perm (Fin d)) : Lien (L ∘ σ) ≃ Lien L :=
  (sitesPerm L σ).prodCongr σ

theorem coord_perm (σ : Equiv.Perm (Fin d)) (x : Site (L ∘ σ)) (i : Fin d) :
    sitesPerm L σ x (σ i) = x i :=
  congrFun ((sitesPerm L σ).symm_apply_apply x) i

theorem pas_perm (σ : Equiv.Perm (Fin d)) (x : Site (L ∘ σ)) (i : Fin d) :
    sitesPerm L σ (x + Pi.single i 1) = sitesPerm L σ x + Pi.single (σ i) 1 := by
  funext k
  obtain ⟨j, rfl⟩ := σ.surjective k
  rw [coord_perm, Pi.add_apply, Pi.add_apply, coord_perm]
  by_cases h : j = i
  · subst j
    rw [Pi.single_eq_same, Pi.single_eq_same]; rfl
  · rw [Pi.single_eq_of_ne h, Pi.single_eq_of_ne (σ.injective.ne h)]; rfl

/-- Group both orientations of each pair of axes. -/
theorem regrouper (f : Fin d → Fin d → ℝ) (hf : ∀ i, f i i = 1) :
    ∏ i, ∏ j, f i j = ∏ i, ∏ j, if i < j then f i j * f j i else 1 := by
  let a := fun i j => if i < j then f i j else (1 : ℝ)
  let b := fun i j => if i < j then f j i else (1 : ℝ)
  have h : ∀ i j, f i j = a i j * b j i := by
    intro i j
    rcases lt_trichotomy i j with hij | rfl | hji
    · simp [a, b, hij, lt_asymm hij]
    · simp [a, b, hf]
    · simp [a, b, hji, lt_asymm hji]
  calc
    _ = ∏ i, ∏ j, a i j * b j i := by
      exact Finset.prod_congr rfl fun i _ => Finset.prod_congr rfl fun j _ => h i j
    _ = (∏ i, ∏ j, a i j) * (∏ i, ∏ j, b j i) := by simp_rw [Finset.prod_mul_distrib]
    _ = (∏ i, ∏ j, a i j) * (∏ j, ∏ i, b j i) := by rw [Finset.prod_comm (f := fun i j => b j i)]
    _ = _ := by
      rw [← Finset.prod_mul_distrib]
      refine Finset.prod_congr rfl fun i _ => ?_
      rw [← Finset.prod_mul_distrib]
      refine Finset.prod_congr rfl fun j _ => ?_
      by_cases h' : i < j <;> simp [h', a, b]

/-- For a symmetric factor, the product is independent of the orientation chosen in each plane. -/
theorem produit_plans (σ : Equiv.Perm (Fin d)) (f : Fin d → Fin d → ℝ)
    (hf : ∀ i j, f i j = f j i) :
    (∏ i, ∏ j, if i < j then f (σ i) (σ j) else 1) =
      ∏ i, ∏ j, if i < j then f i j else 1 := by
  let g := fun i j => if i < j then f i j else 1
  calc
    _ = ∏ i, ∏ j, if i < j then g (σ i) (σ j) * g (σ j) (σ i) else 1 := by
      refine Finset.prod_congr rfl fun i _ => Finset.prod_congr rfl fun j _ => ?_
      by_cases hij : i < j
      · rcases lt_or_gt_of_ne (σ.injective.ne hij.ne) with h | h
        · simp [g, h, lt_asymm h]
        · simp [g, h, lt_asymm h, hf (σ j) (σ i)]
      · simp [hij]
    _ = ∏ i, ∏ j, g (σ i) (σ j) :=
      (regrouper (fun i j => g (σ i) (σ j)) (fun _ => by simp [g])).symm
    _ = _ := Fintype.prod_equiv σ _ _ fun i => Fintype.prod_equiv σ _ _ fun _ => rfl

variable [Group G]

theorem plaq_perm (σ : Equiv.Perm (Fin d)) (U : Lien L → G)
    (x : Site (L ∘ σ)) (i j : Fin d) :
    plaq (U ∘ liensPerm L σ) x i j = plaq U (sitesPerm L σ x) (σ i) (σ j) := by
  unfold plaq
  rw [← pas_perm σ x i, ← pas_perm σ x j]; rfl

theorem plaq_retour (U : Lien L → G) (x : Site L) (i j : Fin d) :
    plaq U x j i = (plaq U x i j)⁻¹ := by
  simp only [plaq, mul_inv_rev, inv_inv, mul_assoc]

/-- A plaquette factor before choosing an orientation. -/
def facteur (w : G → ℝ) (ζ : G) (κ : Fin d → Fin d → Bool)
    (U : Lien L → G) (x : Site L) (i j : Fin d) : ℝ :=
  w ((if κ i j = true ∧ x i = 0 ∧ x j = 0 then ζ else 1) * plaq U x i j)

theorem facteur_sym {w : G → ℝ} {ζ : G} {κ : Fin d → Fin d → Bool}
    (hw : ∀ g, w g⁻¹ = w g) (hc : ∀ g, ζ * g = g * ζ) (hζ : ζ * ζ = 1)
    (hκ : ∀ i j, κ i j = κ j i) (U : Lien L → G) (x : Site L) (i j : Fin d) :
    facteur w ζ κ U x i j = facteur w ζ κ U x j i := by
  unfold facteur
  rw [hκ j i, plaq_retour U x i j]
  by_cases h : κ i j = true ∧ x i = 0 ∧ x j = 0
  · have hinv : ζ⁻¹ = ζ := inv_eq_of_mul_eq_one_right hζ
    rw [if_pos h, if_pos ⟨h.1, h.2.2, h.2.1⟩, ← hw (ζ * _), mul_inv_rev, hinv, hc]
  · have h' : ¬ (κ i j = true ∧ x j = 0 ∧ x i = 0) := fun k => h ⟨k.1, k.2.2, k.2.1⟩
    rw [if_neg h, if_neg h', one_mul, one_mul, hw]

theorem dens_perm {w : G → ℝ} {ζ : G} {κ : Fin d → Fin d → Bool}
    (hw : ∀ g, w g⁻¹ = w g) (hc : ∀ g, ζ * g = g * ζ) (hζ : ζ * ζ = 1)
    (hκ : ∀ i j, κ i j = κ j i) (σ : Equiv.Perm (Fin d))
    [∀ i, NeZero (L i)] [∀ i, NeZero ((L ∘ σ) i)] (U : Lien L → G) :
    dens w ζ (fun i j => κ (σ i) (σ j)) (U ∘ liensPerm L σ) = dens w ζ κ U := by
  unfold dens
  refine Fintype.prod_equiv (sitesPerm L σ) _ _ fun x => ?_
  refine Eq.trans ?_ (produit_plans σ _ (facteur_sym hw hc hζ hκ U (sitesPerm L σ x)))
  refine Finset.prod_congr rfl fun i _ => Finset.prod_congr rfl fun j _ => ?_
  have h1 : ((sitesPerm L σ x) (σ i) = 0) = (x i = 0) :=
    propext ⟨fun h => (coord_perm σ x i).symm.trans h, fun h => (coord_perm σ x i).trans h⟩
  have h2 : ((sitesPerm L σ x) (σ j) = 0) = (x j = 0) :=
    propext ⟨fun h => (coord_perm σ x j).symm.trans h, fun h => (coord_perm σ x j).trans h⟩
  rw [plaq_perm]; simp only [h1, h2]

end Axes

section Haar
variable (G : Type) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G]
  [MeasurableSpace G] [BorelSpace G]

instance haarP_proba : IsProbabilityMeasure (haarP G) :=
  ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts G))⟩

/-- Statement (S) of Appendix A1 without size or parity restrictions. -/
theorem symetrie_des_axes : SymetrieDesAxes G := by
  intro w ζ hw hc hζ d σ κ hκ L hL hL'
  have hp := (measurePreserving_piCongrLeft (α := fun _ => G)
    (fun _ => haarP G) (liensPerm L σ)).symm
  unfold Zt
  rw [← hp.integral_comp']
  exact integral_congr_ae (ae_of_all _ fun U => dens_perm hw.inv hc hζ hκ σ U)

end Haar

/-!
Slicing the torus along the time axis. We retain the starting sites of forward time links even when two time slices are neighbors in both directions. The bijection below is independent of the group and the periods.
-/
section Decoupe
variable {N : Fin (d + 1) → ℕ}

abbrev espace (N : Fin (d + 1) → ℕ) (i : Fin d) : ℕ := N i.succ

def siteTemps (t : ZMod (N 0)) (y : Site (espace N)) : Site N :=
  Fin.cons (α := fun i => ZMod (N i)) t y

@[simp] theorem temps_site (t : ZMod (N 0)) (y : Site (espace N)) :
    siteTemps (N := N) t y 0 = t := by simp [siteTemps]

@[simp] theorem espace_site (t : ZMod (N 0)) (y : Site (espace N)) (i : Fin d) :
    siteTemps (N := N) t y i.succ = y i := by simp [siteTemps]

def sitesTemps (N : Fin (d + 1) → ℕ) : ZMod (N 0) × Site (espace N) ≃ Site N where
  toFun p := siteTemps p.1 p.2
  invFun x := (x 0, fun i => x i.succ)
  left_inv p := by simp
  right_inv x := by
    funext i
    refine Fin.cases ?_ (fun j => ?_) i <;> simp

theorem pas_temps (t : ZMod (N 0)) (y : Site (espace N)) :
    siteTemps (N := N) t y + Pi.single 0 1 = siteTemps (t + 1) y := by
  funext k
  refine Fin.cases ?_ (fun j => ?_) k <;> simp

theorem pas_espace (t : ZMod (N 0)) (y : Site (espace N)) (i : Fin d) :
    siteTemps (N := N) t y + Pi.single i.succ 1 = siteTemps t (y + Pi.single i 1) := by
  funext k
  refine Fin.cases ?_ (fun j => ?_) k
  · simp
  · by_cases h : j = i
    · subst j
      simp
    · simp [Pi.single_eq_of_ne h, Pi.single_eq_of_ne (Fin.succ_injective d |>.ne h)]

/-- Each slice has spatial links on the left and forward time links on the right. -/
def liensTemps (N : Fin (d + 1) → ℕ) :
    ZMod (N 0) × (Lien (espace N) ⊕ Site (espace N)) ≃ Lien N where
  toFun p := Sum.elim (fun l => (siteTemps p.1 l.1, l.2.succ))
    (fun y => (siteTemps p.1 y, 0)) p.2
  invFun l := (l.1 0, Fin.cases (Sum.inr fun i => l.1 i.succ)
    (fun j => Sum.inl ((fun i => l.1 i.succ), j)) l.2)
  left_inv := by
    rintro ⟨t, ⟨y, i⟩ | y⟩ <;> simp
  right_inv := by
    rintro ⟨x, i⟩
    have e : siteTemps (N := N) (x 0) (fun j => x j.succ) = x := (sitesTemps N).apply_symm_apply x
    refine Fin.cases ?_ (fun j => ?_) i <;> simp [e]

def tranche (U : Lien N → G) (t : ZMod (N 0)) (l : Lien (espace N)) : G :=
  U (siteTemps t l.1, l.2.succ)

def montant (U : Lien N → G) (t : ZMod (N 0)) (y : Site (espace N)) : G :=
  U (siteTemps t y, 0)

variable [Group G]

theorem plaq_espace (U : Lien N → G) (t : ZMod (N 0)) (y : Site (espace N))
    (i j : Fin d) :
    plaq U (siteTemps t y) i.succ j.succ = plaq (tranche U t) y i j := by
  simp only [plaq, pas_espace, tranche]

theorem plaq_temps (U : Lien N → G) (t : ZMod (N 0)) (y : Site (espace N))
    (i : Fin d) :
    plaq U (siteTemps t y) 0 i.succ =
      montant U t y * tranche U (t + 1) (y, i) * (montant U t (y + Pi.single i 1))⁻¹ *
        (tranche U t (y, i))⁻¹ := by
  simp only [plaq, pas_temps, pas_espace, montant, tranche]

end Decoupe

section Mesure
variable [MeasurableSpace G] (μ : Measure G) [IsProbabilityMeasure μ]

/-- The columns of an array of independent variables are independent. -/
theorem mesure_tableau (I J : Type) [Fintype I] [Fintype J] :
    MeasurePreserving (MeasurableEquiv.curry I J G)
      (Measure.pi fun _ => μ) (Measure.pi fun _ => Measure.pi fun _ => μ) := by
  refine ⟨MeasurableEquiv.measurable _, ?_⟩
  simpa only [Measure.infinitePi_eq_pi] using
    (Measure.infinitePi_map_curry (ι := I) (κ := J) (fun _ _ => μ))

variable (N : Fin (d + 1) → ℕ) [∀ i, NeZero (N i)]

/-- Slicing separates **all** spatial links from **all** forward time links. It preserves the product measure for any common probability law on `G`. -/
theorem mesure_tranches :
    MeasurePreserving (fun U : Lien N → G => (tranche U, montant U))
      (Measure.pi fun _ => μ)
      ((Measure.pi fun _ => Measure.pi fun _ => μ).prod
       (Measure.pi fun _ => Measure.pi fun _ => μ)) := by
  let I := ZMod (N 0)
  let A := Lien (espace N)
  let B := Site (espace N)
  have h₁ := (measurePreserving_piCongrLeft (α := fun _ => G) (fun _ => μ) (liensTemps N)).symm
  have h₂ := mesure_tableau μ I (A ⊕ B)
  have h₃ := measurePreserving_sumPiEquivProdPi (X := fun _ : A ⊕ B => G) (fun _ => μ)
  have h₄ := measurePreserving_arrowProdEquivProdArrow (A → G) (B → G) I
    (fun _ => Measure.pi fun _ => μ) (fun _ => Measure.pi fun _ => μ)
  exact h₄.comp ((measurePreserving_pi _ _ fun _ => h₃).comp (h₂.comp h₁))

end Mesure

section Densite
variable [Group G] {a : ℕ}

/-- Multiply the selected spatial links by `ζ` where their coordinate along their own axis is zero. The temporal seam acts on the **arrival** slice of the step `0 → 1`. -/
def torsion (ζ : G) (s : Fin d → Bool) (Y : Lien L → G) (l : Lien L) : G :=
  (if s l.2 = true ∧ l.1 l.2 = 0 then ζ else 1) * Y l

def bord (ζ : G) (s : Fin d → Bool) (t : ZMod a) (Y : Lien L → G) : Lien L → G :=
  if t = 0 then torsion ζ s Y else Y

theorem bord_lien (ζ : G) (s : Fin d → Bool) (t : ZMod a)
    (Y : Lien L → G) (y : Site L) (i : Fin d) :
    bord ζ s t Y (y, i) =
      (if s i = true ∧ t = 0 ∧ y i = 0 then ζ else 1) * Y (y, i) := by
  by_cases h : t = 0 <;> simp [bord, torsion, h]

/-- Product over the temporal plaquettes alone between two slices. -/
def entre [∀ i, NeZero (L i)] (w : G → ℝ)
    (X : Lien L → G) (H : Site L → G) (Y : Lien L → G) : ℝ :=
  ∏ y : Site L, ∏ i : Fin d,
    w (H y * Y (y, i) * (H (y + Pi.single i 1))⁻¹ * (X (y, i))⁻¹)

theorem facteur_temps {ζ : G} (hc : ∀ g, ζ * g = g * ζ) (s : Fin d → Bool)
    (t : ZMod a) (X : Lien L → G) (H : Site L → G) (Y : Lien L → G)
    (y : Site L) (i : Fin d) :
    (if s i = true ∧ t = 0 ∧ y i = 0 then ζ else 1) *
        (H y * Y (y, i) * (H (y + Pi.single i 1))⁻¹ * (X (y, i))⁻¹) =
      H y * bord ζ s t Y (y, i) * (H (y + Pi.single i 1))⁻¹ * (X (y, i))⁻¹ := by
  rw [bord_lien]
  split_ifs
  · simp only [← mul_assoc, hc (H y)]
  · simp only [one_mul]

variable {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)]

/-- Product over the entire torus with all the twists of Appendix A1. Only the upper triangle of `κ` enters, so symmetry is unnecessary. -/
theorem dens_decoupe (w : G → ℝ) {ζ : G} (hc : ∀ g, ζ * g = g * ζ)
    {κ : Fin (d + 1) → Fin (d + 1) → Bool} {s : Fin d → Bool} {m : Fin d → Fin d → Bool}
    (hs : ∀ j, κ 0 j.succ = s j) (hm : ∀ i j, κ i.succ j.succ = m i j) (U : Lien N → G) :
    dens w ζ κ U = ∏ t : ZMod (N 0), dens w ζ m (tranche U t) *
      entre w (tranche U t) (montant U t) (bord ζ s t (tranche U (t + 1))) := by
  unfold dens
  rw [← (sitesTemps N).prod_comp, Fintype.prod_prod_type]
  refine Finset.prod_congr rfl fun t _ => ?_
  unfold entre
  rw [← Finset.prod_mul_distrib]
  refine Finset.prod_congr rfl fun y _ => ?_
  rw [Fin.prod_univ_succ, mul_comm]
  congr 1
  · refine Finset.prod_congr rfl fun i _ => ?_
    rw [Fin.prod_univ_succ]
    simp only [sitesTemps, Equiv.coe_fn_mk, Fin.not_lt_zero, ite_false, one_mul,
      Fin.succ_lt_succ_iff, hm, espace_site, plaq_espace]
  · rw [Fin.prod_univ_succ]
    simp only [sitesTemps, Equiv.coe_fn_mk, lt_irrefl, ite_false, one_mul,
      Fin.succ_pos, ite_true, hs, temps_site, espace_site, plaq_temps, facteur_temps hc]

end Densite

section Centre
variable [Group G] {ζ : G}

/-- Each of the two central factors cancels with its inverse on the opposite side. -/
theorem annulation {a b : G} (ha : ∀ z, a * z = z * a) (hb : ∀ z, b * z = z * b)
    (X Y U V : G) :
    a * X * (b * Y) * (a * U)⁻¹ * (b * V)⁻¹ = X * Y * U⁻¹ * V⁻¹ := by
  have efface (c : G) (hc : ∀ z, c * z = z * c) (z : G) : c * z * c⁻¹ = z := by
    rw [hc, mul_inv_cancel_right]
  calc
    _ = a * (X * (b * Y) * U⁻¹) * a⁻¹ * (b * V)⁻¹ := by simp only [mul_inv_rev, mul_assoc]
    _ = X * (b * Y) * U⁻¹ * (b * V)⁻¹ := by rw [efface a ha]
    _ = b * (X * Y * U⁻¹ * V⁻¹) * b⁻¹ := by
      rw [← mul_assoc X b Y, ← hb X]
      simp only [mul_inv_rev, mul_assoc]
    _ = _ := efface b hb _

theorem masque_central (hc : ∀ g, ζ * g = g * ζ) (P : Prop) [Decidable P] (g : G) :
    (if P then ζ else 1) * g = g * (if P then ζ else 1) := by
  split_ifs
  · exact hc g
  · rw [mul_one, one_mul]

theorem plaq_torsion (hc : ∀ g, ζ * g = g * ζ) (s : Fin d → Bool)
    (X : Lien L → G) (x : Site L) {i j : Fin d} (h : i ≠ j) :
    plaq (torsion ζ s X) x i j = plaq X x i j := by
  simp only [plaq, torsion, Pi.add_apply, Pi.single_eq_of_ne h, Pi.single_eq_of_ne h.symm,
    add_zero]
  exact annulation (masque_central hc _) (masque_central hc _) _ _ _ _

theorem torsion_involutive (hζ : ζ * ζ = 1) (s : Fin d → Bool) :
    Function.Involutive (torsion (L := L) ζ s) := by
  intro X
  funext l
  unfold torsion
  split_ifs <;> simp only [← mul_assoc, hζ, one_mul]

theorem torsion_add (hζ : ζ * ζ = 1) (s r : Fin d → Bool) (X : Lien L → G) :
    torsion ζ s (torsion ζ r X) = torsion ζ (fun i => xor (s i) (r i)) X := by
  funext l
  unfold torsion
  by_cases h : l.1 l.2 = 0
  · cases h₁ : s l.2 <;> cases h₂ : r l.2 <;> simp [h, h₁, h₂, ← mul_assoc, hζ]
  · simp [h]

variable [∀ i, NeZero (L i)]

theorem dens_torsion (w : G → ℝ) (hc : ∀ g, ζ * g = g * ζ) (s : Fin d → Bool)
    (m : Fin d → Fin d → Bool) (X : Lien L → G) :
    dens w ζ m (torsion ζ s X) = dens w ζ m X := by
  refine Finset.prod_congr rfl fun x _ => Finset.prod_congr rfl fun i _ =>
    Finset.prod_congr rfl fun j _ => ?_
  by_cases hij : i < j
  · rw [plaq_torsion hc s X x hij.ne]
  · simp [hij]

theorem entre_torsion (w : G → ℝ) (hc : ∀ g, ζ * g = g * ζ) (s : Fin d → Bool)
    (X : Lien L → G) (H : Site L → G) (Y : Lien L → G) :
    entre w (torsion ζ s X) H (torsion ζ s Y) = entre w X H Y := by
  refine Finset.prod_congr rfl fun y _ => Finset.prod_congr rfl fun i _ => congrArg w ?_
  simpa only [one_mul, torsion] using
    (annulation (a := 1) (fun z => by rw [one_mul, mul_one])
      (masque_central hc (s i = true ∧ y i = 0)) (H y) (Y (y, i))
      (H (y + Pi.single i 1)) (X (y, i)))

theorem dens_pos {w : G → ℝ} (hw : ∀ g, 0 < w g) (ζ : G)
    (m : Fin d → Fin d → Bool) (X : Lien L → G) : 0 < dens w ζ m X := by
  refine Finset.prod_pos fun _ _ => Finset.prod_pos fun _ _ => Finset.prod_pos fun _ _ => ?_
  split_ifs
  · exact hw _
  · exact hw _
  · exact zero_lt_one

/-- Assign the square root of the spatial weight to each endpoint. -/
def pas (w : G → ℝ) (ζ : G) (m : Fin d → Fin d → Bool)
    (X : Lien L → G) (H : Site L → G) (Y : Lien L → G) : ℝ :=
  Real.sqrt (dens w ζ m X) * Real.sqrt (dens w ζ m Y) * entre w X H Y

theorem pas_torsion (w : G → ℝ) (hc : ∀ g, ζ * g = g * ζ) (s : Fin d → Bool)
    (m : Fin d → Fin d → Bool) (X : Lien L → G) (H : Site L → G) (Y : Lien L → G) :
    pas w ζ m (torsion ζ s X) H (torsion ζ s Y) = pas w ζ m X H Y := by
  simp only [pas, dens_torsion w hc, entre_torsion w hc]

/-- Reversing the transport replaces the loop product by a conjugate of its inverse. -/
theorem pas_retour {w : G → ℝ} (hinv : ∀ g, w g⁻¹ = w g)
    (hconj : ∀ g h, w (h * g * h⁻¹) = w g) (ζ : G) (m : Fin d → Fin d → Bool)
    (X : Lien L → G) (H : Site L → G) (Y : Lien L → G) :
    pas w ζ m Y (fun y => (H y)⁻¹) X = pas w ζ m X H Y := by
  unfold pas
  rw [mul_comm (Real.sqrt _)]
  congr 1
  refine Finset.prod_congr rfl fun y _ => Finset.prod_congr rfl fun i _ => ?_
  let g := H y * Y (y, i) * (H (y + Pi.single i 1))⁻¹ * (X (y, i))⁻¹
  refine Eq.trans ?_ ((hconj g⁻¹ (H y)⁻¹).trans (hinv g))
  unfold g
  simp only [mul_inv_rev, inv_inv, mul_assoc, inv_mul_cancel, mul_one]

end Centre

section Cycle
variable [Group G]

theorem partage {n : ℕ} [NeZero n] (D : ZMod n → ℝ) (hD : ∀ t, 0 < D t) :
    ∏ t, D t = ∏ t, Real.sqrt (D t) * Real.sqrt (D (t + 1)) := by
  have e : ∏ t, Real.sqrt (D (t + 1)) = ∏ t, Real.sqrt (D t) :=
    Equiv.prod_comp (Equiv.addRight (1 : ZMod n)) (fun t => Real.sqrt (D t))
  rw [Finset.prod_mul_distrib, e, ← Finset.prod_mul_distrib]
  exact Finset.prod_congr rfl fun t _ => (Real.mul_self_sqrt (hD t).le).symm

theorem dens_bord [∀ i, NeZero (L i)] {a : ℕ} (w : G → ℝ) {ζ : G}
    (hc : ∀ g, ζ * g = g * ζ) (s : Fin d → Bool) (m : Fin d → Fin d → Bool)
    (t : ZMod a) (X : Lien L → G) : dens w ζ m (bord ζ s t X) = dens w ζ m X := by
  unfold bord
  split_ifs
  · exact dens_torsion w hc s m X
  · rfl

variable {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)]

/-- The symmetric choice of step weights reproduces the torus density exactly. -/
theorem dens_cycle {w : G → ℝ} (hw : ∀ g, 0 < w g) {ζ : G} (hc : ∀ g, ζ * g = g * ζ)
    {κ : Fin (d + 1) → Fin (d + 1) → Bool} {s : Fin d → Bool} {m : Fin d → Fin d → Bool}
    (hs : ∀ j, κ 0 j.succ = s j) (hm : ∀ i j, κ i.succ j.succ = m i j) (U : Lien N → G) :
    dens w ζ κ U = ∏ t : ZMod (N 0), pas w ζ m (tranche U t) (montant U t)
      (bord ζ s t (tranche U (t + 1))) := by
  rw [dens_decoupe w hc hs hm]
  simp only [pas, dens_bord w hc]
  rw [Finset.prod_mul_distrib, Finset.prod_mul_distrib]
  exact congrArg (· * _) (partage (fun t => dens w ζ m (tranche U t))
    (fun t => dens_pos hw ζ m (tranche U t)))

end Cycle

section Continuite
variable [Group G] [TopologicalSpace G] [IsTopologicalGroup G] {w : G → ℝ}
  (hw : Continuous w) (ζ : G) (m : Fin d → Fin d → Bool)

theorem bord_continu {a : ℕ} (s : Fin d → Bool) (t : ZMod a) :
    Continuous (bord (L := L) ζ s t) := by
  unfold bord torsion
  split_ifs
  · exact continuous_pi fun l => continuous_const.mul (continuous_apply l)
  · exact continuous_id

variable [∀ i, NeZero (L i)]

include hw in
theorem dens_continue : Continuous (dens (L := L) w ζ m) := by
  unfold dens plaq
  refine continuous_finsetProd _ fun _ _ => continuous_finsetProd _ fun _ _ =>
    continuous_finsetProd _ fun _ _ => ?_
  split_ifs
  · exact hw.comp (by fun_prop)
  · exact hw.comp (by fun_prop)
  · exact continuous_const

include hw in
theorem pas_continu :
    Continuous fun q : ((Lien L → G) × (Lien L → G)) × (Site L → G) =>
      pas w ζ m q.1.1 q.2 q.1.2 := by
  have hD := dens_continue (L := L) hw ζ m
  unfold pas entre
  refine Continuous.mul (Continuous.mul (hD.comp (continuous_fst.comp continuous_fst)).sqrt
    (hD.comp (continuous_snd.comp continuous_fst)).sqrt) ?_
  refine continuous_finsetProd _ fun _ _ => continuous_finsetProd _ fun _ _ => ?_
  exact hw.comp (by fun_prop)

end Continuite

section Noyau
variable [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G]
  [MeasurableSpace G] [BorelSpace G] [∀ i, NeZero (L i)]

/-- Integral of one step over the forward time links. -/
def noyau (w : G → ℝ) (ζ : G) (m : Fin d → Fin d → Bool) (X Y : Lien L → G) : ℝ :=
  ∫ H : Site L → G, pas w ζ m X H Y ∂Measure.pi (fun _ => haarP G)

theorem noyau_torsion (w : G → ℝ) {ζ : G} (hc : ∀ g, ζ * g = g * ζ)
    (s : Fin d → Bool) (m : Fin d → Fin d → Bool) (X Y : Lien L → G) :
    noyau w ζ m (torsion ζ s X) (torsion ζ s Y) = noyau w ζ m X Y := by
  simp only [noyau, pas_torsion w hc]

variable [SecondCountableTopology G]

theorem noyau_continu {w : G → ℝ} (hw : Continuous w) (ζ : G)
    (m : Fin d → Fin d → Bool) :
    Continuous fun p : (Lien L → G) × (Lien L → G) => noyau w ζ m p.1 p.2 := by
  have h := continuous_parametric_integral_of_continuous
    (μ := Measure.pi fun _ : Site L => haarP G)
    (f := fun (p : (Lien L → G) × (Lien L → G)) H => pas w ζ m p.1 H p.2)
    (pas_continu hw ζ m) isCompact_univ
  simpa only [Measure.restrict_univ, noyau] using h

end Noyau

section Lecture
variable [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G]
  [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
  {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)]

/-- Fubini's theorem on a cycle. The field `B` enters only its own step. The statement is independent of the geometry of the slices. -/
theorem integre_montants {A B C : Type}
    [TopologicalSpace A] [CompactSpace A] [SecondCountableTopology A]
    [MeasurableSpace A] [BorelSpace A]
    [TopologicalSpace B] [CompactSpace B] [SecondCountableTopology B]
    [MeasurableSpace B] [BorelSpace B] [MeasurableSpace C]
    {μ : Measure A} [IsProbabilityMeasure μ] {ν : Measure B} [IsProbabilityMeasure ν]
    {ρ : Measure C} {a : ℕ} [NeZero a]
    {coupe : C → (ZMod a → A) × (ZMod a → B)}
    (hp : MeasurePreserving coupe ρ ((Measure.pi fun _ => μ).prod (Measure.pi fun _ => ν)))
    {P : A → B → A → ℝ} (hP : Continuous fun q : (A × A) × B => P q.1.1 q.2 q.1.2)
    {J : ZMod a → A → A} (hJ : ∀ t, Continuous (J t)) {D : C → ℝ}
    (hD : ∀ u, D u = ∏ t, P ((coupe u).1 t) ((coupe u).2 t) (J t ((coupe u).1 (t + 1)))) :
    ∫ u, D u ∂ρ = ∫ X : ZMod a → A, ∏ t, ∫ H, P (X t) H (J t (X (t + 1))) ∂ν
      ∂Measure.pi (fun _ => μ) := by
  let f : (ZMod a → A) × (ZMod a → B) → ℝ := fun q =>
    ∏ t, P (q.1 t) (q.2 t) (J t (q.1 (t + 1)))
  have hf : Continuous f := by
    refine continuous_finsetProd _ fun t _ => ?_
    have hX (u : ZMod a) : Continuous fun q : (ZMod a → A) × (ZMod a → B) => q.1 u :=
      (continuous_apply u).comp continuous_fst
    have hH : Continuous fun q : (ZMod a → A) × (ZMod a → B) => q.2 t :=
      (continuous_apply t).comp continuous_snd
    exact hP.comp (((hX t).prodMk ((hJ t).comp (hX (t + 1)))).prodMk hH)
  have E : ∫ u, D u ∂ρ = ∫ q, f q ∂(Measure.pi (fun _ => μ)).prod (Measure.pi fun _ => ν) := by
    rw [← hp.map_eq, integral_map hp.measurable.aemeasurable hf.aestronglyMeasurable]
    exact integral_congr_ae (ae_of_all _ hD)
  rw [E, integral_prod _ (hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
  refine integral_congr_ae (ae_of_all _ fun X => ?_)
  dsimp only [f]
  rw [integral_fintype_prod_eq_prod (fun (t : ZMod a) H => P (X t) H (J t (X (t + 1))))]

/-- Partition function identity before the spectral decomposition. The kernel is independent of the time period and the temporal twist. -/
theorem Zt_cycle {w : G → ℝ} (hw : Poids w) {ζ : G} (hc : ∀ g, ζ * g = g * ζ)
    {κ : Fin (d + 1) → Fin (d + 1) → Bool} {s : Fin d → Bool} {m : Fin d → Fin d → Bool}
    (hs : ∀ j, κ 0 j.succ = s j) (hm : ∀ i j, κ i.succ j.succ = m i j) :
    Zt w ζ κ N =
      ∫ X : ZMod (N 0) → Lien (espace N) → G,
        ∏ t, noyau w ζ m (X t) (bord ζ s t (X (t + 1)))
        ∂Measure.pi (fun _ => Measure.pi fun _ => haarP G) := by
  exact integre_montants (D := dens w ζ κ) (P := pas w ζ m) (J := bord ζ s)
    (mesure_tranches (haarP G) N) (pas_continu hw.cont ζ m)
    (bord_continu ζ s) (dens_cycle hw.pos hc hs hm)

/-- In particular, the integral is strictly positive, ruling out the default value zero. -/
theorem Zt_pos {w : G → ℝ} (hw : Poids w) (ζ : G) (κ : Fin d → Fin d → Bool)
    (L : Fin d → ℕ) [∀ i, NeZero (L i)] : 0 < Zt w ζ κ L := by
  have h := dens_continue (L := L) hw.cont ζ κ
  have hsup : Function.support (dens (L := L) w ζ κ) = Set.univ :=
    Set.eq_univ_of_forall fun U => (dens_pos hw.pos ζ κ U).ne'
  unfold Zt
  rw [integral_pos_iff_support_of_nonneg (fun U => (dens_pos hw.pos ζ κ U).le)
    (h.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)), hsup, measure_univ]
  exact one_pos

end Lecture

section Invariance
variable [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G]
  [MeasurableSpace G] [BorelSpace G]

/-- Apply uniqueness of normalized Haar measure first after right translation and then after inversion. The argument follows `RelaisHaar.inversion` in `Haar3.lean` (Apache 2.0). -/
theorem inverse_haar (G : Type) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] :
    (haarP G).IsInvInvariant := by
  let μ := haarP G
  have : μ.IsHaarMeasure := by unfold μ haarP; infer_instance
  have : μ.IsMulRightInvariant := by
    refine ⟨fun g => ?_⟩
    have : IsProbabilityMeasure (μ.map (· * g)) :=
      (Measure.isProbabilityMeasure_map_iff (measurable_mul_const g).aemeasurable).2 inferInstance
    exact Measure.isHaarMeasure_eq_of_isProbabilityMeasure _ μ
  have : IsProbabilityMeasure μ.inv :=
    (Measure.isProbabilityMeasure_map_iff measurable_inv.aemeasurable).2 inferInstance
  have : μ.inv.IsHaarMeasure := {
    toIsMulLeftInvariant := inferInstance
    toIsFiniteMeasureOnCompacts := inferInstance
    toIsOpenPosMeasure := inferInstance }
  exact ⟨Measure.isHaarMeasure_eq_of_isProbabilityMeasure μ.inv μ⟩

variable [∀ i, NeZero (L i)]

theorem torsion_mesure (ζ : G) (s : Fin d → Bool) :
    MeasurePreserving (torsion (L := L) ζ s)
      (Measure.pi fun _ => haarP G) (Measure.pi fun _ => haarP G) := by
  have : (haarP G).IsHaarMeasure := by unfold haarP; infer_instance
  exact measurePreserving_pi (fun _ : Lien L => haarP G) (fun _ => haarP G) fun l =>
    measurePreserving_mul_left (haarP G) (if s l.2 = true ∧ l.1 l.2 = 0 then ζ else 1)

theorem noyau_sym {w : G → ℝ} (hw : Poids w) (ζ : G) (m : Fin d → Fin d → Bool)
    (X Y : Lien L → G) : noyau w ζ m X Y = noyau w ζ m Y X := by
  have := inverse_haar G
  let ν := Measure.pi fun _ : Site L => haarP G
  have hi : MeasurePreserving (fun H : Site L → G => fun y => (H y)⁻¹) ν ν :=
    measurePreserving_pi _ _ fun _ => Measure.measurePreserving_inv (haarP G)
  let he := MeasurableEquiv.ofInvolutive _ (show Function.Involutive
    (fun H : Site L → G => fun y => (H y)⁻¹) from fun H => by simp) hi.measurable
  refine Eq.trans ?_ (hi.integral_comp he.measurableEmbedding (fun H => pas w ζ m Y H X))
  exact integral_congr_ae (ae_of_all _ fun H => (pas_retour hw.inv hw.centrale ζ m X H Y).symm)

end Invariance

section Trace
/-- With the `Fin a` indexing of the spectral formula, the twist acts at the start of step zero. Setting `J = id` gives the usual `KernelTrace` cycle. -/
def traceTordue {A : Type} [MeasurableSpace A] (μ : Measure A) (K : A → A → ℝ)
    (J : A → A) (a : ℕ) : ℝ :=
  ∫ X : Fin a → A, ∏ t, K (if t.val = 0 then J (X t) else X t) (X (finRotate a t))
    ∂Measure.pi (fun _ => μ)

theorem traceTordue_id {A : Type} [MeasurableSpace A] (μ : Measure A)
    (K : A → A → ℝ) (a : ℕ) :
    traceTordue μ K id a =
      ∫ X : Fin a → A, ∏ t, K (X t) (X (finRotate a t)) ∂Measure.pi (fun _ => μ) := by
  simp only [traceTordue, id_eq, ite_self]

variable [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G]
  [MeasurableSpace G] [BorelSpace G] [∀ i, NeZero (L i)]

theorem noyau_bord (w : G → ℝ) {ζ : G} (hc : ∀ g, ζ * g = g * ζ) (hζ : ζ * ζ = 1)
    (m : Fin d → Fin d → Bool) (s : Fin d → Bool) {a : ℕ} (t : ZMod a)
    (X Y : Lien L → G) :
    noyau w ζ m X (bord ζ s t Y) = noyau w ζ m (bord ζ s t X) Y := by
  unfold bord
  split_ifs
  · have h := noyau_torsion w hc s m X (torsion ζ s Y)
    rw [torsion_involutive hζ s Y] at h
    exact h.symm
  · rfl

theorem cycle_trace (w : G → ℝ) {ζ : G} (hc : ∀ g, ζ * g = g * ζ) (hζ : ζ * ζ = 1)
    (m : Fin d → Fin d → Bool) (s : Fin d → Bool) (a : ℕ) [NeZero a] :
    (∫ X : ZMod a → Lien L → G,
      ∏ t, noyau w ζ m (X t) (bord ζ s t (X (t + 1)))
      ∂Measure.pi (fun _ => Measure.pi fun _ => haarP G)) =
      traceTordue (Measure.pi fun _ : Lien L => haarP G) (noyau w ζ m) (torsion ζ s) a := by
  obtain ⟨n, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (NeZero.ne a)
  unfold traceTordue
  refine integral_congr_ae (ae_of_all _ fun X => Finset.prod_congr rfl fun t _ => ?_)
  rw [noyau_bord w hc hζ]
  have e : finRotate (n + 1) t = (t + 1 : ZMod (n + 1)) := finRotate_apply (n := n + 1) t
  rw [e]
  have e₀ : (t : Fin (n + 1)).val = 0 ↔ t = 0 := ZMod.val_eq_zero t
  unfold bord
  split_ifs with h k k
  · rfl
  · exact absurd (e₀.mpr h) k
  · exact absurd (e₀.mp k) h
  · rfl

variable [SecondCountableTopology G]

/-- For every positive time period, the torus partition function of Appendix A1 is the twisted trace of the same kernel. It remains to split the sectors and find the spectrum. -/
theorem Zt_trace {w : G → ℝ} (hw : Poids w) {ζ : G} (hc : ∀ g, ζ * g = g * ζ)
    (hζ : ζ * ζ = 1) {a : ℕ} [NeZero a]
    [∀ i, NeZero ((Fin.cons a L : Fin (d + 1) → ℕ) i)]
    {κ : Fin (d + 1) → Fin (d + 1) → Bool} {s : Fin d → Bool} {m : Fin d → Fin d → Bool}
    (hs : ∀ j, κ 0 j.succ = s j) (hm : ∀ i j, κ i.succ j.succ = m i j) :
    Zt w ζ κ (Fin.cons a L : Fin (d + 1) → ℕ) =
      traceTordue (Measure.pi fun _ : Lien L => haarP G) (noyau w ζ m) (torsion ζ s) a := by
  refine (Zt_cycle hw hc hs hm).trans ?_
  exact cycle_trace (L := L) w hc hζ m s a

end Trace

/-!
Reduction of (T) to a statement independent of the lattice. This module retains `SpectreTordu` as a **hypothesis** of the reduction. The reference measure has total mass one and the kernel `K` may take either sign.
-/

/-- The remaining abstract problem is to decompose the spectrum into sign sectors and prove square summability, including for a cycle of length two. -/
def SpectreTordu : Prop :=
  ∀ (A : Type) [TopologicalSpace A] [CompactSpace A] [SecondCountableTopology A]
    [MeasurableSpace A] [BorelSpace A] (μ : Measure A) [IsProbabilityMeasure μ]
    (d : ℕ) (K : A → A → ℝ) (J : (Fin d → Bool) → A → A),
    Continuous (Function.uncurry K) → (∀ x y, K x y = K y x) →
    (∀ s, Continuous (J s)) → (∀ s, MeasurePreserving (J s) μ μ) →
    (∀ x, J (fun _ => false) x = x) →
    (∀ s r x, J s (J r x) = J (fun i => xor (s i) (r i)) x) →
    (∀ s x y, K (J s x) (J s y) = K x y) →
    ∃ (I : Type) (t : I → ℝ) (p : I → Fin d → Bool),
      (∀ j, 0 ≤ t j) ∧ Summable (fun j => t j ^ 2) ∧
      ∀ a : ℕ, Even a → 0 < a → ∀ s : Fin d → Bool,
        traceTordue μ K (J s) a = ∑' j, (∏ i, sgn (p j i) (s i)) * t j ^ a

theorem torsion_nulle [Group G] (ζ : G) (X : Lien L → G) :
    torsion ζ (fun _ => false) X = X := by
  funext l
  simp [torsion]

theorem torsion_continue [Group G] [TopologicalSpace G] [IsTopologicalGroup G] (ζ : G)
    (s : Fin d → Bool) : Continuous (torsion (L := L) ζ s) := by
  unfold torsion
  exact continuous_pi fun l => continuous_const.mul (continuous_apply l)

/-- (T) for a second-countable compact group **under** the abstract hypothesis `SpectreTordu`. All dependence on `κ`, `M` and `a` is explicit. -/
theorem transfert_si_spectre (G : Type) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] [CompactSpace G] [SecondCountableTopology G]
    [MeasurableSpace G] [BorelSpace G] (h : SpectreTordu) : Transfert G := by
  intro w ζ hw hc hζ d M hM m
  obtain ⟨I, t, p, ht, hsum, htrace⟩ :=
    h (Lien M → G) (Measure.pi fun _ => haarP G) d (noyau w ζ m) (torsion ζ)
      (noyau_continu hw.cont ζ m) (noyau_sym hw ζ m)
      (torsion_continue ζ) (torsion_mesure ζ) (torsion_nulle ζ) (torsion_add hζ)
      (fun s => noyau_torsion w hc s m)
  refine ⟨I, t, p, ht, hsum, ?_⟩
  intro a ha hpos s κ hs hm hL
  have : NeZero a := ⟨hpos.ne'⟩
  exact (Zt_trace hw hc hζ hs hm).trans (htrace a ha hpos s)

#print axioms transfert_si_spectre
#print axioms Zt_trace
#print axioms symetrie_des_axes
#print axioms mesure_tranches
#print axioms dens_cycle
#print axioms noyau_torsion
#print axioms noyau_sym
#print axioms noyau_continu
#print axioms Zt_cycle
#print axioms Zt_pos
end PlanLean2
