import UB_N_Limit
import UB_N_Same
/-! The finite-state, real-character form of Lemma 2 in the neutral-sector
note. State space, probability and transition kernel can change with i. -/
noncomputable section
namespace Neutral
open Filter Topology

theorem same_character (X : ℕ → Type) [∀ i, Fintype (X i)]
    (M : ∀ i, Chain (X i)) (r : ∀ i, X i → X i → Prop)
    (f g : ∀ i, X i → ℝ) (lam gamma : ℕ → ℝ) {a : ℝ} (ha : 0 ≤ a) (ha1 : a < 1)
    (stable : ∀ i u, Fixed (r i) u → Fixed (r i) ((M i).P u))
    (hgap : ∀ i u, Fixed (r i) u →
      (M i).E (fun x => ((M i).P u x - (M i).E u)^2) ≤
        a^2 * (M i).E (fun x => (u x - (M i).E u)^2))
    (hc : ∀ i, SameSign (r i) (f i) (g i))
    (hf : ∀ i x, (M i).P (f i) x = lam i * f i x)
    (hg : ∀ i x, (M i).P (g i) x = gamma i * g i x)
    (nf : ∀ i, (M i).E (fun x => f i x ^ 2) = 1)
    (ng : ∀ i, (M i).E (fun x => g i x ^ 2) = 1)
    (ho : ∀ i, (M i).E (fun x => f i x * g i x) = 0)
    (ht : Tendsto lam atTop (𝓝 1)) :
    ∀ b : ℝ, a < b → ∀ᶠ i in atTop, gamma i < b := by
  apply same_limit ha ha1 lam gamma (fun i => Real.sqrt (2*(1-lam i)/(1-a))) ht (fun _ => rfl)
  intro b hab i n hbi
  have H : Gap (M i) (r i) a := Gap.of_second ha ha1 (stable i) (hgap i)
  exact same_bound (M i) (f i) (g i) H (hc i) (hf i) (hg i)
    (nf i) (ng i) (ho i) (ha.trans_lt hab) hbi n

#print axioms same_character
end Neutral
