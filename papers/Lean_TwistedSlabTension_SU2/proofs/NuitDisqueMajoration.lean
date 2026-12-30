import NuitDisquePlaquettes
import NuitDisqueCompact

/-!
Pointwise eventual estimates. The constants are chosen before the
accuracy of the leading term is specified.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Model
open Filter Set
open scoped Topology
set_option maxHeartbeats 850000

structure Bounds (M : Model Space) (c : Space → ℝ) (K : ℝ) (y : Space) (d : ℝ) : Prop where
  link : ∀ i, ‖(M.link y (direction i) d : Q) - 1‖ ≤ K*d
  lead : ∀ p : Orient, ‖(M.cell y d p).lead‖ ≤ K
  small : ∀ p : Orient, (M.cell y d p).cost ≤ K^2
  positive : ∀ p : Orient, 0 < (M.cell y d p).area
  sum : (∑ p : Orient, (M.cell y d p).cost) ≤ c y + 0.001

variable {M : Model Space} {c : Space → ℝ} {K : ℝ} {x : Space}

lemma Bounds.mono {K' d : ℝ} (h : M.Bounds c K x d)
    (hp : 0 ≤ d) (hk : K ≤ K') (he : 0 ≤ K) : M.Bounds c K' x d :=
  ⟨fun i => (h.link i).trans (mul_le_mul_of_nonneg_right hk hp),
    fun p => (h.lead p).trans hk, fun p => (h.small p).trans (by gcongr),
    h.positive,h.sum⟩

lemma limits {r : Fin 4 → ℝ} {q : Fin 4 → Q}
    (h : ∀ i, M.Jet x (direction i) (r i) (q i)) (p : Orient) :
    Sample.Limit (zoom x) (fun u => M.cell u.1 u.2 p) (M.f x)
      (r p.val.1) (r p.val.2) (q p.val.1) (q p.val.2) :=
  (h _).square (zoom_fst x) (zoom_snd x) ((zoom_pos x).mono fun _ hp => hp.ne') (h _)

lemma uniform_finite {ι : Type*} [Finite ι] {g : ι → Space × ℝ → ℝ} {G : ι → ℝ}
    (h : ∀ i, Tendsto (g i) (zoom x) (𝓝 (G i))) :
    ∃ B : ℝ, 1 ≤ B ∧ ∀ᶠ u in zoom x, ∀ i, g i u ≤ B := by
  obtain ⟨b,hb⟩ := (Set.finite_range G).bddAbove
  refine ⟨max 1 (b+1),le_max_left _ _,eventually_all.mpr fun i => ?_⟩
  have he : G i < max 1 (b+1) :=
    (lt_add_of_le_of_pos (hb (Set.mem_range_self i)) one_pos).trans_le (le_max_right _ _)
  exact ((h i).eventually (gt_mem_nhds he)).mono fun _ hp => hp.le

lemma Regular.bound (h : M.Regular c x) :
    ∃ K : ℝ, 1 ≤ K ∧ ∀ᶠ u in zoom x, M.Bounds c K u.1 u.2 := by
  obtain ⟨r,q,hj,he⟩ := h.jets
  have hlim := limits hj
  obtain ⟨A,hA,h₁⟩ := uniform_finite (fun i => (hj i).first
    (zoom_fst x) (zoom_snd x) ((zoom_pos x).mono fun _ hp => hp.ne'))
  obtain ⟨B,hB,h₂⟩ := uniform_finite (fun p => (hlim p).lead₀.norm)
  obtain ⟨C,hC,h₃⟩ := uniform_finite (fun p => (hlim p).cost₀)
  let K := 2*A+B+C
  have hk : 1 ≤ K := by unfold K; linarith
  have hp : ∀ᶠ u in zoom x, ∀ p, 0 < (M.cell u.1 u.2 p).area :=
    eventually_all.mpr fun p => (hlim p).area₀.eventually (lt_mem_nhds one_pos)
  have hs : Tendsto (fun u : Space × ℝ => ∑ p, (M.cell u.1 u.2 p).cost)
      (zoom x) (𝓝 (c x)) := by
    rw [← he]
    exact tendsto_finsetSum _ (fun p _ => (hlim p).cost₀)
  have hu := (hs.sub (h.continuous.tendsto.comp (zoom_fst x))).eventually
    (gt_mem_nhds (show c x - c x < 0.001 by norm_num))
  refine ⟨K,hk,?_⟩
  filter_upwards [zoom_pos x,h₁,h₂,h₃,hp,hu] with u hd ha hb hc hv ht
  refine ⟨fun i => (M.link_le _ _ hd).trans
    (mul_le_mul_of_nonneg_right ?_ hd.le),fun p => (hb p).trans ?_,
    fun p => (hc p).trans ?_,hv,?_⟩
  · have := ha i
    unfold K
    linarith
  · unfold K; linarith
  · have hh : C ≤ K := by unfold K; linarith
    nlinarith
  · simp only [Function.comp_apply] at ht
    linarith only [ht]

#print axioms Regular.bound
end Disk.Quat.Model
