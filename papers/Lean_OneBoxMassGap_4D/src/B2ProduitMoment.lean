/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Produit

/-! The centred product of two fields, read as a single reflected pair.
All coefficients are computed on the same lattice as the pair. -/
noncomputable section
namespace YM.OSGap
open Function Set Filter MeasureTheory Word OS Extraction WithLp Lattice Wilson Cells
open scoped NNReal Topology InnerProductSpace ContDiff
set_option autoImplicit false
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {G : Gauge} {L : Register G}

def unitProbe (L : Register G) : ProbeT L :=
  ⟨0, Fin.elim0, ⟨fun _ => 1,contDiff_const,by
    haveI : Subsingleton (Points 0) := ⟨fun x y => by ext1 i; exact Fin.elim0 i⟩
    exact Set.Finite.isCompact (Set.toFinite _),
    fun _ _ i => Fin.elim0 i⟩,fun _ _ i => Fin.elim0 i⟩

lemma stem_one (C : Family G) (j p : ℕ) (U : Config G (C.side j p)) :
    Banks.stem C (unitProbe C.book) j p U = 1 := by
  unfold Banks.stem Banks.base Banks.weightValue
  simp [unitProbe]
  rfl

namespace Spread
def atoms (Q V : ProbeT L) (h : Before Q V) : Fin 4 → ProbeT L :=
  ![unitProbe L,Q,V,productProbe Q V h]

def coeff (z : ℂ) : Fin 4 → ℂ := ![star z*z,-z,-star z,1]

theorem coeff_cont (i : Fin 4) : Continuous (fun z => coeff z i) := by
  fin_cases i <;> simp [coeff] <;> fun_prop


variable (C : Family G) (Q V : ProbeT C.book) (h : Before Q V) (j p : ℕ)

def centered (z : ℂ) (U : Config G (C.side j p)) :=
  (Banks.stem C Q j p U - star z) * (Banks.stem C V j p U - z)

lemma expand (z : ℂ) (U : Config G (C.side j p)) :
    centered C Q V j p z U =
      ∑ i : Fin 4, coeff z i * Banks.stem C (atoms Q V h i) j p U := by
  simp [centered,Fin.sum_univ_succ,coeff,atoms,stem_one,stem_product]
  ring

lemma form_sum (z : ℂ) :
    form (C.beta j p) (Banks.plane C j p timeAxis)
      (centered C Q V j p z) (centered C Q V j p z) =
    ∑ i : Fin 4, ∑ k : Fin 4, coeff z i * star (coeff z k) *
      form (C.beta j p) (Banks.plane C j p timeAxis)
        (Banks.stem C (atoms Q V h i) j p) (Banks.stem C (atoms Q V h k) j p) := by
  let T := Banks.plane C j p timeAxis
  let F (i : Fin 4) := Banks.stem C (atoms Q V h i) j p
  let μ := Wilson.law G (C.side j p) (C.beta j p)
  let W (i k : Fin 4) (U : Config G (C.side j p)) :=
    (coeff z i * star (coeff z k)) * (F i U * star (F k (T.pullC G U)))
  have hi (i k) : Integrable (W i k) μ := by
    refine continuous_integrable _ ?_
    have hf (r) : Continuous (F r) := stem_cont _ _ _ _
    exact continuous_const.mul ((hf i).mul (((hf k).comp (continuous_pull (Signed.mirror timeAxis) _)).star))


  unfold form Wilson.moment
  trans ∫ U, ∑ i : Fin 4, ∑ k : Fin 4, W i k U ∂μ
  · refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
    dsimp only
    rw [expand C Q V h,expand C Q V h,star_sum,Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [star_mul']
    unfold W F T
    ring
  · rw [integral_finsetSum _ (fun i _ => integrable_finsetSum _ (fun k _ => hi i k))]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [integral_finsetSum _ (fun k _ => hi i k)]
    refine Finset.sum_congr rfl fun k _ => ?_
    exact integral_const_mul _ _

abbrev Ix := Option (Fin 4 × Fin 4)

def read (r : Ix → ℂ) : ℝ :=
  (∑ i : Fin 4, ∑ k : Fin 4, coeff (r none) i * star (coeff (r none) k) *
    r (some (i,k))).re

lemma read_cont : Continuous read := by
  apply Complex.continuous_re.comp
  refine continuous_finsetSum _ (fun i _ => continuous_finsetSum _ (fun k _ => ?_))
  exact (((coeff_cont i).comp (continuous_apply none)).mul
    ((coeff_cont k).comp (continuous_apply none)).star).mul (continuous_apply _)

variable {C Q V h j p}
def inputs (Q V : ProbeT L) (h : Before Q V) (P : ProbeT L) : Ix → Sample L
  | none => oneProbe P
  | some (i,k) => twoProbes (atoms Q V h k) (atoms Q V h i)

def packet (Q V : ProbeT L) (h : Before Q V) (P : ProbeT L) : Moment L where
  size := Fintype.card Ix
  args := inputs Q V h P ∘ (Fintype.equivFin Ix).symm
  read := fun r => read (r ∘ Fintype.equivFin Ix)
  cont := read_cont.comp (continuous_pi fun _ => continuous_apply _)


lemma grid_packet (C : Family G) (Q V : ProbeT C.book) (h : Before Q V)
    (P : ProbeT C.book) (j p : ℕ) :
    Moment.grid C (packet Q V h P) j p =
      read (fun i => Sample.grid C (inputs Q V h P i) j p) := by
  unfold Moment.grid packet
  simp only [Function.comp_def,Equiv.symm_apply_apply]

end Spread

theorem four_product {C : Family G} (hm : C.Makes) (f : Extraction.Order)
    (Q V : ProbeT C.book) (h : Before Q V) (P : ProbeT C.book) :
    f.late fun j p =>
      let z := Wilson.moment (C.beta j p) (Banks.stem C P j p)
      let A := Spread.centered C Q V j p z
      Moment.grid C (Spread.packet Q V h P) j p =
        (Cells.form (C.beta j p) (Banks.plane C j p timeAxis) A A).re := by
  let R := Spread.atoms Q V h
  have hall (i : Fin 4 × Fin 4) := grid_pair hm f (R i.2) (R i.1)
  unfold Extraction.Order.late at *
  filter_upwards [eventually_all.mpr hall] with k hk
  filter_upwards [eventually_all.mpr hk] with l hl
  dsimp only
  rw [Spread.grid_packet,Spread.form_sum C Q V h]
  unfold Spread.read
  apply congrArg Complex.re
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun r _ => ?_
  simp only [Spread.inputs,grid_one]
  exact congrArg (fun z => _ * z) (hl (i,r))

#print axioms four_product
end YM.OSGap
