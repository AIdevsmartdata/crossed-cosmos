import NuitRaccordD
import RaccordFinal
import NuitDisqueLecture
import NuitDisque

/-! Composition on the physical trial with a fixed normalized Wilson
measure. The gas error, periods and coupling are those of this history. -/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

open Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato Tension.Strip
set_option maxRecDepth 8192
set_option maxHeartbeats 3600000

variable {s : Sheet G81} {D : Rolls s} {θ : Protection D} {M C : ℝ} {k m : ℕ}

private def BandsFor (T : Trial) (β : ℝ) (N : ℕ) (B : ℝ) : Prop :=
  ∀ f, T.Capped f B →
  ∃ S, WilsonTraces N β S ∧ ∃ b : Tension.Bands S N 81 B,
    b.Q N N = T.four f * S.Z N N ^ 81

private lemma observe (join : AllGlued 81) {β : ℝ} {N : ℕ}
    (hb : 0 < β) (hn : 1 ≤ N) (hv : 4 ∣ N) (B p : ℝ) :
    letI := sides_pos hn hn hn
    BandsFor {Disk.Wilson.trial (Disk.Wilson.Square N) β 81 with gasError := p} β N B := by
  letI := sides_pos hn hn hn
  have aux (T : Trial) : BandsFor {T with gasError := p} β N B ↔ BandsFor T β N B := by
    cases T
    exact Iff.rfl
  rw [aux]
  intro f
  exact realization join hb hn hv B f

theorem family81_D (join : AllGlued 81) :
    ContractD (family81 θ M C k m Disk.Engine.reading) := by
  apply Eventually.of_forall
  intro B r hr j _
  obtain ⟨b,h,H,E,pf,rfl⟩ := hr
  obtain ⟨hd,_,_,_,_,hw,_,_⟩ := pf
  have hs := Disk.Engine.trial_size (81*B) b h H E j hw.period
  rw [hs.1, hs.2, Disk.Engine.trial_eq]
  let n := H.S.side j 0
  have hn : 1 ≤ n.val := n.property
  have hv : 4 ∣ n.val := by
    change 4 ∣ (H.S.side j 0).val
    rw [Disk.Engine.length hw.period]
    exact dvd_mul_of_dvd_left hd _
  have hb := ((NuitHistoire.refinement hw.selected).1 j).2
  exact observe join (β := H.β j 0 j / 81) (N := n.val) hb hn hv (price B) (maxGas81 E.N h j)

def SelectedAC (θ : Protection D) (M C : ℝ) (k : ℕ) : Prop :=
  ∀ m : ℕ, ∀ read : Reading,
    (∀ᶠ B : ℝ in atTop, ∃ r, family81 θ M C k m read B r) ∧
    ContractA (family81 θ M C k m read) ∧ ContractC (family81 θ M C k m read)

def AvailableAC : Prop :=
  ∃ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (M C : ℝ) (k : ℕ),
    s.kernel.penalty = 401 ∧ 0 < M ∧ 0 < C ∧ SelectedAC θ M C k

def DiskInput : Prop :=
  ∀ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (M C : ℝ) (k : ℕ),
    s.kernel.penalty = 401 → 0 < M → 0 < C → SelectedAC θ M C k →
    ∃ m : ℕ, Disk.Realized (family81 θ M C k m Disk.Engine.reading)

theorem reduce_to_geometry (ac : AvailableAC) (disk : DiskInput)
    (join : AllGlued 81) : SlabTension := by
  obtain ⟨s,D,θ,M,C,k,hp,hm,hc,common⟩ := ac
  obtain ⟨m,hd⟩ := disk s D θ M C k hp hm hc common
  obtain ⟨_,A,E⟩ := common m Disk.Engine.reading
  have J : ContractD (family81 θ M C k m Disk.Engine.reading) := family81_D join
  exact slab A (Disk.contractB _ hd J) E J

#print axioms family81_D
#print axioms reduce_to_geometry
end TwistedSlab
