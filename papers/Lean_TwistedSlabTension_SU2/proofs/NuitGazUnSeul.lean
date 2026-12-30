import NuitGazRecolle
import NuitGazGeometrie

/-!
On the inner inspection boxes the same polar field occurs on every
sheet after one genuine site gauge of the full group.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {X Y : Layers n} {u : ℝ} {P : Field n} {g : Site n → G81.El}
  {W : Carre.Fine n} {t : Om → Site n → U} {m : ℕ} {b : Site n}

def polar (t : Om → Site n → U) : Site n → G81.El := fun x =>
  emb Om (fun a => liftS (t a x))

lemma polar_eq (b : Site n) (he : ∀ a, Extension P (X a) (Y a) (t a) u)
    (e : Bond n) (hi : e ∈ interior n) (ho : rho e.1 ≤ 0.2485) :
    Lattice.gauge (polar t) (liftedLayer b Y) e = diagonal Om (signed b P e) := by
  rw [Lattice.gauge,polar,polar,liftedLayer,← map_inv,← map_mul,← map_mul]
  change emb Om _ = emb Om (fun _ => liftS (signed b P e))
  congr 1
  funext a
  simp only [Pi.mul_apply,Pi.inv_apply,← map_inv,← map_mul]
  congr 1
  rw [signed,(he a).inside e hi ho,twist,Pi.inv_apply,Pi.inv_apply,inv_inv,signed]
  rw [← mul_assoc,← spin_comm]
  group

lemma gauge_join {G : Type} [Group G] (r s : Site n → G) (Z : Links (Per n) G) :
    Lattice.gauge (r*s) Z = Lattice.gauge r (Lattice.gauge s Z) := by
  funext e
  simp only [Lattice.gauge,Pi.mul_apply,mul_inv_rev,mul_assoc]

lemma inner_patch (hr : 100000*(m+6) < n.val) (hb : b ∈ centers n)
    (hw : Agrees (body n) (Lattice.gauge g W) (pack Y))
    (he : ∀ a, Extension P (X a) (Y a) (t a) u)
    (ho : rho b ≤ 0.2483) :
    ∃ k : Site n → G81.El, ∀ x ∈ Disk.Cut.box b (m+4), ∀ i,
      Lattice.gauge k W (x,i) = diagonal Om (signed b P (x,i)) := by
  refine ⟨polar t * (signs b * g),?_⟩
  intro x hx i
  have hh : separation b x ≤ m+4 := hx
  have hi := nearby_body hr hb hh (by omega) i
  have ht : rho x ≤ 0.2485 := by linarith only [ho,(abs_le.mp (rho_near hr hb hh)).2]
  rw [gauge_join,gauge_join,← polar_eq b he (x,i) hi ht]
  have heq : Lattice.gauge (signs b) (Lattice.gauge g W) (x,i) = liftedLayer b Y (x,i) := by
    rw [← lift_pack b Y (r:=m+4) (by omega) (x,i) hx,Lattice.gauge,
      hw (x,i) hi.1 hi.2,Lattice.gauge]
  rw [Lattice.gauge,heq,Lattice.gauge]

#print axioms inner_patch
end Disk.Quat.Frame
