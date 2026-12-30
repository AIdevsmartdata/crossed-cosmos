import NuitBande
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
variable {X U : Type} {r s n : ℕ}

def cat (F : Read X U r) (G : Read X U s) : Read X U (r+s) :=
  fun x u => F (fun i => x ⟨i.val,by omega⟩) (fun i => u ⟨i.val,by omega⟩) *
             G (fun i => x ⟨r+i.val,by omega⟩) (fun i => u ⟨r+i.val,by omega⟩)

def close (F : Read X U (n+1)) (z : Fin (n+1) → X × U) :=
  F (Fin.snoc (fun i => (z i).1) (z 0).1) (fun i => (z i).2)

def ring (a : X → U → X → ℝ) (z : Fin n → X × U) :=
  ∏ t, a (z t).1 (z t).2 (z (finRotate n t)).1

def front {w v : ℕ} (h : w < v) (F : Read X U w) (z : Fin v → X × U) :=
  F (fun i => (z ⟨i.val,by omega⟩).1) (fun i => (z ⟨i.val,by omega⟩).2)

def rear [Inv U] {w v : ℕ} [NeZero v] (h : w < v) (F : Read X U w)
    (z : Fin v → X × U) :=
  F (fun i => (z (-⟨i.val,by omega⟩)).1)
    (fun i => (z (-⟨i.val+1,by omega⟩)).2⁻¹)

end Tension.Strip.Path
