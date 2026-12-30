/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
The first lemma adapts OpenAI's YM/Slice/Resident.lean, flippedCrop,
to two different initial times. It uses the same link convention.
-/
import YM.Slice.Resident
import YM.Extraction.Banks

set_option autoImplicit false
noncomputable section
namespace YM.OSGap
open Lattice Wilson Cells Slice Extraction
open scoped Matrix.Norms.Frobenius
variable {G : Gauge} {l : Side} {a : Axis}

lemma crop_return (K : Cut l) (t s : Per l) (m : ℕ)
    (h : level K t = s + ((m+1 : ℕ) : Per l)) (U : Config G l) :
    crop K.pos t m (leaves K.pos (K.pullC G U)) =
      reverseF (crop K.pos s m (leaves K.pos U)) := by
  have hp : U = chain K.pos (leaves K.pos U) := ((slice K.pos).left_inv _).symm
  set V := leaves K.pos U
  have hv : leaves K.pos (K.pullC G U) = opposite K V := by
    conv_lhs => rw [hp, mirrors]
    exact (slice K.pos).apply_symm_apply _
  have hs (i : ℕ) : level K (t+i) = s + ((m+1 : ℕ) : Per l) - i := by
    rw [← h]
    unfold level
    abel
  rw [hv]
  apply Prod.ext
  · ext1 i
    have hi := i.isLt
    simp [crop, opposite, reverseF, hs, Nat.cast_sub (by omega : i.val ≤ m+1), add_sub_assoc]
  · ext1 i
    have hi := i.isLt
    simp [crop, opposite, reverseF, hs, Nat.cast_sub (by omega : i.val ≤ m), add_sub_assoc]
    ring_nf

lemma brick_return (K : Cut l) (B : Brick K.pos G l) (t s : Per l)
    (h : level K t = s + (B.width : Per l)) (U : Config G l) :
    B.reflect.value s U = star (B.value t (K.pullC G U)) := by
  unfold Brick.value
  rw [crop_return K t s B.joints h U]
  rfl

lemma brick_reflect (C : Family G) (j p : ℕ) (B : Brick timeAxis G (C.side j p))
    (U : Config G (C.side j p)) :
    B.reflect.value (-(B.width : Per (C.side j p))) U =
      star (B.value 0 ((Banks.plane C j p timeAxis).pullC G U)) := by
  apply brick_return (Banks.plane C j p timeAxis) B 0
  simp [level, Banks.plane, Kind.shift]

lemma brick_translate (B : Brick a G l) (s : Per l) (U : Config G l) :
    B.value s U = B.value 0 (translate (Time.offset a s) U) := by
  rw [Time.translation, zero_add]

#print axioms brick_reflect
#print axioms brick_translate
end YM.OSGap
