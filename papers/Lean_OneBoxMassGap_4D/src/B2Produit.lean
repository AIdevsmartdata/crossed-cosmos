/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Paquets

/-! Product of two time-separated smeared fields without reflection.
Following the public constructions YM.Euclid.Pairing and YM.Extraction.Pairs,
with neither conjugation nor a change of time orientation. -/
noncomputable section
namespace YM.OSGap
open Function Set Filter MeasureTheory Word OS Extraction WithLp Lattice Wilson
open scoped NNReal Topology InnerProductSpace ContDiff
set_option autoImplicit false
set_option maxHeartbeats 450000
set_option maxRecDepth 8192
variable {G : Gauge} {L : Register G}

/-- Strict ordering on the two compact supports prevents collisions. -/
def Before (Q V : ProbeT L) : Prop :=
  ∀ x ∈ tsupport Q.f, ∀ y ∈ tsupport V.f, ∀ i j, x i timeAxis < y j timeAxis

namespace Plain
variable {n m : ℕ}

def fstPart (x : Points (n+m)) := points fun i : Fin n => x (Fin.castAdd m i)
def sndPart (x : Points (n+m)) := points fun j : Fin m => x (Fin.natAdd n j)

def paste : WithLp 2 (Points n × Points m) ≃ₗᵢ[ℝ] Points (n+m) where
  toFun p := points (Fin.append p.fst.ofLp p.snd.ofLp)
  invFun p := toLp 2 (fstPart p,sndPart p)
  left_inv p := by
    apply ofLp_injective 2; apply Prod.ext
    · apply PiLp.ext; intro i; simp [fstPart]
    apply PiLp.ext; intro i; simp [sndPart]
  right_inv p := by
    apply PiLp.ext; intro i; refine Fin.addCases ?_ ?_ i
    · intro i; simp [fstPart]
    intro i; simp [sndPart]
  map_add' p q := by
    apply PiLp.ext; intro i; refine Fin.addCases (fun i => ?_) (fun i => ?_) i <;> simp
  map_smul' p q := by
    apply PiLp.ext; intro i; refine Fin.addCases (fun i => ?_) (fun i => ?_) i <;> simp
  norm_map' p := by
    rw [← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)]
    rw [PiLp.norm_sq_eq_of_L2, WithLp.prod_norm_sq_eq_of_L2, PiLp.norm_sq_eq_of_L2 _ p.fst, PiLp.norm_sq_eq_of_L2 _ p.snd, Fin.sum_univ_add]
    simp

def splitIso : Points (n+m) ≃L[ℝ] Points n × Points m :=
  ((paste).symm).toContinuousLinearEquiv.trans (WithLp.prodContinuousLinearEquiv 2 ℝ (Points n) (Points m))

def samples (Q V : ProbeT L) (x : Points (Q.n+V.n)) :=
    Q.f (fstPart x) * V.f (sndPart x)

lemma support (Q V : ProbeT L) : tsupport (samples Q V) ⊆
    splitIso ⁻¹' (tsupport Q.f ×ˢ tsupport V.f) := by
  apply closure_minimal _
    (((Q.f.hasCompactSupport.isClosed).prod V.f.hasCompactSupport.isClosed).preimage splitIso.continuous)
  intro x hx
  change Q.f (fstPart x) * V.f (sndPart x) ≠ 0 at hx
  exact ⟨subset_closure (left_ne_zero_of_mul hx), subset_closure (right_ne_zero_of_mul hx)⟩

lemma distinct (Q V : ProbeT L) (h : Before Q V) {x : Points (Q.n+V.n)}
    (hx : x ∈ tsupport (samples Q V)) : x ∈ conf _ := by
  have hQ : fstPart x ∈ tsupport Q.f := (support Q V hx).1
  have hV : sndPart x ∈ tsupport V.f := (support Q V hx).2
  have hsep (i j) : x (Fin.castAdd V.n i) timeAxis < x (Fin.natAdd Q.n j) timeAxis :=
    h _ hQ _ hV i j
  intro i j
  refine Fin.addCases ?_ ?_ i
  · intro l
    refine Fin.addCases ?_ ?_ j
    · intro k e
      exact congrArg (Fin.castAdd V.n) (Q.f.tsupport_subset hQ (show fstPart x l = fstPart x k from e))
    · intro k e
      exact False.elim ((hsep l k).ne (congrArg (fun z : E4 => z timeAxis) e))
  intro l
  refine Fin.addCases ?_ ?_ j
  · intro k e
    exact False.elim ((hsep k l).ne (congrArg (fun z : E4 => z timeAxis) e.symm))
  · intro k e
    exact congrArg (Fin.natAdd Q.n) (V.f.tsupport_subset hV (show sndPart x l = sndPart x k from e))


def coupled (Q V : ProbeT L) (h : Before Q V) : Test (Q.n+V.n) :=
  ⟨samples Q V,
    (Q.f.contDiff.comp (contDiff_fst.comp (splitIso (n:=Q.n) (m:=V.n)).contDiff)).mul
      (V.f.contDiff.comp (contDiff_snd.comp (splitIso (n:=Q.n) (m:=V.n)).contDiff)),
    ((splitIso (n:=Q.n) (m:=V.n)).toHomeomorph.isCompact_preimage.2
      (Q.f.hasCompactSupport.prod V.f.hasCompactSupport)).of_isClosed_subset
        (isClosed_tsupport _) (support Q V),
    fun _ hx => distinct Q V h hx⟩

end Plain

def productProbe (Q V : ProbeT L) (h : Before Q V) : ProbeT L :=
  ⟨Q.n+V.n, Fin.append Q.v V.v, Plain.coupled Q V h, fun x hx i => by
    refine Fin.addCases ?_ ?_ i
    · intro k; exact Q.past _ (Plain.support Q V hx).1 k
    · intro k; exact V.past _ (Plain.support Q V hx).2 k⟩

lemma product_times (Q V : ProbeT L) (h : Before Q V) (P : ℝ → Prop)
    (hQ : ∀ x ∈ tsupport Q.f, ∀ i, P (x i timeAxis))
    (hV : ∀ y ∈ tsupport V.f, ∀ i, P (y i timeAxis)) :
    ∀ x ∈ tsupport (productProbe Q V h).f, ∀ i, P (x i timeAxis) := by
  intro x hx i
  change Fin (Q.n+V.n) at i
  refine Fin.addCases ?_ ?_ i
  · intro k; exact hQ _ (Plain.support Q V hx).1 k
  · intro k; exact hV _ (Plain.support Q V hx).2 k

namespace Plain
def assignments {n m : ℕ} (X : Type) :
    (Fin n → X) × (Fin m → X) ≃ (Fin (n+m) → X) where
  toFun p := Fin.append p.1 p.2
  invFun v := (v ∘ Fin.castAdd m,v ∘ Fin.natAdd n)
  left_inv p := by apply Prod.ext <;> funext i <;> simp
  right_inv v := by
    funext i; refine Fin.addCases (fun j => ?_) (fun j => ?_) i <;> simp


variable (C : Family G) (Q V : ProbeT C.book) (h : Before Q V) (j p : ℕ)

lemma weights (x : Fin Q.n → Site (C.side j p)) (y : Fin V.n → Site (C.side j p)) :
    Banks.weightValue C (productProbe Q V h) j p (Fin.append x y) =
      Banks.weightValue C Q j p x * Banks.weightValue C V j p y := by
  let z := Order.cells C j p (Fin.append x y)
  have ex : fstPart z = Order.cells C j p x := by
    ext1 i; simp [fstPart,Order.cells,z]
  have ey : sndPart z = Order.cells C j p y := by
    ext1 i; simp [sndPart,Order.cells,z]
  change Q.f (fstPart z) * V.f (sndPart z) = _
  rw [ex,ey]; rfl

lemma pointwise (x : Fin Q.n → Site (C.side j p)) (y : Fin V.n → Site (C.side j p))
    (U : Config G (C.side j p)) :
    Banks.base C (productProbe Q V h) j p (Fin.append x y) U =
      Banks.base C Q j p x U * Banks.base C V j p y U := by
  unfold Banks.base
  rw [weights]
  have hp : (∏ i : Fin (Q.n+V.n), C.seen (Fin.append Q.v V.v i) (Fin.append x y i) U) =
      (∏ i, C.seen (Q.v i) (x i) U) * ∏ i, C.seen (V.v i) (y i) U := by
    rw [Fin.prod_univ_add]; simp only [Fin.append_left,Fin.append_right]
  change ((↑(C.S.a j):ℂ) ^ (4*(Q.n+V.n)) *
      (Banks.weightValue C Q j p x * Banks.weightValue C V j p y)) *
        (∏ i : Fin (Q.n+V.n), C.seen (Fin.append Q.v V.v i) (Fin.append x y i) U) = _
  rw [hp,Nat.mul_add,pow_add]
  ring

end Plain

lemma stem_product (C : Family G) (Q V : ProbeT C.book) (h : Before Q V) (j p : ℕ)
    (U : Config G (C.side j p)) :
    Banks.stem C (productProbe Q V h) j p U =
      Banks.stem C Q j p U * Banks.stem C V j p U := by
  unfold Banks.stem
  let e := Plain.assignments (n:=Q.n) (m:=V.n) (Site (C.side j p))
  change (∑ z : Fin (Q.n+V.n) → Site (C.side j p), Banks.base C (productProbe Q V h) j p z U) = _
  rw [← Equiv.sum_comp e,Fintype.sum_prod_type,Finset.sum_mul]
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun y _ => Plain.pointwise C Q V h j p x y U


lemma stem_cont (C : Family G) (Q : ProbeT C.book) (j p : ℕ) :
    Continuous (Banks.stem C Q j p) :=
  continuous_finsetSum _ (fun r _ => Banks.elementary C Q r)

#print axioms stem_product
#print axioms product_times
#print axioms stem_cont
end YM.OSGap
