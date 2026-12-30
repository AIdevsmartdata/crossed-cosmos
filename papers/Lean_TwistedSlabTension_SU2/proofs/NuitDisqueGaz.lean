import NuitDisqueRecollement

/-!
Physical comparison after gluing. The measure dx may include the
common positive vacuum factor divided by the partition function.
The loss in truncation is multiplicative at both ends. The majorant
is a function of the flag set, applied before integrating the cores.
-/

set_option autoImplicit false
noncomputable section
namespace Disk
open MeasureTheory

variable {X Y V Flag : Type*} [MeasurableSpace X] [MeasurableSpace V]

def clear (empty : Flag) (b : Flag) : ℝ := by
  classical
  exact if b = empty then 1 else 0

def flagged (empty : Flag) (sharp : Flag → ℝ) (b : Flag) : ℝ := by
  classical
  exact if b = empty then 0 else sharp b

def upper (empty : Flag) (sharp : Flag → ℝ) (b : Flag) : ℝ :=
  clear empty b + flagged empty sharp b

/-- The nonnegative target gas is one on empty flags and dominated
by a function of the flags off the empty set. -/
structure Envelope (bad : X → Flag) (empty : Flag)
    (gas : X → ℝ) (sharp : Flag → ℝ) : Prop where
  pos : ∀ x, 0 ≤ gas x
  exact : ∀ x, bad x = empty → gas x = 1
  bound : ∀ x, bad x ≠ empty → gas x ≤ sharp (bad x)

omit [MeasurableSpace X] in
lemma Envelope.sandwich {bad : X → Flag} {empty : Flag} {gas : X → ℝ}
    {sharp : Flag → ℝ} (h : Envelope bad empty gas sharp) (x : X) :
    0 ≤ clear empty (bad x) ∧ clear empty (bad x) ≤ gas x ∧
    gas x ≤ upper empty sharp (bad x) ∧ 0 ≤ flagged empty sharp (bad x) := by
  classical
  by_cases hx : bad x = empty
  · simp [clear, upper, flagged, hx, h.exact x hx]
  · have hb := h.bound x hx
    simpa [clear, upper, flagged, hx] using
      (show 0 ≤ gas x ∧ gas x ≤ sharp (bad x) ∧ 0 ≤ sharp (bad x)
        from ⟨h.pos x, hb, (h.pos x).trans hb⟩)

def term (act g : X → ℝ) (f : Tile → X → ℝ) (E : Mark) (x : X) : ℝ :=
  Real.exp (-act x) * g x * prodOn f E x

omit [MeasurableSpace X] in
lemma term_le {act cut g g' : X → ℝ} {ε : ℝ}
    {f : Tile → X → ℝ} {E : Mark} {x : X}
    (hc : cut x - act x ≤ ε) (hg : 0 ≤ g x) (hg' : g x ≤ g' x)
    (hf : 0 ≤ prodOn f E x) :
    term act g f E x ≤ Real.exp ε * term cut g' f E x := by
  have he : Real.exp (-act x) ≤ Real.exp ε * Real.exp (-cut x) := by
    rw [← Real.exp_add, Real.exp_le_exp]
    linarith
  unfold term
  rw [← mul_assoc, ← mul_assoc]
  exact mul_le_mul_of_nonneg_right
    (mul_le_mul he hg' hg (mul_nonneg (Real.exp_pos _).le (Real.exp_pos _).le)) hf

lemma setIntegral_bound {dx : Measure X} {S : Set X} {f g : X → ℝ} {k : ℝ}
    (hf : Integrable f dx) (hg : Integrable g dx)
    (h : ∀ x, f x ≤ k * g x) :
    (∫ x in S, f x ∂dx) ≤ k * ∫ x in S, g x ∂dx := by
  rw [← integral_const_mul]
  exact integral_mono hf.integrableOn (hg.const_mul k).integrableOn h

variable (D : Core Y V) (dx : Measure X) (S : Bool → Set X)
    (coord : Tile → X → Option (Y × V)) (act cut gas : X → ℝ)
    (bad : X → Flag) (empty : Flag) (sharp : Flag → ℝ) (E : Mark)

def physical (a : Bool) (g : X → ℝ) : X → ℝ :=
  term act g (readAt D coord a) E

def badMass (x : X) : ℝ := Real.exp (-act x) * flagged empty sharp (bad x)

/-- Reference controls only. 'clean' is the reference integral with A.
The last integral has neither test A nor a supremum price. -/
structure Reference (p τ γ : ℝ) : Prop where
  clean : (∫ x in S false, physical D coord act E false (clear empty ∘ bad) x ∂dx)
    ∈ Set.Icc (p * (1 - τ)) (p * (1 + τ))
  dirty : (∫ x in S false, badMass act bad empty sharp x ∂dx) ≤ p * γ

structure Regular : Prop where
  truncated : ∀ a, ∀ ψ ∈ ({clear empty, upper empty sharp} : Set (Flag → ℝ)),
    Integrable (flagIntegrand D coord cut bad E a ψ) dx
  target : Integrable (physical D coord act E true gas) dx
  clean : Integrable (physical D coord act E false (clear empty ∘ bad)) dx
  dirty : Integrable (badMass act bad empty sharp) dx

variable {D dx S coord act cut gas bad empty sharp E}

omit [MeasurableSpace X] in
lemma test_range (D : Core Y V) (coord : Tile → X → Option (Y × V))
    (E : Mark) (x : X) :
    prodOn (readAt D coord false) E x ∈ Set.Icc (0 : ℝ) 1 := by
  constructor
  · exact Finset.prod_nonneg fun i _ => (D.local_test (coord i x)).1
  · exact Finset.prod_le_one (fun i _ => (D.local_test (coord i x)).1)
      (fun i _ => (D.local_test (coord i x)).2)

omit [MeasurableSpace X] in
lemma read_nonneg {B k ε : ℝ} (h : D.Filling B k ε)
    (coord : Tile → X → Option (Y × V)) (E : Mark) (x : X) :
    0 ≤ prodOn (readAt D coord true) E x :=
  Finset.prod_nonneg fun i _ => (D.local_bound h (coord i x)).1

omit [MeasurableSpace X] in
lemma upper_reference {ε : ℝ} (hc : ∀ x, |act x - cut x| ≤ ε)
    (hg : Envelope bad empty gas sharp) (coord : Tile → X → Option (Y × V))
    (E : Mark) (x : X) :
    flagIntegrand D coord cut bad E false (upper empty sharp) x ≤
      Real.exp ε * (physical D coord act E false (clear empty ∘ bad) x +
        badMass act bad empty sharp x) := by
  obtain ⟨h₁,_,_,h₂⟩ := hg.sandwich x
  obtain ⟨h₃,h₄⟩ := test_range D coord E x
  have he : Real.exp (-cut x) ≤ Real.exp ε * Real.exp (-act x) := by
    rw [← Real.exp_add, Real.exp_le_exp]
    linarith [(le_abs_self _).trans (hc x)]
  have hu : 0 ≤ upper empty sharp (bad x) := add_nonneg h₁ h₂
  have hd := mul_le_of_le_one_right
    (mul_nonneg (Real.exp_pos (-act x)).le h₂) h₄
  calc
    _ ≤ Real.exp ε * Real.exp (-act x) * upper empty sharp (bad x) *
        prodOn (readAt D coord false) E x :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right he hu) h₃
    _ = Real.exp ε * (physical D coord act E false (clear empty ∘ bad) x +
        badMass act bad empty sharp x * prodOn (readAt D coord false) E x) := by
      simp only [upper, physical, term, badMass, Function.comp_apply]
      ring
    _ ≤ _ := mul_le_mul_of_nonneg_left (add_le_add le_rfl hd) (Real.exp_pos _).le

/-- Exact truncation budget. There are exactly two factors exp ε.
No factor exp (184*k*B) occurs in this comparison. -/
theorem physical_bounds {B k ε₀ ε p τ γ : ℝ} {R : Type*} [MeasurableSpace R]
    (h : D.Filling B k ε₀) (c : Charts D dx S coord cut bad E R)
    (hc : ∀ x, |act x - cut x| ≤ ε) (hg : Envelope bad empty gas sharp)
    (hi : Regular D dx coord act cut gas bad empty sharp E)
    (hr : Reference D dx S coord act bad empty sharp E p τ γ) :
    let m := ∫ x in S (parity E), physical D coord act E true gas x ∂dx
    p * (Real.exp (-2 * ε) * (1 - τ)) ≤ m ∧
      m ≤ p * (Real.exp (2 * ε) * (1 + τ + γ)) := by
  let m := ∫ x in S (parity E), physical D coord act E true gas x ∂dx
  have ie := fun a => hi.truncated a (clear empty) (by simp)
  have iu := fun a => hi.truncated a (upper empty sharp) (by simp)
  have hpos := (Real.exp_pos ε).le
  constructor
  · have hlow : p * (1 - τ) ≤ Real.exp (2 * ε) * m := by
      calc
        _ ≤ _ := hr.clean.1
        _ ≤ Real.exp ε * (∫ x in S false,
            flagIntegrand D coord cut bad E false (clear empty) x ∂dx) := by
          refine setIntegral_bound hi.clean (ie false) fun x => ?_
          have h₁ := (hg.sandwich x).1
          exact term_le (act := act) (cut := cut) (g := clear empty ∘ bad)
            (g' := clear empty ∘ bad) (f := readAt D coord false) (x := x)
            (by linarith [(abs_le.mp (hc x)).1]) h₁ le_rfl (test_range D coord E x).1
        _ = Real.exp ε * (∫ x in S (parity E),
            flagIntegrand D coord cut bad E true (clear empty) x ∂dx) := by
          rw [c.glue h _ ie]
        _ ≤ Real.exp ε * (Real.exp ε * m) := by
          refine mul_le_mul_of_nonneg_left
            (setIntegral_bound (ie true) hi.target fun x => ?_) hpos
          exact term_le (act := cut) (cut := act) (g := clear empty ∘ bad)
            (g' := gas) (f := readAt D coord true) (x := x)
            (le_abs_self _ |>.trans (hc x)) (hg.sandwich x).1 (hg.sandwich x).2.1
              (read_nonneg h coord E x)
        _ = _ := by rw [← mul_assoc, ← Real.exp_add, two_mul]
    change p * (Real.exp (-2 * ε) * (1 - τ)) ≤ m
    rw [neg_mul, Real.exp_neg, show p * ((Real.exp (2 * ε))⁻¹ * (1 - τ)) =
        (Real.exp (2 * ε))⁻¹ * (p * (1 - τ)) by ring]
    exact (inv_mul_le_iff₀ (Real.exp_pos _)).mpr hlow
  · calc
      _ ≤ Real.exp ε * (∫ x in S (parity E),
          flagIntegrand D coord cut bad E true (upper empty sharp) x ∂dx) := by
        refine setIntegral_bound hi.target (iu true) fun x => ?_
        exact term_le (act := act) (cut := cut) (g := gas)
          (g' := upper empty sharp ∘ bad) (f := readAt D coord true) (x := x)
          (by linarith [(abs_le.mp (hc x)).1]) (hg.pos x) (hg.sandwich x).2.2.1
            (read_nonneg h coord E x)
      _ = Real.exp ε * (∫ x in S false,
          flagIntegrand D coord cut bad E false (upper empty sharp) x ∂dx) := by
        rw [c.glue h _ iu]
      _ ≤ Real.exp ε * (Real.exp ε * (∫ x in S false,
          (physical D coord act E false (clear empty ∘ bad) x +
            badMass act bad empty sharp x) ∂dx)) := by
        refine mul_le_mul_of_nonneg_left ?_ hpos
        exact setIntegral_bound (iu false) (hi.clean.add hi.dirty)
          (upper_reference hc hg coord E)
      _ ≤ Real.exp ε * (Real.exp ε * (p * (1 + τ) + p * γ)) := by
        rw [integral_add hi.clean.integrableOn hi.dirty.integrableOn]
        exact mul_le_mul_of_nonneg_left
          (mul_le_mul_of_nonneg_left (add_le_add hr.clean.2 hr.dirty) hpos) hpos
      _ = _ := by rw [two_mul, Real.exp_add]; ring

#print axioms physical_bounds

end Disk
