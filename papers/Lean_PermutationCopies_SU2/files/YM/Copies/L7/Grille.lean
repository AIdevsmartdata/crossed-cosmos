import YM.Copies.L7.Interfaces
import YM.Copies.L7.Symbole
import YM.Copies.L7.LogDet

/-!
Le triplement des deux boîtes de `Interfaces`, couleur par couleur.
L'indice 3 est parcouru à pas entier sur la boîte longue et à pas triple
sur la courte. Les deux demi-décalages restent dans les indices transverses.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7
open Finset
open _root_.L7

abbrev TransverseMode (b m : ℕ) := Fin b × Fin b × Fin (3*m*b)

def transverse {b m : ℕ} (a : Colour) (p : TransverseMode b m) : Mom :=
  ![2 * Real.pi * ((p.1.val : ℝ) + halfShift a 0) / b,
    2 * Real.pi * ((p.2.1.val : ℝ) + halfShift a 1) / b,
    2 * Real.pi * (p.2.2.val : ℝ) / (3*m*b : ℕ), 0]

def mesh (n : ℕ) : ℝ := 2 * Real.pi / (3*n : ℕ)

def gridLine {b m : ℕ} (a : Colour) (p : TransverseMode b m) (f : Mom → ℝ) (t : ℝ) : ℝ :=
  f (ldSlice (transverse a p) t)

/-- Décomposition du produit dépendant des quatre fréquences. -/
def splitMode (T : Box) (b m : ℕ) :
    Mode T b m ≃ TransverseMode b m × Fin (side T b m 3) where
  toFun l := ((l 0, l 1, l 2), l 3)
  invFun x := Fin.cases x.1.1 (Fin.cases x.1.2.1
    (Fin.cases x.1.2.2 (Fin.cases x.2 (fun i => Fin.elim0 i))))
  left_inv l := by funext i; fin_cases i <;> rfl
  right_inv x := by rfl

theorem momentum_split (T : Box) (b m : ℕ) (a : Colour)
    (p : TransverseMode b m) (i : Fin (side T b m 3)) :
    momentum (T := T) (b := b) (m := m) a ((splitMode T b m).symm (p,i)) =
      ldSlice (transverse a p) ((i.val : ℝ) * (2 * Real.pi / side T b m 3)) := by
  funext j
  fin_cases j
  · rfl
  · rfl
  · change 2 * Real.pi * ((p.2.2.val : ℝ) + 0) / (3*m*b : ℕ) = _
    rw [add_zero]; rfl
  · change 2 * Real.pi * ((i.val : ℝ) + 0) / side T b m 3 = i.val * _
    ring

theorem modeSum_grid (T : Box) (b m : ℕ) (f : Mom → ℝ) :
    modeSum T b m f = ∑ a : Colour, ∑ p : TransverseMode b m,
      ∑ i ∈ range (side T b m 3), grid (gridLine a p f) 0 (2 * Real.pi / side T b m 3) i := by
  unfold modeSum
  refine sum_congr rfl fun a _ => ?_
  rw [← Equiv.sum_comp (splitMode T b m).symm, Fintype.sum_prod_type]
  refine sum_congr rfl fun p _ => ?_
  rw [← Fin.sum_univ_eq_sum_range]
  refine sum_congr rfl fun i _ => ?_
  rw [momentum_split]
  simp only [grid, zero_add, gridLine]

private theorem mesh_short (n : ℕ) : 2 * Real.pi / n = 3 * mesh n := by
  unfold mesh
  push_cast
  ring

private theorem grid_cycle (n : ℕ) (g : ℝ → ℝ) :
    3 * (∑ i ∈ range n, grid g 0 (2 * Real.pi / n) i) -
      (∑ i ∈ range (3*n), grid g 0 (mesh n) i) = cycle n (grid g 0 (mesh n)) := by
  let u := grid g 0 (mesh n)
  have he : grid g 0 (2 * Real.pi / n) = fun i => u (3*i) := by
    funext i
    dsimp [u, grid]
    rw [mesh_short]
    push_cast
    ring_nf
  have hsum (r : ℕ) :
      ∑ i ∈ range (3*r), u i = ∑ j ∈ range r, (u (3*j) + u (3*j+1) + u (3*j+2)) := by
    induction r with
    | zero => simp
    | succ r ih =>
      rw [Nat.mul_succ, sum_range_succ, sum_range_succ, sum_range_succ, ih, sum_range_succ]
      ring
  rw [he, hsum n, mul_sum, ← sum_sub_distrib]
  exact sum_congr rfl fun i _ => by dsimp [u]; ring

/-- Identité algébrique exacte, valable sans hypothèse sur le symbole. -/
theorem triple_grid (b m : ℕ) (f : Mom → ℝ) :
    triple b m f = ∑ a : Colour, ∑ p : TransverseMode b m,
      cycle (m*b) (grid (gridLine a p f) 0 (mesh (m*b))) := by
  unfold triple
  rw [modeSum_grid, modeSum_grid, mul_sum, ← sum_sub_distrib]
  refine sum_congr rfl fun a _ => ?_
  rw [mul_sum, ← sum_sub_distrib]
  refine sum_congr rfl fun p _ => ?_
  rw [show side .short b m 3 = m*b from rfl, show side .long b m 3 = 3*(m*b) from Nat.mul_assoc ..]
  exact grid_cycle _ _

private theorem modeSum_relative (T : Box) (b m : ℕ) (Q : Symbol) :
    modeSum T b m (relativeLog Q) = -2 * (modeSum T b m (ell Q) -
      modeSum T b m (fun k => - Real.log (lam k))) := by
  unfold modeSum
  rw [← sum_sub_distrib, mul_sum]
  refine sum_congr rfl fun a _ => ?_
  rw [← sum_sub_distrib, mul_sum]
  refine sum_congr rfl fun l _ => ?_
  unfold relativeLog ell
  ring

theorem y_sub_wilson_grid (b m : ℕ) (Q : Symbol) :
    -2 * (y Q b m - yWilson b m) = ∑ a : Colour, ∑ p : TransverseMode b m,
      cycle (m*b) (grid (gridLine a p (relativeLog Q)) 0 (mesh (m*b))) := by
  rw [← triple_grid]
  unfold y yWilson triple
  rw [modeSum_relative, modeSum_relative]
  ring

/-- Application du repliement d'ordre six au log-déterminant relatif.
L'hypothèse analytique porte seulement sur les fenêtres de la grande grille. -/
theorem y_sub_wilson_grid_bound {b m : ℕ} (hb : 0 < b) (hm : 0 < m)
    {σ C c : ℝ} {Q : Symbol} (hQ : Admissible Q σ C c)
    (M : Colour → TransverseMode b m → ℕ → ℝ)
    (hd : ∀ a p, ∀ j < 6, Differentiable ℝ
      (iteratedDeriv j (gridLine (b := b) (m := m) a p (relativeLog Q))))
    (hM : ∀ a p, ∀ i < 3*(m*b), ∀ t ∈ Set.Icc (i * mesh (m*b)) (i * mesh (m*b) + 6 * mesh (m*b)),
      |iteratedDeriv 6 (gridLine a p (relativeLog Q)) t| ≤ M a p i) :
    54 * |y Q b m - yWilson b m| ≤
      mesh (m*b)^6 * ∑ a : Colour, ∑ p : TransverseMode b m, ∑ i ∈ range (m*b),
        (2 * M a p (3*i) + M a p (3*i+1) + M a p (3*i+2)) := by
  have hh : 0 < mesh (m*b) := by unfold mesh; positivity
  have hp (a : Colour) (p : TransverseMode b m) :
      Function.Periodic (gridLine a p (relativeLog Q)) ((↑(3*(m*b)) : ℝ) * mesh (m*b)) := by
    rw [show (↑(3*(m*b)) : ℝ) * mesh (m*b) = 2 * Real.pi by unfold mesh; field_simp]
    exact ld_relative_periodic (Q := Q) hQ.periodic (transverse a p)
  rw [show 54 * |y Q b m - yWilson b m| = 27 * |-2 * (y Q b m - yWilson b m)| by
        rw [abs_mul]; norm_num; ring, y_sub_wilson_grid]
  refine (mul_le_mul_of_nonneg_left (abs_sum_le_sum_abs _ _) (by norm_num : (0:ℝ) ≤ 27)).trans ?_
  rw [mul_sum, mul_sum]
  refine sum_le_sum fun a _ => ?_
  refine (mul_le_mul_of_nonneg_left (abs_sum_le_sum_abs _ _) (by norm_num : (0:ℝ) ≤ 27)).trans ?_
  rw [mul_sum, mul_sum]
  refine sum_le_sum fun p _ => ?_
  exact cycle_grid_bound _ 0 hh (hp a p) (M a p) (hd a p) (by simpa only [zero_add] using hM a p)

#print axioms YM.Copies.L7.y_sub_wilson_grid_bound

#print axioms YM.Copies.L7.triple_grid
#print axioms YM.Copies.L7.y_sub_wilson_grid

end YM.Copies.L7
