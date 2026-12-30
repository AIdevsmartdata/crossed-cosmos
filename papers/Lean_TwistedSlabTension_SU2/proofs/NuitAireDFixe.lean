import NuitAireAInvariance

/-!
For each fixed spatial section the negative projected kernel is strictly
dominated by the positive one. The constant may deteriorate with M,N,β.
This suffices because the limit in time is taken first.
-/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open PlanLean2 YM.Copies MeasureTheory
set_option maxHeartbeats 550000
variable {N M t : ℕ} [NeZero N] [NeZero M]

lemma step_pos (β : ℝ) (X : Slice N M) (H : Up N M) (Y : Slice N M) :
    0 < step β X H Y := by
  unfold step pas
  refine mul_pos (mul_pos (Real.sqrt_pos.mpr (dens_pos (wt_poids β).pos _ _ _))
    (Real.sqrt_pos.mpr (dens_pos (wt_poids β).pos _ _ _))) ?_
  unfold entre
  exact Finset.prod_pos fun _ _ => Finset.prod_pos fun _ _ => (wt_poids β).pos _

lemma p_strict (β : ℝ) (X : Slice N M) (H : Up N M) (Y : Slice N M) :
    |p β (-1) X H Y| < p β 1 X H Y := by
  rw [p,p,abs_lt]
  constructor <;> linarith only [step_pos β X H Y,step_pos β X H (T Y)]

lemma p_positive (β : ℝ) (X : Slice N M) (H : Up N M) (Y : Slice N M) :
    0 < p β 1 X H Y := (abs_nonneg _).trans_lt (p_strict β X H Y)

def Dominates (N M : ℕ) [NeZero N] [NeZero M] (β q : ℝ) : Prop :=
  ∀ (X : Slice N M) (H : Up N M) (Y : Slice N M), |p β (-1) X H Y| ≤ q * p β 1 X H Y

private lemma uniform_ratio {X : Type} [TopologicalSpace X] [CompactSpace X]
    [Nonempty X] {f g : X → ℝ} (hf : Continuous f) (hg : Continuous g)
    (h : ∀ x, |f x| < g x) :
    ∃ q : ℝ, 0 ≤ q ∧ q < 1 ∧ ∀ x, |f x| ≤ q * g x := by
  have hp (x : X) := (abs_nonneg _).trans_lt (h x)
  have hc := hf.abs.div hg (fun x => (hp x).ne')
  obtain ⟨z,_,hz⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hc.continuousOn
  exact ⟨|f z|/g z, div_nonneg (abs_nonneg _) (hp z).le,
    (div_lt_one (hp z)).mpr (h z),fun x => (div_le_iff₀ (hp x)).mp (hz (Set.mem_univ _))⟩

lemma dominates_fixed (N M : ℕ) [NeZero N] [NeZero M] (β : ℝ) :
    ∃ q : ℝ, 0 ≤ q ∧ q < 1 ∧ Dominates N M β q := by
  obtain ⟨q,hq,hl,hr⟩ := uniform_ratio
    (continuous_p (N := N) (M := M) β (-1)) (continuous_p (N := N) (M := M) β 1)
    (fun z => p_strict β z.1.1 z.2 z.1.2)
  exact ⟨q,hq,hl,fun X H Y => hr ((X,Y),H)⟩

lemma Dominates.cycle_abs {β q : ℝ} (h : Dominates N M β q)
    (b : Pair N M t) :
    |cycle β (fun _ => -1) b| ≤ q^t * cycle β (fun _ => 1) b := by
  unfold cycle
  rw [Finset.abs_prod]
  refine (Finset.prod_le_prod (fun _ _ => abs_nonneg _)
    (fun i _ => h (b.1 i) (b.2 i) (b.1 (finRotate t i)))).trans_eq ?_
  rw [Finset.prod_mul_distrib,Finset.prod_const, Finset.card_univ,Fintype.card_fin]

lemma continuous_cycle (β : ℝ) (s : Fin t → ℝ) :
    Continuous (fun b : Pair N M t => cycle β s b) := by
  unfold cycle
  refine continuous_finsetProd _ fun i _ => ?_
  have hc : Continuous fun b : Pair N M t => ((b.1 i,b.1 (finRotate t i)),b.2 i) :=
    (((continuous_apply _).comp continuous_fst).prodMk
      ((continuous_apply _).comp continuous_fst)).prodMk
      ((continuous_apply _).comp continuous_snd)
  simpa only [Function.comp_def] using (continuous_p (N := N) (M := M) β (s i)).comp hc

#print axioms dominates_fixed
#print axioms Dominates.cycle_abs
end Area.Wilson
