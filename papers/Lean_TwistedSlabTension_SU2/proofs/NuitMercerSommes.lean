import YM.Copies.Familles

/-! Compactness and monotonicity suffice to exchange a possibly uncountable
positive continuous sum with Haar integration. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Mercer
open MeasureTheory Filter
open scoped Topology InnerProductSpace

theorem integrate {X I : Type} [MeasurableSpace X] [TopologicalSpace X] [CompactSpace X]
    [BorelSpace X] (μ : Measure X) [IsProbabilityMeasure μ] {a : I → X → ℝ} {d : X → ℝ}
    (hc : ∀ i, Continuous (a i)) (hd : Continuous d) (hp : ∀ i x, 0 ≤ a i x)
    (hs : ∀ x, HasSum (fun i => a i x) (d x)) :
    HasSum (fun i => ∫ x, a i x ∂μ) (∫ x, d x ∂μ) := by
  classical
  let f := fun (s : Finset I) (x : X) => ∑ i ∈ s, a i x
  have hf (s) : Continuous (f s) := continuous_finsetSum s (fun i _ => hc i)
  have lim (x) : Tendsto (fun s => f s x) atTop (𝓝 (d x)) := hs x
  have inc {s t : Finset I} (hst : s ⊆ t) (x : X) : f s x ≤ f t x :=
    Finset.sum_le_sum_of_subset_of_nonneg hst (fun i _ _ => hp i x)
  have le (s : Finset I) (x) : f s x ≤ d x := by
    exact ge_of_tendsto (lim x) (eventually_atTop.2 ⟨s,fun t ht => inc ht x⟩)
  change Tendsto (fun s : Finset I => ∑ i ∈ s, ∫ x, a i x ∂μ) atTop (𝓝 _)
  rw [Metric.tendsto_nhds]
  intro ε hε
  let U := fun s => {x | d x < f s x + ε/2}
  have op (s) : IsOpen (U s) := isOpen_lt hd ((hf s).add continuous_const)
  have cover : Set.univ ⊆ ⋃ s, U s := by
    intro x _
    obtain ⟨s,h⟩ := ((lim x).eventually (lt_mem_nhds (show d x - ε/2 < d x by linarith))).exists
    exact Set.mem_iUnion.mpr ⟨s, (sub_lt_iff_lt_add.mp h)⟩
  have incU {s t : Finset I} (h : s ⊆ t) : U s ⊆ U t := by
    intro x hx
    exact lt_of_lt_of_le hx (add_le_add_left (inc h x) _)
  obtain ⟨s,hs'⟩ := isCompact_univ.elim_directed_cover U op cover
    (fun s t => ⟨s ∪ t,incU Finset.subset_union_left,incU Finset.subset_union_right⟩)
  filter_upwards [eventually_ge_atTop s] with t ht
  have hi (i) : Integrable (a i) μ := (hc i).integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)
  have hfi : Integrable (f t) μ := (hf t).integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)
  have hdi : Integrable d μ := hd.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  rw [dist_comm, Real.dist_eq, ← integral_finsetSum t (fun i _ => hi i)]
  change |(∫ x, d x ∂μ) - ∫ x, f t x ∂μ| < ε
  rw [← integral_sub hdi hfi]
  apply lt_of_le_of_lt _ (half_lt_self hε)
  have hbound (x) : |d x - f t x| ≤ ε/2 := by
    rw [abs_of_nonneg (sub_nonneg.mpr (le t x))]
    have h : d x < f t x + ε/2 := incU ht (hs' (Set.mem_univ x))
    linarith
  simpa only [Real.norm_eq_abs, probReal_univ, mul_one, one_mul] using
    norm_integral_le_of_norm_le_const (μ := μ) (f := fun x => d x - f t x) (C := ε/2)
      (Eventually.of_forall fun x => by simpa only [Real.norm_eq_abs] using hbound x)

theorem exchange {I J : Type} (a : I → J → ℝ) (hp : ∀ i j, 0 ≤ a i j)
    {r : I → ℝ} {c : J → ℝ} {L : ℝ} (hr : ∀ i, HasSum (a i) (r i))
    (hc : ∀ j, HasSum (fun i => a i j) (c j)) (hl : HasSum r L) :
    HasSum c L := by
  have h : Summable (Function.uncurry a) := by
    apply (summable_prod_of_nonneg (fun p => hp p.1 p.2)).mpr
    exact ⟨fun i => (hr i).summable, by simpa only [Function.uncurry,
      fun i => (hr i).tsum_eq] using hl.summable⟩
  have H := h.hasSum
  rw [h.tsum_prod, show (∑' i, ∑' j, Function.uncurry a (i,j)) = L by
    simpa only [Function.uncurry,fun i => (hr i).tsum_eq] using hl.tsum_eq] at H
  have hh : HasSum (fun x : J × I => a x.2 x.1) L := (Equiv.prodComm J I).hasSum_iff.mpr H
  exact hh.prod_fiberwise hc

end Tension.Mercer
