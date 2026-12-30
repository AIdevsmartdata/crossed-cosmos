import NuitLargeAFuite
import NuitGazPaire

/-! Vanishing of the normalized double twist on the 9N square.
Every cutoff of every selected run has the same quantitative bound. -/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire
open Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
open Legato TwistedSlab L7.PairFlux
set_option maxRecDepth 8192
set_option maxHeartbeats 3200000

variable {s : Sheet G81} {D : Rolls s}

theorem nine (θ : Protection D) {C : ℝ} (hC : 0 < C) (k : ℕ) :
    ∀ᶠ x : ℝ in atTop, ∀ b h : ℕ,
      100*(Real.log x)^2 ≤ (b:ℝ) → (b:ℝ) ≤ C*(Real.log x)^k →
      ∀ H : History G81, GasWaitResult θ x b (h+1) H → ∀ j,
        let N := b * (H.S.denominator j).val
        boxZ (H.β j 0 j / 81) N true (9*N) (9*N) ≤
          4 * Real.exp (-(mon x)) * boxZ (H.β j 0 j / 81) N false (9*N) (9*N) := by
  by_cases hr : 0 < θ.theta s.first ∧ θ.theta s.first ≤ 1/4
  swap
  · exact Eventually.of_forall fun _ _ _ _ _ _ g => (hr (theta_range g)).elim
  have fourth := fourth_vanish (s.profile s.first) (θ.theta s.first) C k hr.1 hr.2
  obtain ⟨x₂,h7⟩ := L7.Tight.arrival_tight (s.profile s.first) (θ.theta s.first) C k hr.1 hr.2
  obtain ⟨M,hm,hbud⟩ := gasBudget81_exists
  filter_upwards [fourth, eventually_ge_atTop x₂,eventually_ge_atTop (1:ℝ),
    vanishing_error (14*M) C k (by positivity) hC,decay (1/2) (by norm_num)]
    with x hs hx₂ hx herr hη
  intro b h lo hi H g j
  dsimp only
  let n := H.S.side j 0
  let β := H.β j 0 j
  have hn : 2 ≤ n.val := le_trans (by norm_num : 2 ≤ 4) (Nat.le_of_dvd n.property (H.S.side_four j 0))
  have side : n.val = b * (H.S.denominator j).val := by
    rw [← g.period]
    exact PNat.mul_coe _ _
  rw [← side]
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
  have m1 := (h7 x hx₂ _ (H.S.side_four 0 0) blo bhi R hR).1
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
  have hδ : δ ≤ Real.exp (-(mon x)) * w := (herr _ (Nat.cast_nonneg _) hi).trans
    (mul_le_mul_of_nonneg_left hw0 (Real.exp_pos _).le)
  have close (u : Axis → Fin3 Om) : |(law G81 n β).real (Sector n u) - massOf R u / Z| ≤ δ := by
    have hu := closeZero hm hbud g.selected (by rw [g.bar]; exact hx) g.penalty j u
    rw [g.period, g.bar] at hu
    exact hu
  let κ := communT n β
  have hκ : 0 < κ := communT_pos n hn β
  let N := n.val
  have e1 : (law G81 n β).real (Sector n hol₁) = κ * boxZ (β/81) N false (9*N) (9*N) := by
    rw [holo_one, prob_box feuille9 n hn false β]; simp only [Fintype.card_unit, pow_one]; rfl
  have e4 : (law G81 n β).real (Sector n (holo true 1)) =
      κ * boxZ (β/81) N true (9*N) (9*N) := by
    rw [prob_box feuille9 n hn true β]; simp only [Fintype.card_unit, pow_one]; rfl
  refine nine_scalar hκ hw (Real.exp_pos _).le hη hδ ?_ ?_ e1 e4
  · have hu := (abs_le.mp (close hol₁)).1
    change -δ ≤ _ - w at hu
    linarith
  · have hh : massOf R (holo true 1) / Z ≤ Real.exp (-(mon x)) * w := by
      rw [← mul_div_assoc]
      exact div_le_div_of_nonneg_right m4 hz.le
    linarith only [hh,(abs_le.mp (close (holo true 1))).2]

#print axioms nine
end YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire

namespace TwistedSlab
open Filter YM YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato
set_option maxRecDepth 8192
set_option maxHeartbeats 1400000
variable {s : Sheet G81} {D : Rolls s}

theorem family81_nine_bound (θ : Protection D) {M C : ℝ}
    (hC : 0 < C) (k m : ℕ) (read : Reading) :
    ∀ᶠ B : ℝ in atTop, ∀ r, family81 θ M C k m read B r → ∀ j,
      boxZ (r.β j) (r.N j) true (9*r.N j) (9*r.N j) ≤ 4 * Real.exp (-(mon (81*B))) *
        boxZ (r.β j) (r.N j) false (9*r.N j) (9*r.N j) := by
  filter_upwards [bar81.eventually
    (NuitHistoire.nine θ (C := ((m:ℝ)+1)*C) (by positivity) k)] with B hp
  intro r hr
  obtain ⟨b,h,H,E,pf,rfl⟩ := hr
  obtain ⟨_,_,lo,hi,_,g,_⟩ := pf
  exact hp b h lo hi H g

theorem family81_nine (θ : Protection D) {M C : ℝ}
    (hC : 0 < C) (k m : ℕ) (read : Reading) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ B : ℝ in atTop, ∀ r, family81 θ M C k m read B r → ∀ j,
      boxZ (r.β j) (r.N j) true (9*r.N j) (9*r.N j) ≤ ε *
        boxZ (r.β j) (r.N j) false (9*r.N j) (9*r.N j) := by
  filter_upwards [family81_nine_bound θ (M := M) hC k m read,
    bar81.eventually (L7.PairFlux.decay (ε/4) (by positivity))] with B hb he
  intro r hr j
  refine (hb r hr j).trans (mul_le_mul_of_nonneg_right (by linarith only [he]) ?_)
  unfold boxZ
  split
  · rename_i h
    exact (boxZ_pos (r.β j) h.1 h.2.1 h.2.2 false).le.trans_eq (by rw [boxZ,dif_pos h])
  · exact le_rfl

theorem family81_size (θ : Protection D) (M C : ℝ) (k m : ℕ) (read : Reading) (L : ℕ) :
    ∀ᶠ B : ℝ in atTop, ∀ r, family81 θ M C k m read B r → ∀ j,
      Even (r.N j) ∧ L ≤ r.N j := by
  filter_upwards [(Real.tendsto_log_atTop.comp bar81).eventually
    (eventually_ge_atTop ((L:ℝ)+1))] with B he
  intro r hr j
  obtain ⟨b,h,H,E,pf,rfl⟩ := hr
  obtain ⟨hd,_,lo,_⟩ := pf
  change (L:ℝ)+1 ≤ Real.log (81*B) at he
  have hL : (L:ℝ) ≤ b := by nlinarith [sq_nonneg (Real.log (81*B) - 1/2)]
  have hb : L ≤ b := by exact_mod_cast hL
  change Even (b * (H.S.denominator j).val) ∧ L ≤ b * (H.S.denominator j).val
  exact ⟨even_iff_two_dvd.mpr (dvd_mul_of_dvd_left (dvd_trans (by decide : 2 ∣ 4) hd) _),
    hb.trans (Nat.le_mul_of_pos_right _ (H.S.denominator j).property)⟩

#print axioms family81_nine
#print axioms family81_size
end TwistedSlab
