import NuitDisqueRecollement
import YM.Copies.Piece

/-!
Product-Haar volume for the free core links. A deterministic filling,
stable on a chord ball in every link, suffices for the price proof.
The logarithmic cost of all links and all copies is charged explicitly.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Collar
open MeasureTheory YM YM.Copies
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 3200000
set_option maxRecDepth 8192

variable {ι : Type*} [Fintype ι] {G : Gauge} {Y : Type*}

def tube (v : ι → G.El) (r : ℝ) : Set (ι → G.El) :=
  Set.pi Set.univ fun i => (fun x : G.El => x * (v i)⁻¹) ⁻¹' G.shell r

lemma tube_meas (v : ι → G.El) (r : ℝ) : MeasurableSet (tube v r) :=
  MeasurableSet.univ_pi fun i => (measurable_mul_const (v i)⁻¹) (G.shell_meas _)

def volumeCost (G : Gauge) (n : ℕ) (r : ℝ) :=
  (n : ℝ) * Module.finrank ℝ G.Mat * Real.log (4/r)

lemma volume (v : ι → G.El) {r : ℝ} (hr : 0 < r) (hr' : r ≤ 1) :
    Real.exp (-volumeCost G (Fintype.card ι) r) ≤
      (Measure.pi (fun _ : ι => G.probHaar)).real (tube v r) := by
  have he (i : ι) :
      G.probHaar ((fun x : G.El => x * (v i)⁻¹) ⁻¹' G.shell r) = G.probHaar (G.shell r) :=
    (measurePreserving_mul_right G.probHaar (v i)⁻¹).measure_preimage
      (G.shell_meas _).nullMeasurableSet
  have hy : Real.log (4/r) = -Real.log (r/4) := by
    rw [← Real.log_inv]; congr 1; field_simp
  unfold volumeCost tube
  rw [hy, mul_neg,neg_neg,mul_assoc,Real.exp_nat_mul,Real.exp_nat_mul,
    Real.exp_log (by positivity),measureReal_def,Measure.pi_pi]
  simp_rw [he]
  rw [Finset.prod_const, Finset.card_univ, ENNReal.toReal_pow]
  exact pow_le_pow_left₀ (by positivity) (G.shell_ge r hr hr') _

/-- Only one inexpensive center is required per collar. The tube
statement is a deterministic modulus on the leading energy, and the
error on the other terms is uniform over the passing set. -/
structure Stable (D : Core Y (ι → S.El)) (B ε r : ℝ) where
  haar : D.dv = Measure.pi (fun _ : ι => S.probHaar)
  Bpos : 0 < B
  eps : 0 ≤ ε
  small : 3 * ε ≤ 81 / 5
  rad : 0 < r
  short : r ≤ 1
  bill : volumeCost S (Fintype.card ι) r ≤ ε * B
  kinetic : Y → (ι → S.El) → ℝ
  pos : ∀ y v, D.A y v → 0 ≤ kinetic y v
  remainder : ∀ y v, D.T y v → |D.L y v - kinetic y v| ≤ ε * B
  centers : ∀ y, (∃ v, D.A y v) → ∃ v, kinetic (D.C y) v ≤ 45.7 * 81 * B ∧
    ∀ w, (∀ i, S.chord (w i * (v i)⁻¹) ≤ r) →
      D.T (D.C y) w ∧ kinetic (D.C y) w - kinetic (D.C y) v ≤ 0.1 * 81 * B

theorem Stable.filling {D : Core Y (ι → S.El)} {B ε r : ℝ}
    (h : Stable D B ε r) : D.Filling B 81 ε := by
  refine ⟨h.Bpos, by norm_num, h.eps, h.small, ?_, ?_⟩
  · intro y v hv
    linarith only [h.pos y v hv, (abs_le.mp (h.remainder y v (D.sub y v hv))).1]
  · intro y hy
    obtain ⟨v,hv,near⟩ := h.centers y hy
    refine ⟨tube v r, tube_meas v r, ?_, ?_⟩
    · rw [h.haar, neg_mul]
      exact (Real.exp_monotone (neg_le_neg h.bill)).trans (volume v h.rad h.short)
    · intro w hw
      obtain ⟨ht,hl⟩ := near w (fun i => hw i (Set.mem_univ _))
      exact ⟨ht, by linarith only [hv,hl,(abs_le.mp (h.remainder _ _ ht)).2]⟩

#print axioms Stable.filling
end Disk.Collar
