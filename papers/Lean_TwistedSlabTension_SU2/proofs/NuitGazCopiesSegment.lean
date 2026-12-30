import NuitGazCopiesCamera
import NuitGazCopiesColonne

/-!
The half-band depends on the N/2 temporal steps with their N/2+1
endpoints. A fixed extension by the identity outside this band is used
only to define its function and to prove measurability and boundedness.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns.Bare
open PlanLean2 MeasureTheory Disk Disk.Wilson
open scoped BigOperators
set_option maxHeartbeats 690000
set_option maxRecDepth 4096

variable {N M v k : ℕ}

abbrev SegmentX (k N M : ℕ) := Fin (N/2+1) → X k (layout N M)
abbrev SegmentU (k N M : ℕ) := Fin (N/2) → U k (layout N M)

def extend (x : SegmentX k N M) (u : SegmentU k N M) : Pile k N M N :=
  fun i => (if h : i.val < N/2+1 then x ⟨i.val,h⟩ else 1,
    if h : i.val < N/2 then u ⟨i.val,h⟩ else 1)

lemma extend_meas :
    Measurable (Function.uncurry (extend (N := N) (M := M) (k := k))) := by
  refine measurable_pi_lambda _ fun i => Measurable.prodMk ?_ ?_
  · by_cases h : i.val < N/2+1
    · simp only [dif_pos h]
      exact (measurable_pi_apply _).comp measurable_fst
    · simp only [dif_neg h]
      exact measurable_const
  · by_cases h : i.val < N/2
    · simp only [dif_pos h]
      exact (measurable_pi_apply _).comp measurable_snd
    · simp only [dif_neg h]
      exact measurable_const

abbrev mirrorTile := (Equiv.swap (0 : Tile) 1).trans (Equiv.swap 2 3)
def mirrorMarks (E : Mark) : Mark := E.map mirrorTile.toEmbedding
def Front (E : Mark) := ∀ i ∈ E, rev i 0 = false
lemma mirror_time : ∀ i, rev (mirrorTile i) 0 = !(rev i 0) := by decide
lemma mirror_space : ∀ i, rev (mirrorTile i) 1 = rev i 1 := by decide

section Stack
variable [NeZero v] [∀ i, NeZero (layout N M i)] [∀ i, NeZero (sides N M v i)]

lemma stack_time (β : ℝ) (t : ZMod v) (m : ZMod M) (z : Pile k N M v) :
    stack β (t,m) (unpack z) =
      columnStep β m (z ((tick v).symm t)).1 (z ((tick v).symm t)).2
        (z ((tick v).symm (t+1))).1 := by
  obtain ⟨t,rfl⟩ := (tick v).surjective t
  rw [← tick_rotate, Equiv.symm_apply_apply, Equiv.symm_apply_apply]
  exact stack_pile β t m z

def midpoint (N M : ℕ) (b : Bool) : ZMod M :=
  if b then -((N/4 : ℕ) : ZMod M) - 1 else ((N/4 : ℕ) : ZMod M)

lemma stack_camera (β : ℝ) (i : Tile) (z : Pile k N M v) :
    stack β (tileCenter N (sides N M v) i) (unpack z) =
      columnStep β (midpoint N M (rev i 1))
        (cameraX (rev i 0) z (N/4)) (cameraU (rev i 0) z (N/4))
        (cameraX (rev i 0) z (N/4+1)) := by
  change stack β (midpoint N v (rev i 0),midpoint N M (rev i 1)) (unpack z) = _
  rw [stack_time]
  cases h : rev i 0
  · simp only [midpoint,cameraX,cameraU,Bool.false_eq_true,if_false,Nat.cast_add_one]
  · simp only [midpoint,cameraX,cameraU,if_true,Nat.cast_add_one,sub_add_cancel]
    rw [show -(((N/4 : ℕ) : ZMod v)+1) = -((N/4 : ℕ) : ZMod v) - 1 by abel,
      columnStep_back]

end Stack

section Segment
variable [NeZero N] [∀ i, NeZero (sides N M N i)]

def markFn (β : ℝ) (f : View N k → ℝ) (E : Mark)
    (x : SegmentX k N M) (u : SegmentU k N M) : ℝ :=
  prodOn (insertion β f) E (unpack (extend x u))

omit [∀ i, NeZero (sides N M N i)] in
lemma extend_X (hN : 4 ≤ N) (x : SegmentX k N M) (u : SegmentU k N M)
    {t : ℕ} (ht : t < N/2+1) : cameraX false (extend x u) t = x ⟨t,ht⟩ := by
  rw [cameraX_fwd _ _ (by omega)]
  exact dif_pos ht

omit [∀ i, NeZero (sides N M N i)] in
lemma extend_U (_hN : 4 ≤ N) (x : SegmentX k N M) (u : SegmentU k N M)
    {t : ℕ} (ht : t < N/2) : cameraU false (extend x u) t = u ⟨t,ht⟩ := by
  rw [cameraU_fwd _ _ (by omega)]
  exact dif_pos ht

lemma markFn_bdd {B : ℝ} (β : ℝ) (f : View N k → ℝ) (E : Mark) (hm : Measurable f)
    (hcap : ∀ a, 0 ≤ f a ∧ f a ≤ B) :
    Measurable (Function.uncurry (markFn (M := M) β f E)) ∧
    ∃ C : ℝ, ∀ x u, |markFn (M := M) β f E x u| ≤ C := by
  let L := sides N M N
  let r : Tile → Field L k → ℝ := insertion β f
  have hr (i : Tile) : Measurable (r i) :=
    ((stack_cont β _).measurable.mul (hm.comp (project_meas N i))).sub_const _
  have hprod : Measurable (prodOn r E) := Finset.measurable_prod _ fun i _ => hr i
  refine ⟨hprod.comp (unpack_measurable.comp extend_meas),?_⟩
  let G := fun U : Field L k => ∏ i ∈ E, (stack β (tileCenter N L i) U * B + 1)
  have hc : Continuous G := continuous_finsetProd _ fun _ _ =>
    ((stack_cont β _).mul continuous_const).add continuous_const
  obtain ⟨C,hC⟩ := (isCompact_range hc).bddAbove
  refine ⟨C,fun x u => ?_⟩
  let U := unpack (extend x u)
  refine le_trans ?_ (hC (Set.mem_range_self U))
  change |prodOn r E U| ≤ _
  rw [prodOn, Finset.abs_prod]
  refine Finset.prod_le_prod (fun _ _ => abs_nonneg _) fun i _ => ?_
  unfold r insertion
  refine (abs_sub _ _).trans ?_
  rw [abs_mul, abs_one, abs_of_pos (stack_pos _ _ _), abs_of_nonneg (hcap _).1]
  exact add_le_add_left (mul_le_mul_of_nonneg_left (hcap _).2 (stack_pos _ _ _).le) _

variable [NeZero v] [∀ i, NeZero (sides N M v i)] [∀ i, NeZero (layout N M i)]

lemma insertion_segment (hN : 4 ≤ N) (he : Even N) (β : ℝ) (f : View N k → ℝ)
    (i j : Tile) (hi : rev i 0 = false) (hj : rev j 1 = rev i 1)
    (z : Pile k N M v) (x : SegmentX k N M) (u : SegmentU k N M)
    (hx : ∀ t : Fin (N/2+1), cameraX (rev j 0) z t.val = x t)
    (hu : ∀ t : Fin (N/2), cameraU (rev j 0) z t.val = u t) :
    insertion β f j (unpack z) = insertion β f i (unpack (extend x u)) := by
  have hx' (t : ℕ) (ht : t < N/2+1) :
      cameraX (rev j 0) z t = cameraX false (extend x u) t :=
    (hx ⟨t,ht⟩).trans (extend_X hN x u ht).symm
  have hu' (t : ℕ) (ht : t < N/2) :
      cameraU (rev j 0) z t = cameraU false (extend x u) t :=
    (hu ⟨t,ht⟩).trans (extend_U hN x u ht).symm
  have hp : project N j (unpack z) = project N i (unpack (extend x u)) := by
    funext a e
    have ht : 2 * timeCoord e < N := e.property.1.2.1
    obtain ⟨w,hw⟩ := he
    rw [project_path,project_path,hj,hi,hx' _ (by omega),hu' _ (by omega)]
  unfold insertion
  rw [hp,stack_camera,stack_camera,hj,hi,hx' _ (by omega),hu' _ (by omega),
    hx' _ (by omega)]

lemma markFn_fwd (hN : 4 ≤ N) (he : Even N) (hv : N ≤ v) (β : ℝ)
    (f : View N k → ℝ) (E : Mark) (hE : Front E) (z : Pile k N M v) :
    prodOn (insertion β f) E (unpack z) =
    markFn β f E (fun t => (z ⟨t.val,by omega⟩).1)
      (fun t => (z ⟨t.val,by omega⟩).2) := by
  refine Finset.prod_congr rfl fun i hi => ?_
  refine insertion_segment hN he β f i i (hE i hi) rfl z _ _ ?_ ?_
  · rw [hE i hi]; exact fun t => cameraX_fwd _ _ _
  · rw [hE i hi]; exact fun t => cameraU_fwd _ _ _

lemma markFn_bwd (hN : 4 ≤ N) (he : Even N) (hv : N ≤ v) (β : ℝ)
    (f : View N k → ℝ) (E : Mark) (hE : Front E) (z : Pile k N M v) :
    prodOn (insertion β f) (mirrorMarks E) (unpack z) =
    markFn β f E (fun t => (z (-⟨t.val,by omega⟩)).1)
      (fun t => (z (-⟨t.val + 1,by omega⟩)).2⁻¹) := by
  unfold prodOn mirrorMarks
  rw [Finset.prod_map]
  refine Finset.prod_congr rfl fun i hi => ?_
  refine insertion_segment hN he β f i (mirrorTile i) (hE i hi) (mirror_space i) z _ _ ?_ ?_
  · rw [mirror_time,hE i hi]; exact fun t => cameraX_bwd _ _ _
  · rw [mirror_time,hE i hi]; exact fun t => cameraU_bwd _ _ _

lemma markFn_pair (hN : 4 ≤ N) (he : Even N) (hv : N ≤ v) (β : ℝ)
    (f : View N k → ℝ) (E : Mark) (hE : Front E) (z : Pile k N M v) :
    prodOn (insertion β f) (E ∪ mirrorMarks E) (unpack z) =
    markFn β f E (fun t => (z ⟨t.val,by omega⟩).1)
      (fun t => (z ⟨t.val,by omega⟩).2) *
    markFn β f E (fun t => (z (-⟨t.val,by omega⟩)).1)
      (fun t => (z (-⟨t.val + 1,by omega⟩)).2⁻¹) := by
  have hd : Disjoint E (mirrorMarks E) := by
    refine Finset.disjoint_left.mpr fun i hi hj => ?_
    obtain ⟨j,hjE,rfl⟩ := Finset.mem_map.mp hj
    have hf : rev (mirrorTile j) 0 = false := hE _ hi
    rw [mirror_time,hE j hjE] at hf
    contradiction
  rw [← markFn_fwd hN he hv β f E hE z, ← markFn_bwd hN he hv β f E hE z]
  exact Finset.prod_union hd

end Segment
#print axioms markFn_bdd
#print axioms markFn_fwd
#print axioms markFn_pair
end YM.Copies.TwoSigns.Bare
