import NuitHistoirePlacement

/-!
The link numbering in the copy chart moves the Wilson seam from -1 to
zero. Ray endpoints and reflected sources receive the same translation.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Disk.Wilson
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {E : Mark}

lemma pivot_half {N : ℕ} [NeZero N] (hn : 12000 < N) (r : Bool) :
    half (if r then -((N/4 : ℕ) : ZMod N) else ((N/4+1 : ℕ) : ZMod N)) = r := by
  cases r
  · simp only [Bool.false_eq_true,if_false,half,ZMod.val_natCast_of_lt (by omega : N/4+1 < N),
      decide_eq_false_iff_not]
    omega
  · simp only [if_true,half,neg_val_nat (by omega : 0 < N/4) (by omega : N/4 ≤ N)]
    exact decide_eq_true (by omega)

lemma pivot_quad (hn : 12000 < n.val) (i : Tile) :
    quadrant (midpoint n i) = (rev i 0,rev i 1) :=
  Prod.ext (pivot_half hn _) (pivot_half hn _)

lemma pivot_inj (hn : 12000 < n.val) : Injective (quadrant ∘ midpoint n) := by
  have he : Injective (fun i : Tile => (rev i 0,rev i 1)) := by
    change ∀ ⦃i j : Tile⦄, (rev i 0,rev i 1) = (rev j 0,rev j 1) → i = j
    decide
  intro i j h
  exact he (by simpa only [comp_apply,pivot_quad hn] using h)

lemma high_val {N : ℕ} [NeZero N] (x : ZMod N) (hx : 1 < x.val) :
    (-x+1).val = N-(x.val-1) := by
  have hn := ZMod.val_lt x
  have he : -x + 1 = -((x.val-1 : ℕ) : ZMod N) := by
    rw [Nat.cast_sub (by omega),ZMod.natCast_zmod_val,Nat.cast_one,neg_sub]
    abel
  rw [he,neg_val_nat (by omega) (by omega)]

lemma low_val {N : ℕ} [NeZero N] (x : ZMod N) (hx : x.val + 1 < N) :
    (x+1).val = x.val+1 := by
  rw [show x+1 = ((x.val+1 : ℕ) : ZMod N) by simp,ZMod.val_natCast_of_lt hx]

lemma source_half {N : ℕ} [NeZero N] (x : ZMod N) (hx : 1 < x.val)
    (ht : 2*(x.val+1) < N) (r : Bool) :
    ((if r then -x else x) + 1) ≠ 0 ∧ half ((if r then -x else x) + 1) = r := by
  cases r <;> simp only [Bool.false_eq_true,if_false,if_true,ne_eq,← ZMod.val_eq_zero,
    half,low_val x (by omega),high_val x hx,decide_eq_false_iff_not,decide_eq_true_eq] <;> omega

lemma ray_interval {N : ℕ} [NeZero N] (x : ZMod N) (hx : 1 < x.val)
    (ht : 2*(x.val+1) < N) (r : Bool) :
    interval ((if r then -x else x)+1)
      (if r then -((N/4 : ℕ) : ZMod N) else ((N/4+1 : ℕ) : ZMod N)) +
      (if r then 1 else 0) = interval (x+1) ((N/4+1 : ℕ) : ZMod N) := by
  cases r
  · simp
  simp only [if_true,interval,high_val x hx,low_val x (by omega),
    neg_val_nat (by omega : 0 < N/4) (by omega : N/4 ≤ N),
    ZMod.val_natCast_of_lt (by omega : N/4+1 < N)]
  split_ifs <;> first | decide | omega

lemma body_bounds (hn : 12000 < n.val) {x : Site n} (hx : x ∈ body n) (d : Axis)
    (hd : d = 0 ∨ d = 1) :
    1 < (x (axesPerm d)).val ∧ 2*((x (axesPerm d)).val+1) < n.val := by
  have h := hx d hd
  change 2*n.val ≤ 4000*(x (axesPerm d)).val ∧ 4000*(x (axesPerm d)).val ≤ 1998*n.val at h
  have key (a b : ℕ) (hb : 12000 < b) (h : 2*b ≤ 4000*a ∧ 4000*a ≤ 1998*b) : 1 < a ∧ 2*(a+1) < b := by omega
  exact key _ _ hn h

lemma index_coord (e : Bond n) (d : Axis) : ((index e).1 d).val = (e.1 (axesPerm d) + 1).val :=
  Carre.toSite_coordinate (Carre.cube_sides n.val) _ _

lemma index_zero (e : Bond n) : (index e).1 0 = (e.1 (axesPerm 0) + 1 : Per n) :=
  ZMod.val_injective n.val (index_coord e 0)

lemma index_one (e : Bond n) : (index e).1 1 = (e.1 (axesPerm 1) + 1 : Per n) :=
  ZMod.val_injective n.val (index_coord e 1)

lemma index_half (hn : 12000 < n.val) (i : Tile) (e : Bond n) (he : e ∈ interior n)
    (d : Axis) (hd : d = 0 ∨ d = 1) :
    (index (reflectBond i e)).1 d ≠ 0 ∧ half ((index (reflectBond i e)).1 d) = rev i d := by
  obtain ⟨x,hx,he⟩ := source_body i e he
  have h := body_bounds hn hx d hd
  rcases hd with rfl|rfl
  · rw [index_zero,he]
    simp only [Carre.mirror,Signed.act,Equiv.refl_symm,Equiv.refl_apply,Equiv.symm_apply_apply]
    exact source_half _ h.1 h.2 _
  · rw [index_one,he]
    simp only [Carre.mirror,Signed.act,Equiv.refl_symm,Equiv.refl_apply,Equiv.symm_apply_apply]
    exact source_half _ h.1 h.2 _

lemma reflect_axis (i : Tile) (e : Bond n) : (reflectBond i e).2 = e.2 := by
  unfold reflectBond sendEdge Step.used
  split <;> rfl

lemma reflect_src (i : Tile) (e : Bond n) :
    (reflectBond i e).1 =
      if reverse i e then (Carre.mirror i).act e.1 - step e.2 else (Carre.mirror i).act e.1 := by
  simp [reflectBond,sendEdge,Step.used,posDir,Step.rotate,affine,reverse,Carre.mirror]
  split <;> rfl

lemma on_ray (hn : 12000 < n.val) (i : Tile) (e : Bond n) (he : e ∈ interior n) :
    cross i (reflectBond i e) =
      if (index e).2 = 1 then interval ((index e).1 0) ((n.val/4+1 : ℕ) : Per n) *
        delta ((index e).1 1) ((n.val/4+1 : ℕ) : Per n) else 0 := by
  have hz := (index_half hn i e he 0 (Or.inl rfl)).1
  have hd : (index (reflectBond i e)).2 = (index e).2 :=
    congrArg axesPerm.symm (reflect_axis i e)
  by_cases hk : (index e).2 = 1
  · have hh : e.2 = axesPerm 1 := (axesPerm.symm_apply_eq).mp hk
    have hu : half (midpoint n i).1 = rev i 0 := congrArg Prod.fst (pivot_quad hn i)
    have h₀ : (index (reflectBond i e)).1 0 =
        ((if rev i 0 then -e.1 (axesPerm 0) else e.1 (axesPerm 0)) + 1 : Per n) := by
      rw [index_zero,reflect_src]
      split <;> simp [hh,step_apply,Carre.mirror,Signed.act]
    have h₁ : (index (reflectBond i e)).1 1 =
        if rev i 1 then -e.1 (axesPerm 1) else (e.1 (axesPerm 1) + 1 : Per n) := by
      rw [index_one,reflect_src]
      cases hr : rev i 1 <;> simp [hh,step_apply,Carre.mirror,Signed.act,reverse,hr]
    have heq : delta ((index (reflectBond i e)).1 1) (midpoint n i).2 =
        delta ((index e).1 1) ((n.val/4+1 : ℕ) : Per n) := by
      rw [h₁,index_one]
      change delta (if rev i 1 then -e.1 (axesPerm 1) else e.1 (axesPerm 1) + 1)
        (if rev i 1 then -((n.val/4 : ℕ) : Per n) else ((n.val/4+1 : ℕ) : Per n)) = _
      cases hr : rev i 1 <;> simp [delta]
    simp only [cross,outgoing,ray,along,hd,hk,show (1 : Axis) ≠ 0 by decide,
      if_false,if_true,true_and,hu,heq,h₀]
    have h := body_bounds hn he.1 0 (Or.inl rfl)
    rw [show (if rev i 0 then delta ((index e).1 1) ((n.val/4+1 : ℕ) : Per n) else 0) =
      (if rev i 0 then (1 : Bit) else 0) * delta ((index e).1 1) ((n.val/4+1 : ℕ) : Per n)
      by split <;> simp,← add_mul]
    rw [index_zero]
    exact congrArg (· * _) (ray_interval _ h.1 h.2 (rev i 0))
  · simp [cross,outgoing,ray,along,hd,hk,delta]
    exact fun _ hh => (hz hh).elim

lemma reflect_zero (e : Bond n) : reflectBond 0 e = e := by
  have hs : Carre.mirror 0 = 1 := by
    have h : (fun d => rev 0 (axesPerm.symm d)) = (fun _ => false) := by
      funext d; fin_cases d <;> decide
    unfold Carre.mirror
    rw [h]
    rfl
  simp [reflectBond,hs,sendEdge,Step.used,posDir,affine]

lemma ray_agrees (hn : 12000 < n.val) (i : ↥E) (e : Bond n) (he : e ∈ interior n) :
    rays (midpoint n) E (index (reflectBond i.val e)) = cross 0 e := by
  have h0 := index_half hn i.val e he 0 (Or.inl rfl)
  have h1 := index_half hn i.val e he 1 (Or.inr rfl)
  have hp := pivot_quad hn i.val
  refine (rays_on_tile _ _ (pivot_inj hn).injOn i.property (index (reflectBond i.val e)).1
    (index (reflectBond i.val e)).2 h0.1 ((Prod.ext h0.2 h1.2).trans hp.symm)).trans ?_
  exact (on_ray hn i.val e he).trans (by simpa only [reflect_zero] using (on_ray hn 0 e he).symm)

#print axioms ray_agrees
end Disk.Engine.Patch81
