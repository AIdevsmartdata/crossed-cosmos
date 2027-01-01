import UB_N_Product

/-!
Each axis is the indicator of a line through the origin in the space
of pairs (magnetic bit, electric bit). All three lines are fixed by
the symplectic Walsh transform. Thus each product is fixed in each
of the other three cuts, and the number of labelled tables is 27.
-/

noncomputable section
namespace Neutral.Walsh

inductive Letter
  | P | B | D
  deriving Fintype, DecidableEq

def pt : Letter → K
  | .P => (false, true)
  | .B => (true, false)
  | .D => (true, true)

def line (a : Letter) (x : K) : ℝ :=
  if x = o ∨ x = pt a then 1 else 0

def table (a b c : Letter) : Table :=
  fun x y z => line a x * line b y * line c z

theorem pt_ne (a : Letter) : pt a ≠ o := by cases a <;> simp [pt, o]

theorem pt_injective : Function.Injective pt := by
  intro a b
  cases a <;> cases b <;> simp [pt]

@[simp] theorem line_o (a : Letter) : line a o = 1 := by simp [line]

@[simp] theorem line_pt (a : Letter) : line a (pt a) = 1 := by simp [line]

theorem line_injective : Function.Injective line := by
  intro a b h
  have he : line b (pt a) = 1 := by rw [← h, line_pt]
  apply pt_injective
  by_contra hn
  simp [line, pt_ne, hn] at he

theorem line_nonneg (a : Letter) (x : K) : 0 ≤ line a x := by
  unfold line
  split <;> norm_num

theorem line_sum (a : Letter) (x : K) :
    line a x = (if x = o then 1 else 0) + (if x = pt a then 1 else 0) := by
  by_cases hx : x = o
  · subst x
    simp [(pt_ne a).symm]
  · simp [line, hx]

theorem sum_line (a : Letter) : (∑ x, line a x) = 2 := by
  simp [line_sum, Finset.sum_add_distrib]
  <;> norm_num

theorem H_line (a : Letter) (u : K) : H (line a) u = line a u := by
  have hh : (∑ x, chi u x * line a x) = chi u o + chi u (pt a) := by
    simp [line_sum, mul_add, mul_ite, Finset.sum_add_distrib]
  rw [H, hh]
  rcases u with ⟨i, j⟩
  cases a <;> cases i <;> cases j <;> norm_num [chi, line, o, pt]

theorem axis_line (f : K → ℝ) (h : Axis f) : ∃ a : Letter, f = line a := by
  obtain ⟨ho, hb, hs⟩ := h
  have ht : ∃ x, x ≠ o ∧ f x = 1 := by
    by_contra hn
    have he : f = fun x => if x = o then 1 else 0 := by
      funext x
      by_cases hx : x = o
      · simp [hx, ho]
      · rw [if_neg hx]
        exact (hb x).resolve_right (fun h1 => hn ⟨x, hx, h1⟩)
    rw [he] at hs
    norm_num at hs
  obtain ⟨x, hx, h1⟩ := ht
  have ha : ∃ a, x = pt a := by
    rcases x with ⟨i,j⟩
    cases i <;> cases j
    · exact (hx rfl).elim
    · exact ⟨.P, rfl⟩
    · exact ⟨.B, rfl⟩
    · exact ⟨.D, rfl⟩
  obtain ⟨a, rfl⟩ := ha
  have hle (y : K) : 0 ≤ f y - line a y := by
    refine sub_nonneg.mpr ?_
    unfold line
    split
    · next hy => rcases hy with rfl | rfl <;> simp [ho, h1]
    · rcases hb y with hy | hy <;> simp [hy]
  have hsum : ∑ y, (f y - line a y) = 0 := by
    rw [Finset.sum_sub_distrib, hs, sum_line, sub_self]
  refine ⟨a, ?_⟩
  funext y
  exact sub_eq_zero.mp ((Finset.sum_eq_zero_iff_of_nonneg
    (fun z _ => hle z)).mp hsum y (Finset.mem_univ _))

theorem table_nonneg (a b c : Letter) (x y z : K) :
    0 ≤ table a b c x y z :=
  mul_nonneg (mul_nonneg (line_nonneg a x) (line_nonneg b y)) (line_nonneg c z)

theorem table_binary (a b c : Letter) (x y z : K) :
    table a b c x y z = 0 ∨ table a b c x y z = 1 := by
  unfold table line
  split_ifs <;> simp

theorem table_integer (a b c : Letter) (x y z : K) :
    ∃ n : ℤ, table a b c x y z = (n:ℝ) := by
  rcases table_binary a b c x y z with h | h
  · exact ⟨0, by simpa using h⟩
  · exact ⟨1, by simpa using h⟩

theorem rot1_table (a b c : Letter) (x y z : K) :
    rot (table a b c x) y z = table a b c x y z := by
  unfold table
  rw [rot_prod, H_line, H_line]

theorem rot2_table (a b c : Letter) (x y z : K) :
    rot (fun u v => table a b c u y v) x z = table a b c x y z := by
  simpa only [table, H_line, mul_comm, mul_left_comm, mul_assoc] using
    rot_prod (line b y) (line a) (line c) x z

theorem rot3_table (a b c : Letter) (x y z : K) :
    rot (fun u v => table a b c u v z) x y = table a b c x y z := by
  simpa only [table, H_line, mul_comm, mul_left_comm, mul_assoc] using
    rot_prod (line c z) (line a) (line b) x y

theorem good_table (a b c : Letter) : Good (table a b c) where
  nonneg := table_nonneg a b c
  vac := by simp [table]
  p1 := fun x y z => by rw [rot1_table]; exact table_nonneg a b c x y z
  p2 := fun y x z => by rw [rot2_table]; exact table_nonneg a b c x y z
  p3 := fun z x y => by rw [rot3_table]; exact table_nonneg a b c x y z
  v1 := by rw [rot1_table]; simp [table]
  v2 := by rw [rot2_table]; simp [table]
  v3 := by rw [rot3_table]; simp [table]
  i1 := fun x => table_integer a b c x o o
  i2 := fun y => table_integer a b c o y o
  i3 := fun z => table_integer a b c o o z

theorem classification (A : Table) : Good A ↔ ∃ a b c, A = table a b c := by
  constructor
  · intro h
    obtain ⟨hx, hy, hz, hprod⟩ := product A h
    obtain ⟨a, ha⟩ := axis_line _ hx
    obtain ⟨b, hb⟩ := axis_line _ hy
    obtain ⟨c, hc⟩ := axis_line _ hz
    refine ⟨a, b, c, ?_⟩
    funext x y z
    rw [hprod, congrFun ha x, congrFun hb y, congrFun hc z]
    rfl
  · rintro ⟨a, b, c, rfl⟩
    exact good_table a b c

theorem four_cuts (A : Table) (h : Good A) (x y z : K) :
    (A x y z = 0 ∨ A x y z = 1) ∧
    rot (A x) y z = A x y z ∧
    rot (fun u v => A u y v) x z = A x y z ∧
    rot (fun u v => A u v z) x y = A x y z := by
  obtain ⟨a, b, c, rfl⟩ := (classification A).mp h
  exact ⟨table_binary a b c x y z, rot1_table a b c x y z,
    rot2_table a b c x y z, rot3_table a b c x y z⟩

theorem table_injective {a b c a' b' c' : Letter}
    (h : table a b c = table a' b' c') : a = a' ∧ b = b' ∧ c = c' := by
  have he (x y z : K) := congrFun (congrFun (congrFun h x) y) z
  refine ⟨line_injective ?_, line_injective ?_, line_injective ?_⟩
  · funext x
    simpa [table] using he x o o
  · funext y
    simpa [table] using he o y o
  · funext z
    simpa [table] using he o o z

theorem card_good : Nat.card {A : Table // Good A} = 27 := by
  let F : Letter × Letter × Letter → {A : Table // Good A} :=
    fun p => ⟨table p.1 p.2.1 p.2.2, good_table _ _ _⟩
  have hinj : Function.Injective F := by
    rintro ⟨a, b, c⟩ ⟨a', b', c'⟩ h
    have hh : table a b c = table a' b' c' := congrArg Subtype.val h
    obtain ⟨rfl, rfl, rfl⟩ := table_injective hh
    rfl
  have hsurj : Function.Surjective F := by
    rintro ⟨A, h⟩
    obtain ⟨a, b, c, rfl⟩ := (classification A).mp h
    exact ⟨(a, b, c), rfl⟩
  rw [← Nat.card_congr (Equiv.ofBijective F ⟨hinj, hsurj⟩), Nat.card_eq_fintype_card]
  decide

#print axioms classification
#print axioms four_cuts
#print axioms card_good
end Neutral.Walsh
