import NuitHistoireTirage

/-!
The axes of the Wilson views start one site beyond the origin of the
sector seam. Translate the fine field once before descent. This aligns
all the reflections with the zero-based embeddings of the RG grid.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {Ω : Type*} [MeasurableSpace Ω]

private theorem shifted_hol {G : Gauge} {Q : Type*} [CommGroup Q] (π : G.El →* Q)
    {U : Config G n} {κ : Cover → G.El} (hκ : Trivializes π κ U) (t : Site n) :
    Trivializes π (fun y => κ (y + lift t)) (Lattice.translate t U) ∧
      hol π (Lattice.translate t U) = hol π U := by
  let W := expandAt 0 U
  have hw (y : Cover) (j : Axis) : π (κ y) * π (W (y,j)) = π (κ (y+step j)) := by
    have hh := hκ (y,j)
    change π (κ y * W (y,j) * (κ (y+step j))⁻¹) = 1 at hh
    rwa [map_mul,map_mul,map_inv,mul_inv_eq_one] at hh
  have hk : Trivializes π (fun y => κ (y + lift t)) (Lattice.translate t U) := by
    rintro ⟨y,j⟩
    have he : expandAt 0 (Lattice.translate t U) (y,j) = W (y + lift t,j) := by
      change U (wrap n y + 0 + t,j) = U (wrap n (y + lift t) + 0,j)
      rw [map_add,wrap_lift,add_zero,add_zero]
    change π (κ (y + lift t) * expandAt 0 (Lattice.translate t U) (y,j) *
      (κ (y + step j + lift t))⁻¹) = 1
    rw [he,map_mul,map_mul,map_inv,mul_inv_eq_one,hw,add_right_comm]
  refine ⟨hk,funext fun i => ?_⟩
  have hp (y : Cover) (j : Axis) : W (y + n.val • step i,j) = W (y,j) := by
    change U (wrap n (y + n.val • step i) + 0,j) = U (wrap n y + 0,j)
    have hz : n.val • (step i : Site n) = 0 := by funext l; simp [step_apply]
    rw [map_add,map_nsmul,wrap_step,hz,add_zero]
  have hs := const_of_steps (fun y : Cover => π (κ (y+n.val • step i)) * (π (κ y))⁻¹)
    (fun y j => by
      rw [show y + step j + n.val • step i = y + n.val • step i + step j by abel,
        ← hw,← hw y j,hp,mul_inv,mul_mul_mul_comm,mul_inv_cancel,mul_one]) (lift t)
  rw [hol_of_trivial hk,hol_of_trivial hκ]
  rw [zero_add,add_comm _ (lift t),mul_comm,mul_comm (π (κ 0))⁻¹]
  rwa [zero_add] at hs

theorem sector_translate (b : Bool) (t : Site n) :
    Lattice.translate t ⁻¹' Sector n (holo b) = Sector n (holo b) := by
  have stable (x : Site n) (U : Fine n) (hu : U ∈ Sector n (holo b)) :
      Lattice.translate x U ∈ Sector n (holo b) := by
    obtain ⟨hk,he⟩ := shifted_hol (proj Om) (trivial_of_flat hu.1) x
    exact ⟨flat_of_trivial hk,he.trans hu.2⟩
  ext U
  exact ⟨fun h => by
    have hh := stable (-t) _ h
    have he : Lattice.translate (-t) (Lattice.translate t U) = U := by
      funext e
      simp [Lattice.translate]
    rwa [he] at hh, stable t U⟩

abbrev offset (n : Side) : Site n := fun _ => -1

def recenter (U : Fine n) := Lattice.translate (offset n) U

lemma recenter_meas (n : Side) : Measurable (recenter (n := n)) :=
  (law_translate (G := groupe Om) 0 (offset n)).measurable

theorem bind_recenter (n : Side) (β : ℝ) (b : Bool) (κ : Fine n → Measure Ω)
    (hκ : Measurable κ) :
    ((law (groupe Om) n β).restrict (Sector n (holo b))).bind κ =
    ((law (groupe Om) n β).restrict (Sector n (holo b))).bind (κ ∘ recenter) := by
  have hs : MeasurableSet (Sector n (holo b)) := sec_meas (fibers Om) _
  have ht := (law_translate (G := groupe Om) β (offset n)).restrict_preimage hs
  rw [sector_translate] at ht
  ext A hA
  rw [Measure.bind_apply hA hκ.aemeasurable,
      Measure.bind_apply hA (hκ.comp (recenter_meas n)).aemeasurable]
  exact (ht.lintegral_comp ((Measure.measurable_coe hA).comp hκ)).symm

#print axioms bind_recenter
end YM.Copies.Carre
