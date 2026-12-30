import KP_Epingle

/-! # SU(2) lattice gauge theory on the Wilson cube `[0,2]^(n+1)` with its median wall `x₀ = 1`

For every `β ≥ 0`, every boundary field `ω` and every wall field `B`, the density of the wall
field satisfies `p_ω(B) ≤ p_1(1)`. This file proves it for the staple form (`cube_pinning`); the
lattice form of the Wilson cube is in `KP_Reseau.lean` (`wilson_cube_density_le`).

The free links are the `2(n+1)` links at the centre. They are oriented **from the centre
outwards**: `B (ρ,s)` are the `2n` wall links (direction `ρ+1`, positive side iff `s`), and
`k 0`, `k 1` are the two links towards `x₀ = 0` and `x₀ = 2`. (Inversion preserves the Haar
measure, so densities do not depend on this choice of orientation.) -/

open MeasureTheory

namespace YM.MK

attribute [local irreducible] haarG zz
set_option maxHeartbeats 1000000

/-- `Re g` for a unit quaternion (half the trace in SU(2)). -/
noncomputable def rg (g : G) : ℝ := (g : Q).re

lemma rg_comm (a b : G) : rg (a * b) = rg (b * a) := by
  unfold rg; rw [cm, cm]; exact re_mul_comm' _ _

lemma rg_inv (a : G) : rg a⁻¹ = rg a := by
  unfold rg; rw [ci]; simp

lemma rg_one : rg 1 = 1 := by unfold rg; rw [c1]; exact Quaternion.re_one

lemma cont_rg : Continuous rg := Quaternion.continuous_re.comp continuous_coeG

/-- Wall links: a direction among the `n` directions of the wall, and a side. -/
abbrev Wl (n : ℕ) := Fin n × Bool

/-- Pairs of wall links in two different directions (one for each wall plaquette). -/
abbrev Pr (n : ℕ) := {p : Wl n × Wl n // p.1.1 < p.2.1}

section
variable {n : ℕ}

/-- The plaquettes containing a free link, with arbitrary staples `T` (side plaquettes) and
`L` (wall plaquettes). -/
noncomputable def action (T : Fin 2 → Wl n → G) (L : Pr n → G) (k : Fin 2 → G) (B : Wl n → G) : ℝ :=
  (∑ a, ∑ w, rg (k a * B w * T a w)) + ∑ p : Pr n, rg (B p.1.1 * L p * (B p.1.2)⁻¹)

/-- The weight of the wall field `B`, the two transverse links being integrated. -/
noncomputable def wallWeight (β : ℝ) (T : Fin 2 → Wl n → G) (L : Pr n → G) (B : Wl n → G) : ℝ :=
  ∫ k, Real.exp (β * action T L k B) ∂(muS (Fin 2))

/-- The partition function of the cube. -/
noncomputable def cubeZ (β : ℝ) (T : Fin 2 → Wl n → G) (L : Pr n → G) : ℝ :=
  ∫ B, wallWeight β T L B ∂(muS (Wl n))

lemma cont_action (T : Fin 2 → Wl n → G) (L : Pr n → G) :
    Continuous (fun p : (Wl n → G) × (Fin 2 → G) => action T L p.2 p.1) := by
  have hB : ∀ w, Continuous (fun p : (Wl n → G) × (Fin 2 → G) => p.1 w) :=
    fun w => (continuous_apply w).comp continuous_fst
  have hk : ∀ a, Continuous (fun p : (Wl n → G) × (Fin 2 → G) => p.2 a) :=
    fun a => (continuous_apply a).comp continuous_snd
  refine Continuous.add (continuous_finset_sum _ (fun a _ =>
    continuous_finset_sum _ (fun w _ => ?_))) (continuous_finset_sum _ (fun p _ => ?_))
  · exact cont_rg.comp (((hk a).mul (hB w)).mul continuous_const)
  · exact cont_rg.comp (((hB p.1.1).mul continuous_const).mul (hB p.1.2).inv)

/-- Integrating the two transverse links gives the weight of the spin system. -/
lemma wallWeight_eq (β : ℝ) (hβ : 0 ≤ β) (T : Fin 2 → Wl n → G) (L : Pr n → G)
    (B : Wl n → G) :
    wallWeight β T L B
      = Phi (fun p : Pr n => p.1.1) (fun p : Pr n => p.1.2) (fun _ => β)
          (fun m : Fin 2 × Wl n => m.1) (fun m => m.2) (fun _ => β) L (fun m => T m.1 m.2) B := by
  set C : Fin 2 → Q := Csum (fun m : Fin 2 × Wl n => m.1) (fun m => m.2) (fun _ => β)
    (fun m => T m.1 m.2) B with hC
  have hC' : ∀ a, C a = ∑ w, β • ((B w : Q) * (T a w : Q)) := by
    intro a
    rw [hC]; unfold Csum
    rw [Finset.sum_filter, Fintype.sum_prod_type]
    rw [Finset.sum_eq_single a]
    · simp
    · intro b _ hb; simp [hb]
    · simp
  have side : ∀ k : Fin 2 → G, β * (∑ a, ∑ w, rg (k a * B w * T a w))
      = ∑ a, ((k a : Q) * C a).re := by
    intro k
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl (fun a _ => ?_)
    rw [hC', Finset.mul_sum, Finset.mul_sum, ← reL_apply, map_sum]
    refine Finset.sum_congr rfl (fun w _ => ?_)
    rw [mul_smul_comm, map_smul, smul_eq_mul, reL_apply]
    unfold rg; rw [cm, cm, mul_assoc]
  unfold wallWeight Phi
  have e : ∀ k : Fin 2 → G, Real.exp (β * action T L k B)
      = (∏ a, Real.exp ((k a : Q) * C a).re) *
          Real.exp (∑ p : Pr n, β * ((B p.1.1 * L p * (B p.1.2)⁻¹ : G) : Q).re) := by
    intro k
    unfold action
    rw [mul_add, side, Real.exp_add, Real.exp_sum, Finset.mul_sum]
    rfl
  simp_rw [e]
  rw [integral_mul_const]
  congr 1
  unfold muS
  rw [integral_fintype_prod_eq_prod (𝕜 := ℝ)
    (f := fun (a : Fin 2) (g : G) => Real.exp ((g : Q) * C a).re)]
  exact Finset.prod_congr rfl (fun a _ => integral_exp_mul_re (C a))

/-- **Pinning on the cube**, staple form. -/
theorem cube_pinning (β : ℝ) (hβ : 0 ≤ β) (T : Fin 2 → Wl n → G) (L : Pr n → G)
    (B : Wl n → G) :
    wallWeight β T L B * cubeZ (n := n) β 1 1 ≤ wallWeight β 1 1 (1 : Wl n → G) * cubeZ β T L := by
  have h := pinning (fun _ : Wl n => False) (fun p : Pr n => p.1.1) (fun p : Pr n => p.1.2)
    (fun _ => β) (fun m : Fin 2 × Wl n => m.1) (fun m => m.2) (fun _ => β)
    (fun _ => hβ) (fun _ => hβ) L (fun m => T m.1 m.2) B B (fun _ h => h.elim)
  have z : ∀ (T : Fin 2 → Wl n → G) (L : Pr n → G) (ω : Wl n → G),
      Zf (fun _ : Wl n => False) (fun p : Pr n => p.1.1) (fun p : Pr n => p.1.2)
        (fun _ => β) (fun m : Fin 2 × Wl n => m.1) (fun m => m.2) (fun _ => β) L
        (fun m => T m.1 m.2) ω = cubeZ β T L := by
    intro T L ω
    unfold Zf cubeZ
    congr 1; funext h
    rw [wallWeight_eq β hβ]
    congr 1
  have z1 := z 1 1 B
  have z2 := z T L B
  have w1 := wallWeight_eq β hβ (1 : Fin 2 → Wl n → G) 1 1
  rw [wallWeight_eq β hβ T L B, w1, ← z1, ← z2]
  exact h

lemma wallWeight_pos (β : ℝ) (hβ : 0 ≤ β) (T : Fin 2 → Wl n → G) (L : Pr n → G)
    (B : Wl n → G) : 0 < wallWeight β T L B := by
  rw [wallWeight_eq β hβ]; exact Phi_pos _ _ _ _ _ _ _ _ _

lemma cubeZ_pos (β : ℝ) (hβ : 0 ≤ β) (T : Fin 2 → Wl n → G) (L : Pr n → G) :
    0 < cubeZ β T L := by
  have c : Continuous (wallWeight β T L) := by
    have e : wallWeight β T L = Phi (fun p : Pr n => p.1.1) (fun p : Pr n => p.1.2) (fun _ => β)
        (fun m : Fin 2 × Wl n => m.1) (fun m => m.2) (fun _ => β) L (fun m => T m.1 m.2) :=
      funext (wallWeight_eq β hβ T L)
    rw [e]; exact cont_Phi _ _ _ _ _ _ _ _
  apply (integral_pos_iff_support_of_nonneg (fun B => (wallWeight_pos β hβ T L B).le)
    (c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))).2
  rw [show Function.support (wallWeight β T L) = Set.univ from
    Set.eq_univ_of_forall (fun B => (wallWeight_pos β hβ T L B).ne'), measure_univ]
  exact zero_lt_one

end

end YM.MK

#print axioms YM.MK.cube_pinning


