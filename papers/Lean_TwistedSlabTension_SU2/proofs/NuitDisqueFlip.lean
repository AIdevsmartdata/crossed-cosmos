import NuitDisqueBoite

/-!
One local sign map in the original coordinates, including reversed
edges. The result is a pointwise identity for all marked tiles. It
does not require or identify signs after blocking.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 3200000
variable {N k : ℕ}

def localBit (N : ℕ) (e : Box N) : Bit :=
  if e.val.2 = 1 then interval (e.val.1 0) ((N / 4 : ℕ) : ZMod N) *
    delta (e.val.1 1) ((N / 4 : ℕ) : ZMod N) else 0

def localFlip (v : View N k) : View N k :=
  fun a e => center (localBit N e) * v a e

lemma local_involutive : Function.Involutive (localFlip (N := N) (k := k)) := by
  intro v
  funext a e
  simp only [localFlip, ← mul_assoc, ← center_add, bit_twice, center_zero, one_mul]

lemma local_meas : Measurable (localFlip (N := N) (k := k)) :=
  measurable_pi_lambda _ fun a => measurable_pi_lambda _ fun e =>
    measurable_const.mul ((measurable_pi_apply e).comp (measurable_pi_apply a))

def back {n : ℕ} (r : Bool) (x : ZMod n) := if r then -x - 1 else x

lemma back_delta {n : ℕ} (x y : ZMod n) (r : Bool) :
    delta (back r x) (back r y) = delta x y := by
  cases r <;> simp [delta, back]

lemma back_interval {n : ℕ} [NeZero n] (x : ZMod n) (hx : 0 < x.val)
    (a : ℕ) (ha : a < n) (r : Bool) :
    interval (if r then -x else x) (back r (a : ZMod n)) +
      (if r then 1 else 0) = interval x (a : ZMod n) := by
  cases r
  · simp [back]
  have hxlt := ZMod.val_lt x
  have hn : (-x).val = n - x.val := by
    convert neg_val_nat (n := n) hx hxlt.le using 2
    rw [ZMod.natCast_zmod_val]
  have hb : (back true (a : ZMod n)).val = n - (a+1) := by
    rw [show back true (a : ZMod n) = -((a+1 : ℕ) : ZMod n) by
      simp only [back, if_true]; push_cast; ring, neg_val_nat (by omega) (by omega)]
  simp only [if_true, interval, hn, hb, ZMod.val_natCast, Nat.mod_eq_of_lt ha]
  by_cases h : x.val ≤ a
  · rw [if_neg (show ¬(0 < n - x.val ∧ n - x.val ≤ n - (a+1)) by omega), if_pos ⟨hx,h⟩, zero_add]
  · rw [if_neg (by omega : ¬ (0 < x.val ∧ x.val ≤ a)), if_pos (by omega), bit_twice]

variable [∀ i, NeZero (Square N i)]

lemma bit_source (hN : 4 ≤ N) (i : Tile) (e : Box N) :
    outgoing (tileCenter N (Square N) i) (source (Square N) i e) = localBit N e := by
  have hx : expandSite (Square N) e.val.1 = e.val.1 := by
    funext d
    exact ZMod.natCast_zmod_val _
  have hx0 : (source (Square N) i e).1 0 ≠ 0 := by
    obtain ⟨x,hi,hs⟩ := source_inside e i
    rw [hs]
    exact (reflect_inside hi i).1
  have hd : (source (Square N) i e).2 = e.val.2 := rfl
  by_cases hl : e.val.2 = 1
  letI : NeZero N := ⟨by omega⟩
  · have hs0 : (source (Square N) i e).1 0 =
        (if rev i 0 then -(e.val.1 0) else e.val.1 0) := by
      by_cases hr : rev i 1 = true <;>
        simp [source, hx, hl, hr, reflect]
      exact sub_zero _
    have hs1 : (source (Square N) i e).1 1 = back (rev i 1) (e.val.1 1) := by
      have hsingle (d : Fin 4) (h : d = 1) : (Pi.single d 1 : Site (Square N)) 1 = 1 := by
        subst d; exact Pi.single_eq_same _ _
      by_cases hr : rev i 1 = true <;> simp [source, hx, hl, hr, reflect, back]
      rw [hsingle _ hl]
    let t := ((N / 4 : ℕ) : ZMod N)
    have h₀ : (tileCenter N (Square N) i).1 = back (rev i 0) t := rfl
    have h₁ : (tileCenter N (Square N) i).2 = back (rev i 1) t := rfl
    have hu : half (tileCenter N (Square N) i).1 = rev i 0 :=
      congrArg Prod.fst (center_quadrant (L := Square N) hN le_rfl le_rfl i)
    simp only [outgoing, ray, along, localBit, hd, hl, show (1 : Fin 4) ≠ 0 by decide,
      if_false, if_true, true_and, hu, hs0, hs1]
    rw [h₀,h₁]
    have hτ := back_interval (n := N) (e.val.1 0) e.property.1.1 (N/4) (by omega) (rev i 0)
    have hh := congrArg (fun z : Bit => z * delta (n := N) (e.val.1 1) t) hτ
    have hdlt : delta (back (rev i 1) (e.val.1 1)) (back (rev i 1) t) = delta (e.val.1 1) t :=
      back_delta _ _ _
    erw [hdlt]
    by_cases hr : rev i 0 = true <;> simpa [hr, add_mul, t] using! hh
  · simp [outgoing, localBit, along, ray, hd, hl, delta]
    exact fun _ h => (hx0 h).elim

/-- On every selected tile, use one and the same map localFlip. -/
theorem local_change (hN : 4 ≤ N) (i : Tile) {E : Mark} (hi : i ∈ E)
    (U : Field (Square N) k) :
    project N i (translate (rays (tileCenter N (Square N)) E) k U) =
      localFlip (project N i U) := by
  rw [project_rays hN i hi]
  funext a e
  have hv : translate (outgoing (tileCenter N (Square N) i)) k U a
      (source (Square N) i e) = center (localBit N e) * U a (source (Square N) i e) := by
    change center (outgoing _ _) * _ = _
    rw [bit_source hN i e]
  simp only [localFlip, project, hv]
  split
  · rw [mul_inv_rev, center_inv, center_comm]
  · rfl

#print axioms local_change
end Disk.Wilson
