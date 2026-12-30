import NuitHistoireObservation
import NuitHistoireCouronne
import NuitHistoireAdmis
import NuitCoupeCanaux

/-!
Comparison of actual sector coordinates with the free product
coordinates. The only leftover change is a site gauge.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 200000
set_option maxRecDepth 3800
variable {n : Side} {E : Mark} {u t : ℝ} {hut : u ≤ t}

abbrev atLeastTwo (hn : 12000 < n.val) : 2 ≤ n.val := by omega

def tag (hn : 12000 < n.val) (b : Bool) (r : Remainder n E) :=
  (Fintype.equivFinOfCardEq (Carre.card_tags n (atLeastTwo hn) b)).symm r.1

def assembled (hn : 12000 < n.val) (a : Bool) (r : Remainder n E) (v : Cores n E) :=
  (assign (lower hn) E a).join (atLeastTwo hn) (if a then parity E else false) r v

lemma assembled_gauge (hn : 12000 < n.val) (a : Bool) (r : Remainder n E) (v : Cores n E) :
    ∃ g : Site n → G81.El, assembled hn a r v = Lattice.gauge g (plain hn a r v) := by
  let b := if a then parity E else false
  exact ⟨Carre.fiberGauge n (atLeastTwo hn) b (tag hn b r),rfl⟩

lemma collar_class (hn : 12000 < n.val) (a : Bool) (r : Remainder n E) (i : ↥E)
    (e : Slot n) :
    label (if a then flip (collar0 hn r i) else collar0 hn r i) e = standard e.val := by
  have hc : proj Om (collar0 hn r i e) = cls Om (standard e.val) := by
    unfold collar0
    rw [plain_core,proj_elt]
  cases a <;> simp only [label,if_true,Bool.false_eq_true,if_false,flip,map_mul,
    sign_proj,one_mul,hc,section_standard]

lemma plain_eq (hn : 12000 < n.val) (a : Bool) (r : Remainder n E)
    (v : Cores n E) (i : ↥E) :
    Agrees (body n) (fill (if a then flip (collar0 hn r i) else collar0 hn r i) (v i))
      (pull (Carre.mirror i.val) 0 (plain hn a r v)) := by
  intro e h1 h2
  by_cases he : e ∈ free n
  · let f : Slot n := ⟨e,he⟩
    change fill _ _ f.val = pull _ _ _ f.val
    rw [fill_free,collar_class,plain_core]
  · rw [fill_other _ _ _ he]
    exact (plain_collar hn a r v i e ⟨h1,h2⟩ he).symm

lemma assembled_eq (A : Action n) (hn : 12000 < n.val) (u t : ℝ) (hut : u ≤ t)
    (a : Bool) (r : Remainder n E) (v : Cores n E) (i : ↥E) :
    ∃ g : Site n → G81.El, Agrees (body n)
        (Lattice.gauge g (fill ((A.D u t hut).collar a (collar0 hn r i)) (v i)))
        (pull (Carre.mirror i.val) 0 (assembled hn a r v)) := by
  obtain ⟨g,hg⟩ := assembled_gauge hn a r v
  rw [hg,Disk.Cut.pull_g]
  refine ⟨fun y => g (affine (Carre.mirror i.val) 0 y),fun e h1 h2 => ?_⟩
  have hh := plain_eq hn a r v i e h1 h2
  simp only [Lattice.gauge,Core.collar,Action.D,hh]

#print axioms assembled_eq
end Disk.Engine.Patch81
