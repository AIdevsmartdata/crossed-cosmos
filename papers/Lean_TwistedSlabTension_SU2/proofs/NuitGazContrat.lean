import NuitGaz
import Contrats

/-!
Interface to the signed fourth-moment problem.  The family supplies a
realization of the trial with the indicated Wilson error.  The convergence
of this error is proved here, uniformly in the trial index.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

open Filter MeasureTheory YM YM.Lattice YM.Wilson YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
set_option maxRecDepth 8192
set_option maxHeartbeats 4200000

variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}

/-- The denominator is the probability of the physical sector on the
fine lattice times its partition function. -/
def gasRatio81 (B : Org.Bolt A) (h N : ℕ) (u v : Om) : ℝ :=
  let H := A.B.bake.make B.history
  ((∫ U in tag81 A u v h \ goodSites A 0 h, (sharpRep (B.history N 0 h)).eval U
    ∂prior G81 (H.S.side h 0)) / gasZ81 H N) / gasP81 H N u v

def maxGas81 (B : Org.Bolt A) (h N : ℕ) : ℝ :=
  (Finset.univ : Finset (Om × Om)).sup' Finset.univ_nonempty
    (fun z => gasRatio81 B h N z.1 z.2)

lemma gasRatio81_le (B : Org.Bolt A) (h N : ℕ) (u v : Om) :
    gasRatio81 B h N u v ≤ maxGas81 B h N :=
  Finset.le_sup' (fun z : Om × Om => gasRatio81 B h N z.1 z.2) (Finset.mem_univ (u,v))

lemma flagged_le_maxGas81 (B : Org.Bolt A) (h N : ℕ) (u v : Om) :
    let H := A.B.bake.make B.history
    0 < gasP81 H N u v →
    (∫ U in tag81 A u v h \ goodSites A 0 h, (sharpRep (B.history N 0 h)).eval U
      ∂prior G81 (H.S.side h 0)) / gasZ81 H N ≤ gasP81 H N u v * maxGas81 B h N := by
  dsimp only
  intro hp
  rw [mul_comm]
  exact (div_le_iff₀ hp).mp (gasRatio81_le B h N u v)

lemma maxGas81_le {B : Org.Bolt A} {h N : ℕ} {ε : ℝ} (hg : GasSharp81 A B h ε)
    (hn : h ≤ N) : maxGas81 B h N ≤ ε := by
  refine Finset.sup'_le _ _ fun z _ => ?_
  exact (div_le_iff₀ (hg N hn z.1 z.2).1).mpr (hg N hn z.1 z.2).2

/-- Only compatibility of the run with the engine is required.  The prices
and first stage must be fixed before the large-bar quantifier. -/
def GasAdmission (family : Family) : Prop :=
  ∃ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (C M : ℝ) (k : ℕ),
    0 < C ∧ 0 < M ∧ ∀ᶠ B : ℝ in atTop, ∀ r, family B r →
      ∃ (h : ℕ) (H : History G81) (E : GasEngine H.levels H),
        h ≤ r.J₀ ∧ (r.b:ℝ) ≤ C*(Real.log (81*B))^k ∧
        ((r.b:ℝ)*((D.L s.first).val:ℝ)^h)^4 ≤
          C*(81*B)/Real.exp ((Real.log (Real.log (81*B)))^2) ∧
        GasWaitResult θ (81*B) r.b (h+1) H ∧ WilsonReturn81 E.A E.N M ∧
        ∀ j, r.J₀ ≤ j → (r.trial j).gasError ≤ maxGas81 E.N h j

theorem contractA_of_gas {family : Family} (hf : GasAdmission family) : ContractA family := by
  obtain ⟨s,D,θ,C,M,k,hC,hM,run⟩ := hf
  intro ε hε
  have ht : Tendsto (fun B : ℝ => 81*B) atTop atTop :=
    tendsto_id.const_mul_atTop (by norm_num)
  filter_upwards [run, ht.eventually (postingGasSharp81 s D θ C M k hC hM ε hε)]
    with B hb hu
  intro r hr j hj
  obtain ⟨h,H,E,h0,hb',hv,hw,wr,he⟩ := hb r hr
  exact (he j hj).trans (maxGas81_le (hu r.b h hb' hv H E hw wr) (h0.trans hj))

#print axioms contractA_of_gas
end TwistedSlab
