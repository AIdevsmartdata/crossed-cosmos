import NuitSignBMarkovLoi

/-! The two measurements use the pointwise weights (1 ± u)/2.
At a zero of u this is an independent fair toss. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph
open Markov
open scoped InnerProductSpace
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {P U : E →L[ℝ] E} {ψ φ : E} {d η : ℝ}

def pick (U : E →L[ℝ] E) (x : Bool) (v : E) : E :=
  (1/2:ℝ) • (v + val x • U v)

def pathVec (P U : E →L[ℝ] E) (ψ : E) (d : ℝ) :
    (ts : List ℝ) → Path ts.length → E
  | [], _ => ψ
  | t::ts, p => (P^tick d t) (pick U (p 0) (pathVec P U ψ d ts (tail p)))

def pathWeight (P U : E →L[ℝ] E) (ψ : E) (d : ℝ)
    (ts : List ℝ) (p : Path ts.length) : ℝ :=
  ⟪ψ, pathVec P U ψ d ts p⟫_ℝ

lemma abs_val (x : Bool) : |val x| = 1 := by cases x <;> norm_num [val]

lemma pick_lipschitz (s : System P U ψ φ d η) (x : Bool) (v w : E) :
    ‖pick U x v - pick U x w‖ ≤ ‖v-w‖ := by
  rw [pick,pick,←smul_sub,add_sub_add_comm,←smul_sub,←map_sub,
    norm_smul,Real.norm_eq_abs,abs_of_pos (by norm_num : (0:ℝ) < 1/2)]
  have hh := norm_add_le (v-w) (val x • U (v-w))
  rw [norm_smul,Real.norm_eq_abs,abs_val] at hh
  linarith only [hh,s.multiplier (v-w)]

def lift (ψ φ : E) (f : Bool → ℝ) :=
  ((f true + f false)/2) • ψ + ((f true - f false)/2) • φ

lemma vacuum_lift (s : System P U ψ φ d η) (f : Bool → ℝ) :
    ⟪ψ,lift ψ φ f⟫_ℝ = ∑ x, (1/2:ℝ) * f x := by
  rw [lift,inner_add_right,real_inner_smul_right,real_inner_smul_right,
    real_inner_self_eq_norm_sq,s.vacuum,s.orthogonal,Fintype.sum_bool]
  ring

lemma swap_lift (s : System P U ψ φ d η) (f : Bool → ℝ)
    (hf : ∀ x, f x ∈ Set.Icc (0:ℝ) 1) :
    ‖U (lift ψ φ f) - lift φ ψ f‖ ≤ η := by
  let a := (f true + f false)/2
  let b := (f true - f false)/2
  have hc : |a| + |b| ≤ 1 := by
    have hu := (hf true).1
    have hv := (hf false).1
    have hw := (hf true).2
    have hz := (hf false).2
    unfold a b
    rw [abs_of_nonneg (by positivity : 0 ≤ (f true + f false)/2)]
    cases le_total (f true) (f false) with
    | inl h => rw [abs_of_nonpos (by linarith : (f true - f false)/2 ≤ 0)]; linarith
    | inr h => rw [abs_of_nonneg (by linarith : 0 ≤ (f true - f false)/2)]; linarith
  have hη : 0 ≤ η := (norm_nonneg _).trans s.send
  unfold lift
  rw [map_add,map_smul,map_smul,add_sub_add_comm,←smul_sub,←smul_sub]
  refine (norm_add_le _ _).trans ?_
  rw [norm_smul,norm_smul,Real.norm_eq_abs,Real.norm_eq_abs]
  exact (add_le_add (mul_le_mul_of_nonneg_left s.send (abs_nonneg _))
    (mul_le_mul_of_nonneg_left s.receive (abs_nonneg _))).trans
      (by rw [←add_mul]; exact mul_le_of_le_one_left hη hc)

lemma pick_ideal (ψ φ : E) (f : Bool → ℝ) (x : Bool) :
    (1/2:ℝ) • (lift ψ φ f + val x • lift φ ψ f) =
    (f x / 2) • (ψ + val x • φ) := by
  cases x <;> simp only [lift,val,Bool.false_eq_true,if_false,if_true] <;> module

lemma pick_lift (s : System P U ψ φ d η) (f : Bool → ℝ) (x : Bool)
    (hf : ∀ y, f y ∈ Set.Icc (0:ℝ) 1) :
    ‖pick U x (lift ψ φ f) - (f x / 2) • (ψ + val x • φ)‖ ≤ η/2 := by
  rw [←pick_ideal,pick,←smul_sub,add_sub_add_left_eq_sub,←smul_sub,norm_smul,norm_smul,
    Real.norm_eq_abs,Real.norm_eq_abs,abs_val,abs_of_pos (by norm_num : (0:ℝ)<1/2)]
  linarith only [swap_lift s f hf]

#print axioms pick_lift
end Tension.Telegraph
