import NuitCoupeRegime
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192


structure Control {n : Side} (T : Stage) (Q : Rep G81 n) (x Z q : ℝ) : Prop where
  confined : Cut.Confined Q Z q (extent T * Real.log x) (Cut.length T x)
  beta : 0 ≤ Q.beta
  drift : |Q.beta - x| ≤ (1 + G81.slopeConstant) * Real.log x
  cap : ∃ Λ : ℝ, Q.path.Bounds Q.clip T.width T.paths Λ ∧
    toll T.paths Λ Q.beta Q.p.threshold ≤ 4*T.paths + 1
  clip : Q.clip = T.clip
  threshold : x⁻¹ ≤ Q.p.threshold
  volume : (Fintype.card (Site n) : ℝ) * (Real.log x)^2 ≤ x/4

namespace Regime
variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}
  {T : Stage} {C M x q : ℝ} {k h J : ℕ}

lemma control (B : Org.Bolt A)
    (u : NuitGaz.Uniform T C M 1 x k) (b : NuitGaz.Box A.B.a T C x k h)
    (hh : h ≤ J) (hx : 2 ≤ x) (hl : 1 ≤ Real.log x)
    (hq : factor T / x + x ^ (-(1:ℝ)/10) ≤ q) :
    Control T (B.history J 0 h) x (gasZ81 (A.B.bake.make B.history) J) q := by
  have safe := Scales.physical_safe B hh
  have hv := NuitGaz.volBound u b (le_refl h)
  have he := NuitGaz.hatRange b.bar u.large hv.1
  have ready := (u.profile _ he.1 he.2).1
  have ht := threshold u.pos he
  have hpt : x⁻¹ ≤ (B.history J 0 h).p.threshold := by rw [safe.1.point]; exact ht
  have hc : (B.history J 0 h).clip = T.clip := by rw [safe.1.clip,b.stage _ le_rfl]
  have hvld := safe.1.valid
  rw [b.stage _ le_rfl] at hvld
  have hb := safe.2.2.1.2
  have hb' := hb.trans (mul_le_mul_of_nonneg_left he.2 (by norm_num))
  refine ⟨Cut.confined _ T _ hx hl hv.1 hc hpt hvld safe.ratio_beta hb' (cap u.pos ht ready)
    (allowance u.pos he.1) hq, safe.ratio_beta,drift b.bar hv.1 safe.2.1,
    ⟨_,hvld.paths,?_⟩,hc,hpt,hv.2⟩
  rw [safe.1.point]
  exact toll_bound ready safe.ratio_beta hb

end Regime

variable {s : Sheet G81} {D : Rolls s} {M C : ℝ}

theorem control81 (θ : Protection D) (M C : ℝ) (k d : ℕ) {q : ℝ} (hq : 0 < q) :
    ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : History G81) (E : GasEngine H.levels H),
      Profile81 θ M C k d (81*B) b h H E → ∀ J : ℕ, h ≤ J →
        Control (s.profile s.first) (H.rep J 0 h) (81*B) (gasZ81 H J) q := by
  let C' := max (((d:ℝ)+1)*C) (((D.L s.first).val:ℝ)^4)
  let T := s.profile s.first
  filter_upwards [bar81.eventually (eventually_ge_atTop (2:ℝ)),
    bar81.eventually (NuitGaz.uniform T C' M 1 k one_pos),
    bar81.eventually (Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ))),
    bar81.eventually (Cut.eligible T hq)] with B hx hu hl hc
  intro b h H E pf J hh
  have bnd : (b:ℝ) ≤ C'*(Real.log (81*B))^k ∧
      ((b:ℝ)*((D.L s.first).val:ℝ)^h)^4 ≤ C'*(81*B) /
        Real.exp ((Real.log (Real.log (81*B)))^2) := profile81_bounds (by linarith) pf
  have box := NuitGaz.boxOfWait E pf.2.2.2.2.2.1 bnd.1 bnd.2
  have hh' : Control T ((E.A.B.bake.make E.N.history).rep J 0 h)
      (81*B) (gasZ81 (E.A.B.bake.make E.N.history) J) q :=
    Regime.control E.N hu box hh hx hl hc
  rwa [E.history] at hh'

#print axioms control81
end Disk.Engine
