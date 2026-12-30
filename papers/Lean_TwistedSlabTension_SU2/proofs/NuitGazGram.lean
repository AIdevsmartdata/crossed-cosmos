import YM.Copies.Familles
import YM.Analysis.Projected

/-!
The actual rectangular Wilson transfer is a positive definite kernel.
We use the Schur and averaging lemmas of YM.Analysis, just as in
YM.Slice.Positive. The wall is arbitrary. It enters only through the
two real half-densities. The same gauge variable acts on all links
meeting one vertex, so no independence of link averages is assumed.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open PlanLean2 MeasureTheory YM.Analysis
open scoped BigOperators Topology Matrix.Norms.Frobenius ComplexOrder ComplexConjugate
set_option maxRecDepth 2048
set_option maxHeartbeats 400000

namespace WilsonGram

lemma byEquality {X : Type} {K R : X → X → ℂ} (h : NNKernel K)
    (e : ∀ x y, R x y = K x y) : NNKernel R := by
  rw [show R = K from funext fun x => funext (e x)]
  exact h

/-- Real matrix overlap as a sum of squares in the ambient representation. -/
private lemma overlap (G : Gauge) :
    NNKernel (fun x y : G.El => ((G.mat x * star (G.mat y)).trace.re : ℂ)) := by
  let a (i j : Fin G.repDim) (x : G.El) := ((G.mat x i j).re : ℂ)
  let b (i j : Fin G.repDim) (x : G.El) := ((G.mat x i j).im : ℂ)
  let k (i j : Fin G.repDim) (x y : G.El) :=
    star (a i j x) * a i j y + star (b i j x) * b i j y
  have hk (i j) : NNKernel (k i j) :=
    (NNKernel.gram (a i j)).plus (NNKernel.gram (b i j))
  refine byEquality (NNKernel.adds (fun i x y => ∑ j, k i j x y) Finset.univ
    (fun i _ => NNKernel.adds (k i) Finset.univ (fun j _ => hk i j))) ?_
  intro x y
  simp [Matrix.trace, Matrix.mul_apply, Matrix.star_eq_conjTranspose, Complex.mul_re,k,a,b]

private lemma plaquette {β : ℝ} (hb : 0 ≤ β) :
    NNKernel (fun x y : S.El => (wt β (y*x⁻¹) : ℂ)) := by
  have hc : 0 ≤ ((β/2:ℝ):ℂ) := by exact_mod_cast (div_nonneg hb (by norm_num : (0:ℝ) ≤ 2))
  have he := ((overlap S).scaled hc).exp
  have hp := he.scaled (c := (Real.exp (-β):ℂ)) (by positivity)
  refine byEquality hp ?_
  intro x y
  rw [← (wt_poids β).inv (y*x⁻¹), mul_inv_rev, inv_inv]
  unfold wt
  rw [← priceZ_one, priceZ, S.mat_mul, S.mat_inv]
  rw [Int.cast_one]
  rw [show -β * (1 - 1 * (S.mat x * star (S.mat y)).trace.re / 2) =
    -β + β/2 * (S.mat x * star (S.mat y)).trace.re by ring, Real.exp_add]
  simp only [Complex.ofReal_mul, Complex.ofReal_exp]

private lemma product {I X : Type*} (s : Finset I) (f : I → X → X → ℂ)
    (h : ∀ i, NNKernel (f i)) : NNKernel (fun x y => ∏ i ∈ s, f i x y) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp only [Finset.prod_empty]; exact NNKernel.one
  | @insert i s hi ih => simp only [Finset.prod_insert hi]; exact (h i).times ih

variable {d : ℕ} {L : Fin d → ℕ} [∀ i, NeZero (L i)]

def temporal (β : ℝ) (X Y : Lien L → S.El) : ℝ :=
  ∏ y : Site L, ∏ i : Fin d, wt β (Y (y,i) * (X (y,i))⁻¹)

lemma temporal_pos {β : ℝ} (hb : 0 ≤ β) :
    NNKernel (fun X Y : Lien L → S.El => (temporal β X Y : ℂ)) := by
  simp only [temporal, Complex.ofReal_prod]
  refine product Finset.univ (fun (y : Site L) (X Y : Lien L → S.El) =>
    ∏ i : Fin d, (wt β (Y (y,i) * (X (y,i))⁻¹) : ℂ)) ?_
  intro y
  refine product Finset.univ (fun (i : Fin d) (X Y : Lien L → S.El) =>
    (wt β (Y (y,i) * (X (y,i))⁻¹) : ℂ)) ?_
  intro i
  exact (plaquette hb).titled (fun X : Lien L → S.El => X (y,i))

def move (X : Lien L → S.El) (u : Site L → S.El) : Lien L → S.El :=
  fun l => u l.1 * X l * (u (l.1 + Pi.single l.2 1))⁻¹

/-- Only the relative vertex gauge remains in a temporal plaquette. -/
lemma move_pair (β : ℝ) (X Y : Lien L → S.El) (u v : Site L → S.El) :
    temporal β (move X u) (move Y (u*v)) = entre (wt β) X v Y := by
  unfold temporal entre
  refine Finset.prod_congr rfl fun y _ => Finset.prod_congr rfl fun i _ => ?_
  rw [← (wt_poids β).centrale
    (v y * Y (y,i) * (v (y+Pi.single i 1))⁻¹ * (X (y,i))⁻¹) (u y)]
  congr 1
  simp only [move, Pi.mul_apply, mul_inv_rev, inv_inv]
  group

def law (L : Fin d → ℕ) [∀ i, NeZero (L i)] :=
  Measure.pi (fun _ : Site L => haarP S.El)

instance : IsProbabilityMeasure (law L) := by unfold law; infer_instance

lemma temporal_avg (β : ℝ) (X Y : Lien L → S.El) :
    (∫ u, ∫ v, (temporal β (move X u) (move Y v) : ℂ) ∂law L ∂law L) =
      ((∫ v, entre (wt β) X v Y ∂law L : ℝ) : ℂ) := by
  haveI : (haarP S.El).IsHaarMeasure := by unfold haarP; infer_instance
  haveI : (law L).IsHaarMeasure := by unfold law; constructor
  have he (u : Site L → S.El) :
      (∫ v, (temporal β (move X u) (move Y v) : ℂ) ∂law L) =
        ((∫ v, entre (wt β) X v Y ∂law L : ℝ) : ℂ) := by
    rw [← integral_mul_left_eq_self (μ := law L)
      (fun v => (temporal β (move X u) (move Y v) : ℂ)) u]
    simp only [move_pair, integral_complex_ofReal]
  simp_rw [he]
  simp

lemma temporal_integrated {β : ℝ} (hb : 0 ≤ β) :
    NNKernel (fun X Y : Lien L → S.El => ((∫ v, entre (wt β) X v Y ∂law L : ℝ) : ℂ)) := by
  simp_rw [← temporal_avg]
  haveI : @BorelSpace (Site L → S.El)
      (MetricSpace.toPseudoMetricSpace (α := Site L → S.El)).toUniformSpace.toTopologicalSpace
      (inferInstance : MeasurableSpace _) := (inferInstance : BorelSpace (Site L → S.El))
  haveI : @SecondCountableTopology (Site L → S.El)
      (MetricSpace.toPseudoMetricSpace (α := Site L → S.El)).toUniformSpace.toTopologicalSpace :=
    (inferInstance : SecondCountableTopology (Site L → S.El))
  haveI : @CompactSpace (Site L → S.El)
      (MetricSpace.toPseudoMetricSpace (α := Site L → S.El)).toUniformSpace.toTopologicalSpace :=
    (inferInstance : CompactSpace (Site L → S.El))
  refine NNKernel.accumulate (law L) (g := move) (temporal_pos hb) ?_
  intro X Y
  unfold temporal
  apply Complex.continuous_ofReal.comp
  refine continuous_finsetProd _ fun _ _ => continuous_finsetProd _ fun _ _ => ?_
  apply (wt_poids β).cont.comp
  unfold move
  fun_prop

end WilsonGram

open WilsonGram
variable {d : ℕ} {L : Fin d → ℕ} [∀ i, NeZero (L i)]

/-- Complex positive definiteness of the actual Wilson transfer. -/
theorem noyau_nnKernel {β : ℝ} (hb : 0 ≤ β) (wall : Fin d → Fin d → Bool) :
    NNKernel (fun X Y : Lien L → S.El => (noyau (wt β) negOne wall X Y : ℂ)) := by
  let a (X : Lien L → S.El) := (Real.sqrt (dens (wt β) negOne wall X) : ℂ)
  refine byEquality ((NNKernel.gram a).times (temporal_integrated hb)) ?_
  intro X Y
  unfold noyau pas
  rw [integral_const_mul]
  simp only [a, WilsonGram.law, Complex.star_def, Complex.conj_ofReal, Complex.ofReal_mul]

/-- Every sample, including repeated configurations, has a positive
semidefinite real Gram matrix. -/
theorem noyau_gram {β : ℝ} (hb : 0 ≤ β) (wall : Fin d → Fin d → Bool)
    (I : Type) [Fintype I] (x : I → Lien L → S.El) (c : I → ℝ) :
    0 ≤ ∑ i, ∑ j, c i * c j * noyau (wt β) negOne wall (x i) (x j) := by
  have hp := (noyau_nnKernel hb wall).positivity x (fun i => (c i : ℂ))
  simp only [Complex.star_def, Complex.conj_ofReal] at hp
  have hc : (0:ℂ) ≤ ((∑ i, ∑ j, c i * c j * noyau (wt β) negOne wall (x i) (x j) : ℝ) : ℂ) := by
    simpa only [Complex.ofReal_sum, Complex.ofReal_mul, mul_assoc, mul_comm, mul_left_comm] using hp
  exact_mod_cast hc

#check noyau_gram
#print axioms noyau_nnKernel
#print axioms noyau_gram
end YM.Copies
