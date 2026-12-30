import NuitAireBRot
import NuitAireATranches
import NuitAireDProduits

/-!
The four real colours reproduce the Wilson loop exactly. Winding the
remaining transports gives two separate normalized Wilson traces.
-/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open PlanLean2 YM.Copies
set_option maxHeartbeats 240000
set_option maxRecDepth 8192

variable {N M t : ℕ}

lemma R_inv (a : Short N) (u : ℕ) (H : Up N M) (i j : Fin 4) :
    R a u H⁻¹ i j = R a u H j i := by
  simp only [R,Pi.inv_apply,← rot_inv,Matrix.transpose_apply]

variable [NeZero t]

lemma packed_arc (a : Short N) (u : ℕ) (U : Field N M t) (k : Fin t) :
    arc a u ((pack U).1 k) = across a u k.val U := by
  simp only [pack,tick_val]
  rfl

lemma packed_R (a : Short N) (u : ℕ) (U : Field N M t) (k : Fin t) :
    R a u ((pack U).2 k) =
      rot (U (base a 0 k.val,0)) (U (base a u k.val,0)) := by
  simp only [pack,tick_val]
  rfl

omit [NeZero t] in
lemma line_R (a : Short N) (u v : ℕ) (U : Field N M t) :
    (List.ofFn fun k : Fin v =>
      rot (U (base a 0 k.val,0)) (U (base a u k.val,0))).prod =
        rot (upward a v 0 U) (upward a v u U) := by
  rw [rot_prod (fun k : Fin v => U (base a 0 k.val,0))
    (fun k : Fin v => U (base a u k.val,0)),prod_line (fun i => U (base a 0 i,0)),
    prod_line (fun i => U (base a u i,0))]
  rfl

lemma colors_pack (a : Short N) (u : ℕ) {v : ℕ} (h : v < t) (U : Field N M t) :
    colors a u h (pack U) = rectangle a u v U := by
  have hc : ∀ i : Fin v, (Fin.castLE h.le i).val = i.val := fun _ => rfl
  simp only [colors,B,packed_arc,packed_R,hc,line_R]
  exact rot_vec _ _ _ _

lemma traceR_pack (a : Short N) (u : ℕ) (U : Field N M t) :
    traceR a u (pack U) = 4 * (half (upward a t 0 U) * half (upward a t u U)) := by
  simp only [traceR,packed_R,line_R,rot_trace,mul_assoc]

#print axioms colors_pack
#print axioms traceR_pack
end Area.Wilson
