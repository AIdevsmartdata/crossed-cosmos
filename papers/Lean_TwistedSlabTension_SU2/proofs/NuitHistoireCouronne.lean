import NuitHistoireRayon

/-!
The source of a reflected interior link never meets either long seam.
The untouched axes retain exactly the same finite representative.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {E : Mark}

lemma seam_clear (hn : 12000 < n.val) (b : Bool) (i : Tile) (e : Bond n)
    (he : e ∈ interior n) (d : Axis) (hd : d = 0 ∨ d = 1) (h : e.2 = axesPerm d) :
    YM.Copies.seam n (Carre.holo b) (reflectBond i e) = 0 := by
  have hh := (index_half hn i e he d hd).1
  rw [ne_eq,← ZMod.val_eq_zero,index_coord] at hh
  unfold YM.Copies.seam
  rw [reflect_axis,h,if_neg]
  intro hc
  exact hh (by rw [hc,neg_add_cancel,ZMod.val_zero])

lemma seam_match (hn : 12000 < n.val) (b : Bool) (i : Tile) (e : Bond n)
    (he : e ∈ interior n) :
    YM.Copies.seam n (Carre.holo b) (reflectBond i e) = standard e ∧
      (reverse i e = true → standard e = 0) := by
  obtain ⟨d,hd⟩ := axesPerm.surjective e.2
  by_cases h : d = 0 ∨ d = 1
  · have hs : standard e = 0 := by
      simpa only [standard,reflect_zero] using seam_clear hn false 0 e he d h hd.symm
    exact ⟨(seam_clear hn b i e he d h hd.symm).trans hs.symm,fun _ => hs⟩
  have hr : Disk.Wilson.rev i d = false := by simp [Disk.Wilson.rev,not_or.mp h]
  have hr' : reverse i e = false := by simp [reverse,Carre.mirror,← hd,hr]
  have hb : Carre.holo b (axesPerm d) = Carre.holo false (axesPerm d) := by
    fin_cases d <;> first | rfl | exact absurd (by decide) h
  simp [standard,YM.Copies.seam,reflect_src,reflect_axis,hr',← hd,Carre.mirror,Signed.act,hr,hb]

lemma pull_link (U : Carre.Fine n) (i : Tile) (e : Bond n) :
    pull (Carre.mirror i) 0 U e = if reverse i e then (U (reflectBond i e))⁻¹ else U (reflectBond i e) := by
  unfold reverse reflectBond pull sendEdge Step.read Step.used
  simp only [Step.rotate,posDir,Bool.false_xor]

lemma pull_fixed (hn : 12000 < n.val) (b : Bool) (U : Carre.Input n) (i : Tile)
    (e : Bond n) (he : e ∈ interior n) :
    pull (Carre.mirror i) 0 (Carre.fixed n b U) e =
      elt (fun k => if reverse i e then (U (Carre.sheetIndex k) (index (reflectBond i e)))⁻¹
        else U (Carre.sheetIndex k) (index (reflectBond i e))) (standard e) := by
  obtain ⟨hs,hr⟩ := seam_match hn b i e he
  rw [pull_link,fixed_link,hs]
  by_cases hh : reverse i e = true
  · simp only [hh,if_true,hr hh]
    exact (map_inv (emb Om) _).symm
  · simp [hh]

lemma fixed_class (hn : 12000 < n.val) (b : Bool) (U : Carre.Input n) (i : Tile)
    (e : Bond n) (he : e ∈ interior n) :
    proj Om (pull (Carre.mirror i) 0 (Carre.fixed n b U) e) = cls Om (standard e) := by
  rw [pull_fixed hn b U i e he,proj_elt]

lemma sign_link (b : Disk.Wilson.Bit) (u : Om → S.El) (d : Fin3 Om) :
    sign b * elt u d = elt (fun k => Disk.Wilson.center b * u k) d := by
  rw [sign,elt_eq,← mul_assoc,← map_mul]
  exact (elt_eq Om _ _).symm

lemma center_inv (b : Disk.Wilson.Bit) (u : S.El) :
    (Disk.Wilson.center b * u)⁻¹ = Disk.Wilson.center b * u⁻¹ := by
  rw [mul_inv_rev,Disk.Wilson.center_inv,Disk.Wilson.center_comm]

abbrev lower (hn : 12000 < n.val) : 4000 < n.val := by omega

def plain (hn : 12000 < n.val) (a : Bool) (r : Remainder n E) (v : Cores n E) :=
  Carre.fixed n (if a then parity E else false) (slots (lower hn) E a r v)

def collar0 (hn : 12000 < n.val) (r : Remainder n E) (i : ↥E) :=
  pull (Carre.mirror i.val) 0 (plain hn false r 1)

lemma plain_core (hn : 12000 < n.val) (a : Bool) (r : Remainder n E)
    (v : Cores n E) (i : ↥E) (e : Slot n) :
    pull (Carre.mirror i.val) 0 (plain hn a r v) e =
      elt (fun k => v i (e,k)) (standard e.val) := by
  unfold plain
  rw [pull_fixed hn _ _ _ _ (free_interior (lower hn) e.property)]
  refine congrArg (fun w : Om → S.El => elt w (standard e.val)) ?_
  funext k
  rw [slots_mark]
  split <;> simp

lemma plain_collar (hn : 12000 < n.val) (a : Bool) (r : Remainder n E)
    (v : Cores n E) (i : ↥E) (e : Bond n) (he : e ∈ interior n) (hf : e ∉ free n) :
    pull (Carre.mirror i.val) 0 (plain hn a r v) e =
      (if a then flip (collar0 hn r i) else collar0 hn r i) e := by
  have hh (k : Om) := slots_out (lower hn) a r v 1 (outward (lower hn) i e he hf) k
  simp only [ray_agrees hn i e he] at hh
  cases a
  · unfold collar0 plain
    change pull _ _ _ _ = pull _ _ _ _
    rw [pull_fixed hn _ _ _ _ he,pull_fixed hn _ _ _ _ he]
    simp only [hh,Bool.false_eq_true,if_false,one_mul]
  · change pull _ _ _ _ = sign _ * pull _ _ _ _
    unfold plain
    rw [pull_fixed hn _ _ _ _ he,pull_fixed hn _ _ _ _ he,sign_link]
    refine congrArg (fun w : Om → S.El => elt w (standard e)) ?_
    funext k
    rw [hh]
    simp only [if_true]
    split <;> first | exact center_inv _ _ | rfl

#print axioms plain_core
#print axioms plain_collar
end Disk.Engine.Patch81
