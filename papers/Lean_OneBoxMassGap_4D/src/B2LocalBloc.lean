/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2LocalMat

/-! Local bound with an arbitrary low cluster. The thermal weight of the
cluster may be near one even when no individual level has macroscopic
weight. The only tail quantity is a first moment with logarithmic weight. -/
noncomputable section
namespace YM.B2Local.Cluster
open scoped Matrix BigOperators ComplexConjugate
open B2Matrix
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {μ x : ι × ι → ℝ}
    {p b : ι → ℝ} {q δ R : ℝ}

def head (μ : ι×ι → ℝ) (G : Finset ι) :=
  ∑ i ∈ G, ∑ j ∈ G, μ (i,j)

def missed (μ : ι×ι → ℝ) (G : Finset ι) (z : ι×ι) :=
  if z.1 ∈ G ∧ z.2 ∉ G then 0 else μ z

def outside (p : ι → ℝ) (G : Finset ι) :=
  ∑ i ∈ Gᶜ, p i

def tail (p b : ι → ℝ) (G : Finset ι) :=
  ∑ i ∈ Gᶜ, p i * b i

def entropy (p b : ι → ℝ) :=
  ∑ i, p i * b i * Real.log (1+b i)

lemma missed_total (G : Finset ι) (hr : ∀ i, ∑ j, μ (i,j) = p i * b i) :
    (∑ z, missed μ G z) = head μ G + tail p b G := by
  rw [Fintype.sum_prod_type, ← Finset.sum_add_sum_compl G]
  congr 1
  · apply Finset.sum_congr rfl
    intro i hi
    simp only [missed,hi,true_and,ite_not]
    rw [← Finset.sum_filter]
    simp
  · apply Finset.sum_congr rfl
    intro i hi
    have hn := Finset.mem_compl.mp hi
    simpa [missed,hn] using hr i

lemma missed_bounds (hμ : ∀ z, 0 ≤ μ z) (G : Finset ι) (z : ι×ι) :
    0 ≤ missed μ G z ∧ missed μ G z ≤ μ z := by
  unfold missed
  split_ifs <;> simp [hμ]

lemma missed_cs (hμ : ∀ z, 0 ≤ μ z) (G : Finset ι) (x : ι × ι → ℝ) :
    (∑ z, missed μ G z * x z) ≤ Real.sqrt ((∑ z, missed μ G z) * corr μ x 2) := by
  let a := missed μ G
  let b := fun z => μ z * (x z)^2
  have ha (z) : 0 ≤ a z := (missed_bounds hμ G z).1
  have hb (z) : 0 ≤ b z := mul_nonneg (hμ z) (sq_nonneg _)
  have he (z) : a z * x z ≤ Real.sqrt (a z) * Real.sqrt (b z) := by
    rw [← Real.sqrt_mul (ha z)]
    apply Real.le_sqrt_of_sq_le
    rw [mul_pow,sq (a z),mul_assoc]
    exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right
      (missed_bounds hμ G z).2 (sq_nonneg _)) (ha z)
  refine (Finset.sum_le_sum (s:=Finset.univ) (fun z _ => he z)).trans ?_
  have h := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun z => Real.sqrt (a z)) (fun z => Real.sqrt (b z))
  simp only [Real.sq_sqrt (ha _), Real.sq_sqrt (hb _)] at h
  exact Real.le_sqrt_of_sq_le h

/-- Only transitions from G to its complement are required to be fast. -/
theorem weighted (hμ : ∀ z, 0 ≤ μ z) (hx : ∀ z, 0 ≤ x z)
    (hq : 0 ≤ q) (hδ : 0 ≤ δ) (G : Finset ι)
    (hr : ∀ i, ∑ j, μ (i,j) = p i * b i)
    (hgap : ∀ i ∈ G, ∀ j ∉ G, x (i,j) ≤ q+δ) :
    leak μ x q ≤ δ * corr μ x 0 +
      Real.sqrt ((head μ G + tail p b G) * corr μ x 2) := by
  rw [← missed_total G hr]
  refine le_trans ?_ (add_le_add_right (missed_cs hμ G x) _)
  simp only [corr,Finset.mul_sum, ← Finset.sum_add_distrib,pow_zero,mul_one]
  refine Finset.sum_le_sum ?_
  rintro ⟨i,j⟩ _
  unfold missed
  split_ifs with h
  · rw [zero_mul,add_zero,mul_comm δ]
    exact mul_le_mul_of_nonneg_left (max_le
      (by linarith only [hgap i h.1 j h.2]) hδ) (hμ _)
  · exact le_add_of_nonneg_of_le (mul_nonneg hδ (hμ _))
      (mul_le_mul_of_nonneg_left (max_le (sub_le_self _ hq) (hx _)) (hμ _))

lemma entropy_tail (hp : ∀ i, 0 ≤ p i) (hb : ∀ i, 0 ≤ b i) (hR : 0 < R)
    (G : Finset ι) :
    tail p b G ≤ R * outside p G + entropy p b / Real.log (1+R) := by
  have hl := Real.log_pos (by linarith : 1 < 1+R)
  have he (i : ι) : 0 ≤ p i * b i * Real.log (1+b i) :=
    mul_nonneg (mul_nonneg (hp i) (hb i)) (Real.log_nonneg (by linarith [hb i]))
  have hsum : ∑ i ∈ Gᶜ, p i * b i * Real.log (1+b i) ≤ entropy p b :=
    Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _) (fun i _ _ => he i)
  refine le_trans ?_ (add_le_add_right (div_le_div_of_nonneg_right hsum hl.le) _)
  rw [outside, Finset.mul_sum, Finset.sum_div, ← Finset.sum_add_distrib]
  refine Finset.sum_le_sum ?_
  intro i _
  rcases le_total (b i) R with h|h
  · rw [mul_comm R]
    exact le_add_of_le_of_nonneg (mul_le_mul_of_nonneg_left h (hp i))
      (div_nonneg (he i) hl.le)
  · refine le_add_of_nonneg_of_le (mul_nonneg hR.le (hp i)) ?_
    rw [le_div_iff₀ hl]
    exact mul_le_mul_of_nonneg_left
      (Real.log_le_log (by linarith : 0 < 1+R) (by linarith)) (mul_nonneg (hp _) (hb _))

theorem log_bound (hμ : ∀ z, 0 ≤ μ z) (hx : ∀ z, 0 ≤ x z)
    (hq : 0 ≤ q) (hδ : 0 ≤ δ) (G : Finset ι) (hR : 0 < R)
    (hp : ∀ i, 0 ≤ p i) (hb : ∀ i, 0 ≤ b i)
    (hr : ∀ i, ∑ j, μ (i,j) = p i * b i)
    (hgap : ∀ i ∈ G, ∀ j ∉ G, x (i,j) ≤ q+δ) :
    leak μ x q ≤ δ * corr μ x 0 + Real.sqrt
      ((head μ G + (R*outside p G + entropy p b / Real.log (1+R))) * corr μ x 2) :=
  (weighted hμ hx hq hδ G hr hgap).trans (add_le_add_right
    (Real.sqrt_le_sqrt (mul_le_mul_of_nonneg_right
      (add_le_add_right (entropy_tail hp hb hR G) _) (corr_nonneg hμ hx 2))) _)

#print axioms weighted
#print axioms log_bound
end YM.B2Local.Cluster

