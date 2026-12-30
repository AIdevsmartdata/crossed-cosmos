import NuitGazCopiesAxes
import NuitBandeCible

/-! Apply the abstract cutting identity to the actual product Haar
measures, Wilson steps and reflected columns. All time lengths above
the cutoff are allowed, including odd lengths. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip
open MeasureTheory PlanLean2 YM.Copies TwoSigns TwoSigns.Bare Disk Disk.Wilson
set_option maxHeartbeats 1300000
set_option maxRecDepth 4096

lemma step_meas (k : ℕ) (L : Fin 3 → ℕ) [∀ i, NeZero (L i)] (β : ℝ) :
    Measurable (fun z : X k L × U k L × X k L => step k L β z.1 z.2.1 z.2.2) := by
  haveI : SecondCountableTopology (U k L) := by unfold U; infer_instance
  haveI : SecondCountableTopology (X k L) := by unfold X; infer_instance
  haveI : BorelSpace (U k L) := by unfold U; infer_instance
  haveI : BorelSpace (X k L) := by unfold X; infer_instance
  exact (step_cont k L β).measurable.comp
    (f := fun z : X k L × U k L × X k L => ((z.1,z.2.2),z.2.1)) (by fun_prop)

lemma front_of_sewing (sew : Path.Sewing) (k : ℕ) : FrontGlued k := by
  intro β N M hb hN he hM B f hm hcap E hE
  have hn : 0 < N := by omega
  have hpM : 0 < M := by omega
  haveI : NeZero N := ⟨hn.ne'⟩
  haveI ht := sides_pos hn hpM hn
  haveI hl : ∀ i, NeZero (layout N M i) := fun i => ht i.succ
  let L := layout N M
  obtain ⟨hf,hbnd⟩ := markFn_bdd (M := M) β f E hm hcap
  have hw : N/2 + N/2 = N := by obtain ⟨_,h⟩ := he; omega
  obtain ⟨P,hP,hsew⟩ := sew (μ k L) (ν k L) (K k L β) (step k L β)
    (N/2) (markFn (M := M) β f E) (by omega) (inverse_preserving k L)
    (fun x u y => (step_back β x u y).symm) (K_eq k L β) (hs k L β)
    (step_meas k L β) (step_bound k L β) hf hbnd
  refine ⟨{
    X := X k L
    μ := μ k L
    K := K k L β
    P := P
    hc := hc k L β
    hs := hs k L β
    hp := hp k L hb.le
    hb := hP
    zero := zero k β hn hpM
    one := ?_
    two := ?_ }⟩
  · intro v hv
    haveI : NeZero v := ⟨by omega⟩
    exact (hsew v (hw.le.trans hv)).1.trans (marked_one_band hN he hpM hv β f E hE).symm
  · intro v hv
    haveI : NeZero v := ⟨by omega⟩
    have hh := (hsew v (hw.le.trans hv)).2.trans (marked_pair_band hN he hpM hv β f E hE).symm
    rw [hw] at hh
    exact hh

theorem allGlued_of_sewing (sew : Path.Sewing) : AllGlued 81 :=
  all_of_front (front_of_sewing sew 81)

#print axioms front_of_sewing
#print axioms allGlued_of_sewing
end Tension.Strip
