import YM.Gauge.Casimir
import YM.Copies.SU2Strict

/-!
# NEW FILE. A criterion for the weakened `Simple`: copies of SU(2) permuted by the group

`CopyData G Ω` says: the matrix algebra of `G` contains an algebra `M₂(ℂ)^Ω`; the group contains `SU(2)^Ω`
inside it; every other element of the group has trace zero; the group permutes the copies transitively.
Then the Lie algebra of `G` is `su(2)^Ω`, and it satisfies the weakened `Gauge.Simple`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open Matrix Function Filter Set NormedSpace
open scoped Topology Matrix.Norms.Frobenius

/-- SU(2) in its defining representation, as in the public files. -/
abbrev S : Gauge := YM.Next.Foundations.SUtwo
/-- `2 × 2` complex matrices, in the form used by the structure `Gauge`. -/
abbrev M2 := S.Mat

structure CopyData (G : Gauge) (Ω : Type) [Fintype Ω] [DecidableEq Ω] where
  J : (Ω → M2) →ₐ[ℂ] G.Mat
  inj : Injective J
  has : ∀ g : Ω → S.El, ∃ u : G.El, G.mat u = J (fun i => S.mat (g i))
  split : ∀ u : G.El, (∃ g : Ω → S.El, G.mat u = J (fun i => S.mat (g i))) ∨ (G.mat u).trace = 0
  moves : ∀ i j : Ω, ∃ u : G.El, ∀ x : M2, G.conjugate u (J (Pi.single i x)) = J (Pi.single j x)

namespace CopyData
variable {G : Gauge} {Ω : Type} [Fintype Ω] [DecidableEq Ω] (D : CopyData G Ω)

lemma J_cont : Continuous D.J := D.J.toLinearMap.continuous_of_finiteDimensional

lemma J_exp (x : Ω → M2) (t : ℝ) : exp (t • D.J x) = D.J (fun i => exp (t • x i)) := by
  haveI : NormedAlgebra ℚ (Ω → M2) := .restrictScalars ℚ ℝ _
  haveI : NormedAlgebra ℚ M2 := .restrictScalars ℚ ℝ _
  haveI : NormedAlgebra ℚ G.Mat := .restrictScalars ℚ ℝ _
  have h := map_exp D.J D.J_cont (t • x)
  have e : D.J (t • x) = t • D.J x := (D.J.toLinearMap.restrictScalars ℝ).map_smul t x
  rw [e] at h
  refine h.symm.trans (congr_arg D.J ?_)
  funext i
  exact Pi.coe_exp (t • x) i

lemma lie_of {x : Ω → M2} (hx : ∀ i, x i ∈ S.lie) : D.J x ∈ G.lie := by
  intro t
  choose g hg using fun i => (Gauge.mem_lie S).mp (hx i) t
  obtain ⟨u,hu⟩ := D.has g
  exact ⟨u, by rw [hu, J_exp]; simp only [hg]⟩

lemma of_lie {X : G.Mat} (hX : X ∈ G.lie) : ∃ x : Ω → M2, X = D.J x ∧ ∀ i, x i ∈ S.lie := by
  let f := fun t : ℝ => exp (t • X)
  have hd : HasDerivAt f X 0 := by simpa [f] using! hasDerivAt_exp_smul_const X (0 : ℝ)
  have f0 : f 0 = 1 := by simp [f]
  have hc : ContinuousAt (fun t => (f t).trace) 0 :=
    (Continuous.matrix_trace continuous_id).continuousAt.comp hd.continuousAt
  have hne : ∀ᶠ t in 𝓝 (0:ℝ), (f t).trace ≠ 0 := by
    apply hc.eventually_ne
    rw [f0, Matrix.trace_one]; simp only [Fintype.card_fin]; exact_mod_cast G.dimPos.ne'
  have hg : ∀ᶠ t in 𝓝 (0:ℝ), ∃ g : Ω → S.El, f t = D.J (fun i => S.mat (g i)) := by
    filter_upwards [hne] with t ht
    obtain ⟨u,hu⟩ := (Gauge.mem_lie G).mp hX t
    rcases D.split u with ⟨g,h⟩ | h
    · exact ⟨g, hu.symm.trans h⟩
    · exact absurd (by rw [show f t = G.mat u from hu.symm]; exact h) ht
  let R : Submodule ℝ G.Mat := LinearMap.range (D.J.toLinearMap.restrictScalars ℝ)
  have hR : X ∈ R := by
    have hcl : IsClosed (R : Set G.Mat) := R.closed_of_finiteDimensional
    refine hcl.mem_of_tendsto hd.tendsto_slope ?_
    filter_upwards [nhdsWithin_le_nhds hg] with t ht
    obtain ⟨g,h⟩ := ht
    rw [slope_def_module, h, f0]
    exact R.smul_mem _ (R.sub_mem ⟨_,rfl⟩ ⟨1,map_one D.J⟩)
  obtain ⟨x,rfl⟩ := hR
  change ∃ x' : Ω → M2, D.J x = D.J x' ∧ _
  refine ⟨x,rfl,fun i => ?_⟩
  have hi : ∀ᶠ t in 𝓝 (0:ℝ), exp (t • x i) ∈ range S.mat := by
    filter_upwards [hg] with t ht
    obtain ⟨g,h⟩ := ht
    have h' : D.J (fun i => exp (t • x i)) = D.J (fun i => S.mat (g i)) := (D.J_exp x t).symm.trans h
    exact ⟨g i, (congr_fun (D.inj h') i).symm⟩
  classical
  let φ : ℝ → M2 := fun t => if exp (t • x i) ∈ range S.mat then exp (t • x i) else 1
  have hφ : HasDerivAt φ (x i) 0 := by
    have h0 : HasDerivAt (fun t : ℝ => exp (t • x i)) (x i) 0 := by
      simpa using! hasDerivAt_exp_smul_const (x i) (0 : ℝ)
    refine h0.congr_of_eventuallyEq ?_
    filter_upwards [hi] with t ht
    simp only [φ, if_pos ht]
  refine S.tangent_generates (f := φ) hφ ?_ fun t => ?_
  · simp [φ]
  · simp only [φ]; split
    · assumption
    · exact ⟨1,rfl⟩

/-- An element of su(2) that commutes with su(2) is zero. -/
lemma su2_centre {y : M2} (hy : y ∈ S.lie) (h : ∀ z ∈ S.lie, z*y-y*z = 0) : y = 0 := by
  by_contra hn
  have hs := SU2.simpleStrict
  have hI := hs.2 (Submodule.span ℝ {y}) (by rw [Submodule.span_singleton_le_iff_mem]; exact hy) (by
    intro X hX Y hY
    obtain ⟨c,rfl⟩ := Submodule.mem_span_singleton.mp hY
    have := h X hX
    rw [mul_smul_comm, smul_mul_assoc, ← smul_sub, this, smul_zero]; exact Submodule.zero_mem _)
  rcases hI with h0 | h1
  · exact hn (Submodule.span_singleton_eq_bot.mp h0)
  · obtain ⟨A,hA,B,hB,hAB⟩ := hs.1
    rw [← h1] at hB
    obtain ⟨c,rfl⟩ := Submodule.mem_span_singleton.mp hB
    apply hAB
    rw [mul_smul_comm, smul_mul_assoc, ← smul_sub, h A hA, smul_zero]

omit [Fintype Ω] in
lemma single_lie (i : Ω) {y : M2} (hy : y ∈ S.lie) (j : Ω) : (Pi.single i y : Ω → M2) j ∈ S.lie := by
  by_cases h : j = i
  · subst h; simpa using hy
  · rw [Pi.single_eq_of_ne h]; exact Submodule.zero_mem _

include D in
/-- **The copies group satisfies the weakened hypothesis.** -/
theorem simple [Nonempty Ω] : G.Simple := by
  have hs := SU2.simpleStrict
  refine ⟨?_,fun I hI hb hA => ?_⟩
  · obtain ⟨A,hA,B,hB,hAB⟩ := hs.1
    let i : Ω := Classical.arbitrary Ω
    refine ⟨D.J (Pi.single i A), D.lie_of (single_lie i hA), D.J (Pi.single i B), D.lie_of (single_lie i hB), ?_⟩
    rw [← map_mul, ← map_mul, ← map_sub]
    intro h
    have h' := congr_fun (D.inj (h.trans (map_zero D.J).symm)) i
    exact hAB (by simpa using h')
  by_cases hz : I = ⊥
  · exact Or.inl hz
  right
  obtain ⟨X,hX,hne⟩ := (Submodule.ne_bot_iff _).mp hz
  obtain ⟨x,rfl,hx⟩ := D.of_lie (hI hX)
  obtain ⟨j,hj⟩ : ∃ j, x j ≠ 0 := by
    by_contra! hn
    exact hne (by rw [show x = 0 from funext hn, map_zero])
  let L (i : Ω) : M2 →ₗ[ℝ] G.Mat :=
    (D.J.toLinearMap.restrictScalars ℝ).comp (LinearMap.single ℝ (fun _ : Ω => M2) i)
  have hL (i : Ω) (y : M2) : L i y = D.J (Pi.single i y) := rfl
  have hle : I.comap (L j) ≤ S.lie := by
    intro y hy
    obtain ⟨x',h,hx'⟩ := D.of_lie (hI (show D.J (Pi.single j y) ∈ I from hy))
    have := congr_fun (D.inj h) j
    rw [Pi.single_eq_same] at this
    rw [this]; exact hx' j
  have hbr : ∀ Z ∈ S.lie, ∀ Y ∈ I.comap (L j), Z*Y-Y*Z ∈ I.comap (L j) := by
    intro Z hZ Y hY
    have h := hb _ (D.lie_of (single_lie j hZ)) _ (show D.J (Pi.single j Y) ∈ I from hY)
    rw [← map_mul, ← map_mul, ← map_sub, ← Pi.single_mul, ← Pi.single_mul, ← Pi.single_sub] at h
    exact h
  have hfull : I.comap (L j) = S.lie := by
    refine (hs.2 _ hle hbr).resolve_left fun h0 => ?_
    apply hj
    refine su2_centre (hx j) fun z hz => ?_
    have h := hb _ (D.lie_of (single_lie j hz)) _ hX
    rw [← map_mul, ← map_mul, ← map_sub] at h
    have e : (Pi.single j z : Ω → M2) * x - x * Pi.single j z = Pi.single j (z * x j - x j * z) := by
      funext i
      by_cases hi : i = j
      · subst hi; simp
      · simp [Pi.single_eq_of_ne hi]
    rw [e] at h
    have : z * x j - x j * z ∈ I.comap (L j) := h
    rw [h0] at this
    exact (Submodule.mem_bot ℝ).mp this
  have hall (i : Ω) (y : M2) (hy : y ∈ S.lie) : D.J (Pi.single i y) ∈ I := by
    obtain ⟨u,hu⟩ := D.moves j i
    rw [← hu]
    exact hA u _ (show y ∈ I.comap (L j) from hfull ▸ hy)
  refine le_antisymm hI fun Y hY => ?_
  obtain ⟨y,rfl,hy⟩ := D.of_lie hY
  rw [← Finset.univ_sum_single y, map_sum]
  exact Submodule.sum_mem _ fun i _ => hall i _ (hy i)
end CopyData
end YM.Copies
