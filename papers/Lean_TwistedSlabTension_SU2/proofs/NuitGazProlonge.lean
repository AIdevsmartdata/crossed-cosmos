import NuitGazCadre
import NuitGazEstime
import NuitGazTransformation
import NuitGazPlatRayon

/-!
Collar extension of the polar field. The signed witness is kept
exactly on all non-free bonds. In the complete inner disk every
tested face agrees in a single site gauge with the prescribed
polar filling. All remaining tested faces have defect O(δ).
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
open scoped Classical
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {x : Site n} {i j : Fin 4} {δ : ℝ} {X P : Field n} {g : Site n → U}

def glue (P Y : Field n) : Field n := fun e =>
  if rho e.1 < 0.248 then P e else marked (between Y) e

def fill (P X : Field n) (g : Site n → U) : Field n :=
  twist g⁻¹ (glue P (twist g X))

lemma glue_inner (hp : Matches P) (Y : Field n) {e : Bond n} (he : e ∈ interior n)
    (hr : rho e.1 ≤ 0.2485) : glue P Y e = P e := by
  rw [glue]
  split
  · rfl
  next h =>
    rw [marked,between,weight_zero ((radius_le e.1).trans hr),cut_zero,hp e he (le_of_not_gt h)]

lemma glue_outer (P Y : Field n) {e : Bond n} (hr : 0.248 ≤ rho e.1) :
    glue P Y e = marked (between Y) e := if_neg (not_lt.mpr hr)

lemma fill_fixed (hn : 12000 < n.val) {e : Bond n} (he : e ∉ free n) :
    fill P X g e = marked X e := by
  have hr : 0.24875 ≤ radius e.1 := by
    by_contra! h
    exact he (Or.inl (small_core hn h))
  have ho : 0.248 ≤ rho e.1 := (show (0.248:ℝ) ≤ 0.24875 by norm_num).trans
    (hr.trans (radius_le _))
  have hu : glue P (twist g X) e = marked (twist g X) e := by
    rw [glue_outer _ _ ho,marked,marked,between,weight_one hr,cut_one]
  rw [fill,twist,hu,← twist_mark]
  exact congrFun (twist_inverse g (marked X)) e

lemma fill_inner (hp : Matches P) {e : Bond n} (he : e ∈ interior n)
    (hr : rho e.1 ≤ 0.2485) : fill P X g e = twist g⁻¹ P e := by
  rw [fill,twist,glue_inner hp _ he hr,twist]

lemma close_of_fit (h : Fits X g δ) : Close (twist g X) δ := by
  intro e he
  rw [← distance,twist,← rdist _ _ (g (e.1 + step e.2)),inv_mul_cancel_right]
  exact h e he

lemma small_twist (h : Small X δ) (g : Site n → U) : Small (twist g X) δ := by
  intro f hf
  rw [defect_twist]
  exact h f hf

lemma defect_eq {Y Z : Field n}
    (h₁ : Y (x,i) = Z (x,i)) (h₂ : Y (x,j) = Z (x,j))
    (h₃ : Y (x+step i,j) = Z (x+step i,j)) (h₄ : Y (x+step j,i) = Z (x+step j,i)) :
    defect Y x i j = defect Z x i j := by
  unfold defect pair
  rw [h₁,h₂,h₃,h₄]

lemma fill_inner_face (hn : 12000 < n.val) (hp : Matches P)
    (hx : x ∈ body n) (hi : x+step i ∈ body n) (hj : x+step j ∈ body n)
    (hij : x+step i+step j ∈ body n) (hr : rho x ≤ 0.24825) :
    defect (fill P X g) x i j = defect P x i j := by
  have hc : ∀ k, rho (x+step k) ≤ 0.2485 := fun k => by
    linarith only [hr,(abs_le.mp (rho_step hn hx k)).2]
  have hw : rho x ≤ 0.2485 := by linarith
  have hji : x+step j+step i ∈ body n := by rwa [add_right_comm]
  exact (defect_eq (Y:=fill P X g) (Z:=twist g⁻¹ P)
    (fill_inner hp ⟨hx,hi⟩ hw) (fill_inner hp ⟨hx,hj⟩ hw)
    (fill_inner hp ⟨hi,hij⟩ (hc i)) (fill_inner hp ⟨hj,hji⟩ (hc j))).trans
      (defect_twist _ _ _ _ _)

lemma fill_outer_face (hn : 12000 < n.val) (hx : x ∈ body n)
    (hij : i < j) (hr : 0.24825 < rho x) :
    defect (fill P X g) x i j = defect (between (twist g X)) x i j := by
  have hc : ∀ k, 0.248 ≤ rho (x+step k) := fun k => by
    linarith only [hr,(abs_le.mp (rho_step hn hx k)).1]
  have hw : 0.248 ≤ rho x := by linarith
  rw [fill,defect_twist]
  exact (defect_eq (x:=x) (i:=i) (j:=j) (Y:=glue P (twist g X)) (Z:=marked (between (twist g X)))
    (glue_outer _ _ hw) (glue_outer _ _ hw) (glue_outer _ _ (hc i)) (glue_outer _ _ (hc j))).trans
      (defect_marked _ (ray_flat hn hx hr hij))

structure Extension (P X Y : Field n) (g : Site n → U) (δ : ℝ) : Prop where
  fixed : ∀ e ∉ free n, Y e = marked X e
  inside : ∀ e ∈ interior n, rho e.1 ≤ 0.2485 → Y e = twist g⁻¹ P e
  inner : ∀ f ∈ tested n, rho f.1 ≤ 0.24825 →
    defect Y f.1 f.2.val.1 f.2.val.2 = defect P f.1 f.2.val.1 f.2.val.2
  outer : ∀ f ∈ tested n, 0.24825 < rho f.1 →
    defect Y f.1 f.2.val.1 f.2.val.2 ≤ 14000001*δ

theorem extend (hn : 12000 < n.val) (hδ : 0 ≤ δ) (h : 1000*(n.val:ℝ)^2*δ ≤ 1)
    (hx : Small X δ) (hp : Matches P) : ∃ Y g, Extension P X Y g δ := by
  obtain ⟨g,hg⟩ := frame hn hδ h hx
  refine ⟨fill P X g,g,fun _ he => fill_fixed hn he,fun _ he => fill_inner hp he,?_,?_⟩
  · intro f hf hr
    obtain ⟨_,ha,hb,hc,hd⟩ := Finset.mem_filter.mp hf
    exact fill_inner_face hn hp ha hb hc hd hr
  · intro f hf hr
    have hu : (n.val:ℝ)^2*δ ≤ 1 := by linarith only [h]
    have hb := defect_between (close_of_fit hg) hu hδ (small_twist hx g) f hf
    rw [fill_outer_face hn (Finset.mem_filter.mp hf).2.1 f.2.property hr]
    exact hb

#print axioms extend
end Disk.Quat.Frame
