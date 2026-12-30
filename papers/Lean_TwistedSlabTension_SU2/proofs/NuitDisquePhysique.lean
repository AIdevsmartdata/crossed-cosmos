import NuitDisqueTirage
import NuitDisqueTypique

/-!
Physical interface. The probability law and the local kernels use the
canonical path. The estimate starts with reflected half integrals,
a numerical face budget and a support assertion for the local reading.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

variable {H : YM.RG.History G81} {h J : ℕ} {B q : ℝ}

/-- The remaining geometric input at one observation mesh. The
dissemination uses one common size (twice l) for the four directions. -/
def Disks (H : YM.RG.History G81) (J h : ℕ) (B q : ℝ) : Prop :=
  ∃ (s : Atlas) (G : Geometry s H J h B q) (l : ℕ) (_ : NeZero (l+l)),
    Nonempty (G.Dissemination (Chain.complete H J).path l) ∧
    ∀ hn : 2 ≤ (H.S.side J 0).val, G.Locality hn

theorem experiment (hs : H.Selected) (hh : h ≤ J) (hn : 2 ≤ (H.S.side J 0).val)
    (hd : Disks H J h B q) : Experiment H J h B q := by
  obtain ⟨s,G,l,hl,⟨d⟩,hg⟩ := hd
  letI := (Chain.complete H J).prob
  exact G.experiment (d.typical hs hh) hn (hg hn)

variable {S : Sheet G81} {D : Rolls S} {θ : Protection D} {M C : ℝ} {k m : ℕ}

def HasDisks (θ : Protection D) (M C : ℝ) (k m : ℕ) : Prop :=
  ∀ q : ℝ, 0 < q → ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : YM.RG.History G81)
    (E : GasEngine H.levels H), Profile81 θ M C k m (81*B) b h H E →
    ∀ J : ℕ, max h ⌈200*(81*B) / Real.log 3⌉₊ ≤ J → Disks H J h B q

theorem HasDisks.experiments (hd : HasDisks θ M C k m) :
    Experiments θ M C k m := by
  intro q hq
  filter_upwards [hd q hq] with B he
  intro b h H E pf J hj
  have hh : h ≤ J := (le_max_left _ _).trans hj
  have hd := he b h H E pf J hj
  obtain ⟨h4,_,_,_,_,hw,_⟩ := pf
  have hn := size_four (J := J) hw.period h4
  exact experiment hw.selected hh (by omega) hd

theorem HasDisks.realized (hd : HasDisks θ M C k m) (hM : 0 < M) (hC : 0 < C) :
    Realized (family81 θ M C k m reading) :=
  realized81 hM hC hd.experiments

theorem HasDisks.contract (hd : HasDisks θ M C k m) (hM : 0 < M) (hC : 0 < C)
    (spectral : ContractD (family81 θ M C k m reading)) :
    ContractB (family81 θ M C k m reading) :=
  physicalB hM hC hd.experiments spectral

#print axioms HasDisks.realized
#print axioms HasDisks.contract
end Disk.Engine
