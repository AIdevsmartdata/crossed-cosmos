import YM.Copies.Boites
import YM.Copies.Rectangles
import YM.Copies.Chaine

/-!
# NEW FILE. The probabilities of the three twisted sectors, in terms of SU(2) partition functions

`prob_box` : with one common factor `communT n β > 0`, the Wilson probability of the sector `holo s t` in the theory of the
81 copies is `communT n β * boxZ (β/81) N s (9N) (rN) ^ |C|`, where `boxZ` is the SU(2) partition function of the box
`N × N × 9N × rN` with one unit of flux through the short plane and the flux `s` through the long plane.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson Function Set MeasureTheory
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators Topology

variable {n : Side} {r : ℕ} [NeZero r] {C : Type} [Fintype C] {t : ZMod 9} (Fe : Feuilles r C t)

lemma spreadE_preserving (s : Bool) : MeasurePreserving (spread (n := n) Fe s) (Measure.pi fun _ => S.probHaar)
    (Measure.pi fun _ : Edge (Site n) => haarΩ Om) := by
  have h1 := spread_preserving (linkE (n := n) Fe)
  have h2 : MeasurePreserving (fun (x : Edge (Site n) → Om → S.El) e k => el (eta Fe s e.1 e.2 k) * x e k)
      (Measure.pi fun _ : Edge (Site n) => haarΩ Om) (Measure.pi fun _ : Edge (Site n) => haarΩ Om) :=
    measurePreserving_pi _ _ fun e => measurePreserving_pi _ _ fun k => measurePreserving_mul_left S.probHaar _
  exact h2.comp h1

lemma coverEnergy_cont {Ω : Type} [Fintype Ω] [AddCommGroup Ω] (s : Edge (Site n) → Fin3 Ω) :
    Continuous fun x : Edge (Site n) → Ω → S.El => coverEnergy s x := by
  unfold coverEnergy priceZ coverPlaq
  refine continuous_finsetSum _ fun p _ => continuous_finsetSum _ fun k _ => ?_
  have hc (e : Edge (Site n)) (k : Ω) : Continuous fun x : Edge (Site n) → Ω → S.El => x e k :=
    (continuous_apply k).comp (continuous_apply e)
  have hm : Continuous fun x : Edge (Site n) → Ω → S.El => S.mat (x (p.1, p.2.val.1) k * x (p.1 + step p.2.val.1, p.2.val.2) (k - (s (p.1, p.2.val.1)).1) *
      (x (p.1 + step p.2.val.2, p.2.val.1) (k - (s (p.1, p.2.val.2)).1))⁻¹ * (x (p.1, p.2.val.2) k)⁻¹) :=
    S.continuous_mat.comp ((((hc _ _).mul (hc _ _)).mul (hc _ _).inv).mul (hc _ _).inv)
  exact continuous_const.sub ((continuous_const.mul (Complex.continuous_re.comp hm.matrix_trace)).div_const 2)

include Fe in
/-- **The covering formula with flux.** -/
theorem cover_box (s : Bool) (β : ℝ) :
    ∫ x, Real.exp (-β * coverEnergy (seam n (holo s t)) x) ∂haarE Om n =
      ((massK Om : ℝ) ^ Fintype.card (Edge (Site n))) *
        Zt (wt β) negOne (kap s) (big n.val r) ^ Fintype.card C := by
  rw [haarE_eq, integral_smul_nnreal_measure]
  have hsp := spreadE_preserving (n := n) Fe s
  have hcont : Continuous fun x : Edge (Site n) → Om → S.El => Real.exp (-β * coverEnergy (seam n (holo s t)) x) :=
    Real.continuous_exp.comp (continuous_const.mul (coverEnergy_cont _))
  rw [← hsp.map_eq, integral_map hsp.measurable.aemeasurable hcont.aestronglyMeasurable]
  simp only [weight_split Fe s]
  have h3 := mesure_tableau S.probHaar C (Lien (big n.val r))
  have h4 : ∫ Z : C × Lien (big n.val r) → S.El, ∏ c, dens (wt β) negOne (kap s) (fun l => Z (c,l)) ∂(Measure.pi fun _ => S.probHaar) =
      ∫ X : C → Lien (big n.val r) → S.El, ∏ c, dens (wt β) negOne (kap s) (X c) ∂(Measure.pi fun _ => Measure.pi fun _ => S.probHaar) :=
    h3.integral_comp' (g := fun X : C → Lien (big n.val r) → S.El => ∏ c, dens (wt β) negOne (kap s) (X c))
  rw [h4, integral_fintype_prod_eq_prod (fun _ (X : Lien (big n.val r) → S.El) => dens (wt β) negOne (kap s) X)]
  rw [Finset.prod_const, Finset.card_univ, NNReal.smul_def, smul_eq_mul]
  push_cast
  unfold Zt
  rw [haar_same]

/-! ### The order of the axes -/

/-- (time, long, short, short) from (short, short, long, long). -/
def axesPerm : Equiv.Perm (Fin 4) where
  toFun := ![3,2,0,1]
  invFun := ![2,3,1,0]
  left_inv := by decide
  right_inv := by decide

lemma kap_perm : ∀ s i j, kap s (axesPerm i) (axesPerm j) = flux s i j := by decide
lemma kap_symm : ∀ s i j, kap s i j = kap s j i := by decide

lemma big_sides (N r : ℕ) : big N r ∘ axesPerm = sides N (9*N) (r*N) := by
  funext i; fin_cases i <;> rfl

lemma box_boxZ (n : Side) (s : Bool) (β : ℝ) :
    Zt (wt β) negOne (kap s) (big n.val r) = boxZ β n.val s (9*n.val) (r*n.val) := by
  have hN : 0 < n.val := n.property
  have hr : 0 < r := Nat.pos_of_ne_zero (NeZero.ne r)
  have h9 : 0 < 9*n.val := by omega
  have hrn : 0 < r*n.val := Nat.mul_pos hr hN
  unfold boxZ; rw [dif_pos ⟨hN,h9,hrn⟩]
  haveI h1 := sides_pos hN h9 hrn
  haveI h2 : ∀ i, NeZero ((big n.val r ∘ axesPerm) i) := by rw [big_sides]; exact h1
  have h := symetrie_des_axes S.El (wt β) negOne (wt_poids β) negOne_comm negOne_sq 4 axesPerm (kap s)
    (kap_symm s) (big n.val r)
  have hf : (fun i j => kap s (axesPerm i) (axesPerm j)) = flux s :=
    funext fun i => funext fun j => kap_perm s i j
  rw [hf] at h
  rw [← h]
  congr 1
  exact big_sides n.val r

/-! ### Probabilities -/

/-- The factor which is common to the three sectors. -/
def communT (n : Side) (β : ℝ) : ℝ :=
  orbits Om n * (massK Om : ℝ) ^ Fintype.card (Edge (Site n)) / partition (groupe Om) n β

include Fe in
/-- **L1 for the twisted sectors.** -/
theorem prob_box (n : Side) (hn : 2 ≤ n.val) (s : Bool) (β : ℝ) :
    (law (groupe Om) n β).real (Sector n (holo s t)) =
      communT n β * boxZ (β/81) n.val s (9*n.val) (r*n.val) ^ Fintype.card C := by
  unfold Sector
  rw [law_real β (sec_meas (fibers Om) _), sector_mass (holo s t) hn (fun t U => bare_gauge β U t) (bare_integrable β),
    over_cover (seam_flat (holo s t)) β]
  have hc : (Fintype.card Om : ℝ) = 81 := by
    have : Fintype.card Om = 81 := by rw [Fintype.card_prod, ZMod.card]
    rw [this]; norm_num
  rw [hc]
  have h := cover_box (n := n) Fe s (β/81)
  simp only [neg_mul] at h ⊢
  rw [h, box_boxZ]; unfold communT; ring
end YM.Copies
