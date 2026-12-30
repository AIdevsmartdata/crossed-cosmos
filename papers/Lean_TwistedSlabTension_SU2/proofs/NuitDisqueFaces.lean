import GasReturn

/-!
Cost of any finite set of large faces under the unmodified action.
The direct clipped term charges each one, in every signed channel.
Adapted from GasAction and GasPositive, using OpenAI-YM-20261028
YM/Vac/Shelter.lean and YM/UVNext/COUPLING_RESET/Probe.lean,
Apache 2.0.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Faces
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

variable {G : Gauge} {n : Side} {σ A Λ δ w t u : ℝ} {R : Rep G n}

lemma large (hu : 0 ≤ u) (ht : u ≤ R.p.threshold) (V : Config G n)
    (f : Face (Per n)) (hf : u ≤ G.chord (faceValue V f)) :
    R.clip.linear * u^2 ≤ R.path.baseTerm R.clip R.p V f := by
  have hc := R.clip.tail_pos
  unfold PathData.baseTerm PathData.clipped
  apply le_add_of_le_of_nonneg
  · split
    · have hq : R.clip.linear ≤ R.clip.direct / 2 :=
        by linarith only [R.clip.kink, R.clip.quadratic_pos]
      rw [mul_div_right_comm]
      exact mul_le_mul hq (pow_le_pow_left₀ hu hf _) (sq_nonneg _) (hc.le.trans hq)
    · rw [sq, ← mul_assoc]
      exact mul_le_mul (mul_le_mul_of_nonneg_left ht hc.le) hf hu
        (mul_nonneg hc.le R.p.threshold_pos.le)
  · split <;> positivity

def excess (R : Rep G n) (A Λ δ w : ℝ) :=
  (Fintype.card (Site n):ℝ) * (R.exCost A Λ δ + w)

lemma expensive (hr : R.Lawful σ A Λ δ w) (hb : 0 ≤ R.beta)
    (hu : 0 ≤ u) (ht : u ≤ R.p.threshold) {U : Config G n}
    (S : Finset (Face (Per n))) (hS : ∀ f ∈ S, u ≤ G.chord (faceValue U f)) :
    R.eval U ≤ Real.exp (R.scalar + excess R A Λ δ w -
      R.beta * (S.card * (R.clip.linear * u^2))) := by
  have lower : R.beta * (S.card * (R.clip.linear * u^2)) -
      (Fintype.card (Site n):ℝ)*PathData.loopsPrice R.p R.beta A Λ ≤
        R.path.inChannels R.clip R.p R.beta U := by
    change _ ≤ Branch.avg _
    apply (Branch.avg_const (n:=Signed) _).symm.le.trans (Branch.avg_mono fun j => ?_)
    let V := pull j 0 U
    let e := Equiv.ofBijective (Face.send j (0:Site n)) ⟨Face.injective_send j _,
      Finite.injective_iff_surjective.mp (Face.injective_send j _)⟩
    have hc p : G.chord (faceValue V p) = G.chord (faceValue U (e p)) :=
      Face.send_price U _ _ _ G.chord G.chord_inv (fun k g => G.chord_conj g k)
    have hsum : S.card * (R.clip.linear * u^2) ≤ ∑ f,R.path.baseTerm R.clip R.p V f := by
      calc
        _ = ∑ _f ∈ S.map e.symm.toEmbedding, R.clip.linear * u^2 := by simp
        _ ≤ ∑ f ∈ S.map e.symm.toEmbedding, R.path.baseTerm R.clip R.p V f := by
          refine Finset.sum_le_sum fun f hf => large hu ht _ _ ?_
          obtain ⟨p,hp,rfl⟩ := Finset.mem_map.mp hf
          simpa [hc] using hS p hp
        _ ≤ _ := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
          (fun f _ _ => R.path.base_nonneg _ _ _ f)
    have ha := (abs_le.mp (R.path.volume_price R.clip R.p R.beta hb V hr.paths)).1
    change _ ≤ R.path.principal R.clip R.p R.beta V
    linarith only [ha,mul_le_mul_of_nonneg_left hsum hb]
  have hi := (abs_le.mp (volumeE _ hr.labels U)).1
  have hg := (le_abs_self _).trans (Activities.gas_abs_le hr.labels U)
  unfold Rep.eval
  refine (mul_le_mul_of_nonneg_left hg (Real.exp_pos _).le).trans ?_
  rw [← Real.exp_add]
  apply Real.exp_monotone
  unfold Rep.exponent Rep.scalar excess Rep.exCost
  linarith only [lower, hi]

def tubeCost (R : Rep G n) (A Λ δ t : ℝ) :=
  (Fintype.card (Site n) : ℝ) * (R.exCost A Λ δ +
    R.beta * baseBudget R.clip A t) +
  (Fintype.card (Edge (Site n)) : ℝ) * Module.finrank ℝ G.Mat * Real.log (16/t)

private lemma tubeExp (d a : ℕ) (t z c : ℝ) (ht : 0 < t) :
    Real.exp (z - (c + (a : ℝ)*d*Real.log (16/t))) =
      ((t/16)^d)^a * Real.exp (z-c) := by
  have hy : Real.log (16/t) = -Real.log (t/16) := by
    rw [← Real.log_inv]; congr 1; field_simp
  rw [show z - (c + (a : ℝ)*d*Real.log (16/t)) =
      z - c - (a : ℝ)*d*Real.log (16/t) by ring,
    mul_comm _ (Real.exp (z-c)), hy, mul_neg, sub_neg_eq_add,
    Real.exp_add, mul_assoc (a:ℝ), Real.exp_nat_mul, Real.exp_nat_mul,
    Real.exp_log (by positivity)]

lemma partition (hr : R.Lawful σ A Λ δ w) (hb : 0 ≤ R.beta) (hp : ∀ U, 0 ≤ R.eval U)
    (ht : 0 < t) (ht' : t ≤ R.p.threshold) :
    Real.exp (R.scalar - tubeCost R A Λ δ t) ≤ ∫ U, R.eval U ∂prior G n := by
  let U : Config G n := 1
  have hU (p) : faceValue U p = 1 := by simp [U,faceValue,square,travel]
  let b := R.scalar - Fintype.card (Site n) * (R.exCost A Λ δ +
    R.beta * baseBudget R.clip A t)
  have hi := (R.envelope hr).integrable (prior G n)
  have hv := gasTube_volume U ht (ht'.trans R.p.threshold_le)
  unfold tubeCost
  rw [tubeExp _ _ _ _ _ ht]
  refine (mul_le_mul_of_nonneg_right hv (Real.exp_pos b).le).trans ?_
  calc
    _ = ∫ _V in gasTube U t, Real.exp b ∂prior G n := by
      rw [setIntegral_const,smul_eq_mul]
    _ ≤ ∫ V in gasTube U t, R.eval V ∂prior G n := by
      refine setIntegral_mono_on (integrable_const _).integrableOn hi.integrableOn
        (gasTube_measurable U t) fun V hV => ?_
      have hs := gasTube_faces hU hV
      have hf : flags R.p.threshold V = ∅ := by
        rw [Finset.eq_empty_iff_forall_notMem]
        intro x hx
        obtain ⟨p,_,hbad⟩ := (flags_spec ..).mp hx
        exact hbad.not_ge ((hs p).trans ht')
      rw [Rep.eval, R.activities.gas_one R.p hf, mul_one]
      exact Real.exp_monotone (R.exponent_faces hr hb t ht ht' hs)
    _ ≤ _ := setIntegral_le_integral hi (Eventually.of_forall hp)

lemma ratio (hr : R.Lawful σ A Λ δ w) (hb : 0 ≤ R.beta) (hp : ∀ U, 0 ≤ R.eval U)
    (ht : 0 < t) (ht' : t ≤ R.p.threshold) (hu : 0 ≤ u) (hu' : u ≤ R.p.threshold)
    (S : Finset (Face (Per n))) (T : Set (Config G n)) (hT : MeasurableSet T)
    (hS : ∀ U ∈ T, ∀ f ∈ S, u ≤ G.chord (faceValue U f)) :
    (∫ U in T, R.eval U ∂prior G n) / (∫ U, R.eval U ∂prior G n) ≤
      Real.exp (excess R A Λ δ w + tubeCost R A Λ δ t -
        R.beta * (S.card * (R.clip.linear * u^2))) := by
  let c := R.scalar + excess R A Λ δ w - R.beta * (S.card * (R.clip.linear * u^2))
  have hi := (R.envelope hr).integrable (prior G n)
  have hZ := partition hr hb hp ht ht'
  apply (div_le_iff₀ ((Real.exp_pos _).trans_le hZ)).mpr
  calc
    _ ≤ ∫ _U in T, Real.exp c ∂prior G n :=
      setIntegral_mono_on hi.integrableOn (integrable_const _).integrableOn hT
        fun U hU => expensive hr hb hu hu' S (hS U hU)
    _ ≤ Real.exp c := by
      rw [setIntegral_const,smul_eq_mul]
      exact mul_le_of_le_one_left (Real.exp_pos _).le measureReal_le_one
    _ = Real.exp (excess R A Λ δ w + tubeCost R A Λ δ t -
        R.beta * (S.card * (R.clip.linear * u^2))) * Real.exp (R.scalar - tubeCost R A Λ δ t) := by
      rw [← Real.exp_add]
      unfold c
      congr 1
      ring
    _ ≤ _ := mul_le_mul_of_nonneg_left hZ (Real.exp_pos _).le

#print axioms ratio
end Disk.Faces
