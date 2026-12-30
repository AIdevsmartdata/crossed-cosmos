import NuitCoupeRayon
import NuitCoupeJauge
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def radius (c : Clip) (p : BudgetPoint) (m : ℕ) :=
  max m ⌈c.relaxation * Real.log (2/p.threshold)⌉₊ + 8

lemma row_local (R : PathData G) (m r : ℕ) (hm : m ≤ r) (U V : Config G n)
    (x : Face (Per n)) (h : Agrees (box x.1 r) U V) :
    shortRow R m U x = shortRow R m V x := by
  apply chop_eq
  intro i hi
  unfold ellTerms
  rw [slot_local _ (hi.trans hm) U V x.1 h]

lemma atom_local {k : ℕ} (F : ℕ → Atom G k) (p : BudgetPoint)
    (m r : ℕ) (hm : m+8 ≤ r) (U V : Config G n) (x : Site n)
    (h : Agrees (box x r) U V) :
    shortAtom F p m U x = shortAtom F p m V x := by
  apply chop_eq
  intro i hi
  have ha : Agrees (inspected ((F i).footprint x)) U V := by
    apply agrees_mono h
    intro z hz
    exact (seen_dist (F i) hz).trans ((Nat.add_le_add_right hi 8).trans hm)
  have he : Healthy p.threshold ((F i).footprint x) U ↔
      Healthy p.threshold ((F i).footprint x) V := by
    unfold Healthy
    rw [Finset.disjoint_iff_inter_eq_empty, Finset.disjoint_iff_inter_eq_empty,
        flags_agree _ _ _ _ ha]
  unfold Atom.placed
  by_cases hh : Healthy p.threshold ((F i).footprint x) U
  · rw [masked_eq _ _ _ _ hh,masked_eq _ _ _ _ (he.mp hh)]
    unfold Atom.unmasked
    apply congrArg (F i).poly
    funext j
    apply slot_local _ _ U V x h
    exact (Finset.single_le_sum (f := fun j => ((F i).leg j).length)
      (fun j _ => Nat.zero_le _) (Finset.mem_univ j)).trans
        (hi.trans (by omega))
  rw [masked_ne _ _ _ _ hh,masked_ne _ _ _ _ (mt he.mpr hh)]

lemma far (c : Clip) (p : BudgetPoint) {x z : Site n}
    (h : ⌈c.relaxation * Real.log (2/p.threshold)⌉₊ ≤ separation x z) :
    2 ≤ p.threshold * Real.exp ((separation x z : ℝ) / c.relaxation) := by
  have hp := p.threshold_pos
  have ht := c.radius_pos
  rw [mul_comm,← div_le_iff₀ hp, ← Real.log_le_iff_le_exp (by positivity),le_div_iff₀ ht, mul_comm]
  exact (Nat.le_ceil _).trans (by exact_mod_cast h)

lemma face_local {r : ℕ} (U V : Config G n) (x : Site n)
    (h : Agrees (box x r) U V) (q : Face (Per n)) (hq : separation x q.1 + 4 ≤ r) :
    faceValue U q = faceValue V q := by
  apply travel_local
  apply agrees_mono h
  intro y hy
  exact (separation_triangle x q.1 y).trans
    ((Nat.add_le_add_left (touch_dist q (List.mem_toFinset.mpr hy)) _).trans hq)

lemma base_local (R : PathData G) (c : Clip) (p : BudgetPoint)
    (m : ℕ) (U V : Config G n) (x : Face (Per n))
    (h : Agrees (box x.1 (radius c p m)) U V) :
    shortBase R c p m U x = shortBase R c p m V x := by
  have he : kept c p.threshold x.1 U ↔ kept c p.threshold x.1 V := by
    apply forall_congr'
    intro q
    by_cases hq : separation x.1 q.1 + 4 ≤ radius c p m
    · rw [face_local U V _ h q hq]
    have hf := far c p (x:=x.1) (z:=q.1) (by unfold radius at hq; omega)
    exact iff_of_true ((G.chord_le_two _).trans hf) ((G.chord_le_two _).trans hf)
  classical
  have hu := row_local R m _ (by unfold radius; omega) U V x h
  have hf := face_local U V _ h x (by unfold radius; simp)
  simp only [shortBase,he,hu,hf]

#print axioms base_local
#print axioms atom_local
end Disk.Cut
