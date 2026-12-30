import NuitAireDRectangle
import NuitAireDLimite
import Contrats

set_option autoImplicit false
noncomputable section
namespace Area
open Filter TwistedSlab
open scoped Topology
set_option maxHeartbeats 650000
variable {S : Tension.Sectors} {w : Readout} {u v : ℕ} {a σ : ℝ}

theorem Mirrors.first_limit (h : Mirrors S w) (hu : 0 < u) (hv : 0 < v) (p : ℕ)
    (ht : Tendsto (w u v (span u p)) atTop (𝓝 a)) :
    |a| ≤ Real.exp (Real.log 4/(layers p:ℝ) -
      S.gap (span u p) / (span u p:ℝ) * ((u:ℝ)*v)) := by
  let c := Real.log (1 + S.odd.r (span u p) 1) / (layers p:ℝ)
  let d := Real.log 4/(layers p:ℝ) - S.gap (span u p)/(span u p:ℝ) * ((u:ℝ)*v)
  have he : Tendsto (fun q => Real.exp (d + c / (layers q:ℝ))) atTop (𝓝 (Real.exp d)) := by
    have hc : Tendsto (fun q => c / (layers q:ℝ)) atTop (𝓝 0) :=
      tendsto_const_nhds.div_atTop layers_grow
    simpa only [add_zero] using (hc.const_add d).rexp
  exact le_of_tendsto_of_tendsto (ht.comp (span_grows hv) |>.abs) he
    (Eventually.of_forall fun q => h.rect hu hv p q)

theorem Mirrors.limit (h : Mirrors S w) (hu : 0 < u) (hv : 0 < v)
    (ht : HasTension S σ) (ha : Iterated w u v a) :
    |a| ≤ Real.exp (-((u:ℝ)*v)*σ) := by
  obtain ⟨b,hb,hlim⟩ := ha
  have hc : Tendsto (fun p => Real.log 4 / (layers p:ℝ)) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop layers_grow
  have hs : Tendsto (fun p => S.gap (span u p) / (span u p:ℝ)) atTop (𝓝 σ) :=
    ht.comp (span_grows hu)
  rw [show -((u:ℝ)*v)*σ = 0 - σ*((u:ℝ)*v) by ring]
  apply le_of_tendsto_of_tendsto (hb.comp (span_grows hu) |>.abs)
    (hc.sub (hs.mul_const ((u:ℝ)*v)) |>.rexp)
  filter_upwards [(span_grows hu).eventually hlim] with p hp
  exact h.first_limit hu hv p hp

theorem area_law (h : Mirrors S w) (hs : Compare S.even w) (he : Exchange w)
    {L : ℕ} {g : ℝ} (ht : S.even.LightTail L g) (hg : 0 < g) (hσ : HasTension S σ)
    (hu : 0 < u) (hv : 0 < v) :
    ∃ a : ℝ, Iterated w u v a ∧ |a| ≤ Real.exp (-((u:ℝ)*v)*σ) := by
  obtain ⟨a,ha⟩ := hs.iterated he ht hg hu hv
  exact ⟨a,ha,h.limit hu hv hσ ha⟩

#print axioms area_law
end Area
