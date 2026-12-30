import NuitAireAInvariance
import NuitAireDQuat

/-! The two boundary vectors and the decorated ascending links. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open PlanLean2 YM.Copies
set_option maxHeartbeats 120000
set_option maxRecDepth 4096

variable {N M t : ℕ}

def B (a : Short N) (u : ℕ) (X : Slice N M) :=
  vec (arc a u X)

def R (a : Short N) (u : ℕ) (H : Up N M) :=
  rot (H (point a 0)) (H (point a u))

def colors (a : Short N) (u : ℕ) {v : ℕ} (h : v < t) (b : Pair N M t) :=
  ∑ i, ∑ j, B a u (b.1 ⟨0,by omega⟩) i *
    ((List.ofFn fun k : Fin v => R a u (b.2 (Fin.castLE h.le k))).prod) i j *
    B a u (b.1 ⟨v,h⟩) j

def traceR (a : Short N) (u : ℕ) (b : Pair N M t) :=
  Matrix.trace ((List.ofFn fun k => R a u (b.2 k)).prod)

lemma continuous_B (a : Short N) (u : ℕ) :
    Continuous (B (M:=M) a u) :=
  continuous_vec.comp (continuous_arc (M:=M) a u)

lemma continuous_R (a : Short N) (u : ℕ) :
    Continuous (R (M:=M) a u) := by
  have he (k : ℕ) : Continuous (fun H : Up N M => H (point a k)) :=
    continuous_apply (point (M:=M) a k)
  have hc := continuous_rot.comp ((he 0).prodMk (he u))
  unfold R
  simpa only [Function.comp_def, Function.uncurry] using hc

lemma norm_B (a : Short N) (u : ℕ) (X : Slice N M) :
    ∑ i, (B a u X i)^2 ≤ 1 :=
  (norm_vec (arc a u X)).le

lemma prod_line (f : ℕ → S.El) (r : ℕ) :
    (List.ofFn fun k : Fin r => f k.val).prod = line f r := by
  induction r with
  | zero => simp [line]
  | succ r ih =>
    rw [List.ofFn_succ',List.concat_eq_append,List.prod_append,List.prod_singleton,line]
    exact congrArg (· * f r) ih

#print axioms prod_line
end Area.Wilson
