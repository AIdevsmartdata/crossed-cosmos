import NuitLargeDBand
import NuitLargeBStart
import NuitLargeCFin

/-!
Each additional unit of extent requires a finite order of differencing,
independent of the lattice spacing. No extra twist geometry is required.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.After
open Filter
open scoped Topology
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

theorem extend (p : ℕ) (hp : 9 ≤ p) (m : ℕ) (ε : ℝ) (hε : 0 < ε) :
    ∃ L : ℕ, ∃ η : ℝ, 0 < η ∧ ∀ {S : Sectors} {N : ℕ} {σ β : ℝ},
      1 ≤ N → L ≤ N → Even N → TwistedSlab.WilsonTraces N β S → S.Doublet N σ →
      S.R (p*N) (9*N) ≤ η → Band S (p*N) N ((9+m)*N) ε := by
  induction m generalizing ε with
  | zero =>
    obtain ⟨η,hη,hs⟩ := start p hp ε hε
    exact ⟨0,η,hη,fun hn _ he hw hd hs' => hs hn he hw hd hs'⟩
  | succ m ih =>
    let C : ℝ := 2 * 2^p
    have hc : 0 < C := by unfold C; positivity
    obtain ⟨k,hk,η,hη,hcost⟩ := order C ε hc hε
    obtain ⟨L,δ,hδ,hi⟩ := ih η hη
    refine ⟨max L (4*k),δ,hδ,?_⟩
    intro S N σ β hn hl he hw hd hr
    rw [show (9+m.succ)*N = (9+m)*N + N by rw [Nat.succ_eq_add_one]; ring]
    exact band_step (Nat.mul_pos (by omega) hn) hn
      (fun _ ht => hd.uniform_Z hn hp ht) hc.le
      (Nat.mul_le_mul_right _ (by omega)) hk (le_of_max_le_right hl) hη hcost
      (hi hn (le_of_max_le_left hl) he hw hd hr)

theorem side (p q : ℕ) (hp : 9 ≤ p) (hq : 9 ≤ q) (ε : ℝ) (hε : 0 < ε) :
    ∃ L : ℕ, ∃ η : ℝ, 0 < η ∧ ∀ {S : Sectors} {N : ℕ} {σ β : ℝ},
      1 ≤ N → L ≤ N → Even N → TwistedSlab.WilsonTraces N β S → S.Doublet N σ →
      S.R (p*N) (9*N) ≤ η → S.R (p*N) (q*N) ≤ ε := by
  obtain ⟨L,η,hη,hi⟩ := extend p hp (q-9) ε hε
  refine ⟨L,η,hη,?_⟩
  intro S N σ β hn hl he hw hd hr
  have hh := hi hn hl he hw hd hr (q*N) (he.mul_left q)
    (Nat.mul_le_mul_right N (by omega)) (Nat.mul_le_mul_right N (by omega))
  exact (R_le_F S (Nat.mul_pos (by omega) hn) (Nat.mul_pos (by omega) hn)).trans
    ((le_abs_self _).trans hh)

theorem square (ε : ℝ) (hε : 0 < ε) :
    ∃ L : ℕ, ∃ η : ℝ, 0 < η ∧ ∀ {S : Sectors} {N : ℕ} {σ β : ℝ},
      1 ≤ N → L ≤ N → Even N → TwistedSlab.WilsonTraces N β S → S.Doublet N σ →
      S.R (9*N) (9*N) ≤ η → (N:ℝ)^2*σ + (N:ℝ)*S.gap (9*N) ≤ ε := by
  obtain ⟨p,hp,ρ,hρ,ht⟩ := Sectors.Doublet.two_tests ε hε
  obtain ⟨L,δ,hδ,h₂⟩ := side p p hp hp ρ hρ
  obtain ⟨L',η,hη,h₁⟩ := side 9 p le_rfl hp (min ρ δ) (lt_min hρ hδ)
  refine ⟨max L L',η,hη,?_⟩
  intro S N σ β hn hl he hw hd hr
  obtain ⟨h₉,hp₀⟩ := le_min_iff.mp (h₁ hn (le_of_max_le_right hl) he hw hd hr)
  have heq : S.R (p*N) (9*N) = S.R (9*N) (p*N) := by
    have hpn : 1 ≤ p*N := Nat.mul_pos (by omega) hn
    have hsn : 1 ≤ 9*N := by omega
    unfold Sectors.R Sectors.Z
    rw [S.even.sym _ _ hpn hsn,S.odd.sym _ _ hpn hsn]
  exact ht hn hd h₉ (h₂ hn (le_of_max_le_left hl) he hw hd (heq.trans_le hp₀))

#print axioms square
end Tension.After
