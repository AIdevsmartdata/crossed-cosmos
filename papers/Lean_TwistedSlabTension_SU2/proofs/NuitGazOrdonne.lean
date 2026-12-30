import Mathlib

/-!
Parallel transport on an ordered four-dimensional box. Extending
a section in a new direction costs at most one face defect for
each crossed bond in that direction.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.FrameGrid
set_option maxHeartbeats 600000
abbrev Dir := Fin 4
abbrev Pt := Dir → ℕ
abbrev Action (M : Type) := Pt → Dir → M → M
variable {M : Type} {v R : Pt} {i j : Dir}

def put (v : Pt) (i : Dir) (k : ℕ) : Pt := fun d => if d = i then k else v d
def go (v : Pt) (i : Dir) (k : ℕ) : Pt := fun d => v d + if d = i then k else 0
def up (v : Pt) (i : Dir) := go v i 1

@[simp] lemma put_self (v : Pt) (i : Dir) : put v i (v i) = v := by
  ext d
  by_cases hd : d = i <;> simp [put,hd]

@[simp] lemma put_val (v : Pt) (i : Dir) (m : ℕ) : put v i m i = m := by simp [put]

@[simp] lemma up_val (v : Pt) (i : Dir) : up v i i = v i + 1 := by simp [up,go]

lemma up_ne (v : Pt) (h : i ≠ j) : up v i j = v j := by simp [up,go,h.symm]

lemma put_put (v : Pt) (i : Dir) (k m : ℕ) : put (put v i k) i m = put v i m := by
  ext d
  by_cases hd : d = i <;> simp [put,hd]

lemma put_up (v : Pt) (i : Dir) (m : ℕ) : put (up v i) i m = put v i m := by
  ext d
  by_cases hd : d = i <;> simp [put,up,go,hd]

lemma up_put (v : Pt) (i : Dir) (m : ℕ) : up (put v i m) i = put v i (m+1) := by
  ext d
  by_cases hd : d = i <;> simp [put,up,go,hd]

lemma put_other (v : Pt) (h : i ≠ j) (m : ℕ) :
    put (up v i) j m = up (put v j m) i := by
  ext d
  by_cases hd : d = j <;> simp [put,up,go,hd,h.symm]

lemma up_up (v : Pt) (i j : Dir) : up (up v i) j = up (up v j) i := by
  ext d
  simp only [up,go]
  omega

lemma up_le (v : Pt) (i : Dir) : v ≤ up v i := by
  intro d
  simp [up,go]

lemma put_le (hv : v ≤ R) {k : ℕ} (hk : k ≤ R i) : put v i k ≤ R := by
  intro d
  by_cases hd : d = i
  · subst d; simpa using hk
  · simpa [put,hd] using hv d

def ray (A : Action M) (i : Dir) (f : Pt → M) (v : Pt) : ℕ → M
  | 0 => f (put v i 0)
  | m+1 => A (put v i m) i (ray A i f v m)

def grow (A : Action M) (i : Dir) (f : Pt → M) (v : Pt) := ray A i f v (v i)

lemma grow_base (A : Action M) (i : Dir) (f : Pt → M) (v : Pt) (h : v i = 0) :
    grow A i f v = f v := by
  unfold grow
  rw [h,ray,← h,put_self]

lemma grow_up (A : Action M) (i : Dir) (f : Pt → M) (v : Pt) :
    grow A i f (up v i) = A v i (grow A i f v) := by
  have he (m : ℕ) : ray A i f (up v i) m = ray A i f v m := by
    induction m with
    | zero => rw [ray,ray,put_up]
    | succ m ih => rw [ray,ray,ih,put_up]
  rw [grow,up_val,ray,put_up,put_self,he]
  rfl

variable [PseudoMetricSpace M] {δ C : ℝ} {A : Action M}

structure Smooth (A : Action M) (R : Pt) (δ : ℝ) : Prop where
  iso : ∀ v i x y, dist (A v i x) (A v i y) = dist x y
  err : ∀ v i j, i < j → up (up v i) j ≤ R → ∀ x,
    dist (A (up v i) j (A v i x)) (A (up v j) i (A v j x)) ≤ δ

def Good (A : Action M) (R : Pt) (i : Dir) (f : Pt → M) (C : ℝ) :=
  ∀ v, up v i ≤ R → dist (A v i (f v)) (f (up v i)) ≤ C

lemma Good.grow_more {f : Pt → M} (h : Good A R i f C) (ha : Smooth A R δ)
    (hij : i < j) (hδ : 0 ≤ δ) : Good A R i (grow A j f) (C + R j * δ) := by
  intro v hv
  let g := grow A j f
  have aux (m : ℕ) (hm : m ≤ R j) :
      dist (A (put v j m) i (g (put v j m))) (g (up (put v j m) i)) ≤ C + m * δ := by
    induction m with
    | zero =>
      have hw : up (put v j 0) i ≤ R := by
        rw [← put_other v hij.ne]
        exact put_le hv (Nat.zero_le _)
      unfold g
      rw [grow_base _ _ _ _ (put_val _ _ _),
        grow_base _ _ _ _ (by rw [up_ne _ hij.ne,put_val])]
      simpa using h _ hw
    | succ m ih =>
      let w := put v j m
      have hw : up (up w i) j ≤ R := by
        rw [up_up]
        unfold w
        rw [up_put,← put_other v hij.ne]
        exact put_le hv hm
      rw [← up_put,up_up _ j i]
      change dist (A (up w j) i (g (up w j))) (g (up (up w i) j)) ≤ _
      have hg (z : Pt) : g (up z j) = A z j (g z) := grow_up _ _ _ _
      rw [hg,hg]
      refine (dist_triangle _ (A (up w i) j (A w i (g w))) _).trans ?_
      rw [dist_comm (A (up w j) i _),ha.iso,Nat.cast_succ,add_mul,one_mul]
      linarith only [ha.err w i j hij hw (g w),show dist (A w i (g w)) (g (up w i)) ≤
        C + m*δ from ih (by omega)]
  have hh := ((up_le v i).trans hv) j
  have he := aux (v j) hh
  rw [put_self] at he
  exact he.trans (add_le_add_right (mul_le_mul_of_nonneg_right (by exact_mod_cast hh) hδ) _)

lemma grow_good (A : Action M) (R : Pt) (i : Dir) (f : Pt → M) :
    Good A R i (grow A i f) 0 :=
  fun v _ => by rw [grow_up,dist_self]

#print axioms Good.grow_more
end Disk.FrameGrid
