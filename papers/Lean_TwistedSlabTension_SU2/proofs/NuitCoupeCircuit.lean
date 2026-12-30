import NuitDisqueContinu
import NuitCoupeImaginaire
import NuitCoupeSigne

set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM.Wilson YM YM.Lattice YM.RG YM.Copies Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 620000
set_option maxRecDepth 8192
variable {n : Side} {P : Field n} {b : Site n} {m : ℕ} {K η : ℝ} {W : Config G81 n}

def diag (L : Field n) : Config G81 n := fun e => diagonal Om (L e)

lemma face_diag (L : Field n) (x : Site n) (i : PlaqAxes) :
    faceValue (diag L) (x,i) = diagonal Om (circuit L x i.val.1 i.val.2) := by
  simp [faceValue,square,travel,Step.read,Step.used,posDir,negDir,Step.vec,
    diag,circuit,pair,mul_assoc]
  congr 5 <;> abel

lemma spin_square (b : Site n) (e : Bond n) : spin b e * spin b e = 1 := by
  rcases spin_sign b e with h|h
  · rw [h,one_mul]
  · apply Subtype.ext
    change (spin b e : ℍ[ℝ]) * (spin b e : ℍ[ℝ]) = (1:ℍ[ℝ])
    rw [h,neg_mul_neg,one_mul]

def InFrame (W : Config G81 n) (P : Field n) (b : Site n) (m : ℕ) :=
  ∃ g : Site n → G81.El, ∀ x ∈ Cut.box b (m+4), ∀ i,
    Lattice.gauge g W (x,i) = diagonal Om (signed b P (x,i))

namespace SmoothPatch

lemma smooth_links (p : SmoothPatch P b m K η) (h : InFrame W P b m) :
    ∃ k : Site n → G81.El, ∀ x ∈ Cut.box b (m+4), ∀ i,
      Lattice.gauge k W (x,i) = diag p.L (x,i) := by
  obtain ⟨g,hg⟩ := h
  refine ⟨fun x => diagonal Om (p.H x) * g x,fun x hx i => ?_⟩
  let y := x + step i
  have he : signed b P (x,i) = (p.H x)⁻¹ * p.L (x,i) * p.H y := by
    unfold signed
    rw [p.split x hx i, ← mul_assoc, ← mul_assoc, spin_comm b _ ((p.H x)⁻¹ * p.L (x,i)),
      mul_assoc ((p.H x)⁻¹ * p.L (x,i)) (spin b (x,i)),spin_square,mul_one]
  change diagonal Om (p.H x) * g x * W (x,i) * (diagonal Om (p.H y) * g y)⁻¹ = _
  rw [mul_inv_rev, mul_assoc (diagonal Om (p.H x)) (g x),← mul_assoc,
    mul_assoc (diagonal Om (p.H x)) (g x * W (x,i))]
  have hh : g x * W (x,i) * (g y)⁻¹ = diagonal Om (signed b P (x,i)) := hg x hx i
  rw [hh,he,map_mul,map_mul,map_inv]
  unfold diag
  group


lemma face_four (U : Config G81 n) (x : Site n) (i : PlaqAxes) :
    faceValue U (x,i) =
      (U (x,i.val.1) * U (x+step i.val.1,i.val.2)) *
      (U (x,i.val.2) * U (x+step i.val.2,i.val.1))⁻¹ := by
  simp [faceValue,square,travel,Step.read,Step.used,posDir,negDir,Step.vec,
    mul_assoc]
  congr 5 <;> abel

lemma gentle_of_links {W : Config G81 n} {l : ℝ}
    (h : ∀ x ∈ Cut.box b (m+2), ∀ i, G81.chord (W (x,i)) ≤ l) :
    Cut.Gentle W b (m+1) l := by
  intro x hx a
  refine ⟨a.read W x,?_,fun _ => rfl⟩
  rcases a with ⟨i,_|_⟩
  · exact h x (le_trans hx (Nat.le_succ _)) i
  · have hh := Cut.Spread.nearby _ _ hx (negDir i)
    simp only [Step.read,Step.used,if_true,Gauge.chord_inv]
    exact h _ (by simpa [Step.vec,negDir,sub_eq_add_neg] using hh) _

lemma inside {W : Config G81 n} {L : Field n}
    (hw : ∀ x ∈ Cut.box b (m+4), ∀ i, W (x,i) = diag L (x,i))
    (x : Site n) (hx : x ∈ Cut.box b (m+2)) (i : PlaqAxes) :
    faceValue W (x,i) = diagonal Om (circuit L x i.val.1 i.val.2) := by
  have ha (j : Axis) : x+step j ∈ Cut.box b (m+4) := by
    have hh := Cut.Spread.nearby _ _ hx (posDir j)
    exact Nat.le_trans (show x+step j ∈ Cut.box b (m+2+1) by simpa [Step.vec,posDir] using hh) (by omega)
  have he : x ∈ Cut.box b (m+4) := Nat.le_trans hx (by omega)
  rw [← face_diag, face_four,face_four, hw x he,hw x he,hw _ (ha _),hw _ (ha _)]

lemma spread {W : Config G81 n} (p : SmoothPatch P b m K η)
    (hw : ∀ x ∈ Cut.box b (m+4), ∀ i, W (x,i) = diag p.L (x,i))
    (i : PlaqAxes) :
    Cut.Spread W b (m+2) (K/(n.val:ℝ)^2) (2*(η/(n.val:ℝ)^2) + (K/(n.val:ℝ)^2)^2)
      (posDir i.val.1) (posDir i.val.2) := by
  let c (x : Site n) := circuit p.L x i.val.1 i.val.2
  have hb : b ∈ Cut.box b (m+4) := by simp [Cut.box]
  have hc : ‖(c b : ℍ[ℝ])-1‖ ≤ K/(n.val:ℝ)^2 := p.small b hb _ _ i.property
  refine ⟨G81.curvature (diagonal Om (c b)), (G81.curvature_norm _).trans
    ((chord_diagonal Om (c b)).le.trans hc),?_⟩
  intro y hy
  change ‖G81.curvature (faceValue W (y,i)) - _‖ ≤ _
  rw [inside hw y hy i]
  have hy' : y ∈ Cut.box b (m+4) := Nat.le_trans hy (by omega)
  exact (curvature_diagonal Om (c y) (c b)).trans (imaginary_chord_bound _ _ (p.z i.val.1 i.val.2)
    (p.small y hy' _ _ i.property) hc (p.uniform y hy' _ _ i.property)
    (p.uniform b hb _ _ i.property))

end SmoothPatch
end Disk.Quat.Frame
