import YM.Copies.Familles

/-!
Physical Wilson observables on the rectangular torus. Time is coordinate
zero. Both long coordinates start at one, just after the extra seam of
the twisted integral. The two short coordinates are arbitrary.
-/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 800000
set_option maxRecDepth 4096

abbrev Short (N : ℕ) := ZMod N × ZMod N
abbrev Field (N M t : ℕ) := Lien (sides N M t) → S.El
abbrev layout (N M : ℕ) : Fin 3 → ℕ := ![M,N,N]
abbrev Slice (N M : ℕ) := Lien (layout N M) → S.El
abbrev Up (N M : ℕ) := Site (layout N M) → S.El

variable {N M t : ℕ}

def half (q : S.El) := 1 - S.price q

lemma half_eq (q : S.El) : half q = (S.mat q).trace.re / 2 := by
  rw [half, ← priceZ_one, priceZ]
  push_cast
  ring

lemma half_neg (q : S.El) : half (negOne * q) = -half q := by
  rw [half_eq,half_eq,mat_neg_mul,Matrix.trace_neg,Complex.neg_re,neg_div]

lemma half_inv (q : S.El) : half q⁻¹ = half q := by
  rw [half,half,S.price_inv]

lemma half_bound (q : S.El) : |half q| ≤ 1 := by
  have ha (v : S.El) : half v ≤ 1 := by
    unfold half
    linarith only [sq_nonneg (S.chord v), S.chord_price v]
  have hb := ha (negOne * q)
  rw [half_neg] at hb
  exact abs_le.mpr ⟨by linarith only [hb], ha q⟩

lemma half_cont : Continuous half := continuous_const.sub S.continuous_price

def line (f : ℕ → S.El) : ℕ → S.El
  | 0 => 1
  | i+1 => line f i * f i

lemma line_congr (f g : ℕ → S.El) (r : ℕ) (h : ∀ i, i < r → f i = g i) :
    line f r = line g r := by
  induction r with
  | zero => rfl
  | succ r ih => rw [line,line,ih (fun i hi => h i (by omega)),h r (by omega)]

lemma line_cont {X : Type} [TopologicalSpace X] (f : X → ℕ → S.El) (r : ℕ)
    (h : ∀ i, Continuous fun x => f x i) : Continuous fun x => line (f x) r := by
  induction r with
  | zero => exact continuous_const
  | succ r ih => exact ih.mul (h r)

def point (a : Short N) (i : ℕ) : Site (layout N M) :=
  siteTemps (N := layout N M) ((i+1 : ℕ) : ZMod M)
    (siteTemps (N := espace (layout N M)) a.1
      (siteTemps (N := espace (espace (layout N M))) a.2 (fun j => Fin.elim0 j)))

def base (a : Short N) (i j : ℕ) : Site (sides N M t) :=
  siteTemps (N := sides N M t) ((j+1 : ℕ) : ZMod t) (point a i)

def across (a : Short N) (u j : ℕ) (U : Field N M t) :=
  line (fun i => U (base a i j,1)) u

def upward (a : Short N) (v i : ℕ) (U : Field N M t) :=
  line (fun j => U (base a i j,0)) v

def rectangle (a : Short N) (u v : ℕ) (U : Field N M t) :=
  half (upward a v 0 U * across a u v U * (upward a v u U)⁻¹ * (across a u 0 U)⁻¹)

def loops (a : Short N) (v : ℕ) (U : Field N M t) :=
  half (across a M 0 U) * half (across a M v U)

open Classical in
def weighted (β : ℝ) (N M t : ℕ) (s : Bool) (F : Field N M t → ℝ) :=
  if h : 0 < N ∧ 0 < M ∧ 0 < t then
    haveI := sides_pos h.1 h.2.1 h.2.2
    ∫ U, F U * dens (wt β) negOne (flux s) U ∂Measure.pi (fun _ => haarP S.El)
  else 0

def even (β : ℝ) (N M t : ℕ) (F : Field N M t → ℝ) :=
  (weighted β N M t false F + weighted β N M t true F) / 2

def w (β : ℝ) (a : Short N) (u v M t : ℕ) :=
  even β N M t (rectangle a u v) / Yf β N M t

def z (β : ℝ) (a : Short N) (v M t : ℕ) :=
  even β N M t (loops a v) / Yf β N M t

end Area.Wilson
