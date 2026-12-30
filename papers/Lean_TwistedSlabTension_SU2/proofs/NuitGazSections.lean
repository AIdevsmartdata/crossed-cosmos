import NuitGazHolonomie
import NuitGazMoyenne

/-!
Periodization data for the quaternion frame. The gradients and
period discrepancies are controlled on two periods, while only
one period is retained after averaging.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81 Disk.FrameGrid
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {i j : Fin 4} {v : Pt} {δ : ℝ} {X : Field n}

def lin (a b : U) (t : ℍ[ℝ]) : ℍ[ℝ] := ((a⁻¹:U):ℍ[ℝ]) * t * (b:ℍ[ℝ])

lemma coe_move (a b t : U) : (move a b t : ℍ[ℝ]) = lin a b (t:ℍ[ℝ]) := rfl
lemma lin_norm (a b : U) (t : ℍ[ℝ]) : ‖lin a b t‖ = ‖t‖ := by
  rw [lin,norm_mul,norm_mul,unit_norm,unit_norm,one_mul,mul_one]

lemma lin_unit (a b : U) {t : ℍ[ℝ]} (ht : t ≠ 0) : unit (lin a b t) = move a b (unit t) := by
  apply Subtype.ext
  have he : lin a b t ≠ 0 := norm_ne_zero_iff.mp (by rw [lin_norm]; exact norm_ne_zero_iff.mpr ht)
  rw [unit_formula he,lin_norm,coe_move,unit_formula ht,lin,lin,mul_smul_comm,smul_mul_assoc]

def transport (X : Field n) : Action ℍ[ℝ] := fun v i =>
  lin (vac (site n v,i)) (X (site n v,i))

lemma cov (X : Field n) : Covariant (transport X) := by
  intro v i t x y
  simp only [transport,lin,mix,mul_add,add_mul,mul_smul_comm,smul_mul_assoc]

lemma torus (X : Field n) (i : Fin 4) : Periodic (transport X) i n.val := by
  intro v j
  rw [transport,transport,site_shift]

structure Section (X : Field n) (δ : ℝ) where
  f : Pt → ℍ[ℝ]
  norm : ∀ v, ‖f v‖ = 1
  diff : ∀ v j, up v j ≤ extent n →
    dist (transport X v j (f v)) (f (up v j)) ≤ 6*(n.val:ℝ)*δ
  shift : ∀ v i, i < 2 → go v i n.val ≤ extent n →
    dist (f (go v i n.val)) (f v) ≤ 200*(n.val:ℝ)^2*δ

lemma exists_section (hn : 12000 < n.val) (hδ : 0 ≤ δ) (hx : Small X δ) :
    Nonempty (Section X δ) := by
  obtain ⟨H,hh⟩ := start hn hδ hx
  let f := ordered (act X) H
  have ha := smooth hn hx
  have hf := ha.ordered_good hδ (extent_bound n) H
  refine ⟨⟨fun v => (f v:ℍ[ℝ]),fun _ => unit_norm _,fun v j hv => hf j v hv,?_⟩⟩
  intro v i hi hv
  have ht := near ha hf (per X i) (hh i hi) hv
  have hl (j : Fin 4) : v j ≤ 2*n.val :=
    (((go_le _ _ _).trans hv) j).trans (extent_bound n j)
  have hc : (len v:ℝ) ≤ 8*n.val := by
    exact_mod_cast (show len v ≤ 8*n.val by
      unfold len
      have := hl 0
      have := hl 1
      have := hl 2
      have := hl 3
      omega)
  have he := mul_le_mul_of_nonneg_right hc (show 0 ≤ 2*(6*(n.val:ℝ)*δ) by positivity)
  have hp : 0 ≤ (n.val:ℝ)^2*δ := by positivity
  exact ht.trans (by linarith only [he,hp])

lemma stays (hv : v ≤ extent n) (hi : i < 2) (h : v i ≤ n.val) :
    go v i n.val ≤ extent n := by
  intro d
  by_cases hd : d = i
  · subst d
    rw [short n hi,go,if_pos rfl]
    rw [two_mul]; exact Nat.add_le_add_right h _
  · simpa only [go,if_neg hd,add_zero] using hv d

lemma within_shift (hv : v ≤ extent n) (hi : i < 2) (h : v i ≤ n.val)
    (hj : j < 2) (h' : v j ≤ n.val) (hne : i ≠ j) :
    go (go v i n.val) j n.val ≤ extent n :=
  stays (stays hv hi h) hj (by simpa [go,hne.symm] using h')

#print axioms exists_section
end Disk.Quat.Frame
