import UB_N_Walsh

/-!
The input table d labels each pair by its incident and spatial bits.
Exchanging the roles of the bits in two pairs changes the time direction.
-/
noncomputable section
namespace Neutral.Walsh

def sgn (q : Bool) : ℝ := if q then -1 else 1

def W (f : K → ℝ) (x : K) : ℝ := f (false,x.1) + sgn x.2 * f (true,x.1)

def sectors (d : Table) (x y z : K) : ℝ :=
  W (fun i => W (fun j => W (d i j) z) y) x

def flip₁ (d : Table) : Table := fun i j k => d i.swap j k
def flip₂ (d : Table) : Table := fun i j k => d i j.swap k
def flip₃ (d : Table) : Table := fun i j k => d i j k.swap

def normalized (A : Table) : Prop := (∀ x y z, 0 ≤ A x y z) ∧ A o o o = 1

def fourCuts (d : Table) : Prop :=
  normalized (sectors d) ∧ normalized (sectors (flip₂ (flip₃ d))) ∧
  normalized (sectors (flip₁ (flip₃ d))) ∧ normalized (sectors (flip₁ (flip₂ d))) ∧
  (∀ x, ∃ n : ℤ, sectors d x o o = (n:ℝ)) ∧
  (∀ y, ∃ n : ℤ, sectors d o y o = (n:ℝ)) ∧
  (∀ z, ∃ n : ℤ, sectors d o o z = (n:ℝ))

theorem W_swap (f : K → ℝ) (x : K) :
    W (fun i => f i.swap) x = H (W f) x := by
  rcases x with ⟨i,j⟩
  cases i <;> cases j <;>
    simp [W, H, K, chi, sgn, Fintype.sum_prod_type, Fintype.sum_bool] <;> ring

private theorem H_W (f : Block) (x y : K) :
    H (fun v => W (fun u => f u v) x) y = W (fun u => H (f u) y) x := by
  simp only [W, H, K, Fintype.sum_prod_type, Fintype.sum_bool]
  ring

theorem flip₁_sectors (d : Table) (x y z : K) :
    sectors (flip₁ d) x y z = H (fun u => sectors d u y z) x :=
  W_swap (fun i => W (fun j => W (d i j) z) y) x

theorem flip₂_sectors (d : Table) (x y z : K) :
    sectors (flip₂ d) x y z = H (fun v => sectors d x v z) y := by
  unfold sectors flip₂
  rw [H_W (fun i v => W (fun j => W (d i j) z) v) x y]
  congr 1
  funext i
  exact W_swap (fun j => W (d i j) z) y

theorem flip₃_sectors (d : Table) (x y z : K) :
    sectors (flip₃ d) x y z = H (fun w => sectors d x y w) z := by
  unfold sectors flip₃
  rw [H_W (fun i w => W (fun j => W (d i j) w) y) x z]
  congr 1
  funext i
  rw [H_W (fun j w => W (d i j) w) y z]
  congr 1
  funext j
  exact W_swap (d i j) z

theorem cut₁ (d : Table) (x y z : K) :
    sectors (flip₂ (flip₃ d)) x y z = rot (sectors d x) y z := by
  rw [flip₂_sectors, rot_H]
  simp_rw [flip₃_sectors]

theorem cut₂ (d : Table) (x y z : K) :
    sectors (flip₁ (flip₃ d)) x y z = rot (fun u w => sectors d u y w) x z := by
  rw [flip₁_sectors, rot_H]
  simp_rw [flip₃_sectors]

theorem cut₃ (d : Table) (x y z : K) :
    sectors (flip₁ (flip₂ d)) x y z = rot (fun u v => sectors d u v z) x y := by
  rw [flip₁_sectors, rot_H]
  simp_rw [flip₂_sectors]

theorem fourCuts_iff (d : Table) : fourCuts d ↔ Good (sectors d) := by
  simp only [fourCuts, normalized, cut₁, cut₂, cut₃]
  constructor
  · rintro ⟨⟨hn, hv⟩, ⟨p₁, v₁⟩, ⟨p₂, v₂⟩, ⟨p₃, v₃⟩, i₁, i₂, i₃⟩
    exact ⟨hn, hv, p₁, (fun y x z => p₂ x y z), (fun z x y => p₃ x y z),
      v₁, v₂, v₃, i₁, i₂, i₃⟩
  · intro h
    exact ⟨⟨h.nonneg, h.vac⟩, ⟨h.p1, h.v1⟩, ⟨fun x y z => h.p2 y x z, h.v2⟩,
      ⟨fun x y z => h.p3 z x y, h.v3⟩, h.i1, h.i2, h.i3⟩

#print axioms fourCuts_iff
end Neutral.Walsh
