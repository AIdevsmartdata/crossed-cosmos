import NuitGazPrix
import NuitGazGeometrie
import NuitGazProlonge

/-!
The per-sheet loss outside the polar disk contributes at most
one hundredth to the entire squared-chord sum. Every face of
the expanded centres is counted at most once.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {X Y : Layers n} {u K : ℝ} {P : Field n} {g : Site n → G81.El}
  {W : Carre.Fine n} {t : Om → Site n → U} {m : ℕ}

lemma exterior_small (hn : 12000 < n.val) (hu : 0 ≤ u)
    (hw : Agrees (body n) (Lattice.gauge g W) (pack Y))
    (he : ∀ a, Extension P (X a) (Y a) (t a) (9*u))
    {p : Face (Per n)} (hp : p ∈ tested n) (ho : 0.24825 < rho p.1) :
    G81.chord (faceValue W p) ≤ 126000009*u := by
  rw [related_chord hw hp]
  exact small_all hn (by positivity) (fun a => ((he a).outer p hp ho).trans (by linarith))

lemma interior_small (hn : 12000 < n.val)
    (hw : Agrees (body n) (Lattice.gauge g W) (pack Y))
    (he : ∀ a, Extension P (X a) (Y a) (t a) u)
    {p : Face (Per n)} (hp : p ∈ tested n) (ho : rho p.1 ≤ 0.24825) :
    G81.chord (faceValue W p) ≤ defect P p.1 p.2.val.1 p.2.val.2 := by
  rw [related_chord hw hp]
  apply small_all hn
  · rw [defect]; split <;> exact norm_nonneg _
  · exact fun a => ((he a).inner p hp ho).le

lemma finance (hu : 0 ≤ u) (hs : 10^12*(n.val:ℝ)^2*u ≤ 1) :
    126000009*u ≤ 0.01/(n.val:ℝ)^2 ∧
      (tested n).card * (126000009*u)^2 ≤ (0.01:ℝ) := by
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have hz : (n.val:ℝ)^2 * (126000009*u) ≤ 0.01 := by linarith only [hs]
  refine ⟨(le_div_iff₀ (by positivity)).mpr (by rwa [mul_comm]),?_⟩
  have hc : ((tested n).card : ℝ) ≤ (n.val:ℝ)^4*6 := by
    have hh := Finset.card_le_univ (tested n)
    rw [show Fintype.card (Face (Per n)) = n.val^4*6 from
      (Fintype.card_prod (Site n) PlaqAxes).trans (by rw [site_card]; congr 1)] at hh
    exact_mod_cast hh
  refine (mul_le_mul_of_nonneg_right hc (sq_nonneg _)).trans ?_
  have he := pow_le_pow_left₀ (by positivity) hz 2
  linarith only [he]

lemma bound_tested (hn : 12000 < n.val) (hu : 0 ≤ u)
    (hs : 10^12*(n.val:ℝ)^2*u ≤ 1) (hk : 1 ≤ K) (hp : Small P (K/(n.val:ℝ)^2))
    (hw : Agrees (body n) (Lattice.gauge g W) (pack Y))
    (he : ∀ a, Extension P (X a) (Y a) (t a) (9*u)) :
    ∀ p ∈ tested n, G81.chord (faceValue W p) ≤ K/(n.val:ℝ)^2 := by
  intro p h
  rcases le_or_gt (rho p.1) 0.24825 with hi|ho
  · exact (interior_small hn hw he h hi).trans (hp p h)
  · exact (exterior_small hn hu hw he h ho).trans
      ((finance hu hs).1.trans (div_le_div_of_nonneg_right (by linarith) (sq_nonneg _)))

lemma energy_sum (hr : 100000*(m+6) < n.val) (hu : 0 ≤ u)
    (hs : 10^12*(n.val:ℝ)^2*u ≤ 1)
    (hw : Agrees (body n) (Lattice.gauge g W) (pack Y))
    (he : ∀ a, Extension P (X a) (Y a) (t a) (9*u)) :
    (∑ y ∈ enlarged n, ∑ i : PlaqAxes, G81.chord (faceValue W (y,i))^2) ≤
      (∑ p ∈ tested n, defect P p.1 p.2.val.1 p.2.val.2 ^ 2) + 0.01 := by
  have hn : 12000 < n.val := by omega
  let f := fun p : Face (Per n) => G81.chord (faceValue W p)^2
  let d := fun p : Face (Per n) => defect P p.1 p.2.val.1 p.2.val.2 ^ 2
  have hl : enlarged n ×ˢ (Finset.univ : Finset PlaqAxes) ⊆ tested n := by
    rintro ⟨x,q⟩ hx
    exact enlarged_tested hr (Finset.mem_product.mp hx).1 q
  have h₀ : (∑ y ∈ enlarged n, ∑ i : PlaqAxes, f (y,i)) ≤ ∑ p ∈ tested n, f p := by
    rw [← Finset.sum_product]
    exact Finset.sum_le_sum_of_subset_of_nonneg hl (fun _ _ _ => sq_nonneg _)
  have hc (p : Face (Per n)) (hp : p ∈ tested n) : f p ≤ d p + (126000009*u)^2 := by
    rcases le_or_gt (rho p.1) 0.24825 with hi|ho
    · exact (pow_le_pow_left₀ (G81.chord_nonneg _) (interior_small hn hw he hp hi) 2).trans
        (le_add_of_nonneg_right (sq_nonneg _))
    · exact (pow_le_pow_left₀ (G81.chord_nonneg _) (exterior_small hn hu hw he hp ho) 2).trans
        (le_add_of_nonneg_left (sq_nonneg _))
  refine h₀.trans ((Finset.sum_le_sum hc).trans ?_)
  rw [Finset.sum_add_distrib,Finset.sum_const,nsmul_eq_mul]
  exact add_le_add le_rfl (finance hu hs).2

#print axioms energy_sum
end Disk.Quat.Frame
