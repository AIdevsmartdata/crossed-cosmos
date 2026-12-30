import NuitSignDPath

/-! A direct comparison of all cylinder probabilities with two-state
transition probabilities. Times are rounded before any aggregation. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph
open Markov
open scoped InnerProductSpace
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {P U : E →L[ℝ] E} {ψ φ : E} {d η : ℝ}

lemma tick_price (hd : 0 < d) {t : ℝ} (ht : 0 ≤ t) :
    |factor d (tick d t) - Real.exp (-t)| ≤ d := by
  obtain ⟨hl,hu⟩ := tick_bounds hd ht
  let x := d * (tick d t:ℝ)
  have hx : 0 ≤ x := by unfold x; positivity
  change x ≤ t at hl
  change t ≤ x+d at hu
  rw [factor,neg_mul]
  change |Real.exp (-x) - Real.exp (-t)| ≤ d
  rw [abs_of_nonneg (sub_nonneg.mpr (Real.exp_le_exp.mpr (by linarith)))]
  have he := mul_le_mul_of_nonneg_right (Real.add_one_le_exp (x-t))
    (Real.exp_pos (-x)).le
  rw [← Real.exp_add,show x - t + -x = -t by ring] at he
  have hz := mul_le_of_le_one_right (sub_nonneg.mpr hl)
    (Real.exp_le_one_iff.mpr (neg_nonpos.mpr hx))
  linarith

lemma evolve_ideal (ψ φ : E) (x : Bool) (t a : ℝ) :
    lift ψ φ (fun y => step t y x * a) =
      (a/2) • (ψ + val x • (Real.exp (-t) • φ)) := by
  cases x <;> simp only [lift,step,val,Bool.false_eq_true,Bool.true_eq_false,if_false,if_true] <;> module

lemma evolve_cost (s : System P U ψ φ d η) (hd : 0 < d) (x : Bool)
    {t a : ℝ} (ht : 0 ≤ t) (ha : a ∈ Set.Icc (0:ℝ) 1) :
    ‖(P ^ tick d t) ((a/2) • (ψ + val x • φ)) -
      lift ψ φ (fun y => step t y x * a)‖ ≤ d/2 := by
  have hh : P ψ = Real.exp (-(0:ℝ)) • ψ := by simpa using s.top
  have hz := power_mode P ψ 0 hh (tick d t)
  simp only [factor,neg_zero,zero_mul,Real.exp_zero,one_smul] at hz
  rw [evolve_ideal,map_smul,map_add,map_smul,hz,power_mode P φ d s.next,
      ← smul_sub,add_sub_add_left_eq_sub,←smul_sub,←sub_smul,
      norm_smul,norm_smul,norm_smul,s.first,mul_one,
      Real.norm_eq_abs, Real.norm_eq_abs, Real.norm_eq_abs, abs_val,one_mul,
      abs_of_nonneg (div_nonneg ha.1 (by norm_num))]
  exact (mul_le_mul (by linarith only [ha.2] : a/2 ≤ 1/2)
    (tick_price hd ht) (abs_nonneg _) (by norm_num)).trans (by linarith)

lemma sum_bound (ts : List ℝ) (ht : ∀ t ∈ ts, 0 ≤ t)
    (p : Path ts.length) (x : Bool) : given ts x p ∈ Set.Icc (0:ℝ) 1 := by
  refine ⟨given_nonneg ts ht x p,?_⟩
  exact (Finset.single_le_sum (f:=given ts x)
    (fun q _ => given_nonneg ts ht x q) (Finset.mem_univ p)).trans_eq (given_norm ts x)

theorem path_cost (s : System P U ψ φ d η) (hd : 0 < d) (ts : List ℝ)
    (ht : ∀ t ∈ ts, 0 ≤ t) (p : Path ts.length) :
    ‖pathVec P U ψ d ts p - lift ψ φ (fun y => given ts y p)‖ ≤
      ts.length * ((η + d)/2) := by
  induction ts with
  | nil => simp [pathVec,lift,given]
  | cons t ts ih =>
    obtain ⟨ht,hp⟩ := List.forall_mem_cons.mp ht
    let x := p 0
    let f := fun y => given ts y (tail p)
    have hf : ∀ y, f y ∈ Set.Icc (0:ℝ) 1 := sum_bound ts hp (tail p)
    have h₁ := (pick_lipschitz s x _ _).trans (ih hp (tail p))
    have h₂ := pick_lift s f x hf
    have h₃ := evolve_cost s hd x ht (hf x)
    have h₄ := (norm_sub_le_norm_sub_add_norm_sub _ _ _).trans (add_le_add h₁ h₂)
    have hh := (cascade P s.transfer (tick d t) _).trans h₄
    rw [map_sub] at hh
    rw [pathVec]
    conv_rhs => rw [List.length_cons,Nat.cast_succ]
    exact (norm_sub_le_norm_sub_add_norm_sub _ _ _).trans ((add_le_add hh h₃).trans
      (by linarith))

theorem approx_law (s : System P U ψ φ d η) (hd : 0 < d) (ts : List ℝ)
    (ht : ∀ t ∈ ts, 0 ≤ t) (p : Path ts.length) :
    |pathWeight P U ψ d ts p - law ts p| ≤ (ts.length:ℝ) * ((η + d)/2) := by
  have hl := vacuum_lift s (fun y => given ts y p)
  rw [pathWeight,law,←hl,←inner_sub_right]
  refine (abs_real_inner_le_norm _ _).trans ?_
  rw [s.vacuum,one_mul]
  exact path_cost s hd ts ht p

#print axioms approx_law
end Tension.Telegraph
