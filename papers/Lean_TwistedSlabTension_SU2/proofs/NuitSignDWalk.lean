import Mathlib

/-! A contraction close to an exchange on a two-dimensional subspace.
The error does not depend on the waiting times. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph
open Filter
open scoped Topology InnerProductSpace
set_option maxHeartbeats 550000
variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

structure System (P U : E →L[ℝ] E) (ψ φ : E) (d η : ℝ) : Prop where
  vacuum : ‖ψ‖ = 1
  first : ‖φ‖ = 1
  orthogonal : ⟪ψ,φ⟫_ℝ = 0
  energy : 0 ≤ d
  transfer : ∀ x, ‖P x‖ ≤ ‖x‖
  top : P ψ = ψ
  next : P φ = Real.exp (-d) • φ
  multiplier : ∀ x, ‖U x‖ ≤ ‖x‖
  send : ‖U ψ - φ‖ ≤ η
  receive : ‖U φ - ψ‖ ≤ η

variable {P U : E →L[ℝ] E} {ψ φ : E} {d η : ℝ}

def phase {α : Type} : List α → Bool
  | [] => false
  | _::s => !(phase s)

def waits {α : Type} [Add α] [Zero α] : List α → α
  | [] => 0
  | t::s => if phase s then waits s else t + waits s

def act (P U : E →L[ℝ] E) (ψ : E) : List ℕ → E
  | [] => ψ
  | n::s => (P^n) (U (act P U ψ s))

def mode (ψ φ : E) (b : Bool) := if b then φ else ψ

def factor (d : ℝ) (n : ℕ) := Real.exp (-d * (n:ℝ))

theorem factor_small {n : ℕ} (he : 0 ≤ d) : |factor d n| ≤ 1 := by
  rw [factor, abs_of_pos (Real.exp_pos _),Real.exp_le_one_iff]
  exact mul_nonpos_of_nonpos_of_nonneg (by linarith) (by positivity)

lemma cascade (P : E →L[ℝ] E) (h : ∀ x, ‖P x‖ ≤ ‖x‖) (n : ℕ) (x : E) :
    ‖(P ^ n) x‖ ≤ ‖x‖ := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ']
    exact (h _).trans ih

lemma power_mode (P : E →L[ℝ] E) (x : E) (a : ℝ) (h : P x = Real.exp (-a) • x)
    (n : ℕ) : (P ^ n) x = factor a n • x := by
  induction n with
  | zero => simp [factor]
  | succ n ih =>
    rw [pow_succ']
    change P ((P^n) x) = _
    rw [ih,map_smul,h,smul_smul,factor,factor,Nat.cast_succ,mul_add,mul_one,Real.exp_add]

lemma move (s : System P U ψ φ d η) (n : ℕ) (ts : List ℕ) :
    (P^n) (factor d (waits ts) • mode ψ φ (!(phase ts))) =
      factor d (waits (n::ts)) • mode ψ φ (phase (n::ts)) := by
  rw [map_smul,phase,waits]
  cases h : phase ts
  · simp only [Bool.not_false, Bool.false_eq_true,if_false,mode, if_true]
    rw [power_mode P φ d s.next,smul_smul,factor,factor,factor,Nat.cast_add,
      add_comm (n:ℝ),mul_add,Real.exp_add]
  · have hh : P ψ = Real.exp (-(0:ℝ)) • ψ := by simpa using s.top
    simp [mode,power_mode P ψ 0 hh,factor]

lemma turn (s : System P U ψ φ d η) (b : Bool) :
    ‖U (mode ψ φ b) - mode ψ φ (!b)‖ ≤ η := by
  cases b
  · exact s.send
  · exact s.receive

theorem walk (s : System P U ψ φ d η) (ts : List ℕ) :
    ‖act P U ψ ts - factor d (waits ts) • mode ψ φ (phase ts)‖ ≤ (ts.length:ℝ) * η := by
  induction ts with
  | nil => simp [act,factor,waits,phase,mode]
  | cons n ts ih =>
    rw [act,← move s n ts,←map_sub]
    refine (cascade P s.transfer n _).trans ?_
    let v := factor d (waits ts)
    let w := mode ψ φ (phase ts)
    have h₁ : ‖U (act P U ψ ts) - U (v • w)‖ ≤ (ts.length:ℝ) * η := by
      rw [← map_sub]; exact (s.multiplier _).trans ih
    have h₂ : ‖U (v • w) - v • mode ψ φ (!(phase ts))‖ ≤ η := by
      rw [map_smul,← smul_sub,norm_smul,Real.norm_eq_abs]
      exact (mul_le_of_le_one_left (norm_nonneg _) (factor_small s.energy)).trans (turn s _)
    rw [List.length_cons,Nat.cast_add,Nat.cast_one,add_mul,one_mul]
    exact (norm_sub_le_norm_sub_add_norm_sub _ (U (v • w)) _).trans (add_le_add h₁ h₂)

def moment (P U : E →L[ℝ] E) (ψ : E) (ts : List ℕ) : ℝ :=
  ⟪ψ,act P U ψ ts⟫_ℝ

theorem estimate (s : System P U ψ φ d η) (ts : List ℕ) :
    |moment P U ψ ts - (if phase ts then 0 else factor d (waits ts))| ≤
      (ts.length:ℝ) * η := by
  have he : ⟪ψ,factor d (waits ts) • mode ψ φ (phase ts)⟫_ℝ =
      (if phase ts then 0 else factor d (waits ts)) := by
    rw [real_inner_smul_right]
    cases phase ts <;> simp [mode,s.orthogonal,s.vacuum]
  rw [moment,← he,←inner_sub_right]
  refine (abs_real_inner_le_norm _ _).trans ?_
  rw [s.vacuum,one_mul]; exact walk s ts

#print axioms estimate
end Tension.Telegraph
