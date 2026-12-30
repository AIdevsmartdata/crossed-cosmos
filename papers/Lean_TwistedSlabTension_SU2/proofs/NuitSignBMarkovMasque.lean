import NuitSignBMarkovLoi

/-! Skipped observations postpone the clock of the next retained observation.
All signed products are reduced to the same telegraph formula. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph.Markov
set_option maxHeartbeats 550000

def delay (t : ℝ) : List ℝ → List ℝ
  | [] => []
  | s::ts => (t+s)::ts

def select (t : ℝ) (keep : Bool) (ts : List ℝ) := if keep then t::ts else delay t ts

def masked : (ts : List ℝ) → Path ts.length → List ℝ
  | [], _ => []
  | t::ts, a => select t (a 0) (masked ts (tail a))

def code {n : ℕ} (a p : Path n) : ℝ := ∏ i, if a i then val (p i) else 1

lemma code_cons {n : ℕ} (a p : Path (n+1)) :
    code a p = (if a 0 then val (p 0) else 1) * code (tail a) (tail p) := by
  rw [code,Fin.prod_univ_succ]
  rfl

lemma masked_all (ts : List ℝ) : masked ts (fun _ => true) = ts := by
  induction ts with
  | nil => rfl
  | cons t ts ih => exact congrArg (t :: ·) ih

lemma masked_nonneg (ts : List ℝ) (h : ∀ t ∈ ts, 0 ≤ t) (a : Path ts.length) :
    ∀ t ∈ masked ts a, 0 ≤ t := by
  induction ts with
  | nil => simp [masked]
  | cons t ts ih =>
    have ht := h t List.mem_cons_self
    have hh := ih (fun s hs => h s (List.mem_cons_of_mem _ hs)) (tail a)
    rw [masked,select]
    split
    · exact List.forall_mem_cons.mpr ⟨ht,hh⟩
    · cases hys : masked ts (tail a) with
      | nil => simp [delay]
      | cons s ys =>
        rw [hys] at hh
        obtain ⟨hs,hy⟩ := List.forall_mem_cons.mp hh
        exact List.forall_mem_cons.mpr ⟨add_nonneg ht hs,hy⟩

lemma phase_delay (t : ℝ) (ts : List ℝ) : phase (delay t ts) = phase ts := by
  cases ts <;> rfl

lemma waits_delay (t : ℝ) (ts : List ℝ) :
    waits (delay t ts) = if phase ts then t + waits ts else waits ts := by
  cases ts with
  | nil => rfl
  | cons s ts =>
    cases h : phase ts <;> simp [delay,waits,phase,h,add_assoc]

def conditional (ts : List ℝ) (x : Bool) :=
  (if phase ts then val x else 1) * Real.exp (-waits ts)

lemma update (t : ℝ) (ts : List ℝ) (keep x : Bool) :
    ∑ y, step t x y * (if keep then val y else 1) * conditional ts y =
      conditional (select t keep ts) x := by
  rw [Fintype.sum_bool]
  cases keep <;> cases h : phase ts <;> cases x <;>
    simp [step,val,conditional,select,phase_delay,waits_delay,phase,waits,h,
      Real.exp_add] <;> ring

lemma average (ts : List ℝ) : ∑ x, (1/2:ℝ) * conditional ts x = telegraph ts := by
  rw [Fintype.sum_bool]
  cases h : phase ts <;> simp [telegraph,conditional,val,h]
  ring

end Tension.Telegraph.Markov
