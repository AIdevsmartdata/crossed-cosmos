import NuitDisqueCoordonnees
import NuitDisqueTangente

/-!
Axis order in the six plaquettes of the oriented cell.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
set_option maxHeartbeats 450000
open Sample

abbrev Orient := {p : Fin 4 × Fin 4 // p.1 < p.2}

def value (f : ℝ) (r : Fin 4 → ℝ) (q : Fin 4 → Q) (p : Orient) :=
  tensor f (r p.val.1) (r p.val.2) (q p.val.1) (q p.val.2)

lemma orient_sum (g : Fin 4 → Fin 4 → ℝ) :
    (∑ p : Orient, g p.val.1 p.val.2) = g 0 1 + (g 0 3 + g 0 2) +
      (g 1 3 + g 1 2) + g 2 3 := by
  let a : Fin 6 → Orient := ![⟨(0,1),by decide⟩,⟨(0,3),by decide⟩,⟨(0,2),by decide⟩,
    ⟨(1,3),by decide⟩,⟨(1,2),by decide⟩,⟨(2,3),by decide⟩]
  have h : Function.Bijective a := by
    change (∀ x y, a x = a y → x = y) ∧ (∀ y, ∃ x, a x = y)
    unfold a
    decide
  rw [← Equiv.sum_comp (Equiv.ofBijective a h)]
  simp [Fin.sum_univ_succ,a]
  ring

lemma tensor_swap (f r s : ℝ) (p q : Q) : tensor f r s p q = -tensor f s r q p := by
  unfold tensor
  module

def Model.cell (M : Model Space) (x : Space) (d : ℝ) (p : Orient) :=
  M.sample x (direction p.val.1) (direction p.val.2) d

structure Model.Regular (M : Model Space) (c : Space → ℝ) (x : Space) : Prop where
  continuous : ContinuousAt c x
  jets : ∃ (r : Fin 4 → ℝ) (q : Fin 4 → Q),
    (∀ i, M.Jet x (direction i) (r i) (q i)) ∧
    ∑ p : Orient, ‖value (M.f x) r q p‖^2 = c x

#print axioms orient_sum
end Disk.Quat
