import NuitDisqueTore

/-!
Cauchy-Schwarz at a pair of boundary planes gives the doubling
inequality for every marking of cell tests.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Chess
open MeasureTheory Filter
set_option maxHeartbeats 3200000

variable {X : Type*} [MeasurableSpace X] {μ : Measure X}

lemma cauchy {f g : X → ℝ}
    (hi : Integrable (fun x => f x * g x) μ)
    (hf : Integrable (fun x => f x ^ 2) μ) (hg : Integrable (fun x => g x ^ 2) μ) :
    (∫ x, f x * g x ∂μ)^2 ≤ (∫ x, f x ^ 2 ∂μ) * (∫ x, g x ^ 2 ∂μ) := by
  let A := ∫ x, f x ^ 2 ∂μ
  let B := ∫ x, g x ^ 2 ∂μ
  let C := ∫ x, f x * g x ∂μ
  have ha : 0 ≤ A := integral_nonneg fun x => sq_nonneg _
  have hb : 0 ≤ B := integral_nonneg fun x => sq_nonneg _
  have h (u : ℝ) : 0 ≤ u^2 * A - 2*u*C + B := by
    have hfg : Integrable (fun x => u^2 * f x ^ 2 - 2*u*(f x * g x)) μ :=
      (hf.const_mul _).sub (hi.const_mul _)
    unfold A B C
    rw [← integral_const_mul, ← integral_const_mul,
      ← integral_sub (hf.const_mul _) (hi.const_mul _),
      ← integral_add hfg hg]
    exact integral_nonneg fun x => by
      change (0:ℝ) ≤ u^2 * f x^2 - 2*u*(f x*g x) + g x^2
      nlinarith only [sq_nonneg (u*f x-g x)]
  change C^2 ≤ A*B
  rcases ha.eq_or_lt with he | hp
  · have hc : C = 0 := by
      by_contra hn
      have hh := h ((B+1)/(2*C))
      rw [← he, mul_zero] at hh
      have hc : 2*((B+1)/(2*C))*C = B+1 := by field_simp
      linarith
    simp [hc, ← he]
  · have hh := h (C/A)
    field_simp at hh
    nlinarith only [hh]

variable {α : Type*} [Fintype α] {edge : α → α → Bool}

structure Split (F : Pattern α → ℝ) (r : Mirror edge) where
  R : Type
  mr : MeasurableSpace R
  dr : Measure R
  v : Pattern α → Bool → R → ℝ
  mixed : ∀ S, F S = ∫ x, v S true x * v S false x ∂dr
  doubled : ∀ S b, F (r.double S b) = ∫ x, v S b x ^ 2 ∂dr
  pair : ∀ S, Integrable (fun x => v S true x * v S false x) dr
  square : ∀ S b, Integrable (fun x => v S b x ^ 2) dr

omit [Fintype α] in
lemma Split.inequality {F : Pattern α → ℝ} {r : Mirror edge} (d : Split F r)
    (S : Pattern α) : F S ^ 2 ≤ F (r.double S true) * F (r.double S false) := by
  letI := d.mr
  rw [d.mixed S, d.doubled, d.doubled]
  exact cauchy (d.pair S) (d.square S true) (d.square S false)

def marked (A : α → Set X) (S : Pattern α) : Set X :=
  {z | ∀ i, S i = true → z ∈ A i}

def weight (μ : Measure X) (A : α → Set X) (S : Pattern α) : ℝ := μ.real (marked A S)

variable [IsProbabilityMeasure μ]

lemma singleton (g : Board α) (A : α → Set X)
    (hs : ∀ r : Mirror g.edge, g.allowed r → Nonempty (Split (weight μ A) r))
    {c : ℝ} (hc : 0 < c) (hu : μ.real (⋂ i, A i) ≤ c ^ Fintype.card α)
    (i : α) : μ.real (A i) ≤ c := by
  classical
  have hz : weight μ A (fun _ => false) = 1 := by simp [weight, marked]
  have hd : Doubling g (weight μ A) := by
    intro r hr
    obtain ⟨d⟩ := hs r hr
    exact d.inequality
  have hu' : weight μ A (fun _ => true) ≤ c ^ Fintype.card α := by
    have he : marked A (fun _ => true) = ⋂ i, A i := by ext z; simp [marked]
    rwa [weight, he]
  let S := fun j : α => decide (i = j)
  have he : marked A S = A i := by ext z; simp [marked,S]
  have hn : size S = 1 := by simp [size, S]
  have h := estimate g (weight μ A) (fun _ => measureReal_nonneg) hz hd hc hu' S
  rwa [weight, he, hn, pow_one] at h

open Torus
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {m : ℕ} [NeZero (m+m)]

theorem reflected (A : Grid ι m → Set X)
    (hs : ∀ (i : ι) (a : Circle m), Nonempty (Split (weight μ A) (reflection i a)))
    {c : ℝ} (hc : 0 < c) (hu : μ.real (⋂ i, A i) ≤ c ^ Fintype.card (Grid ι m))
    (i : Grid ι m) : μ.real (A i) ≤ c := by
  apply singleton (board ι m) A _ hc hu i
  rintro r ⟨j,a,rfl⟩
  exact hs j a

#print axioms reflected
end Disk.Chess
