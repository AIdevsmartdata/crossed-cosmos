import UB_N_Centered
import UB_N_Phase
import UB_N_Tail
import UB_N_Compare

/-! A quantitative bound for two eigenvectors in one real character, on a
finite stationary space. The expectation bound for the real phase avoids
a square-root loss. The space may change in a sequence of applications. -/
noncomputable section
namespace Neutral
variable {X : Type} [Fintype X]

theorem same_bound (M : Chain X) {r : X → X → Prop} {a b lam gamma : ℝ}
    (f g : X → ℝ) (h : Gap M r a) (hc : SameSign r f g)
    (hf : ∀ x, M.P f x = lam*f x) (hg : ∀ x, M.P g x = gamma*g x)
    (nf : M.E (fun x => f x ^ 2) = 1) (ng : M.E (fun x => g x ^ 2) = 1)
    (ho : M.E (fun x => f x * g x) = 0)
    (hb : 0 < b) (hbg : b ≤ gamma) (n : ℕ) :
    let d := Real.sqrt (2*(1-lam)/(1-a))
    gamma ≤ a + d^2 + 2/(b^(2*n)) * (1-lam+2*d) + 4*(a/b)^(2*n) := by
  intro d
  have hd : 0 ≤ d := Real.sqrt_nonneg _
  have h2 : d^2 = 2*(1-lam)/(1-a) := Real.sq_sqrt
    (div_nonneg (mul_nonneg (by norm_num) (sub_nonneg.mpr (eigen_le_one M f hf nf)))
      (sub_nonneg.mpr h.lt.le))
  obtain ⟨if', ig, iv⟩ := hc.fixed
  have hc' := compare M f g (phase f) h iv (phase_sq f) (delta_nonneg f) hg ng ho
    (phase_dist M f h if' hf nf hd h2)
  have ht := tail M g h ig hg ng hb hbg n (fun x y => 1-phase f x * phase f y)
    (fun x y => ⟨delta_nonneg f x y, delta_le f x y⟩)
  have hmul := mul_le_mul_of_nonneg_left (phase_delta M f h if' hf nf hd h2)
    (show 0 ≤ 2/(b^(2*n)) by positivity)
  linarith only [hc', ht, hmul]

#print axioms same_bound
end Neutral
