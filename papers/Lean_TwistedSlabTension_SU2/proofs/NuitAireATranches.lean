import NuitAireAPas

/-! Disintegrate the full Wilson field into the slice variables and the
ascending links. The cyclic shift starts after the physical seam. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 960000
set_option maxRecDepth 4096

variable {N M t : ℕ} [NeZero t]

def tick (t : ℕ) [NeZero t] : Fin t ≃ ZMod t :=
  (ZMod.finEquiv t).toEquiv.trans (Equiv.addRight 1)

lemma tick_val (i : Fin t) : tick t i = ((i.val+1 : ℕ) : ZMod t) := by
  change ZMod.finEquiv t i + 1 = _
  rw [Nat.cast_add,Nat.cast_one]
  refine congrArg (· + (1:ZMod t)) (ZMod.val_injective t ?_)
  rw [ZMod.val_natCast_of_lt i.isLt]
  cases t with
  | zero => omega
  | succ t => rfl

lemma tick_zero (i : Fin t) : tick t i = 0 ↔ i.val = t-1 := by
  rw [tick_val]
  constructor
  · intro h
    by_contra hn
    have := congrArg ZMod.val h
    rw [ZMod.val_natCast_of_lt (by omega : i.val + 1 < t), ZMod.val_zero] at this
    omega
  · intro h
    rw [show i.val+1 = t by omega,ZMod.natCast_self]

lemma tick_next (i : Fin t) : tick t (finRotate t i) = tick t i + 1 := by
  change ZMod.finEquiv t (finRotate t i) + 1 = ZMod.finEquiv t i + 1 + 1
  rw [finRotate_apply,map_add,map_one]

def pack (U : Field N M t) : Pair N M t :=
  (fun i => tranche U (tick t i),fun i => montant U (tick t i))

variable [NeZero N] [NeZero M]

instance sides_ne (i : Fin 4) : NeZero (sides N M t i) :=
  sides_pos (NeZero.pos N) (NeZero.pos M) (NeZero.pos t) i

def law (N M t : ℕ) [NeZero N] [NeZero M] [NeZero t] : Measure (Field N M t) :=
  Measure.pi fun _ => haarP S.El

instance law_prob : IsProbabilityMeasure (law N M t) := by unfold law; infer_instance

lemma pack_preserves : MeasurePreserving pack (law N M t) (vol N M t) := by
  have he := (measurePreserving_piCongrLeft (α := fun _ => Slice N M)
    (fun _ => μ N M) (tick t)).symm
  have hf := (measurePreserving_piCongrLeft (α := fun _ => Up N M)
    (fun _ => ν N M) (tick t)).symm
  exact (he.prod hf).comp (mesure_tranches (haarP S.El) (sides N M t))

def seam (r : Bool) (i : Fin t) (Y : Slice N M) : Slice N M :=
  if i.val = t-1 ∧ r then T Y else Y

def bare (β : ℝ) (r : Bool) (b : Pair N M t) :=
  ∏ i : Fin t, step β (b.1 i) (b.2 i) (seam r i (b.1 (finRotate t i)))

lemma dens_pack (β : ℝ) (r : Bool) (U : Field N M t) :
    dens (wt β) negOne (flux r) U = bare β r (pack U) := by
  let mask : Fin 3 → Bool := if r then twist else fun _ => false
  have hk : ∀ i, flux r 0 (Fin.succ i) = mask i := by
    unfold mask
    cases r <;> decide
  have hw : ∀ i j, flux r (Fin.succ i) (Fin.succ j) = wall i j := by
    cases r <;> decide
  refine (dens_cycle (N := sides N M t) (wt_poids β).pos negOne_comm hk hw U).trans ?_
  symm
  refine Fintype.prod_equiv (tick t) _ _ fun i => ?_
  have hb (Y : Slice N M) : seam r i Y = bord negOne mask (tick t i) Y := by
    unfold seam bord
    simp only [tick_zero]
    cases r
    · simp [mask,torsion_nulle]
    · simp only [mask,if_true,and_true,T]
  simp only [pack,step,tick_next,hb] <;> rfl

end Area.Wilson
