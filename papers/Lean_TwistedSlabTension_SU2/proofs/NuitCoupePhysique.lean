import NuitCoupeCharges
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192

variable {s : Sheet G81} {D : Rolls s}

theorem charges81 (θ : Protection D) (M C : ℝ) (k d : ℕ) {q : ℝ} (hq : 0 < q) :
    ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : History G81) (E : GasEngine H.levels H),
      Profile81 θ M C k d (81*B) b h H E → ∀ J : ℕ, h ≤ J →
        ∃ m Λ, Charges (s.profile s.first) (H.rep J 0 h) B (gasZ81 H J) q m Λ := by
  let T := s.profile s.first
  have large := Real.tendsto_log_atTop.comp bar81
  filter_upwards [control81 θ M C k d hq,bar81.eventually (eventually_ge_atTop (2:ℝ)),
    large.eventually (eventually_ge_atTop 1),
    large.eventually (eventually_ge_atTop (41*(extent T + 3))),
    large.eventually (eventually_ge_atTop (2000*(1 + G81.slopeConstant))),
    large.eventually (eventually_ge_atTop (81*(4*81*(Module.finrank ℝ S.Mat:ℝ)*5))),
    large.eventually (eventually_ge_atTop (81*(4*T.paths+1))),
    large.eventually (eventually_ge_atTop (81*Regime.rate T))]
    with B hc hx hl ht he hf ha hw
  intro b h H E pf J hh
  have hper : (H.S.period 0).val = b := pf.2.2.2.2.2.1.period
  have hsize : 100*(Real.log (81*B))^2 ≤ ((H.S.side h 0).val:ℝ) := by
    rw [Schedule.side,PNat.mul_coe,Nat.cast_mul,hper]
    exact pf.2.2.1.trans (le_mul_of_one_le_right (Nat.cast_nonneg _)
      (by exact_mod_cast (show 1 ≤ (H.S.denominator h).val from (H.S.denominator h).property)))
  exact Regime.charges _ (hc b h H E pf J hh) hx hl hsize ht he hf ha hw
#print axioms charges81
end Disk.Engine
