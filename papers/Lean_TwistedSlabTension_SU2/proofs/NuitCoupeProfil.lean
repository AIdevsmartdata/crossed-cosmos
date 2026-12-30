import NuitCoupeSuffit
import NuitDisqueCalibre
import NuitHistoireContrat

/-!
Here the parameter B is tied to the unshifted Wilson trajectory, and
the side of the starting torus stays in a fixed polylogarithmic window.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

open Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato
open scoped Topology
set_option maxHeartbeats 2300000
set_option maxRecDepth 8192

variable {s : Sheet G81} {D : Rolls s} {θ : Protection D} {M C : ℝ} {k m : ℕ}

def Calibrated (r : Run) (B U : ℝ) (k : ℕ) : Prop :=
  r.D 0 = 1 ∧ r.β 0 = B ∧ StrictMono r.D ∧
  100 * (Real.log (81*B))^2 ≤ (r.b:ℝ) ∧ (r.b:ℝ) ≤ U * (Real.log (81*B))^k ∧
  ∀ j, B ≤ r.β j ∧
    |r.β j - (B + 11 / (3*Real.pi^2) * Real.log (r.D j : ℝ))| ≤
      Real.log (r.D j : ℝ) / 1296

def SlabProfile : Prop :=
  ∃ (U : ℝ) (k : ℕ), 0 < U ∧ ∀ᶠ B : ℝ in atTop,
    ∃ d : ℕ, IsLeast {n : ℕ | Tension.Stop (rate B) n} d ∧
      ∃ r : Run, Refined r ∧ Calibrated r B U k ∧
        ∃ c : ℝ, 0 < c ∧ ∀ j, Covered r B d j c

theorem seed_every_cutoff (θ : Protection D) (M C : ℝ) (k m : ℕ)
    (read : Reading) (hC : 0 < C) :
    AllSeeds (family81 θ M C k m read) := by
  have hs : HasSeeds81 θ (((m:ℝ)+1)*C) k :=
    NuitHistoire.seed s D θ (((m:ℝ)+1)*C) k (by positivity)
  obtain ⟨K,_,hk⟩ := hs
  filter_upwards [bar81.eventually hk] with B he
  intro r hr
  obtain ⟨b,h,H,E,pf,rfl⟩ := hr
  obtain ⟨_,_,lo,hi,_,hw,_,_⟩ := pf
  intro j S hS
  exact ⟨K,he b h lo hi H hw j S hS⟩

theorem slab_profile_of_family {read : Reading}
    (hC : 0 < C) (hr : AllRanks (family81 θ M C k m read)) : SlabProfile := by
  refine ⟨((m:ℝ)+1)*C,k,by positivity,?_⟩
  filter_upwards [hr] with B he
  obtain ⟨d,hd,r,h,f,rest⟩ := he
  refine ⟨d,hd,r,f,?_,rest⟩
  obtain ⟨hz,hb⟩ := calibre_zero r h
  refine ⟨hz,hb,?_,?_,?_,calibre r h⟩
  · obtain ⟨b,i,H,E,_,rfl⟩ := h
    exact H.S.den_strict
  · obtain ⟨b,i,H,E,pf,rfl⟩ := h
    exact pf.2.2.1
  · obtain ⟨b,i,H,E,pf,rfl⟩ := h
    exact pf.2.2.2.1

theorem profile_implies_slab (h : SlabProfile) : SlabTension := by
  obtain ⟨_,_,_,hr⟩ := h
  apply eventually_atTop.1
  filter_upwards [hr] with B he
  obtain ⟨d,hd,r,⟨hb,hb4,hj,href,hβ⟩,_,c,hc,hs⟩ := he
  choose S σ hw ht hσ hu hm using hs
  exact ⟨d,hd,r.b,r.D,r.β,hb,hb4,hj,href,hβ,r.J₀,c,S,σ,hc,
    fun j => ⟨hw j,ht j,hσ j,hu j,hm j⟩⟩

#print axioms seed_every_cutoff
#print axioms slab_profile_of_family
#print axioms profile_implies_slab
end TwistedSlab
