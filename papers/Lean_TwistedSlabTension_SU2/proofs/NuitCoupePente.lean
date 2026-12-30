import Slope

/-!
Symmetry of the positive traces controls the error of the limiting
free-energy slope. The comparison along the dyadic sequence is one-sided.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sector

open Filter
open scoped Topology
set_option maxHeartbeats 600000
variable {S : Sector} {L M t : ℕ} {g f : ℝ}

def LightTail (S : Sector) (L : ℕ) (g : ℝ) : Prop :=
  ∀ M : ℕ, L ≤ M → ∀ t : ℕ, M ≤ 3*t →
    S.r M t ≤ (1/2:ℝ) * Real.exp (-g * (t:ℝ))

theorem log_form (S : Sector) (hm : 1 ≤ M) (ht : 1 ≤ t) :
    Real.log (S.Y M t) = (t:ℝ) * Real.log (S.top M) + Real.log (1 + S.r M t) := by
  have hp := S.r_nonneg hm ht
  have ha := S.top_pos M hm
  rw [S.form M t hm ht, Real.log_mul (by positivity) (by positivity), Real.log_pow]

lemma LightTail.log_bounds (h : LightTail S L g)
    (hl : L ≤ M) (hm : 1 ≤ M) (ht : 1 ≤ t) (he : M ≤ 3*t) :
    0 ≤ Real.log (1 + S.r M t) ∧
    Real.log (1 + S.r M t) ≤ (1/2:ℝ) * Real.exp (-g * (t:ℝ)) := by
  have hv := S.r_nonneg hm ht
  exact ⟨Real.log_nonneg (by linarith), (Real.log_le_sub_one_of_pos
    (by positivity : 0 < 1 + S.r M t)).trans (by linarith only [h M hl t he])⟩

lemma LightTail.step (h : LightTail S L g) (hg : 0 ≤ g) (hl : L ≤ M) (hm : 1 ≤ M) :
    Real.log (S.top M) / (M:ℝ) - Real.exp (-g*(M:ℝ)) / (3*(M:ℝ)^2) ≤
    Real.log (S.top (2*M)) / ((2*M:ℕ):ℝ) -
      Real.exp (-g*((2*M:ℕ):ℝ)) / (3*((2*M:ℕ):ℝ)^2) := by
  have hm' : 1 ≤ 2*M := by omega
  have eq := congrArg Real.log (S.sym M (2*M) hm hm')
  rw [S.log_form hm hm',S.log_form hm' hm] at eq
  have hu := (h.log_bounds (by omega : L ≤ 2*M) hm' hm (by omega)).2
  have hv := (h.log_bounds hl hm hm' (by omega)).1
  have hw : Real.exp (-g*((2*M:ℕ):ℝ)) ≤ Real.exp (-g*(M:ℝ)) :=
    Real.exp_le_exp.mpr (mul_le_mul_of_nonpos_left
      (by exact_mod_cast (show M ≤ 2*M by omega)) (neg_nonpos.mpr hg))
  have hp : (0:ℝ) < M := by exact_mod_cast hm
  push_cast at eq hw ⊢
  generalize Real.exp (-g * (M:ℝ)) = x at hu hw ⊢
  generalize Real.exp (-g * (2*(M:ℝ))) = y at hw ⊢
  field_simp
  linarith only [eq,hu,hv,hw]

lemma LightTail.slope_error (h : LightTail S L g) (hg : 0 ≤ g)
    (lim : Tendsto (fun n : ℕ => Real.log (S.top n) / (n:ℝ)) atTop (𝓝 f))
    (hl : L ≤ M) (hm : 1 ≤ M) :
    Real.log (S.top M) - (M:ℝ) * f ≤ Real.exp (-g*(M:ℝ)) / (3*(M:ℝ)) := by
  let d : ℕ → ℕ := fun j => 2^j * M
  have h0 : d 0 = M := by simp [d]
  have h2 (j : ℕ) : d (j+1) = 2*d j := by simp only [d,pow_succ]; ring
  have hf : StrictMono d := by
    apply strictMono_nat_of_lt_succ
    intro j
    rw [h2]
    have hj : 0 < d j := Nat.mul_pos (by positivity) hm
    omega
  have hge (j : ℕ) : M ≤ d j := h0 ▸ hf.monotone (Nat.zero_le j)
  let a := fun n : ℕ => Real.log (S.top n) / (n:ℝ) - Real.exp (-g*(n:ℝ)) / (3*(n:ℝ)^2)
  have he (j : ℕ) : a M ≤ a (d j) := by
    induction j with
    | zero => rw [h0]
    | succ j ih =>
      rw [h2]
      exact ih.trans (h.step hg (hl.trans (hge j)) (hm.trans (hge j)))
  have ha : a M ≤ f := by
    apply ge_of_tendsto (lim.comp hf.tendsto_atTop)
    refine Eventually.of_forall fun j => (he j).trans ?_
    exact sub_le_self _ (by positivity)
  have hp : (0:ℝ) < M := by exact_mod_cast hm
  unfold a at ha
  field_simp at ha ⊢
  linarith only [ha]

#print axioms LightTail.slope_error
end Tension.Sector
