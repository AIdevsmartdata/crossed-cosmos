import Entree
import Plaquettes
import TheoremeA

/-! From exactly the cofinal entry hypothesis R of A and one plaquette
inequality to the SU(2) gap on large even sections at fixed coupling.
The lower bound in CylinderBand is an OPEN assumption. It involves the
full plaquette mean, including both spatial and temporal orientations. -/
namespace YM.TroisCylindres
open Filter Set OneSmallBox
set_option autoImplicit false
set_option maxHeartbeats 850000

theorem entry_from_G {n : ℕ} (hn : 8 ≤ n) (h4 : 4 ∣ n) (β : ℝ) :
    twoU (Grand.boite β) n ≤ 40 * G n β := by
  obtain ⟨m,rfl⟩ := h4
  have hm : 2 ≤ m := by omega
  have he := entry40 (Grand.boites β) (wilson_pos β) hm
  have hg : G (4*m) β =
      4 * Real.log (Grand.boite β (3*m) (4*m) (4*m) (4*m)) -
      3 * Real.log (Grand.boite β (4*m) (4*m) (4*m) (4*m)) := by
    have e₁ := congrFun (logBoite (by omega : 0 < 3*m) (by omega : 0 < 4*m)) β
    have e₂ := congrFun (logBoite (by omega : 0 < 4*m) (by omega : 0 < 4*m)) β
    unfold G
    rw [e₁,e₂,show 3*(4*m)/2 = 2*(3*m) by omega]
    unfold facesR
    push_cast
    ring
  rw [hg]
  exact he

def CylinderBand (base C : ℝ) : Prop :=
  ∃ (n₀ : ℕ) (a : ℝ), 0 < a ∧ ∀ n : ℕ, n₀ ≤ n → 4 ∣ n →
    ∀ b : ℝ, base ≤ b → twoU (Grand.boite b) n ∈ Icc 0.00005 (40*C) →
      a ≤ b * cylinderSignal (2*n) b

/-- An abstract entry at arbitrarily large couplings and a uniform
lower bound on a closed band give arbitrarily large passing boxes.
There is no claim of a bound uniform in physical units. -/
theorem from_A {β₀ β C : ℝ} (hβ₀ : 0 < β₀) (hβ : β₀ ≤ β)
    (hC : threshold ≤ C) (hr : OneSmallBox.R C) (hs : CylinderBand β₀ C)
    (N : ℕ) : ∃ k : ℕ, N ≤ k ∧ 0 < k ∧ 4 ∣ k ∧ Wide β k ∧ GapConclusion β k := by
  obtain ⟨n₀,a,ha,hs⟩ := hs
  have hh : 0.00005 ≤ 40*C := by
    unfold threshold at hC
    linarith only [hC,log_threshold]
  have ent (j : ℕ) := hr (n₀ + N + 8) (j:ℝ)
  choose n B he using ent
  have hB : Tendsto B atTop atTop := by
    refine tendsto_atTop_mono (f := fun j : ℕ => (j:ℝ)) ?_ tendsto_natCast_atTop_atTop
    exact fun j => (he j).2.2.2.1
  have hn (j) : 8 ≤ n j := by have := (he j).1; omega
  have hie (j) : twoU (Grand.boite (B j)) (n j) ≤ 40*C :=
    (entry_from_G (hn j) (he j).2.2.1 (B j)).trans
      (mul_le_mul_of_nonneg_left (he j).2.2.2.2 (by norm_num))
  have hg := wilson_gap_of_plaquettes (n:=n) hβ₀ hβ hh hB
    (Eventually.of_forall fun j => le_trans (by decide : 2 ≤ 8) (hn j))
    (Eventually.of_forall hie) ⟨a,ha,Eventually.of_forall fun j b hb hg =>
      hs (n j) (by have := (he j).1; omega) (he j).2.2.1 b hb.1 hg⟩
  obtain ⟨j,hj⟩ := hg.exists
  have := (he j).1
  exact ⟨8*n j,by omega,by omega,by omega,hj⟩

#print axioms entry_from_G
#print axioms from_A
end YM.TroisCylindres

