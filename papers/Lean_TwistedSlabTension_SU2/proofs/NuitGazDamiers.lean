import NuitGazEchelle

/-!
Numerical input for the dissemination of a single large face. The same
bounds and the same choice of radius apply at every cutoff J ≥ h, for
every exact tiling with the chosen cell side.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Chess.Torus
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 2600000
set_option maxRecDepth 8192

namespace Scales
variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}
  {T : Stage} {C M x q : ℝ} {k h J ℓ : ℕ}

lemma threshold (B : Org.Bolt A)
    (u : NuitGaz.Uniform T C M 1 x k) (b : NuitGaz.Box A.B.a T C x k h)
    (hh : h ≤ J) (hl : 1 ≤ Real.log x) (hd : 1 + G81.slopeConstant ≤ W x) :
    testRadius x ≤ (B.history J 0 h).p.threshold := by
  have hv := (NuitGaz.volBound u b le_rfl).1
  have hs := (NuitGaz.logVolume A.B.a.S h).trans hv
  have ht := (NuitGaz.hatRange b.bar u.large hv).1
  have ht' : A.B.a.clock.hatBeta h ≤ (1 + G81.slopeConstant)*x := by
    change A.B.a.clock.bar + G81.slopeConstant * A.B.a.S.scale h ≤ _
    rw [b.bar,add_mul,one_mul]
    exact add_le_add_right (mul_le_mul_of_nonneg_left hs om81_slope) _
  rw [(physical_safe B hh).1.point]
  exact under_threshold u.pos hl ht ht' hd

lemma charge (B : Org.Bolt A)
    (u : NuitGaz.Uniform T C M 1 x k) (b : NuitGaz.Box A.B.a T C x k h)
    (hh : h ≤ J) :
    T.clip.linear / 2 * W x ≤
      (B.history J 0 h).beta * ((B.history J 0 h).clip.linear * testRadius x ^ 2) := by
  have safe := physical_safe B hh
  have hl := T.clip.tail_pos
  have hx := (NuitGaz.hatRange b.bar u.large (NuitGaz.volBound u b le_rfl).1).1
  have hb : x/2 ≤ (B.history J 0 h).beta :=
    (div_le_div_of_nonneg_right hx (by norm_num)).trans safe.2.2.1.1
  rw [safe.1.clip,b.stage _ le_rfl]
  refine le_trans ?_ (mul_le_mul_of_nonneg_right hb (by positivity))
  rw [radius_sq u.pos]
  have hx' := u.pos
  exact le_of_eq (by field_simp)

lemma data (B : Org.Bolt A)
    (u : NuitGaz.Uniform T C M 1 x k) (b : NuitGaz.Box A.B.a T C x k h)
    (hM : 0 < M) (wr : WilsonReturn81 A B M) (hh : h ≤ J)
    (hl : 1 ≤ Real.log x) (hd : 1 + G81.slopeConstant ≤ W x)
    (hq : 0 < q) (hF : 4*(Fintype.card PlaqAxes : ℝ)/q ≤ x)
    (hr : ∀ b : ℝ, 0 ≤ b → b ≤ C * (Real.log x)^k →
      b^4 * (Real.log x)^2 + (ℓ : ℝ)^4*(Real.log x)^2 + 2*Real.log x ≤
        T.clip.linear / 2 * W x) :
    Nonempty (ScaleData (A.B.bake.make B.history) J h x q ℓ) := by
  have safe := physical_safe B hh
  have ht : gasRadius81 A h ≤ (B.history J 0 h).p.threshold := by
    rw [safe.1.point]
    exact gasRadius81_le A h
  refine ⟨{
    σ := (A.B.a.params h).width
    A := (A.B.a.params h).paths
    Λ := A.B.a.clock.loopCap h
    δ := A.B.a.clock.allowance h
    w := A.B.a.clock.forcedAllowance h
    t := gasRadius81 A h
    valid := safe.1.valid
    hb := safe.ratio_beta
    ht := gasRadius81_pos A h
    ht' := ht
    hu := testRadius_pos u.pos
    hu' := threshold B u b hh hl hd
    scale := ?_ }⟩
  intro m _ hm
  have hv : (Fintype.card (mesh (A.B.bake.make B.history) h) : ℝ) ≤
      Fintype.card PlaqAxes * x := by
    rw [mesh_size]
    exact mul_le_mul_of_nonneg_left (NuitGaz.volBound u b le_rfl).1 (Nat.cast_nonneg _)
  have hc := cost B u b hh (ℓ := ℓ) (m := m) hm
  have hR := lower B u b hM wr hh
  have hroom := hr _ (Nat.cast_nonneg _) b.period
  exact settle u.pos hq hv hF hR hroom hc (charge B u b hh)

end Scales

variable {s : Sheet G81} {D : Rolls s} {M C : ℝ}

theorem scales81 (θ : Protection D) (hM : 0 < M) (_hC : 0 < C) (k m ℓ : ℕ)
    (q : ℝ) (hq : 0 < q) (ε : ℝ) (hε : 0 < ε) :
    ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : History G81) (E : GasEngine H.levels H),
      Profile81 θ M C k m (81*B) b h H E →
      ((H.S.side h 0).val : ℝ)^2 * testRadius (81*B) ≤ ε ∧
        ∀ J : ℕ, h ≤ J → Nonempty (ScaleData H J h (81*B) q ℓ) := by
  let C' := max (((m:ℝ)+1)*C) (((D.L s.first).val:ℝ)^4)
  let T := s.profile s.first
  filter_upwards [bar81.eventually (eventually_ge_atTop (1:ℝ)),
    bar81.eventually (NuitGaz.uniform T C' M 1 k one_pos),
    bar81.eventually (Scales.tiny C' ε hε),
    bar81.eventually (Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ))),
    bar81.eventually (Scales.polyW (1 + G81.slopeConstant) 0),
    bar81.eventually (eventually_ge_atTop (4*(Fintype.card PlaqAxes : ℝ)/q)),
    bar81.eventually (Scales.room C' (T.clip.linear / 2) ℓ k (half_pos T.clip.tail_pos))]
    with B hx hu ht hl hd hF hr
  intro b h H E pf
  have bnd : (b:ℝ) ≤ C'*(Real.log (81*B))^k ∧
      ((b:ℝ)*((D.L s.first).val:ℝ)^h)^4 ≤ C'*(81*B) /
        Real.exp ((Real.log (Real.log (81*B)))^2) := profile81_bounds hx pf
  obtain ⟨_,_,_,_,_,hw,_,wr⟩ := pf
  have box := NuitGaz.boxOfWait E hw bnd.1 bnd.2
  constructor
  · have hv := box.volume
    rw [E.levels,gasVolume,site_card,Nat.cast_pow] at hv
    exact ht _ hv
  · intro J hh
    rw [pow_zero,mul_one] at hd
    have result := Scales.data E.N hu box hM wr hh hl hd hq hF (ℓ := ℓ) hr
    rw [E.history] at result
    exact result

#print axioms scales81
end Disk.Engine
