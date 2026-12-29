import YM.Copies.L7.CompareDerivees
import YM.Copies.L7.CompareCode

/-! Comparaison uniforme des déterminants relatifs. La constante dépend
seulement de la largeur de bande, de la borne par entrée et de l'ellipticité.
Le rapport d'aspect m est arbitraire dès m ≥ 3. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7
open Finset Filter

namespace Compare
variable {b m : ℕ}

theorem triples_bound (f : ℕ → ℝ) (hf : ∀ i, 0 ≤ f i) (n : ℕ) :
    (∑ i ∈ range n, (2 * f (3*i) + f (3*i+1) + f (3*i+2))) ≤
      2 * ∑ i ∈ range (3*n), f i := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ,Nat.mul_succ,sum_range_succ,sum_range_succ,sum_range_succ]
    linarith only [ih,hf (3*n+1),hf (3*n+2)]

theorem colour_bound (hb : 0 < b) (hm : 0 < m) {M : ℝ} (hM : 0 < M) (a : Colour) :
    (∑ p : TransverseMode b m, ∑ i ∈ range (m*b),
      (2 * window M a p (3*i) + window M a p (3*i+1) + window M a p (3*i+2))) ≤
        2 * (3^5*M) * ((2592 * (K m)^5) * (b:ℝ)^5) := by
  refine le_trans ?_
    (mul_le_mul_of_nonneg_left (coded_sum hb hm a) (by positivity : 0 ≤ 2 * (3^5*M)))
  rw [mul_sum]
  refine sum_le_sum fun p _ => ?_
  have hw (i : ℕ) : 0 ≤ window M a p i := by
    have hr := gap hb a p ((i:ℝ)*mesh (m*b))
    have ht : 0 < radius (transverse a p) ((i:ℝ)*mesh (m*b)) :=
      (show 0 < Real.pi / b by positivity).trans_le hr
    unfold window
    positivity
  apply (triples_bound _ hw _).trans_eq
  unfold window
  rw [← mul_sum, ← mul_assoc]

def constant (M : ℝ) := 3 * (2 * (3^5 * M) * 2592) * (2^6 * Real.pi / 3) / 54

theorem scalar_eq (hb : 0 < b) (hm : 0 < m) (M : ℝ) :
    mesh (m*b)^6 *
      (3 * (2 * (3^5*M) * ((2592 * (K m)^5) * (b:ℝ)^5))) =
      54 * (constant M / ((m:ℝ)*b)) := by
  unfold mesh K constant
  push_cast
  field_simp

end Compare

theorem y_sub_wilson_bound (σ C c : ℝ) :
    ∃ D : ℝ, 0 < D ∧ ∀ {b m : ℕ}, 0 < b → 3 ≤ m →
      ∀ {Q : Symbol}, Admissible Q σ C c →
        |y Q b m - yWilson b m| ≤ D / ((m:ℝ) * b) := by
  by_cases h : ∃ Q : Symbol, Admissible Q σ C c
  · obtain ⟨Q₀,h₀⟩ := h
    obtain ⟨M,hM,H⟩ := Compare.uniform_grid h₀.strip_pos h₀.bound_pos h₀.lower_pos
    refine ⟨Compare.constant M, by unfold Compare.constant; positivity, ?_⟩
    intro b m hb hm Q hQ
    have hm' : 0 < m := by omega
    apply le_of_mul_le_mul_left _ (by norm_num : (0:ℝ) < 54)
    rw [← Compare.scalar_eq hb hm']
    refine (H hQ hb hm).trans (mul_le_mul_of_nonneg_left ?_ (by positivity))
    have hu := sum_le_sum (s := (univ : Finset Colour))
      (fun a _ => Compare.colour_bound hb hm' hM a)
    simpa only [sum_const,card_univ,nsmul_eq_mul,Fintype.card_fin,Nat.cast_ofNat] using hu
  · exact ⟨1,one_pos,fun {_ _} _ _ {Q} hQ => (h ⟨Q,hQ⟩).elim⟩

theorem y_sub_wilson_all (σ C c : ℝ) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ b : ℕ in atTop, ∀ m : ℕ, 3 ≤ m → ∀ Q : Symbol, Admissible Q σ C c →
      |y Q b m - yWilson b m| ≤ ε := by
  obtain ⟨D,hD,H⟩ := y_sub_wilson_bound σ C c
  filter_upwards [eventually_gt_atTop (0:ℕ),
    (tendsto_natCast_atTop_atTop.eventually (eventually_ge_atTop (D/ε)))] with b hb hbig
  intro m hm Q hQ
  have hm' : (1:ℝ) ≤ m := by exact_mod_cast (show 1 ≤ m by omega)
  have hp : (0:ℝ) < m := by linarith
  apply (H hb hm hQ).trans
  apply (div_le_iff₀ (by positivity)).mpr
  rw [mul_comm ε, ← div_le_iff₀ hε]
  exact hbig.trans (le_mul_of_one_le_left (by positivity) hm')

theorem y_sub_wilson_uniform (σ C c : ℝ) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ b : ℕ in atTop, ∀ Q : Symbol, Admissible Q σ C c →
      |y Q b 3 - yWilson b 3| ≤ ε :=
  (y_sub_wilson_all σ C c hε).mono fun _ hb => hb 3 le_rfl

theorem y_le_of_wilson (σ C c : ℝ) {u v : ℝ} (hu : u < v)
    (hw : ∀ᶠ b : ℕ in atTop, yWilson b 3 ≤ u) :
    ∀ᶠ b : ℕ in atTop, ∀ Q : Symbol, Admissible Q σ C c → y Q b 3 ≤ v := by
  filter_upwards [hw, y_sub_wilson_uniform σ C c (sub_pos.mpr hu)] with b hb h
  intro Q hQ
  linarith only [hb,(abs_le.mp (h Q hQ)).2]

#print axioms y_sub_wilson_bound
#print axioms y_sub_wilson_uniform
#print axioms y_le_of_wilson
end YM.Copies.L7
