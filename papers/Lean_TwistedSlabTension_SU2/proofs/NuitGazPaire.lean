import NuitGazPaireNombres
import NuitGazPaireMasse
import NuitGazPaireArrivee
import NuitGazFamille

/-! Initial cubic bounds for the two sectors at every cutoff of the
selected history, including those before the waiting time. -/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire
open Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
open Legato TwistedSlab
set_option maxRecDepth 8192
set_option maxHeartbeats 4200000

variable {s : Sheet G81} {D : Rolls s}

theorem pairs (θ : Protection D) {C : ℝ} (hC : 0 < C) (k : ℕ) :
    ∀ᶠ x : ℝ in atTop, ∀ b h : ℕ,
      100*(Real.log x)^2 ≤ (b:ℝ) → (b:ℝ) ≤ C*(Real.log x)^k →
      ∀ H : History G81, GasWaitResult θ x b (h+1) H → ∀ j (S : Tension.Sectors),
        WilsonTraces (b * (H.S.denominator j).val) (H.β j 0 j / 81) S →
          BothSeeds S (b * (H.S.denominator j).val) := by
  by_cases hr : 0 < θ.theta s.first ∧ θ.theta s.first ≤ 1/4
  swap
  · exact Eventually.of_forall fun _ _ _ _ _ _ g => (hr (theta_range g)).elim
  have fourth := L7.PairFlux.fourth (s.profile s.first) (θ.theta s.first) C k hr.1 hr.2
  obtain ⟨x₂,h7⟩ := L7.Tight.arrival_tight (s.profile s.first) (θ.theta s.first) C k hr.1 hr.2
  obtain ⟨M,hm,hbud⟩ := gasBudget81_exists
  obtain ⟨x₃,hx₃,herr⟩ := small_error (14*M) C k (by positivity) hC
  filter_upwards [fourth, eventually_ge_atTop x₂,eventually_ge_atTop x₃] with x hs hx₂ hx
  intro b h lo hi H g j S tr
  let n := H.S.side j 0
  let β := H.β j 0 j
  have hn : 2 ≤ n.val := le_trans (by norm_num : 2 ≤ 4) (Nat.le_of_dvd n.property (H.S.side_four j 0))
  have side : n.val = b * (H.S.denominator j).val := by
    rw [← g.period]
    exact PNat.mul_coe _ _
  rw [← side] at tr ⊢
  let R := H.rep j 0 0
  have hR : LevelZero (s.profile s.first) (θ.theta s.first) x R := by
    have hu := levelZero_of_selected g.selected g.bar j 0
    rw [g.stage,g.theta,g.first] at hu
    exact hu
  have side0 : (H.S.side 0 0).val = b := by
    have hu : (H.S.side 0 0).val = (H.S.period 0).val * (H.S.denominator 0).val :=
      PNat.mul_coe _ _
    rw [hu,g.period]
    exact mul_one _
  have blo : 100*(Real.log x)^2 ≤ ((H.S.side 0 0).val:ℝ) := by rw [side0]; exact lo
  have bhi : ((H.S.side 0 0).val:ℝ) ≤ C*(Real.log x)^k := by rw [side0]; exact hi
  obtain ⟨m1,m2,m3⟩ := h7 x hx₂ _ (H.S.side_four 0 0) blo bhi R hR
  have m4 := hs _ (H.S.side_four 0 0) blo bhi R hR
  let Z := gasZ81 H j
  have hz : 0 < Z := partition_pos β
  have htot : ∫ U, R.eval U ∂prior G81 (H.S.side 0 0) = Z :=
    H.partition_eq g.selected j 0 0 (Nat.zero_le j)
  rw [htot] at m1
  let w := massOf R hol₁ / Z
  have hw0 : Real.exp (-x/4) ≤ w := (le_div_iff₀ hz).mpr m1
  have hw := (Real.exp_pos _).trans_le hw0
  let δ := (14*M) * ((b:ℝ)^4) * Real.exp (-x/2) * (1/3)^0
  have hδ : δ ≤ 1 / 10^15 * w := (herr x hx _ (Nat.cast_nonneg _) hi).trans
    (mul_le_mul_of_nonneg_left hw0 (by norm_num))
  have close (u : Axis → Fin3 Om) : |(law G81 n β).real (Sector n u) - massOf R u / Z| ≤ δ := by
    have hu := closeZero hm hbud g.selected (by rw [g.bar]; exact hx₃.trans hx) g.penalty j u
    rw [g.period, g.bar] at hu
    exact hu
  let κ := communT n β
  have hκ : 0 < κ := communT_pos n hn β
  let N := n.val
  let Z₁ := boxZ (β/81) N false (9*N) (9*N)
  let a := boxZ (β/81) N false (9*N) (3*N)
  let c := boxZ (β/81) N true (9*N) (3*N)
  have hN : 0 < N := n.property
  have e1 : (law G81 n β).real (Sector n hol₁) = κ * Z₁ := by
    rw [holo_one, prob_box feuille9 n hn false β]; simp only [Fintype.card_unit, pow_one]; rfl
  have e2 : (law G81 n β).real (Sector n hol₂) = κ * a^3 := by
    rw [holo_two, prob_box feuille3 n hn false β]; simp only [Fintype.card_fin]; rfl
  have e3 : (law G81 n β).real (Sector n hol₃) = κ * c^3 := by
    rw [holo_three, prob_box feuille3 n hn true β]; simp only [Fintype.card_fin]; rfl
  have wp : w - δ ≤ (law G81 n β).real (Sector n hol₁) := by
    have hu := (abs_le.mp (close hol₁)).1
    change -δ ≤ _ - w at hu
    linarith
  have upper (u : Axis → Fin3 Om) {L : ℝ} (hu : massOf R u ≤ L * massOf R hol₁) :
      (law G81 n β).real (Sector n u) ≤ L*w+δ := by
    have hh : massOf R u / Z ≤ L*w := by
      rw [← mul_div_assoc]; exact div_le_div_of_nonneg_right hu hz.le
    linarith only [hh,(abs_le.mp (close u)).2]
  have e4 : (law G81 n β).real (Sector n (holo true 1)) =
      κ * boxZ (β/81) N true (9*N) (9*N) := by
    rw [prob_box feuille9 n hn true β]; simp only [Fintype.card_unit, pow_one]; rfl
  exact both_of_four hN tr hκ hw hδ e1 e2 e3 e4 wp (upper _ m2) (upper _ m3) (upper _ m4)

#print axioms pairs
end YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire

namespace TwistedSlab
open Filter YM YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato
set_option maxRecDepth 8192
set_option maxHeartbeats 1500000

theorem family81_pair {s : Sheet G81} {D : Rolls s} (θ : Protection D) {M C : ℝ}
    (hC : 0 < C) (k m : ℕ) (read : Reading) :
    ∀ᶠ B : ℝ in atTop, ∀ r, family81 θ M C k m read B r →
      ∀ j (S : Tension.Sectors), WilsonTraces (r.N j) (r.β j) S →
        S.even.Y (9*r.N j) (3*r.N j) ^ 3 ≤ (1.00828:ℝ) * S.even.Y (9*r.N j) (9*r.N j) ∧
        S.odd.Y (9*r.N j) (3*r.N j) ^ 3 ≤ (1.00828:ℝ) * S.odd.Y (9*r.N j) (9*r.N j) ∧
        S.even.Y (9*r.N j) (9*r.N j) ≤ (1+1/10^13:ℝ) * S.odd.Y (9*r.N j) (9*r.N j) := by
  filter_upwards [bar81.eventually
    (NuitHistoire.pairs θ (C := ((m:ℝ)+1)*C) (by positivity) k)] with B hp
  intro r hr
  obtain ⟨b,h,H,E,pf,rfl⟩ := hr
  obtain ⟨_,_,lo,hi,_,g,_⟩ := pf
  exact hp b h lo hi H g

#print axioms family81_pair
end TwistedSlab
