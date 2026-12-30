import NuitHistoireOrigine
import NuitDisqueTirage

/-!
Physical reflection of a coarse disk acts by the oriented Wilson
projection at fine scale. Even for a reflected bond, both base points
are strictly inside the tile. The transverse seams disappear there,
and the two untouched seams are identical in the two sectors.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter Disk Disk.Wilson
open PlanLean2 hiding Site
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192
variable {n : Side} {L : Fin 4 → ℕ}

def toSite (h : cube n.val ∘ axesPerm = L) (y : Site n) : PlanLean2.Site L := by
  subst L
  exact fun d => y (axesPerm d)

def mirror (i : Tile) : Signed := ⟨Equiv.refl _,fun d => rev i (axesPerm.symm d)⟩

lemma toSite_step (h : cube n.val ∘ axesPerm = L) (y : Site n) (d : Axis) :
    toSite h (y+step d) = toSite h y + Pi.single (axesPerm.symm d) 1 := by
  subst L
  funext k
  change y (axesPerm k) + (step d : Site n) (axesPerm k) = y (axesPerm k) + _
  by_cases hk : k = axesPerm.symm d
  · subst k
    simp [step_apply]
    rfl
  · have hs : axesPerm k ≠ d := by
      intro he
      apply hk
      rw [← he,Equiv.symm_apply_apply]
    simp [step_apply,Pi.single_eq_of_ne hk,hs]
    rfl

lemma toSite_sub (h : cube n.val ∘ axesPerm = L) (y : Site n) (d : Axis) :
    toSite h (y-step d) = toSite h y - Pi.single (axesPerm.symm d) 1 := by
  have hh := toSite_step h (y-step d) d
  rw [sub_add_cancel] at hh
  exact eq_sub_of_add_eq hh.symm

lemma toSite_coordinate (h : cube n.val ∘ axesPerm = L) (y : Site n) (d : Axis) :
    (toSite h y d).val = (y (axesPerm d)).val := by
  subst L
  rfl

lemma toSite_mirror (h : cube n.val ∘ axesPerm = L) (y : Site n) (i : Tile) :
    toSite h ((mirror i).act y) = reflect i (toSite h y) := by
  subst L
  funext d
  change (if rev i (axesPerm.symm (axesPerm d)) then -y (axesPerm d)
    else y (axesPerm d)) = (if rev i d then -y (axesPerm d) else y (axesPerm d))
  rw [Equiv.symm_apply_apply]

lemma restore_link (h : cube n.val ∘ axesPerm = L) (U : Lien L → S.El)
    (y : Site n) (d : Axis) :
    restore n h U (y,d) = U (toSite h y,axesPerm.symm d) := by
  subst L
  rfl

def zone (n : Side) : Set (Site n) :=
  {y | inside n.val (toSite (cube_sides n.val) y)}

theorem recenter_fixed (b : Bool) (U : Input n) (y : Site n) (d : Axis) :
    recenter (fixed n b U) (y,d) =
      elt (fun a => U (sheetIndex a) (toSite (cube_sides n.val) y,axesPerm.symm d))
        (if y d = 0 then holo b d else 0) := by
  have hs : seam n (holo b) (y + offset n,d) = if y d = 0 then holo b d else 0 := by
    change (if y d + (-1) = -1 then holo b d else 0) = _
    simp
  change elt (spread b (wires n U) (y + offset n,d)) _ = _
  rw [hs]
  congr 1
  funext a
  have he : (idx (y + offset n,a)).2 = (y : PlanLean2.Site (cube n.val)) := by
    funext j
    change y j + -1 + 1 = y j
    abel
  simp only [spread,eta,el,show (1 : ℤ) ≠ -1 by norm_num,if_false,one_mul,
    linkE_apply,he,wires]
  exact restore_link (cube_sides n.val) (U (sheetIndex a)) y d

private lemma mirror_axis {i : Tile} {d : Axis} (hr : rev i (axesPerm.symm d) = true) :
    d = axesPerm 0 ∨ d = axesPerm 1 := by
  by_cases h : axesPerm.symm d = 0
  · left; rw [← h,Equiv.apply_symm_apply]
  by_cases k : axesPerm.symm d = 1
  · right; rw [← k,Equiv.apply_symm_apply]
  simp [rev,h,k] at hr

private lemma away {y : Site n} (hy : y ∈ zone n) {d : Axis}
    (hd : d = axesPerm 0 ∨ d = axesPerm 1) : y d ≠ 0 := by
  have hx : inside n.val (toSite (cube_sides n.val) y) := hy
  rcases hd with rfl | rfl
  · exact _root_.mt (ZMod.val_eq_zero _).mpr (show 0 < (y (axesPerm 0)).val by
      rw [← toSite_coordinate (cube_sides n.val)]
      exact hx.1).ne'
  · exact _root_.mt (ZMod.val_eq_zero _).mpr (show 0 < (y (axesPerm 1)).val by
      rw [← toSite_coordinate (cube_sides n.val)]
      exact hx.2.2.1).ne'

private lemma same_holo (b : Bool) {y : Site n} (hy : y ∈ zone n) (d : Axis) :
    (if y d = 0 then holo b d else 0) = (if y d = 0 then holo false d else 0) := by
  by_cases hd : d = axesPerm 0
  · rw [if_neg (away hy (Or.inl hd)), if_neg (away hy (Or.inl hd))]
  have he : holo b d = holo false d := by
    fin_cases d <;> first | rfl | exact absurd rfl hd
  rw [he]

private lemma reflect_read (i : Tile) (V : Fine n) (y : Site n) (d : Axis) :
    pull (mirror i) 0 V (y,d) =
      if rev i (axesPerm.symm d) then (V ((mirror i).act y - step d,d))⁻¹
        else V ((mirror i).act y,d) := by
  simp only [pull, posDir,Step.rotate,Step.read,Step.used,affine,add_zero,mirror,
    Equiv.refl_apply,Bool.false_xor]
  split <;> rfl

local instance squarePos (n : Side) : ∀ i, NeZero (Square n.val i) :=
  sides_pos n.property n.property n.property

theorem agrees_project (i : Tile) (b : Bool) (U : Input n) :
    Agrees (zone n) (pull (mirror i) 0 (recenter (fixed n b U)))
      (recenter (fixed n false (Disk.Engine.extend n (project n.val i U)))) := by
  rintro ⟨y,d⟩ hy hy'
  let a := axesPerm.symm d
  let e : Box n.val := ⟨(toSite (cube_sides n.val) y,a),
    hy,by rw [← toSite_step (cube_sides n.val) y d]; exact hy'⟩
  have he (r : Fin 81) : Disk.Engine.extend n (project n.val i U) r e.val =
      if rev i a then (U r (source (Square n.val) i e))⁻¹ else U r (source (Square n.val) i e) := by
    simp only [Disk.Engine.extend, dif_pos e.property]
    rfl
  have hs : expandSite (Square n.val) e.val.1 = e.val.1 := by
    funext j
    exact ZMod.natCast_zmod_val _
  have hx : source (Square n.val) i e =
      (if rev i a then toSite (cube_sides n.val) ((mirror i).act y - step d)
       else toSite (cube_sides n.val) ((mirror i).act y),a) := by
    simp only [source,hs,toSite_sub,toSite_mirror]
    rfl
  rw [reflect_read,recenter_fixed false]
  by_cases hr : rev i a = true
  · have hm : rev i (axesPerm.symm d) = true := hr
    have hdy : y d ≠ 0 := away hy (mirror_axis hm)
    have hdy' : ((mirror i).act y - step d : Site n) d ≠ 0 := by
      have h := away hy' (mirror_axis hm)
      change y d + (step d : Site n) d ≠ 0 at h
      change (if rev i (axesPerm.symm d) then -y d else y d) - (step d : Site n) d ≠ 0
      rw [if_pos hm,show -y d - (step d : Site n) d = -(y d + (step d : Site n) d) by abel]
      exact neg_ne_zero.mpr h
    rw [if_pos hm,recenter_fixed,if_neg hdy',if_neg hdy]
    have hw : (fun r => Disk.Engine.extend n (project n.val i U) (sheetIndex r) e.val) =
        (fun r => U (sheetIndex r) (toSite (cube_sides n.val) ((mirror i).act y - step d),a))⁻¹ := by
      funext r
      rw [he, if_pos hr,hx,if_pos hr]
      rfl
    exact ((map_inv (emb Om) _).symm.trans (congrArg (emb Om) hw.symm))
  · have hm : ¬rev i (axesPerm.symm d) = true := hr
    have hd : (mirror i).act y d = y d := by
      change (if rev i (axesPerm.symm d) then -y d else y d) = y d
      rw [if_neg hm]
    rw [if_neg hm,recenter_fixed,hd,same_holo b hy]
    congr 1
    funext r
    exact (show Disk.Engine.extend n (project n.val i U) (sheetIndex r) e.val = _ from by
      rw [he, if_neg hr,hx,if_neg hr]).symm

#print axioms agrees_project
end YM.Copies.Carre
