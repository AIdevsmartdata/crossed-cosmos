import NuitHistoireAction
import NuitHistoireCouronne
import NuitGazJauge

/-!
Each exterior inspection box avoids all the marked stacks and core
variables. Thus throughout this box both assembled fields differ
from a single reference field by a site gauge.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {E : Mark} {Q : Rep G81 n} {m : ℕ}

lemma pivot_core {N : ℕ} [NeZero N] (hn : 12000 < N) (x : ZMod N) (r : Bool)
    (hx : x + 1 = if r then -((N/4 : ℕ) : ZMod N) else ((N/4+1 : ℕ) : ZMod N)) :
    4*N < 4000*(if r then -x else x).val ∧ 4000*(if r then -x else x).val < 1996*N := by
  cases r
  · simp only [Bool.false_eq_true,if_false,Nat.cast_add,Nat.cast_one,add_left_inj] at hx ⊢
    rw [hx,ZMod.val_natCast_of_lt (by omega : N/4 < N)]
    omega
  · simp only [if_true] at hx ⊢
    have he : -x = ((N/4+1 : ℕ) : ZMod N) := by
      rw [eq_sub_of_add_eq hx]
      push_cast
      abel
    rw [he,ZMod.val_natCast_of_lt (by omega : N/4+1 < N)]
    omega

lemma avoid_midpoint (hn : 12000 < n.val) {y : Site n} (i : Tile)
    (hh : point y 0 = (midpoint n i).1 ∧ point y 1 = (midpoint n i).2) :
    (Carre.mirror i).act y ∈ core n := by
  intro d hd
  simp only [Carre.mirror,Signed.act,Equiv.refl_symm,Equiv.refl_apply,Equiv.symm_apply_apply]
  apply pivot_core hn
  rcases hd with rfl|rfl
  · exact (index_zero (y,0)).symm.trans hh.1
  · exact (index_one (y,0)).symm.trans hh.2

lemma away (hr : room Q m) {x : Site n}
    (hx : x ∈ Disk.Cut.remnant (centers n) (orientation E)) :
    ∀ y ∈ Disk.Cut.box x (Disk.Cut.radius Q.clip Q.p m), avoids E y := by
  intro y hy i hi he
  apply out_tile hx i hi
  unfold room at hr
  have hh := avoid_midpoint (by omega : 12000 < n.val) i he
  apply core_near hh (R := Disk.Cut.radius Q.clip Q.p m) _ (by omega)
  rw [separation,← Signed.act_sub,pdist_invariant,← separation,separation_comm]
  exact hy

lemma sized (hr : room Q m) : 12000 < n.val := by unfold room at hr; omega

def reference (hn : 12000 < n.val) (r : Remainder n E) :=
  slots (lower hn) E false r 1

lemma plain_outside (hn : 12000 < n.val) (a : Bool) (r : Remainder n E) (v : Cores n E)
    {e : Bond n} (he : exteriorBond E e) :
    plain hn a r v e = (if a then changed E (reference hn r)
      else Carre.fixed n false (reference hn r)) e := by
  cases a
  · simp only [plain,Bool.false_eq_true,if_false,reference,fixed_link]
    congr 1
    funext k
    simpa only [Bool.false_eq_true,if_false,one_mul] using slots_out (lower hn) false r v 1 he k
  · simp only [plain,if_true,changed,reference,fixed_link]
    congr 1
    funext k
    exact slots_out (lower hn) true r v 1 he k

lemma exterior_eq (hr : room Q m) {x : Site n}
    (hx : x ∈ Disk.Cut.remnant (centers n) (orientation E)) (a : Bool)
    (r : Remainder n E) (v : Cores n E) :
    ∃ g : Site n → G81.El, Agrees (Disk.Cut.box x (Disk.Cut.radius Q.clip Q.p m))
      (Lattice.gauge g (Carre.fixed n false (reference (sized hr) r))) (plain (sized hr) a r v) := by
  let U := reference (sized hr) r
  let B := Disk.Cut.box x (Disk.Cut.radius Q.clip Q.p m)
  have he (e : Bond n) (h1 : e.1 ∈ B) : exteriorBond E e := by
    rintro i f rfl
    exact outside_far hr hx i.val i.property f h1
  cases a
  · refine ⟨fun _ => 1,fun e h1 _ => ?_⟩
    rw [plain_outside _ _ _ _ (he e h1)]
    simp [Lattice.gauge]
  · obtain ⟨g,hg⟩ := exterior E U x _ hr (away hr hx)
    refine ⟨g,fun e h1 h2 => ?_⟩
    rw [plain_outside _ _ _ _ (he e h1)]
    exact hg e h1 h2

#print axioms exterior_eq
end Disk.Engine.Patch81
