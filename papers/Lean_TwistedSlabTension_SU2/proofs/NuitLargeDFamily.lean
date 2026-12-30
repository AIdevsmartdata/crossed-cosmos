import NuitLargeDCont
import NuitLargeANeuf
import NuitAireDConclusion

/-!
The smallness of the odd splitting and of the tension holds on one
fixed class of calendars. Its constants do not depend on the rank.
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


def Vanishing (P : ℝ → Run → Prop) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∀ᶠ B : ℝ in atTop, ∀ r, P B r → ∀ j,
    ∀ (S : Tension.Sectors) (σ : ℝ),
      WilsonTraces (r.N j) (r.β j) S → S.Doublet (r.N j) σ →
      ((r.N j : ℕ):ℝ)^2*σ + ((r.N j : ℕ):ℝ)*S.gap (9*r.N j) ≤ ε

def ThinDoublet : Prop :=
  ∃ (U : ℝ) (k : ℕ) (P : ℝ → Run → Prop), 0 < U ∧ Vanishing P ∧
    ∀ᶠ B : ℝ in atTop,
      ∃ d : ℕ, IsLeast {n : ℕ | Tension.Stop (rate B) n} d ∧
        ∃ r : Run, P B r ∧ Refined r ∧ Calibrated r B U k ∧
          ∃ c : ℝ, 0 < c ∧ ∀ j, WithLoops r B d j c

variable {s : Sheet G81} {D : Rolls s} {θ : Protection D}
    {M C : ℝ} {k m : ℕ} {read : Reading}

theorem vanishing_family (hC : 0 < C) :
    Vanishing (family81 θ M C k m read) := by
  intro ε he
  obtain ⟨L,η,hη,h⟩ := Tension.After.square ε he
  filter_upwards [family81_nine θ (M:=M) hC k m read hη,
      family81_size θ M C k m read (max 1 L)] with B hb hs
  intro r hr j S σ hw hd
  obtain ⟨heven,hl⟩ := hs r hr j
  have hn := le_of_max_le_left hl
  have h₉ : 1 ≤ 9 * r.N j := by omega
  apply h hn (le_of_max_le_right hl) heven hw hd
  have hb' := hb r hr j
  rw [(hw _ _ h₉ h₉).1, (hw _ _ h₉ h₉).2] at hb'
  exact (div_le_iff₀ (add_pos (S.even.Y_pos h₉ h₉) (S.odd.Y_pos h₉ h₉))).mpr hb'

theorem thin_of_family (hC : 0 < C) (hr : AllRanks (family81 θ M C k m read)) :
    ThinDoublet := by
  refine ⟨((m:ℝ)+1)*C,k,family81 θ M C k m read,by positivity,vanishing_family hC,?_⟩
  filter_upwards [hr,family81_pair θ (M := M) hC k m read] with B he hp
  obtain ⟨d,hd,r,h,f,c,hc,hj⟩ := he
  refine ⟨d,hd,r,h,f,?_,c,hc,?_⟩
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
  have hpair := Tension.Sectors.doublet_of_separation hn ht (S.even.pair hn hu)
    (S.odd.pair hn hv) hv hw'
  exact ⟨S,σ,hw,ht,hpair,Area.Wilson.loops_bound hn hw ht hpair hσ,hσ,hτ,hG⟩

theorem thin_of_inputs (disk : DiskInput) (join : Tension.Strip.AllGlued 81)
    (center : CenterAll) : ThinDoublet := by
  obtain ⟨s,D,θ,M,C,k,hp,hm,hc,common⟩ := gasFamilies81_AC
  obtain ⟨m,hd⟩ := disk s D θ M C k hp hm hc common
  obtain ⟨_,A,E⟩ := common m Disk.Engine.reading
  have J : ContractD (family81 θ M C k m Disk.Engine.reading) := family81_D join
  exact thin_of_family hc (all_ranks_of_contracts Tension.proposition_two A
    (Disk.contractB _ hd J) E J center (seed_every_cutoff θ M C k m Disk.Engine.reading hc))

#print axioms vanishing_family
#print axioms thin_of_inputs
end TwistedSlab
