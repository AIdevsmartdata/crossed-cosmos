import NuitDisqueRayons
import Contrats

/-!
Physical trial on k copies of the Wilson torus. The domain of the
reading is fixed by N alone. Increasing either long side only changes
the embedding and the translated copies of the original stack.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open MeasureTheory PlanLean2 YM.Copies TwistedSlab Filter
open scoped BigOperators
set_option maxHeartbeats 3200000

variable {L : Shape} [∀ i, NeZero (L i)] {k : ℕ}

def partition (L : Shape) [∀ i, NeZero (L i)] (β : ℝ) :=
  Zt (wt β) negOne (flux false) L

lemma partition_pos (L : Shape) [∀ i, NeZero (L i)] (β : ℝ) : 0 < partition L β :=
  Zt_pos (wt_poids β) _ _ _

lemma partition_eq (β : ℝ) {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) :
    letI := sides_pos hN hM ht
    partition (sides N M t) β = boxZ β N false M t := by
  letI := sides_pos hN hM ht
  unfold boxZ
  rw [dif_pos ⟨hN,hM,ht⟩]
  rfl

lemma density_pos (β : ℝ) (s : Bool) (U : Field L k) : 0 < density β s U :=
  Finset.prod_pos fun _ _ => dens_pos (wt_poids β).pos _ _ _

lemma density_cont (β : ℝ) (s : Bool) :
    Continuous (density (L := L) (k := k) β s) :=
  continuous_finsetProd _ fun a _ =>
    (dens_continue (L := L) (wt_poids β).cont negOne (flux s)).comp (continuous_apply a)

lemma stack_cont (β : ℝ) (p : Point L) :
    Continuous (stack (k := k) β p) := by
  have he (U : Field L k) :
      stack β p U = density β true (rotate (ray p) U) / density β false U := by
    have h := stack_identity β (fun _ => p) {0} (by simp) U
    have hc : chain (fun _ => p) {0} = ray p := by funext e; simp [chain]
    rw [hc] at h
    apply (eq_div_iff (density_pos _ _ _).ne').mpr
    rw [mul_comm]
    simpa [prodOn, parity] using! h.symm
  have hm : Continuous (rotate (k := k) (ray p)) := by
    exact continuous_pi fun a => continuous_pi fun e =>
      continuous_const.mul ((continuous_apply e).comp (continuous_apply a))
  simp_rw [show stack (k := k) β p =
    (fun U => density β true (rotate (ray p) U) / density β false U) from funext he]
  exact ((density_cont β true).comp hm).div (density_cont β false)
    (fun u => (density_pos _ _ u).ne')

def law (L : Shape) [∀ i, NeZero (L i)] (β : ℝ) (k : ℕ) : Measure (Field L k) :=
  (du L k).withDensity (fun U => ENNReal.ofReal (density β false U / partition L β ^ k))

lemma normalized_integral (β : ℝ) (g : Field L k → ℝ) :
    (∫ U, g U ∂law L β k) =
      (partition L β ^ k)⁻¹ * ∫ U, density β false U * g U ∂du L k := by
  unfold law
  rw [integral_withDensity_eq_integral_toReal_smul
    ((density_cont β false).div_const _).measurable.ennreal_ofReal
    (Eventually.of_forall fun _ => ENNReal.ofReal_lt_top), ← integral_const_mul]
  apply integral_congr_ae
  refine Eventually.of_forall fun U => ?_
  dsimp only
  rw [ENNReal.toReal_ofReal (div_nonneg (density_pos β false U).le
    (pow_pos (partition_pos L β) _).le), smul_eq_mul]
  ring

instance law_prob (L : Shape) [∀ i, NeZero (L i)] (β : ℝ) (k : ℕ) :
    IsProbabilityMeasure (law L β k) := by
  haveI : IsProbabilityMeasure (du L k) := by unfold du; infer_instance
  have hi : Integrable (density (L := L) (k := k) β false) (du L k) :=
    (density_cont β false).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  constructor
  rw [law, withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ,
    ← ofReal_integral_eq_lintegral_ofReal (hi.div_const (partition L β ^ k))
      (Eventually.of_forall (fun U => div_nonneg (density_pos β false U).le
        (pow_pos (partition_pos L β) k).le)), integral_div, copies_partition β false L k]
  exact (congrArg ENNReal.ofReal (div_self (pow_pos (partition_pos L β) k).ne')).trans
    ENNReal.ofReal_one

theorem stack_mean (β : ℝ) {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t)
    (p : Point (sides N M t)) (k : ℕ) :
    letI := sides_pos hN hM ht
    (∫ U, stack β p U ∂law (sides N M t) β k) =
      (boxZ β N true M t / boxZ β N false M t)^k := by
  letI := sides_pos hN hM ht
  rw [normalized_integral, stack_integral β hN hM ht p k, partition_eq β hN hM ht,
    div_pow, div_eq_mul_inv, mul_comm]

abbrev Square (N : ℕ) : Shape := sides N N N

def inside (N : ℕ) (x : Site (Square N)) : Prop :=
  0 < (x 0).val ∧ 2 * (x 0).val < N ∧ 0 < (x 1).val ∧ 2 * (x 1).val < N

def allowedEdge (N : ℕ) (e : Lien (Square N)) : Prop :=
  inside N e.1 ∧ inside N (e.1 + Pi.single e.2 1)

abbrev Box (N : ℕ) := {e : Lien (Square N) // allowedEdge N e}
abbrev View (N k : ℕ) := Fin k → Box N → S.El

def rev (i : Tile) (d : Fin 4) : Bool :=
  if d = 0 then decide (i.val % 2 = 1)
  else if d = 1 then decide (i.val / 2 = 1) else false

def reflect (i : Tile) (x : Site L) : Site L := fun d =>
  if rev i d then -(x d) else x d

def expandSite (L : Shape) {N : ℕ} (x : Site (Square N)) : Site L :=
  fun d => ((x d).val : ZMod (L d))

def source (L : Shape) {N : ℕ} (i : Tile) (e : Box N) : Lien L :=
  let x := reflect i (expandSite L e.val.1)
  let d := e.val.2
  (if rev i d then x - Pi.single d 1 else x, d)

def project (N : ℕ) (i : Tile) (U : Field L k) : View N k :=
  fun a e => if rev i e.val.2 then (U a (source L i e))⁻¹ else U a (source L i e)

def tileCenter (N : ℕ) (L : Shape) (i : Tile) : Point L :=
  let t : ZMod (L 0) := (N / 4 : ℕ)
  let m : ZMod (L 1) := (N / 4 : ℕ)
  (if rev i 0 then -t - 1 else t, if rev i 1 then -m - 1 else m)

omit [∀ i, NeZero (L i)] in
lemma project_meas (N : ℕ) (i : Tile) :
    Measurable (project (L := L) (k := k) N i) := by
  refine measurable_pi_lambda _ fun a => measurable_pi_lambda _ fun e => ?_
  have h : Measurable (fun U : Field L k => U a (source L i e)) :=
    (measurable_pi_apply _).comp (measurable_pi_apply _)
  by_cases hr : rev i e.val.2 = true
  · simpa only [project, if_pos hr] using! h.inv
  · simpa only [project, if_neg hr] using h

lemma project_zero {N : ℕ} [∀ i, NeZero (Square N i)] (U : Field (Square N) k) (a : Fin k) (e : Box N) :
    project N 0 U a e = U a e.val := by
  have hr (d : Fin 4) : rev 0 d = false := by simp [rev]
  have hx : expandSite (Square N) e.val.1 = e.val.1 := by
    funext d
    exact ZMod.natCast_zmod_val _
  have hid (y : Site (Square N)) : reflect 0 y = y := by funext d; simp [reflect, hr]
  simp [project, source, hr, hid, hx]

lemma project_onto {N : ℕ} [∀ i, NeZero (Square N i)] :
    Function.Surjective (project (L := Square N) (k := k) N 0) := by
  classical
  intro v
  let U : Field (Square N) k :=
    fun a e => if h : allowedEdge N e then v a ⟨e,h⟩ else 1
  refine ⟨U, ?_⟩
  funext a e
  rw [project_zero]
  simp [U, e.property]

/-- Sector 12 on each sheet, time first, both short directions retained. -/
def trial (L : Shape) [∀ i, NeZero (L i)] (β : ℝ) (k : ℕ) : Trial where
  Field := Field L k
  View := View (L 2) k
  measurable := inferInstance
  ν := law L β k
  project := project (L 2)
  W i := stack β (tileCenter (L 2) L i)
  allowed := Measurable
  gasError := 0

/-- At each cutoff, only the cap on the original square is needed. -/
lemma capped {N : ℕ} [∀ i, NeZero (Square N i)] {β C : ℝ} {f : View N k → ℝ}
    (hc : (trial (Square N) β k).Capped f C) :
    Measurable f ∧ ∀ z, 0 ≤ f z ∧ f z ≤ C := by
  refine ⟨hc.1, fun z => ?_⟩
  obtain ⟨U,rfl⟩ := project_onto z
  exact hc.2 0 U

#print axioms stack_mean
#print axioms capped
end Disk.Wilson
