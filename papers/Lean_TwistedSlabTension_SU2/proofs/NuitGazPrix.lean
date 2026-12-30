import NuitGazDepliage
import NuitHistoireBords
import NuitGazSpinPlat

/-!
Physical chord is exactly the quadratic mean of all 81 signed
quaternion defects. This comparison is valid even at a double seam.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies YM.Copies.L7 Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {X : Layers n} {u : ℝ} {f : Face (Per n)}

lemma chord_lift (a b : U) : S.chord (liftS (a*b⁻¹)) = dist a b := by
  have he := Disk.Quat.distance_diagonal Om a b
  unfold Disk.Collar.step at he
  rw [← map_inv,← map_mul] at he
  have hh : S.chord (liftS (a*b⁻¹))^2 = dist a b ^ 2 := by
    rw [distance,← he]
    change _ = (groupe Om).chord (emb Om (fun _ => liftS (a*b⁻¹)))^2
    rw [Disk.Collar.chord_emb,Finset.sum_const,Finset.card_univ,nsmul_eq_mul,card_Om,
      inv_mul_cancel_left₀ (by norm_num)]
  exact (sq_eq_sq₀ (S.chord_nonneg _) dist_nonneg).mp hh

lemma lifted_face (b : Site n) (X : Layers n) (x : Site n) (q : PlaqAxes) :
    faceValue (liftedLayer b X) (x,q) = emb Om (fun a =>
      liftS (pair (signed b (X a)) x q.val.1 q.val.2 *
        (pair (signed b (X a)) x q.val.2 q.val.1)⁻¹)) := by
  rw [faceValue,face_eq]
  simp only [liftedLayer,← map_inv,← map_mul]
  congr 1
  funext a
  simp only [Pi.mul_apply,Pi.inv_apply,pair,map_mul,map_inv,mul_inv_rev,mul_assoc]

lemma pack_chord (hn : 12000 < n.val) (X : Layers n) (f : Face (Per n)) :
    G81.chord (faceValue (pack X) f)^2 =
      (81:ℝ)⁻¹ * ∑ a : Om, defect (X a) f.1 f.2.val.1 f.2.val.2 ^ 2 := by
  obtain ⟨x,q⟩ := f
  have hr : 2*(1+1) < n.val := by omega
  have hx : x ∈ Disk.Cut.box x 1 := by simp [Disk.Cut.box]
  have hs (i : Fin 4) : x+step i ∈ Disk.Cut.box x 1 := by
    exact near_step x i
  have he : faceValue (Lattice.gauge (signs x) (pack X)) (x,q) =
      faceValue (liftedLayer x X) (x,q) := by
    rw [faceValue,faceValue,face_eq,face_eq,
      lift_pack _ _ hr (x,q.val.1) hx,lift_pack _ _ hr (x,q.val.2) hx,
      lift_pack _ _ hr (x+step q.val.1,q.val.2) (hs _),
      lift_pack _ _ hr (x+step q.val.2,q.val.1) (hs _)]
  have hw := congrArg G81.chord he
  rw [face_gauge,Gauge.chord_conj,lifted_face] at hw
  rw [hw]
  change (groupe Om).chord (emb Om _)^2 = _
  rw [Disk.Collar.chord_emb,card_Om]
  simp only [chord_lift,signed_gap x _ hr hx q.property]

lemma related_chord {y : Carre.Fine n} {g : Site n → G81.El}
    (h : Agrees (body n) (Lattice.gauge g y) (pack X)) (hf : f ∈ tested n) :
    G81.chord (faceValue y f) = G81.chord (faceValue (pack X) f) := by
  obtain ⟨_,h₀,h₁,h₂,h₃⟩ := Finset.mem_filter.mp hf
  have h₄ : f.1 + step f.2.val.2 + step f.2.val.1 ∈ body n := by rwa [add_right_comm]
  have he : faceValue (Lattice.gauge g y) f = faceValue (pack X) f := by
    rw [faceValue,faceValue,face_eq,face_eq,h (f.1,f.2.val.1) h₀ h₁,h (f.1,f.2.val.2) h₀ h₂,
      h (f.1+step f.2.val.1,f.2.val.2) h₁ h₃,h (f.1+step f.2.val.2,f.2.val.1) h₂ h₄]
  rw [← he,face_gauge,Gauge.chord_conj]

lemma small_one (hn : 12000 < n.val) (hu : 0 ≤ u) (X : Layers n)
    (hx : ∀ f ∈ tested n, G81.chord (faceValue (pack X) f) ≤ u)
    (a : Om) : Small (X a) (9*u) := by
  intro f hf
  have he := pow_le_pow_left₀ (G81.chord_nonneg _) (hx f hf) 2
  rw [pack_chord hn] at he
  have hh := Finset.single_le_sum (f:=fun a => defect (X a) f.1 f.2.val.1 f.2.val.2 ^ 2)
    (fun _ _ => sq_nonneg _) (Finset.mem_univ a)
  apply le_of_pow_le_pow_left₀ two_ne_zero (by positivity)
  linarith only [he,hh]

lemma small_all (hn : 12000 < n.val) (hu : 0 ≤ u)
    (hx : ∀ a, defect (X a) f.1 f.2.val.1 f.2.val.2 ≤ u) :
    G81.chord (faceValue (pack X) f) ≤ u := by
  apply le_of_pow_le_pow_left₀ two_ne_zero hu
  rw [pack_chord hn]
  have hz (a : Om) : 0 ≤ defect (X a) f.1 f.2.val.1 f.2.val.2 := by
    rw [defect]; split <;> exact norm_nonneg _
  have he := Finset.sum_le_sum (s:=Finset.univ) (fun a _ => pow_le_pow_left₀ (hz a) (hx a) 2)
  rw [Finset.sum_const,Finset.card_univ,nsmul_eq_mul,card_Om] at he
  linarith only [he]

#print axioms pack_chord
#print axioms small_one
#print axioms small_all
end Disk.Quat.Frame
