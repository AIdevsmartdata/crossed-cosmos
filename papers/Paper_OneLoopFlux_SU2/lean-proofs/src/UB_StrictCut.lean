import UB_Conclusion
import UB_Balance
import UB_MotionCut
import UB_OrbitalCut
import UB_Integral

/-!
The second sign theorem. No heat-kernel identities or estimates are assumed.
The conclusion below concerns the proper-time integrand, before integration
over t and before the expansion of the lattice action.
-/
noncomputable section
namespace OneLoop

theorem cut_lower_bounds : CutLowerBounds := by
  intro a b c ha hb hc t ht
  have h := cut_orbital a b c ha hb hc ht (cut_d b c hb hc ht.le)
  exact ⟨h.1, SpinCut.balance a b c ha hb hc ht
    (fun _ hu => cut_c b c hb hc hu.1 hu.2) h.2⟩

theorem strict_cut : QSuperadditive := superadditive_of_bounds cut_lower_bounds

theorem strict_doubling {dim a b : ℕ} (h₂ : 2 ≤ dim) (h₄ : dim ≤ 4)
    (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 < t) :
    2 * Q dim a b t < Q dim a (2 * b) t :=
  doubling_of_superadditive strict_cut h₂ h₄ ha hb ht

#print axioms positive_integrand
#print axioms heat_identities
#print axioms strict_cut
#print axioms strict_doubling
end OneLoop
