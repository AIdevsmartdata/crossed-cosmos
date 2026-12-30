/- Adapted from YM.Copies.L7.DeveloppementChamp for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireDeveloppementPauli

/-!
Reindexing the quaternion fields of the Laplace chart into the matrices of the formal statement commutes with gauge transformations and the chart. The two seam signs lift to gauge transformations on the cover.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre.Dev
open YM.Copies.L7.Dev

open YM.Lattice YM.Wilson YM.RG
open scoped Matrix.Norms.Frobenius Quaternion
open PlanLean2 hiding Site
open ChartRepresentation

variable {T : Box} {b m : ℕ} [∀ i, NeZero (side T b m i)]
  {row : Rangs} {w C Λ ρ R : ℝ} {J : Gauge} {P : PathData J} {p : Clip}

def matrixCoordsT (a : Tangent1T T b m) : ChartSpace (Lien (side T b m)) :=
  WithLp.toLp 2 fun e => a ((edgeEquivT T b m).symm e.1,e.2)

@[simp] theorem matrixCoordsT_apply (a : Tangent1T T b m) (x : SiteT T b m)
    (i : Dir) (j : Colour) : matrixCoordsT a ((offsetT T b m x,i),j) = a ((x,i),j) := by
  change a ((edgeEquivT T b m).symm (edgeEquivT T b m (x,i)),j) = _
  rw [Equiv.symm_apply_apply]

theorem matrixCoordsT_norm (a : Tangent1T T b m) : ‖matrixCoordsT a‖ = ‖a‖ := by
  rw [← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _), chartSpace_norm, chartSpace_norm]
  exact Equiv.sum_comp (edgeEquivT T b m).symm (fun e => ‖chartTuple a e‖ ^ 2)

theorem matrixT_near (a : Tangent1T T b m) :
    matrixT (nearT (magneticT T b m) a) = near (background (side T b m)) (matrixCoordsT a) := by
  rw [← matrixT_magnetic]
  funext e
  exact map_mul su (chartGauge a ((edgeEquivT T b m).symm e)) _

theorem forme_nearT (hb : P.Bounds p w C Λ) (a : Tangent1T T b m)
    (ha : ‖a‖ ≤ R) (hR : R < 1) :
    |forme p.direct P.row false (side T b m) (matrixT (nearT (magneticT T b m) a)) -
      quadratic p.direct P.row (side T b m)
        (shifted (YM.Copies.L7.Dev.twist (side T b m)) (matrixCoordsT a))| ≤
      (vol T b m : ℝ) * cubic p.direct C w * (2*R)^3 := by
  have hc : Fintype.card (PlanLean2.Site (side T b m)) = vol T b m :=
    (Fintype.card_congr (offsetT T b m)).symm.trans (card_siteT T b m)
  rw [matrixT_near, ← hc]
  exact background_expansion hb _ (by rwa [matrixCoordsT_norm]) hR

theorem sain_nearT (a : Tangent1T T b m) (ha : ‖a‖ ≤ ρ/8) (hρ : ρ/8 < 1) :
    matrixT (nearT (magneticT T b m) a) ∈ Sain false (side T b m) ρ := by
  rw [matrixT_near]
  refine near_sain _ (fun i => ?_) hρ
  have he := Finset.single_le_sum (f := fun j => ‖chartTuple (matrixCoordsT a) j‖ ^ 2)
    (fun j _ => sq_nonneg _) (Finset.mem_univ i)
  rw [← chartSpace_norm, matrixCoordsT_norm] at he
  exact ((sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp he).trans ha

def gaugeLiftT (g : GaugeT T b m) (z : Cover) : S.El :=
  su (g ((offsetT T b m).symm (modulo (side T b m) z)))

theorem relief_actT (g : GaugeT T b m) (U : ChampT T b m) :
    relief false (side T b m) (matrixT (actT g U)) =
      Lattice.gauge (gaugeLiftT g) (relief false (side T b m) (matrixT U)) := by
  funext e
  obtain ⟨z,i⟩ := e
  obtain ⟨x,hx⟩ := (offsetT T b m).surjective (modulo (side T b m) z)
  have he : modulo (side T b m) (z + step i) = offsetT T b m (stepT i x) := by
    rw [offsetT_step,hx]
    funext j
    by_cases h : j=i
    · subst j; simp [modulo]
    · simp [modulo,h]
  simp only [Lattice.gauge, relief, gaugeLiftT, he, ← hx, Equiv.symm_apply_apply, matrixT_apply]
  change el _ * su (g x * U (x,i) * (g (stepT i x))⁻¹) =
    su (g x) * (el _ * su (U (x,i))) * (su (g (stepT i x)))⁻¹
  rw [map_mul,map_mul,map_inv,← mul_assoc,← mul_assoc,el_comm]
  simp only [mul_assoc]

theorem forme_actT (hw : 0 < w) (hb : ∀ q, Budget row w C q)
    (g : GaugeT T b m) (U : ChampT T b m) (c : ℝ) :
    forme c row false (side T b m) (matrixT (actT g U)) =
      forme c row false (side T b m) (matrixT U) :=
  formes_eq hw hb (relief_actT g U) c

theorem sain_actT (g : GaugeT T b m) (U : ChampT T b m) (ρ : ℝ) :
    matrixT (actT g U) ∈ Sain false (side T b m) ρ ↔ matrixT U ∈ Sain false (side T b m) ρ :=
  sain_iff (relief_actT g U) ρ

theorem su_longSignT (j : Bool) : su (longSignT j) = if j then negOne else 1 := by
  cases j
  · exact map_one su
  · apply S.mat_injective
    change mat (-1 : ℍ[ℝ]) = S.mat negOne
    rw [mat_negOne]
    change mat (-1 : ℍ[ℝ]) = -(1 : Matrix (Fin 2) (Fin 2) ℂ)
    rw [← mat_one]
    ext i k
    fin_cases i <;> fin_cases k <;> apply Complex.ext <;> simp [mat]

def flipT (L : Fin 4 → ℕ) (j : Bool) (i : Dir) (V : Lien L → S.El) :=
  if j then centre L i * V else V

theorem matrixT_seam (j : Bool × Bool) (U : ChampT T b m) :
    matrixT (U * seamT T b m j) =
      flipT (side T b m) j.1 2 (flipT (side T b m) j.2 3 (matrixT U)) := by
  have hm : U * seamT T b m j = seamT T b m j * U :=
    funext fun e => (seamT_central j e (U e)).symm
  rw [hm]
  funext e
  rcases e with ⟨y,i⟩
  obtain ⟨x,rfl⟩ := (offsetT T b m).surjective y
  have he (k : Bool) (d : Dir) (V : Lien (side T b m) → S.El) :
      flipT (side T b m) k d V (offsetT T b m x,i) =
      (if i = d ∧ (x d).val + 1 = side T b m d then su (longSignT k) else 1) *
        V (offsetT T b m x,i) := by
    cases k <;> simp [flipT,centre,offsetT_corner,su_longSignT]
  rw [he, he, matrixT_apply, matrixT_apply, Pi.mul_apply, map_mul]
  change su (seamT T b m j (x,i)) * _ = _
  fin_cases i <;> simp [seamT, apply_ite] <;> split <;> simp_all

theorem forme_flipT (hw : 0 < w) (hb : ∀ q, Budget row w C q)
    (j : Bool) (i : Dir) (V : Lien (side T b m) → S.El) (c : ℝ) :
    forme c row false (side T b m) (flipT (side T b m) j i V) =
      forme c row false (side T b m) V := by
  cases j
  · rfl
  · exact formes_eq hw hb (centre_relief false V i) c

theorem sain_flipT (j : Bool) (i : Dir) (V : Lien (side T b m) → S.El) (ρ : ℝ) :
    flipT (side T b m) j i V ∈ Sain false (side T b m) ρ ↔ V ∈ Sain false (side T b m) ρ := by
  cases j
  · rfl
  · exact sain_iff (centre_relief false V i) ρ

theorem forme_seamT (hw : 0 < w) (hb : ∀ q, Budget row w C q)
    (j : Bool × Bool) (U : ChampT T b m) (c : ℝ) :
    forme c row false (side T b m) (matrixT (U * seamT T b m j)) =
      forme c row false (side T b m) (matrixT U) := by
  rw [matrixT_seam,forme_flipT hw hb,forme_flipT hw hb]

theorem sain_seamT (j : Bool × Bool) (U : ChampT T b m) (ρ : ℝ) :
    matrixT (U * seamT T b m j) ∈ Sain false (side T b m) ρ ↔
      matrixT U ∈ Sain false (side T b m) ρ := by
  rw [matrixT_seam]
  exact (sain_flipT (T := T) (b := b) (m := m) j.1 2 _ ρ).trans
    (sain_flipT (T := T) (b := b) (m := m) j.2 3 (matrixT U) ρ)

#print axioms forme_nearT
#print axioms sain_nearT
#print axioms forme_actT
#print axioms sain_actT
#print axioms forme_seamT
#print axioms sain_seamT

end YM.Copies.L7.Carre.Dev
