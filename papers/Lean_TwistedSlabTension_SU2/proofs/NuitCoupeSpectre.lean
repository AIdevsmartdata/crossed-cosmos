import NuitCoupeHistoire
import NuitCoupeDoublet
import NuitGazPaire
import NuitDisquePaire

/-!
The doublet and the lower bounds use identical Wilson traces, with
no reselection of the lattice after applying either estimate.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

open Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato
open scoped Topology
set_option maxHeartbeats 2600000
set_option maxRecDepth 8192

def Resolved (r : Run) (B : ℝ) (d : ℕ) (j : ℕ) (c : ℝ) : Prop :=
  let N := r.N j
  ∃ (S : Tension.Sectors) (σ : ℝ),
    WilsonTraces N (r.β j) S ∧ HasTension S σ ∧ S.Doublet N σ ∧
    c ≤ (N:ℝ)^2 * σ ∧
    (r.J₀ ≤ j → rate B / (2 * (d:ℝ)^2) ≤ (N:ℝ)^2 * σ) ∧
    ∀ M : ℕ, 9*N ≤ M →
      EvenGap S M (Real.log 2 / (3*(N:ℝ))) ∧ FullGap S M (c / (N:ℝ)) ∧
      (r.J₀ ≤ j → rate B * (M:ℝ) / (2 * (d:ℝ)^2 * (N:ℝ)^2) ≤ S.gap M)

def SlabSpectrum : Prop :=
  ∃ (U : ℝ) (k : ℕ), 0 < U ∧ ∀ᶠ B : ℝ in atTop,
    ∃ d : ℕ, IsLeast {n : ℕ | Tension.Stop (rate B) n} d ∧
      ∃ r : Run, Refined r ∧ Calibrated r B U k ∧
        ∃ c : ℝ, 0 < c ∧ ∀ j, Resolved r B d j c

theorem spectrum_of_family {s : Sheet G81} {D : Rolls s} {θ : Protection D}
    {M C : ℝ} {k m : ℕ} {read : Reading}
    (hC : 0 < C) (hr : AllRanks (family81 θ M C k m read)) : SlabSpectrum := by
  refine ⟨((m:ℝ)+1)*C,k,by positivity,?_⟩
  filter_upwards [hr,family81_pair θ (M := M) hC k m read] with B he hp
  obtain ⟨d,hd,r,h,f,c,hc,hj⟩ := he
  refine ⟨d,hd,r,f,?_,c,hc,?_⟩
  · obtain ⟨hz,hb⟩ := calibre_zero r h
    refine ⟨hz,hb,?_,?_,?_,calibre r h⟩
    · obtain ⟨b,i,H,E,_,rfl⟩ := h
      exact H.S.den_strict
    · obtain ⟨b,i,H,E,pf,rfl⟩ := h
      exact pf.2.2.1
    · obtain ⟨b,i,H,E,pf,rfl⟩ := h
      exact pf.2.2.2.1
  intro j
  have hn : 1 ≤ r.N j := Nat.mul_pos f.1 (f.2.2.1 j).1
  obtain ⟨S,σ,hw,ht,hσ,hτ,hG⟩ := hj j
  obtain ⟨hu,hv,hw'⟩ := hp r h j S hw
  refine ⟨S,σ,hw,ht,?_,hσ,hτ,hG⟩
  exact Tension.Sectors.doublet_of_separation hn ht (S.even.pair hn hu)
    (S.odd.pair hn hv) hv hw'

theorem spectrum_of_inputs (disk : DiskInput) (join : Tension.Strip.AllGlued 81)
    (center : CenterAll) : SlabSpectrum := by
  obtain ⟨s,D,θ,M,C,k,hp,hm,hc,common⟩ := gasFamilies81_AC
  obtain ⟨m,hd⟩ := disk s D θ M C k hp hm hc common
  obtain ⟨_,A,E⟩ := common m Disk.Engine.reading
  have J : ContractD (family81 θ M C k m Disk.Engine.reading) := family81_D join
  exact spectrum_of_family hc (all_ranks_of_contracts Tension.proposition_two A
    (Disk.contractB _ hd J) E J center (seed_every_cutoff θ M C k m Disk.Engine.reading hc))

theorem spectrum_implies_profile (h : SlabSpectrum) : SlabProfile := by
  obtain ⟨U,k,hU,hs⟩ := h
  refine ⟨U,k,hU,?_⟩
  filter_upwards [hs] with B he
  obtain ⟨d,hd,r,hf,hb,c,hc,hj⟩ := he
  refine ⟨d,hd,r,hf,hb,c,hc,fun j => ?_⟩
  obtain ⟨S,σ,hw,ht,_,hσ,hτ,hG⟩ := hj j
  exact ⟨S,σ,hw,ht,hσ,hτ,hG⟩

#print axioms spectrum_of_inputs
#print axioms spectrum_implies_profile
end TwistedSlab
