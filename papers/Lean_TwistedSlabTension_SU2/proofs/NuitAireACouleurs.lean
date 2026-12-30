import NuitAireBRot
import NuitAireAArc
import NuitAireAProjection

/-! Regularity of the inserted colours and invariance under the
single-slice centre transformations. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 420000
set_option maxRecDepth 4096

variable {N M u v t : ℕ}

lemma continuous_product {X : Type} [TopologicalSpace X] {n : ℕ}
    (f : X → Fin n → Matrix (Fin 4) (Fin 4) ℝ)
    (h : ∀ i, Continuous fun x => f x i) :
    Continuous fun x => (List.ofFn (f x)).prod := by
  induction n with
  | zero =>
    simp only [List.ofFn_zero,List.prod_nil]
    exact continuous_const
  | succ n ih =>
    simp only [List.ofFn_succ,List.prod_cons]
    exact (h 0).mul (ih (fun x i => f x i.succ) fun i => h i.succ)

lemma continuous_traceR (a : Short N) (u : ℕ) :
    Continuous (traceR (M := M) (t := t) a u) :=
  (continuous_product (fun (b : Pair N M t) k => R a u (b.2 k))
    (fun k => (continuous_R (M := M) a u).comp ((continuous_apply k).comp continuous_snd))).matrix_trace

lemma continuous_colors (a : Short N) (u : ℕ) (ht : v < t) :
    Continuous (colors (M := M) a u ht) := by
  have hc := continuous_product
    (fun (b : Pair N M t) (k : Fin v) => R a u (b.2 (Fin.castLE ht.le k)))
    (fun k => (continuous_R (M := M) a u).comp ((continuous_apply (Fin.castLE ht.le k)).comp continuous_snd))
  have hb (k : Fin t) (i : Fin 4) :
      Continuous fun b : Pair N M t => B a u (b.1 k) i :=
    (continuous_apply i).comp ((continuous_B (M := M) a u).comp
      ((continuous_apply k).comp continuous_fst))
  unfold colors
  apply continuous_finsetSum
  intro i _
  apply continuous_finsetSum
  intro j _
  have hij : Continuous fun x : Matrix (Fin 4) (Fin 4) ℝ => x i j := by fun_prop
  have hx := ((hb ⟨0,by omega⟩ i).mul (hij.comp hc)).mul (hb ⟨v,ht⟩ j)
  simpa only [Function.comp_def,Pi.mul_def] using hx

lemma colors_toggle [NeZero M] (a : Short N) (hm : u < M) (ht : v < t)
    (k : Fin t) (b : Pair N M t) : colors a u ht (toggle k b) = colors a u ht b := by
  have he (i : Fin t) : B a u ((toggle k b).1 i) = B a u (b.1 i) := by
    dsimp only [toggle,B]
    split
    · rw [arc_T a hm]
    · rfl
  simp only [colors,he] <;> rfl

lemma colors_parity [NeZero M] (a : Short N) (hm : u < M) (ht : v < t)
    (s : ℝ) (hs : s*s = 1) :
    Parity (fun _ => s) (colors (M := M) a u ht) := by
  intro j hj b
  rw [colors_toggle a hm ht,hs,one_mul]

lemma traceR_parity (a : Short N) (u : ℕ) :
    Parity (fun _ => 1) (traceR (M := M) (t := t) a u) := by
  intro j hj b
  rw [one_mul,one_mul]
  rfl

end Area.Wilson
