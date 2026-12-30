import NuitHistoireTest
import NuitHistoireLaplace
import NuitHistoireComparaison
import NuitHistoireMajoration
import YM.Copies.L7.Aboutissement

/-!
Comparison between the 81 disjoint sheets and the long square. Both
Laplace estimates and the determinant comparison use the same symbol
of the level-zero representation. Hence the history selected in
NuitHistoireChoix supplies all three even tests at every cutoff.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire
open Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open Legato
set_option maxHeartbeats 2500000
set_option maxRecDepth 8192

theorem coarse (st : Stage) (θ C : ℝ) (A : ℕ) (hθ : 0 < θ) (hu : θ ≤ 1/4) :
    CoarseSquare st θ C A := by
  let M := st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2
  have hc := st.clip.quadratic_pos
  have hM : 0 < M := by unfold M; positivity
  by_cases hw : 0 < st.width/2
  swap
  · exact ⟨1,one_pos,Eventually.of_forall fun _ _ _ _ _ _ hR =>
      (hw (L7.Dev.level_admissible hR).strip_pos).elim⟩
  obtain ⟨D,hD,H⟩ := L7.Slab.gaussian_square _ _ _ hw hM hc
  obtain ⟨x₀,h₀⟩ := contrat st θ C A hθ hu (1/1000) (by norm_num)
  refine ⟨2*(2^82*D + 1),by positivity,?_⟩
  filter_upwards [eventually_ge_atTop x₀, Carre.upper st θ C A hu,
      L7.Carre.Dev.square_laplace st θ C A, L7.Dev.level_laplaceT st θ C A,
      L7.both_bounds st C M A hM.le] with x hx h1 h2 h3 h4
  intro b hd hlo hhi R hR
  let Q := L7.Dev.symbol st.clip.direct R.path.row
  have ha := L7.Dev.level_admissible hR
  have hlo' := (h3 b hhi R hR).1
  have hhi' := h2 b hhi R hR
  have htail := (h4 b hd hlo hhi Q (L7.q_real_bound ha)).2
  have hq := (h₀ x hx b hd hlo hhi R hR).minore₁
  have hp := h1 b hd hhi R hR
  have hf := facteur_nonneg (n := b)
  have hv := (Real.exp_pos (R.v * Fintype.card (Site b))).le
  have hl : 0 ≤ L7.principal Q .long b.val 3 (x/81) := by unfold L7.principal; positivity
  have hs : 0 ≤ L7.Carre.principal Q .short b.val 1 (x/81) := by unfold L7.Carre.principal; positivity
  refine Carre.absorb hf hv hl hD ?_ hp ?_ htail
  · exact (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hlo' (mul_nonneg hf hv))
      (by norm_num)).trans hq
  · refine le_trans ?_ (mul_le_mul_of_nonneg_left (H ha b.property (x/81)) (by positivity))
    rw [← mul_pow]
    exact (Odd.pow_le_pow (by decide : Odd 81)).mpr
      (hhi'.trans (mul_le_mul_of_nonneg_right (by norm_num) hs))

theorem seed (s : Sheet G81) (D : Rolls s) (θ : Protection D) (C : ℝ) (k : ℕ)
    (hC : 0 < C) : UniformSeed s D θ C k :=
  seedOfCoarse L7.arrival_proved s D θ C k hC (coarse _ _ _ _)

#print axioms coarse
#print axioms seed
end YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire
