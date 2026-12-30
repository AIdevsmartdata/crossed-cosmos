import NuitCoupeApproximation
import NuitCoupePhysique
import NuitCoupeMarge
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192

open Disk.Quat.Frame Disk.Mode
variable {s : Sheet G81} {D : Rolls s} {M C : ℝ} {f : ℝ → ℝ}

def Prepared {n : Side} (T : Stage) (Q : Rep G81 n) (B Z q : ℝ) : Prop :=
  1 ≤ 81*B ∧ testRadius (81*B) ≤ Q.p.threshold ∧
  ∃ (m : ℕ) (Λ : ℝ), Charges T Q B Z q m Λ ∧
    Patch81.Approximation Q m (testRadius (81*B)) (((81*B)^3)⁻¹)

theorem prepare81 (θ : Protection D) (hM : 0 < M) (hC : 0 < C) (k d : ℕ)
    (ext : PhysicalExtension) (hf : Collar.SmoothDisk f) (ready : Disk.Quat.Frame.Ready f)
    {q : ℝ} (hq : 0 < q) :
    ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : YM.RG.History G81) (E : GasEngine H.levels H),
      Profile81 θ M C k d (81*B) b h H E → ∀ J : ℕ, h ≤ J →
        Prepared (s.profile s.first) (H.rep J 0 h) B (gasZ81 H J) q := by
  let T := s.profile s.first
  obtain ⟨K,hK,hs⟩ := ready
  have hb : 1 ≤ bigK K := hK.trans (le_max_left ..)
  obtain ⟨η,hη,hrow⟩ := allowance_row T.paths
  obtain ⟨ρ,N,hρ,hdisc⟩ := hs (η/32) (by positivity)
  obtain ⟨N',hc'⟩ := eventually_atTop.1 (chord_approx G81 (bigK K))
  let ε := Cut.epsilon η
  have hε := Cut.epsilon_pos hη
  filter_upwards [charges81 θ M C k d hq, high81 θ M C k d (K+1),
    scales81 θ hM hC k d 2 1 one_pos ε hε,
    bar81.eventually (eventually_ge_atTop (4:ℝ)),
    bar81.eventually (Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ))),
    bar81.eventually (Cut.resolve T hK hb hη hρ (max N' (N:ℝ))),
    bar81.eventually (Cut.row_ready T (bigK K) hη)]
    with B hch hhigh ht hx hl hresolve hready
  intro b h H E pf J hh
  let n := H.S.side h 0
  let u := testRadius (81*B)
  obtain ⟨m,Λ,hg⟩ := hch b h H E pf J hh
  have hm := hg.exactLength
  subst m
  have hr := ht b h H E pf
  obtain ⟨sc⟩ := hr.2 J hh
  obtain ⟨hN,hρ',hres⟩ := hresolve n.val u n.property (Regime.profile_side pf).2 hr.1
  obtain ⟨hN',hN⟩ := max_le_iff.mp hN
  obtain ⟨P,hP⟩ := hdisc n _ (by exact_mod_cast hN) (period_four pf) hρ'
  refine ⟨by linarith only [hx],sc.hu',_,Λ,hg,?_⟩
  exact Patch81.price_from_control ext hP hf sc.hu.le hK hη hres hg.bounds hrow hready
    (hc' _ hN' rfl) (hg.margin hx hl (hhigh b h H E pf J hh))

#print axioms prepare81
end Disk.Engine
