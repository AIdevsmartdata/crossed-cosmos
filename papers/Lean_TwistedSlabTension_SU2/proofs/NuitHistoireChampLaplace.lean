/- Adapted from YM.Copies.L7.ChampLaplace for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampSain
import NuitHistoireDeveloppementChamp
import YM.Copies.L7.DeveloppementSymbole
import NuitHistoireChampQuadratique
import NuitHistoireChampReference

/-!
The expansion of the actual rows gives Laplace bounds for the integrals in the statement at both widths.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre.Dev
open YM.Copies.L7.Dev

open YM.Lattice YM.Wilson YM.RG
open scoped Matrix
open MeasureTheory

variable {T : Box} {b m : ℕ} [∀ i, NeZero (side T b m i)]
  {J : Gauge} {P : PathData J} {p : Clip} {w C Λ : ℝ}

theorem edge_coordsT (a : Tangent1T T b m) :
    edgeReadT T b m (matrixCoordsT a) = a.ofLp := by
  funext e
  exact matrixCoordsT_apply a e.1.1 e.1.2 e.2

theorem finite_laplaceT
    [NeZero b] [NeZero (m*b)] [NeZero (widthT T b m)]
    (h₃ : b ≤ m*b) (h₄ : b ≤ widthT T b m)
    {β ρ D R H η κ M : ℝ} (hb : P.Bounds p w C Λ)
    (win : LaplaceWindowT T b m β ρ D R H η ((vol T b m : ℝ) * cubic p.direct C w * (2*R)^3) κ M)
    {q : Tangent1T T b m → ℝ} (hq : Measurable q)
    (he : ∀ a : Tangent1T T b m,
      let F := FT T b m
      let Q := matriceT T b m p.direct hb.width hb.rows
      q a = (a.ofLp ⬝ᵥ ((Fᵀ * Q * F) *ᵥ a.ofLp)) / 2)
    (hm : ∀ (c : ℝ) a, q (c • a) = c ^ 2 * q a)
    (hlim : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a ∧ modelT q a ≤ M * ‖a‖ ^ 2) :
    let G := 4 * refT β (gaugeB_T T b m β) q
    (1 - 1 / 1000 : ℝ) * G ≤ integrale β p.direct P.row false (side T b m) ρ ∧
      integrale β p.direct P.row false (side T b m) ρ ≤ (1 + 1 / 1000 : ℝ) * G := by
  have hR : R < 1 := by nlinarith [win.order, win.hsmall]
  have hr : ρ/8 < 1 := by linarith [win.inclusion]
  refine laplace_integraleT h₃ h₄ win p.quadratic_pos.le
    (fun g U => sain_actT g U ρ) (fun j U => sain_seamT j U ρ)
    (fun g U => forme_actT hb.width hb.rows g U p.direct)
    (fun j U => forme_seamT hb.width hb.rows j U p.direct)
    (fun a ha => sain_nearT a ha hr) hq ?_ hm (fun a => (hlim a).1) (fun a => (hlim a).2)
  intro a ha
  have h := forme_nearT hb a ha hR
  rw [quadratic_chartT p.direct hb.width hb.rows, edge_coordsT] at h
  rw [he]
  exact h

#print axioms finite_laplaceT

theorem principal_laplaceT
    [NeZero b] [NeZero (m*b)] [NeZero (widthT T b m)]
    (hb : 0 < b) (hm : 0 < m) (h₃ : b ≤ m*b) (h₄ : b ≤ widthT T b m)
    {β ρ D R H η : ℝ} (h : P.Bounds p w C Λ)
    (win : LaplaceWindowT T b m β ρ D R H η ((vol T b m : ℝ) * cubic p.direct C w * (2*R)^3)
      (coercivityT b p.direct) (48 * (p.direct + (Fintype.card PlaqAxes : ℝ) * C^2) + 1/2)) :
    let G := principal (symbol p.direct P.row) T b m β
    (1 - 1 / 1000 : ℝ) * G ≤ integrale β p.direct P.row false (side T b m) ρ ∧
      integrale β p.direct P.row false (side T b m) ρ ≤ (1 + 1 / 1000 : ℝ) * G := by
  let q := matriceT T b m p.direct h.width h.rows
  have hq := canal_symbolT T hb hm p.direct h.width h.rows
  have hQ := admissible h
  have hβ : 0 < β := lt_of_lt_of_le (by norm_num) win.beta
  have he := finite_laplaceT h₃ h₄ h win (faceModelT_measurable q)
    (fun _ => rfl) (faceModelT_smul q) (faceModelT_limits hb hm hq hQ)
  dsimp only
  rw [← faceModelT_ref hb hm hq hQ hβ]
  exact he

#print axioms principal_laplaceT
end YM.Copies.L7.Carre.Dev
