import NuitCoupeAvant

/-!
Preserve all cutoffs, including the unshifted origin of a calibrated run.
The prefix can use a very small constant. Its length is fixed before j varies.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open Filter
open scoped Topology
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

def CenterAll : Prop :=
  ∀ (β : ℝ) (N : ℕ), 0 < β → 1 ≤ N →
    ∃ S, WilsonTraces N β S ∧ ∃ q : ℝ, 0 < q ∧ q < 1 ∧
      ∀ M t : ℕ, 1 ≤ M → 1 ≤ t → S.odd.Y M t ≤ q ^ (M*t) * S.even.Y M t

def Covered (r : Run) (B : ℝ) (d : ℕ) (j : ℕ) (c : ℝ) : Prop :=
  let N := r.N j
  ∃ (S : Tension.Sectors) (σ : ℝ),
    WilsonTraces N (r.β j) S ∧ HasTension S σ ∧ c ≤ (N:ℝ)^2 * σ ∧
    (r.J₀ ≤ j → rate B / (2 * (d:ℝ)^2) ≤ (N:ℝ)^2 * σ) ∧
    ∀ M : ℕ, 9*N ≤ M →
      EvenGap S M (Real.log 2 / (3*(N:ℝ))) ∧ FullGap S M (c / (N:ℝ)) ∧
      (r.J₀ ≤ j → rate B * (M:ℝ) / (2 * (d:ℝ)^2 * (N:ℝ)^2) ≤ S.gap M)

theorem covered_mono {r : Run} {B : ℝ} {d j : ℕ} {u v : ℝ}
    (huv : u ≤ v) (hv : Covered r B d j v) : Covered r B d j u := by
  obtain ⟨S,σ,hw,ht,hσ,hτ,h⟩ := hv
  refine ⟨S,σ,hw,ht,huv.trans hσ,hτ,fun M hm => ?_⟩
  have he := div_le_div_of_nonneg_right huv (Nat.cast_nonneg (α := ℝ) (r.N j))
  obtain ⟨hp,⟨heven,hodd⟩,hl⟩ := h M hm
  exact ⟨hp,⟨fun i => (heven i).trans (Real.exp_le_exp.mpr (neg_le_neg he)),
    he.trans hodd⟩,hl⟩

theorem cover_prefix {r : Run} {B : ℝ} {d : ℕ} (h : CenterAll)
    (hj : ∀ j, 1 ≤ r.N j ∧ 0 < r.β j)
    (seed : ∀ j S, WilsonTraces (r.N j) (r.β j) S → ∃ H, Seed S (r.N j) H)
    (j : ℕ) (hl : j < r.J₀) : ∃ c : ℝ, 0 < c ∧ Covered r B d j c := by
  obtain ⟨hn,hb⟩ := hj j
  obtain ⟨S,hs,q,hq,hq',hu⟩ := h _ _ hb hn
  obtain ⟨H,hseed⟩ := seed j S hs
  have hp : 0 < -Real.log q := neg_pos.mpr (Real.log_neg hq hq')
  have hr := center_result hn hseed hq hu
  obtain ⟨σ,ht,hσ,hG⟩ := uniform hn (by decide : 0 < (1:ℕ)) (by positivity) hr
  have ht2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  refine ⟨min (Real.log 2/3) (2 * (r.N j:ℝ)^2 * (-Real.log q)/(2*((1:ℕ):ℝ)^2)),
    lt_min (by positivity) (by positivity),S,σ,hs,ht,(min_le_right _ _).trans hσ,
    fun h => (hl.not_ge h).elim,fun M hm => ?_⟩
  exact ⟨(hG M hm).1,(hG M hm).2.1,fun h => (hl.not_ge h).elim⟩

theorem finite_cover {r : Run} {B : ℝ} {d : ℕ}
    (hf : ∀ j < r.J₀, ∃ c : ℝ, 0 < c ∧ Covered r B d j c)
    {c : ℝ} (hc : 0 < c) (ht : ∀ j, r.J₀ ≤ j → Covered r B d j c) :
    ∃ w : ℝ, 0 < w ∧ ∀ j, Covered r B d j w := by
  have hi (n : ℕ) (hn : n ≤ r.J₀) :
      ∃ w : ℝ, 0 < w ∧ w ≤ c ∧ ∀ j < n, Covered r B d j w := by
    induction n with
    | zero => exact ⟨c,hc,le_rfl,fun _ hj => (Nat.not_lt_zero _ hj).elim⟩
    | succ n ih =>
      obtain ⟨w,hw,hc',h⟩ := ih (by omega)
      obtain ⟨v,hv,hv'⟩ := hf n hn
      refine ⟨min w v, lt_min hw hv, (min_le_left _ _).trans hc',fun j hj => ?_⟩
      rcases Nat.lt_succ_iff.mp hj |>.eq_or_lt with he|hl
      · subst j
        exact covered_mono (min_le_right _ _) hv'
      exact covered_mono (min_le_left _ _) (h j hl)
  obtain ⟨w,hw,hc',h⟩ := hi r.J₀ le_rfl
  refine ⟨w,hw,fun j => ?_⟩
  rcases le_or_gt r.J₀ j with hu|hu
  · exact covered_mono hc' (ht j hu)
  exact h j hu

#print axioms cover_prefix
#print axioms finite_cover
end TwistedSlab
