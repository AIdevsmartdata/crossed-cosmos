/- Adapted from YM.Copies.L7.ChampCanaux for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampGauss
import NuitHistoireChampRangs
import YM.Copies.L7.DeveloppementRangs

/-!
The row series and their 384 orientations give a real matrix on twisted 2-forms. We compute its symbol and the normalization of the four classes for every positive side length.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre.Dev
open YM.Copies.L7.Dev
open YM.Lattice YM.Wilson YM.RG
open Matrix
open scoped Matrix

variable {T : Box} {b m : ℕ} {w C : ℝ} {row : Rangs}

def canalT (hw : 0 < w) (hrow : ∀ q, Budget row w C q) (σ : Signed) : RowT where
  shift := shift row σ
  input := input row σ
  coeff := coeff row σ
  summable := fun q => coeff_summable hw (hrow q) σ

def matriceT (T : Box) (b m : ℕ) (c : ℝ)
    (hw : 0 < w) (hrow : ∀ q, Budget row w C q) :=
  rangsMatT T b m c (canalT hw hrow)

theorem canal_symbolT (T : Box) (hb : 0 < b) (hm : 0 < m) (c : ℝ)
    (hw : 0 < w) (hrow : ∀ q, Budget row w C q) :
    HasSymbolT (matriceT T b m c hw hrow) (symbol c row) :=
  rangs_symbolT T hb hm c (canalT hw hrow)

theorem canal_gaussianT (T : Box) (hb : 0 < b) (hm : 0 < m) (c : ℝ)
    (hw : 0 < w) (hrow : ∀ q, Budget row w C q)
    {ρ D a : ℝ} (hQ : Admissible (symbol c row) ρ D a) (β : ℝ) :
    let V := (vol T b m : ℝ)
    let W := Real.log (2 * Real.pi ^ 2)
    let z := Real.log (2 * Real.pi / β)
    4 * (Real.exp (-4*V*W + (12*V/2)*z -
      (1/2)*Real.log (gaugeBT (matriceT T b m c hw hrow)).det) /
      (2 * Real.exp (-V*W + (3*V/2)*z - (1/2)*Real.log (L0T T b m).det))) =
    principal (symbol c row) T b m β :=
  four_classesT hb hm (canal_symbolT T hb hm c hw hrow) hQ β

#print axioms YM.Copies.L7.Carre.Dev.canal_symbolT
#print axioms YM.Copies.L7.Carre.Dev.canal_gaussianT
end YM.Copies.L7.Carre.Dev
