import NuitCoupeLargeur
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192

open YM.Vac.Numbers
namespace Regime
variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}
  {T : Stage} {C M x K : ℝ} {k h J : ℕ}

lemma high (B : Org.Bolt A)
    (u : NuitGaz.Uniform T C M 1 x k) (b : NuitGaz.Box A.B.a T C x k h)
    (hh : h ≤ J) (hl : 1 ≤ Real.log x)
    (hn : x/P x ≤ ((A.B.a.S.side h 0).val:ℝ)^4)
    (hd : K^2*(1 + G81.slopeConstant) ≤ P x) :
    K ≤ ((A.B.a.S.side h 0).val:ℝ)^2 * (B.history J 0 h).p.threshold := by
  have hv := (NuitGaz.volBound u b le_rfl).1
  have hs := (NuitGaz.logVolume A.B.a.S h).trans hv
  have ht := (NuitGaz.hatRange b.bar u.large hv).1
  have ht' : A.B.a.clock.hatBeta h ≤ (1 + G81.slopeConstant)*x := by
    change A.B.a.clock.bar + G81.slopeConstant * A.B.a.S.scale h ≤ _
    rw [b.bar,add_mul,one_mul]
    exact add_le_add_right (mul_le_mul_of_nonneg_left hs om81_slope) _
  rw [(Scales.physical_safe B hh).1.point]
  exact threshold_wide u.pos hl ht ht' hn hd
end Regime

variable {s : Sheet G81} {D : Rolls s}

theorem high81 (θ : Protection D) (M C : ℝ) (k d : ℕ) (K : ℝ) :
    ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : History G81) (E : GasEngine H.levels H),
      Profile81 θ M C k d (81*B) b h H E → ∀ J : ℕ, h ≤ J →
        K ≤ ((H.S.side h 0).val:ℝ)^2 * (H.rep J 0 h).p.threshold := by
  let C' := max (((d:ℝ)+1)*C) (((D.L s.first).val:ℝ)^4)
  let T := s.profile s.first
  filter_upwards [bar81.eventually (eventually_ge_atTop (1:ℝ)),
    bar81.eventually (NuitGaz.uniform T C' M 1 k one_pos),
    bar81.eventually (Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ))),
    bar81.eventually (NuitGaz.polyLog (K^2*(1+G81.slopeConstant)) 0)] with B hx hu hl hd
  intro b h H E pf J hh
  have bnd : (b:ℝ) ≤ C'*(Real.log (81*B))^k ∧
      ((b:ℝ)*((D.L s.first).val:ℝ)^h)^4 ≤ C'*(81*B) /
        Real.exp ((Real.log (Real.log (81*B)))^2) := profile81_bounds hx pf
  have box := NuitGaz.boxOfWait E pf.2.2.2.2.2.1 bnd.1 bnd.2
  rw [pow_zero,mul_one] at hd
  have hn : (81*B)/P (81*B) ≤ ((E.A.B.a.S.side h 0).val:ℝ)^4 := by
    rw [E.levels]
    exact (Regime.profile_side pf).1
  have hh' : K ≤ (((E.A.B.bake.make E.N.history).S.side h 0).val:ℝ)^2 *
      ((E.A.B.bake.make E.N.history).rep J 0 h).p.threshold :=
    Regime.high E.N hu box hh hl hn hd
  rwa [E.history] at hh'

#print axioms high81
end Disk.Engine
