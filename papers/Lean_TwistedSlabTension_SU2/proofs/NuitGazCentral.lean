import NuitHistoireBoite
import NuitGazFibre
import YM.Copies.Etalement

/-!
The common binary sign is central in the full group of copies.
It commutes both with the independent continuous coordinates and
with every finite label, including finite sheet translations.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192

lemma sign_times (b : Bit) (a : Fin3 Om) (X : Om → S.El) :
    sign b * elt X a = elt (fun k => center b * X k) a := by
  rw [sign,elt_eq Om X,← mul_assoc,← map_mul,← elt_eq]
  rfl

lemma sign_label (b : Bit) (a : Fin3 Om) : elt (1:Om → S.El) a * sign b =
    sign b * elt 1 a := by
  have he := elt_transport a 0 (fun _ => center b)
  have hz : sg a 0 = 1 := YM.Copies.sg_zero a
  rw [add_zero,hz,mul_inv_eq_iff_eq_mul] at he
  simp only [el,show (1:ℤ) ≠ -1 by decide,if_false,one_mul] at he
  exact he

lemma sign_comm (b : Bit) (u : G81.El) : sign b * u = u * sign b := by
  obtain ⟨a,ha⟩ := cls_surj Om (proj Om u)
  obtain ⟨X,rfl⟩ := Carre.exists_link a u ha.symm
  have he : sign b * emb Om X = emb Om X * sign b := by
    rw [sign,← map_mul,← map_mul]
    congr 1
    funext k
    exact center_comm b (X k)
  rw [elt_eq,← mul_assoc,he,mul_assoc,← sign_label,← mul_assoc]

#print axioms sign_comm
end Disk.Engine.Patch81
