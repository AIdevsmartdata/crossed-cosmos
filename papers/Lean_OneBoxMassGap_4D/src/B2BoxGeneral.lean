/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2BoxPure
import VersSpectre
import AuxB2.Spectre

/- All Gauge objects of the public interface, with no hypothesis of simplicity,
   copy family, or twist. The auxiliary files YM.Copies.Spectre and
   YM.Copies.Tore import only Mathlib in addition to each other.
   Complete specialization of the real compact-kernel argument to the
   public Wilson step, using the original Slice and TimeKernel definitions. -/
noncomputable section
namespace YM.OSGap.WilsonAll
open MeasureTheory PlanLean2 ChaineHaar OneBox OneBox4 OneBoxTest4D
open OS Spec Extraction Word
set_option autoImplicit false
set_option maxHeartbeats 500000
set_option maxRecDepth 8192
variable (S : Gauge)

/- The per-face weight and measure comparison, following YM.Copies.Familles
   but with the public price for each group. -/
def wt (β : ℝ) (u : S.El) : ℝ := Real.exp (-β * S.price u)

lemma wt_poids (β : ℝ) : Poids (wt S β) where
  cont := by unfold wt; exact Real.continuous_exp.comp (continuous_const.mul S.continuous_price)
  pos _ := Real.exp_pos _
  centrale g h := by unfold wt; rw [S.price_conj]
  inv g := by unfold wt; rw [S.price_inv]

lemma haar_same : haarP S.El = S.probHaar := by
  unfold haarP Gauge.probHaar
  congr 1


section
/- The non-twisted partition function, extended by zero on zero sides. -/
open Classical in
def partition (β : ℝ) (L : Fin 4 → ℕ) : ℝ :=
  if h : ∀ i, 0 < L i then
    letI : ∀ i, NeZero (L i) := fun i => ⟨(h i).ne'⟩
    Zt (wt S β) (1 : S.El) (fun _ _ => false) L
  else 0

lemma partition_positive (β : ℝ) {L : Fin 4 → ℕ} (h : ∀ i, 0 < L i) :
    0 < partition S β L := by
  unfold partition; rw [dif_pos h]
  letI : ∀ i, NeZero (L i) := fun i => ⟨(h i).ne'⟩
  exact Zt_pos (wt_poids S β) _ _ _

lemma permute (β : ℝ) (σ : Equiv.Perm (Fin 4))
    (L : Fin 4 → ℕ) (hL : ∀ i, Even (L i) ∧ 0 < L i) :
    partition S β (L ∘ σ) = partition S β L := by
  unfold partition
  have hp : ∀ i, 0 < L i := fun i => (hL i).2
  have hp' : ∀ i, 0 < (L ∘ σ) i := fun i => hp (σ i)
  rw [dif_pos hp', dif_pos hp]
  letI : ∀ i, NeZero (L i) := fun i => ⟨(hp i).ne'⟩
  letI : ∀ i, NeZero ((L ∘ σ) i) := fun i => ⟨(hp' i).ne'⟩
  exact symetrie_des_axes S.El (wt S β) (1:S.El) (wt_poids S β)
    (by simp) (by simp) 4 σ (fun _ _ => false) (fun _ _ => rfl) L

abbrev layout (L : Fin 3 → ℕ) [∀ i, NeZero (L i)] : Measure (Lien L → S.El) :=
  Measure.pi fun _ => haarP S.El

abbrev kernel (β : ℝ) (L : Fin 3 → ℕ) [∀ i, NeZero (L i)] :=
  noyau (L:=L) (wt S β) (1:S.El) (fun _ _ => false)

theorem cyclic (β : ℝ) {L : Fin 3 → ℕ} [∀ i, NeZero (L i)] {a : ℕ} (ha : 0 < a) :
    partition S β (Fin.cons a L) = Noyau.cyc (layout S L) (kernel S β L) a := by
  haveI : NeZero a := ⟨ha.ne'⟩
  have hp : ∀ i, 0 < (Fin.cons a L : Fin 4 → ℕ) i := by
    intro i; cases i using Fin.cases with
    | zero => exact ha
    | succ i => exact Nat.pos_of_ne_zero (NeZero.ne (L i))
  haveI : ∀ i, NeZero ((Fin.cons a L : Fin 4 → ℕ) i) := fun i => ⟨(hp i).ne'⟩
  unfold partition; rw [dif_pos hp]
  have h1 := Zt_trace (L := L) (wt_poids S β) (ζ := (1:S.El)) (by simp) (by simp)
    (a := a) (κ := fun _ _ => false) (s := fun _ => false) (m := fun _ _ => false)
    (fun _ => rfl) (fun _ _ => rfl)
  have h2 : torsion (L := L) (1:S.El) (fun _ => false) = id :=
    funext fun X => torsion_nulle _ X
  rw [h2,traceTordue_id] at h1
  exact h1

theorem rectangles (β : ℝ) : Boxes (halve (partition S β)) where
  symm01 a b c d := halve_swap _ _ _ (permute S β (Equiv.swap 0 1)) (vec_swap01 _ _ _ _) (by tauto)
  symm12 a b c d := halve_swap _ _ _ (permute S β (Equiv.swap 1 2)) (vec_swap12 _ _ _ _) (by tauto)
  symm23 a b c d := halve_swap _ _ _ (permute S β (Equiv.swap 2 3)) (vec_swap23 _ _ _ _) (by tauto)
  power b c d := by
    by_cases h : b = 0 ∨ c = 0 ∨ d = 0
    · exact isPowerSum_zero.congr fun a _ => by unfold halve; rw [if_pos (Or.inr h)]
    let L : Fin 3 → ℕ := ![2*b,2*c,2*d]
    haveI : ∀ i, NeZero (L i) := by
      intro i; constructor; fin_cases i <;> simp [L] <;> omega
    have hc : Continuous (Function.uncurry (kernel S β L)) :=
      noyau_continu (wt_poids S β).cont _ _
    obtain ⟨B,hB,hb⟩ := OneBox.exists_bound hc
    obtain ⟨J, e, vals, -, ht⟩ := OneBox.exists_spectrum (μ:=layout S L) hc hB hb
      (noyau_sym (wt_poids S β) _ _)
    refine ⟨J, fun j => vals j ^ 2, fun j => sq_nonneg _, ?_, fun a ha => ?_⟩
    · simpa only [← pow_mul] using (ht 4 (by omega)).summable
    · change halve (partition S β) a b c d = _
      rw [halve_of_pos _ (by omega : 0 < a) (by omega : 0 < b) (by omega : 0 < c) (by omega : 0 < d)]
      change partition S β (Fin.cons (2*a) L) = _
      rw [cyclic S β (L:=L) (by omega : 0 < 2*a), ← (ht (2*a) (by omega)).tsum_eq]
      exact tsum_congr fun j => pow_mul _ _ _
#print axioms rectangles
end

section
abbrev sides3 (n : Lattice.Side) : Fin 3 → ℕ := fun _ => n.val

def axis : Fin 3 ≃ Slice.Flat timeAxis where
  toFun i := ⟨i.castSucc, Fin.castSucc_ne_last _⟩
  invFun j := ⟨j.val.val, by
    apply Nat.lt_of_le_of_ne (Nat.le_of_lt_succ (show j.val.val < 4 from j.val.isLt))
    exact fun h => j.2 (Fin.ext h)⟩
  left_inv _ := rfl
  right_inv _ := rfl

variable (n : Lattice.Side)
def rowEq : Site (sides3 n) ≃ Slice.Row timeAxis n :=
  Equiv.arrowCongr axis (.refl (Lattice.Per n))

def tileEq : Lien (sides3 n) ≃ Slice.Tile timeAxis n :=
  (rowEq n).prodCongr axis

lemma inc (y : Site (sides3 n)) (i : Fin 3) :
    rowEq n (y + Pi.single i 1) = Slice.forward timeAxis (rowEq n y) (axis i) := by
  ext j
  obtain ⟨k,rfl⟩ := axis.surjective j
  change y _ + (Pi.single i (1 : ZMod _) : Site (sides3 n)) (axis.symm (axis k)) =
    y _ + (Pi.single (axis i) 1 : Slice.Row timeAxis n) (axis k)
  rw [axis.symm_apply_apply]
  by_cases h : k = i
  · subst k; simp
  · rw [Pi.single_eq_of_ne h, Pi.single_eq_of_ne (axis.injective.ne h)]

abbrev leaf (x : Slice.Leaf S timeAxis n) (a : Lien (sides3 n)) := x (tileEq n a)
abbrev thread (u : Slice.Thread S timeAxis n) (y : Site (sides3 n)) := u (rowEq n y)

lemma cells (x : Slice.Leaf S timeAxis n) (y : Site (sides3 n)) (i j : Fin 3) (h : i < j) :
    plaq (leaf S n x) y i j =
      Slice.smallLoop timeAxis x (rowEq n y,⟨(axis i, axis j),h⟩) := by
  unfold plaq leaf
  change x (rowEq n y,axis i) * x (rowEq n (y+Pi.single i 1),axis j) *
    (x (rowEq n (y+Pi.single j 1),axis i))⁻¹ * (x (rowEq n y,axis j))⁻¹ = _
  rw [inc,inc]
  rfl


def faces : {z : Fin 3 × Fin 3 // z.1 < z.2} ≃ Slice.Pair timeAxis where
  toFun z := ⟨(axis z.val.1, axis z.val.2),z.2⟩
  invFun z := ⟨(axis.symm z.val.1, axis.symm z.val.2),z.2⟩
  left_inv _ := rfl
  right_inv _ := rfl

lemma spatial (β : ℝ) (x : Slice.Leaf S timeAxis n) :
    dens (wt S β) (1:S.El) (fun _ _ => false) (leaf S n x) =
    Real.exp (-β * Slice.potential timeAxis x) := by
  unfold dens Slice.potential
  rw [Finset.mul_sum, Real.exp_sum, Fintype.prod_prod_type]
  refine Fintype.prod_equiv (rowEq n) _ _ fun y => ?_
  simp only [Bool.false_eq_true, false_and, if_false, one_mul]
  let f (z : Fin 3 × Fin 3) := wt S β (plaq (leaf S n x) y z.1 z.2)
  have he : (∏ i : Fin 3, ∏ j : Fin 3, if i < j then f (i,j) else 1) =
      ∏ z : {z : Fin 3 × Fin 3 // z.1 < z.2}, f z.val := by
    have h := Fintype.prod_dite (p:=fun z : Fin 3 × Fin 3 => z.1 < z.2)
      (fun z _ => f z) (fun _ _ => (1:ℝ))
    simpa only [Fintype.prod_prod_type, dite_eq_ite, Finset.prod_const_one, mul_one] using h
  refine he.trans (Fintype.prod_equiv faces _ _ ?_)
  intro z
  unfold f wt
  rw [cells S n x y z.val.1 z.val.2 z.2]
  rfl

lemma temporal (β : ℝ) (x y : Slice.Leaf S timeAxis n) (u : Slice.Thread S timeAxis n) :
    entre (wt S β) (leaf S n x) (thread S n u) (leaf S n y) =
      Real.exp (-β * Slice.transition timeAxis x y u) := by
  unfold entre Slice.transition
  rw [Finset.mul_sum, Real.exp_sum, Fintype.prod_prod_type]
  refine Fintype.prod_equiv (rowEq n) _ _ fun z => ?_
  refine Fintype.prod_equiv axis _ _ fun i => ?_
  unfold wt
  rw [← S.price_inv]
  change Real.exp (-β * S.price (u (rowEq n z) * y (rowEq n z,axis i) *
    (u (rowEq n (z+Pi.single i 1)))⁻¹ * (x (rowEq n z,axis i))⁻¹)⁻¹) = _
  rw [inc]
  simp only [Slice.connect, mul_inv_rev, inv_inv, mul_assoc]

lemma halfExp (r : ℝ) : Real.sqrt (Real.exp r) = Real.exp (r/2) := by
  have h : Real.exp r = (Real.exp (r/2))^2 := by rw [sq,←Real.exp_add]; ring_nf
  rw [h, Real.sqrt_sq (Real.exp_pos _).le]

lemma step (β : ℝ) (x y : Slice.Leaf S timeAxis n) (u : Slice.Thread S timeAxis n) :
    pas (wt S β) (1:S.El) (fun _ _ => false) (leaf S n x) (thread S n u) (leaf S n y) =
    Slice.weight timeAxis β x y u := by
  rw [pas,spatial S,spatial S,temporal S,halfExp,halfExp,Slice.weight,Slice.evenPart,Slice.evenPart]
  ring

def leafEq : Slice.Leaf S timeAxis n ≃ᵐ (Lien (sides3 n) → S.El) :=
  (MeasurableEquiv.piCongrLeft (fun _ : Slice.Tile timeAxis n => S.El) (tileEq n)).symm

def threadEq : Slice.Thread S timeAxis n ≃ᵐ (Site (sides3 n) → S.El) :=
  (MeasurableEquiv.piCongrLeft (fun _ : Slice.Row timeAxis n => S.El) (rowEq n)).symm

lemma leaf_eq (x : Slice.Leaf S timeAxis n) : leafEq S n x = leaf S n x := rfl
lemma thread_eq (u : Slice.Thread S timeAxis n) : threadEq S n u = thread S n u := rfl

lemma leaf_preserves : MeasurePreserving (leafEq S n)
    (Slice.trans n S timeAxis) (layout S (sides3 n)) := by
  unfold layout; rw [haar_same S]
  exact MeasurePreserving.symm _ (measurePreserving_piCongrLeft
    (fun _ : Slice.Tile timeAxis n => S.probHaar) (tileEq n))

lemma thread_preserves : MeasurePreserving (threadEq S n)
    (Slice.threads n S timeAxis) (Measure.pi fun _ => haarP S.El) := by
  rw [haar_same S]
  exact MeasurePreserving.symm _ (measurePreserving_piCongrLeft
    (fun _ : Slice.Row timeAxis n => S.probHaar) (rowEq n))

lemma heat_eq (β : ℝ) (x y : Slice.Leaf S timeAxis n) :
    Slice.heat timeAxis β x y = ↑(kernel S β (sides3 n) (leafEq S n x) (leafEq S n y)) := by
  unfold kernel noyau
  rw [← (thread_preserves S n).integral_comp', ← integral_complex_ofReal,Slice.heat]
  refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
  exact congrArg Complex.ofReal (step S n β x y u).symm

#print axioms heat_eq
end

section
open TimeKernel

section Slab
variable {G : Gauge} {n : Lattice.Side} {m : ℕ}

lemma integrate_rails {X U : Type} [MeasurableSpace U] (μ : Measure U)
    [IsProbabilityMeasure μ] (w : X → X → U → ℂ) (v : Fin (m+2) → X) :
    (∫ u : Fin (m+1) → U, ∏ i : Fin (m+1), w (v i.castSucc) (v i.succ) (u i)
      ∂Measure.pi (fun _ => μ)) =
      TimeKernel.segment (fun _ : Fin (m+1) => fun x y => ∫ t, w x y t ∂μ) v := by
  exact integral_fintype_prod_eq_prod (μ := fun _ : Fin (m+1) => μ)
    (fun i u => w (v i.castSucc) (v i.succ) u)

lemma testB_one (β : ℝ) (x y : Slice.Leaf G timeAxis n) :
    Slice.testB β (fun _ : Slice.Sequence m G timeAxis n => (1:ℂ)) x y =
      ∫ v : Fin m → Slice.Leaf G timeAxis n,
        TimeKernel.segment (fun _ : Fin (m+1) => Slice.heat timeAxis β) (packet v x y)
        ∂Measure.pi (fun _ => Slice.trans n G timeAxis) := by
  let B : Slice.FieldTest m G timeAxis n := fun _ => 1
  unfold Slice.testB
  rw [Slice.middle, integral_prod _ (Slice.integ_segment β B continuous_const x y)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun v => ?_)
  have e := integrate_rails (m:=m) (Slice.threads n G timeAxis)
    (fun a b u => (Slice.weight timeAxis β a b u : ℂ)) (packet v x y)
  simp only [Slice.evaluated,Slice.seed,Slice.weightFrame,one_mul,B]
  exact e

lemma peel {X : Type} [MeasurableSpace X] [TopologicalSpace X] [CompactSpace X]
    [BorelSpace X] [SecondCountableTopology X]
    (μ : Measure X) [IsProbabilityMeasure μ] (f : (Fin (m+1) → X) → ℂ) (hf : Continuous f) :
    (∫ v, f v ∂Measure.pi (fun _ => μ)) =
      ∫ x, ∫ w : Fin m → X, f (Fin.cons x w) ∂Measure.pi (fun _ => μ) ∂μ := by
  let g : X × (Fin m → X) → ℂ := fun p => f (Fin.cons p.1 p.2)
  have hc : Continuous g := by
    refine hf.comp ?_
    apply continuous_pi
    intro i
    refine Fin.cases ?_ (fun j => ?_) i <;> simp <;> fun_prop
  have hp := measurePreserving_piFinSuccAbove
    (fun _ : Fin (m + 1) => μ) (0 : Fin (m + 1))
  have hi : Integrable g (μ.prod (Measure.pi fun _ => μ)) :=
    hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  refine Eq.trans ?_ (integral_prod g hi)
  rw [← hp.integral_comp' g]
  refine integral_congr_ae (Filter.Eventually.of_forall fun v => ?_)
  change f v = f (Fin.cons (v 0) (fun i => v ((0 : Fin (m + 1)).succAbove i)))
  apply congrArg f
  funext i
  refine Fin.cases ?_ (fun t => ?_) i <;> simp

lemma diagonal (G : Gauge) (β : ℝ) (n : Lattice.Side) (m : ℕ) :
    rectangle G β n m = (∫ v : Fin (m+1) → Slice.Leaf G timeAxis n,
      cycle (fun _ => Slice.heat timeAxis β) v
      ∂Measure.pi (fun _ => Slice.trans n G timeAxis)).re := by
  unfold rectangle
  rw [peel _ _ (cont_cycle _ (fun _ => Slice.heat_cont _ _))]
  simp_rw [testB_one,starts]

def realK (G : Gauge) (β : ℝ) (n : Lattice.Side) (x y : Slice.Leaf G timeAxis n) :=
  (Slice.heat timeAxis β x y).re

lemma realK_coe (β : ℝ) (x y : Slice.Leaf G timeAxis n) :
    (realK G β n x y : ℂ) = Slice.heat timeAxis β x y := by
  unfold realK Slice.heat
  rw [integral_complex_ofReal, Complex.ofReal_re]

lemma diagonal_real (G : Gauge) (β : ℝ) (n : Lattice.Side) (m : ℕ) :
    rectangle G β n m = Noyau.cyc (Slice.trans n G timeAxis) (realK G β n) (m+1) := by
  rw [diagonal]
  unfold Noyau.cyc cycle
  simp_rw [←realK_coe,←Complex.ofReal_prod,integral_complex_ofReal,Complex.ofReal_re]

end Slab
#print axioms diagonal_real
end

section
variable (β : ℝ) (n : Lattice.Side)

lemma transfer_eq (x y : Slice.Leaf S timeAxis n) :
    realK S β n x y = kernel S β (sides3 n) (leafEq S n x) (leafEq S n y) := by
  rw [realK,heat_eq S,Complex.ofReal_re]

lemma transfer_symm (x y : Slice.Leaf S timeAxis n) :
    realK S β n x y = realK S β n y x := by
  rw [transfer_eq S,transfer_eq S]
  exact noyau_sym (wt_poids S β) _ _ _ _

lemma transfer_cont :
    Continuous (Function.uncurry (realK S β n)) :=
  Complex.continuous_re.comp (Slice.heat_cont timeAxis β)

theorem cycle_eq (m : ℕ) :
    Noyau.cyc (Slice.trans n S timeAxis) (realK S β n) m =
      Noyau.cyc (layout S (sides3 n)) (kernel S β (sides3 n)) m := by
  let e : (Fin m → Slice.Leaf S timeAxis n) ≃ᵐ (Fin m → Lien (sides3 n) → S.El) :=
    MeasurableEquiv.piCongrRight (fun _ => leafEq S n)
  have he : MeasurePreserving e
      (Measure.pi (fun _ => Slice.trans n S timeAxis))
      (Measure.pi (fun _ => layout S (sides3 n))) :=
    measurePreserving_pi _ _ fun _ => leaf_preserves S n
  unfold Noyau.cyc
  rw [← he.integral_comp']
  refine integral_congr_ae (Filter.Eventually.of_forall fun v => ?_)
  refine Finset.prod_congr rfl fun i _ => ?_
  exact transfer_eq S β n _ _

theorem rectangle_eq (m : ℕ) :
    rectangle S β n m = partition S β ![m+1, n.val, n.val, n.val] := by
  rw [diagonal_real,cycle_eq S]
  have he : (![m+1,n.val,n.val,n.val] : Fin 4 → ℕ) = Fin.cons (m+1) (sides3 n) := by
    funext i; fin_cases i <;> rfl
  rw [he,cyclic S β (Nat.succ_pos m)]

lemma rectangle_pos (m : ℕ) : 0 < rectangle S β n m := by
  rw [rectangle_eq S]
  apply partition_positive S
  intro i
  fin_cases i <;> simp

/-- No limit, no continuum assumption. The very same unit slab appears on both sides. -/
theorem one_test (C : Family S) {b j p : ℕ} (H : Box C b j p) :
    ∃ r : ℕ, 0 < r ∧ 4 ∣ r ∧ r ≤ 2*b*(C.S.denominator j).val ∧
      OneInequality (partition S (C.beta j p)) r 1.01402 := by
  obtain ⟨t,ht,hbox⟩ := H
  refine ⟨4*(t+1),by omega,dvd_mul_right _ _,ht,?_,?_⟩
  · apply partition_positive S
    intro i; fin_cases i <;> simp
  · dsimp only at hbox
    rw [rectangle_eq S,rectangle_eq S] at hbox
    rw [show 3*(4*(t+1))/2 = 6*t+5+1 by omega,show 2*(4*(t+1)) = 8*(t+1) by omega]
    rw [show 8*t+7+1 = 8*(t+1) by omega] at hbox
    exact hbox

#print axioms one_test
end

section
open MassGap.SlabKernelOperator
abbrev measure (n : Lattice.Side) := Slice.trans n S timeAxis
abbrev RSpace (n : Lattice.Side) := Lp ℝ 2 (measure S n)

variable (C : Family S) (b j p : ℕ)
/-- The same real L² operator whose powers are traced in the unit test.
No assumption of a positive sign for the leading eigenvalue is needed. -/
structure Data where
  B : ℝ
  B0 : 0 ≤ B
  bound : ∀ x y, |realK S (C.beta j p) (C.side j p) x y| ≤ B
  J : Type
  basis : HilbertBasis J ℝ (RSpace S (C.side j p))
  val : J → ℝ
  eigen : ∀ i, kernelCLM (realK S (C.beta j p) (C.side j p)) B
      (transfer_cont S _ _).measurable B0 bound (measure S _) (measure S _) (basis i) =
    val i • basis i
  traces : ∀ a : ℕ, 2 ≤ a → HasSum (fun i => val i ^ a)
    (rectangle S (C.beta j p) (C.side j p) (a-1))
  head : J
  nz : val head ≠ 0
  gap : ∀ i, i ≠ head → |val i| ≤ |val head| *
    Real.exp (-(mass b / (C.S.denominator j).val))
  lower : 1 ≤ rectangle S (C.beta j p) (C.side j p) ((C.side j p).val-1) /
      val head ^ (C.side j p).val
  upper : rectangle S (C.beta j p) (C.side j p) ((C.side j p).val-1) /
      val head ^ (C.side j p).val ≤ 1 + defect C (mass b) p

lemma exponent {r : ℕ} (hr : 0 < r) (h : r ≤ 2*b*(C.S.denominator j).val) :
    mass b / (C.S.denominator j).val ≤ 1/(5*(r:ℝ)) ∧
    mass b * (C.S.period p).val ≤ ((C.side j p).val:ℝ)/(5*r) := by
  have he : (C.side j p).val = (C.S.period p).val * (C.S.denominator j).val := rfl
  have hs : (r:ℝ) ≤ 2*(b:ℝ)*(C.S.denominator j).val := by exact_mod_cast h
  have hr' : 0 < (r:ℝ) := by exact_mod_cast hr
  have hbase : mass b / (C.S.denominator j).val ≤ 1 / (5*(r:ℝ)) := by
    rw [show mass b / (C.S.denominator j).val = 1/(10*(b:ℝ)*(C.S.denominator j).val) by unfold mass; ring]
    exact one_div_le_one_div_of_le (by positivity) (by linarith)
  refine ⟨hbase,?_⟩
  have hD : 0 < ((C.S.denominator j).val : ℝ) :=
    by exact_mod_cast (C.S.denominator j).property
  have hp := mul_le_mul_of_nonneg_right ((div_le_iff₀ hD).mp hbase)
    (Nat.cast_nonneg (C.S.period p).val)
  rw [he,Nat.cast_mul]
  refine hp.trans_eq ?_
  ring


theorem spectral_data (H : Box C b j p) (hp : 32*b ≤ (C.S.period p).val) :
    Nonempty (Data S C b j p) := by
  let n := C.side j p
  let β := C.beta j p
  have he : n.val = (C.S.period p).val * (C.S.denominator j).val := rfl
  have e : Even n.val := by
    have h := C.S.period_four p
    have he' : Even (C.S.period p).val := even_iff_two_dvd.mpr (by omega)
    rw [he]; exact he'.mul_right _
  obtain ⟨r,hr,h4,hsize,h1⟩ := one_test S C H
  have hM : 16*r ≤ n.val := by
    rw [he]
    calc
      _ ≤ 16*(2*b*(C.S.denominator j).val) := Nat.mul_le_mul_left _ hsize
      _ = 32*b*(C.S.denominator j).val := by ring
      _ ≤ _ := Nat.mul_le_mul_right _ hp
  have hc := transfer_cont S β n
  obtain ⟨B,hB,hb⟩ := OneBox.exists_bound hc
  obtain ⟨J, E, vals, hev, ht⟩ := OneBox.exists_spectrum
    (μ:=measure S n) hc hB hb (transfer_symm S β n)
  have ht' (a : ℕ) (ha : 2 ≤ a) : HasSum (fun i => vals i ^ a)
      (rectangle S β n (a-1)) := by
    rw [diagonal_real,Nat.sub_add_cancel (by omega)]
    exact ht a ha
  have ht'' (k : ℕ) (hk : 0 < k) : HasSum (fun i => vals i ^ (2*k))
      (partition S β ![2*k,n.val,n.val,n.val]) := by
    have h := ht' (2*k) (by omega)
    rwa [rectangle_eq S,Nat.sub_add_cancel (by omega)] at h
  obtain ⟨i,hi,hg,hu⟩ := traceCube_even (rectangles S β) hr h4 h1 e hM ht''
  obtain ⟨h0,h1'⟩ := exponent S C b j p hr hsize
  refine ⟨⟨B,hB,hb,J,E,vals,hev,ht',i,hi,fun k hk => ?_,?_,?_⟩⟩
  · exact (hg k hk).trans (mul_le_mul_of_nonneg_left
      (Real.exp_le_exp.mpr (neg_le_neg h0)) (abs_nonneg _))
  · have hq : 0 < vals i ^ n.val :=
      lt_of_le_of_ne (e.pow_nonneg _) (pow_ne_zero _ hi).symm
    rw [le_div_iff₀ hq,one_mul]
    exact le_hasSum (ht' _ (by omega : 2 ≤ n.val)) i (fun k _ => e.pow_nonneg _)
  · change rectangle S β n (n.val-1) / vals i ^ n.val ≤ _
    rw [rectangle_eq S,Nat.sub_add_cancel (by omega)]
    exact hu.trans (add_le_add_right
      (mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (neg_le_neg h1')) (by norm_num)) _)

/-- The period cutoff is independent of the mesh. -/
theorem eventual (C : Family S) (b : ℕ) :
    ∀ᶠ p in Filter.atTop, ∀ j, Box C b j p → Nonempty (Data S C b j p) := by
  filter_upwards [C.S.period_strict.tendsto_atTop.eventually (Filter.eventually_ge_atTop (32*b))]
    with p hp j h
  exact spectral_data S C b j p h hp

#print axioms spectral_data
#print axioms eventual
end

section
open TimeKernel

lemma closed_eq {X : Type} [MeasurableSpace X] (μ : Measure X) (T : TimeKernel.K X) (a : ℕ) :
    closed μ (List.replicate a T) =
      ∫ v : Fin a → X, cycle (fun _ => T) v ∂Measure.pi (fun _ => μ) := by
  let F (d : ℕ) := ∫ v : Fin d → X, cycle (fun _ => T) v ∂Measure.pi (fun _ => μ)
  have he : (List.replicate a T).get = (fun _ => T) := by
    funext i; simp
  rw [closed,he]
  exact congrArg F List.length_replicate

lemma closed_re (G : Gauge) (β : ℝ) (n : Lattice.Side) {a : ℕ} (ha : 0 < a) :
    (closed (Slice.trans n G timeAxis)
      (List.replicate a (Slice.heat timeAxis β))).re = rectangle G β n (a-1) := by
  obtain ⟨d,rfl⟩ := Nat.exists_eq_succ_of_ne_zero ha.ne'
  rw [closed_eq,show d.succ-1=d by omega,diagonal]

lemma closed_pos (β : ℝ) (n : Lattice.Side) {a : ℕ} (ha : 0 < a) :
    0 < (TimeKernel.closed (Slice.trans n S timeAxis)
      (List.replicate a (Slice.heat timeAxis β))).re := by
  rw [closed_re S β n ha]
  exact rectangle_pos S β n _

lemma square_ratio (C : Family S) {b j p : ℕ} (D : Data S C b j p) :
    rectangle S (C.beta j p) (C.side j p) ((C.side j p).val-1) ^ 2 ≤
      (1+defect C (mass b) p)^2 *
        rectangle S (C.beta j p) (C.side j p) (2*(C.side j p).val-1) := by
  let n := C.side j p
  have he : n.val = (C.S.period p).val * (C.S.denominator j).val := rfl
  have e : Even n.val := by
    have h := C.S.period_four p
    have he' : Even (C.S.period p).val := even_iff_two_dvd.mpr (by omega)
    rw [he]; exact he'.mul_right _


  have he' : 0 < D.val D.head ^ n.val :=
    lt_of_le_of_ne (e.pow_nonneg _) (pow_ne_zero _ D.nz).symm
  have ht := (div_le_iff₀ he').mp D.upper
  have hpos := n.property
  have hl := le_hasSum (D.traces (2*n.val) (Nat.le_mul_of_pos_right 2 hpos)) D.head
    (fun k _ => (even_two_mul n.val).pow_nonneg _)
  have hc := pow_le_pow_left₀ (rectangle_pos S _ _ _).le ht 2
  rw [mul_pow,←pow_mul,mul_comm n.val] at hc
  exact hc.trans (mul_le_mul_of_nonneg_left hl (sq_nonneg _))

/-- The purity estimate on the public sequence, from a successful smaller test. -/
theorem closed_ratio (C : Family S) {b j p : ℕ} (H : Box C b j p)
    (hp : 32*b ≤ (C.S.period p).val) :
    let n := C.side j p
    let μ := Slice.trans n S timeAxis
    let T := Slice.heat (n:=n) (G:=S) timeAxis (C.beta j p)
    (TimeKernel.closed μ (List.replicate n.val T)).re ^ 2 ≤
      (1+defect C (mass b) p)^2 * (TimeKernel.closed μ (List.replicate (2*n.val) T)).re := by
  have h₁ := closed_re S (C.beta j p) (C.side j p) (C.side j p).property
  have h₂ := closed_re S (C.beta j p) (C.side j p)
    (Nat.mul_pos (by decide : 0 < 2) (C.side j p).property)
  have he := square_ratio S C (spectral_data S C b j p H hp).some
  exact (congrArg (fun x : ℝ => x^2) h₁).trans_le
    (he.trans_eq (congrArg (fun x : ℝ => (1 + defect C (mass b) p)^2 * x) h₂.symm))

#print axioms closed_ratio
end

end YM.OSGap.WilsonAll
