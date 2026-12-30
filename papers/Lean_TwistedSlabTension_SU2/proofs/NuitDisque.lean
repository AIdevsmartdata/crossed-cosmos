import Contrats
import Sectors
import Marks
import NuitDisqueGaz
import NuitDisqueHistoire

/-!
Interface to the twisted-slab contracts. Realized is the remaining
geometric and probabilistic input. It contains no fourth-moment estimate.
The lower bound uses the spectral representation of ContractD, with the
same bare Wilson normalization as the fine conditional law.
-/

set_option autoImplicit false
noncomputable section
namespace Disk
open MeasureTheory Filter TwistedSlab
open scoped Topology

/-- A common tolerance q for truncation, typicality, coupling and gas. -/
def error (q : ℝ) : ℝ :=
  q + max (1 - Real.exp (-2 * q) * (1 - q)) (Real.exp (2 * q) * (1 + q + q) - 1)

lemma small_error {η : ℝ} (hη : 0 < η) : ∃ q : ℝ, 0 < q ∧ 15 * error q < η := by
  have hc : Continuous (fun q => 15 * error q) := by
    unfold error
    fun_prop
  have hlim : Tendsto (fun q => 15 * error q) (𝓝[>] (0:ℝ)) (𝓝 (0:ℝ)) := by
    simpa [error] using (hc.tendsto 0).mono_left (nhdsWithin_le_nhds
      (s := Set.Ioi (0 : ℝ)))
  have hp : ∀ᶠ q : ℝ in 𝓝[>] (0:ℝ), 0 < q := self_mem_nhdsWithin
  exact (hp.and (hlim.eventually (gt_mem_nhds hη))).exists

lemma moment_error {p m q a g : ℝ} (hp : 0 < p) (hg : g ≤ q)
    (hc : |a - p⁻¹ * m| ≤ q)
    (h₁ : p * (Real.exp (-2 * q) * (1 - q)) ≤ m)
    (h₂ : m ≤ p * (Real.exp (2 * q) * (1 + q + g))) :
    |a - 1| ≤ error q := by
  have hlo := (le_inv_mul_iff₀ hp).mpr h₁
  have hhi : p⁻¹ * m ≤ Real.exp (2 * q) * (1 + q + q) :=
    ((inv_mul_le_iff₀ hp).mpr h₂).trans
      (mul_le_mul_of_nonneg_left (add_le_add le_rfl hg) (Real.exp_pos _).le)
  unfold error
  apply abs_le.mpr
  constructor
  · linarith [(abs_le.mp hc).1, le_max_left (1 - Real.exp (-2 * q) * (1 - q))
      (Real.exp (2 * q) * (1 + q + q) - 1)]
  · linarith [(abs_le.mp hc).2, le_max_right (1 - Real.exp (-2 * q) * (1 - q))
      (Real.exp (2 * q) * (1 + q + q) - 1)]

/-- Exterior spaces may vary with the set of marked tiles.
The time-J trial and these auxiliary spaces belong to the same cutoff. -/
structure Spaces where
  Y : Type
  V : Type
  X : Type
  Ω : Type
  Flag : Type
  R : Mark → Type
  mv : MeasurableSpace V
  ml : MeasurableSpace (Local Y V)
  mx : MeasurableSpace X
  mw : MeasurableSpace Ω
  mr : ∀ E, MeasurableSpace (R E)

attribute [local instance] Trial.measurable Spaces.mv Spaces.ml Spaces.mx Spaces.mw Spaces.mr

/-- No limit, gas smallness, cancellation or small marked moments are
assumed here. The geometric inputs refer to the unmodified action and
a uniform family of cores, collars and local frames. -/
structure Model (s : Spaces) (T : Trial) (B Z q : ℝ) where
  fineProb : IsProbabilityMeasure T.ν
  core : Core s.Y s.V
  ε₀ : ℝ
  fill : core.Filling B 81 ε₀
  K : T.View → Measure (Local s.Y s.V)
  allowed : T.allowed (lift core K)
  fineInt : ∀ E, Integrable (prodOn (marked T.W T.project (lift core K)) E) T.ν
  ν : Measure s.Ω
  law : IsProbabilityMeasure ν
  x : s.Ω → s.X
  coord : Tile → s.X → Local s.Y s.V
  SJ : Bool → Set s.Ω
  Sh : Bool → Set s.Ω
  p : ℝ
  hp : 0 < p
  fineProbRef : ν.real (SJ false) = p
  history : History core T.ν ν T.W T.project K coord x SJ Z p
  disagreement : ℝ
  coupling : Disagreement ν SJ Sh disagreement
  loss : Real.exp (184 * 81 * B) * disagreement ≤ p * q
  dx : Measure s.X
  S : Bool → Set s.X
  bad : s.X → s.Flag
  empty : s.Flag
  act : s.X → ℝ
  cut : s.X → ℝ
  gas : s.X → ℝ
  sharp : s.Flag → ℝ
  trunc : ∀ z, |act z - cut z| ≤ q
  envelope : Envelope bad empty gas sharp
  charts : ∀ E, Charts core dx S coord cut bad E (s.R E)
  regular : ∀ E, Regular core dx coord act cut gas bad empty sharp E
  probeInt : ∀ E, Integrable (probe core coord x E) ν
  coarse : ∀ E, (∫ ω in Sh (parity E), probe core coord x E ω ∂ν) =
    ∫ z in S (parity E), physical core coord act E true gas z ∂dx
  reference : ∀ E, E ≠ ∅ →
    Reference core dx S coord act bad empty sharp E p q T.gasError

namespace Model
variable {s : Spaces} {T : Trial} {B Z q : ℝ} (M : Model s T B Z q)

def f := lift M.core M.K

lemma capped : T.Capped M.f (price B) :=
  ⟨M.allowed, fun i u => lift_bounds M.fill M.K M.history.law M.history.meas (T.project i u)⟩

lemma one_moment (hg : T.gasError ≤ q) (E : Mark) (hne : E ≠ ∅) :
    |moment T.ν (marked T.W T.project M.f) E - 1| ≤ error q := by
  letI : IsProbabilityMeasure M.ν := M.law
  obtain ⟨h₁,h₂⟩ := physical_bounds M.fill (M.charts E) M.trunc M.envelope
    (M.regular E) (M.reference E hne)
  apply moment_error M.hp hg _ h₁ h₂
  unfold f
  rw [M.history.fine M.hp E (M.fineInt E) (M.probeInt E), ← M.coarse E,
    ← mul_sub, abs_mul, abs_of_pos (inv_pos.mpr M.hp)]
  apply (inv_mul_le_iff₀ M.hp).mpr
  exact (change_sector M.coupling (parity E) (M.probeInt E)
    (probe_bound M.fill M.coord M.x E) (Real.exp_pos _).le).trans M.loss

theorem four_bound (hg : T.gasError ≤ q) : |T.four M.f| ≤ 15 * error q := by
  letI : IsProbabilityMeasure T.ν := M.fineProb
  exact sixteen T.ν _ M.fineInt (M.one_moment hg)

end Model

/-- The factor on the bare integral is exactly Z^81. -/
lemma normalized {T : Trial} {N : ℕ} {S : Tension.Sectors} {f : T.View → ℝ}
    {B : ℝ} (bands : Tension.Bands S N 81 (price B)) (hN : 1 ≤ N)
    (h : bands.Q N N = T.four f * S.Z N N ^ 81) :
    T.four f = bands.Q N N / S.Z N N ^ 81 ∧ 0 ≤ T.four f := by
  have hZ : 0 < S.Z N N := add_pos (S.even.Y_pos hN hN) (S.odd.Y_pos hN hN)
  have he : T.four f = bands.Q N N / S.Z N N ^ 81 :=
    (eq_div_iff (pow_pos hZ 81).ne').mpr h.symm
  refine ⟨he, ?_⟩
  rw [he]
  exact div_nonneg ((bands.other N le_rfl).nonneg le_rfl) (pow_pos hZ _).le

/-- Remaining input for the selected history at every sufficiently large
B and every requested accuracy. No gas-smallness assumption is used to
construct the observable. Its uniform cap comes from the filling. -/
def Realized (a : Family) : Prop :=
  ∀ q : ℝ, 0 < q → ∀ᶠ B : ℝ in atTop, ∀ r, a B r → ∀ j, r.J₀ ≤ j →
    1 ≤ r.N j ∧ ∃ s : Spaces, Nonempty (Model s (r.trial j) B
      (YM.Copies.boxZ (r.β j) (r.N j) false (r.N j) (r.N j)) q)

theorem contractB (a : Family) (h : Realized a) (d : ContractD a) : ContractB a := by
  intro η hη
  obtain ⟨q,hq,hs⟩ := small_error hη
  refine ⟨q,hq,?_⟩
  unfold ContractD at d
  filter_upwards [h q hq, d] with B hB hD
  intro r hr j hj hg
  obtain ⟨hN, s, ⟨M⟩⟩ := hB r hr j hj
  obtain ⟨S,_,bands,eq⟩ := hD r hr j hj M.f M.capped
  exact ⟨M.f, M.capped, (normalized bands hN eq).2,
    ((le_abs_self _).trans (M.four_bound hg)).trans hs.le⟩

#print axioms contractB

end Disk
