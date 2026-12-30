import NuitGazCopiesPile

/-!
Coordinates of a fixed reading window on a temporal path. The orientation
in time changes the order of the sections and the direction of the
temporal links. The other reflection only changes the spatial reading.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns.Bare
open PlanLean2 MeasureTheory Disk Disk.Wilson
open scoped BigOperators
set_option maxHeartbeats 640000
set_option maxRecDepth 4096

variable {N M v k : ℕ}

def spatialRev (b : Bool) (d : Fin 3) : Bool := decide (d = 0) && b
lemma spatialRev_eq : ∀ i d, rev i (Fin.succ d) = spatialRev (rev i 1) d := by decide

def spatialSite (M : ℕ) (b : Bool) (e : Box N) : Site (layout N M) :=
  fun d =>
    let w : ZMod (layout N M d) := (e.val.1 d.succ).val
    if spatialRev b d then -w else w

def readLink (b : Bool) (e : Box N) (a : Fin k)
    (x : X k (layout N M)) (u : U k (layout N M)) : S.El :=
  let y := spatialSite M b e
  Fin.cases (u a y) (fun d => if spatialRev b d then (x a (y - Pi.single d 1,d))⁻¹
    else x a (y,d)) e.val.2

def timeCoord (e : Box N) : ℕ := (e.val.1 0).val

lemma reflect_path (M v : ℕ) (i : Tile) (e : Box N) :
    reflect i (expandSite (sides N M v) e.val.1) =
      siteTemps (N := sides N M v) (if rev i 0 then -(timeCoord e : ZMod v) else timeCoord e)
        (spatialSite M (rev i 1) e) := by
  funext d
  refine Fin.cases ?_ (fun d => ?_) d
  · rw [temps_site]
    rfl
  · rw [espace_site]
    simp only [reflect,spatialRev_eq]
    rfl

lemma site_sub_time {D : Shape} (t : ZMod (D 0)) (s : Site (espace D)) :
    siteTemps (N := D) t s - Pi.single 0 1 = siteTemps (t-1) s := by
  symm
  apply eq_sub_of_add_eq
  rw [pas_temps,sub_add_cancel]

lemma site_sub_space {D : Shape} (t : ZMod (D 0)) (s : Site (espace D)) (d : Fin 3) :
    siteTemps (N := D) t s - Pi.single d.succ 1 = siteTemps t (s - Pi.single d 1) := by
  symm
  apply eq_sub_of_add_eq
  rw [pas_espace,sub_add_cancel]

variable [NeZero v]

def cameraX (r : Bool) (z : Pile k N M v) (n : ℕ) : X k (layout N M) :=
  (z ((tick v).symm (if r then -(n : ZMod v) else n))).1

def cameraU (r : Bool) (z : Pile k N M v) (n : ℕ) : U k (layout N M) :=
  if r then (z ((tick v).symm (-(n : ZMod v)-1))).2⁻¹
  else (z ((tick v).symm n)).2

lemma unpack_t (z : Pile k N M v) (a : Fin k) (t : ZMod v) (s : Site (layout N M)) :
    unpack z a (siteTemps t s,0) = (z ((tick v).symm t)).2 a s := by
  obtain ⟨t,rfl⟩ := (tick v).surjective t
  rw [Equiv.symm_apply_apply]
  exact unpack_time z a t s

lemma unpack_s (z : Pile k N M v) (a : Fin k) (t : ZMod v)
    (s : Site (layout N M)) (d : Fin 3) :
    unpack z a (siteTemps t s,d.succ) = (z ((tick v).symm t)).1 a (s,d) := by
  obtain ⟨t,rfl⟩ := (tick v).surjective t
  rw [Equiv.symm_apply_apply]
  exact unpack_space z a t (s,d)

lemma project_path (z : Pile k N M v) (i : Tile) (a : Fin k) (e : Box N) :
    project N i (unpack z) a e = readLink (rev i 1) e a
      (cameraX (rev i 0) z (timeCoord e)) (cameraU (rev i 0) z (timeCoord e)) := by
  simp only [project,source,reflect_path,readLink]
  generalize e.val.2 = d
  refine Fin.cases ?_ (fun j => ?_) d
  · rw [Fin.cases_zero]
    by_cases h : rev i 0 = true
    · simp only [h, if_true, site_sub_time, cameraU]
      rw [unpack_t]
      rfl
    · simp only [if_neg h, cameraU]
      exact unpack_t z a (timeCoord e) _
  · rw [Fin.cases_succ,spatialRev_eq]
    split
    · rw [site_sub_space, unpack_s]
      rfl
    · exact unpack_s z a _ _ _


lemma tick_nat {n : ℕ} (h : n < v) : tick v ⟨n,h⟩ = (n : ZMod v) := by
  obtain ⟨m,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (NeZero.ne v)
  exact (ZMod.natCast_zmod_val (n := m+1) ⟨n,h⟩).symm

lemma tick_neg (t : Fin v) : tick v (-t) = -tick v t := by
  obtain ⟨m,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (NeZero.ne v)
  rfl

lemma cameraX_fwd (z : Pile k N M v) (n : ℕ) (h : n < v) :
    cameraX false z n = (z ⟨n,h⟩).1 := by
  simp only [cameraX,Bool.false_eq_true,if_false,← tick_nat h,Equiv.symm_apply_apply]

lemma cameraU_fwd (z : Pile k N M v) (n : ℕ) (h : n < v) :
    cameraU false z n = (z ⟨n,h⟩).2 := by
  simp only [cameraU,Bool.false_eq_true,if_false,← tick_nat h,Equiv.symm_apply_apply]

lemma cameraX_bwd (z : Pile k N M v) (n : ℕ) (h : n < v) :
    cameraX true z n = (z (-⟨n,h⟩)).1 := by
  simp only [cameraX,if_true,← tick_nat h,← tick_neg,Equiv.symm_apply_apply]

lemma cameraU_bwd (z : Pile k N M v) (n : ℕ) (h : n + 1 < v) :
    cameraU true z n = (z (-⟨n + 1,h⟩)).2⁻¹ := by
  have he : -(n : ZMod v) - 1 = tick v (-⟨n + 1,h⟩) := by
    rw [tick_neg,tick_nat,Nat.cast_add_one]
    abel
  simp only [cameraU,if_true,he,Equiv.symm_apply_apply]

#print axioms project_path
end YM.Copies.TwoSigns.Bare
