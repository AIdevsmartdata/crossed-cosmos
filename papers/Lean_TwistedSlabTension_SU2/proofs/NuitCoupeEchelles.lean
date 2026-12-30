import NuitCoupeLimites
import NuitDisqueBornes
import NuitDisqueCandidat

set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open YM YM.Lattice

def AtScale (f : ℝ → ℝ) : Prop :=
  ∀ (a K η δ : ℝ), 0 < η → Scale f a K η δ →
    ∀ (n : Side) (m : ℕ), 12000 < n.val → 10000*(m+10) ≤ n.val →
      3 * ((m+10:ℕ):ℝ) / n.val < δ →
        ∃ P : Field n, Candidate f P m K η

theorem AtScale.candidates {f : ℝ → ℝ} (p : AtScale f) (hf : Collar.SmoothDisk f) :
    Candidates f := by
  obtain ⟨a,K,hK,hs⟩ := scales hf
  refine ⟨K,hK,fun η hη => ?_⟩
  obtain ⟨δ,hd⟩ := hs η hη
  obtain ⟨ρ,N,hρ,hr⟩ := limits_ready δ hd.positive
  refine ⟨ρ,N,hρ,fun n m hn _ hm => ?_⟩
  obtain ⟨h0,h1,h2⟩ := hr n m hn hm
  exact p a K η δ hη hd n m h0 h1 h2

#print axioms AtScale.candidates
end Disk.Quat.Frame
