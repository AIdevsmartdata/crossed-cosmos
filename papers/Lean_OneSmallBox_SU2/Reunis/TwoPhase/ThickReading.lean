/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import TwoPhase.Thick

/-!
# Reading a function of a thick slab as a kernel

`f` is a function of the lattice field on `ℤ³` which reads only the links with origin in the layers `0 ≤ t < R` of the axis 2, for example the sign of a column of `R` slices. On the torus `s × n × 4h` with
`R + 1 ≤ h`, the expectation of `f` times its translate by half a period is `Tr (D R D R) / Tr K^(4h)`, where `D` is the kernel of `h` steps with `f` inserted (`block`). The integrals over paths are the
`chain` of `Haar3.lean`.
-/

noncomputable section

namespace TwoPhase

open MeasureTheory ChaineHaar OneBox Haar3 Haar3.Aire Haar3.Aire.Flux Haar3.Torsions Haar3.Cube
open MassGap.KernelPower MassGap.HiddenChain MassGap.ChainClosing

/-! ## Paths -/

section Paths

variable {X Y : Type} [MeasurableSpace X] [MeasurableSpace Y] [Nonempty Y] {μ : Measure X} {ν : Measure Y} [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] {w : X → Y → X → ℝ} {Cw : ℝ}

/-- The kernel of `m + 1` steps with the insertion `F`, which reads the points `0, …, m` of the path. -/
def block (μ : Measure X) (ν : Measure Y) (w : X → Y → X → ℝ) (m : ℕ) (F : (ℕ → X) → (ℕ → Y) → ℝ) : X → X → ℝ := fun x y => chain μ ν w m (fun V A => F V A * kern ν w (V m) y) x

variable (hS : Step w Cw) {m : ℕ} {F : (ℕ → X) → (ℕ → Y) → ℝ} (hF : Ins F 1)
include hS hF

theorem block_ins (y : X) : Ins (fun V A => F V A * kern ν w (V m) y) (1 * Cw) :=
  ⟨hF.meas.mul (((measurable_kern (ν := ν) hS.meas).comp (measurable_id.prodMk measurable_const)).comp ((measurable_pi_apply m).comp measurable_fst)), fun V A =>
    abs_mul_le_of (hF.bdd V A) (abs_kern_le hS.le_one _ _)⟩

theorem block_bdd : Bdd (block μ ν w m F) := by
  refine ⟨?_, Cw ^ m * (1 * Cw), fun x y => abs_chain_le hS.le_one m (block_ins hS hF y).bdd x⟩
  have h : Measurable (fun q : X × (ℕ → X) × (ℕ → Y) => F q.2.1 q.2.2 * kern ν w (q.2.1 m) q.1) :=
    (hF.meas.comp measurable_snd).mul (mcomp2 (measurable_kern (ν := ν) hS.meas) ((measurable_pi_apply m).comp (measurable_fst.comp measurable_snd)) measurable_fst)
  exact (measurable_chain (μ := μ) (ν := ν) hS.meas m (P := X) (G := fun y V A => F V A * kern ν w (V m) y) h).comp measurable_swap

/-- The kernel with an insertion is at most the kernel of the steps. -/
theorem block_dom (x y : X) : |block μ ν w m F x y| ≤ iter μ (kern ν w) m x y := by
  have k0 : ∀ x y, 0 ≤ kern ν w x y := fun x y => integral_nonneg fun a => hS.nonneg x a y
  have one : Ins (fun (V : ℕ → X) (_ : ℕ → Y) => kern ν w (V m) y) Cw :=
    ⟨((measurable_kern (ν := ν) hS.meas).comp (measurable_id.prodMk measurable_const)).comp ((measurable_pi_apply m).comp measurable_fst), fun V _ => abs_kern_le hS.le_one _ _⟩
  have hI := block_ins (ν := ν) (m := m) hS hF y
  have e : iter μ (kern ν w) m x y = chain μ ν w m (fun V _ => kern ν w (V m) y) x := (chain_end_kern y m x).symm
  have up : ∀ {G : (ℕ → X) → (ℕ → Y) → ℝ}, Ins G 1 → chain μ ν w m (fun V A => G V A * kern ν w (V m) y) x ≤ iter μ (kern ν w) m x y := fun {G} hG => by
    rw [e]
    refine chain_mono hS.meas hS.le_one hS.nonneg m (block_ins (ν := ν) (m := m) hS hG y).meas one.meas (block_ins (ν := ν) (m := m) hS hG y).bdd one.bdd (fun V A => ?_) x
    exact mul_le_of_le_one_left (k0 _ _) ((le_abs_self _).trans (hG.bdd V A))
  refine abs_le.2 ⟨?_, up hF⟩
  have h := up (G := fun V A => -F V A) ⟨hF.meas.neg, fun V A => by rw [abs_neg]; exact hF.bdd V A⟩
  have n : chain μ ν w m (fun V A => -F V A * kern ν w (V m) y) x = -block μ ν w m F x y := by
    have := chain_const_mul (μ := μ) (ν := ν) (w := w) (-1) m (fun V A => F V A * kern ν w (V m) y) x
    unfold block
    rw [← neg_one_mul, ← this]
    exact chain_congr m fun V A _ => by ring
  rw [n] at h
  linarith

/-- The kernel applied to a function of the end point. -/
theorem block_apply (hl : LocalUpTo m F) {Φ : X → ℝ} (hΦ : Measurable Φ) {B : ℝ} (hB : ∀ y, |Φ y| ≤ B) (x : X) :
    chain μ ν w (m + 1) (fun V A => F V A * Φ (V (m + 1))) x = ∫ y, block μ ν w m F x y * Φ y ∂μ := by
  have s := chain_split (μ := μ) (ν := ν) (w := w) m 1 (G1 := F) (fun V _ => Φ (V 1)) x hl
  have e1 : ∀ z, chain μ ν w 1 (fun V _ => Φ (V 1)) z = ∫ y, kern ν w z y * Φ y ∂μ := fun z => by
    have := chain_end_iter (μ := μ) (ν := ν) hS.meas hS.le_one hΦ hB 0 z
    exact this
  have e0 : (fun (V : ℕ → X) (A : ℕ → Y) => F V A * Φ (V (m + 1))) = fun V A => F V A * (fun (V : ℕ → X) (_ : ℕ → Y) => Φ (V 1)) (sshift V m) (sshift A m) := by
    funext V A
    simp only [sshift, Nat.add_comm 1 m]
  rw [e0, s]
  simp only [e1]
  have hm : Measurable (fun r : X × (ℕ → X) × (ℕ → Y) => F r.2.1 r.2.2 * kern ν w (r.2.1 m) r.1 * Φ r.1) :=
    ((hF.meas.comp measurable_snd).mul (mcomp2 (measurable_kern (ν := ν) hS.meas) ((measurable_pi_apply m).comp (measurable_fst.comp measurable_snd)) measurable_fst)).mul (hΦ.comp measurable_fst)
  have c := Haar3.Aire.chain_integrale (μ := μ) (ν := ν) (π := μ) hS.meas hS.le_one m hm (B := 1 * Cw * B) (fun y V A => abs_mul_le_of ((block_ins (ν := ν) (m := m) hS hF y).bdd V A) (hB y)) x
  have e2 : ∀ y, block μ ν w m F x y * Φ y = chain μ ν w m (fun V A => F V A * kern ν w (V m) y * Φ y) x := fun y => by
    unfold block
    rw [mul_comm, ← chain_const_mul]
    exact chain_congr m fun V A _ => by ring
  simp only [e2]
  rw [c]
  refine chain_congr m fun V A _ => ?_
  simp only [mul_assoc]
  rw [integral_const_mul]

omit hF in
theorem steps_apply {Φ : X → ℝ} (hΦ : Measurable Φ) {B : ℝ} (hB : ∀ y, |Φ y| ≤ B) (x : X) : chain μ ν w (m + 1) (fun V _ => Φ (V (m + 1))) x = ∫ y, iter μ (kern ν w) m x y * Φ y ∂μ :=
  chain_end_iter hS.meas hS.le_one hΦ hB m x

/-- **The closed path with two insertions at half a period**, period `4 (m + 1)`. -/
theorem two_blocks (hl : LocalUpTo m F) :
    Zh μ ν w ((m + 1) + ((m + 1) + ((m + 1) + m))) (fun V A => F V A * F (sshift V (2 * (m + 1))) (sshift A (2 * (m + 1)))) =
      pr μ (conv μ (block μ ν w m F) (iter μ (kern ν w) m)) (fun x y => conv μ (block μ ν w m F) (iter μ (kern ν w) m) y x) := by
  have hk : Bdd (kern ν w) := bdd_kern hS.meas hS.le_one
  have bR : Bdd (iter μ (kern ν w) m) := hk.iter m
  have bD : Bdd (block μ ν w m F) := block_bdd hS hF
  have bA := bD.conv (μ := μ) bR
  have hl1 : LocalUpTo (m + 1) F := hl.mono (Nat.le_succ m)
  -- the last two quarters
  have c2 : ∀ x z, chain μ ν w ((m + 1) + m) (fun V A => F V A * kern ν w (V ((m + 1) + m)) x) z = conv μ (block μ ν w m F) (iter μ (kern ν w) m) z x := fun x z => by
    have s := chain_split (μ := μ) (ν := ν) (w := w) (m + 1) m (G1 := F) (fun V _ => kern ν w (V m) x) z hl1
    have e : (fun (V : ℕ → X) (A : ℕ → Y) => F V A * kern ν w (V ((m + 1) + m)) x) = fun V A => F V A * (fun (V : ℕ → X) (_ : ℕ → Y) => kern ν w (V m) x) (sshift V (m + 1)) (sshift A (m + 1)) := by
      funext V A
      simp only [sshift, Nat.add_comm m (m + 1)]
    rw [e, s]
    simp only [chain_end_kern]
    obtain ⟨B, hB⟩ := bR.bdd
    exact block_apply hS hF hl (bR.col x) (fun y => hB y x) z
  -- the last three quarters
  have c1 : ∀ x y, chain μ ν w ((m + 1) + ((m + 1) + m)) (fun V A => F (sshift V (m + 1)) (sshift A (m + 1)) * kern ν w (V ((m + 1) + ((m + 1) + m))) x) y =
      conv μ (iter μ (kern ν w) m) (conv μ (block μ ν w m F) (iter μ (kern ν w) m)) y x := fun x y => by
    have s := chain_split (μ := μ) (ν := ν) (w := w) (m + 1) ((m + 1) + m) (G1 := fun _ _ => 1) (fun V A => F V A * kern ν w (V ((m + 1) + m)) x) y (localUpTo_const (m + 1) 1)
    have e : (fun (V : ℕ → X) (A : ℕ → Y) => F (sshift V (m + 1)) (sshift A (m + 1)) * kern ν w (V ((m + 1) + ((m + 1) + m))) x) =
        fun V A => (fun (_ : ℕ → X) (_ : ℕ → Y) => (1 : ℝ)) V A * (fun (V : ℕ → X) (A : ℕ → Y) => F V A * kern ν w (V ((m + 1) + m)) x) (sshift V (m + 1)) (sshift A (m + 1)) := by
      funext V A
      simp only [sshift, one_mul, Nat.add_comm ((m + 1) + m) (m + 1)]
    rw [e, s]
    simp only [c2, one_mul]
    obtain ⟨B, hB⟩ := bA.bdd
    exact steps_apply hS (bA.col x) (fun z => hB z x) y
  -- the whole period
  have c0 : ∀ x, chain μ ν w ((m + 1) + ((m + 1) + ((m + 1) + m))) (fun V A => F V A * F (sshift V (2 * (m + 1))) (sshift A (2 * (m + 1))) * kern ν w (V ((m + 1) + ((m + 1) + ((m + 1) + m)))) x) x =
      conv μ (block μ ν w m F) (conv μ (iter μ (kern ν w) m) (conv μ (block μ ν w m F) (iter μ (kern ν w) m))) x x := fun x => by
    have s := chain_split (μ := μ) (ν := ν) (w := w) (m + 1) ((m + 1) + ((m + 1) + m)) (G1 := F)
      (fun V A => F (sshift V (m + 1)) (sshift A (m + 1)) * kern ν w (V ((m + 1) + ((m + 1) + m))) x) x hl1
    have e : (fun (V : ℕ → X) (A : ℕ → Y) => F V A * F (sshift V (2 * (m + 1))) (sshift A (2 * (m + 1))) * kern ν w (V ((m + 1) + ((m + 1) + ((m + 1) + m)))) x) =
        fun V A => F V A * (fun (V : ℕ → X) (A : ℕ → Y) => F (sshift V (m + 1)) (sshift A (m + 1)) * kern ν w (V ((m + 1) + ((m + 1) + m))) x) (sshift V (m + 1)) (sshift A (m + 1)) := by
      funext V A
      simp only [sshift_sshift, ← two_mul]
      simp only [sshift, Nat.add_comm ((m + 1) + ((m + 1) + m)) (m + 1), mul_assoc]
    rw [e, s]
    simp only [c1]
    have b := bR.conv (μ := μ) bA
    obtain ⟨B, hB⟩ := b.bdd
    exact block_apply hS hF hl (b.col x) (fun y => hB y x) x
  unfold Zh
  simp only [c0]
  rw [pr_iter bA (bdd_transp bA)]
  simp only [conv_assoc bD bR bA]
  rfl

end Paths

/-! ## The flip -/

section Flip

variable {X Y : Type} [MeasurableSpace X] [MeasurableSpace Y] [Nonempty Y] {μ : Measure X} {ν : Measure Y} {w : X → Y → X → ℝ} {σ : X → X}

/-- The integral over paths which start at `σ x`. -/
theorem chain_flip (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x) (hw : ∀ x a y, w (σ x) a (σ y) = w x a y) :
    ∀ (m : ℕ) (G : (ℕ → X) → (ℕ → Y) → ℝ) (x : X), chain μ ν w m G (σ x) = chain μ ν w m (fun V A => G (fun i => σ (V i)) A) x
  | 0, G, x => rfl
  | m + 1, G, x => by
    let e : X ≃ᵐ X := ⟨⟨σ, σ, hσσ, hσσ⟩, hσ.measurable, hσ.measurable⟩
    rw [chain_succ, chain_succ, ← MeasurePreserving.integral_comp' (f := e) hσ fun y => ∫ a, w (σ x) a y * chain μ ν w m (fun V A => G (scons (σ x) V) (scons a A)) y ∂ν]
    refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
    change ∫ a, w (σ x) a (σ y) * chain μ ν w m (fun V A => G (scons (σ x) V) (scons a A)) (σ y) ∂ν = _
    refine integral_congr_ae (Filter.Eventually.of_forall fun a => ?_)
    change w (σ x) a (σ y) * chain μ ν w m (fun V A => G (scons (σ x) V) (scons a A)) (σ y) = w x a y * chain μ ν w m (fun V A => G (fun i => σ (scons x V i)) (scons a A)) y
    rw [hw, chain_flip hσ hσσ hw m]
    congr 1
    refine chain_congr m fun V A _ => ?_
    congr 1
    funext i
    cases i <;> rfl

/-- An odd insertion gives an odd kernel. -/
theorem block_odd (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x) (hw : ∀ x a y, w (σ x) a (σ y) = w x a y) {m : ℕ} {F : (ℕ → X) → (ℕ → Y) → ℝ}
    (hodd : ∀ V A, F (fun i => σ (V i)) A = -F V A) (x y : X) : block μ ν w m F (σ x) (σ y) = -block μ ν w m F x y := by
  unfold block
  rw [chain_flip hσ hσσ hw, ← neg_one_mul, ← chain_const_mul]
  refine chain_congr m fun V A _ => ?_
  have k : kern ν w (σ (V m)) (σ y) = kern ν w (V m) y := by unfold kern; simp only [hw]
  rw [hodd, k]
  ring

end Flip

/-! ## On the lattice -/

section Lattice

open Haar3.VolumeInfini

/-- The centre on fields of `ℤ³`, for the period `s` of the axis 0: the sign of the links of the axis 0 with origin `x₀ = 0` modulo `s`. -/
def centreZ (s : ℕ) (U : ChampZ) : ChampZ := fun l => if l.2.val = 0 ∧ l.1.1 % (s : ℤ) = 0 then -U l else U l

theorem step_flip (β : ℝ) (s n : ℕ) (x : TX2 s n) (a : TY2 s n) (y : TX2 s n) : poidsPas2 β s n (Haar3.Aire.flip s n x) a (Haar3.Aire.flip s n y) = poidsPas2 β s n x a y := by
  change Real.sqrt (poidsK (pas2 s n) (fun _ => β) (Haar3.Aire.flip s n x)) * tempK (fun _ => β) (Haar3.Aire.flip s n x) a (Haar3.Aire.flip s n y) * Real.sqrt (poidsK (pas2 s n) (fun _ => β) (Haar3.Aire.flip s n y)) =
    Real.sqrt (poidsK (pas2 s n) (fun _ => β) x) * tempK (fun _ => β) x a y * Real.sqrt (poidsK (pas2 s n) (fun _ => β) y)
  rw [poidsK_flip, poidsK_flip, tempK_flip_flip]

theorem champ_flip {s n : ℕ} (hs : 0 < s) (hn : 0 < n) (V : ℕ → TX2 s n) (A : ℕ → TY2 s n) : champ2 s n hs hn (fun i => Haar3.Aire.flip s n (V i)) A = centreZ s (champ2 s n hs hn V A) := by
  funext l
  have hr : (reduit s hs l.1.1).val = 0 ↔ l.1.1 % (s : ℤ) = 0 := by
    have h0 : (0 : ℤ) < s := by exact_mod_cast hs
    have h1 := Int.emod_nonneg l.1.1 h0.ne'
    change (l.1.1 % (s : ℤ)).toNat = 0 ↔ _
    omega
  unfold centreZ champ2
  by_cases hi : l.2.val < 2
  · simp only [dite_eq_left hi]
    change (if l.2.val = 0 ∧ (reduit s hs l.1.1).val = 0 then _ else _) = _
    simp only [hr]
  · have h0 : ¬ (l.2.val = 0 ∧ l.1.1 % (s : ℤ) = 0) := fun h => hi (by omega)
    simp only [dite_eq_right hi, ite_eq_right h0]

/-- The kernel of `m + 1` steps with the function `f` of the field inserted. -/
def slabKernel (β : ℝ) {s n : ℕ} (hs : 0 < s) (hn : 0 < n) (m : ℕ) (f : ChampZ → ℝ) : (Lien2 s n → HH1) → (Lien2 s n → HH1) → ℝ :=
  block (mesTranche2 s n) (mesY2 s n) (poidsPas2 β s n) m fun V A => f (champ2 s n hs hn V A)

/-- An odd observable of a slab of `R ≤ m` layers gives an odd insertion in `m + 1` steps. -/
theorem slab_odd (β : ℝ) {s n : ℕ} (hs : 0 < s) (hn : 0 < n) (m : ℕ) {f : ChampZ → ℝ} (hf : Measurable f) (hf1 : ∀ U, |f U| ≤ 1) (fo : ∀ U, f (centreZ s U) = -f U) :
    OddInsertion β s n (m + 1) (slabKernel β hs hn m f) := by
  obtain ⟨Cw, hS⟩ := poidsPas_step2 β s n
  have hF : Ins (fun V A => f (champ2 s n hs hn V A)) 1 := champ2_ins hs hn hf hf1
  refine ⟨block_bdd hS hF, fun x y => ?_, fun x y => ?_⟩
  · have := block_dom (μ := mesTranche2 s n) (ν := mesY2 s n) (m := m) hS hF x y
    rwa [kern_poidsPas2] at this
  · refine block_odd (flip_preserve s n) (Haar3.Aire.flip_flip s n) (step_flip β s n) (fun V A => ?_) x y
    rw [champ_flip, fo]

/-- **The correlation of a slab observable at half a period**, on the torus `s × n × 4 (m + 1)`, is the trace with two insertions. -/
theorem slab_correlation (β : ℝ) {s n : ℕ} (hs : 0 < s) (hn : 0 < n) {m R : ℕ} (hR : R ≤ m) {f : ChampZ → ℝ} (hf : Measurable f) (hf1 : ∀ U, |f U| ≤ 1) (Df : DependTranche 2 R f) :
    esp3 β s n (4 * (m + 1)) (fun U => f U * f (decale (versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) U)) * Z8 β false false false s n (4 * (m + 1)) = twoInsertions β s n (m + 1) (slabKernel β hs hn m f) := by
  obtain ⟨Cw, hS⟩ := poidsPas_step2 β s n
  have hF : Ins (fun V A => f (champ2 s n hs hn V A)) 1 := champ2_ins hs hn hf hf1
  obtain ⟨L, hL⟩ : ∃ L, L = (m + 1) + ((m + 1) + ((m + 1) + m)) := ⟨_, rfl⟩
  have hL1 : 4 * (m + 1) = L + 1 := by omega
  have coordT : ∀ v : SiteZ, coord (v + versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) 2 = coord v 2 + ((2 * (m + 1) : ℕ) : ℤ) := fun v => by simp [coord, versAxe]
  have dm : Measurable (decale (G := HH1) (versAxe 2 ((2 * (m + 1) : ℕ) : ℤ))) := measurable_pi_iff.2 fun l => measurable_pi_apply _
  have D2 : DependTranche 2 (2 * (m + 1) + R) (fun U : ChampZ => f U * f (decale (versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) U)) := by
    intro U V h
    have a1 : f U = f V := Df U V fun l h0 h1 => h l h0 (by push_cast at h1 ⊢; omega)
    have a2 : f (decale (versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) U) = f (decale (versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) V) := Df _ _ fun l h0 h1 => by
      refine h (l.1 + versAxe 2 ((2 * (m + 1) : ℕ) : ℤ), l.2) ?_ ?_
      · change 0 ≤ coord (l.1 + versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) 2
        rw [coordT]; omega
      · change coord (l.1 + versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) 2 < _
        rw [coordT]; push_cast at h1 ⊢; omega
    simp only [a1, a2]
  have B : ∀ U : ChampZ, |f U * f (decale (versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) U)| ≤ 1 := fun U => by
    rw [abs_mul]; exact (mul_le_mul (hf1 _) (hf1 _) (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
  have e := esp3_bande β hs hn (L := L) (f := fun U : ChampZ => f U * f (decale (versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) U)) (by omega : 2 * (m + 1) + R ≤ L) (hf.mul (hf.comp dm)) B D2
  -- the second factor reads the shifted path
  have g : (fun (V : ℕ → TX2 s n) (A : ℕ → TY2 s n) => f (champ2 s n hs hn V A) * f (decale (versAxe 2 ((2 * (m + 1) : ℕ) : ℤ)) (champ2 s n hs hn V A))) =
      fun V A => (fun V A => f (champ2 s n hs hn V A)) V A * (fun V A => f (champ2 s n hs hn V A)) (sshift V (2 * (m + 1))) (sshift A (2 * (m + 1))) := by
    funext V A
    congr 1
    exact Df _ _ fun l h0 _ => champ2_decale hs hn (2 * (m + 1)) V A l h0
  have Z0 : 0 < Z3 β s n (L + 1) := by rw [← Z8_sans]; exact Z8_pos β _ _ _ _ _ _
  rw [hL1, Z8_sans, e]
  unfold espTore
  rw [← Z3_Zh2, div_mul_cancel₀ _ Z0.ne', g, hL, two_blocks hS hF ((champ2_local hs hn Df).mono hR)]
  unfold twoInsertions slabKernel
  rw [kern_poidsPas2]
  rfl

/-- **From the order parameters of thick slabs to the hypothesis of the criterion.** The boxes are `s × 4h × 8h` and `s × 8h × 8h`. `r₁` is the correlation of `f₁` at half a period along the side `4h`, on the
box written `s × 8h × 4h`; `r₂` that of `f₂` along the side `8h`, on the box `s × 4h × 8h`. The observables read at most `h - 1` and `2h - 1` layers. -/
theorem criterion_from_slabs (β : ℝ) {s : ℕ} (hs : 0 < s) {h : ℕ} (hh : 1 ≤ h) {R₁ R₂ : ℕ} (hR₁ : R₁ + 1 ≤ h) (hR₂ : R₂ + 1 ≤ 2 * h) {f₁ f₂ : ChampZ → ℝ} (m₁ : Measurable f₁) (m₂ : Measurable f₂)
    (b₁ : ∀ U, |f₁ U| ≤ 1) (b₂ : ∀ U, |f₂ U| ≤ 1) (d₁ : DependTranche 2 R₁ f₁) (d₂ : DependTranche 2 R₂ f₂) (o₁ : ∀ U, f₁ (centreZ s U) = -f₁ U) (o₂ : ∀ U, f₂ (centreZ s U) = -f₂ U)
    {r₁ r₂ ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ : ρ ≤ 5 / 4)
    (hr₁ : r₁ = esp3 β s (8 * h) (4 * h) (fun U => f₁ U * f₁ (decale (versAxe 2 ((2 * h : ℕ) : ℤ)) U)))
    (hr₂ : r₂ = esp3 β s (4 * h) (8 * h) (fun U => f₂ U * f₂ (decale (versAxe 2 ((4 * h : ℕ) : ℤ)) U)))
    (test : Z8 β false false false s (4 * h) (8 * h) ^ 2 * (1 + (Real.sqrt (1 - r₁ ^ 4) + Real.sqrt (1 - r₂ ^ 4) + min (Real.sqrt (1 - r₁ ^ 4)) (Real.sqrt (1 - r₂ ^ 4)))) ^ 2 ≤
      2 * ρ * Z8 β false false false s (8 * h) (8 * h)) :
    (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (4 * h) (2 * (4 * h)) s) ^ 2 ≤ 4 * ρ * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * (4 * h)) (2 * (4 * h)) s := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le' hh
  obtain ⟨m', hm'⟩ : ∃ m', 2 * (m + 1) = m' + 1 := ⟨2 * m + 1, by omega⟩
  have p₁ : 0 < 8 * (m + 1) := by omega
  have p₂ : 0 < 4 * (m + 1) := by omega
  have c₁ := slab_correlation β hs p₁ (by omega : R₁ ≤ m) m₁ b₁ d₁
  have c₂ := slab_correlation β hs p₂ (by omega : R₂ ≤ m') m₂ b₂ d₂
  have k₂ := slab_odd β hs p₂ m' m₂ b₂ o₂
  rw [← hm'] at c₂ k₂
  rw [show 4 * (2 * (m + 1)) = 8 * (m + 1) by ring, show 2 * (2 * (m + 1)) = 4 * (m + 1) by ring, ← hr₂] at c₂
  rw [← hr₁] at c₁
  exact criterion_from_thick_order β s hh (slab_odd β hs p₁ m m₁ b₁ o₁) k₂ hρ0 hρ c₁ c₂ test

end Lattice

end TwoPhase

#print axioms TwoPhase.criterion_from_slabs
