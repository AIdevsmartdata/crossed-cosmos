import YM.RG.PathActions

/-!
Variation estimates for a face when each oriented link changes by
a bounded chord. The estimates include the quadratic price.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Collar
open YM YM.Lattice YM.RG
set_option maxHeartbeats 850000

variable (G : Gauge)

def step (u v : G.El) := G.chord (u * v⁻¹)

lemma step_symm (u v : G.El) : step G u v = step G v u := by
  unfold step
  rw [← G.chord_inv (u*v⁻¹),mul_inv_rev,inv_inv]

lemma step_inv (u v : G.El) : step G u⁻¹ v⁻¹ = step G u v := by
  rw [step_symm G u v]
  unfold step
  rw [inv_inv, show u⁻¹ * v = u⁻¹ * (v*u⁻¹) * (u⁻¹)⁻¹ by group, G.chord_conj]

lemma step_mul (u v x y : G.El) :
    step G (u*v) (x*y) ≤ step G u x + step G v y := by
  unfold step
  rw [show (u*v)*(x*y)⁻¹ = u*(v*y⁻¹)*u⁻¹*(u*x⁻¹) by group]
  exact (G.chord_triangle _ _).trans_eq (by rw [G.chord_conj,add_comm])

lemma step_chord (u v : G.El) : G.chord u ≤ G.chord v + step G u v := by
  exact (show G.chord u = G.chord ((u*v⁻¹)*v) by simp).trans_le
    ((G.chord_triangle _ _).trans_eq (add_comm _ _))

def faceProduct (u : Fin 4 → G.El) := u 0 * u 1 * (u 2)⁻¹ * (u 3)⁻¹

lemma step_face (u v : Fin 4 → G.El) {r : ℝ} (h : ∀ i, step G (u i) (v i) ≤ r) :
    step G (faceProduct G u) (faceProduct G v) ≤ 4*r := by
  unfold faceProduct
  apply (step_mul G _ _ _ _).trans
  rw [step_inv]
  rw [show 4*r = r+r+r+r by ring]
  refine add_le_add ((step_mul G _ _ _ _).trans ?_) (h 3)
  rw [step_inv]
  exact add_le_add ((step_mul G _ _ _ _).trans (add_le_add (h 0) (h 1))) (h 2)

lemma price_change (u v : G.El) : G.price u - G.price v ≤ 2 * step G u v := by
  have he : G.chord u ^ 2 - G.chord v ^ 2 ≤ step G u v * 4 := by
    rw [sq_sub_sq,mul_comm (G.chord u + G.chord v)]
    exact mul_le_mul (sub_le_iff_le_add'.mpr (step_chord G u v))
      (add_le_add (G.chord_le_two _) (G.chord_le_two _) |>.trans_eq (by norm_num))
      (add_nonneg (G.chord_nonneg _) (G.chord_nonneg _)) (G.chord_nonneg _)
  linarith only [he,G.chord_price u,G.chord_price v]

lemma face_price (u v : Fin 4 → G.El) {r : ℝ} (h : ∀ i, step G (u i) (v i) ≤ r) :
    G.price (faceProduct G u) - G.price (faceProduct G v) ≤ 8*r := by
  linarith only [price_change G (faceProduct G u) (faceProduct G v), step_face G u v h]

#print axioms face_price
end Disk.Collar
