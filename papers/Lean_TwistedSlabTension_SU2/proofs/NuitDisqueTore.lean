import NuitDisqueEchiquier

/-!
The even periodic chessboard in any finite dimension. Only reflections
through opposite cell boundaries are included as doubling operations.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Chess.Torus
open Finset
set_option maxHeartbeats 3200000

abbrev Circle (m : ℕ) := ZMod (m+m)
abbrev Grid (ι : Type*) (m : ℕ) := ι → Circle m
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {m : ℕ} [NeZero (m+m)]

def side (u : Circle m) : Bool := decide (u.val < m)
def turn (a u : Circle m) := a - (u-a) - 1

omit [NeZero (m+m)] in
lemma inv (a u : Circle m) : turn a (turn a u) = u := by unfold turn; ring

lemma minus_one (u : Circle m) :
    (-u-1).val = (m+m) - 1 - u.val := by
  have hu := ZMod.val_lt u
  have he : -u-1 = (((m+m) - 1 - u.val : ℕ) : Circle m) := by
    rw [Nat.cast_sub (by omega : u.val ≤ m+m-1), Nat.cast_sub (by omega : 1 ≤ m+m),
      ZMod.natCast_self, ZMod.natCast_zmod_val, Nat.cast_one]
    ring
  rw [he, ZMod.val_natCast_of_lt (by omega)]

lemma flip (a u : Circle m) : side (turn a u - a) ≠ side (u-a) := by
  have hu := ZMod.val_lt (u-a)
  rw [show turn a u - a = -(u-a)-1 by unfold turn; ring]
  unfold side
  rw [minus_one]
  simp only [ne_eq, decide_eq_decide]
  omega

lemma next (u : Circle m) :
    (u+1).val = if u.val+1 < m+m then u.val+1 else 0 := by
  have hu := ZMod.val_lt u
  have he : u+1 = ((u.val+1 : ℕ) : Circle m) := by simp
  rw [he]
  split
  · exact ZMod.val_natCast_of_lt (by omega)
  · rw [show u.val+1 = m+m by omega, ZMod.natCast_self, ZMod.val_zero]

lemma boundary (a u : Circle m) (h : side (u-a) ≠ side (u+1-a)) :
    turn a u = u+1 := by
  let r := u-a
  have hr := ZMod.val_lt r
  have hh : side r ≠ side (r+1) := by
    unfold r
    rwa [show u-a+1 = u+1-a by ring]
  have hv : (-r-1).val = (r+1).val := by
    unfold side at hh
    rw [next] at hh
    rw [minus_one, next]
    simp only [ne_eq, decide_eq_decide] at hh
    split_ifs at * <;> omega
  have hid : -r-1 = r+1 := ZMod.val_injective _ hv
  calc
    _ = a + (-r-1) := by unfold turn r; ring
    _ = _ := by rw [hid]; unfold r; ring

def mirror (i : ι) (a : Circle m) (x : Grid ι m) : Grid ι m :=
  fun k => if k = i then turn a (x k) else x k

def half (i : ι) (a : Circle m) (x : Grid ι m) := side (x i - a)

omit [Fintype ι] [NeZero (m+m)] in
lemma invol (i : ι) (a : Circle m) : Function.Involutive (mirror i a) := by
  intro x
  funext k
  by_cases hk : k = i <;> simp [mirror, hk, inv]

def Forward (x y : Grid ι m) : Prop :=
  ∃ k : ι, y k = x k + 1 ∧ ∀ j, j ≠ k → y j = x j

open scoped Classical in
def edge (x y : Grid ι m) : Bool := decide (Forward x y ∨ Forward y x)

omit [Fintype ι] [DecidableEq ι] [NeZero (m+m)] in
lemma adj (x y : Grid ι m) : edge x y ↔ Forward x y ∨ Forward y x := by simp [edge]

omit [Fintype ι] [NeZero (m+m)] in
lemma maps (i : ι) (a : Circle m) {x y : Grid ι m} (h : Forward x y) :
    edge (mirror i a x) (mirror i a y) := by
  rw [adj]
  obtain ⟨k,hk,hj⟩ := h
  by_cases hi : k = i
  · subst k
    right
    refine ⟨i,?_,fun j hji => ?_⟩
    · simp [mirror, hk, turn]
      ring
    · simp [mirror, hji, hj j hji]
  · left
    refine ⟨k,by simp [mirror, hi, hk],fun j hjk => ?_⟩
    simp [mirror, hj j hjk]

lemma isometry (i : ι) (a : Circle m) (x y : Grid ι m) :
    edge (mirror i a x) (mirror i a y) = edge x y := by
  have he {v w : Grid ι m} (h : edge v w) : edge (mirror i a v) (mirror i a w) := by
    rcases (adj v w).mp h with h | h
    · exact maps i a h
    · exact (adj _ _).mpr ((adj _ _).mp (maps i a h)).symm
  apply Bool.eq_iff_iff.mpr
  constructor
  · intro h
    simpa only [invol i a x, invol i a y] using he h
  · exact he

omit [Fintype ι] in
lemma cross (i : ι) (a : Circle m) {x y : Grid ι m} (h : Forward x y)
    (hh : half i a x ≠ half i a y) : mirror i a x = y := by
  obtain ⟨k,hk,hj⟩ := h
  have hi : i = k := by
    by_contra hn
    exact hh (by unfold half; rw [hj i hn])
  subst k
  funext j
  by_cases hji : j = i
  · subst j
    simp only [mirror, if_true, hk]
    unfold half at hh
    rw [hk] at hh
    exact boundary _ _ hh
  · simp [mirror, hji, hj j hji]

def reflection (i : ι) (a : Circle m) : Mirror (edge (ι := ι) (m := m)) where
  swap := (invol i a).toPerm
  half := half i a
  invol := invol i a
  opposite x := by
    change half i a (mirror i a x) ≠ half i a x
    simpa [half, mirror] using flip a (x i)
  isometry := isometry i a
  crossing x y h hh := by
    rcases (adj x y).mp h with h | h
    · exact cross i a h hh
    · have he := cross i a h hh.symm
      change mirror i a x = y
      rw [← he]
      exact invol i a y

omit [Fintype ι] [DecidableEq ι] in
lemma plane {x y : Grid ι m} (h : Forward x y) :
    ∃ (i : ι) (a : Circle m), half i a x ≠ half i a y := by
  obtain ⟨i,hi,_⟩ := h
  refine ⟨i, y i, ?_⟩
  have he : turn (y i) (y i) = x i := by rw [hi]; unfold turn; ring
  simpa only [half, he] using flip (y i) (y i)

lemma connected (S : Pattern (Grid ι m)) (h0 : S ≠ fun _ => false)
    (h1 : S ≠ fun _ => true) : ∃ x y, edge x y ∧ S x ≠ S y := by
  by_contra! h
  have hu (x : Grid ι m) (i : ι) (v : Circle m) : S (Function.update x i v) = S x := by
    have step (k : ℕ) : S (Function.update x i (x i + k)) = S x := by
      induction k with
      | zero => simp
      | succ k ih =>
        refine Eq.trans ?_ ih
        symm
        refine h _ _ ((adj _ _).mpr (Or.inl ⟨i,?_,?_⟩))
        · simp [add_assoc]
        · intro j hj; simp [hj]
    simpa using step (v-x i).val
  have he (x y : Grid ι m) : S x = S y := by
    have hfin (s : Finset ι) : S (fun j => if j ∈ s then y j else x j) = S x := by
      induction s using Finset.induction_on with
      | empty => simp
      | insert i s hi ih =>
        have hs : (fun j => if j ∈ insert i s then y j else x j) =
            Function.update (fun j => if j ∈ s then y j else x j) i (y i) := by
          funext j
          by_cases hj : j = i <;> simp [hj]
        rw [hs, hu, ih]
    simpa using (hfin Finset.univ).symm
  cases hs : S 0
  · exact h0 (funext fun x => (he x 0).trans hs)
  · exact h1 (funext fun x => (he x 0).trans hs)

def board (ι : Type*) [Fintype ι] [DecidableEq ι] (m : ℕ) [NeZero (m+m)] : Board (Grid ι m) where
  edge := edge
  allowed r := ∃ i a, r = reflection i a
  connected := connected
  reflect x y h := by
    rcases (adj x y).mp h with h | h
    · obtain ⟨i,a,ha⟩ := plane h
      exact ⟨reflection i a,⟨i,a,rfl⟩,ha⟩
    · obtain ⟨i,a,ha⟩ := plane h
      exact ⟨reflection i a,⟨i,a,rfl⟩,ha.symm⟩

#print axioms board
end Disk.Chess.Torus
