import NuitDisqueRegularite
import NuitDisqueUniforme

/-!
Three compact charts suffice. Near the origin the cutoff vanishes,
so the interpolating links in the local gauge are exactly one.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter Set
open scoped Topology
set_option maxHeartbeats 850000

abbrev Patch := Option Bool

def model (f : ℝ → ℝ) : Patch → Model Space
  | none => ⟨fun _ => 0,fun _ => 1,fun _ => norm_one⟩
  | some b => wave f b

def zone (a : ℝ) : Patch → Set Space
  | none => {x | ‖x.2‖ ≤ a}
  | some false => {x | a ≤ ‖x.2‖ ∧ 0 ≤ x.2.re}
  | some true => {x | a ≤ ‖x.2‖ ∧ x.2.re ≤ 0}

def region (a : ℝ) (j : Patch) := Metric.closedBall (0:Space) 4 ∩ zone a j

lemma zone_closed (a : ℝ) (j : Patch) : IsClosed (zone a j) := by
  rcases j with _|(_|_)
  · exact isClosed_le continuous_snd.norm continuous_const
  · exact (isClosed_le continuous_const continuous_snd.norm).inter
      (isClosed_le continuous_const (Complex.continuous_re.comp continuous_snd))
  · exact (isClosed_le continuous_const continuous_snd.norm).inter
      (isClosed_le (Complex.continuous_re.comp continuous_snd) continuous_const)

lemma region_compact (a : ℝ) (j : Patch) : IsCompact (region a j) :=
  (isCompact_closedBall _ _).inter_right (zone_closed a j)

lemma region_cover (a : ℝ) {x : Space} (hx : ‖x‖ ≤ 4) : ∃ j, x ∈ region a j := by
  have hh : x ∈ Metric.closedBall (0:Space) 4 := by simpa [Metric.mem_closedBall] using hx
  rcases le_total ‖x.2‖ a with h|h
  · exact ⟨none,hh,h⟩
  rcases le_total 0 x.2.re with g|g
  · exact ⟨some false,hh,h,g⟩
  · exact ⟨some true,hh,h,g⟩

lemma zone_slit {a : ℝ} (ha : 0 < a) {b : Bool} {x : Space}
    (hx : x ∈ zone a (some b)) : side b x.2 ∈ Complex.slitPlane := by
  rw [Complex.mem_slitPlane_iff]
  cases b <;> simp [zone,side] at hx ⊢
  all_goals
    by_cases hz : x.2.im = 0
    · have he : x.2.re ≠ 0 := by
        intro h
        have hn : x.2 = 0 := Complex.ext h hz
        rw [hn,norm_zero] at hx
        linarith
      left
      exact lt_of_le_of_ne hx.2 (by first | exact he | exact he.symm)
    · exact Or.inr hz

structure Plateau (f : ℝ → ℝ) (a : ℝ) : Prop where
  positive : 0 < a
  zero : ∀ r ≤ 2*a, f r = 0
  null : ∀ x : Space, ‖x.2‖ ≤ a → exactCost f x = 0

variable {f : ℝ → ℝ} (hf : Collar.SmoothDisk f)
include hf

lemma plateau : ∃ a : ℝ, Plateau f a := by
  obtain ⟨η,hη,he⟩ := null_centre hf
  obtain ⟨ε,hε,_,_,hz,_,_⟩ := hf
  refine ⟨min η ε / 2,half_pos (lt_min hη hε),?_,?_⟩
  · intro r hr
    exact hz _ (by linarith [min_le_right η ε])
  · intro x hx
    rw [exactCost_eq]
    exact he _ _ _ (by linarith [min_le_left η ε])

lemma region_regular {a : ℝ} (hc : Plateau f a) {j : Patch} {x : Space}
    (hx : x ∈ region a j) : (model f j).Regular (exactCost f) x := by
  cases j with
  | none =>
    refine ⟨(exactCost_cont hf).continuousAt,fun _ => 0,fun _ => 0,?_,?_⟩
    · intro i
      exact ⟨contDiffAt_const,contDiffAt_const,hasDerivAt_const _ _,0,
        hasDerivAt_const _ _,mul_zero _⟩
    · rw [hc.null x hx.2]
      simp [model,value,Sample.tensor]
  | some b => exact regular hf (zone_slit hc.positive hx.2)

#print axioms region_regular
end Disk.Quat
