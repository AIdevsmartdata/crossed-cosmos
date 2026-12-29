import YM.Copies.BoitesTordues
import YM.Copies.Arrivee

/-!
# NEW FILE. The contract between the density at level 0 and the integrals on the covering (definitions and statement)

Two independent halves:
* `Pont.lean` proves `Contrat` from the public definitions (`LevelZero`);
* the folder `L7` proves `Contrat → Arrival 4.59`.

The fields on one component are `U : Lien (big b r) → S.El` (SU(2), box `b × b × 9b × rb`), as in `BoitesTordues.lean`.
`coin s Y i j` is the sign of the plaquette `(Y; i<j)`: `-1` at the corner of the short plane, and of the long plane if `s`.
`relief s L U` is the lift of `U` to `ℤ⁴`, with signs on the links chosen so that its plaquettes are `coin * plaq U`.
`ligne row σ W z q` is one row of the density, on a field `W` of `ℤ⁴`, from the base `z`, in the signed channel `σ`; the list
`row` of coefficients and words is that of the density, the SAME for all the boxes and all the sectors.
`forme c row s L U` is the form `𝒦_T`: `c ∑_q (1 - Re P_q) + (1/768) ∑_σ ∑_q ‖ligne‖²` (384 signed permutations).
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG MeasureTheory
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators

/-- `⌈z / L⌉`. -/
def plafond (z : ℤ) (L : ℕ) : ℤ := -((-z) / (L:ℤ))

/-- The signs of the lift: a sign field on the links of `ℤ⁴` whose coboundary is the flux. -/
def signeZ (s : Bool) (L : Fin 4 → ℕ) (z : Cover) (μ : Axis) : ℤ :=
  if μ = 1 then (if (L 1 : ℤ) ∣ z 1 then (-1)^(plafond (z 0) (L 0)).natAbs else 1)
  else if μ = 3 then (if s = true ∧ (L 3 : ℤ) ∣ z 3 then (-1)^(plafond (z 2) (L 2)).natAbs else 1)
  else 1

/-- Reduction of a point of `ℤ⁴`. -/
def modulo (L : Fin 4 → ℕ) (z : Cover) : PlanLean2.Site L := fun i => ((z i : ℤ) : ZMod (L i))

/-- The lift to `ℤ⁴`. -/
def relief (s : Bool) (L : Fin 4 → ℕ) (U : Lien L → S.El) : CoverConfig S :=
  fun e => el (signeZ s L e.1 e.2) * U (modulo L e.1, e.2)

/-- The sign of a plaquette, as in `dens` with `kap s`. -/
def coin (s : Bool) {L : Fin 4 → ℕ} (Y : PlanLean2.Site L) (i j : Fin 4) : S.El :=
  if kap s i j = true ∧ Y i = 0 ∧ Y j = 0 then negOne else 1

/-- The rows of the density: for each plane, a list of coefficients and words. -/
abbrev Rangs := PlaqAxes → ℕ → (ℝ × Slot)

def ligne (row : Rangs) (σ : Signed) (W : CoverConfig S) (z : Cover) (q : PlaqAxes) : S.Color :=
  ∑' i, (row q i).1 • (row q i).2.eval (pull σ 0 (translate z W))

/-- A representative in `ℤ⁴`. -/
def rep4 {L : Fin 4 → ℕ} (Y : PlanLean2.Site L) : Cover := fun i => ((Y i).val : ℤ)

/-- The form `𝒦_T` of the density on one component. -/
def forme (c : ℝ) (row : Rangs) (s : Bool) (L : Fin 4 → ℕ) [∀ i, NeZero (L i)] (U : Lien L → S.El) : ℝ :=
  ∑ Y : PlanLean2.Site L, ∑ q : PlaqAxes,
    (c * S.price (coin s Y q.val.1 q.val.2 * plaq U Y q.val.1 q.val.2) +
      (1/768) * ∑ σ : Signed, ‖ligne row σ (relief s L U) (rep4 Y) q‖^2)

/-- The fields whose plaquettes are all at distance at most `ρ` from one (after the signs). -/
def Sain (s : Bool) (L : Fin 4 → ℕ) (ρ : ℝ) : Set (Lien L → S.El) :=
  {U | ∀ (Y : PlanLean2.Site L) (q : PlaqAxes), S.chord (coin s Y q.val.1 q.val.2 * plaq U Y q.val.1 q.val.2) ≤ ρ}

/-- The integral of one component. -/
def integrale (β c : ℝ) (row : Rangs) (s : Bool) (L : Fin 4 → ℕ) [∀ i, NeZero (L i)] (ρ : ℝ) : ℝ :=
  ∫ U in Sain s L ρ, Real.exp (-β * forme c row s L U) ∂(Measure.pi fun _ : Lien L => S.probHaar)

/-- The factor which is common to all the sectors. -/
def facteur (b : Side) : ℝ := orbits Om b * (massK Om : ℝ) ^ Fintype.card (Edge (Site b))

/-- The threshold of level 0. -/
def seuil (x : ℝ) : ℝ := (Real.sqrt x)⁻¹ * mon x

/-- **What the density at level 0 gives**, for one density `R` on the torus of side `b`: with `V = R.v * b⁴`, the
coupling per copy `x/81`, the rows `R.path.row` and the threshold `t = seuil x` (`9 = √81`). -/
structure ContratAt (st : Stage) (x ε : ℝ) (b : Side) (R : Rep (groupe Om) b) : Prop where
  total : ∫ U, R.eval U ∂prior (groupe Om) b ≤ 2 * Real.exp (R.v * Fintype.card (Site b))
  minore₁ : (1 - ε) * (facteur b * Real.exp (R.v * Fintype.card (Site b)) *
      integrale (x/81) st.clip.direct R.path.row false (big b.val 9) (seuil x)) ≤ massOf R hol₁
  majore₂ : massOf R hol₂ ≤ (1 + ε) * (facteur b * Real.exp (R.v * Fintype.card (Site b)) *
      integrale (x/81) st.clip.direct R.path.row false (big b.val 3) (9 * seuil x) ^ 3) +
        Real.exp (R.v * Fintype.card (Site b) - st.clip.linear * mon x ^ 2 / 2)
  majore₃ : massOf R hol₃ ≤ (1 + ε) * (facteur b * Real.exp (R.v * Fintype.card (Site b)) *
      integrale (x/81) st.clip.direct R.path.row true (big b.val 3) (9 * seuil x) ^ 3) +
        Real.exp (R.v * Fintype.card (Site b) - st.clip.linear * mon x ^ 2 / 2)

/-- **The contract.** -/
def Contrat : Prop :=
  ∀ (st : Stage) (θ C : ℝ) (A : ℕ), 0 < θ → θ ≤ 1/4 → ∀ ε : ℝ, 0 < ε → ∃ x₂ : ℝ, ∀ x : ℝ, x₂ ≤ x → ∀ b : Side, 4 ∣ b.val →
    100 * (Real.log x)^2 ≤ (b.val : ℝ) → (b.val : ℝ) ≤ C * (Real.log x)^A →
    ∀ R : Rep (groupe Om) b, LevelZero st θ x R → ContratAt st x ε b R

/-- The common factor is not too small. -/
lemma facteur_min : ∃ c₀ : ℝ, 0 < c₀ ∧ ∀ b : Side, 2 ≤ b.val → Real.exp (-(c₀ * (b.val:ℝ)^4)) ≤ facteur b := by
  have hm : 0 < massK Om := by
    unfold massK
    refine ENNReal.toNNReal_pos ?_ (measure_ne_top _ _)
    exact ((open_K Om).measure_pos (groupe Om).probHaar ⟨1, (K Om).one_mem⟩).ne'
  have hm' : (0:ℝ) < massK Om := by exact_mod_cast hm
  refine ⟨4 * |Real.log (massK Om)| + 1, by positivity, fun b hb => ?_⟩
  have h1 : (1:ℝ) ≤ orbits Om b := by
    have : 0 < orbits Om b := by
      unfold orbits
      refine Finset.card_pos.mpr ⟨fun e => cls Om (seam b (0 : Axis → Fin3 Om) e), ?_⟩
      have h := seam_flats (n := b) (0 : Axis → Fin3 Om) hb
      have h1 : (fun i => cls Om ((0 : Axis → Fin3 Om) i)) = 1 := funext fun i => cls_zero Om
      rw [h1] at h
      simpa using h
    exact_mod_cast this
  have h2 : Fintype.card (Edge (Site b)) = 4 * b.val^4 := by
    rw [Fintype.card_prod, site_card, Fintype.card_fin]; ring
  have h3 : (massK Om : ℝ) ^ Fintype.card (Edge (Site b)) = Real.exp ((4 * (b.val:ℝ)^4) * Real.log (massK Om)) := by
    rw [h2, ← Real.exp_log (pow_pos hm' _), Real.log_pow]; push_cast; rfl
  unfold facteur
  calc Real.exp (-((4 * |Real.log (massK Om)| + 1) * (b.val:ℝ)^4)) ≤ Real.exp ((4 * (b.val:ℝ)^4) * Real.log (massK Om)) := by
        apply Real.exp_le_exp.mpr
        have h4 := neg_abs_le (Real.log (massK Om : ℝ))
        have h5 : 0 ≤ (b.val:ℝ)^4 := by positivity
        nlinarith
    _ = 1 * (massK Om : ℝ) ^ Fintype.card (Edge (Site b)) := by rw [h3, one_mul]
    _ ≤ _ := mul_le_mul_of_nonneg_right h1 (by positivity)
end YM.Copies
