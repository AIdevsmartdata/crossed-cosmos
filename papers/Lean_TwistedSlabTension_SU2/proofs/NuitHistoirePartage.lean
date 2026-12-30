import NuitHistoireAssemblage
import NuitHistoireDehors
import NuitHistoireMasque

/-!
Glue the local tests and actions. Exterior flags need only faces based
in the remnant. The same local-gauge comparison used for the exterior
action transports every such face, with its four directed edges.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 220000
set_option maxRecDepth 8192
variable {n : Side} {E : Mark} {Q : Rep G81 n} {m : ℕ} {Z q R u : ℝ}

def outer (Q : Rep G81 n) (Z : ℝ) (m : ℕ) (hr : room Q m) (r : Remainder n E) :=
  Disk.Cut.outside Q Z m (centers n) (orientation E)
    (Carre.fixed n false (reference (sized hr) r))

lemma outer_eq (h : Disk.Cut.Confined Q Z q R m) (hr : room Q m)
    (a : Bool) (r : Remainder n E) (v : Cores n E) :
    Disk.Cut.outside Q Z m (centers n) (orientation E) (plain (sized hr) a r v) =
      outer Q Z m hr r := by
  unfold outer Disk.Cut.outside
  refine congrArg (fun x : ℝ => Real.log Z - Q.v * Fintype.card (Site n) + x) ?_
  apply Finset.sum_congr rfl
  intro x hx
  obtain ⟨g,hg⟩ := exterior_eq hr hx a r v
  exact (h.localize _ _ _ _ hg).symm

lemma cut_invariant (h : Disk.Cut.Confined Q Z q R m) :
    GaugeInvariant (Disk.Cut.cut Q Z m) := by
  intro g U
  unfold Disk.Cut.cut
  refine congrArg (fun x : ℝ => Real.log Z - Q.v * Fintype.card (Site n) + x) ?_
  exact Finset.sum_congr rfl fun x _ => (h.localize x U _ g (fun _ _ _ => rfl)).symm

lemma action (h : Disk.Cut.Confined Q Z q R m) (hr : room Q m)
    (hut : u ≤ Q.p.threshold) (a : Bool) (r : Remainder n E) (v : Cores n E) :
    let D := (tileAction h hr).D u Q.p.threshold hut
    Disk.Cut.cut Q Z m (assembled (sized hr) a r v) =
      outer Q Z m hr r + ∑ i : ↥E, D.L (D.collar a (collar0 (sized hr) r i)) (v i) := by
  obtain ⟨g,hg⟩ := assembled_gauge (sized hr) a r v
  dsimp only
  rw [hg,cut_invariant h,split h hr E,outer_eq h hr]
  refine congrArg (fun x : ℝ => outer Q Z m hr r + x) ?_
  exact Finset.sum_congr rfl fun i _ =>
    ((tileAction h hr).localize _ _ (plain_eq (sized hr) a r v i)).symm

def badOutside (Q : Rep G81 n) (m : ℕ) (hr : room Q m) (r : Remainder n E) : Support n :=
  Finset.univ.filter fun x => ∃ p : Face (Per n), x ∈ touched p ∧
    p.1 ∈ Disk.Cut.remnant (centers n) (orientation E) ∧
    Q.p.threshold < G81.chord (faceValue (Carre.fixed n false (reference (sized hr) r)) p)

lemma face_outside (hr : room Q m) (a : Bool) (r : Remainder n E) (v : Cores n E)
    (p : Face (Per n)) (hp : p.1 ∈ Disk.Cut.remnant (centers n) (orientation E)) :
    G81.chord (faceValue (plain (sized hr) a r v) p) =
      G81.chord (faceValue (Carre.fixed n false (reference (sized hr) r)) p) := by
  obtain ⟨g,hg⟩ := exterior_eq hr hp a r v
  rw [← face_local p (by unfold Disk.Cut.radius; omega) hg,face_gauge,Gauge.chord_conj]

lemma common (A : Action n) (hr : room Q m) (hut : u ≤ Q.p.threshold)
    (a : Bool) (r : Remainder n E) (v : Cores n E)
    (ht : ∀ i : ↥E, (A.D u Q.p.threshold hut).T
      ((A.D u Q.p.threshold hut).collar a (collar0 (sized hr) r i)) (v i)) :
    bad Q (assembled (sized hr) a r v) = badOutside Q m hr r := by
  obtain ⟨g,hg⟩ := assembled_gauge (sized hr) a r v
  rw [hg,bad,gauge_flags]
  ext x
  simp only [flags_spec,badOutside,Finset.mem_filter,Finset.mem_univ,true_and]
  constructor
  · rintro ⟨p,hx,hp⟩
    by_cases h : p.1 ∈ Disk.Cut.remnant (centers n) (orientation E)
    · exact ⟨p,hx,h,(face_outside hr a r v p h) ▸ hp⟩
    obtain ⟨i,f,hf,rfl⟩ := remnant_face hr p h
    have hh := pass_of_agrees (u := Q.p.threshold) (plain_eq (sized hr) a r v i) (ht i)
    have hl := hh.2 f hf
    rw [Face.send_price _ _ _ _ G81.chord G81.chord_inv (fun k g => G81.chord_conj g k)] at hl
    exact (not_lt_of_ge hl hp).elim
  · rintro ⟨p,hx,h,hp⟩
    exact ⟨p,hx,by rw [face_outside hr a r v p h]; exact hp⟩

#print axioms action
#print axioms common
end Disk.Engine.Patch81
