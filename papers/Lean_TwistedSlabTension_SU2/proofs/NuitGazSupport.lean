import NuitGazZones
import NuitGazMarques
import NuitGazTypique
import NuitHistoireCones

/-!
For any selection of plaquettes, the two halves of its translated
marking give gauge-invariant local tests in disjoint, protected cones.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open YM.Next.UVStress YM.Cells Chain Tiles Disk.Chess Disk.Chess.Torus
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 2400000
set_option maxRecDepth 8192
variable {n : Side} {H : YM.RG.History G81} {i : Axis} {j J h m l R : ℕ}

def cones (H : YM.RG.History G81) (h J : ℕ) (i : Axis) : Cones H h J Bool where
  region := zone H i
  covers j _ _ := zone_step H i j
  apart j _ _ := disjoint H i j

variable [NeZero (m+m)]

def checks (H : YM.RG.History G81) (h l : ℕ) (u : ℝ)
    (f : mesh H h) (i : Axis) (a : Chess.Torus.Circle m) : Cells m → Set (fields H h) :=
  spread H h u (centred l f i a)

omit [NeZero (m+m)] in
lemma checks_meas (u : ℝ) (f : mesh H h) (i : Axis) (a : Chess.Torus.Circle m) (c : Cells m) :
    MeasurableSet (checks H h l u f i a c) := high_meas _ _ _ _

lemma inside (hR : margin H h+2 < l/2) (hm : (m+m)*l = (H.S.side h 0).val)
    (u : ℝ) (f : mesh H h) (i : Axis) (a : Chess.Torus.Circle m)
    (S : Pattern (Cells m)) (b : Bool) :
    Interior (zone H i h b) (test (reflection i a) (checks H h l u f i a) S b) := by
  refine ⟨?_,measurable_const.indicator (measurable_event _ (checks_meas u f i a) S b),?_,
    1,fun v => by unfold test Set.indicator; split <;> simp⟩
  · intro t U
    apply change_test
    intro c _
    simp only [checks,spread,high,Set.mem_setOf,face_gauge,G81.chord_conj]
  · intro U V huv
    apply change_test
    intro c hc
    change half i a c = b at hc
    have hh := strip_face hR hm f i a c
    rw [hc] at hh
    have he := same_face _ (hh.mono (fun e he => huv e he.1 he.2))
    simp only [checks,spread,high,Set.mem_setOf,he]

lemma mirror_checks (hl : 2 ∣ l) (hm : (m+m)*l = (H.S.side h 0).val)
    (u : ℝ) (f : mesh H h) (i : Axis) (a : Chess.Torus.Circle m)
    (c : Cells m) (U : fields H h) :
    rho i 0 U ∈ checks H h l u f i a c ↔
      U ∈ checks H h l u f i a ((reflection i a).swap c) := by
  have hz : translation i (0:Per (H.S.side h 0)) = 0 := by simp [translation]
  simp only [checks,spread,high,Set.mem_setOf,rho,hz]
  rw [Face.send_price U _ _ _ G81.chord G81.chord_inv (fun k g => G81.chord_conj g k),
    centred_send hl hm]
  rfl

omit [NeZero (m+m)] in
lemma centred_face {G : Gauge} (f : Face (Per n)) (i : Axis) (a : Chess.Torus.Circle m)
    (c : Cells m) (U : Config G n) :
    faceValue (Lattice.translate (-origin l f i a) U) (face l f c) =
      faceValue U (centred l f i a c) := by
  unfold faceValue
  rw [face_eq,face_eq]
  simp only [Lattice.translate,centred,sub_eq_add_neg]
  have he (k : Axis) : (face l f c).1 + step k + -origin l f i a =
      (face l f c).1 + -origin l f i a + step k := add_right_comm _ _ _
  rw [he,he]
  rfl

omit [NeZero (m+m)] in
lemma moved (u : ℝ) (f : mesh H h) (i : Axis) (a : Chess.Torus.Circle m)
    (S : Pattern (Cells m)) :
    Lattice.translate (-origin l f i a) ⁻¹'
        (Chess.marked (spread H h u (Tiles.face l f)) S) =
      Chess.marked (checks H h l u f i a) S := by
  ext U
  simp only [Set.mem_preimage,Chess.marked,checks,spread,high,Set.mem_setOf,centred_face]

#print axioms inside
#print axioms mirror_checks
#print axioms moved
end Disk.Engine.Planes
