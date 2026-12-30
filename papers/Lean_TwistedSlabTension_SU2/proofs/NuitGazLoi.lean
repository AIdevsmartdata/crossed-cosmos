import NuitGazRealisation
import NuitGazAttente
import NuitGazMarques
import NuitHistoireCones

/-!
Product and symmetry of the two conditional half-tests. Pullback
under a reflection through the origin commutes with every RG step.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open YM.Next.UVStress YM.Cells Chain Tiles Disk.Chess Disk.Chess.Torus
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 2400000
set_option maxRecDepth 8192
variable {n : Side} {G : Gauge} {H : YM.RG.History G81} {i : Axis} {j J h m : ℕ}

lemma weighted_int (β : ℝ) {f : Config G n → ℝ} (hf : Envelope f) :
    Integrable (weighted β f) (prior G n) := by
  obtain ⟨c,hc⟩ := hf.cost
  exact ((bare_integrable β).mul_bdd hf.meas.aestronglyMeasurable
    (Eventually.of_forall hc)).div_const _

lemma expectation (β : ℝ) (f : Config G n → ℝ) :
    (∫ U, f U ∂law G n β) = ∫ U, weighted β f U ∂prior G n := by
  have hm := (bare_cont (G := G) (n := n) β).measurable.div_const (partition G n β)
  unfold law YM.Wilson.weight
  rw [integral_withDensity_eq_integral_toReal_smul hm.ennreal_ofReal
    (Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
  refine integral_congr_ae (Eventually.of_forall fun U => ?_)
  dsimp only
  rw [ENNReal.toReal_ofReal (div_nonneg (bare_pos β U).le (partition_pos _).le),smul_eq_mul,
    weighted,div_mul_eq_mul_div]

variable {α : Type} [Fintype α] {edge : α → α → Bool}
    {r : Mirror edge} {A : α → Set (fields H h)}

lemma halves {C : Cones H h J Bool} (hh : h ≤ J) (hA : ∀ c, MeasurableSet (A c))
    (S : Pattern α) (hi : ∀ b, Interior (C.region h b) (test r A S b)) :
    conditional hh (flag (Chess.marked A S)) =
      fun U => conditional hh (test r A S true) U * conditional hh (test r A S false) U := by
  have he : flag (Chess.marked A S) = fun v => ∏ b, test r A S b v :=
    funext fun v => (test_product r A S v).symm
  funext U
  apply Complex.ofReal_injective
  rw [flag_real hh (marked_meas hA S),he,C.product hi hh le_rfl]
  simp only [Complex.ofReal_mul, Fintype.prod_bool]
  exact congrArg₂ (· * ·)
    (flag_real hh (measurable_event r hA S true) U).symm
    (flag_real hh (measurable_event r hA S false) U).symm

lemma reflected_test (hh : h ≤ J) (i : Axis) {F : fields H h → ℂ}
    (hF : Envelope F) :
    conditional hh (F ∘ rho i 0) = conditional hh F ∘ rho i 0 := by
  obtain ⟨_,t,hz,he⟩ := affine_test J hF hh (Tiles.flip i) 0
  rw [hz rfl] at he
  funext U
  have hr {n : Side} : (rho (G:=G81) i (0:Per n)) = pull (Tiles.flip i) 0 := by
    funext V
    simp [rho,translation]
  rw [hr,hr]
  exact congrArg Complex.re (congrFun he U)

lemma copied (hh : h ≤ J) (i : Axis) (hA : ∀ c, MeasurableSet (A c))
    (hρ : ∀ c x, rho i 0 x ∈ A c ↔ x ∈ A (r.swap c))
    (S : Pattern α) (b d : Bool) (U : fields H J) (hu : rho i 0 U = U) :
    conditional hh (test r A (r.double S b) d) U = conditional hh (test r A S b) U := by
  by_cases hd : d = b
  · rw [hd,copy_same]
  · have hh' : d = !b := by cases b <;> cases d <;> simp_all
    have hp : Envelope (test r A S b) := flag_env (measurable_event r hA S b)
    rw [hh',copy_other r A S b _ hρ,reflected_test hh i hp,Function.comp_apply,hu]

#print axioms weighted_int
#print axioms expectation
#print axioms halves
#print axioms copied
end Disk.Engine.Planes
