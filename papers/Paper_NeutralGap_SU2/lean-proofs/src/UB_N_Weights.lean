import UB_N_Linear
import UB_N_Axes

/-!
The classification for the original 64 coefficients, prior to
combining numerical traces. Each argument of a weight is a pair of
opposite twist bits, ordered by incidence with the initial time axis.
-/
noncomputable section
namespace Neutral.Walsh

def weight (a : Letter) (i : K) : ℝ :=
  match a with
  | .P => if i = o then 1 else 0
  | .B => 1 / 2
  | .D => if i = (true,true) then -1 / 2 else 1 / 2

def weights (a b c : Letter) : Table :=
  fun i j k => weight a i * weight b j * weight c k

theorem W_weight (a : Letter) : W (weight a) = line a := by
  funext x
  rcases x with ⟨i,j⟩
  cases a <;> cases i <;> cases j <;> norm_num [weight, W, sgn, line, o, pt]

theorem sectors_weights (a b c : Letter) : sectors (weights a b c) = table a b c := by
  unfold weights table
  rw [sectors_prod, W_weight, W_weight, W_weight]

/-- Positivity and vacuum normalization in all four cuts, and the nine
integer entries in the initial cut, characterize the three-letter products. -/
theorem classify_weights (d : Table) :
    fourCuts d ↔ ∃ a b c : Letter, d = weights a b c := by
  rw [fourCuts_iff, classification]
  constructor
  · rintro ⟨a, b, c, h⟩
    exact ⟨a, b, c, sectors_injective (h.trans (sectors_weights a b c).symm)⟩
  · rintro ⟨a, b, c, rfl⟩
    exact ⟨a, b, c, sectors_weights a b c⟩

theorem card_weights : Nat.card {d : Table // fourCuts d} = 27 := by
  let F : {d : Table // fourCuts d} → {A : Table // Good A} :=
    fun d => ⟨sectors d.val, (fourCuts_iff d.val).mp d.property⟩
  have hi : Function.Injective F := by
    intro d d' h
    exact Subtype.ext (sectors_injective (congrArg Subtype.val h))
  have hs : Function.Surjective F := by
    rintro ⟨A,h⟩
    obtain ⟨a,b,c,rfl⟩ := (classification A).mp h
    have hw : fourCuts (weights a b c) :=
      (classify_weights _).mpr ⟨a,b,c,rfl⟩
    exact ⟨⟨weights a b c, hw⟩, Subtype.ext (sectors_weights a b c)⟩
  exact (Nat.card_congr (Equiv.ofBijective F ⟨hi, hs⟩)).trans card_good

theorem weight_swap (a : Letter) (i : K) : weight a i.swap = weight a i := by
  rcases i with ⟨x,y⟩
  cases a <;> cases x <;> cases y <;> norm_num [weight, o]

theorem weights_symmetric (d : Table) (h : fourCuts d) :
    flip₁ d = d ∧ flip₂ d = d ∧ flip₃ d = d := by
  obtain ⟨a,b,c,rfl⟩ := (classify_weights d).mp h
  refine ⟨?_, ?_, ?_⟩ <;> funext i j k <;>
    simp only [flip₁, flip₂, flip₃, weights, weight_swap]

theorem eight_sectors (d : Table) (h : fourCuts d) :
    (∀ x y z, sectors d x y z = 0 ∨ sectors d x y z = 1) ∧
    (∑ x, ∑ y, ∑ z, sectors d x y z) = 8 := by
  obtain ⟨a,b,c,rfl⟩ := (classify_weights d).mp h
  rw [sectors_weights]
  refine ⟨table_binary a b c, ?_⟩
  simp only [table, ← Finset.mul_sum, ← Finset.sum_mul, sum_line]
  norm_num

#print axioms classify_weights
#print axioms card_weights
#print axioms eight_sectors
end Neutral.Walsh
