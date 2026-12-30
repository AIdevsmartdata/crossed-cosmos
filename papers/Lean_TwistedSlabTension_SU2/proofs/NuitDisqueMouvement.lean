import NuitDisqueVoisinage
import NuitCoupeMasque
import NuitDisqueMoyenne
import NuitDisqueActif
import NuitHistoireSection

/-!
Specialization to the 81-sheet update. The quotient stays fixed.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {u r B σ C Λ : ℝ} {Q : Rep G81 n} {m : ℕ}

lemma fill_motion (y : Carre.Fine n) (v w : V n) (hr : 0 ≤ r)
    (hw : ∀ i, S.chord (w i * (v i)⁻¹) ≤ r) (e : Bond n) :
    Collar.step G81 (fill y w e) (fill y v e) ≤ 2*r := by
  apply le_trans (b := r) _ (by linarith only [hr])
  by_cases he : e ∈ free n
  · let i : Slot n := ⟨e,he⟩
    change G81.chord (fill y w i * (fill y v i)⁻¹) ≤ _
    rw [fill_free,fill_free]
    exact Collar.step_elt _ _ _ hr (fun a => hw (i,a))
  · unfold Collar.step
    rw [fill_other _ _ _ he,fill_other _ _ _ he,mul_inv_cancel,Gauge.chord_one]
    exact hr

lemma preserve_compatible {y : Carre.Fine n} {v : V n}
    (h : compatible (fill y v)) (w : V n) : compatible (fill (flip y) w) := by
  obtain ⟨g,hg⟩ := h
  refine ⟨g,fun e he => ?_⟩
  rw [← hg e he,fill_proj,fill_proj,flip,map_mul,sign_proj,one_mul]

lemma active_patch
    (room : ∀ x ∈ centers n, ∀ z, separation x z ≤ Cut.radius Q.clip Q.p m → z ∈ body n)
    (X : Carre.Fine n) (small : ∀ p ∈ tested n, G81.chord (faceValue X p) ≤ Q.p.threshold) :
    Collar.Active Q (centers n) X := by
  apply Collar.activate Q m (centers n) (body n) X room
  intro p hp
  exact small p (Finset.mem_filter.mpr ⟨Finset.mem_univ _,hp⟩)

structure Cost (Q : Rep G81 n) (m : ℕ) (B r σ C Λ : ℝ) : Prop where
  Bpos : 0 < B
  rad : 0 < r
  short : r ≤ 1
  price : Collar.volumeCost S (Fintype.card (I n)) r ≤ B
  beta : 0 ≤ Q.beta
  coupling : Q.beta ≤ 1.0005*81*B
  bounds : Q.path.Bounds Q.clip σ C Λ
  atom : (centers n).card * Cut.toll C Λ Q.beta Q.p.threshold ≤ B
  variation : Collar.bill Q C m (centers n) (2*r) ≤ 0.1 * 81 * B
  room : ∀ x ∈ centers n, ∀ z, separation x z ≤ Cut.radius Q.clip Q.p m → z ∈ body n

#print axioms fill_motion
#print axioms active_patch
end Disk.Engine.Patch81
