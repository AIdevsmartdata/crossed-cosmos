/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Grand.Rapport
import Grand.Matrices

/-!
# The two-seam test on one box in four dimensions

The conclusion of `Grand.une_boite_coutures` is conditional on one inequality
for a single SU(2) Wilson box. The lattice spacing and the coupling are fixed.
The proof uses integer powers only. In `Noyau.iter μ k i`, the exponent is
`i + 1`. Here `n = 2L` is divisible by four and `i = L - 2` is even.
-/

/-! # The quadratic form of a positive transfer kernel -/

namespace Grand

open MeasureTheory D4.ChaineHaar.Noyau D4.NuitHaarTordu D4.AubeFlux D4.AubePos

variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {k : X → X → ℝ} {φ g : X → ℝ} {c : ℝ}

/-- The operator norm bound in `EstPropre` gives the same bound on the Rayleigh
quotient, by expanding the squared norm of `c f - K f`. -/
theorem majorant_estPropre (hk : Borne k) (hp : EstPropre μ k φ c) (hc : 0 < c) :
    Majorant μ k c := by
  intro f hf
  let u := agit μ k f
  have hu : MB u := agit_mb hk hf
  have hnorm : dot μ u u ≤ c ^ 2 * dot μ f f := by
    simpa only [dot, u, agit, sq] using hp.2.2.2.2.2 f hf.mes hf.bd
  have h := dot_nn μ (dif c f u)
  rw [dot_dif μ hf hu (dif_mb hf hu c), dif_dot μ hf hu hf,
    dif_dot μ hf hu hu, dot_comm μ u f] at h
  change dot μ f u ≤ c * dot μ f f
  apply le_of_mul_le_mul_left _ hc
  linarith only [hnorm, h]

/-- Applying the transfer operator to both entries of its positive quadratic
form increases the form by at most a factor `c ^ 2`. -/
theorem forme_agit_le (hk : Borne k) (sk : ∀ x y, k x y = k y x) (pk : Positif μ k)
    (hp : EstPropre μ k φ c) (hc : 0 < c) (hg : MB g) :
    (∫ x, agit μ k g x * agit μ k (agit μ k g) x ∂μ) ≤
      c ^ 2 * ∫ x, g x * agit μ k g x ∂μ := by
  have hm := majorant_estPropre hk hp hc
  calc
    _ ≤ c * dot μ (agit μ k g) (agit μ k g) := hm _ (agit_mb hk hg)
    _ ≤ c * (c * dot μ g (agit μ k g)) :=
      mul_le_mul_of_nonneg_left (contraction hk sk pk hc hm hg) hc.le
    _ = _ := by rw [← mul_assoc, ← sq]; rfl

end Grand



/-! # Two seams in a cyclic integral

The two arcs between the seams have length `i + 1` each. A full seam carries
the kernel `k` and a free seam carries the rank-one kernel `f ⊗ f`.
-/

noncomputable section

namespace Grand

open MeasureTheory D4 D4.ChaineHaar.Noyau D4.NuitHaarTordu D4.AubeFlux D4.AubePos

variable {X : Type*} [MeasurableSpace X]

/-- The trace of the two arcs with seam kernels `u` and `v`. -/
def doubleSeam (μ : Measure X) (k : X → X → ℝ) (i : ℕ) (u v : X → X → ℝ) : ℝ :=
  ∫ x, conv μ (conv μ u (iter μ k i)) (conv μ v (iter μ k i)) x x ∂μ

private lemma outer_conv (μ : Measure X) (f g : X → ℝ) {r : X → X → ℝ}
    (sr : ∀ x y, r x y = r y x) :
    conv μ (fun x y => f x * g y) r = fun x y => f x * agit μ r g y := by
  funext x y
  unfold conv agit
  rw [← integral_const_mul]
  apply integral_congr_ae
  filter_upwards with z
  rw [mul_assoc, sr z y, mul_comm (g z)]

variable {μ : Measure X} [IsProbabilityMeasure μ] {k : X → X → ℝ} {f : X → ℝ}

private lemma append_arcs (μ : Measure X) [IsProbabilityMeasure μ] (hk : Borne k) (i j : ℕ) :
    iter μ k (i + j + 1) = conv μ (iter μ k i) (iter μ k j) := by
  simp only [ChaineHaar.iter_eq_kernelPower]
  exact MassGap.KernelPower.iter_add (μ := μ) (bdd hk) i j

/-- Two free seams separate the cycle into two identical factors. -/
theorem doubleSeam_free_free (hk : Borne k) (sk : ∀ x y, k x y = k y x) (i : ℕ) :
    doubleSeam μ k i (fun x y => f x * f y) (fun x y => f x * f y) =
      (dot μ f (agit μ (iter μ k i) f)) ^ 2 := by
  rw [doubleSeam, outer_conv μ f f (iter_symm μ hk sk i)]
  generalize agit μ (iter μ k i) f = g
  rw [sq, dot, ← integral_mul_const]
  apply integral_congr_ae
  filter_upwards with x
  rw [conv, ← integral_const_mul]
  apply integral_congr_ae
  filter_upwards with y
  ring

/-- One free seam gives a matrix element of the remaining `2 * i + 3` steps. -/
theorem doubleSeam_free_full (hk : Borne k) (sk : ∀ x y, k x y = k y x) (hf : MB f) (i : ℕ) :
    doubleSeam μ k i (fun x y => f x * f y) k =
      dot μ f (agit μ (iter μ k (2 * i + 2)) f) := by
  have h : conv μ k (iter μ k i) = iter μ k (i + 1) := rfl
  rw [doubleSeam, outer_conv μ f f (iter_symm μ hk sk i), h,
    outer_conv μ f _ (iter_symm μ hk sk (i + 1)),
    show 2 * i + 2 = (i + 1) + i + 1 by omega, append_arcs μ hk,
    agit_comp μ (iterB μ hk (i + 1)) (iterB μ hk i) hf]
  rfl

/-- Two full seams recover the ordinary cyclic integral. -/
theorem doubleSeam_full_full (hk : Borne k) (i : ℕ) :
    doubleSeam μ k i k k = cyc μ k (2 * (i + 2)) := by
  rw [show 2 * (i + 2) = ((i + 1) + (i + 1) + 1) + 1 by omega,
    cyc_succ_diag μ hk, append_arcs μ hk]
  rfl

end Grand
end



/-!
# One seam in the SU(2) transfer kernel

The spatial plaquettes retain their coupling `β` on both slices. Only the temporal
plaquettes between them receive the coupling `u`. At zero temporal coupling the
product Haar integral is one and the kernel factors as `face x * face y`.
-/

noncomputable section

namespace Grand

open MeasureTheory D4 D4.BoiteWilson D4.ChaineHaar.Haar D4.NuitHaarTordu
open D4.Limite4D.Cylindre

/-- The square root of the spatial Wilson weight of one slice. -/
def face (β : ℝ) (a b c : ℕ) (x : Rectangles.TrancheR a b c) : ℝ :=
  Real.sqrt (spatial β x)

theorem face_pos (β : ℝ) (a b c : ℕ) (x : Rectangles.TrancheR a b c) :
    0 < face β a b c x :=
  Real.sqrt_pos.2 (Finset.prod_pos fun _ _ => Real.exp_pos _)

theorem face_continu (β : ℝ) (a b c : ℕ) : Continuous (face β a b c) := by
  have hs : Continuous (spatial (a := a) (b := b) (c := c) β) :=
    continuous_poidsGen (pas3 a b c) β
  exact Real.continuous_sqrt.comp hs

theorem face_mb (β : ℝ) (a b c : ℕ) : MB (face β a b c) := by
  have hc := face_continu β a b c
  obtain ⟨B, hB⟩ := (isCompact_range hc.norm).bddAbove
  refine ⟨hc.measurable, B, fun x => ?_⟩
  rw [← Real.norm_eq_abs]
  exact hB (Set.mem_range_self x)

/-- One transfer step with temporal coupling `u` and spatial coupling `β`. -/
def couture (β : ℝ) (a b c : ℕ) (u : ℝ) (x y : Rectangles.TrancheR a b c) : ℝ :=
  face β a b c x * (∫ h, temporel u x h y ∂mesTemps a b c) * face β a b c y

theorem couture_beta (β : ℝ) (a b c : ℕ) : couture β a b c β = noyauT β a b c := rfl

theorem couture_zero (β : ℝ) (a b c : ℕ) :
    couture β a b c 0 = fun x y => face β a b c x * face β a b c y := by
  funext x y
  have ht (h : Temps a b c) : temporel 0 x h y = 1 := by
    simp [temporel, TransfertFini.temporal, WilsonQuat.wilsonW]
  simp [couture, ht]

end Grand
end

noncomputable section

namespace Grand

open MeasureTheory D4 D4.ChaineHaar D4.ChaineHaar.Noyau D4.ChaineHaar.Haar
open D4.NuitHaarTordu D4.AubeFlux D4.AubePos

set_option autoImplicit false
set_option maxHeartbeats 800000

section Kernel

variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {k : X → X → ℝ} {f φ : X → ℝ} {c : ℝ}

/-- The matrix element of the power with exponent i + 1. -/
def seamMoment (μ : Measure X) (k : X → X → ℝ) (i : ℕ) (f : X → ℝ) : ℝ :=
  dot μ f (agit μ (iter μ k i) f)

private theorem seamMoment_step (hk : Borne k) (sk : ∀ x y, k x y = k y x)
    (hf : MB f) (i : ℕ) :
    seamMoment μ k (i+2) f = seamMoment μ k i (agit μ k f) := by
  change dot μ f (agit μ (conv μ k (iter μ k (i+1))) f) = _
  rw [agit_comp μ hk (iterB μ hk _) hf,
    adjoint μ hk sk hf (agit_mb (iterB μ hk _) hf), dernier μ hk i,
    agit_comp μ (iterB μ hk _) hk hf]
  rfl

/-- Move a pair of steps to the test function, then apply the quadratic form bound. -/
theorem seamMoment_two_le (hk : Borne k) (sk : ∀ x y, k x y = k y x)
    (pk : Positif μ k) (hp : EstPropre μ k φ c) (hc : 0 < c) (hf : MB f) (m : ℕ) :
    seamMoment μ k (2*m+2) f ≤ c^2 * seamMoment μ k (2*m) f := by
  induction m generalizing f with
  | zero =>
    rw [seamMoment_step hk sk hf]
    exact forme_agit_le hk sk pk hp hc hf
  | succ m ih =>
    rw [seamMoment_step hk sk hf (2*(m+1)), show 2*(m+1) = 2*m+2 by omega,
      seamMoment_step hk sk hf (2*m)]
    exact ih (agit_mb hk hf)

theorem seamMoment_move_le (hk : Borne k) (sk : ∀ x y, k x y = k y x)
    (pk : Positif μ k) (hp : EstPropre μ k φ c) (hc : 0 < c) (hf : MB f) (m r : ℕ) :
    seamMoment μ k (2*(m+r)) f ≤ c^(2*r) * seamMoment μ k (2*m) f := by
  induction r with
  | zero => simp
  | succ r ih =>
    rw [show 2*(m+r.succ) = 2*(m+r)+2 by omega]
    refine (seamMoment_two_le hk sk pk hp hc hf (m+r)).trans ?_
    rw [show 2*r.succ = 2+2*r by omega, pow_add, mul_assoc]
    exact mul_le_mul_of_nonneg_left ih (sq_nonneg c)

private theorem posIntSeam {g : X → ℝ} (hg : MB g) (h0 : ∀ x, 0 < g x) :
    0 < ∫ x, g x ∂μ := by
  rw [integral_pos_iff_support_of_nonneg (fun x => (h0 x).le) (hg.int μ)]
  have he : Function.support g = Set.univ := Set.eq_univ_of_forall fun x => (h0 x).ne'
  rw [he, measure_univ]
  exact one_pos

theorem seamMoment_pos (hk : Borne k) (hk0 : ∀ x y, 0 < k x y)
    (hf : MB f) (hf0 : ∀ x, 0 < f x) (i : ℕ) :
    0 < seamMoment μ k i f := by
  have pos (j : ℕ) : ∀ x y, 0 < iter μ k j x y := by
    induction j with
    | zero => exact hk0
    | succ j ih =>
      intro x y
      have ha := MB.paire (u := fun _ => x) (v := id) hk measurable_const measurable_id
      have hb := MB.paire (u := id) (v := fun _ => y) (iterB μ hk j) measurable_id measurable_const
      exact posIntSeam (μ := μ) (ha.mul hb) (fun t => mul_pos (hk0 x t) (ih t y))
  refine posIntSeam (hf.mul (agit_mb (μ := μ) (iterB μ hk i) hf)) (fun x => ?_)
  refine mul_pos (hf0 x) ?_
  have h := MB.paire (u := fun _ => x) (v := id) (iterB μ hk i) measurable_const measurable_id
  exact posIntSeam (μ := μ) (h.mul hf) (fun y => mul_pos (pos i x y) (hf0 y))

/-- The cross-multiplied rank-one bound for two opposite seams. -/
theorem doubleSeam_le (hk : Borne k) (sk : ∀ x y, k x y = k y x)
    (pk : Positif μ k) (hp : EstPropre μ k φ c) (hc : 0 < c) (hf : MB f)
    {i : ℕ} (hi : Even i) :
    doubleSeam μ k i (fun x y => f x * f y) k ^ 2 ≤
    doubleSeam μ k i (fun x y => f x * f y) (fun x y => f x * f y) * c ^ (2*(i+2)) := by
  rw [doubleSeam_free_full hk sk hf, doubleSeam_free_free hk sk]
  have hle : seamMoment μ k (2*i+2) f ≤ c^(i+2) * seamMoment μ k i f := by
    obtain ⟨m, hm⟩ := hi
    have H := seamMoment_move_le hk sk pk hp hc hf m (m+1)
    rw [show 2*(m+(m+1)) = 2*i+2 by omega, show 2*(m+1) = i+2 by omega,
        show 2*m=i by omega] at H
    exact H
  have hnn : 0 ≤ seamMoment μ k (2*i+2) f :=
    iter_positif hk sk pk _ f hf.mes hf.bd
  change seamMoment μ k (2*i+2) f ^ 2 ≤ seamMoment μ k i f ^ 2 * c ^ (2*(i+2))
  refine (pow_le_pow_left₀ hnn hle 2).trans_eq ?_
  rw [mul_pow, ← pow_mul, Nat.mul_comm (i+2) 2, mul_comm]

end Kernel

/-- The box with opposite temporal seams, on the section of side `2*n`.
For a positive multiple of four the two ordinary arcs each have `n/2 - 1` steps. -/
def Hcout (β : ℝ) (n : ℕ) (u v : ℝ) : ℝ :=
  doubleSeam (mesTranche (2*n) (2*n) (2*n)) (noyauT β (2*n) (2*n) (2*n))
    (n/2 - 2) (couture β (2*n) (2*n) (2*n) u) (couture β (2*n) (2*n) (2*n) v)

private theorem seam_index {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) :
    Even (n/2 - 2) ∧ 2 * (n/2 - 2 + 2) = n := by
  obtain ⟨m, hm⟩ := h4
  exact ⟨⟨m-1, by omega⟩, by omega⟩

theorem Hcout_full (β : ℝ) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) :
    Hcout β n β β = ZHaar β (2*n) (2*n) (2*n) n := by
  rw [Hcout, couture_beta, doubleSeam_full_full (noyauT_borne β _ _ _),
    (seam_index hn h4).2, ZHaar_cyc]

theorem Hcout_free_pos (β : ℝ) (n : ℕ) : 0 < Hcout β n 0 0 := by
  rw [Hcout, couture_zero, doubleSeam_free_free (noyauT_borne β _ _ _) (noyauT_symm β _ _ _)]
  exact pow_pos (seamMoment_pos (μ := mesTranche (2*n) (2*n) (2*n))
    (noyauT_borne β _ _ _) (noyauT_pos β _ _ _) (face_mb β _ _ _) (face_pos β _ _ _) _) 2

/-- Two-seam affinity of the SU(2) box. -/
def affiniteCoutures (β : ℝ) (n : ℕ) : ℝ :=
  Hcout β n 0 β ^ 2 / (Hcout β n 0 0 * Hcout β n β β)

/-- The affinity is bounded above by the ground-state weight. -/
theorem affiniteCoutures_le {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n)
    {φ : Rectangles.TrancheR (2*n) (2*n) (2*n) → ℝ} {c : ℝ}
    (hp : EstPropre (mesTranche (2*n) (2*n) (2*n)) (noyauT β (2*n) (2*n) (2*n)) φ c) :
    affiniteCoutures β n ≤ c^n / ZHaar β (2*n) (2*n) (2*n) n := by
  have hc := (signe_estPropre_SU2Haar β _ _ _ hp).1
  have h := doubleSeam_le (noyauT_borne β _ _ _) (noyauT_symm β _ _ _)
    (psd_noyauT β hβ _ _ _) hp hc (face_mb β _ _ _) (seam_index hn h4).1
  rw [(seam_index hn h4).2] at h
  have hz := ZHaar_pos β (2*n) (2*n) (2*n) n
  rw [affiniteCoutures, Hcout_full β hn h4, ← div_div]
  refine div_le_div_of_nonneg_right ((div_le_iff₀ (Hcout_free_pos β n)).2 ?_) hz.le
  rw [mul_comm (c^n), Hcout, Hcout, couture_zero, couture_beta]
  exact h

/-- The two-seam test at a fixed lattice spacing. The hypothesis on the three
integrals on one box is the sole analytic input left to establish. -/
theorem une_boite_coutures {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n)
    (hC : Hcout β n 0 β ^ 2 ≥ (40/41 : ℝ) * Hcout β n 0 0 * Hcout β n β β) :
    Conclusions β n := by
  obtain ⟨C, hC0, hkb, φ, c, hp, -⟩ := existe_estPropre_norme
    (mesTranche (2*n) (2*n) (2*n)) (noyauT_continu β _ _ _)
    (noyauT_symm β _ _ _) (noyauT_pos β _ _ _)
  have hc := (signe_estPropre_SU2Haar β _ _ _ hp).1
  have hz := ZHaar_pos β (2*n) (2*n) (2*n) n
  have hbb : 0 < Hcout β n β β := by rw [Hcout_full β hn h4]; exact hz
  have hA : (40/41 : ℝ) ≤ affiniteCoutures β n := by
    apply (le_div_iff₀ (mul_pos (Hcout_free_pos β n) hbb)).2
    rw [← mul_assoc]
    exact hC
  have ht := (le_div_iff₀ hz).1 (hA.trans (affiniteCoutures_le hβ hn h4 hp))
  refine entree_valeur_propre hβ hn h4 hp ?_
  linarith only [ht, pow_pos hc n]

/-- The same entry expressed as a ratio. Both factors in the denominator
are positive, so this is equivalent to the cross-multiplied hypothesis. -/
theorem une_boite_affinite {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n)
    (hA : (40/41 : ℝ) ≤ affiniteCoutures β n) : Conclusions β n := by
  have hbb : 0 < Hcout β n β β := by rw [Hcout_full β hn h4]; exact ZHaar_pos β _ _ _ _
  apply une_boite_coutures hβ hn h4
  rw [mul_assoc]
  exact (le_div_iff₀ (mul_pos (Hcout_free_pos β n) hbb)).1 hA

/-- At zero coupling all seams coincide. This provides a check of the
normalisation without asserting anything about positive couplings. -/
theorem affiniteCoutures_zero (n : ℕ) : affiniteCoutures 0 n = 1 := by
  have h := (Hcout_free_pos 0 n).ne'
  rw [affiniteCoutures, sq, div_self (mul_ne_zero h h)]

end Grand
end

/-- The same conclusions in the matrix formulation, from the seam test
in the quaternion transfer-kernel formulation. -/
theorem OneSmallBox.conclusions_of_seam_affinity {β : ℝ} (hβ : 0 ≤ β) {n : ℕ}
    (hn : 0 < n) (h4 : 4 ∣ n) (hA : (40/41 : ℝ) ≤ Grand.affiniteCoutures β n) :
    OneSmallBox.Conclusions β n := by
  have h := Grand.une_boite_affinite hβ hn h4 hA
  exact OneSmallBox.Bridge.conclusions_of_quat hn h.gap h.limit h.area

#print axioms Grand.doubleSeam_le
#print axioms Grand.Hcout_full
#print axioms Grand.Hcout_free_pos
#print axioms Grand.affiniteCoutures_le
#print axioms Grand.une_boite_coutures
#print axioms Grand.une_boite_affinite
#print axioms Grand.affiniteCoutures_zero
#print axioms OneSmallBox.conclusions_of_seam_affinity
