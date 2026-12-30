import NuitDisqueTore
import NuitDisqueFaces

/-!
Numerical input to the chessboard estimate. The number of cells per
axis is 2m. The full tube cost, excess action and gas allowance are
divided by the total number of cells before any error is charged.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Disk.Chess.Torus
open scoped Matrix.Norms.Frobenius
abbrev mesh (H : YM.RG.History G81) (h : ℕ) := Face (Per (H.S.side h 0))
abbrev Cells (m : ℕ) := Grid (Fin 4) m

def budget {n : Side} (Q : Rep G81 n) (A Λ δ w t u : ℝ) (m : ℕ) [NeZero (m+m)] : ℝ :=
  (Faces.excess Q A Λ δ w + Faces.tubeCost Q A Λ δ t) / Fintype.card (Cells m)
    - Q.beta * (Q.clip.linear * u^2)

end Disk.Engine
