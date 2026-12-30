import YM.Copies.Chaine
import YM.Copies.Pente
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# NEW FILE. Uniform sector probabilities for the copies group

`copies_uniform` : with at least 28 copies, for EVERY selected history of the copies group with penalty one,
every period index `p`, all levels `m ≤ N` and every set `T` of holonomies, the Wilson probability of the
sectors `T` on the finest torus equals the normalized mass of the same sectors under the effective density of
level `m`, up to `M * period^4 * exp (- bar / 2) / 3^m`. `M` depends only on the group.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology Classical

variable (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

/-- The finite quotient of the copies group by `SU(2)^Ω`. -/
abbrev Part := (groupe Ω).El ⧸ K Ω
abbrev proj : (groupe Ω).El →* Part Ω := QuotientGroup.mk' (K Ω)

lemma proj_one (u : (groupe Ω).El) : proj Ω u = 1 ↔ u ∈ K Ω := QuotientGroup.eq_one_iff u

instance part_finite : Finite (Part Ω) := by
  have hex (x : Ω × V × V) : ∃ u : (groupe Ω).El, mt Ω u = T Ω 1 x.1 x.2.1 x.2.2 := mt_exists Ω 1 x.1 x.2.1 x.2.2
  choose r hr using hex
  refine Finite.of_surjective (fun x : Ω × V × V => proj Ω (r x)) fun q => ?_
  obtain ⟨u,rfl⟩ := QuotientGroup.mk'_surjective (K Ω) q
  obtain ⟨g,a,α,γ,hu⟩ := mt_form Ω u
  refine ⟨(a,α,γ), ?_⟩
  obtain ⟨v,hv⟩ := mt_exists Ω g 0 0 0
  have hvK : proj Ω v = 1 := (proj_one Ω v).mpr ⟨g,hv⟩
  have : u = v * r (a,α,γ) := by
    apply mt_inj Ω
    rw [mt_mul, hv, hr, hu, T_plain, T_pauli, ← map_mul]; rfl
  change proj Ω (r (a,α,γ)) = proj Ω u
  rw [this, map_mul, hvK, one_mul]

lemma closed_K : IsClosed {u : (groupe Ω).El | u ∈ K Ω} := by
  have hc : IsClosed (range fun g : Ω → S.El => T Ω g 0 0 0) := (isCompact_range (T_cont Ω 0 0 0)).isClosed
  have hm : Continuous (mt Ω) := (groupe Ω).continuous_mat
  convert hc.preimage hm using 1
  ext u
  constructor
  · rintro ⟨g,hg⟩; exact ⟨g,hg.symm⟩
  · rintro ⟨g,hg⟩; exact ⟨g,hg.symm⟩

lemma fibers (q : Part Ω) : MeasurableSet {u : (groupe Ω).El | proj Ω u = q} := by
  obtain ⟨w,rfl⟩ := QuotientGroup.mk'_surjective (K Ω) q
  have he : {u : (groupe Ω).El | proj Ω u = proj Ω w} = (fun u => w⁻¹ * u) ⁻¹' {u | u ∈ K Ω} := by
    ext u
    change proj Ω u = proj Ω w ↔ w⁻¹ * u ∈ K Ω
    rw [← proj_one, map_mul, map_inv, inv_mul_eq_one]; exact eq_comm
  change MeasurableSet {u : (groupe Ω).El | proj Ω u = proj Ω w}
  rw [he]
  exact ((closed_K Ω).preimage (continuous_const.mul continuous_id)).measurableSet

lemma slope_large (hk : 28 ≤ Fintype.card Ω) : 10 + 1/16 ≤ (groupe Ω).slopeConstant := by
  rw [slope_groupe]
  have hπ : Real.pi^2 < 9.87 := by
    have h1 := Real.pi_lt_d4
    have h2 := Real.pi_pos
    nlinarith
  have hk' : (28:ℝ) ≤ Fintype.card Ω := by exact_mod_cast hk
  have h3 : 0 < 3*Real.pi^2 := by positivity
  have h4 : (10 + 1/16)/28 ≤ 11/(3*Real.pi^2) := by
    rw [le_div_iff₀ h3]; nlinarith
  calc
    (10:ℝ) + 1/16 = 28 * ((10 + 1/16)/28) := by ring
    _ ≤ Fintype.card Ω * (11/(3*Real.pi^2)) := mul_le_mul hk' h4 (by norm_num) (by linarith)

/-- **Sector probabilities, uniformly in the cutoff, for the copies group.** -/
theorem copies_uniform (hk : 28 ≤ Fintype.card Ω) :
    ∃ M : ℝ, 0 < M ∧ ∀ H : History (groupe Ω), H.Selected → 1 ≤ H.levels.clock.bar → H.levels.clock.kernel.penalty = 1 →
      ∀ (N p m : ℕ), m ≤ N → ∀ (T : Set (Axis → Part Ω)),
        |(law (groupe Ω) (H.S.side N p) (H.β N p N)).real (Sec (proj Ω) _ T) -
          (∫ U in Sec (proj Ω) _ T, (H.rep N p m).eval U ∂prior (groupe Ω) (H.S.side m p)) /
            partition (groupe Ω) (H.S.side N p) (H.β N p N)| ≤
        M * ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2) * (1/3)^m :=
  sectors_uniform (detects Ω) (fibers Ω) (fun u hu => (price_one Ω u fun h => hu ((proj_one Ω u).mpr h)).ge)
    (slope_large Ω hk)

/-- The defects disappear, for the copies group. -/
theorem copies_defects (hk : 28 ≤ Fintype.card Ω) :
    ∃ M : ℝ, 0 < M ∧ ∀ H : History (groupe Ω), H.Selected → 1 ≤ H.levels.clock.bar → ∀ N p : ℕ,
      (law (groupe Ω) (H.S.side N p) (H.β N p N)).real (Plat (proj Ω) _)ᶜ ≤
        M * ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2) * (1/3)^N :=
  defects_uniform (fibers Ω) (fun u hu => (price_one Ω u fun h => hu ((proj_one Ω u).mpr h)).ge) (slope_large Ω hk)
end YM.Copies
