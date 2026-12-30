import NuitSignDTick

/-! Stationary two-state transition probabilities and finite path laws.
The first wait starts at a uniform state before any observation. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph.Markov
set_option maxHeartbeats 550000

def val (x : Bool) : ℝ := if x then 1 else -1

def step (t : ℝ) (x y : Bool) : ℝ :=
  if x = y then (1 + Real.exp (-t))/2 else (1 - Real.exp (-t))/2

lemma step_nonneg {t : ℝ} (ht : 0 ≤ t) (x y : Bool) : 0 ≤ step t x y := by
  unfold step
  split
  · positivity
  · exact div_nonneg (sub_nonneg.mpr (Real.exp_le_one_iff.mpr (neg_nonpos.mpr ht))) zero_le_two

lemma step_zero (x y : Bool) : step 0 x y = if x = y then 1 else 0 := by
  simp only [step, neg_zero,Real.exp_zero]
  split <;> norm_num

lemma row (t : ℝ) (x : Bool) : ∑ y, step t x y = 1 := by
  rw [Fintype.sum_bool]
  cases x <;> simp [step] <;> ring

lemma step_le_one {t : ℝ} (ht : 0 ≤ t) (x y : Bool) : step t x y ≤ 1 :=
  (Finset.single_le_sum (f := step t x) (fun z _ => step_nonneg ht x z)
    (Finset.mem_univ y)).trans_eq (row t x)

lemma stationary (t : ℝ) (y : Bool) : ∑ x, (1/2:ℝ) * step t x y = 1/2 := by
  rw [Fintype.sum_bool]
  cases y <;> simp [step] <;> ring

lemma semigroup (s t : ℝ) (x z : Bool) :
    ∑ y, step s x y * step t y z = step (s+t) x z := by
  rw [Fintype.sum_bool]
  cases x <;> cases z <;> simp [step,Real.exp_add] <;> ring

lemma mean (t : ℝ) (x : Bool) : ∑ y, step t x y * val y = val x * Real.exp (-t) := by
  rw [Fintype.sum_bool]
  cases x <;> simp [step,val] <;> ring

abbrev Path (n : ℕ) := Fin n → Bool

def push {n : ℕ} (x : Bool) (p : Path n) : Path (n+1) :=
  @Fin.cons n (fun _ => Bool) x p

def tail {n : ℕ} (p : Path (n+1)) : Path n := fun i => p i.succ

lemma push_zero {n : ℕ} (x : Bool) (p : Path n) : push x p 0 = x :=
  Fin.cons_zero ..

lemma tail_push {n : ℕ} (x : Bool) (p : Path n) : tail (push x p) = p := by
  funext i
  simp only [tail,push,Fin.cons_succ]

def splitPath (n : ℕ) : Bool × Path n ≃ Path (n+1) where
  toFun z := push z.1 z.2
  invFun p := (p 0,tail p)
  left_inv z := Prod.ext (push_zero z.1 z.2) (tail_push z.1 z.2)
  right_inv p := by
    funext i
    refine Fin.cases ?_ (fun j => ?_) i
    · exact push_zero (p 0) (tail p)
    · simp only [push,Fin.cons_succ,tail]

lemma sum_paths {n : ℕ} (f : Path (n+1) → ℝ) :
    ∑ p, f p = ∑ x : Bool, ∑ q : Path n, f (push x q) := by
  rw [← Equiv.sum_comp (splitPath n),Fintype.sum_prod_type]
  rfl

def given : (ts : List ℝ) → Bool → Path ts.length → ℝ
  | [], _, _ => 1
  | t::ts, x, p => step t x (p 0) * given ts (p 0) (tail p)

def law (ts : List ℝ) (p : Path ts.length) : ℝ := ∑ x, (1/2:ℝ) * given ts x p

lemma given_nonneg (ts : List ℝ) (ht : ∀ t ∈ ts, 0 ≤ t)
    (x : Bool) (p : Path ts.length) : 0 ≤ given ts x p := by
  induction ts generalizing x with
  | nil => exact zero_le_one
  | cons t ts ih =>
    rw [given]
    exact mul_nonneg (step_nonneg (ht t List.mem_cons_self) _ _)
      (ih (fun u hu => ht u (List.mem_cons_of_mem _ hu)) _ _)

lemma law_nonneg (ts : List ℝ) (ht : ∀ t ∈ ts, 0 ≤ t)
    (p : Path ts.length) : 0 ≤ law ts p :=
  Finset.sum_nonneg fun x _ => mul_nonneg (by norm_num) (given_nonneg ts ht x p)

lemma given_norm (ts : List ℝ) (x : Bool) : ∑ p, given ts x p = 1 := by
  induction ts generalizing x with
  | nil => simp [given]
  | cons t ts ih =>
    refine (sum_paths (n := ts.length) (given (t::ts) x)).trans ?_
    simp only [given,push_zero,tail_push,← Finset.mul_sum,ih,mul_one,row]

lemma law_norm (ts : List ℝ) : ∑ p, law ts p = 1 := by
  unfold law
  rw [Finset.sum_comm]
  simp only [← Finset.mul_sum,given_norm,Fintype.sum_bool]
  norm_num

lemma law_nil (p : Path 0) : law [] p = 1 := by
  norm_num [law,given,Fintype.sum_bool]

lemma law_cons (t : ℝ) (ts : List ℝ) (p : Path (ts.length+1)) :
    law (t::ts) p = (1/2:ℝ) * given ts (p 0) (tail p) := by
  simp only [law,given,←mul_assoc,← Finset.sum_mul,stationary]

lemma first_wait (s t : ℝ) (ts : List ℝ) (p : Path (ts.length+1)) :
    law (s::ts) p = law (t::ts) p := by rw [law_cons,law_cons]

#print axioms law_norm
#print axioms law_nonneg
#print axioms semigroup
#print axioms first_wait
end Tension.Telegraph.Markov
