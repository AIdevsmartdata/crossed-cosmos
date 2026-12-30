import NuitDisqueFond

/-!
The link and loop estimates are continuous at a smooth point for the
joint limit of base point and step.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Model
open Filter
open scoped Topology
set_option maxHeartbeats 650000

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {M : Model E} {x u v : E} {ι : Type*} {l : Filter ι} {d : ι → ℝ} {a : ι → E}

structure Jet (M : Model E) (x u : E) (r : ℝ) (q : Q) : Prop where
  smoothF : ContDiffAt ℝ 1 M.f x
  smoothG : ContDiffAt ℝ 1 M.g x
  derivF : HasDerivAt (fun d => M.f (slide x u d)) r 0
  derivG : ∃ w, HasDerivAt (fun d => M.g (slide x u d)) w 0 ∧ star (M.g x) * w = q

variable {r s : ℝ} {p q : Q} (h : M.Jet x u r p)
    (ha : Tendsto a l (𝓝 x)) (hd : Tendsto d l (𝓝 0)) (hne : ∀ᶠ i in l, d i ≠ 0)
include h ha hd hne

lemma Jet.limit :
    Tendsto (fun i => M.connection (a i) u (d i)) l (𝓝 p) := by
  obtain ⟨w,hw,rfl⟩ := h.derivG
  exact ((h.smoothG.continuousAt.tendsto.comp ha).star).mul
    (slope_lim h.smoothG _ hw ha hd hne)

lemma Jet.square (h' : M.Jet x v s q) :
    Sample.Limit l (fun i => M.sample (a i) u v (d i)) (M.f x) r s p q :=
  ⟨hd,h.smoothF.continuousAt.tendsto.comp ha,
    slope_lim h.smoothF _ h.derivF ha hd hne,
    slope_lim h'.smoothF _ h'.derivF ha hd hne,
    h.limit ha hd hne,h'.limit (slide_lim ha _ hd) hd hne,
    h'.limit ha hd hne,h.limit (slide_lim ha _ hd) hd hne⟩

lemma Jet.first :
    Tendsto (fun i => ‖M.f (a i) • M.connection (a i) u (d i)‖) l (𝓝 ‖M.f x • p‖) :=
  ((h.smoothF.continuousAt.tendsto.comp ha).smul (h.limit ha hd hne)).norm

omit h ha hd hne in
lemma link_le (M : Model E) (x u : E) {d : ℝ} (hd : 0 < d) :
    ‖(M.link x u d : Q) - 1‖ ≤ 2 * ‖M.f x • M.connection x u d‖ * d := by
  have he : M.raw x u d = 1 + d • (M.f x • M.connection x u d) := by
    rw [M.raw_eq _ _ hd.ne',edge,mul_smul,smul_comm]
  have hb : ‖M.raw x u d - 1‖ = d * ‖M.f x • M.connection x u d‖ := by
    rw [he,add_sub_cancel_left,norm_smul,Real.norm_of_nonneg hd.le]
  have ht := abs_norm_sub_norm_le (M.raw x u d) 1
  rw [norm_one] at ht
  apply (norm_sub_le_norm_sub_add_norm_sub _ (M.raw x u d) _).trans
  rw [link,norm_diff]
  linarith only [ht,hb]

#print axioms Jet.square
end Disk.Quat.Model
