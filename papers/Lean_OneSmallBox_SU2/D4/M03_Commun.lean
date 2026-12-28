/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
Part of SmallBoxSU2D4.lean (doi of the deposit in NOTICE), put in the namespace `D4` and cut into modules; the proofs are unchanged.
-/
import D4.M02_Bloc092

namespace D4

-- ==== Part Commun ====
section Module_Commun

/-!
# The abstract theorem "one box ⟹ gap", the Wilson weight and the Haar integral of SU(2)

The scheme "one small box ⟹ gap" is public elsewhere (Sessford; Bhattacharjee et al.; see `RELATED.md`). The interface
`FaitsPairs` below is modelled on `DoublingPower.PowerFacts` of Sessford's "Entroptics Mass Gap" (Apache-2.0); its statements
were rewritten. The excerpts of Sessford's modules that occur further down carry their own attribution, and `NOTICE` lists
them. The constants 1/46 and 43 are those of this file.
-/

-- ===== Chain for a finite group =====

/-!
# Wilson theory of a finite subgroup of SU(2) (periodic box, dimension four)

This group of parts treats finite groups. It combines the one-box theorem for a general finite group with the weight
exp (β · Re u) on unit quaternions. The statements for SU(2) with Haar measure come later.
-/

/-!
# The one-box theorem for Wilson lattice gauge theory with a finite group (periodic box, dimension four)
-/

/-! ===== Transfer matrix of a finite group and its positivity ===== -/
noncomputable section

open scoped BigOperators Matrix

namespace ColdBox

variable {ι : Type*}

def w (z : ι → ℝ) (d : ℝ) (j : ι) : ℝ :=
  Real.exp (-(d * z j))

def S (z : ι → ℝ) (d : ℝ) : ℝ :=
  1 + ∑' j, w z d j

def hot (z : ι → ℝ) (K d : ℝ) (j : ι) : ℝ :=
  if z j < K then w z d j else 0

def cold (z : ι → ℝ) (K d : ℝ) (j : ι) : ℝ :=
  if z j < K then 0 else w z d j

def A (z : ι → ℝ) (K d : ℝ) : ℝ :=
  ∑' j, hot z K d j

def coldSum (z : ι → ℝ) (K d : ℝ) : ℝ :=
  ∑' j, cold z K d j

def q (z : ι → ℝ) (d : ℝ) : ℝ :=
  2 * Real.log (S z d) - Real.log (S z (2 * d))

def Sm (m₀ : ℕ) (z : ι → ℝ) (d : ℝ) : ℝ :=
  (m₀ : ℝ) + ∑' j, w z d j

@[simp] theorem Sm_one (z : ι → ℝ) (d : ℝ) :
    Sm 1 z d = S z d := by
  simp [Sm, S]

def qm (m₀ : ℕ) (z : ι → ℝ) (d : ℝ) : ℝ :=
  2 * Real.log (Sm m₀ z d) - Real.log (Sm m₀ z (2 * d))

@[simp] theorem qm_one (z : ι → ℝ) (d : ℝ) :
    qm 1 z d = q z d := by
  simp [qm, q]

theorem one_le_Sm {m₀ : ℕ} (hm : 1 ≤ m₀)
    (z : ι → ℝ) (d : ℝ) : 1 ≤ Sm m₀ z d := by
  have h : (1 : ℝ) ≤ m₀ := by exact_mod_cast hm
  exact h.trans (le_add_of_nonneg_right
    (tsum_nonneg (fun j => (Real.exp_pos (-(d * z j))).le)))

private theorem anti_w {z : ι → ℝ} (hz : ∀ j, 0 ≤ z j)
    {a b : ℝ} (hab : a ≤ b) (j : ι) : w z b j ≤ w z a j :=
  Real.exp_le_exp.mpr (neg_le_neg (mul_le_mul_of_nonneg_right hab (hz j)))

private theorem hot_summable (z : ι → ℝ) (K d : ℝ)
    (h : Summable (w z d)) : Summable (hot z K d) := by
  refine Summable.of_nonneg_of_le ?_ ?_ h
  · intro j
    by_cases hj : z j < K <;> simp [hot, hj, w, Real.exp_nonneg]
  · intro j
    by_cases hj : z j < K <;> simp [hot, hj, w, Real.exp_nonneg]

private theorem cold_summable (z : ι → ℝ) (K d : ℝ)
    (h : Summable (w z d)) : Summable (cold z K d) := by
  refine Summable.of_nonneg_of_le ?_ ?_ h
  · intro j
    by_cases hj : z j < K <;> simp [cold, hj, w, Real.exp_nonneg]
  · intro j
    by_cases hj : z j < K <;> simp [cold, hj, w, Real.exp_nonneg]

private theorem Sm_split (m₀ : ℕ) (z : ι → ℝ) (K d : ℝ)
    (h : Summable (w z d)) :
    Sm m₀ z d = (m₀ : ℝ) + A z K d + coldSum z K d := by
  have hid : w z d = fun j => hot z K d j + cold z K d j := by
    funext j
    by_cases hj : z j < K <;> simp [hot, cold, hj]
  calc
    Sm m₀ z d = (m₀ : ℝ) + ∑' j, (hot z K d j + cold z K d j) :=
      congrArg (fun f : ι → ℝ => (m₀ : ℝ) + ∑' j, f j) hid
    _ = (m₀ : ℝ) + A z K d + coldSum z K d := by
      rw [(hot_summable z K d h).tsum_add (cold_summable z K d h)]
      exact (add_assoc _ _ _).symm

private theorem cold_point (z : ι → ℝ) (K c : ℝ) (hc : 1 ≤ c) (j : ι) :
    cold z K c j ≤ Real.exp (-((c - 1) * K)) * cold z K 1 j := by
  by_cases hj : z j < K
  · simp [cold, hj]
  · have hcold (d : ℝ) : cold z K d j = w z d j := by
      simp [cold, hj]
    simp only [hcold, w, one_mul]
    rw [← Real.exp_add]
    apply Real.exp_le_exp.mpr
    have hk : K ≤ z j := le_of_not_gt hj
    nlinarith only [mul_le_mul_of_nonneg_left hk (sub_nonneg.mpr hc)]

theorem cold_tail_bound_m (m₀ : ℕ) (hm : 1 ≤ m₀)
    (z : ι → ℝ) (hz : ∀ j, 0 ≤ z j) (hsum : Summable (w z 1))
    {c K : ℝ} (hc : 1 ≤ c) (_hK : 0 < K) :
    qm m₀ z c ≤ 2 * Real.log
      ((m₀ : ℝ) + A z K c + Real.exp (-((c - 1) * K)) *
        (Real.exp (qm m₀ z 1) - (m₀ : ℝ) - A z K 1)) := by
  let D := Real.exp (-((c - 1) * K))
  have hD : 0 ≤ D := (Real.exp_pos _).le
  have hw (d : ℝ) (hd : 1 ≤ d) : Summable (w z d) :=
    Summable.of_nonneg_of_le
      (fun j => (Real.exp_pos (-(d * z j))).le)
      (anti_w hz hd) hsum
  have h12 : (1 : ℝ) ≤ 2 := by norm_num
  have h21 : Sm m₀ z 2 ≤ Sm m₀ z 1 := by
    unfold Sm
    exact add_le_add (le_refl (m₀ : ℝ))
      ((hw 2 h12).tsum_le_tsum (anti_w hz h12) hsum)
  have hp (d : ℝ) : 0 < Sm m₀ z d :=
    zero_lt_one.trans_le (one_le_Sm hm z d)
  have hx : Sm m₀ z 1 ≤ Real.exp (qm m₀ z 1) := by
    calc
      _ = Real.exp (Real.log (Sm m₀ z 1)) := (Real.exp_log (hp 1)).symm
      _ ≤ _ := by
        apply Real.exp_le_exp.mpr
        rw [qm, mul_one]
        linarith only [Real.log_le_log (hp 2) h21]
  have hb := cold_summable z K 1 hsum
  have htail : coldSum z K c ≤ D * coldSum z K 1 := by
    calc
      coldSum z K c ≤ ∑' j, D * cold z K 1 j :=
        (cold_summable z K c (hw c hc)).tsum_le_tsum
          (fun j => cold_point z K c hc j) (hb.mul_left D)
      _ = D * coldSum z K 1 := (hb.hasSum.mul_left D).tsum_eq
  have hbudget : coldSum z K 1 ≤ Real.exp (qm m₀ z 1) - (m₀ : ℝ) - A z K 1 := by
    linarith only [Sm_split m₀ z K 1 hsum, hx]
  have hbr : Sm m₀ z c ≤ (m₀ : ℝ) + A z K c +
      D * (Real.exp (qm m₀ z 1) - (m₀ : ℝ) - A z K 1) := by
    rw [Sm_split m₀ z K c (hw c hc)]
    exact add_le_add (le_refl ((m₀ : ℝ) + A z K c))
      (htail.trans (mul_le_mul_of_nonneg_left hbudget hD))
  calc
    qm m₀ z c ≤ 2 * Real.log (Sm m₀ z c) :=
      sub_le_self _ (Real.log_nonneg (one_le_Sm hm z (2 * c)))
    _ ≤ _ := mul_le_mul_of_nonneg_left (Real.log_le_log (hp c) hbr) (by norm_num)

theorem cold_tail_bound (z : ι → ℝ) (hz : ∀ j, 0 ≤ z j)
    (hsum : Summable (w z 1)) {c K : ℝ} (hc : 1 ≤ c) (hK : 0 < K) :
    q z c ≤ 2 * Real.log (1 + A z K c + Real.exp (-((c - 1) * K)) *
      (Real.exp (q z 1) - 1 - A z K 1)) := by
  simpa using cold_tail_bound_m 1 le_rfl z hz hsum hc hK

theorem mutant_cold_tail_m :
    let z : Fin 0 → ℝ := fun _ => 1
    let K := Real.log 4
    0 < K ∧ ¬ qm 4 z 2 ≤ 2 * Real.log
      (1 + A z K 2 + Real.exp (-((2 - 1) * K)) *
        (Real.exp (qm 4 z 1) - 1 - A z K 1)) := by
  dsimp only
  let z : Fin 0 → ℝ := fun _ => 1
  have hq (d : ℝ) : qm 4 z d = Real.log 4 := by
    simp [qm, Sm] <;> ring
  have ha (d : ℝ) : A z (Real.log 4) d = 0 := by
    simp [A]
  have h4 : Real.log 4 = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 * 2 by norm_num,
      Real.log_mul (by norm_num : (2 : ℝ) ≠ 0) (by norm_num : (2 : ℝ) ≠ 0)]
    ring
  have hlt : Real.log (7 / 4 : ℝ) < Real.log 2 :=
    Real.log_lt_log (by norm_num) (by norm_num)
  refine ⟨Real.log_pos (by norm_num), ?_⟩
  change ¬ qm 4 z 2 ≤ 2 * Real.log
    (1 + A z (Real.log 4) 2 + Real.exp (-((2 - 1) * Real.log 4)) *
      (Real.exp (qm 4 z 1) - 1 - A z (Real.log 4) 1))
  simp only [hq, ha, add_zero, sub_zero, show (2 : ℝ) - 1 = 1 by norm_num,
    one_mul, Real.exp_neg, Real.exp_log (by norm_num : (0 : ℝ) < 4)]
  rw [show (1 + (4 : ℝ)⁻¹ * (4 - 1)) = 7 / 4 by norm_num]
  exact not_le.mpr (by linarith only [hlt, h4])

end ColdBox

namespace TransfertFini

def enumWords {A : Type*} [Fintype A] :
    ℕ → (List A → ℝ) → ℝ
  | 0, f => f []
  | n + 1, f => ∑ u : A, enumWords n (fun w => f (u :: w))

theorem enumWords_mul {A : Type*} [Fintype A]
    (c : ℝ) (n : ℕ) (f : List A → ℝ) :
    enumWords n (fun w => c * f w) = c * enumWords n f := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih =>
      change (∑ u : A, enumWords n (fun w => c * f (u :: w))) =
        c * ∑ u : A, enumWords n (fun w => f (u :: w))
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl (fun u _ => ih (fun w => f (u :: w)))

def walkWeight {A X : Type*} [DecidableEq X]
    (dst : A → X) (edge : X → A → ℝ) : List A → X → X → ℝ
  | [], x, y => if x = y then 1 else 0
  | u :: w, x, y => edge x u * walkWeight dst edge w (dst u) y

section Slabs

variable {X H : Type*} [Fintype X] [DecidableEq X] [Fintype H]

def slabWalk (L : X → H → X → ℝ) (w : List (X × H)) (x y : X) : ℝ :=
  walkWeight Prod.fst (fun i p => L i p.2 p.1) w x y

def slab (L : X → H → X → ℝ) : Matrix X X ℝ :=
  fun x y => ∑ h : H, L x h y

def periodicZ (L : X → H → X → ℝ) (t : ℕ) : ℝ :=
  ∑ x : X, enumWords t (fun w => slabWalk L w x x)

theorem openSlabs_pow (L : X → H → X → ℝ) (n : ℕ) (x y : X) :
    enumWords n (fun w => slabWalk L w x y) = (slab L ^ n) x y := by
  induction n generalizing x with
  | zero =>
      simp [enumWords, slabWalk, walkWeight, Matrix.one_apply]
  | succ n ih =>
      rw [pow_succ', Matrix.mul_apply]
      change (∑ p : X × H, enumWords n
        (fun w => L x p.2 p.1 * slabWalk L w p.1 y)) = _
      rw [Fintype.sum_prod_type]
      apply Finset.sum_congr rfl
      intro u _
      change (∑ h : H, enumWords n
        (fun w => L x h u * slabWalk L w u y)) =
        (∑ h : H, L x h u) * (slab L ^ n) u y
      rw [Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro h _
      exact (enumWords_mul (L x h u) n
        (fun w => slabWalk L w u y)).trans
        (congrArg (fun v : ℝ => L x h u * v) (ih u))

theorem periodicZ_trace (L : X → H → X → ℝ) (t : ℕ) :
    periodicZ L t = Matrix.trace (slab L ^ t) := by
  change (∑ x : X, enumWords t (fun w => slabWalk L w x x)) =
    ∑ x : X, (slab L ^ t) x x
  exact Finset.sum_congr rfl (fun x _ => openSlabs_pow L t x x)

def leftLocal (b : X → ℝ) (k : X → H → X → ℝ) : X → H → X → ℝ :=
  fun x h y => b x * k x h y

def splitLocal (a : X → ℝ) (k : X → H → X → ℝ) : X → H → X → ℝ :=
  fun x h y => a x * k x h y * a y

theorem endpoint_balance (a : X → ℝ) (k : X → H → X → ℝ)
    (w : List (X × H)) (x y : X) :
    slabWalk (leftLocal (fun i => a i ^ 2) k) w x y * a y =
      a x * slabWalk (splitLocal a k) w x y := by
  induction w generalizing x with
  | nil =>
      by_cases h : x = y <;> simp [slabWalk, walkWeight, h]
  | cons p w ih =>
      change (a x ^ 2 * k x p.2 p.1 *
        slabWalk (leftLocal (fun i => a i ^ 2) k) w p.1 y) * a y =
        a x * ((a x * k x p.2 p.1 * a p.1) *
          slabWalk (splitLocal a k) w p.1 y)
      rw [mul_assoc (a x ^ 2 * k x p.2 p.1), ih p.1]
      ring

theorem split_trace (a : X → ℝ) (k : X → H → X → ℝ)
    (ha : ∀ x, 0 < a x) (t : ℕ) :
    periodicZ (leftLocal (fun i => a i ^ 2) k) t =
      Matrix.trace (slab (splitLocal a k) ^ t) := by
  calc
    _ = periodicZ (splitLocal a k) t := by
      unfold periodicZ
      apply Finset.sum_congr rfl
      intro x _
      apply congrArg (enumWords (A := X × H) t)
      funext w
      have h := endpoint_balance a k w x x
      have he : (slabWalk (leftLocal (fun i => a i ^ 2) k) w x x -
          slabWalk (splitLocal a k) w x x) * a x = 0 := by
        linear_combination h
      exact sub_eq_zero.mp ((mul_eq_zero.mp he).resolve_right (ha x).ne')
    _ = _ := periodicZ_trace _ t

end Slabs

/- NOTE (slices). `Slice V E F` is a finite graph with faces: V the sites, E the links with their two end points, F the
plaquettes, each given as a word of links with a sign. `faceHol x word` is the ordered product of the link variables along the
word (inverse for the sign `false`), `spatial L W x` the product of the weights W of all plaquettes of the slice, and
`temporal L W x h y` the product of the weights of the temporal plaquettes between two slice fields x and y, with temporal
links h. -/
structure Slice (V E F : Type*) where
  src : E → V
  dst : E → V
  face : F → List (E × Bool)

section Gauge

variable {V E F G : Type*} [Group G]
variable [Fintype V] [Fintype E] [Fintype F] [Fintype G]
variable [DecidableEq V] [DecidableEq E] [DecidableEq G]

def faceHol (x : E → G) (word : List (E × Bool)) : G :=
  (word.map (fun p => if p.2 = true then x p.1 else (x p.1)⁻¹)).prod

def spatial (L : Slice V E F) (W : G → ℝ) (x : E → G) : ℝ :=
  ∏ f : F, W (faceHol x (L.face f))

def temporal (L : Slice V E F) (W : G → ℝ)
    (x : E → G) (h : V → G) (y : E → G) : ℝ :=
  ∏ e : E, W (x e * h (L.dst e) * (y e)⁻¹ * (h (L.src e))⁻¹)

def wilsonZ (L : Slice V E F) (W : G → ℝ) (t : ℕ) : ℝ :=
  periodicZ (leftLocal (spatial L W) (temporal L W)) t

def wilsonT (L : Slice V E F) (W : G → ℝ) :
    Matrix (E → G) (E → G) ℝ :=
  slab (splitLocal (fun x => Real.sqrt (spatial L W x)) (temporal L W))

theorem wilson_trace (L : Slice V E F) (W : G → ℝ)
    (hW : ∀ g, 0 < W g) (t : ℕ) :
    wilsonZ L W t = Matrix.trace (wilsonT L W ^ t) := by
  let a : (E → G) → ℝ := fun x => Real.sqrt (spatial L W x)
  have hb (x : E → G) : 0 < spatial L W x := by
    unfold spatial
    exact Finset.prod_pos (fun f _ => hW (faceHol x (L.face f)))
  have ha (x : E → G) : 0 < a x := Real.sqrt_pos.2 (hb x)
  have hs : (fun x => a x ^ 2) = spatial L W := by
    funext x
    exact Real.sq_sqrt (hb x).le
  have ht := split_trace a (temporal L W) ha t
  rw [hs] at ht
  exact ht

end Gauge

end TransfertFini

namespace Wilson

open TransfertFini

private def leftPerm {H : Type*} [Group H] (a : H) : H ≃ H where
  toFun x := a * x
  invFun x := a⁻¹ * x
  left_inv x := by simp
  right_inv x := by simp

section Kernel

variable {V E F G : Type*} [Group G]
variable [Fintype V] [DecidableEq V] [Fintype E] [Fintype F] [Fintype G]

def Central (W : G → ℝ) : Prop := ∀ a u, W (a * u * a⁻¹) = W u

def act (L : Slice V E F) (h : V → G) (x : E → G) (e : E) : G :=
  h (L.src e) * x e * (h (L.dst e))⁻¹

theorem act_mul (L : Slice V E F) (g h : V → G) (x : E → G) :
    act L (g * h) x = act L g (act L h x) := by
  funext e
  simp [act, mul_assoc]

@[simp] theorem act_one (L : Slice V E F) (x : E → G) :
    act L 1 x = x := by
  funext e
  simp [act]

def base (W : G → ℝ) (x y : E → G) : ℝ :=
  ∏ e : E, W (x e * (y e)⁻¹)

def half (L : Slice V E F) (W : G → ℝ) (x : E → G) : ℝ :=
  Real.sqrt (spatial L W x)

theorem temporal_base (L : Slice V E F) (W : G → ℝ)
    (x : E → G) (h : V → G) (y : E → G) :
    temporal L W x h y = base W x (act L h y) := by
  simp [temporal, base, act, mul_assoc]

theorem entry (L : Slice V E F) (W : G → ℝ) (x y : E → G) :
    wilsonT L W x y =
      (half L W x * half L W y) * ∑ h : V → G, base W x (act L h y) := by
  change (∑ h : V → G, half L W x * temporal L W x h y * half L W y) = _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro h _
  rw [temporal_base]
  ring

theorem entry_pos (L : Slice V E F) (W : G → ℝ) (hw : ∀ u, 0 < W u)
    (x y : E → G) : 0 < wilsonT L W x y := by
  have hh (u : E → G) : 0 < half L W u :=
    Real.sqrt_pos.mpr (Finset.prod_pos (fun _ _ => hw _))
  have hb (h : V → G) : 0 < base W x (act L h y) :=
    Finset.prod_pos (fun _ _ => hw _)
  rw [entry]
  exact mul_pos (mul_pos (hh x) (hh y))
    (Finset.sum_pos (fun h _ => hb h) Finset.univ_nonempty)

theorem base_diag (L : Slice V E F) (W : G → ℝ) (hc : Central W)
    (g : V → G) (x y : E → G) :
    base W (act L g x) (act L g y) = base W x y := by
  unfold base
  apply Finset.prod_congr rfl
  intro e _
  calc
    _ = W (g (L.src e) * (x e * (y e)⁻¹) * (g (L.src e))⁻¹) := by
      simp [act, mul_assoc]
    _ = _ := hc _ _

theorem move (L : Slice V E F) (W : G → ℝ) (hc : Central W)
    (g : V → G) (x y : E → G) :
    base W (act L g x) y = base W x (act L g⁻¹ y) := by
  have h := base_diag L W hc g x (act L g⁻¹ y)
  rwa [← act_mul, mul_inv_cancel, act_one] at h

def tensor (B : Matrix G G ℝ) (x r : E → G) : ℝ :=
  ∏ e : E, B (x e) (r e)

def factor (L : Slice V E F) (W : G → ℝ) (B : Matrix G G ℝ) :
    Matrix (E → G) (E → G) ℝ :=
  fun x r =>
    (half L W x / Real.sqrt (Fintype.card (V → G) : ℝ)) *
      ∑ g : V → G, tensor B (act L g x) r

theorem tensorGram [DecidableEq E] (W : G → ℝ) (B : Matrix G G ℝ)
    (hb : ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r) (x y : E → G) :
    base W x y = ∑ r : E → G, tensor B x r * tensor B y r := by
  classical
  calc
    _ = ∏ e : E, ∑ k : G, B (x e) k * B (y e) k :=
      Finset.prod_congr rfl (fun e _ => hb _ _)
    _ = ∑ r : E → G, ∏ e : E, B (x e) (r e) * B (y e) (r e) := by
      rw [Fintype.prod_sum]
    _ = _ := by simp only [tensor, Finset.prod_mul_distrib]

private theorem rotateSum {I J K : Type*} [Fintype I] [Fintype J] [Fintype K]
    (f : I → J → K → ℝ) :
    (∑ i, ∑ j, ∑ k, f i j k) = ∑ j, ∑ k, ∑ i, f i j k := by
  calc
    _ = ∑ j, ∑ i, ∑ k, f i j k := Finset.sum_comm
    _ = _ := Finset.sum_congr rfl (fun _ _ => Finset.sum_comm)

private theorem orbitGram [DecidableEq E] (L : Slice V E F) (W : G → ℝ)
    (hc : Central W) (B : Matrix G G ℝ)
    (hb : ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r) (x y : E → G) :
    (∑ r : E → G, (∑ g : V → G, tensor B (act L g x) r) *
        ∑ h : V → G, tensor B (act L h y) r) =
      (Fintype.card (V → G) : ℝ) * ∑ h : V → G, base W x (act L h y) := by
  classical
  calc
    _ = ∑ r : E → G, ∑ g : V → G, ∑ h : V → G,
          tensor B (act L g x) r * tensor B (act L h y) r := by
      apply Finset.sum_congr rfl
      intro r _
      rw [Finset.sum_mul]
      simp only [Finset.mul_sum]
    _ = ∑ g : V → G, ∑ h : V → G, ∑ r : E → G,
          tensor B (act L g x) r * tensor B (act L h y) r := rotateSum _
    _ = ∑ _g : V → G, ∑ h : V → G, base W x (act L h y) := by
      apply Finset.sum_congr rfl
      intro g _
      calc
        _ = ∑ h : V → G, base W x (act L (g⁻¹ * h) y) := by
          apply Finset.sum_congr rfl
          intro h _
          rw [← tensorGram W B hb, move L W hc, act_mul]
        _ = _ := (leftPerm g⁻¹).sum_comp (fun h => base W x (act L h y))
    _ = _ := by simp

private theorem normalize (a b n r q : ℝ) (hr : r ≠ 0) (hn : r^2 = n) :
    (a / r * (b / r)) * (n * q) = (a * b) * q := by
  rw [← hn]
  field_simp [hr] <;> ring

theorem wilson_factor [DecidableEq E] (L : Slice V E F) (W : G → ℝ)
    (hc : Central W) (B : Matrix G G ℝ)
    (hb : ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r) :
    wilsonT L W = factor L W B * (factor L W B).transpose := by
  classical
  let n : ℝ := Fintype.card (V → G)
  have hn : 0 < n := by
    dsimp [n]
    exact_mod_cast (Fintype.card_pos : 0 < Fintype.card (V → G))
  let b := fun x => half L W x / Real.sqrt n
  ext x y
  rw [entry, Matrix.mul_apply]
  symm
  calc
    _ = (b x * b y) * (∑ r : E → G, (∑ g : V → G, tensor B (act L g x) r) *
            ∑ h : V → G, tensor B (act L h y) r) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro r _
      change (b x * _) * (b y * _) = (b x * b y) * (_ * _)
      ring
    _ = _ := by
      rw [orbitGram L W hc B hb]
      exact normalize _ _ n _ _ (Real.sqrt_pos.mpr hn).ne' (Real.sq_sqrt hn.le)

end Kernel

private theorem gramTest {I J : Type*} [Fintype J]
    (s : Finset I) (x : I → ℝ) (C : Matrix I J ℝ) :
    0 ≤ ∑ i ∈ s, ∑ k ∈ s, ∑ j : J, x i * (C i j * (C k j * x k)) := by
  calc
    0 ≤ ∑ j : J, (∑ i ∈ s, x i * C i j)^2 :=
      Finset.sum_nonneg (fun _ _ => sq_nonneg _)
    _ = ∑ j : J, ∑ i ∈ s, ∑ k ∈ s, x i * (C i j * (C k j * x k)) := by
      apply Finset.sum_congr rfl
      intro j _
      rw [pow_two, Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro i _
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro k _
      ring
    _ = ∑ i ∈ s, ∑ j : J, ∑ k ∈ s, x i * (C i j * (C k j * x k)) :=
      Finset.sum_comm
    _ = _ := Finset.sum_congr rfl (fun _ _ => Finset.sum_comm)

theorem realGramPSD {I J : Type*} [Fintype J] (C : Matrix I J ℝ) :
    (C * C.transpose).PosSemidef := by
  classical
  constructor
  · change (C * C.conjTranspose).conjTranspose = C * C.conjTranspose
    rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
  · intros
    try
      rename_i x
      change 0 ≤ ∑ i ∈ x.support, ∑ k ∈ x.support,
        x i * ((C * C.transpose) i k) * x k
    simp only [Finsupp.sum, Matrix.mulVec, dotProduct, Matrix.submatrix_apply,
      Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_mul, Finset.mul_sum,
      mul_assoc]
    apply gramTest

theorem wilson_psd {V E F G : Type*} [Group G] [Fintype G] [Fintype V]
    [DecidableEq V] [Fintype E] [DecidableEq E] [Fintype F]
    (L : Slice V E F) (W : G → ℝ) (hc : Central W)
    (hg : ∃ B : Matrix G G ℝ, ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r) :
    (wilsonT L W).PosSemidef := by
  obtain ⟨B, hB⟩ := hg
  rw [wilson_factor L W hc B hB]
  exact realGramPSD _

end Wilson

namespace Spectre

variable {X : Type*} [Fintype X] [DecidableEq X]

private theorem joinBlocks (U V A B : Matrix X X ℝ) (hu : V * U = 1) :
    (U * A * V) * (U * B * V) = U * (A * B) * V := by
  calc
    _ = U * A * (V * U) * B * V := by simp only [Matrix.mul_assoc]
    _ = _ := by rw [hu, mul_one]; simp only [Matrix.mul_assoc]

theorem moments (T : Matrix X X ℝ) (hp : T.PosSemidef) :
    ∃ a : X → ℝ, (∀ i, 0 ≤ a i) ∧
      ∀ t : ℕ, 0 < t → (T ^ t).trace = ∑ i, a i ^ t := by
  classical
  let H : T.IsHermitian := hp.isHermitian
  let a := H.eigenvalues
  let u := H.eigenvectorUnitary
  let U : Matrix X X ℝ := u.val
  let V : Matrix X X ℝ := star U
  have hvu : V * U = 1 := u.property.1
  have hspec : T = U * Matrix.diagonal a * V := by
    first
    | exact H.spectral_theorem
    | exact H.spectral_theorem.symm
    | rw [Matrix.mul_assoc]; exact H.spectral_theorem
  refine ⟨a, ?_, ?_⟩
  · intro i
    exact hp.eigenvalues_nonneg i
  · have hpow (n : ℕ) :
        T ^ (n+1) = U * Matrix.diagonal (fun i => a i ^ (n+1)) * V := by
      induction n with
      | zero => simpa using hspec
      | succ n ih =>
        calc
          T ^ ((n+1)+1) = T ^ (n+1) * T := pow_succ _ _
          _ = (U * Matrix.diagonal (fun i => a i ^ (n+1)) * V) *
                (U * Matrix.diagonal a * V) := congrArg₂ (· * ·) ih hspec
          _ = U * (Matrix.diagonal (fun i => a i ^ (n+1)) *
                Matrix.diagonal a) * V := joinBlocks _ _ _ _ hvu
          _ = _ := by simp [Matrix.diagonal_mul_diagonal, pow_succ]
    intro t ht
    cases t with
    | zero => omega
    | succ n =>
      rw [hpow]
      calc
        _ = (V * (U * Matrix.diagonal (fun i => a i ^ (n+1)))).trace :=
          Matrix.trace_mul_comm _ _
        _ = _ := by
          rw [← Matrix.mul_assoc, hvu, one_mul]
          simp [Matrix.trace, Matrix.diag]

omit [DecidableEq X] in
private theorem boxOfMoments [Nonempty X] (a : X → ℝ)
    (ha : ∀ i, 0 ≤ a i) (hpos : 0 < ∑ i, a i) (s : ℕ) (hs : 0 < s) :
    ∃ l : ℝ, 0 < l ∧ ∃ m₀ : ℕ, 1 ≤ m₀ ∧ ∃ m : ℕ, ∃ z : Fin m → ℝ,
      (∀ j, 0 < z j) ∧ ∀ t : ℕ, 0 < t →
        (∑ i, a i ^ t) = l ^ t * ColdBox.Sm m₀ z ((t : ℝ) / s) := by
  classical
  obtain ⟨i₀, _, hi₀⟩ :=
    Finset.exists_max_image (Finset.univ : Finset X) a Finset.univ_nonempty
  let l := a i₀
  have hmax (j : X) : a j ≤ l := hi₀ j (Finset.mem_univ j)
  have hl : 0 < l := by
    by_contra! h
    exact (not_lt_of_ge (Finset.sum_nonpos (s := Finset.univ)
      (fun j _ => (hmax j).trans h))) hpos
  let top := Finset.univ.filter (fun i => a i = l)
  let mid := Finset.univ.filter (fun i => 0 < a i ∧ a i < l)
  let e := Fintype.equivFin ↥mid
  let v : Fin (Fintype.card ↥mid) → ℝ := fun k => a (e.symm k).val
  have hv (k) : 0 < v k ∧ v k < l :=
    (Finset.mem_filter.mp (e.symm k).property).2
  let z := fun k => -((s : ℝ) * Real.log (v k / l))
  have hs' : (0 : ℝ) < s := by exact_mod_cast hs
  refine ⟨l, hl, top.card, Finset.card_pos.mpr ⟨i₀, by simp [top, l]⟩,
    Fintype.card ↥mid, z, ?_, ?_⟩
  · intro k
    exact neg_pos.mpr (mul_neg_of_pos_of_neg hs'
      (Real.log_neg (div_pos (hv k).1 hl) ((div_lt_one hl).mpr (hv k).2)))
  · intro t ht
    have hterm (k) :
        l ^ t * ColdBox.w z ((t : ℝ) / s) k = v k ^ t := by
      change l ^ t * Real.exp (-(((t : ℝ) / s) *
        (-((s : ℝ) * Real.log (v k / l))))) = _
      rw [show -(((t : ℝ) / s) * (-((s : ℝ) * Real.log (v k / l)))) =
          (t : ℝ) * Real.log (v k / l) by field_simp [hs'.ne'],
        Real.exp_nat_mul, Real.exp_log (div_pos (hv k).1 hl), ← mul_pow]
      rw [show l * (v k / l) = v k by field_simp [hl.ne']]
    have hsum :
        (∑ k, l ^ t * ColdBox.w z ((t : ℝ) / s) k) = ∑ j ∈ mid, a j ^ t := by
      calc
        _ = ∑ k, v k ^ t := Finset.sum_congr rfl (fun k _ => hterm k)
        _ = ∑ j : ↥mid, a j.val ^ t := e.symm.sum_comp (fun j => a j.val ^ t)
        _ = _ := Finset.sum_attach mid (fun j => a j ^ t)
    have splitTerm (j) : a j ^ t =
        (if a j = l then l ^ t else 0) +
        (if 0 < a j ∧ a j < l then a j ^ t else 0) := by
      by_cases he : a j = l
      · simp [he]
      · have hj := lt_of_le_of_ne (hmax j) he
        by_cases hz : 0 < a j
        · simp [he, hj, hz]
        · have hzero := le_antisymm (le_of_not_gt hz) (ha j)
          simp [hzero, ne_of_lt hl, Nat.ne_of_gt ht]
    calc
      _ = ∑ j, ((if a j = l then l ^ t else 0) +
                (if 0 < a j ∧ a j < l then a j ^ t else 0)) :=
        Finset.sum_congr rfl (fun j _ => splitTerm j)
      _ = (∑ _j ∈ top, l ^ t) + ∑ j ∈ mid, a j ^ t := by
        simp only [Finset.sum_add_distrib, top, mid, Finset.sum_filter]
      _ = _ := by
        rw [ColdBox.Sm, tsum_fintype, mul_add, Finset.mul_sum, hsum]
        simp [mul_comm]

theorem spectral_bridge [Nonempty X] (T : Matrix X X ℝ)
    (hp : T.PosSemidef) (he : ∀ x y, 0 < T x y) (s : ℕ) (hs : 0 < s) :
    ∃ l : ℝ, 0 < l ∧ ∃ m₀ : ℕ, 1 ≤ m₀ ∧ ∃ m : ℕ, ∃ z : Fin m → ℝ,
      (∀ j, 0 < z j) ∧ ∀ t : ℕ, 0 < t →
        (T ^ t).trace = l ^ t * ColdBox.Sm m₀ z ((t : ℝ) / s) := by
  obtain ⟨a, ha, hm⟩ := moments T hp
  have htr : 0 < T.trace :=
    Finset.sum_pos (fun j _ => he j j) Finset.univ_nonempty
  have hone : T.trace = ∑ i, a i := by simpa using hm 1 (by decide)
  obtain ⟨l, hl, m₀, h₀, m, z, hz, hb⟩ :=
    boxOfMoments a ha (hone ▸ htr) s hs
  exact ⟨l, hl, m₀, h₀, m, z, hz, fun t ht => (hm t ht).trans (hb t ht)⟩

end Spectre

namespace Chaine

open TransfertFini

private theorem cancelPower (l a b : ℝ) (n : ℕ)
    (hl : 0 < l) (ha : 0 < a) (hb : 0 < b) :
    2 * Real.log (l^n * a) - Real.log (l^(2*n) * b) =
      2 * Real.log a - Real.log b := by
  have hn : l ^ n ≠ 0 := (pow_pos hl n).ne'
  have hpow : l ^ (2*n) = l^n * l^n := by rw [two_mul, pow_add]
  rw [Real.log_mul hn ha.ne', Real.log_mul (pow_pos hl (2*n)).ne' hb.ne',
    hpow, Real.log_mul hn hn]
  ring

theorem seed_cold_tail {V E F G : Type*} [Group G] [Fintype G]
    [DecidableEq G] [Fintype V] [DecidableEq V] [Fintype E] [DecidableEq E]
    [Fintype F] (L : Slice V E F) (W : G → ℝ)
    (hw : ∀ u, 0 < W u) (hc : Wilson.Central W) (_hi : ∀ u, W u⁻¹ = W u)
    (hg : ∃ B : Matrix G G ℝ, ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r)
    (s : ℕ) (hs : 1 ≤ s) :
    ∃ m₀ : ℕ, 1 ≤ m₀ ∧ ∃ m : ℕ, ∃ z : Fin m → ℝ, (∀ j, 0 < z j) ∧
      ∀ t : ℕ, s ≤ t → ∀ K : ℝ, 0 < K →
        let c := (t : ℝ) / s
        2 * Real.log (wilsonZ L W t) - Real.log (wilsonZ L W (2*t)) ≤
          2 * Real.log ((m₀ : ℝ) + ColdBox.A z K c + Real.exp (-((c-1)*K)) *
            (Real.exp (2 * Real.log (wilsonZ L W s) -
              Real.log (wilsonZ L W (2*s))) - (m₀ : ℝ) - ColdBox.A z K 1)) := by
  have hs0 : 0 < s := hs
  have hsR : (0 : ℝ) < s := by exact_mod_cast hs0
  obtain ⟨l, hl, m₀, hm, m, z, hz, hrep⟩ :=
    Spectre.spectral_bridge (wilsonT L W) (Wilson.wilson_psd L W hc hg)
      (Wilson.entry_pos L W hw) s hs0
  have hZ (n : ℕ) (hn : 0 < n) :
      wilsonZ L W n = l ^ n * ColdBox.Sm m₀ z ((n : ℝ) / s) :=
    (wilson_trace L W hw n).trans (hrep n hn)
  have hp (d : ℝ) : 0 < ColdBox.Sm m₀ z d :=
    zero_lt_one.trans_le (ColdBox.one_le_Sm hm z d)
  have hseed (n : ℕ) (hn : 0 < n) :
      2 * Real.log (wilsonZ L W n) - Real.log (wilsonZ L W (2*n)) =
        ColdBox.qm m₀ z ((n : ℝ) / s) := by
    have hd : (((2*n : ℕ) : ℝ) / s) = 2 * ((n : ℝ) / s) := by
      push_cast
      ring
    rw [hZ n hn, hZ (2*n) (by omega), hd, ColdBox.qm]
    exact cancelPower _ _ _ n hl (hp _) (hp _)
  have hbase := hseed s hs0
  rw [div_self hsR.ne'] at hbase
  refine ⟨m₀, hm, m, z, hz, ?_⟩
  intro t ht K hK
  dsimp only
  have hst : (s : ℝ) ≤ t := by exact_mod_cast ht
  have hratio : 1 ≤ (t : ℝ) / s :=
    (le_div_iff₀ hsR).mpr (by simpa only [one_mul] using hst)
  rw [hseed t (lt_of_lt_of_le hs0 ht), hbase]
  exact ColdBox.cold_tail_bound_m m₀ hm z (fun j => (hz j).le)
    (hasSum_fintype (ColdBox.w z 1)).summable hratio hK

end Chaine

end

/-! ===== Perron: the largest eigenvalue of a matrix with positive entries is simple ===== -/
noncomputable section

open Matrix

open scoped BigOperators Matrix

namespace Perron

variable {X : Type*} [Fintype X]

private def energy (B : Matrix X X ℝ) (v : X → ℝ) : ℝ :=
  ∑ x, ∑ y, B x y * (v x * v y)

-- Expression de la forme quadratique dans les coordonnées spectrales.
private theorem expandEnergy (U B : Matrix X X ℝ) (d : X → ℝ)
    (hB : ∀ x y, B x y = ∑ k, d k * (U x k * U y k)) (v : X → ℝ) :
    energy B v = ∑ k, d k * (∑ x, U x k * v x)^2 := by
  unfold energy
  calc
    _ = ∑ x, ∑ y, ∑ k, d k * ((U x k * v x) * (U y k * v y)) := by
      apply Finset.sum_congr rfl
      intro x _
      apply Finset.sum_congr rfl
      intro y _
      rw [hB, Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro k _
      ring
    _ = ∑ x, ∑ k, ∑ y, d k * ((U x k * v x) * (U y k * v y)) :=
      Finset.sum_congr rfl (fun _ _ => Finset.sum_comm)
    _ = ∑ k, ∑ x, ∑ y, d k * ((U x k * v x) * (U y k * v y)) :=
      Finset.sum_comm
    _ = _ := by
      apply Finset.sum_congr rfl
      intro k _
      rw [pow_two, Finset.sum_mul]
      simp only [Finset.mul_sum]

private theorem energy_eigen (T : Matrix X X ℝ) (l : ℝ) (v : X → ℝ)
    (hv : ∀ x, (∑ y, T x y * v y) = l * v x) :
    energy T v = l * ∑ x, (v x)^2 := by
  unfold energy
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro x _
  calc
    _ = v x * ∑ y, T x y * v y := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro y _
      ring
    _ = _ := by rw [hv]; ring

-- Le passage à |v| ne peut augmenter strictement aucun des termes
-- de l'énergie : leur somme est déjà maximale.
private theorem strictSign (T : Matrix X X ℝ) (he : ∀ x y, 0 < T x y)
    (l : ℝ) (hl : 0 < l)
    (hb : ∀ u : X → ℝ, energy T u ≤ l * ∑ x, (u x)^2)
    (v : X → ℝ) (hv : ∀ x, (∑ y, T x y * v y) = l * v x)
    (hne : ∃ i, v i ≠ 0) :
    (∀ x, 0 < v x) ∨ (∀ x, v x < 0) := by
  classical
  let f (x y : X) := T x y * (|v x * v y| - v x * v y)
  have hf (x y : X) : 0 ≤ f x y :=
    mul_nonneg (he x y).le (sub_nonneg.mpr (le_abs_self _))
  have htotal : (∑ x, ∑ y, f x y) ≤ 0 := by
    have ha := hb (fun i => |v i|)
    simp only [sq_abs] at ha
    have hd : (∑ x, ∑ y, f x y) =
        energy T (fun i => |v i|) - energy T v := by
      simp only [energy, f, abs_mul, mul_sub, Finset.sum_sub_distrib]
    rw [hd, energy_eigen T l v hv]
    exact sub_nonpos.mpr ha
  have hpair (x y : X) : 0 ≤ v x * v y := by
    have hy : f x y ≤ ∑ j, f x j :=
      Finset.single_le_sum (fun j _ => hf x j) (Finset.mem_univ y)
    have hx : (∑ j, f x j) ≤ ∑ i, ∑ j, f i j :=
      Finset.single_le_sum (fun i _ => Finset.sum_nonneg (fun j _ => hf i j))
        (Finset.mem_univ x)
    by_contra! h
    have hlt : 0 < f x y :=
      mul_pos (he x y) (sub_pos.mpr (by rw [abs_of_neg h]; linarith))
    exact (not_lt_of_ge ((hy.trans hx).trans htotal)) hlt
  obtain ⟨i, hi⟩ := hne
  rcases lt_or_gt_of_ne hi with hi | hi
  · right
    have hn (j : X) : v j ≤ 0 := by
      by_contra! hj
      exact (not_lt_of_ge (hpair i j)) (mul_neg_of_neg_of_pos hi hj)
    intro x
    have hsum : 0 < ∑ j, -(T x j * v j) :=
      Finset.sum_pos' (fun j _ => neg_nonneg.mpr
        (mul_nonpos_of_nonneg_of_nonpos (he x j).le (hn j)))
        ⟨i, Finset.mem_univ i, neg_pos.mpr (mul_neg_of_pos_of_neg (he x i) hi)⟩
    rw [Finset.sum_neg_distrib, hv] at hsum
    by_contra! hx
    exact (not_lt_of_ge (mul_nonneg hl.le hx)) (neg_pos.mp hsum)
  · left
    have hn (j : X) : 0 ≤ v j := by
      by_contra! hj
      exact (not_lt_of_ge (hpair i j)) (mul_neg_of_pos_of_neg hi hj)
    intro x
    have hsum : 0 < ∑ j, T x j * v j :=
      Finset.sum_pos' (fun j _ => mul_nonneg (he x j).le (hn j))
        ⟨i, Finset.mem_univ i, mul_pos (he x i) hi⟩
    rw [hv] at hsum
    by_contra! hx
    exact (not_lt_of_ge (mul_nonpos_of_nonneg_of_nonpos hl.le hx)) hsum

private theorem dot_ne_of_sign [Nonempty X] (u v : X → ℝ)
    (hu : (∀ x, 0 < u x) ∨ (∀ x, u x < 0))
    (hv : (∀ x, 0 < v x) ∨ (∀ x, v x < 0)) :
    (∑ x, u x * v x) ≠ 0 := by
  have posSum (f : X → ℝ) (hf : ∀ i, 0 < f i) : (∑ i, f i) ≠ 0 :=
    (Finset.sum_pos (fun i _ => hf i) Finset.univ_nonempty).ne'
  have negSum (f : X → ℝ) (hf : ∀ i, f i < 0) : (∑ i, f i) ≠ 0 := by
    have h : 0 < ∑ i, -f i :=
      Finset.sum_pos (fun i _ => neg_pos.mpr (hf i)) Finset.univ_nonempty
    rw [Finset.sum_neg_distrib] at h
    exact (neg_pos.mp h).ne
  rcases hu with hu | hu <;> rcases hv with hv | hv
  · exact posSum _ (fun x => mul_pos (hu x) (hv x))
  · exact negSum _ (fun x => mul_neg_of_pos_of_neg (hu x) (hv x))
  · exact negSum _ (fun x => mul_neg_of_neg_of_pos (hu x) (hv x))
  · exact posSum _ (fun x => mul_pos_of_neg_of_neg (hu x) (hv x))

variable [DecidableEq X]

private theorem joinBlocks (U V A B : Matrix X X ℝ) (hu : V * U = 1) :
    (U * A * V) * (U * B * V) = U * (A * B) * V := by
  calc
    _ = U * A * (V * U) * B * V := by simp only [Matrix.mul_assoc]
    _ = _ := by rw [hu, mul_one]; simp only [Matrix.mul_assoc]

private theorem powerTrace (T U V : Matrix X X ℝ) (a : X → ℝ)
    (hvu : V * U = 1) (hspec : T = U * Matrix.diagonal a * V) :
    ∀ t : ℕ, 0 < t → (T ^ t).trace = ∑ i, a i ^ t := by
  have hpow (n : ℕ) :
      T ^ (n+1) = U * Matrix.diagonal (fun i => a i ^ (n+1)) * V := by
    induction n with
    | zero => simpa using hspec
    | succ n ih =>
      calc
        T ^ ((n+1)+1) = T ^ (n+1) * T := pow_succ _ _
        _ = (U * Matrix.diagonal (fun i => a i ^ (n+1)) * V) *
              (U * Matrix.diagonal a * V) := congrArg₂ (· * ·) ih hspec
        _ = U * (Matrix.diagonal (fun i => a i ^ (n+1)) *
              Matrix.diagonal a) * V := joinBlocks _ _ _ _ hvu
        _ = _ := by simp [Matrix.diagonal_mul_diagonal, pow_succ]
  intro t ht
  cases t with
  | zero => omega
  | succ n =>
    rw [hpow]
    calc
      _ = (V * (U * Matrix.diagonal (fun i => a i ^ (n+1)))).trace :=
        Matrix.trace_mul_comm _ _
      _ = _ := by
        rw [← Matrix.mul_assoc, hvu, one_mul]
        simp [Matrix.trace, Matrix.diag]

private theorem simpleBox (a : X → ℝ) (ha : ∀ i, 0 ≤ a i)
    (i₀ : X) (hl : 0 < a i₀) (hmax : ∀ j, a j ≤ a i₀)
    (huniq : ∀ j, a j = a i₀ → j = i₀) (s : ℕ) (hs : 0 < s) :
    ∃ m : ℕ, ∃ z : Fin m → ℝ, (∀ j, 0 < z j) ∧ ∀ t : ℕ, 0 < t →
      (∑ i, a i ^ t) = a i₀ ^ t * ColdBox.S z ((t : ℝ) / s) := by
  classical
  let l := a i₀
  let top := Finset.univ.filter (fun i => a i = l)
  let mid := Finset.univ.filter (fun i => 0 < a i ∧ a i < l)
  have htop : top = {i₀} := by
    ext j
    simp only [top, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_singleton]
    exact ⟨huniq j, fun hj => by subst j; rfl⟩
  let e := Fintype.equivFin ↥mid
  let v : Fin (Fintype.card ↥mid) → ℝ := fun k => a (e.symm k).val
  have hv (k) : 0 < v k ∧ v k < l :=
    (Finset.mem_filter.mp (e.symm k).property).2
  let z := fun k => -((s : ℝ) * Real.log (v k / l))
  have hs' : (0 : ℝ) < s := by exact_mod_cast hs
  refine ⟨Fintype.card ↥mid, z, ?_, ?_⟩
  · intro k
    exact neg_pos.mpr (mul_neg_of_pos_of_neg hs'
      (Real.log_neg (div_pos (hv k).1 hl) ((div_lt_one hl).mpr (hv k).2)))
  · intro t ht
    change (∑ i, a i ^ t) = l ^ t * ColdBox.S z ((t : ℝ) / s)
    have hterm (k) :
        l ^ t * ColdBox.w z ((t : ℝ) / s) k = v k ^ t := by
      change l ^ t * Real.exp (-(((t : ℝ) / s) *
        (-((s : ℝ) * Real.log (v k / l))))) = _
      rw [show -(((t : ℝ) / s) * (-((s : ℝ) * Real.log (v k / l)))) =
          (t : ℝ) * Real.log (v k / l) by field_simp [hs'.ne'],
        Real.exp_nat_mul, Real.exp_log (div_pos (hv k).1 hl), ← mul_pow]
      rw [show l * (v k / l) = v k by field_simp [show l ≠ 0 from hl.ne']]
    have hsum :
        (∑ k, l ^ t * ColdBox.w z ((t : ℝ) / s) k) = ∑ j ∈ mid, a j ^ t := by
      calc
        _ = ∑ k, v k ^ t := Finset.sum_congr rfl (fun k _ => hterm k)
        _ = ∑ j : ↥mid, a j.val ^ t := e.symm.sum_comp (fun j => a j.val ^ t)
        _ = _ := Finset.sum_attach mid (fun j => a j ^ t)
    have splitTerm (j) : a j ^ t =
        (if a j = l then l ^ t else 0) +
        (if 0 < a j ∧ a j < l then a j ^ t else 0) := by
      by_cases he : a j = l
      · simp [he]
      · have hj : a j < l := lt_of_le_of_ne (hmax j) he
        by_cases hz : 0 < a j
        · simp [he, hj, hz]
        · have hzero := le_antisymm (le_of_not_gt hz) (ha j)
          simp [hzero, show (0 : ℝ) ≠ l from ne_of_lt hl, Nat.ne_of_gt ht]
    calc
      _ = ∑ j, ((if a j = l then l ^ t else 0) +
                (if 0 < a j ∧ a j < l then a j ^ t else 0)) :=
        Finset.sum_congr rfl (fun j _ => splitTerm j)
      _ = (∑ _j ∈ top, l ^ t) + ∑ j ∈ mid, a j ^ t := by
        simp only [Finset.sum_add_distrib, top, mid, Finset.sum_filter]
      _ = _ := by
        rw [ColdBox.S, tsum_fintype, mul_add, Finset.mul_sum, hsum, htop]
        simp

end Perron

namespace Perron
theorem spectral_bridge_simple {X : Type*} [Fintype X] [DecidableEq X] [Nonempty X]
    (T : Matrix X X ℝ) (hp : T.PosSemidef) (he : ∀ x y, 0 < T x y) (s : ℕ) (hs : 0 < s) :
    ∃ l : ℝ, 0 < l ∧ ∃ m : ℕ, ∃ z : Fin m → ℝ, (∀ j, 0 < z j) ∧
      ∀ t : ℕ, 0 < t → (T ^ t).trace = l ^ t * ColdBox.S z ((t : ℝ) / s) := by
  classical
  let H : T.IsHermitian := hp.isHermitian
  let a := H.eigenvalues
  let u := H.eigenvectorUnitary
  let U : Matrix X X ℝ := u.val
  let V : Matrix X X ℝ := star U
  have hvu : V * U = 1 := u.property.1
  have huv : U * V = 1 := u.property.2
  have hV (i j : X) : V i j = U j i := by
    change star (U j i) = U j i
    simp
  have hspec : T = U * Matrix.diagonal a * V := by
    first
    | exact H.spectral_theorem
    | exact H.spectral_theorem.symm
    | rw [Matrix.mul_assoc]; exact H.spectral_theorem
  have hm := powerTrace T U V a hvu hspec
  have ha (i : X) : 0 ≤ a i := hp.eigenvalues_nonneg i
  obtain ⟨i₀, _, hi₀⟩ :=
    Finset.exists_max_image (Finset.univ : Finset X) a Finset.univ_nonempty
  let l := a i₀
  have hmax (j : X) : a j ≤ l := hi₀ j (Finset.mem_univ j)
  have htr : 0 < T.trace :=
    Finset.sum_pos (fun j _ => he j j) Finset.univ_nonempty
  have hone : T.trace = ∑ i, a i := by simpa using hm 1 (by decide)
  have hl : 0 < l := by
    by_contra! h
    exact (not_lt_of_ge (Finset.sum_nonpos (s := Finset.univ)
      (fun j _ => (hmax j).trans h))) (hone ▸ htr)
  have hD (x k : X) : (U * Matrix.diagonal a) x k = U x k * a k := by
    simp [Matrix.mul_apply, Matrix.diagonal_apply, mul_ite]
  have hentry (x y : X) : T x y = ∑ k, a k * (U x k * U y k) := by
    calc
      _ = ((U * Matrix.diagonal a) * V) x y :=
        congrArg (fun M : Matrix X X ℝ => M x y) hspec
      _ = _ := by
        rw [Matrix.mul_apply]
        apply Finset.sum_congr rfl
        intro k _
        rw [hD, hV]
        ring
  have hId (x y : X) :
      (1 : Matrix X X ℝ) x y = ∑ k, (1 : ℝ) * (U x k * U y k) := by
    simpa only [Matrix.mul_apply, hV, one_mul] using
      (congrArg (fun M : Matrix X X ℝ => M x y) huv).symm
  have hb (v : X → ℝ) : energy T v ≤ l * ∑ x, (v x)^2 := by
    have hnorm : energy (1 : Matrix X X ℝ) v = ∑ x, (v x)^2 := by
      simp [energy, Matrix.one_apply, ite_mul, pow_two]
    rw [← hnorm, expandEnergy U T a hentry v,
      expandEnergy U 1 (fun _ => 1) hId v, Finset.mul_sum]
    apply Finset.sum_le_sum
    intro k _
    simpa only [one_mul] using
      mul_le_mul_of_nonneg_right (hmax k) (sq_nonneg (∑ x, U x k * v x))
  have hTU : T * U = U * Matrix.diagonal a := by
    calc
      _ = (U * Matrix.diagonal a * V) * U := congrArg (· * U) hspec
      _ = _ := by rw [Matrix.mul_assoc, hvu, mul_one]
  have eig (k x : X) : (∑ y, T x y * U y k) = a k * U x k := by
    calc
      _ = (T * U) x k := rfl
      _ = (U * Matrix.diagonal a) x k := congrArg (fun M : Matrix X X ℝ => M x k) hTU
      _ = _ := by rw [hD, mul_comm]
  have orth (i j : X) :
      (∑ x, U x i * U x j) = (1 : Matrix X X ℝ) i j := by
    simpa only [Matrix.mul_apply, hV] using congrArg (fun M : Matrix X X ℝ => M i j) hvu
  have signTop (k : X) (hk : a k = l) :
      (∀ x, 0 < U x k) ∨ (∀ x, U x k < 0) := by
    apply strictSign T he l hl hb (fun x => U x k)
    · intro x
      simpa only [hk] using eig k x
    · by_contra! hn
      have h := orth k k
      simp [hn, Matrix.one_apply] at h
  have huniq (k : X) (hk : a k = l) : k = i₀ := by
    by_contra h
    have hne := dot_ne_of_sign (fun x => U x k) (fun x => U x i₀)
      (signTop k hk) (signTop i₀ rfl)
    exact hne (by simpa [Matrix.one_apply, h] using orth k i₀)
  obtain ⟨m, z, hz, hbox⟩ := simpleBox a ha i₀ hl hmax huniq s hs
  exact ⟨l, hl, m, z, hz, fun t ht => (hm t ht).trans (hbox t ht)⟩
end Perron

end

/-!
# One-box theorems for functions F(a,b,c,d)

Statements about a symmetric function F : ℕ⁴ → ℝ (in the application, F = log Z of periodic boxes). Each section a × b × c is
taken in "sequence form" (`HypSeq3`): F(a,b,c,d) = d·L + log(1 + s d), with s ≥ 0 non-increasing and s(2d) ≤ s(d)². Q is the
doubling defect in time and Δ(n) = 16 F(n⁴) − F((2n)⁴). No eigenvalue is named: the sequence form is what positivity of the
transfer matrix gives (s d = Σ r_i^d). In this part the analytic inputs are hypotheses of the theorems.
-/

/-! ===== Block 1: pressure per site ===== -/
namespace Reciproque

def Delta (F : ℕ → ℕ → ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  16 * F n n n n - F (2 * n) (2 * n) (2 * n) (2 * n)

/-- pression par site -/
noncomputable def fp (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c d : ℕ) : ℝ :=
  F a b c d / ((a : ℝ) * b * c * d)

section sym
variable {F : ℕ → ℕ → ℕ → ℕ → ℝ}

lemma fp_s12 (hs12 : ∀ a b c d, F a b c d = F b a c d) (a b c d : ℕ) : fp F a b c d = fp F b a c d := by
  unfold fp; rw [hs12 a b c d]; congr 1; ring
lemma fp_s23 (hs23 : ∀ a b c d, F a b c d = F a c b d) (a b c d : ℕ) : fp F a b c d = fp F a c b d := by
  unfold fp; rw [hs23 a b c d]; congr 1; ring
lemma fp_s34 (hs34 : ∀ a b c d, F a b c d = F a b d c) (a b c d : ℕ) : fp F a b c d = fp F a b d c := by
  unfold fp; rw [hs34 a b c d]; congr 1; ring
end sym

lemma fp_diff (F : ℕ → ℕ → ℕ → ℕ → ℝ) {m : ℕ} (hm : 0 < m) :
    fp F m m m m - fp F (2 * m) (2 * m) (2 * m) (2 * m) = Delta F m / (16 * (m : ℝ) ^ 4) := by
  unfold fp Delta
  have : (0 : ℝ) < m := by exact_mod_cast hm
  push_cast
  field_simp
  ring

end Reciproque

/-! ===== Block 2: sequence form, and monotonicity of the pressure in each period ===== -/
namespace Plomberie.V3
open Filter Topology


/-- Log form on the slice `a×b×c`, times `d ≥ 3`: `F a b c d = d·L + log(1 + s d)`, `s ≥ 0` non-increasing, `s(2d) ≤ s(d)²`. -/
def RepSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c : ℕ) (s : ℕ → ℝ) (L : ℝ) : Prop :=
  (∀ d : ℕ, 3 ≤ d → 0 ≤ s d) ∧ (∀ d d' : ℕ, 3 ≤ d → d ≤ d' → s d' ≤ s d) ∧
    (∀ d : ℕ, 3 ≤ d → s (2 * d) ≤ s d ^ 2) ∧
    ∀ d : ℕ, 3 ≤ d → F a b c d = (d : ℝ) * L + Real.log (1 + s d)

/-- The criterion's input in sequence form, slices of sides `≥ 3`. -/
def HypSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) : Prop :=
  ∀ a b c : ℕ, 3 ≤ a → 3 ≤ b → 3 ≤ c → ∃ (s : ℕ → ℝ) (L : ℝ), RepSeq3 F a b c s L

section T5aux
open Reciproque

lemma T5_h_nonneg {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {s : ℕ → ℝ} {L : ℝ} (hrep : RepSeq3 F a b c s L)
    {d : ℕ} (hd : 3 ≤ d) : 0 ≤ Real.log (1 + s d) :=
  Real.log_nonneg (by linarith [hrep.1 d hd])

lemma T5_h_anti {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {s : ℕ → ℝ} {L : ℝ} (hrep : RepSeq3 F a b c s L)
    {d d' : ℕ} (hd : 3 ≤ d) (hdd : d ≤ d') : Real.log (1 + s d') ≤ Real.log (1 + s d) :=
  Real.log_le_log (by linarith [hrep.1 d' (le_trans hd hdd)]) (by linarith [hrep.2.1 d d' hd hdd])

lemma T5_fp_rep {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {s : ℕ → ℝ} {L : ℝ} (hrep : RepSeq3 F a b c s L)
    (ha : 3 ≤ a) (hb : 3 ≤ b) (hc : 3 ≤ c) {d : ℕ} (hd : 3 ≤ d) :
    fp F a b c d = L / ((a : ℝ) * b * c) + Real.log (1 + s d) / ((a : ℝ) * b * c * d) := by
  unfold fp
  rw [hrep.2.2.2 d hd]
  have : (0 : ℝ) < a := Nat.cast_pos.mpr (by omega)
  have : (0 : ℝ) < b := Nat.cast_pos.mpr (by omega)
  have : (0 : ℝ) < c := Nat.cast_pos.mpr (by omega)
  have : (0 : ℝ) < d := Nat.cast_pos.mpr (by omega)
  field_simp

lemma T5_mono4 {F : ℕ → ℕ → ℕ → ℕ → ℝ} (hS : HypSeq3 F) {a b c d d' : ℕ} (ha : 3 ≤ a) (hb : 3 ≤ b)
    (hc : 3 ≤ c) (hd : 3 ≤ d) (hdd : d ≤ d') : fp F a b c d' ≤ fp F a b c d := by
  obtain ⟨s, L, hrep⟩ := hS a b c ha hb hc
  have hd' : 3 ≤ d' := le_trans hd hdd
  rw [T5_fp_rep hrep ha hb hc hd, T5_fp_rep hrep ha hb hc hd']
  have hha := T5_h_anti hrep hd hdd
  have hh0 := T5_h_nonneg hrep hd
  have pa : (0 : ℝ) < a := Nat.cast_pos.mpr (by omega)
  have pb : (0 : ℝ) < b := Nat.cast_pos.mpr (by omega)
  have pc : (0 : ℝ) < c := Nat.cast_pos.mpr (by omega)
  have pd : (0 : ℝ) < d := Nat.cast_pos.mpr (by omega)
  have pd' : (0 : ℝ) < d' := Nat.cast_pos.mpr (by omega)
  have hdd' : (d : ℝ) ≤ d' := by exact_mod_cast hdd
  have key : Real.log (1 + s d') / ((a : ℝ) * b * c * d') ≤
      Real.log (1 + s d) / ((a : ℝ) * b * c * d) := by
    rw [div_le_div_iff₀ (by positivity) (by positivity)]
    have e1 : Real.log (1 + s d') * ((a : ℝ) * b * c * d) ≤
        Real.log (1 + s d) * ((a : ℝ) * b * c * d) :=
      mul_le_mul_of_nonneg_right hha (by positivity)
    have e2 : Real.log (1 + s d) * ((a : ℝ) * b * c * d) ≤
        Real.log (1 + s d) * ((a : ℝ) * b * c * d') :=
      mul_le_mul_of_nonneg_left (by gcongr) hh0
    linarith
  linarith

section T5sym
variable {F : ℕ → ℕ → ℕ → ℕ → ℝ}


variable (hs12 : ∀ a b c d, F a b c d = F b a c d) (hs23 : ∀ a b c d, F a b c d = F a c b d)
  (hs34 : ∀ a b c d, F a b c d = F a b d c) (hS : HypSeq3 F)
include hs34 hS

lemma T5_mono3 {a b c c' d : ℕ} (ha : 3 ≤ a) (hb : 3 ≤ b) (hc : 3 ≤ c) (hd : 3 ≤ d) (hcc : c ≤ c') :
    fp F a b c' d ≤ fp F a b c d := by
  rw [fp_s34 hs34 a b c' d, fp_s34 hs34 a b c d]
  exact T5_mono4 hS ha hb hd hc hcc

include hs23 in
lemma T5_mono2 {a b b' c d : ℕ} (ha : 3 ≤ a) (hb : 3 ≤ b) (hc : 3 ≤ c) (hd : 3 ≤ d) (hbb : b ≤ b') :
    fp F a b' c d ≤ fp F a b c d := by
  rw [fp_s23 hs23 a b' c d, fp_s23 hs23 a b c d]
  exact T5_mono3 hs34 hS ha hc hb hd hbb

include hs23 hs12 in
lemma T5_mono1 {a a' b c d : ℕ} (ha : 3 ≤ a) (hb : 3 ≤ b) (hc : 3 ≤ c) (hd : 3 ≤ d) (haa : a ≤ a') :
    fp F a' b c d ≤ fp F a b c d := by
  rw [fp_s12 hs12 a' b c d, fp_s12 hs12 a b c d]
  exact T5_mono2 hs23 hs34 hS hb ha hc hd haa

include hs23 hs12 in
lemma T5_mono_all {a b c d a' b' c' d' : ℕ} (ha : 3 ≤ a) (hb : 3 ≤ b) (hc : 3 ≤ c) (hd : 3 ≤ d)
    (haa : a ≤ a') (hbb : b ≤ b') (hcc : c ≤ c') (hdd : d ≤ d') :
    fp F a' b' c' d' ≤ fp F a b c d := by
  have ha' : 3 ≤ a' := le_trans ha haa
  have hb' : 3 ≤ b' := le_trans hb hbb
  have hc' : 3 ≤ c' := le_trans hc hcc
  calc fp F a' b' c' d' ≤ fp F a' b' c' d := T5_mono4 hS ha' hb' hc' hd hdd
    _ ≤ fp F a' b' c d := T5_mono3 hs34 hS ha' hb' hc hd hcc
    _ ≤ fp F a' b c d := T5_mono2 hs23 hs34 hS ha' hb hc hd hbb
    _ ≤ fp F a b c d := T5_mono1 hs12 hs23 hs34 hS ha hb hc hd haa
end T5sym
end T5aux
end Plomberie.V3

/-! ===== Block 3: doubling in rational form (statements S1 to S7) ===== -/
namespace SeuilOptimal

open Real

/-- Défaut de doublement dans la 4ᵉ direction. -/
def Q (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c d : ℕ) : ℝ := 2 * F a b c d - F a b c (2 * d)

/-- Δ₄(n) = 16 log Z(n⁴) − log Z((2n)⁴). -/
def Delta (F : ℕ → ℕ → ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  16 * F n n n n - F (2 * n) (2 * n) (2 * n) (2 * n)

/-- Forme suite sur la section `a×b×c`. -/
def RepSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c : ℕ) (s : ℕ → ℝ) (L : ℝ) : Prop :=
  (∀ d : ℕ, 3 ≤ d → 0 ≤ s d) ∧ (∀ d d' : ℕ, 3 ≤ d → d ≤ d' → s d' ≤ s d) ∧
    (∀ d : ℕ, 3 ≤ d → s (2 * d) ≤ s d ^ 2) ∧
    ∀ d : ℕ, 3 ≤ d → F a b c d = (d : ℝ) * L + Real.log (1 + s d)

/-- Entrée du critère en forme suite. -/
def HypSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) : Prop :=
  ∀ a b c : ℕ, 3 ≤ a → 3 ≤ b → 3 ≤ c → ∃ (s : ℕ → ℝ) (L : ℝ), RepSeq3 F a b c s L

/-- Défaut d'une suite : P_s(d) = 2 log(1 + s d) − log(1 + s (2d)). -/
noncomputable def Pseq (s : ℕ → ℝ) (d : ℕ) : ℝ :=
  2 * Real.log (1 + s d) - Real.log (1 + s (2 * d))

/-- Carré fin exact : Ψ(p) = 2 log (2 / (1 + √(1 − (e^p − 1)²))). -/
noncomputable def Psi (p : ℝ) : ℝ :=
  2 * Real.log (2 / (1 + Real.sqrt (1 - (Real.exp p - 1) ^ 2)))

/-- Majorant algébrique du carré fin, en Y = e^p − 1 : Y²/2 · (1 + Y²/(2 − Y)²)². -/
noncomputable def PsiA (Y : ℝ) : ℝ :=
  Y ^ 2 / 2 * (1 + Y ^ 2 / (2 - Y) ^ 2) ^ 2


/-! ===== Statements (S1), (S2), (S3) and (S5). Auxiliary lemmas have the prefix `A6_`. ===== -/


theorem A6_P_nonneg (s : ℕ → ℝ) (d : ℕ) (hd : 3 ≤ d)
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k) :
    Real.log (1 + s d) ≤ Pseq s d := by
  have a := h0 d hd
  have b := h1 d (2 * d) hd (by omega)
  have b0 := h0 (2 * d) (by omega)
  have : Real.log (1 + s (2 * d)) ≤ Real.log (1 + s d) :=
    Real.log_le_log (by linarith) (by linarith)
  unfold Pseq; linarith

theorem A6_exp_P (s : ℕ → ℝ) (d : ℕ) (hd : 3 ≤ d)
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k) :
    Real.exp (Pseq s d) * (1 + s (2 * d)) = (1 + s d) ^ 2 := by
  have a := h0 d hd
  have b0 := h0 (2 * d) (by omega)
  have e : Pseq s d = Real.log ((1 + s d) ^ 2) - Real.log (1 + s (2 * d)) := by
    unfold Pseq; rw [Real.log_pow]; push_cast; ring
  rw [e, Real.exp_sub, Real.exp_log (by positivity), Real.exp_log (by linarith)]
  have : (0:ℝ) < 1 + s (2 * d) := by linarith
  field_simp

/-- (S1) Carré fin, forme algébrique, sous (m0)-(m2) seulement. -/
theorem sq_fine_alg (s : ℕ → ℝ) (d : ℕ) (hd : 3 ≤ d)
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k)
    (h2 : ∀ k : ℕ, 3 ≤ k → s (2 * k) ≤ s k ^ 2)
    (hY : Real.exp (Pseq s d) - 1 < 2) :
    Pseq s (2 * d) ≤ PsiA (Real.exp (Pseq s d) - 1) := by
  have hx := h0 d hd
  have hy := h0 (2 * d) (by omega)
  have hz := h0 (2 * (2 * d)) (by omega)
  have hyx := h1 d (2 * d) hd (by omega)
  have hyx2 := h2 d hd
  have hep := A6_exp_P s d hd h0 h1
  have hp0 : 0 ≤ Pseq s d := le_trans (Real.log_nonneg (by linarith)) (A6_P_nonneg s d hd h0 h1)
  have hPdef2 : Pseq s (2 * d) = 2 * Real.log (1 + s (2 * d)) - Real.log (1 + s (2 * (2 * d))) := rfl
  generalize s d = x at *
  generalize s (2 * d) = y at *
  generalize s (2 * (2 * d)) = z at *
  set Y := Real.exp (Pseq s d) - 1 with hYdef
  have hY0 : 0 ≤ Y := by have := Real.one_le_exp hp0; linarith
  have hYy : Y * (1 + y) = 2 * x + x ^ 2 - y := by
    have : Real.exp (Pseq s d) = Y + 1 := by rw [hYdef]; ring
    rw [this] at hep; nlinarith
  have hYy2 : 2 * x ≤ Y * (1 + y) := by nlinarith
  have hxY : x * (2 - Y) ≤ Y := by nlinarith
  have h2Y : 0 < 2 - Y := by linarith
  have hxle : x ≤ Y / (2 - Y) := by rw [le_div_iff₀ h2Y]; linarith
  have hxsq : x ^ 2 ≤ (Y / (2 - Y)) ^ 2 := pow_le_pow_left₀ hx hxle 2
  have hyb : y ≤ Y ^ 2 / (2 - Y) ^ 2 := by rw [← div_pow]; linarith
  have hlog : Real.log (1 + y) ≤ y := by
    have := Real.log_le_sub_one_of_pos (show 0 < 1 + y by linarith); linarith
  have hlz : 0 ≤ Real.log (1 + z) := Real.log_nonneg (by linarith)
  have hP : Pseq s (2 * d) ≤ 2 * y := by
    rw [hPdef2]; linarith
  have h4 : (2 * x) ^ 2 ≤ (Y * (1 + y)) ^ 2 := pow_le_pow_left₀ (by linarith) hYy2 2
  have h5 : 2 * y ≤ Y ^ 2 / 2 * (1 + y) ^ 2 := by nlinarith
  have h6 : (1 + y) ^ 2 ≤ (1 + Y ^ 2 / (2 - Y) ^ 2) ^ 2 :=
    pow_le_pow_left₀ (by linarith) (by linarith) 2
  have h7 : Y ^ 2 / 2 * (1 + y) ^ 2 ≤ PsiA Y := by
    unfold PsiA
    exact mul_le_mul_of_nonneg_left h6 (by positivity)
  linarith

/-- (S2) Carré fin exact, sous (m0)-(m2) seulement, quand P(d) ≤ log 2. -/
theorem sq_fine_exact (s : ℕ → ℝ) (d : ℕ) (hd : 3 ≤ d)
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k)
    (h2 : ∀ k : ℕ, 3 ≤ k → s (2 * k) ≤ s k ^ 2)
    (hp : Pseq s d ≤ Real.log 2) :
    Pseq s (2 * d) ≤ Psi (Pseq s d) := by
  have hx := h0 d hd
  have hy := h0 (2 * d) (by omega)
  have hz := h0 (2 * (2 * d)) (by omega)
  have hyx := h1 d (2 * d) hd (by omega)
  have hyx2 := h2 d hd
  have hep := A6_exp_P s d hd h0 h1
  have hPl := A6_P_nonneg s d hd h0 h1
  have hp0 : 0 ≤ Pseq s d := le_trans (Real.log_nonneg (by linarith)) hPl
  have hPdef : Pseq s d = 2 * Real.log (1 + s d) - Real.log (1 + s (2 * d)) := rfl
  have hPdef2 : Pseq s (2 * d) = 2 * Real.log (1 + s (2 * d)) - Real.log (1 + s (2 * (2 * d))) := rfl
  generalize s d = x at *
  generalize s (2 * d) = y at *
  generalize s (2 * (2 * d)) = z at *
  have hy1 : y ≤ 1 := by
    by_contra hcon
    push_neg at hcon
    have l1 : Real.log (1 + y) ≤ Real.log (1 + x) := Real.log_le_log (by linarith) (by linarith)
    have l2 : Real.log 2 < Real.log (1 + y) := Real.log_lt_log (by norm_num) (by linarith)
    linarith
  have hexp2 : Real.exp (Pseq s d) ≤ 2 := by
    calc Real.exp (Pseq s d) ≤ Real.exp (Real.log 2) := Real.exp_le_exp.mpr hp
      _ = 2 := Real.exp_log (by norm_num)
  set Y := Real.exp (Pseq s d) - 1 with hYdef
  have hY0 : 0 ≤ Y := by have := Real.one_le_exp hp0; linarith
  have hY1 : Y ≤ 1 := by linarith
  have hYy : Y * (1 + y) = 2 * x + x ^ 2 - y := by
    have : Real.exp (Pseq s d) = Y + 1 := by rw [hYdef]; ring
    rw [this] at hep; nlinarith
  set q := Real.sqrt y with hq
  have hq0 : 0 ≤ q := Real.sqrt_nonneg y
  have hqq : q ^ 2 = y := Real.sq_sqrt hy
  have hqx : q ≤ x := by
    have := Real.sqrt_le_sqrt hyx2
    rwa [Real.sqrt_sq hx] at this
  have hYq : 2 * q ≤ Y * (1 + q ^ 2) := by
    rw [hqq, hYy]; nlinarith
  have hq1 : q ≤ 1 := by nlinarith
  have h1y : 0 < 1 + y := by linarith
  have hkey : (1 + y) ^ 2 * (1 - Y ^ 2) ≤ (1 - y) ^ 2 := by
    have h4 : (2 * q) ^ 2 ≤ (Y * (1 + q ^ 2)) ^ 2 := pow_le_pow_left₀ (by linarith) hYq 2
    rw [← hqq]
    nlinarith
  have hr : Real.sqrt (1 - Y ^ 2) ≤ (1 - y) / (1 + y) := by
    rw [Real.sqrt_le_iff]
    refine ⟨div_nonneg (by linarith) h1y.le, ?_⟩
    rw [div_pow, le_div_iff₀ (by positivity)]
    linarith
  have hr2 : (1 + y) * (1 + Real.sqrt (1 - Y ^ 2)) ≤ 2 := by
    have := (le_div_iff₀ h1y).mp hr
    nlinarith
  have hr0 : 0 ≤ Real.sqrt (1 - Y ^ 2) := Real.sqrt_nonneg _
  have h3 : 1 + y ≤ 2 / (1 + Real.sqrt (1 - Y ^ 2)) := by
    rw [le_div_iff₀ (by linarith)]; linarith
  have h8 : Real.log (1 + y) ≤ Real.log (2 / (1 + Real.sqrt (1 - Y ^ 2))) :=
    Real.log_le_log h1y h3
  have hlz : 0 ≤ Real.log (1 + z) := Real.log_nonneg (by linarith)
  unfold Psi
  rw [hPdef2]
  change _ ≤ 2 * Real.log (2 / (1 + Real.sqrt (1 - Y ^ 2)))
  linarith

/-- (S3) Optimalité du carré fin : pour tout p ∈ [0, log 2] et tout d ≥ 3, une suite vérifiant (m0)-(m2)
a P(d) = p et P(2d) = Ψ(p) (témoin : s = 1 avant d, u sur [d, 2d), u² sur [2d, 4d), 0 ensuite). -/
theorem sq_fine_optimal (p : ℝ) (hp0 : 0 ≤ p) (hp : p ≤ Real.log 2) (d : ℕ) (hd : 3 ≤ d) :
    ∃ s : ℕ → ℝ, (∀ k : ℕ, 3 ≤ k → 0 ≤ s k) ∧ (∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k) ∧
      (∀ k : ℕ, 3 ≤ k → s (2 * k) ≤ s k ^ 2) ∧ Pseq s d = p ∧ Pseq s (2 * d) = Psi p := by
  have hexp2 : Real.exp p ≤ 2 := by
    calc Real.exp p ≤ Real.exp (Real.log 2) := Real.exp_le_exp.mpr hp
      _ = 2 := Real.exp_log (by norm_num)
  set Y := Real.exp p - 1 with hYdef
  have hY0 : 0 ≤ Y := by have := Real.one_le_exp hp0; linarith
  have hY1 : Y ≤ 1 := by linarith
  set r := Real.sqrt (1 - Y ^ 2) with hrdef
  have hr0 : 0 ≤ r := Real.sqrt_nonneg _
  have hrr : r ^ 2 = 1 - Y ^ 2 := Real.sq_sqrt (by nlinarith)
  have hr1 : r ≤ 1 := by nlinarith
  have hr1' : 0 < 1 + r := by linarith
  set u := Y / (1 + r) with hudef
  have hu1 : u * (1 + r) = Y := by rw [hudef]; field_simp
  have hu0 : 0 ≤ u := div_nonneg hY0 hr1'.le
  have hu1' : u ≤ 1 := by rw [hudef, div_le_one hr1']; linarith
  have hA : (1 + u ^ 2) * (1 + r) = 2 := by
    have : u ^ 2 * (1 + r) = 1 - r := by
      have h : (u * (1 + r)) ^ 2 = Y ^ 2 := by rw [hu1]
      have : (1 + r) * (u ^ 2 * (1 + r)) = (1 + r) * (1 - r) := by nlinarith
      exact mul_left_cancel₀ hr1'.ne' this
    nlinarith
  have hB : (1 + u) ^ 2 = (1 + u ^ 2) * Real.exp p := by
    have : Real.exp p = Y + 1 := by rw [hYdef]; ring
    rw [this]
    have : (1 + r) * ((1 + u) ^ 2) = (1 + r) * ((1 + u ^ 2) * (Y + 1)) := by
      nlinarith
    exact mul_left_cancel₀ hr1'.ne' this
  have hu2 : u ^ 2 ≤ u := by nlinarith
  have hu20 : 0 ≤ u ^ 2 := by positivity
  set s : ℕ → ℝ := fun k => if k < d then 1 else if k < 2 * d then u else if k < 4 * d then u ^ 2 else 0 with hs
  have e1 : ¬ d < d := by omega
  have e2 : d < 2 * d := by omega
  have e4 : ¬ 2 * d < 2 * d := by omega
  have e5 : 2 * d < 4 * d := by omega
  have e6 : ¬ 2 * (2 * d) < 2 * d := by omega
  have e7 : ¬ 2 * (2 * d) < 4 * d := by omega
  have v1 : s d = u := by simp only [hs]; rw [if_neg e1, if_pos e2]
  have v2 : s (2 * d) = u ^ 2 := by simp only [hs]; rw [if_neg e4, if_neg (by omega), if_pos e5]
  have v3 : s (2 * (2 * d)) = 0 := by simp only [hs]; rw [if_neg (by omega), if_neg e6, if_neg e7]
  have hlog : 2 * Real.log (1 + u) = Real.log (1 + u ^ 2) + p := by
    have := congrArg Real.log hB
    rw [Real.log_pow, Real.log_mul (by positivity) (Real.exp_pos p).ne', Real.log_exp] at this
    push_cast at this
    linarith
  refine ⟨s, ?_, ?_, ?_, ?_, ?_⟩
  · intro k _
    simp only [hs]
    split_ifs <;> linarith
  · intro k k' hk hkk
    simp only [hs]
    split_ifs <;> first | omega | linarith
  · intro k hk
    simp only [hs]
    split_ifs <;> first | omega | nlinarith
  · unfold Pseq
    rw [v1, v2]; linarith
  · unfold Pseq Psi
    rw [v2, v3]
    have : 2 / (1 + Real.sqrt (1 - (Real.exp p - 1) ^ 2)) = 1 + u ^ 2 := by
      rw [div_eq_iff hr1'.ne']; linarith
    rw [this]; simp

/-- (S5) a₃(n) ≤ Δ(n) (et 0 ≤ a₃(n)). -/
theorem a3_le_Delta (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n) :
    0 ≤ Q F (2 * n) (2 * n) (2 * n) n ∧ Q F (2 * n) (2 * n) (2 * n) n ≤ Delta F n := by
  have hpos : ∀ a b c d, 3 ≤ a → 3 ≤ b → 3 ≤ c → 3 ≤ d → 0 ≤ Q F a b c d := by
    intro a b c d ha hb hc hd
    obtain ⟨s, L, h0, h1, h2, hF'⟩ := hF a b c ha hb hc
    have hQ : Q F a b c d = Pseq s d := by
      unfold Q Pseq
      rw [hF' d hd, hF' (2 * d) (by omega)]
      push_cast; ring
    rw [hQ]
    exact le_trans (Real.log_nonneg (by linarith [h0 d hd])) (A6_P_nonneg s d hd h0 h1)
  have h2 : 3 ≤ 2 * n := by omega
  unfold Q at hpos ⊢
  unfold Delta
  have e1 : F (2 * n) n n n = F n n n (2 * n) := (hs12 (2 * n) n n n).trans ((hs23 n (2 * n) n n).trans ((hs34 n n (2 * n) n)))
  have e2 : F (2 * n) n n (2 * n) = F n n (2 * n) (2 * n) := (hs12 (2 * n) n n (2 * n)).trans ((hs23 n (2 * n) n (2 * n)))
  have e3 : F (2 * n) (2 * n) n n = F n n (2 * n) (2 * n) := (hs23 (2 * n) (2 * n) n n).trans ((hs12 (2 * n) n (2 * n) n).trans ((hs34 n (2 * n) (2 * n) n).trans ((hs23 n (2 * n) n (2 * n)))))
  have e4 : F (2 * n) (2 * n) n (2 * n) = F n (2 * n) (2 * n) (2 * n) := (hs23 (2 * n) (2 * n) n (2 * n)).trans ((hs12 (2 * n) n (2 * n) (2 * n)))
  have e5 : F (2 * n) (2 * n) (2 * n) n = F n (2 * n) (2 * n) (2 * n) := (hs34 (2 * n) (2 * n) (2 * n) n).trans ((hs23 (2 * n) (2 * n) n (2 * n)).trans ((hs12 (2 * n) n (2 * n) (2 * n))))
  have q1 := hpos n n n n hn hn hn hn
  have q2 := hpos (2 * n) n n n h2 hn hn hn
  have q3 := hpos (2 * n) (2 * n) n n h2 h2 hn hn
  have q4 := hpos (2 * n) (2 * n) (2 * n) n h2 h2 h2 hn
  have hdec : 16 * F n n n n - F (2 * n) (2 * n) (2 * n) (2 * n) =
      8 * (2 * F n n n n - F n n n (2 * n)) + 4 * (2 * F (2 * n) n n n - F (2 * n) n n (2 * n)) +
      2 * (2 * F (2 * n) (2 * n) n n - F (2 * n) (2 * n) n (2 * n)) + (2 * F (2 * n) (2 * n) (2 * n) n - F (2 * n) (2 * n) (2 * n) (2 * n)) := by
    rw [e1, e2, e3, e4, e5]; ring
  refine ⟨q4, ?_⟩
  rw [hdec]; linarith


/-! ===== Statements (S4) and (S6), with two auxiliary statements (`Chain46`, `chain46`) that separate the numerical chain
from the structural reduction. Auxiliary lemmas have the prefix `B6_`. ===== -/

/-- The numerical chain in rational form: `x = a₃(n) ≤ 1/46`, `B_j` the defects `G_j = P_{((4n)^j,(2n)^{3-j})}(n)`, `A_j` the
defects `P_{((4n)^j,(2n)^{3-j})}(2n)`; the fine square (S1) is assumed in the conditional form in which it is available
(`Y_j = e^{B_j} - 1 < 2`). Conclusion: `a₃(2n) = A₃ ≤ 43 x²` and `Δ(2n) = 8A₀ + 4A₁ + 2A₂ + A₃ ≤ 74 x²`. -/
def Chain46 : Prop :=
  ∀ x B0 B1 B2 B3 A0 A1 A2 A3 : ℝ, 0 ≤ x → x ≤ 1 / 46 → B0 = x →
    0 ≤ B1 → 0 ≤ B2 → 0 ≤ B3 → 0 ≤ A0 → 0 ≤ A1 → 0 ≤ A2 → 0 ≤ A3 →
    B1 ≤ 2 * B0 + A0 → B2 ≤ 2 * B1 + A1 → B3 ≤ 2 * B2 + A2 →
    (Real.exp B0 - 1 < 2 → A0 ≤ PsiA (Real.exp B0 - 1)) →
    (Real.exp B1 - 1 < 2 → A1 ≤ PsiA (Real.exp B1 - 1)) →
    (Real.exp B2 - 1 < 2 → A2 ≤ PsiA (Real.exp B2 - 1)) →
    (Real.exp B3 - 1 < 2 → A3 ≤ PsiA (Real.exp B3 - 1)) →
    A3 ≤ 43 * x ^ 2 ∧ 8 * A0 + 4 * A1 + 2 * A2 + A3 ≤ 74 * x ^ 2

/-- Statement (S1), with the prefix `B6_`. -/
theorem B6_sq_fine_alg (s : ℕ → ℝ) (d : ℕ) (hd : 3 ≤ d)
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k)
    (h2 : ∀ k : ℕ, 3 ≤ k → s (2 * k) ≤ s k ^ 2)
    (hY : Real.exp (Pseq s d) - 1 < 2) :
    Pseq s (2 * d) ≤ PsiA (Real.exp (Pseq s d) - 1) := by
  have hx0 : 0 ≤ s d := h0 d hd
  have hy0 : 0 ≤ s (2 * d) := h0 (2 * d) (by omega)
  have hz0 : 0 ≤ s (2 * (2 * d)) := h0 (2 * (2 * d)) (by omega)
  have hyx : s (2 * d) ≤ s d := h1 d (2 * d) hd (by omega)
  have hyx2 : s (2 * d) ≤ s d ^ 2 := h2 d hd
  set x := s d with hxdef
  set y := s (2 * d) with hydef
  set z := s (2 * (2 * d)) with hzdef
  have hx1 : 0 < 1 + x := by linarith
  have hy1 : 0 < 1 + y := by linarith
  have hz1 : 0 < 1 + z := by linarith
  have hlog : Real.log (1 + y) ≤ Real.log (1 + x) := Real.log_le_log hy1 (by linarith)
  have hlx : 0 ≤ Real.log (1 + x) := Real.log_nonneg (by linarith)
  have hP : Pseq s d = 2 * Real.log (1 + x) - Real.log (1 + y) := rfl
  have hP2 : Pseq s (2 * d) = 2 * Real.log (1 + y) - Real.log (1 + z) := rfl
  have hp0 : 0 ≤ Pseq s d := by rw [hP]; linarith
  have hexp : Real.exp (Pseq s d) = (1 + x) ^ 2 / (1 + y) := by
    rw [hP, Real.exp_sub, show 2 * Real.log (1 + x) = Real.log (1 + x) + Real.log (1 + x) by ring,
      Real.exp_add, Real.exp_log hx1, Real.exp_log hy1]
    ring
  set Y := Real.exp (Pseq s d) - 1 with hYdef
  have hY0 : 0 ≤ Y := by
    have := Real.add_one_le_exp (Pseq s d); linarith
  have hYy : Y * (1 + y) = 2 * x + x ^ 2 - y := by
    rw [hYdef, hexp]; field_simp; ring
  have hY1 : 2 * x ≤ Y * (1 + y) := by rw [hYy]; nlinarith
  have hY2 : 2 * x ≤ Y * (1 + x) := by nlinarith
  have h2Y : 0 < 2 - Y := by linarith
  have hxu : x ≤ Y / (2 - Y) := by
    rw [le_div_iff₀ h2Y]; nlinarith
  have hu0 : 0 ≤ Y / (2 - Y) := div_nonneg hY0 h2Y.le
  have hxu2 : x ^ 2 ≤ (Y / (2 - Y)) ^ 2 := pow_le_pow_left₀ hx0 hxu 2
  have hy_u : 1 + y ≤ 1 + (Y / (2 - Y)) ^ 2 := by linarith
  have hlogy : Real.log (1 + y) ≤ y := by
    have := Real.log_le_sub_one_of_pos hy1; linarith
  have hlz : 0 ≤ Real.log (1 + z) := Real.log_nonneg (by linarith)
  have hstep1 : Pseq s (2 * d) ≤ 2 * x ^ 2 := by rw [hP2]; nlinarith
  have hsq1 : (2 * x) ^ 2 ≤ (Y * (1 + y)) ^ 2 := pow_le_pow_left₀ (by linarith) hY1 2
  have hsq2 : (1 + y) ^ 2 ≤ (1 + (Y / (2 - Y)) ^ 2) ^ 2 := pow_le_pow_left₀ hy1.le hy_u 2
  have hfin : 2 * x ^ 2 ≤ PsiA Y := by
    unfold PsiA
    rw [← div_pow]
    have e1 : 2 * x ^ 2 ≤ Y ^ 2 * (1 + y) ^ 2 / 2 := by nlinarith
    have e2 : Y ^ 2 * (1 + y) ^ 2 / 2 ≤ Y ^ 2 / 2 * (1 + (Y / (2 - Y)) ^ 2) ^ 2 := by
      have : Y ^ 2 * (1 + y) ^ 2 ≤ Y ^ 2 * (1 + (Y / (2 - Y)) ^ 2) ^ 2 :=
        mul_le_mul_of_nonneg_left hsq2 (sq_nonneg _)
      linarith
    linarith
  exact hstep1.trans hfin

theorem B6_step (x B A g k r a : ℝ) (hx0 : 0 ≤ x) (hx1 : x ≤ 1 / 46) (hB0 : 0 ≤ B) (hBg : B ≤ g * x)
    (hA : Real.exp B - 1 < 2 → A ≤ PsiA (Real.exp B - 1))
    (hg : 0 ≤ g) (hg1 : g / 46 ≤ 1) (hk : g * (1 + g / 92 + 2 * g ^ 2 / 19044) ≤ k)
    (hk2 : k / 46 < 2) (hr : (k / 46) / (2 - k / 46) ≤ r) (ha : k ^ 2 * (1 + r ^ 2) ^ 2 / 2 ≤ a) :
    A ≤ a * x ^ 2 := by
  have hk0 : 0 ≤ k := le_trans (by positivity) hk
  have hgx : g * x ≤ g / 46 := by nlinarith
  have hB1 : B ≤ 1 := by linarith
  have hexp := Real.exp_bound' hB0 hB1 (n := 3) (by norm_num)
  simp [Finset.sum_range_succ, Nat.factorial] at hexp
  have hE : Real.exp B - 1 ≤ B * (1 + B / 2 + 2 * B ^ 2 / 9) := by nlinarith
  have hBB : B * (1 + B / 2 + 2 * B ^ 2 / 9) ≤ (g * x) * (1 + g / 92 + 2 * g ^ 2 / 19044) := by
    have h1 : B / 2 ≤ g / 92 := by linarith
    have h2 : B ^ 2 ≤ (g / 46) ^ 2 := pow_le_pow_left₀ hB0 (by linarith) 2
    have h3 : 1 + B / 2 + 2 * B ^ 2 / 9 ≤ 1 + g / 92 + 2 * g ^ 2 / 19044 := by nlinarith
    exact mul_le_mul hBg h3 (by positivity) (by nlinarith)
  have hYk : Real.exp B - 1 ≤ k * x := by
    have : (g * x) * (1 + g / 92 + 2 * g ^ 2 / 19044) = x * (g * (1 + g / 92 + 2 * g ^ 2 / 19044)) := by ring
    have h4 : x * (g * (1 + g / 92 + 2 * g ^ 2 / 19044)) ≤ x * k := mul_le_mul_of_nonneg_left hk hx0
    nlinarith
  have hkx : k * x ≤ k / 46 := by nlinarith
  have hY0 : 0 ≤ Real.exp B - 1 := by have := Real.add_one_le_exp B; linarith
  have hYlt : Real.exp B - 1 < 2 := by linarith
  have hAY := hA hYlt
  set Y := Real.exp B - 1 with hYdef
  have h2Y : 0 < 2 - Y := by linarith
  have h2Y0 : 0 < 2 - k / 46 := by linarith
  have hYk46 : Y ≤ k / 46 := by linarith
  have hu : Y / (2 - Y) ≤ r := by
    refine le_trans ?_ hr
    rw [div_le_div_iff₀ h2Y h2Y0]; nlinarith
  have hu0 : 0 ≤ Y / (2 - Y) := div_nonneg hY0 h2Y.le
  have hu2 : (Y / (2 - Y)) ^ 2 ≤ r ^ 2 := pow_le_pow_left₀ hu0 hu 2
  have hP : PsiA Y ≤ (k * x) ^ 2 / 2 * (1 + r ^ 2) ^ 2 := by
    unfold PsiA
    rw [← div_pow]
    have a1 : Y ^ 2 ≤ (k * x) ^ 2 := pow_le_pow_left₀ hY0 hYk 2
    have a2 : (1 + (Y / (2 - Y)) ^ 2) ^ 2 ≤ (1 + r ^ 2) ^ 2 :=
      pow_le_pow_left₀ (by positivity) (by linarith) 2
    exact mul_le_mul (by linarith) a2 (by positivity) (by positivity)
  have : (k * x) ^ 2 / 2 * (1 + r ^ 2) ^ 2 = (k ^ 2 * (1 + r ^ 2) ^ 2 / 2) * x ^ 2 := by ring
  have hax : (k ^ 2 * (1 + r ^ 2) ^ 2 / 2) * x ^ 2 ≤ a * x ^ 2 :=
    mul_le_mul_of_nonneg_right ha (sq_nonneg x)
  linarith

/-- The numerical chain holds (pure real arithmetic). -/
theorem chain46 : Chain46 := by
  intro x B0 B1 B2 B3 A0 A1 A2 A3 hx0 hx1 hB0 hB1 hB2 hB3 hA0 hA1 hA2 hA3 r1 r2 r3 s0 s1 s2 s3
  have hB0' : 0 ≤ B0 := by rw [hB0]; exact hx0
  have c0 : A0 ≤ (639/1250) * x ^ 2 :=
    B6_step x B0 A0 1 (1011/1000) (139/12500) (639/1250) hx0 hx1 hB0' (by rw [hB0]; linarith) s0
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  have b1 : B1 ≤ (1257/625) * x := by nlinarith
  have c1 : A1 ≤ (529/250) * x ^ 2 :=
    B6_step x B1 A1 (1257/625) (20561/10000) (1143/50000) (529/250) hx0 hx1 hB1 b1 s1
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  have b2 : B2 ≤ (10171/2500) * x := by nlinarith
  have c2 : A2 ≤ (90969/10000) * x ^ 2 :=
    B6_step x B2 A2 (10171/2500) (21277/5000) (97/2000) (90969/10000) hx0 hx1 hB2 b2 s2
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  have b3 : B3 ≤ (41673/5000) * x := by nlinarith
  have c3 : A3 ≤ (53617/1250) * x ^ 2 :=
    B6_step x B3 A3 (41673/5000) (18301/2000) (2209/20000) (53617/1250) hx0 hx1 hB3 b3 s3
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  have hx2 : 0 ≤ x ^ 2 := sq_nonneg x
  constructor <;> nlinarith

/-- On a section with sides ≥ 3, `Q` is `Pseq` of the section sequence. -/
theorem B6_sec (F : ℕ → ℕ → ℕ → ℕ → ℝ) (hF : HypSeq3 F) (a b c : ℕ) (ha : 3 ≤ a) (hb : 3 ≤ b) (hc : 3 ≤ c) :
    ∃ s : ℕ → ℝ, (∀ k : ℕ, 3 ≤ k → 0 ≤ s k) ∧ (∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k) ∧
      (∀ k : ℕ, 3 ≤ k → s (2 * k) ≤ s k ^ 2) ∧ ∀ d : ℕ, 3 ≤ d → Q F a b c d = Pseq s d := by
  obtain ⟨s, L, h0, h1, h2, hFd⟩ := hF a b c ha hb hc
  refine ⟨s, h0, h1, h2, fun d hd => ?_⟩
  unfold Q Pseq
  rw [hFd d hd, hFd (2 * d) (by omega)]
  push_cast
  ring

theorem B6_Qnn (F : ℕ → ℕ → ℕ → ℕ → ℝ) (hF : HypSeq3 F) (a b c d : ℕ) (ha : 3 ≤ a) (hb : 3 ≤ b) (hc : 3 ≤ c)
    (hd : 3 ≤ d) : 0 ≤ Q F a b c d := by
  obtain ⟨s, h0, h1, h2, hQ⟩ := B6_sec F hF a b c ha hb hc
  rw [hQ d hd]
  unfold Pseq
  have hx := h0 d hd
  have hy := h0 (2 * d) (by omega)
  have hyx : s (2 * d) ≤ s d := h1 d (2 * d) hd (by omega)
  have : Real.log (1 + s (2 * d)) ≤ Real.log (1 + s d) := Real.log_le_log (by linarith) (by linarith)
  have : 0 ≤ Real.log (1 + s d) := Real.log_nonneg (by linarith)
  linarith

theorem B6_Asq (F : ℕ → ℕ → ℕ → ℕ → ℝ) (hF : HypSeq3 F) (a b c n : ℕ) (ha : 3 ≤ a) (hb : 3 ≤ b) (hc : 3 ≤ c)
    (hn : 3 ≤ n) :
    Real.exp (Q F a b c n) - 1 < 2 → Q F a b c (2 * n) ≤ PsiA (Real.exp (Q F a b c n) - 1) := by
  obtain ⟨s, h0, h1, h2, hQ⟩ := B6_sec F hF a b c ha hb hc
  rw [hQ n hn, hQ (2 * n) (by omega)]
  exact B6_sq_fine_alg s n hn h0 h1 h2

/-- Structural reduction of (S4) to the numerical chain: symmetry of `F`, the sequence form, the rectangle identity
and the fine square (S1) on each section. -/
theorem a3_doublement_of_chain (hc : Chain46) (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (hx : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46) :
    Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 43 * (Q F (2 * n) (2 * n) (2 * n) n) ^ 2 ∧
      Delta F (2 * n) ≤ 74 * (Q F (2 * n) (2 * n) (2 * n) n) ^ 2 := by
  have h2 : 3 ≤ 2 * n := by omega
  have h4 : 3 ≤ 2 * (2 * n) := by omega
  have e5 : F (2 * n) (2 * n) (2 * n) n = F n (2 * n) (2 * n) (2 * n) := (hs34 (2 * n) (2 * n) (2 * n) n).trans ((hs23 (2 * n) (2 * n) n (2 * n)).trans ((hs12 (2 * n) n (2 * n) (2 * n))))
  have e6 : F (2 * (2 * n)) (2 * n) (2 * n) n = F n (2 * n) (2 * n) (2 * (2 * n)) := (hs12 (2 * (2 * n)) (2 * n) (2 * n) n).trans ((hs23 (2 * n) (2 * (2 * n)) (2 * n) n).trans ((hs34 (2 * n) (2 * n) (2 * (2 * n)) n).trans ((hs23 (2 * n) (2 * n) n (2 * (2 * n))).trans ((hs12 (2 * n) n (2 * n) (2 * (2 * n)))))))
  have e7 : F (2 * n) (2 * n) (2 * n) (2 * (2 * n)) = F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) := (hs34 (2 * n) (2 * n) (2 * n) (2 * (2 * n))).trans ((hs23 (2 * n) (2 * n) (2 * (2 * n)) (2 * n)).trans ((hs12 (2 * n) (2 * (2 * n)) (2 * n) (2 * n))))
  have e8 : F (2 * (2 * n)) (2 * n) (2 * n) n = F (2 * (2 * n)) n (2 * n) (2 * n) := (hs34 (2 * (2 * n)) (2 * n) (2 * n) n).trans ((hs23 (2 * (2 * n)) (2 * n) n (2 * n)))
  have e9 : F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n = F (2 * (2 * n)) n (2 * n) (2 * (2 * n)) := (hs23 (2 * (2 * n)) (2 * (2 * n)) (2 * n) n).trans ((hs34 (2 * (2 * n)) (2 * n) (2 * (2 * n)) n).trans ((hs23 (2 * (2 * n)) (2 * n) n (2 * (2 * n)))))
  have e10 : F (2 * (2 * n)) (2 * n) (2 * n) (2 * (2 * n)) = F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) := (hs34 (2 * (2 * n)) (2 * n) (2 * n) (2 * (2 * n))).trans ((hs23 (2 * (2 * n)) (2 * n) (2 * (2 * n)) (2 * n)))
  have e11 : F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n = F (2 * (2 * n)) (2 * (2 * n)) n (2 * n) := (hs34 (2 * (2 * n)) (2 * (2 * n)) (2 * n) n)
  have e12 : F (2 * (2 * n)) (2 * (2 * n)) n (2 * (2 * n)) = F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n := (hs34 (2 * (2 * n)) (2 * (2 * n)) n (2 * (2 * n)))
  have e13 : F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * (2 * n)) = F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) := (hs34 (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * (2 * n)))
  have xA := B6_Qnn F hF n (2 * n) (2 * n) (2 * n) hn h2 h2 h2
  have xB := B6_Qnn F hF (2 * (2 * n)) n (2 * n) (2 * n) h4 hn h2 h2
  have xC := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) n (2 * n) h4 h4 hn h2
  have hB1n := B6_Qnn F hF (2 * (2 * n)) (2 * n) (2 * n) n h4 h2 h2 hn
  have hB2n := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) (2 * n) n h4 h4 h2 hn
  have hB3n := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n h4 h4 h4 hn
  have hB0n := B6_Qnn F hF (2 * n) (2 * n) (2 * n) n h2 h2 h2 hn
  have hA0n := B6_Qnn F hF (2 * n) (2 * n) (2 * n) (2 * n) h2 h2 h2 h2
  have hA1n := B6_Qnn F hF (2 * (2 * n)) (2 * n) (2 * n) (2 * n) h4 h2 h2 h2
  have hA2n := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) h4 h4 h2 h2
  have hA3n := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) h4 h4 h4 h2
  have s0 := B6_Asq F hF (2 * n) (2 * n) (2 * n) n h2 h2 h2 hn
  have s1 := B6_Asq F hF (2 * (2 * n)) (2 * n) (2 * n) n h4 h2 h2 hn
  have s2 := B6_Asq F hF (2 * (2 * n)) (2 * (2 * n)) (2 * n) n h4 h4 h2 hn
  have s3 := B6_Asq F hF (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n h4 h4 h4 hn
  have hD2 : Delta F (2 * n) =
      8 * Q F (2 * n) (2 * n) (2 * n) (2 * n) + 4 * Q F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) +
      2 * Q F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) + Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) := by
    unfold Delta Q
    rw [e7, e10, e13]; ring
  have hB1 : Q F (2 * (2 * n)) (2 * n) (2 * n) n ≤ 2 * Q F (2 * n) (2 * n) (2 * n) n + Q F (2 * n) (2 * n) (2 * n) (2 * n) := by
    unfold Q at xA ⊢
    have r : 2 * F (2 * (2 * n)) (2 * n) (2 * n) n - F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) = 2 * (2 * F (2 * n) (2 * n) (2 * n) n - F (2 * n) (2 * n) (2 * n) (2 * n))
        - 2 * (2 * F n (2 * n) (2 * n) (2 * n) - F n (2 * n) (2 * n) (2 * (2 * n))) + (2 * F (2 * n) (2 * n) (2 * n) (2 * n) - F (2 * n) (2 * n) (2 * n) (2 * (2 * n))) := by
      rw [e5, e6, e7]; ring
    linarith
  have hB2 : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n ≤ 2 * Q F (2 * (2 * n)) (2 * n) (2 * n) n + Q F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) := by
    unfold Q at xB ⊢
    have r : 2 * F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n - F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) = 2 * (2 * F (2 * (2 * n)) (2 * n) (2 * n) n - F (2 * (2 * n)) (2 * n) (2 * n) (2 * n))
        - 2 * (2 * F (2 * (2 * n)) n (2 * n) (2 * n) - F (2 * (2 * n)) n (2 * n) (2 * (2 * n))) + (2 * F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) - F (2 * (2 * n)) (2 * n) (2 * n) (2 * (2 * n))) := by
      rw [e8, e9, e10]; ring
    linarith
  have hB3 : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n ≤ 2 * Q F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n + Q F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) := by
    unfold Q at xC ⊢
    have r : 2 * F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n - F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) = 2 * (2 * F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n - F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n))
        - 2 * (2 * F (2 * (2 * n)) (2 * (2 * n)) n (2 * n) - F (2 * (2 * n)) (2 * (2 * n)) n (2 * (2 * n))) + (2 * F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) - F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * (2 * n))) := by
      rw [e11, e12, e13]; ring
    linarith
  have hcall := hc (Q F (2 * n) (2 * n) (2 * n) n) _ _ _ _ _ _ _ _ hB0n hx rfl hB1n hB2n hB3n hA0n hA1n hA2n hA3n
    hB1 hB2 hB3 s0 s1 s2 s3
  obtain ⟨c1, c2⟩ := hcall
  exact ⟨c1, by rw [hD2]; exact c2⟩

/-- (S4) Récurrence fermée sur a₃(n) = Q F (2n) (2n) (2n) n (temps n sur la section (2n)³) :
sous a₃(n) ≤ 1/46, a₃(2n) ≤ 43 a₃(n)² et Δ(2n) ≤ 74 a₃(n)². -/
theorem a3_doublement (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (hx : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46) :
    Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 43 * (Q F (2 * n) (2 * n) (2 * n) n) ^ 2 ∧
      Delta F (2 * n) ≤ 74 * (Q F (2 * n) (2 * n) (2 * n) n) ^ 2 := by
  exact a3_doublement_of_chain chain46 F hs12 hs23 hs34 hF n hn hx

/-- (S6) Un a₃ strictement positif qui ne décroît pas au doublement dépasse 1/46. -/
theorem a3_non_decroissant (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (hpos : 0 < Q F (2 * n) (2 * n) (2 * n) n)
    (hmon : Q F (2 * n) (2 * n) (2 * n) n ≤ Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n)) :
    1 / 46 < Q F (2 * n) (2 * n) (2 * n) n := by
  by_contra hcon
  have hle : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46 := not_lt.mp hcon
  have h := (a3_doublement F hs12 hs23 hs34 hF n hn hle).1
  nlinarith


/-! ===== Auxiliary lemmas for (S7) (prefix `C6_`) ===== -/
section C6aux
variable {F : ℕ → ℕ → ℕ → ℕ → ℝ}

/-- Finite telescoping with a uniform bound `A` on `Δ(2^K m)`: ratio `1/16`, no `tsum`. -/
lemma C6_tele {m : ℕ} (hm : 3 ≤ m) {A : ℝ} (hΔ : ∀ K : ℕ, Delta F (2 ^ K * m) ≤ A) :
    ∀ K : ℕ, Reciproque.fp F m m m m - Reciproque.fp F (2 ^ K * m) (2 ^ K * m) (2 ^ K * m) (2 ^ K * m) ≤
      A / (15 * (m : ℝ) ^ 4) * (1 - (1 / 16) ^ K) := by
  intro K
  have hmR : (0 : ℝ) < m := Nat.cast_pos.mpr (by omega)
  induction K with
  | zero => simp
  | succ K ih =>
    have hm0 : 0 < m := by omega
    have hmj : 3 ≤ 2 ^ K * m := le_trans hm (Nat.le_mul_of_pos_left m (by positivity))
    have e : 2 ^ (K + 1) * m = 2 * (2 ^ K * m) := by ring
    rw [e]
    have hdiff := Reciproque.fp_diff F (m := 2 ^ K * m) (by omega)
    have hx : (0 : ℝ) < 2 ^ K := by positivity
    have step1 : Reciproque.Delta F (2 ^ K * m) / (16 * ((2 ^ K * m : ℕ) : ℝ) ^ 4) ≤
        A / (16 * ((2 ^ K * m : ℕ) : ℝ) ^ 4) :=
      div_le_div_of_nonneg_right (hΔ K) (by push_cast; positivity)
    have h16 : (1 / 16 : ℝ) ^ K = 1 / ((2 : ℝ) ^ K) ^ 4 := by
      rw [show (16 : ℝ) = 2 ^ 4 by norm_num, ← pow_mul, mul_comm, pow_mul, one_div_pow]
    have eq1 : A / (16 * ((2 ^ K * m : ℕ) : ℝ) ^ 4) =
        A / (15 * (m : ℝ) ^ 4) * ((1 / 16) ^ K - (1 / 16) ^ (K + 1)) := by
      have h16' : (1 / 16 : ℝ) ^ (K + 1) = 1 / ((2 : ℝ) ^ K) ^ 4 / 16 := by rw [pow_succ, h16]; ring
      rw [h16', h16]
      push_cast
      field_simp
      ring
    have : Reciproque.fp F (2 ^ K * m) (2 ^ K * m) (2 ^ K * m) (2 ^ K * m) -
        Reciproque.fp F (2 * (2 ^ K * m)) (2 * (2 ^ K * m)) (2 * (2 ^ K * m)) (2 * (2 ^ K * m)) ≤
        A / (15 * (m : ℝ) ^ 4) * ((1 / 16) ^ K - (1 / 16) ^ (K + 1)) := by
      rw [hdiff]; linarith
    have e2 : A / (15 * (m : ℝ) ^ 4) * (1 - (1 / 16) ^ (K + 1)) =
        A / (15 * (m : ℝ) ^ 4) * (1 - (1 / 16) ^ K) +
        A / (15 * (m : ℝ) ^ 4) * ((1 / 16) ^ K - (1 / 16) ^ (K + 1)) := by ring
    linarith

variable (hs12 : ∀ a b c d, F a b c d = F b a c d) (hs23 : ∀ a b c d, F a b c d = F a c b d)
  (hs34 : ∀ a b c d, F a b c d = F a b d c) (hS : Plomberie.V3.HypSeq3 F)
include hs12 hs23 hs34 hS

/-- Interpolation with an abstract telescoping bound `c0`. -/
lemma C6_interp (m : ℕ) (hm : 3 ≤ m) {c0 : ℝ}
    (tele : ∀ J : ℕ, Reciproque.fp F m m m m -
      Reciproque.fp F (2 ^ J * m) (2 ^ J * m) (2 ^ J * m) (2 ^ J * m) ≤ c0)
    (a b c : ℕ) (ha : m ≤ a) (hb : m ≤ b) (hc : m ≤ c) (s : ℕ → ℝ) (L : ℝ)
    (hrep : Plomberie.V3.RepSeq3 F a b c s L) :
    Real.log (1 + s m) ≤ c0 * ((a : ℝ) * b * c * m) := by
  have hmR : (0 : ℝ) < m := Nat.cast_pos.mpr (by omega)
  have ha0 : 3 ≤ a := le_trans hm ha
  have hb0 : 3 ≤ b := le_trans hm hb
  have hc0 : 3 ≤ c := le_trans hm hc
  have haR : (0 : ℝ) < a := Nat.cast_pos.mpr (by omega)
  have hbR : (0 : ℝ) < b := Nat.cast_pos.mpr (by omega)
  have hcR : (0 : ℝ) < c := Nat.cast_pos.mpr (by omega)
  have hm0 : 0 < m := by omega
  have hLge : Reciproque.fp F m m m m - c0 ≤ L / ((a : ℝ) * b * c) := by
    by_contra hlt
    push Not at hlt
    set ε : ℝ := Reciproque.fp F m m m m - c0 - L / ((a : ℝ) * b * c) with hε
    have hεpos : 0 < ε := by rw [hε]; linarith
    set h1 : ℝ := Real.log (1 + s 3) with hh1
    have hh1nn : 0 ≤ h1 := Plomberie.V3.T5_h_nonneg hrep (le_refl 3)
    obtain ⟨M0, hM0⟩ := exists_nat_gt (h1 / (((a : ℝ) * b * c) * ε))
    obtain ⟨M, hMpos, hM⟩ : ∃ M : ℕ, 3 ≤ M ∧ h1 / (((a : ℝ) * b * c) * ε) < M :=
      ⟨M0 + 3, by omega, by
        have : (M0 : ℝ) ≤ ((M0 + 3 : ℕ) : ℝ) := by exact_mod_cast (by omega)
        linarith⟩
    have hMR : (0 : ℝ) < M := Nat.cast_pos.mpr (by omega)
    set J := a + b + c + M with hJ
    have hJlt : J < 2 ^ J := Nat.lt_two_pow_self
    have hbig : ∀ x : ℕ, x ≤ J → x ≤ 2 ^ J * m := fun x hx =>
      le_trans (le_trans hx hJlt.le) (Nat.le_mul_of_pos_right _ hm0)
    have hmono := Plomberie.V3.T5_mono_all hs12 hs23 hs34 hS ha0 hb0 hc0 hMpos
      (hbig a (by omega)) (hbig b (by omega)) (hbig c (by omega)) (hbig M (by omega))
    have hJm : 0 < 2 ^ J * m := by positivity
    have hrepM := Plomberie.V3.T5_fp_rep hrep ha0 hb0 hc0 hMpos
    have hhM : Real.log (1 + s M) ≤ h1 :=
      Plomberie.V3.T5_h_anti hrep (le_refl 3) hMpos
    have hq : Real.log (1 + s M) / ((a : ℝ) * b * c * M) < ε := by
      have : Real.log (1 + s M) / ((a : ℝ) * b * c * M) ≤ h1 / (((a : ℝ) * b * c) * M) := by
        apply div_le_div_of_nonneg_right hhM (by positivity)
      have h2 : h1 / (((a : ℝ) * b * c) * ε) < M := hM
      have h3 : h1 < M * (((a : ℝ) * b * c) * ε) := by
        rwa [div_lt_iff₀ (by positivity)] at h2
      have h4 : h1 / (((a : ℝ) * b * c) * M) < ε := by
        rw [div_lt_iff₀ (by positivity)]; nlinarith
      linarith
    have := tele J
    rw [hrepM] at hmono
    linarith
  have hmono2 := Plomberie.V3.T5_mono_all hs12 hs23 hs34 hS hm hm hm hm ha hb hc (le_refl m)
  have hrepm := Plomberie.V3.T5_fp_rep hrep ha0 hb0 hc0 hm
  rw [hrepm] at hmono2
  have hq : Real.log (1 + s m) / ((a : ℝ) * b * c * m) ≤ c0 := by linarith
  rw [div_le_iff₀ (by positivity)] at hq
  linarith

end C6aux

section C6rec
variable {F : ℕ → ℕ → ℕ → ℕ → ℝ}
variable (h4 : ∀ m : ℕ, 3 ≤ m → Q F (2 * m) (2 * m) (2 * m) m ≤ 1 / 46 →
      Q F (2 * (2 * m)) (2 * (2 * m)) (2 * (2 * m)) (2 * m) ≤ 43 * (Q F (2 * m) (2 * m) (2 * m) m) ^ 2 ∧
        Delta F (2 * m) ≤ 74 * (Q F (2 * m) (2 * m) (2 * m) m) ^ 2)
    (h5 : ∀ m : ℕ, 3 ≤ m → 0 ≤ Q F (2 * m) (2 * m) (2 * m) m ∧ Q F (2 * m) (2 * m) (2 * m) m ≤ Delta F m)
include h4 h5

lemma C6_x (n : ℕ) (hn : 3 ≤ n) (hD : Delta F n ≤ 1 / 46) :
    ∀ i : ℕ, 0 ≤ Q F (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 ^ i * n) ∧
      43 * Q F (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 ^ i * n) ≤ (43 * Delta F n) ^ (2 ^ i) := by
  have hD0 : 0 ≤ Delta F n := le_trans (h5 n hn).1 (h5 n hn).2
  have hq1 : 43 * Delta F n ≤ 1 := by linarith
  have hq0 : 0 ≤ 43 * Delta F n := by linarith
  intro i
  induction i with
  | zero =>
    simp only [pow_zero, one_mul, pow_one]
    exact ⟨(h5 n hn).1, by linarith [(h5 n hn).2]⟩
  | succ i ih =>
    obtain ⟨ih0, ih1⟩ := ih
    have hn0 : 0 < n := by omega
    have hmj : 3 ≤ 2 ^ i * n := le_trans hn (Nat.le_mul_of_pos_left n (by positivity))
    have e : 2 ^ (i + 1) * n = 2 * (2 ^ i * n) := by ring
    rw [e]
    have hle : (43 * Delta F n) ^ (2 ^ i) ≤ 43 * Delta F n := pow_le_of_le_one hq0 hq1 (by positivity)
    have hxs : Q F (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 ^ i * n) ≤ 1 / 46 := by
      have : 43 * Delta F n ≤ 43 / 46 := by linarith
      linarith
    obtain ⟨hA, _⟩ := h4 _ hmj hxs
    refine ⟨(h5 _ (by omega)).1, ?_⟩
    calc 43 * Q F (2 * (2 * (2 ^ i * n))) (2 * (2 * (2 ^ i * n))) (2 * (2 * (2 ^ i * n))) (2 * (2 ^ i * n))
        ≤ 43 * (43 * Q F (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 ^ i * n) ^ 2) := by linarith
      _ = (43 * Q F (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 * (2 ^ i * n)) (2 ^ i * n)) ^ 2 := by ring
      _ ≤ ((43 * Delta F n) ^ (2 ^ i)) ^ 2 := pow_le_pow_left₀ (by linarith) ih1 2
      _ = (43 * Delta F n) ^ (2 ^ (i + 1)) := by rw [← pow_mul, pow_succ]

lemma C6_delta (n : ℕ) (hn : 3 ≤ n) (hD : Delta F n ≤ 1 / 46) :
    ∀ i : ℕ, Delta F (2 ^ i * n) ≤ 74 / 1849 * (43 * Delta F n) ^ (2 ^ i) := by
  have hD0 : 0 ≤ Delta F n := le_trans (h5 n hn).1 (h5 n hn).2
  intro i
  cases i with
  | zero =>
    simp only [pow_zero, one_mul, pow_one]
    nlinarith
  | succ k =>
    have hn0 : 0 < n := by omega
    have hmj : 3 ≤ 2 ^ k * n := le_trans hn (Nat.le_mul_of_pos_left n (by positivity))
    have e : 2 ^ (k + 1) * n = 2 * (2 ^ k * n) := by ring
    rw [e]
    obtain ⟨hx0, hx1⟩ := C6_x h4 h5 n hn hD k
    have hq1 : 43 * Delta F n ≤ 1 := by linarith
    have hq0 : 0 ≤ 43 * Delta F n := by linarith
    have hle : (43 * Delta F n) ^ (2 ^ k) ≤ 43 * Delta F n := pow_le_of_le_one hq0 hq1 (by positivity)
    have hxs : Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n) ≤ 1 / 46 := by
      have : 43 * Delta F n ≤ 43 / 46 := by linarith
      linarith
    obtain ⟨_, hB⟩ := h4 _ hmj hxs
    have hsq : (43 * Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n)) ^ 2 ≤
        ((43 * Delta F n) ^ (2 ^ k)) ^ 2 := pow_le_pow_left₀ (by linarith) hx1 2
    have e2 : ((43 * Delta F n) ^ (2 ^ k)) ^ 2 = (43 * Delta F n) ^ (2 ^ (k + 1)) := by
      rw [← pow_mul, pow_succ]
    rw [e2] at hsq
    nlinarith

end C6rec

/-- (S7) from (S4) and (S5): decay bound on every cube `N ≥ n`, threshold 1/46, rate `43 Δ(n)`. -/
theorem trou_seuil46_of (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F)
    (h4 : ∀ m : ℕ, 3 ≤ m → Q F (2 * m) (2 * m) (2 * m) m ≤ 1 / 46 →
      Q F (2 * (2 * m)) (2 * (2 * m)) (2 * (2 * m)) (2 * m) ≤ 43 * (Q F (2 * m) (2 * m) (2 * m) m) ^ 2 ∧
        Delta F (2 * m) ≤ 74 * (Q F (2 * m) (2 * m) (2 * m) m) ^ 2)
    (h5 : ∀ m : ℕ, 3 ≤ m → 0 ≤ Q F (2 * m) (2 * m) (2 * m) m ∧ Q F (2 * m) (2 * m) (2 * m) m ≤ Delta F m)
    (n : ℕ) (hn : 3 ≤ n) (hD : Delta F n ≤ 1 / 46)
    (N : ℕ) (hN : n ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * n ≤ N ∧ N < 2 ^ (j + 1) * n ∧ s (2 ^ j * n) ≤ (43 * Delta F n) ^ (2 ^ j) := by
  have hnR : (0 : ℝ) < n := Nat.cast_pos.mpr (by omega)
  have hD0 : 0 ≤ Delta F n := le_trans (h5 n hn).1 (h5 n hn).2
  set q : ℝ := 43 * Delta F n with hq
  have hq0 : 0 ≤ q := by rw [hq]; positivity
  have hq1 : q ≤ 1 := by rw [hq]; linarith
  have hdiv : 0 < N / n := Nat.div_pos hN (by omega)
  set j := Nat.log 2 (N / n) with hj
  have hj1 : 2 ^ j ≤ N / n := Nat.pow_log_le_self 2 (by omega)
  have hj2 : N / n < 2 ^ (j + 1) := Nat.lt_pow_succ_log_self (by norm_num) (N / n)
  set p : ℕ := 2 ^ j with hp
  have hp0 : 0 < p := by positivity
  set m : ℕ := p * n with hm
  have hm0 : 0 < m := by positivity
  have hm3 : 3 ≤ m := le_trans hn (Nat.le_mul_of_pos_left n hp0)
  have hmN : m ≤ N := le_trans (Nat.mul_le_mul_right n hj1) (Nat.div_mul_le_self N n)
  have hNm : N < 2 * m := by
    have h1 : N < n * (N / n + 1) := Nat.lt_mul_div_succ N (by omega)
    have h2 : N / n + 1 ≤ 2 * p := by rw [hp]; rw [pow_succ] at hj2; omega
    calc N < n * (N / n + 1) := h1
      _ ≤ n * (2 * p) := Nat.mul_le_mul_left n h2
      _ = 2 * m := by rw [hm]; ring
  have hmeq : m = 2 ^ j * n := by rw [hm, hp]
  have hQ0 : 0 ≤ q ^ p := by positivity
  have hQ1 : q ^ p ≤ 1 := pow_le_one₀ hq0 hq1
  have hdel : ∀ K : ℕ, Delta F (2 ^ K * m) ≤ 74 / 1849 * q ^ p := by
    intro K
    have e : 2 ^ K * m = 2 ^ (j + K) * n := by rw [hmeq]; ring
    rw [e]
    have h1 := C6_delta h4 h5 n hn hD (j + K)
    have h2 : q ^ (2 ^ (j + K)) ≤ q ^ p := pow_le_pow_of_le_one hq0 hq1
      (Nat.pow_le_pow_right (by norm_num) (by omega))
    linarith
  have tele0 := C6_tele hm3 hdel
  set c0 : ℝ := 74 / 1849 * q ^ p / (15 * (m : ℝ) ^ 4) with hc0
  have tele : ∀ J : ℕ, Reciproque.fp F m m m m -
      Reciproque.fp F (2 ^ J * m) (2 ^ J * m) (2 ^ J * m) (2 ^ J * m) ≤ c0 := by
    intro J
    have h := tele0 J
    have hc0nn : 0 ≤ c0 := by rw [hc0]; positivity
    have hq' : (0 : ℝ) ≤ (1 / 16) ^ J := by positivity
    nlinarith
  have hI := C6_interp hs12 hs23 hs34 hF m hm3 tele N N N hmN hmN hmN s L hrep
  have hmR : (0 : ℝ) < m := Nat.cast_pos.mpr (by omega)
  have hNR : (N : ℝ) ≤ 2 * m := by exact_mod_cast hNm.le
  have hN0 : (0 : ℝ) ≤ N := by positivity
  have hN3 : (N : ℝ) * N * N * m ≤ 8 * (m : ℝ) ^ 4 := by
    have : (N : ℝ) * N * N ≤ (2 * m) * (2 * m) * (2 * m) := by gcongr
    have h' : (N : ℝ) * N * N * m ≤ (2 * m) * (2 * m) * (2 * m) * m :=
      mul_le_mul_of_nonneg_right this hmR.le
    nlinarith
  have hh : Real.log (1 + s m) ≤ q ^ p / 40 := by
    refine le_trans hI ?_
    have hc0nn : 0 ≤ c0 := by rw [hc0]; positivity
    have h1 : c0 * ((N : ℝ) * N * N * m) ≤ c0 * (8 * (m : ℝ) ^ 4) :=
      mul_le_mul_of_nonneg_left hN3 hc0nn
    have h2 : c0 * (8 * (m : ℝ) ^ 4) = 8 * 74 / (1849 * 15) * q ^ p := by
      rw [hc0]; field_simp
    have h3 : (8 * 74 / (1849 * 15) : ℝ) * q ^ p ≤ q ^ p / 40 := by
      nlinarith
    linarith
  have hh0 : 0 ≤ Real.log (1 + s m) := Plomberie.V3.T5_h_nonneg hrep hm3
  have hh1 : Real.log (1 + s m) ≤ 1 := by linarith
  have hpos : 0 < 1 + s m := by linarith [hrep.1 m hm3]
  have hexp : s m = Real.exp (Real.log (1 + s m)) - 1 := by
    rw [Real.exp_log hpos]; ring
  have hab := Real.abs_exp_sub_one_sub_id_le (x := Real.log (1 + s m))
    (by rw [abs_of_nonneg hh0]; exact hh1)
  have hsT : s m ≤ 2 * Real.log (1 + s m) := by
    have h5' := (abs_le.mp hab).2
    set x := Real.log (1 + s m)
    nlinarith
  refine ⟨j, ?_, ?_, ?_⟩
  · rw [← hmeq]; exact hmN
  · have : 2 ^ (j + 1) * n = 2 * m := by rw [hm, hp]; ring
    rw [this]; exact hNm
  · rw [← hmeq]; linarith

theorem _cle_S_C : True := by
  have _h := @trou_seuil46_of
  trivial



/-- (S7) Decay on all cubes N ≥ n: threshold 1/46, rate 43 Δ(n). -/
theorem trou_seq3_seuil46 (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n) (hD : Delta F n ≤ 1 / 46)
    (N : ℕ) (hN : n ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * n ≤ N ∧ N < 2 ^ (j + 1) * n ∧ s (2 ^ j * n) ≤ (43 * Delta F n) ^ (2 ^ j) := by
  exact trou_seuil46_of F hs12 hs23 hs34 hF
    (fun m hm hx => a3_doublement F hs12 hs23 hs34 hF m hm hx)
    (fun m hm => a3_le_Delta F hs12 hs23 hs34 hF m hm) n hn hD N hN s L hrep

theorem _cle_S7 : True := by
  have _h := @trou_seq3_seuil46
  trivial


end SeuilOptimal

/-! ===== Block 4: composition from one box, budget, parity ===== -/
namespace UneBoite

open Real

/-- (U1a) décroissance doublement exponentielle de a₃ sous la récurrence S4. -/
theorem compo_a3 (a D : ℕ → ℝ) (h0 : ∀ k, 0 ≤ a k)
    (hS4 : ∀ k, a k ≤ 1 / 46 → a (k + 1) ≤ 43 * (a k) ^ 2 ∧ D (k + 1) ≤ 74 * (a k) ^ 2)
    (ha : a 0 ≤ 1 / 46) :
    ∀ k, 43 * a k ≤ (43 * a 0) ^ (2 ^ k) := by
  intro k
  induction k with
  | zero => simp
  | succ k ih =>
    have hx0 : (0:ℝ) ≤ 43 * a 0 := mul_nonneg (by norm_num) (h0 0)
    have hx1 : 43 * a 0 ≤ 1 := by linarith [ha]
    have hpow : (43 * a 0) ^ (2 ^ k) ≤ 43 * a 0 := by
      calc (43 * a 0) ^ (2 ^ k) ≤ (43 * a 0) ^ 1 :=
            pow_le_pow_of_le_one hx0 hx1 Nat.one_le_two_pow
        _ = 43 * a 0 := pow_one _
    have hak : a k ≤ 1 / 46 := by linarith [ih, hpow, ha]
    have h1 : 43 * a (k + 1) ≤ (43 * a k) ^ 2 := by
      have h := (hS4 k hak).1
      calc 43 * a (k + 1) ≤ 43 * (43 * (a k) ^ 2) :=
            mul_le_mul_of_nonneg_left h (by norm_num)
        _ = (43 * a k) ^ 2 := by ring
    have h2 : (43 * a k) ^ 2 ≤ ((43 * a 0) ^ (2 ^ k)) ^ 2 :=
      pow_le_pow_left₀ (mul_nonneg (by norm_num) (h0 k)) ih 2
    calc 43 * a (k + 1) ≤ (43 * a k) ^ 2 := h1
      _ ≤ ((43 * a 0) ^ (2 ^ k)) ^ 2 := h2
      _ = (43 * a 0) ^ (2 ^ (k + 1)) := by rw [← pow_mul, pow_succ]

/-- (U1b) Δ(16 n) ≤ 1/46 dès que a₃(n) ≤ 1/46 (puis S7 s'applique à l'échelle 16 n). -/
theorem compo_D4 (a D : ℕ → ℝ) (h0 : ∀ k, 0 ≤ a k)
    (hS4 : ∀ k, a k ≤ 1 / 46 → a (k + 1) ≤ 43 * (a k) ^ 2 ∧ D (k + 1) ≤ 74 * (a k) ^ 2)
    (ha : a 0 ≤ 1 / 46) :
    D 4 ≤ 1 / 46 := by
  have h3 := compo_a3 a D h0 hS4 ha 3
  have hx0 : (0:ℝ) ≤ 43 * a 0 := mul_nonneg (by norm_num) (h0 0)
  have hx : 43 * a 0 ≤ 43 / 46 := by linarith [ha]
  have hp : (43 * a 0) ^ (2 ^ 3) ≤ (43 / 46 : ℝ) ^ 8 := by
    have h23 : (2:ℕ) ^ 3 = 8 := by norm_num
    rw [h23]
    exact pow_le_pow_left₀ hx0 hx 8
  have hchain : 43 * a 3 ≤ (43 / 46 : ℝ) ^ 8 := le_trans h3 hp
  have h43 : (0:ℝ) < 43 := by norm_num
  have ha3 : a 3 ≤ (43 / 46 : ℝ) ^ 8 / 43 := by
    rw [le_div_iff₀ h43]
    linarith [hchain]
  have hsmall : (43 / 46 : ℝ) ^ 8 / 43 ≤ 1 / 46 := by norm_num
  have hak3 : a 3 ≤ 1 / 46 := by linarith [ha3, hsmall]
  have hD := (hS4 3 hak3).2
  have hsq : (a 3) ^ 2 ≤ ((43 / 46 : ℝ) ^ 8 / 43) ^ 2 :=
    pow_le_pow_left₀ (h0 3) ha3 2
  have hD' : D 4 ≤ 74 * ((43 / 46 : ℝ) ^ 8 / 43) ^ 2 := by
    calc D 4 ≤ 74 * (a 3) ^ 2 := hD
      _ ≤ 74 * ((43 / 46 : ℝ) ^ 8 / 43) ^ 2 :=
          mul_le_mul_of_nonneg_left hsq (by norm_num)
  have hcert : (74:ℝ) * ((43 / 46 : ℝ) ^ 8 / 43) ^ 2 ≤ 1 / 46 := by norm_num
  linarith [hD', hcert]

/-- (U2) budget à deux moitiés, en arithmétique réelle. -/
theorem budget (s0 δ : ℝ) (hs0 : 0 ≤ s0) (hs : s0 ≤ 1 / 200) (hd0 : 0 ≤ δ) (hd : δ ≤ 1 / 300) :
    2 * Real.log (1 + s0) - 2 * Real.log (1 - 3 / 2 * δ) ≤ 1 / 46 := by
  have hx : 3 / 2 * δ ≤ 1 / 200 := by linarith [hd]
  have hpos : (0:ℝ) < 1 - 3 / 2 * δ := by linarith [hx]
  have hlog1 : Real.log (1 + s0) ≤ s0 := by
    have h := Real.log_le_sub_one_of_pos (show (0:ℝ) < 1 + s0 by linarith [hs0])
    linarith [h]
  have hlog2 : - Real.log (1 - 3 / 2 * δ) ≤ 1 / 199 := by
    have h := Real.log_le_sub_one_of_pos (inv_pos.mpr hpos)
    rw [Real.log_inv] at h
    have hbound : (1 - 3 / 2 * δ)⁻¹ ≤ 1 + 1 / 199 := by
      rw [inv_eq_one_div, div_le_iff₀ hpos]
      linarith [hx]
    linarith [h, hbound]
  linarith [hlog1, hlog2, hs]

/-- caractère (−1)^(k·e) sur (ZMod 2)³, codé par des triplets de booléens. -/
def chi (k e : Fin 3 → Bool) : ℝ :=
  if (((k 0 && e 0) ^^ (k 1 && e 1)) ^^ (k 2 && e 2)) then -1 else 1

/-- (U3) parité : la masse hors du secteur neutre est majorée par la demi-somme des trois défauts de torsion simples. -/
theorem parite (t : (Fin 3 → Bool) → ℝ) (ht : ∀ e, 0 ≤ t e) :
    let Z : (Fin 3 → Bool) → ℝ := fun k => ∑ e, chi k e * t e
    let z0 : Fin 3 → Bool := fun _ => false
    let ei : Fin 3 → (Fin 3 → Bool) := fun i j => decide (j = i)
    (∑ e ∈ Finset.univ.filter (fun e => e ≠ z0), t e) ≤ (1 / 2) * ∑ i : Fin 3, (Z z0 - Z (ei i)) := by
  intro Z z0 ei
  have hZ : ∀ k, Z k = ∑ e, chi k e * t e := fun _ => rfl
  have hz0 : z0 = fun _ => false := rfl
  have hei : ∀ i, ei i = fun j => decide (j = i) := fun _ => rfl
  have hpoint : ∀ e : Fin 3 → Bool,
      (if e ≠ z0 then t e else 0) ≤ (1 / 2 : ℝ) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by
    intro e
    have hte := ht e
    fin_cases e <;>
      simp (config := {decide := true}) [chi, hz0, hei, Fin.sum_univ_three] at hte ⊢ <;>
      linarith
  have hsum : (1 / 2 : ℝ) * ∑ i : Fin 3, (Z z0 - Z (ei i))
      = ∑ e, (1 / 2 : ℝ) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by
    have hZe : ∀ i : Fin 3, Z z0 - Z (ei i) = ∑ e, (chi z0 e - chi (ei i) e) * t e := by
      intro i
      rw [hZ, hZ, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl (fun e _ => by ring)
    calc (1 / 2 : ℝ) * ∑ i : Fin 3, (Z z0 - Z (ei i))
        = (1 / 2) * ∑ i : Fin 3, ∑ e, (chi z0 e - chi (ei i) e) * t e := by simp only [hZe]
      _ = (1 / 2) * ∑ e, ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by rw [Finset.sum_comm]
      _ = ∑ e, (1 / 2) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by rw [Finset.mul_sum]
  calc ∑ e ∈ Finset.univ.filter (fun e => e ≠ z0), t e
      = ∑ e, (if e ≠ z0 then t e else 0) := by rw [Finset.sum_filter]
    _ ≤ ∑ e, (1 / 2 : ℝ) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e :=
        Finset.sum_le_sum (fun e _ => hpoint e)
    _ = (1 / 2) * ∑ i : Fin 3, (Z z0 - Z (ei i)) := hsum.symm

end UneBoite

/-! ===== Block 5: other shapes of the small box, and a thermodynamic dictionary ===== -/
namespace Graines

open Real

/-- Défaut de doublement d'une suite : P_s(d) = 2 log(1 + s d) − log(1 + s (2d)). -/
noncomputable def Pseq (s : ℕ → ℝ) (d : ℕ) : ℝ :=
  2 * Real.log (1 + s d) - Real.log (1 + s (2 * d))

/-- caractère (−1)^(k·e) sur (ZMod 2)³, codé par des triplets de booléens (copie de `UneBoite.chi`). -/
def chi (k e : Fin 3 → Bool) : ℝ :=
  if (((k 0 && e 0) ^^ (k 1 && e 1)) ^^ (k 2 && e 2)) then -1 else 1

/-- (auxiliaire) e^t ≤ 1/(1 − t) pour t < 1. -/
theorem aux_exp_le_inv {t : ℝ} (ht : t < 1) : Real.exp t ≤ 1 / (1 - t) := by
  have h1 : 1 - t ≤ Real.exp (-t) := by
    have := Real.add_one_le_exp (-t); linarith
  have hpos : 0 < 1 - t := by linarith
  rw [Real.exp_neg] at h1
  have hep := Real.exp_pos t
  rw [le_div_iff₀ hpos]
  calc Real.exp t * (1 - t) ≤ Real.exp t * (Real.exp t)⁻¹ := mul_le_mul_of_nonneg_left h1 hep.le
    _ = 1 := mul_inv_cancel₀ hep.ne'

/-- (auxiliaire) e^{P_s(d)} (1 + s(2d)) = (1 + s d)². -/
theorem aux_exp_P (s : ℕ → ℝ) (d : ℕ) (hx : 0 ≤ s d) (hy : 0 ≤ s (2 * d)) :
    Real.exp (Pseq s d) * (1 + s (2 * d)) = (1 + s d) ^ 2 := by
  have e : Pseq s d = Real.log ((1 + s d) ^ 2) - Real.log (1 + s (2 * d)) := by
    unfold Pseq; rw [Real.log_pow]; push_cast; ring
  rw [e, Real.exp_sub, Real.exp_log (by positivity), Real.exp_log (by linarith)]
  have : (0:ℝ) < 1 + s (2 * d) := by linarith
  field_simp

/-- (auxiliary) Parity lemma: copy of `UneBoite.parite` with the `chi` of this namespace. -/
theorem aux_parite (t : (Fin 3 → Bool) → ℝ) (ht : ∀ e, 0 ≤ t e) :
    let Z : (Fin 3 → Bool) → ℝ := fun k => ∑ e, chi k e * t e
    let z0 : Fin 3 → Bool := fun _ => false
    let ei : Fin 3 → (Fin 3 → Bool) := fun i j => decide (j = i)
    (∑ e ∈ Finset.univ.filter (fun e => e ≠ z0), t e) ≤ (1 / 2) * ∑ i : Fin 3, (Z z0 - Z (ei i)) := by
  intro Z z0 ei
  have hZ : ∀ k, Z k = ∑ e, chi k e * t e := fun _ => rfl
  have hz0 : z0 = fun _ => false := rfl
  have hei : ∀ i, ei i = fun j => decide (j = i) := fun _ => rfl
  have hpoint : ∀ e : Fin 3 → Bool,
      (if e ≠ z0 then t e else 0) ≤ (1 / 2 : ℝ) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by
    intro e
    have hte := ht e
    fin_cases e <;>
      simp (config := {decide := true}) [chi, hz0, hei, Fin.sum_univ_three] at hte ⊢ <;>
      linarith
  have hsum : (1 / 2 : ℝ) * ∑ i : Fin 3, (Z z0 - Z (ei i))
      = ∑ e, (1 / 2 : ℝ) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by
    have hZe : ∀ i : Fin 3, Z z0 - Z (ei i) = ∑ e, (chi z0 e - chi (ei i) e) * t e := by
      intro i
      rw [hZ, hZ, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl (fun e _ => by ring)
    calc (1 / 2 : ℝ) * ∑ i : Fin 3, (Z z0 - Z (ei i))
        = (1 / 2) * ∑ i : Fin 3, ∑ e, (chi z0 e - chi (ei i) e) * t e := by simp only [hZe]
      _ = (1 / 2) * ∑ e, ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by rw [Finset.sum_comm]
      _ = ∑ e, (1 / 2) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by rw [Finset.mul_sum]
  calc ∑ e ∈ Finset.univ.filter (fun e => e ≠ z0), t e
      = ∑ e, (if e ≠ z0 then t e else 0) := by rw [Finset.sum_filter]
    _ ≤ ∑ e, (1 / 2 : ℝ) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e :=
        Finset.sum_le_sum (fun e _ => hpoint e)
    _ = (1 / 2) * ∑ i : Fin 3, (Z z0 - Z (ei i)) := hsum.symm


/-- (GR) identité du rectangle : doublement de la 4ᵉ période après doublement de la 3ᵉ. Algèbre pure. -/
theorem rectangle (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c d : ℕ) :
    (2 * F a b (2 * c) d - F a b (2 * c) (2 * d))
      = 2 * (2 * F a b c d - F a b c (2 * d)) - 2 * (2 * F a b c d - F a b (2 * c) d)
        + (2 * F a b c (2 * d) - F a b (2 * c) (2 * d)) := by
  ring

/-- (GB1) encadrement : log(1+s d) ≤ P_s(d) ≤ 2 log(1+s d). -/
theorem encadrement (s : ℕ → ℝ) (d : ℕ) (hd : 3 ≤ d)
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k) :
    Real.log (1 + s d) ≤ Pseq s d ∧ Pseq s d ≤ 2 * Real.log (1 + s d) := by
  have a := h0 d hd
  have b := h1 d (2 * d) hd (by omega)
  have b0 := h0 (2 * d) (by omega)
  have hle : Real.log (1 + s (2 * d)) ≤ Real.log (1 + s d) := Real.log_le_log (by linarith) (by linarith)
  have hnn : 0 ≤ Real.log (1 + s (2 * d)) := Real.log_nonneg (by linarith)
  unfold Pseq
  constructor <;> linarith

/-- (GB2) dictionnaire thermodynamique : si F(d) = d L + log(1 + s d) aux temps d et 2d, le défaut de doublement en temps vaut
2 d V (p(d) − p(2d)), où p(d) = log(1 + s d)/(d V) (pression de volume fini, vide soustrait, à la température 1/d). -/
theorem dictionnaire (F : ℕ → ℝ) (s : ℕ → ℝ) (L V : ℝ) (d : ℕ) (hd : 0 < d) (hV : 0 < V)
    (hFd : F d = (d : ℝ) * L + Real.log (1 + s d))
    (hF2d : F (2 * d) = ((2 * d : ℕ) : ℝ) * L + Real.log (1 + s (2 * d))) :
    2 * F d - F (2 * d)
      = 2 * (d : ℝ) * V * (Real.log (1 + s d) / ((d : ℝ) * V)
          - Real.log (1 + s (2 * d)) / (((2 * d : ℕ) : ℝ) * V)) := by
  have hd' : (0:ℝ) < d := by exact_mod_cast hd
  rw [hFd, hF2d]
  push_cast
  field_simp
  ring

/-- (GCA) comparaison d'aspects : si Z(2L, d) ≤ Z(L, d)² (positivité par réflexion dans la direction doublée), alors la trace excitée
de la section doublée est majorée par deux fois celle de la section simple plus d fois le défaut de sous-additivité de l'énergie du vide. -/
theorem comparaison_aspects (FL F2L lamL lam2L hL h2L : ℝ) (d : ℕ)
    (hFL : FL = (d : ℝ) * lamL + hL) (hF2L : F2L = (d : ℝ) * lam2L + h2L)
    (hpos : 0 ≤ 2 * FL - F2L) :
    h2L ≤ 2 * hL + (d : ℝ) * (2 * lamL - lam2L) := by
  rw [hFL, hF2L] at hpos
  have e : (d:ℝ) * (2 * lamL - lam2L) = 2 * ((d:ℝ) * lamL) - (d:ℝ) * lam2L := by ring
  rw [e]
  linarith

/-- (G4) graine d'aspect 4, forme suite : P_s(d) ≤ 9/50 ⇒ P_s(d') ≤ 1/46 pour tout d' ≥ 2d. -/
theorem graine_aspect4 (s : ℕ → ℝ) (d d' : ℕ) (hd : 3 ≤ d) (hd' : 2 * d ≤ d')
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k)
    (h2 : ∀ k : ℕ, 3 ≤ k → s (2 * k) ≤ s k ^ 2)
    (hx : Pseq s d ≤ 9 / 50) :
    Pseq s d' ≤ 1 / 46 := by
  have hx0 := h0 d hd
  have hy0 := h0 (2 * d) (by omega)
  have hyx := h1 d (2 * d) hd (by omega)
  have hyx2 := h2 d hd
  have hE := aux_exp_P s d hx0 hy0
  have hexp : Real.exp (Pseq s d) ≤ 1 + 2023 / 10000 := by
    have h1' : Real.exp (Pseq s d) ≤ Real.exp (9 / 50) := Real.exp_le_exp.mpr hx
    have h2' : Real.exp ((9:ℝ) / 50) = Real.exp (9 / 200) ^ 4 := by
      rw [← Real.exp_nat_mul]; norm_num
    have h3' : Real.exp ((9:ℝ) / 200) ≤ 200 / 191 := by
      have h := aux_exp_le_inv (t := (9:ℝ) / 200) (by norm_num)
      have e : (1:ℝ) / (1 - 9 / 200) = 200 / 191 := by norm_num
      rw [e] at h; exact h
    have h4' : Real.exp ((9:ℝ) / 200) ^ 4 ≤ (200 / 191 : ℝ) ^ 4 :=
      pow_le_pow_left₀ (Real.exp_pos _).le h3' 4
    have h5' : (200 / 191 : ℝ) ^ 4 ≤ 1 + 2023 / 10000 := by norm_num
    linarith [h1', h2', h4', h5']
  have hk1 : 2 * s d ≤ (2023 / 10000) * (1 + s (2 * d)) := by
    have h := mul_le_mul_of_nonneg_right hexp (show (0:ℝ) ≤ 1 + s (2 * d) by linarith)
    nlinarith [hE, h, hyx2]
  have hx1 : s d ≤ 563 / 5000 := by linarith [hk1, hyx]
  have hxx1 : s d ^ 2 ≤ (563 / 5000 : ℝ) ^ 2 := pow_le_pow_left₀ hx0 hx1 2
  have hy1 : s (2 * d) ≤ 127 / 10000 := by
    have : ((563:ℝ) / 5000) ^ 2 ≤ 127 / 10000 := by norm_num
    linarith [hyx2, hxx1, this]
  have hx2 : s d ≤ 41 / 400 := by linarith [hk1, hy1]
  have hxx2 : s d ^ 2 ≤ (41 / 400 : ℝ) ^ 2 := pow_le_pow_left₀ hx0 hx2 2
  have hy2 : s (2 * d) ≤ (41 / 400 : ℝ) ^ 2 := by linarith [hyx2, hxx2]
  have hd3 : 3 ≤ 2 * d := by omega
  have hsd' : s d' ≤ s (2 * d) := h1 (2 * d) d' hd3 hd'
  have hsd'0 : 0 ≤ s d' := h0 d' (by omega)
  have hlog1 : Real.log (1 + s d') ≤ s d' := by
    have := Real.log_le_sub_one_of_pos (show (0:ℝ) < 1 + s d' by linarith)
    linarith
  have hlog2 : 0 ≤ Real.log (1 + s (2 * d')) :=
    Real.log_nonneg (by linarith [h0 (2 * d') (by omega)])
  have hnum : 2 * ((41:ℝ) / 400) ^ 2 ≤ 1 / 46 := by norm_num
  unfold Pseq
  linarith [hlog1, hlog2, hsd', hy2, hnum]

/-- (G4o) le seuil 9/50 de (G4) ne peut pas être porté à 1/5. -/
theorem graine_aspect4_presque_optimal :
    ∃ s : ℕ → ℝ, (∀ k : ℕ, 3 ≤ k → 0 ≤ s k) ∧ (∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k) ∧
      (∀ k : ℕ, 3 ≤ k → s (2 * k) ≤ s k ^ 2) ∧ Pseq s 3 ≤ 1 / 5 ∧ 1 / 46 < Pseq s 6 := by
  let s : ℕ → ℝ := fun k => if k < 6 then 21 / 200 else if k < 12 then (21 / 200) ^ 2 else 0
  have hs3 : s 3 = 21 / 200 := by simp [s]
  have hs6 : s 6 = (21 / 200) ^ 2 := by simp [s]
  have hs12 : s 12 = 0 := by simp [s]
  have hlow : (109:ℝ) / 10000 ≤ Real.log (1 + (21 / 200) ^ 2) := by
    have h2 : 1 - (1 + ((21:ℝ) / 200) ^ 2)⁻¹ ≤ Real.log (1 + (21 / 200) ^ 2) :=
      Real.one_sub_inv_le_log_of_pos (by norm_num)
    have h3 : (109:ℝ) / 10000 ≤ 1 - (1 + ((21:ℝ) / 200) ^ 2)⁻¹ := by norm_num
    linarith
  refine ⟨s, ?_, ?_, ?_, ?_, ?_⟩
  · intro k _
    simp only [s]
    split_ifs <;> norm_num
  · intro k k' _ hkk
    simp only [s]
    split_ifs <;> first | (exfalso; omega) | norm_num
  · intro k hk
    simp only [s]
    split_ifs <;> first | (exfalso; omega) | norm_num
  · have e : Pseq s 3 = 2 * Real.log (1 + 21 / 200) - Real.log (1 + (21 / 200) ^ 2) := by
      unfold Pseq
      rw [show (2 * 3 : ℕ) = 6 from rfl, hs3, hs6]
    rw [e]
    have h1 : Real.log (1 + 21 / 200) ≤ 21 / 200 := by
      have := Real.log_le_sub_one_of_pos (show (0:ℝ) < 1 + 21 / 200 by norm_num)
      linarith
    linarith
  · have e : Pseq s 6 = 2 * Real.log (1 + (21 / 200) ^ 2) - Real.log (1 + 0) := by
      unfold Pseq
      rw [show (2 * 6 : ℕ) = 12 from rfl, hs6, hs12]
    rw [e]
    simp only [add_zero, Real.log_one, sub_zero]
    linarith

/-- (G3) graine d'aspect 3, sous l'inégalité de puissance (m3) : P_s(2k) ≤ 9/100 ⇒ P_s(3k) ≤ 1/46. -/
theorem graine_aspect3 (s : ℕ → ℝ) (k : ℕ) (hk : 2 ≤ k)
    (h0 : ∀ j : ℕ, 3 ≤ j → 0 ≤ s j)
    (h1 : ∀ j j' : ℕ, 3 ≤ j → j ≤ j' → s j' ≤ s j)
    (h2 : ∀ j : ℕ, 3 ≤ j → s (2 * j) ≤ s j ^ 2)
    (h3 : s (3 * k) ^ 2 ≤ s (2 * k) ^ 3)
    (hx : Pseq s (2 * k) ≤ 9 / 100) :
    Pseq s (3 * k) ≤ 1 / 46 := by
  have hd : 3 ≤ 2 * k := by omega
  have hw0 := h0 (2 * k) hd
  have hy0 := h0 (2 * (2 * k)) (by omega)
  have hyw := h1 (2 * k) (2 * (2 * k)) hd (by omega)
  have hyw2 := h2 (2 * k) hd
  have hE := aux_exp_P s (2 * k) hw0 hy0
  have hexp : Real.exp (Pseq s (2 * k)) ≤ 1 + 965 / 10000 := by
    have h1' : Real.exp (Pseq s (2 * k)) ≤ Real.exp (9 / 100) := Real.exp_le_exp.mpr hx
    have h2' : Real.exp ((9:ℝ) / 100) = Real.exp (9 / 200) ^ 2 := by
      rw [← Real.exp_nat_mul]; norm_num
    have h3' : Real.exp ((9:ℝ) / 200) ≤ 200 / 191 := by
      have h := aux_exp_le_inv (t := (9:ℝ) / 200) (by norm_num)
      have e : (1:ℝ) / (1 - 9 / 200) = 200 / 191 := by norm_num
      rw [e] at h; exact h
    have h4' : Real.exp ((9:ℝ) / 200) ^ 2 ≤ (200 / 191 : ℝ) ^ 2 :=
      pow_le_pow_left₀ (Real.exp_pos _).le h3' 2
    have h5' : (200 / 191 : ℝ) ^ 2 ≤ 1 + 965 / 10000 := by norm_num
    linarith [h1', h2', h4', h5']
  have hepos := Real.exp_pos (Pseq s (2 * k))
  -- 1 + w ≤ e^p (car y ≤ w)
  have hw1 : s (2 * k) ≤ 965 / 10000 := by
    have h : (1 + s (2 * k)) ^ 2 ≤ Real.exp (Pseq s (2 * k)) * (1 + s (2 * k)) := by
      rw [← hE]; exact mul_le_mul_of_nonneg_left (by linarith) hepos.le
    have hpos : (0:ℝ) < 1 + s (2 * k) := by linarith
    have h' : 1 + s (2 * k) ≤ Real.exp (Pseq s (2 * k)) := by
      by_contra hcon
      push_neg at hcon
      nlinarith [mul_lt_mul_of_pos_right hcon hpos]
    linarith
  -- 2w ≤ Y₀ (1 + w²)
  have hk : 2 * s (2 * k) ≤ (965 / 10000) * (1 + s (2 * k) ^ 2) := by
    have h := mul_le_mul_of_nonneg_right hexp (show (0:ℝ) ≤ 1 + s (2 * (2 * k)) by linarith)
    have hsq : (0:ℝ) ≤ s (2 * k) ^ 2 := by positivity
    nlinarith [hE, h, hyw2]
  have hw2 : s (2 * k) ≤ 49 / 1000 := by
    have hww : s (2 * k) ^ 2 ≤ (965 / 10000) * s (2 * k) := by nlinarith [hw1, hw0]
    nlinarith [hk, hww, hw0]
  have ht0 := h0 (3 * k) (by omega)
  have hw3 : s (2 * k) ^ 3 ≤ (49 / 1000 : ℝ) ^ 3 := pow_le_pow_left₀ hw0 hw2 3
  have ht : s (3 * k) ≤ 1 / 92 := by
    by_contra hcon
    push_neg at hcon
    have h : (1 / 92 : ℝ) ^ 2 < s (3 * k) ^ 2 := by nlinarith
    have hnum : ((49:ℝ) / 1000) ^ 3 ≤ (1 / 92) ^ 2 := by norm_num
    linarith [h, h3, hw3, hnum]
  have hlog1 : Real.log (1 + s (3 * k)) ≤ s (3 * k) := by
    have := Real.log_le_sub_one_of_pos (show (0:ℝ) < 1 + s (3 * k) by linarith)
    linarith
  have hlog2 : 0 ≤ Real.log (1 + s (2 * (3 * k))) :=
    Real.log_nonneg (by linarith [h0 (2 * (3 * k)) (by omega)])
  unfold Pseq
  linarith [hlog1, hlog2, ht]

/-- (G3o) le seuil 9/100 de (G3) ne peut pas être porté à 1/10. -/
theorem graine_aspect3_presque_optimal :
    ∃ s : ℕ → ℝ, (∀ j : ℕ, 3 ≤ j → 0 ≤ s j) ∧ (∀ j j' : ℕ, 3 ≤ j → j ≤ j' → s j' ≤ s j) ∧
      (∀ j : ℕ, 3 ≤ j → s (2 * j) ≤ s j ^ 2) ∧ s (3 * 2) ^ 2 ≤ s (2 * 2) ^ 3 ∧
      Pseq s (2 * 2) ≤ 1 / 10 ∧ 1 / 46 < Pseq s (3 * 2) := by
  let s : ℕ → ℝ := fun j => if j < 4 then 1 else if j < 6 then (9 / 40) ^ 2 else if j < 8 then (9 / 40) ^ 3
    else if j < 12 then (9 / 40) ^ 4 else 0
  have hs4 : s 4 = (9 / 40) ^ 2 := by simp [s]
  have hs6 : s 6 = (9 / 40) ^ 3 := by simp [s]
  have hs8 : s 8 = (9 / 40) ^ 4 := by simp [s]
  have hs12 : s 12 = 0 := by simp [s]
  refine ⟨s, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro j _
    simp only [s]
    split_ifs <;> norm_num
  · intro j j' _ hjj
    simp only [s]
    split_ifs <;> first | (exfalso; omega) | norm_num
  · intro j hj
    simp only [s]
    split_ifs <;> first | (exfalso; omega) | norm_num
  · rw [show (3 * 2 : ℕ) = 6 from rfl, show (2 * 2 : ℕ) = 4 from rfl, hs6, hs4]
    norm_num
  · have e : Pseq s (2 * 2) = 2 * Real.log (1 + (9 / 40) ^ 2) - Real.log (1 + (9 / 40) ^ 4) := by
      unfold Pseq
      rw [show (2 * (2 * 2) : ℕ) = 8 from rfl, show (2 * 2 : ℕ) = 4 from rfl, hs4, hs8]
    rw [e]
    have h1 : Real.log (1 + (9 / 40) ^ 2) ≤ (9 / 40) ^ 2 := by
      have := Real.log_le_sub_one_of_pos (show (0:ℝ) < 1 + (9 / 40) ^ 2 by norm_num)
      linarith
    have h2 : 1 - (1 + ((9:ℝ) / 40) ^ 4)⁻¹ ≤ Real.log (1 + (9 / 40) ^ 4) :=
      Real.one_sub_inv_le_log_of_pos (by norm_num)
    have h3 : (255:ℝ) / 100000 ≤ 1 - (1 + ((9:ℝ) / 40) ^ 4)⁻¹ := by norm_num
    have h4 : 2 * ((9:ℝ) / 40) ^ 2 - 255 / 100000 ≤ 1 / 10 := by norm_num
    linarith
  · have e : Pseq s (3 * 2) = 2 * Real.log (1 + (9 / 40) ^ 3) - Real.log (1 + 0) := by
      unfold Pseq
      rw [show (2 * (3 * 2) : ℕ) = 12 from rfl, show (3 * 2 : ℕ) = 6 from rfl, hs6, hs12]
    rw [e]
    have h2 : 1 - (1 + ((9:ℝ) / 40) ^ 3)⁻¹ ≤ Real.log (1 + (9 / 40) ^ 3) :=
      Real.one_sub_inv_le_log_of_pos (by norm_num)
    have h3 : (1126:ℝ) / 100000 ≤ 1 - (1 + ((9:ℝ) / 40) ^ 3)⁻¹ := by norm_num
    simp only [add_zero, Real.log_one, sub_zero]
    linarith

/-- (GS3) un spectre fini positif donne l'inégalité de puissance (m3) : avec a i = r_i^k, s(3k) = Σ a³ et s(2k) = Σ a². -/
theorem spectre_fini_puissance (ι : Type) [Fintype ι] (a : ι → ℝ) (ha : ∀ i, 0 ≤ a i) :
    (∑ i, a i ^ 3) ^ 2 ≤ (∑ i, a i ^ 2) ^ 3 := by
  have hcs : (∑ i, a i * a i ^ 2) ^ 2 ≤ (∑ i, a i ^ 2) * (∑ i, (a i ^ 2) ^ 2) :=
    Finset.sum_mul_sq_le_sq_mul_sq Finset.univ a (fun i => a i ^ 2)
  have h3 : (∑ i, a i * a i ^ 2) = ∑ i, a i ^ 3 := Finset.sum_congr rfl (fun i _ => by ring)
  rw [h3] at hcs
  have hb : ∀ i, 0 ≤ a i ^ 2 := fun i => by positivity
  have hS : 0 ≤ ∑ i, a i ^ 2 := Finset.sum_nonneg (fun i _ => hb i)
  have h4 : (∑ i, (a i ^ 2) ^ 2) ≤ (∑ i, a i ^ 2) ^ 2 := by
    have hterm : ∀ i ∈ Finset.univ, (a i ^ 2) ^ 2 ≤ a i ^ 2 * ∑ j, a j ^ 2 := by
      intro i _
      have hle : a i ^ 2 ≤ ∑ j, a j ^ 2 :=
        Finset.single_le_sum (f := fun j => a j ^ 2) (fun j _ => hb j) (Finset.mem_univ i)
      calc (a i ^ 2) ^ 2 = a i ^ 2 * a i ^ 2 := by ring
        _ ≤ a i ^ 2 * ∑ j, a j ^ 2 := mul_le_mul_of_nonneg_left hle (hb i)
    calc (∑ i, (a i ^ 2) ^ 2) ≤ ∑ i, a i ^ 2 * ∑ j, a j ^ 2 := Finset.sum_le_sum hterm
      _ = (∑ i, a i ^ 2) ^ 2 := by rw [← Finset.sum_mul]; ring
  calc (∑ i, a i ^ 3) ^ 2 ≤ (∑ i, a i ^ 2) * (∑ i, (a i ^ 2) ^ 2) := hcs
    _ ≤ (∑ i, a i ^ 2) * (∑ i, a i ^ 2) ^ 2 := mul_le_mul_of_nonneg_left h4 hS
    _ = (∑ i, a i ^ 2) ^ 3 := by ring

/-- (GS2) log-convexité discrète de la trace d'un spectre fini positif : Z(n+1)² ≤ Z(n) Z(n+2). -/
theorem spectre_fini_convexe (ι : Type) [Fintype ι] (r : ι → ℝ) (hr : ∀ i, 0 ≤ r i) (n : ℕ) :
    (∑ i, r i ^ (n + 1)) ^ 2 ≤ (∑ i, r i ^ n) * (∑ i, r i ^ (n + 2)) := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun i => Real.sqrt (r i ^ n))
    (fun i => Real.sqrt (r i ^ (n + 2)))
  have e1 : ∀ i, Real.sqrt (r i ^ n) * Real.sqrt (r i ^ (n + 2)) = r i ^ (n + 1) := by
    intro i
    rw [← Real.sqrt_mul (pow_nonneg (hr i) n)]
    have h : r i ^ n * r i ^ (n + 2) = (r i ^ (n + 1)) ^ 2 := by ring
    rw [h, Real.sqrt_sq (pow_nonneg (hr i) (n + 1))]
  have e2 : ∀ i, Real.sqrt (r i ^ n) ^ 2 = r i ^ n := fun i => Real.sq_sqrt (pow_nonneg (hr i) n)
  have e3 : ∀ i, Real.sqrt (r i ^ (n + 2)) ^ 2 = r i ^ (n + 2) :=
    fun i => Real.sq_sqrt (pow_nonneg (hr i) (n + 2))
  simp only [e1, e2, e3] at hcs
  exact hcs

/-- (GT1) décomposition par secteurs, forme finie : log(trace) = log(trace neutre) − log(1 − D), D = poids des flux. -/
theorem decomposition_secteurs (T t0 : ℝ) (ht0 : 0 < t0) (hT : t0 ≤ T) :
    Real.log T = Real.log t0 - Real.log (1 - (T - t0) / T) := by
  have hTpos : 0 < T := lt_of_lt_of_le ht0 hT
  have e : 1 - (T - t0) / T = t0 / T := by
    field_simp
    ring
  rw [e, Real.log_div ht0.ne' hTpos.ne']
  ring

/-- (G2M) deux moitiés : (H_neutre) trace neutre normalisée ≤ 1 + s0, s0 ≤ 1/200 ; (H_flux) les trois défauts de torsion simples
sont ≤ δ ≤ 1/300 ; alors 2 log(trace normalisée) ≤ 1/46. -/
theorem deux_moities (t : (Fin 3 → Bool) → ℝ) (ht : ∀ e, 0 ≤ t e) (s0 δ : ℝ)
    (hvide : 1 ≤ t (fun _ => false)) (hneutre : t (fun _ => false) ≤ 1 + s0)
    (htors : ∀ i : Fin 3, (∑ e, t e) - (∑ e, chi (fun j => decide (j = i)) e * t e) ≤ δ * ∑ e, t e)
    (hs0 : s0 ≤ 1 / 200) (hδ : δ ≤ 1 / 300) :
    2 * Real.log (∑ e, t e) ≤ 1 / 46 := by
  have hpar := aux_parite t ht
  simp only at hpar
  have hchi0 : ∀ e : Fin 3 → Bool, chi (fun _ => false) e = 1 := by
    intro e; simp [chi]
  have hZ0 : (∑ e, chi (fun _ => false) e * t e) = ∑ e, t e := by
    apply Finset.sum_congr rfl; intro e _; rw [hchi0 e]; ring
  rw [hZ0] at hpar
  have hflux : (∑ e ∈ Finset.univ.filter (fun e : Fin 3 → Bool => e ≠ (fun _ => false)), t e)
      = (∑ e, t e) - t (fun _ => false) := by
    rw [Finset.filter_ne', Finset.sum_erase_eq_sub (Finset.mem_univ _)]
  rw [hflux] at hpar
  have hsum3 : ∑ i : Fin 3, ((∑ e, t e) - ∑ e, chi (fun j => decide (j = i)) e * t e) ≤ 3 * (δ * ∑ e, t e) := by
    rw [Fin.sum_univ_three]
    linarith [htors 0, htors 1, htors 2]
  have hTpos : (1:ℝ) ≤ ∑ e, t e := by
    have h : t (fun _ => false) ≤ ∑ e, t e :=
      Finset.single_le_sum (fun e _ => ht e) (Finset.mem_univ _)
    linarith
  have hδT : δ * (∑ e, t e) ≤ (1 / 300) * ∑ e, t e :=
    mul_le_mul_of_nonneg_right hδ (by linarith)
  have hT : (∑ e, t e) ≤ 201 / 199 := by linarith
  have hlog : Real.log (∑ e, t e) ≤ (∑ e, t e) - 1 :=
    Real.log_le_sub_one_of_pos (by linarith)
  linarith

/-- (G2Mo) la moitié flux est nécessaire : avec des défauts de torsion ≤ 1/100 (au lieu de 1/300) la conclusion de (G2M) est fausse. -/
theorem deux_moities_flux_necessaire :
    ∃ t : (Fin 3 → Bool) → ℝ, (∀ e, 0 ≤ t e) ∧ 1 ≤ t (fun _ => false) ∧ t (fun _ => false) ≤ 1 + 1 / 200 ∧
      (∀ i : Fin 3, (∑ e, t e) - (∑ e, chi (fun j => decide (j = i)) e * t e) ≤ (1 / 100) * ∑ e, t e) ∧
      1 / 46 < 2 * Real.log (∑ e, t e) := by
  let z0 : Fin 3 → Bool := fun _ => false
  let t : (Fin 3 → Bool) → ℝ := fun e =>
    (if e = z0 then 201 / 200 else 0) + ∑ i : Fin 3, (if e = (fun j => decide (j = i)) then 1 / 200 else 0)
  have hT : ∑ e, t e = 51 / 50 := by
    simp only [t, Finset.sum_add_distrib]
    rw [Finset.sum_comm]
    simp only [Finset.sum_ite_eq', Finset.mem_univ, if_true]
    norm_num
  have hdef : ∀ i : Fin 3, (∑ e, t e) - (∑ e, chi (fun j => decide (j = i)) e * t e) = 1 / 100 := by
    intro i
    rw [← Finset.sum_sub_distrib]
    have hpt : ∀ e : Fin 3 → Bool, t e - chi (fun j => decide (j = i)) e * t e
        = if e = (fun j => decide (j = i)) then 1 / 100 else 0 := by
      intro e
      fin_cases i <;> fin_cases e <;>
        simp (config := {decide := true}) [chi, t, z0, Fin.sum_univ_three] <;> norm_num
    simp only [hpt, Finset.sum_ite_eq', Finset.mem_univ, if_true]
  refine ⟨t, ?_, ?_, ?_, ?_, ?_⟩
  · intro e
    simp only [t]
    have h1 : (0:ℝ) ≤ (if e = z0 then 201 / 200 else 0) := by split_ifs <;> norm_num
    have h2 : (0:ℝ) ≤ ∑ i : Fin 3, (if e = (fun j => decide (j = i)) then (1:ℝ) / 200 else 0) :=
      Finset.sum_nonneg (fun i _ => by split_ifs <;> norm_num)
    linarith
  · have h : t (fun _ => false) = 201 / 200 := by
      simp (config := {decide := true}) [t, z0, Fin.sum_univ_three]
    rw [h]; norm_num
  · have h : t (fun _ => false) = 201 / 200 := by
      simp (config := {decide := true}) [t, z0, Fin.sum_univ_three]
    rw [h]; norm_num
  · intro i
    rw [hdef i, hT]; norm_num
  · rw [hT]
    have h2 : 1 - ((51:ℝ) / 50)⁻¹ ≤ Real.log (51 / 50) := Real.one_sub_inv_le_log_of_pos (by norm_num)
    have h3 : (1:ℝ) / 51 ≤ 1 - ((51:ℝ) / 50)⁻¹ := by norm_num
    have h4 : (1:ℝ) / 46 < 2 * (1 / 51) := by norm_num
    linarith

end Graines


/-!
## Part M: from one small box to all large cubes (statements about functions F)

In this part the analytic inputs are hypotheses of the theorems:
  * (W1) `hs12 hs23 hs34`: F is symmetric in its four periods.
  * (W2) `hF : HypSeq3 F`: each section with sides ≥ 3 has the sequence form F(a,b,c,d) = d·L + log(1 + s d), with s ≥ 0
        non-increasing and s(2d) ≤ s(d)².
  * (m3) `h3` (box of shape 3 only): s(3k)² ≤ s(2k)³ on the section (6k)³.
  * (C)  `ht hsect hvide` (statement with flux sectors only): nonnegative weights t e of the eight flux sectors, of sum 1 + s n,
        with the leading state in the neutral sector.
  * The test on one box, in one of these forms:
        (H_une_boite)  a₃(n) = 2 log Z((2n)³×n) − log Z((2n)⁴) ≤ 1/46 ;
        (H_aspect4)    a₄(n) = 2 log Z((4n)³×n) − log Z((4n)³×2n) ≤ 9/50 ;
        (H_aspect3)    2 log Z((6k)³×2k) − log Z((6k)³×4k) ≤ 9/100 ;
        (H_neutre) and (H_flux): excited neutral trace ≤ 1/200 and three twist defects ≤ 1/300 on the section (2n)³ at time n.
Common conclusion: on every cube N³ with N ≥ 16·(scale) there is j with 2^j·m ≤ N < 2^(j+1)·m and s_N(2^j·m) ≤ (43/46)^(2^j),
m = 16·(scale). The statements for SU(2) with Haar measure further down prove the inputs that they need, and keep only the test
on one box as a hypothesis.
-/
namespace Maitre

open Real SeuilOptimal

/-- Sur une section en forme suite, le défaut de doublement en temps est le P de la suite (λ₀ s'élimine). -/
theorem Q_eq_Pseq {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {s : ℕ → ℝ} {L : ℝ}
    (hrep : RepSeq3 F a b c s L) (d : ℕ) (hd : 3 ≤ d) :
    Q F a b c d = Pseq s d := by
  obtain ⟨_, _, _, hF'⟩ := hrep
  unfold Q Pseq
  rw [hF' d hd, hF' (2 * d) (by omega)]
  push_cast; ring

/-- Les deux copies de `Pseq` (SeuilOptimal, Graines) sont la même fonction. -/
theorem Pseq_copies (s : ℕ → ℝ) (d : ℕ) : Graines.Pseq s d = SeuilOptimal.Pseq s d := rfl

/-- (M1) Test on one box: a₃(n) ≤ 1/46 ⇒ Δ(16 n) ≤ 1/46 ⇒ decay bound on every cube N ≥ 16 n. -/
theorem graine_une_boite_trou (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      s (2 ^ j * (16 * n)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  have hpos : ∀ k : ℕ, 3 ≤ 2 ^ k * n := fun k => le_trans hn (Nat.le_mul_of_pos_left n (by positivity))
  have h0 : ∀ k : ℕ, 0 ≤ Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n) :=
    fun k => (a3_le_Delta F hs12 hs23 hs34 hF (2 ^ k * n) (hpos k)).1
  have hS4 : ∀ k : ℕ, Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n) ≤ 1 / 46 →
      Q F (2 * (2 ^ (k + 1) * n)) (2 * (2 ^ (k + 1) * n)) (2 * (2 ^ (k + 1) * n)) (2 ^ (k + 1) * n)
        ≤ 43 * (Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n)) ^ 2 ∧
      Delta F (2 ^ (k + 1) * n) ≤ 74 * (Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n)) ^ 2 := by
    intro k hk
    have h := a3_doublement F hs12 hs23 hs34 hF (2 ^ k * n) (hpos k) hk
    have e : 2 ^ (k + 1) * n = 2 * (2 ^ k * n) := by ring
    rw [e]
    exact h
  have ha0 : Q F (2 * (2 ^ 0 * n)) (2 * (2 ^ 0 * n)) (2 * (2 ^ 0 * n)) (2 ^ 0 * n) ≤ 1 / 46 := by
    simpa using H_une_boite
  have hD4 : Delta F (2 ^ 4 * n) ≤ 1 / 46 :=
    UneBoite.compo_D4 (fun k => Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n))
      (fun k => Delta F (2 ^ k * n)) h0 hS4 ha0
  have e16 : 2 ^ 4 * n = 16 * n := by norm_num
  rw [e16] at hD4
  have h16 : 3 ≤ 16 * n := by omega
  obtain ⟨j, hj1, hj2, hj3⟩ := trou_seq3_seuil46 F hs12 hs23 hs34 hF (16 * n) h16 hD4 N hN s L hrep
  have hD0 : 0 ≤ Delta F (16 * n) :=
    le_trans (a3_le_Delta F hs12 hs23 hs34 hF (16 * n) h16).1 (a3_le_Delta F hs12 hs23 hs34 hF (16 * n) h16).2
  refine ⟨j, hj1, hj2, le_trans hj3 ?_⟩
  exact pow_le_pow_left₀ (by positivity) (by linarith) _

/-- (M2) Box of shape 4: a₄(n) = 2 log Z((4n)³×n) − log Z((4n)³×2n) ≤ 9/50 ⇒ a₃(2n) ≤ 1/46 ⇒ decay bound on every cube N ≥ 32 n. -/
theorem graine_aspect4_trou (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (H_aspect4 : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n ≤ 9 / 50)
    (N : ℕ) (hN : 16 * (2 * n) ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * (2 * n)) ≤ N ∧ N < 2 ^ (j + 1) * (16 * (2 * n)) ∧
      s (2 ^ j * (16 * (2 * n))) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  have h4 : 3 ≤ 2 * (2 * n) := by omega
  obtain ⟨s4, L4, hrep4⟩ := hF (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) h4 h4 h4
  have hx : Graines.Pseq s4 n ≤ 9 / 50 := by
    rw [Pseq_copies, ← Q_eq_Pseq hrep4 n hn]; exact H_aspect4
  have hy : Graines.Pseq s4 (2 * n) ≤ 1 / 46 :=
    Graines.graine_aspect4 s4 n (2 * n) hn le_rfl hrep4.1 hrep4.2.1 hrep4.2.2.1 hx
  have hgraine : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46 := by
    rw [Q_eq_Pseq hrep4 (2 * n) (by omega), ← Pseq_copies]; exact hy
  exact graine_une_boite_trou F hs12 hs23 hs34 hF (2 * n) (by omega) hgraine N hN s L hrep

/-- (M3) Box of shape 3, under the power inequality (m3) on the section (6k)³:
2 log Z((6k)³×2k) − log Z((6k)³×4k) ≤ 9/100 ⇒ a₃(3k) ≤ 1/46 ⇒ decay bound on every cube N ≥ 48 k. -/
theorem graine_aspect3_trou (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (k : ℕ) (hk : 2 ≤ k)
    (s3 : ℕ → ℝ) (L3 : ℝ) (hrep3 : RepSeq3 F (2 * (3 * k)) (2 * (3 * k)) (2 * (3 * k)) s3 L3)
    (h3 : s3 (3 * k) ^ 2 ≤ s3 (2 * k) ^ 3)
    (H_aspect3 : Q F (2 * (3 * k)) (2 * (3 * k)) (2 * (3 * k)) (2 * k) ≤ 9 / 100)
    (N : ℕ) (hN : 16 * (3 * k) ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * (3 * k)) ≤ N ∧ N < 2 ^ (j + 1) * (16 * (3 * k)) ∧
      s (2 ^ j * (16 * (3 * k))) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  have hx : Graines.Pseq s3 (2 * k) ≤ 9 / 100 := by
    rw [Pseq_copies, ← Q_eq_Pseq hrep3 (2 * k) (by omega)]; exact H_aspect3
  have hy : Graines.Pseq s3 (3 * k) ≤ 1 / 46 :=
    Graines.graine_aspect3 s3 k hk hrep3.1 hrep3.2.1 hrep3.2.2.1 h3 hx
  have hgraine : Q F (2 * (3 * k)) (2 * (3 * k)) (2 * (3 * k)) (3 * k) ≤ 1 / 46 := by
    rw [Q_eq_Pseq hrep3 (3 * k) (by omega), ← Pseq_copies]; exact hy
  exact graine_une_boite_trou F hs12 hs23 hs34 hF (3 * k) (by omega) hgraine N hN s L hrep

/-- (M4) Two inputs at one size, (H_neutre) and (H_flux), ⇒ decay bound on every cube N ≥ 16 n. On the section (2n)³ at time n:
weights t e ≥ 0 of the eight flux sectors, of sum 1 + s n, with the leading state in the neutral sector; (H_neutre): neutral trace
≤ 1 + s0 with s0 ≤ 1/200; (H_flux): the three simple twist defects 1 − Z_i/Z are ≤ δ ≤ 1/300. -/
theorem graine_deux_moities_trou (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (sB : ℕ → ℝ) (LB : ℝ) (hrepB : RepSeq3 F (2 * n) (2 * n) (2 * n) sB LB)
    (t : (Fin 3 → Bool) → ℝ) (ht : ∀ e, 0 ≤ t e)
    (hsect : ∑ e, t e = 1 + sB n)
    (hvide : 1 ≤ t (fun _ => false))
    (s0 δ : ℝ)
    (hneutre : t (fun _ => false) ≤ 1 + s0)
    (htors : ∀ i : Fin 3, (∑ e, t e) - (∑ e, Graines.chi (fun j => decide (j = i)) e * t e) ≤ δ * ∑ e, t e)
    (H_neutre : s0 ≤ 1 / 200) (H_flux : δ ≤ 1 / 300)
    (N : ℕ) (hN : 16 * n ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      s (2 ^ j * (16 * n)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  have h2m : 2 * Real.log (∑ e, t e) ≤ 1 / 46 :=
    Graines.deux_moities t ht s0 δ hvide hneutre htors H_neutre H_flux
  have hup : Pseq sB n ≤ 2 * Real.log (1 + sB n) := by
    have := (Graines.encadrement sB n hn hrepB.1 hrepB.2.1).2
    rwa [Pseq_copies] at this
  have hgraine : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46 := by
    rw [Q_eq_Pseq hrepB n hn]
    rw [hsect] at h2m
    linarith
  exact graine_une_boite_trou F hs12 hs23 hs34 hF n hn hgraine N hN s L hrep

/-- (M5) DICTIONNAIRE : sur une section en forme suite, de volume V, le défaut de doublement en temps est 2 d V (p(d) − p(2d)),
p(d) = log(1 + s d)/(d V) la pression de volume fini (vide soustrait) à la température 1/d. -/
theorem graine_difference_de_pressions {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {s : ℕ → ℝ} {L : ℝ}
    (hrep : RepSeq3 F a b c s L) (d : ℕ) (hd : 3 ≤ d) (V : ℝ) (hV : 0 < V) :
    Q F a b c d = 2 * (d : ℝ) * V * (Real.log (1 + s d) / ((d : ℝ) * V)
        - Real.log (1 + s (2 * d)) / (((2 * d : ℕ) : ℝ) * V)) := by
  obtain ⟨_, _, _, hF'⟩ := hrep
  have h := Graines.dictionnaire (fun t => F a b c t) s L V d (by omega) hV (hF' d hd) (hF' (2 * d) (by omega))
  unfold Q
  exact h

/-- (M0) The hypotheses (W1), (W2) and the test can hold together (trivial model F ≡ 0: s ≡ 0, L = 0). -/
theorem non_vacuite :
    ∃ F : ℕ → ℕ → ℕ → ℕ → ℝ, (∀ a b c d, F a b c d = F b a c d) ∧ (∀ a b c d, F a b c d = F a c b d) ∧
      (∀ a b c d, F a b c d = F a b d c) ∧ HypSeq3 F ∧ ∀ n : ℕ, Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46 := by
  refine ⟨fun _ _ _ _ => 0, fun _ _ _ _ => rfl, fun _ _ _ _ => rfl, fun _ _ _ _ => rfl, ?_, ?_⟩
  · intro a b c _ _ _
    refine ⟨fun _ => 0, 0, fun _ _ => le_refl _, fun _ _ _ _ => le_refl _, fun _ _ => by norm_num, fun d _ => by simp⟩
  · intro n
    unfold Q
    norm_num

end Maitre



/-!
# Additions: decrease in time, a sharper doubling inequality, boxes of rational shape
-/

/-! ===== `GrainesSupplement`: the test quantity decreases in time on a fixed section ===== -/
namespace GrainesSupplement

/-- (auxiliaire) log-convexité discrète d'une somme de puissances d'un spectre fini positif (copie de `Graines.spectre_fini_convexe`). -/
theorem aux_convexe (κ : Type) [Fintype κ] (w : κ → ℝ) (hw : ∀ i, 0 ≤ w i) (n : ℕ) :
    (∑ i, w i ^ (n + 1)) ^ 2 ≤ (∑ i, w i ^ n) * (∑ i, w i ^ (n + 2)) := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun i => Real.sqrt (w i ^ n))
    (fun i => Real.sqrt (w i ^ (n + 2)))
  have e1 : ∀ i, Real.sqrt (w i ^ n) * Real.sqrt (w i ^ (n + 2)) = w i ^ (n + 1) := by
    intro i
    rw [← Real.sqrt_mul (pow_nonneg (hw i) n)]
    have h : w i ^ n * w i ^ (n + 2) = (w i ^ (n + 1)) ^ 2 := by ring
    rw [h, Real.sqrt_sq (pow_nonneg (hw i) (n + 1))]
  have e2 : ∀ i, Real.sqrt (w i ^ n) ^ 2 = w i ^ n := fun i => Real.sq_sqrt (pow_nonneg (hw i) n)
  have e3 : ∀ i, Real.sqrt (w i ^ (n + 2)) ^ 2 = w i ^ (n + 2) :=
    fun i => Real.sq_sqrt (pow_nonneg (hw i) (n + 2))
  simp only [e1, e2, e3] at hcs
  exact hcs

/-- (auxiliaire) log-convexité de la trace complète Z(k) = 1 + Σ r_i^k (le vide ajouté comme état de poids 1). -/
theorem aux_Z_convexe (ι : Type) [Fintype ι] (r : ι → ℝ) (hr : ∀ i, 0 ≤ r i) (n : ℕ) :
    (1 + ∑ i, r i ^ (n + 1)) ^ 2 ≤ (1 + ∑ i, r i ^ n) * (1 + ∑ i, r i ^ (n + 2)) := by
  have h := aux_convexe (Option ι) (fun o => o.elim 1 r) (by intro o; cases o <;> simp [hr]) n
  simpa [Fintype.sum_option] using h

/-- (auxiliaire) Z(k) ≥ 1 > 0. -/
theorem aux_Z_pos (ι : Type) [Fintype ι] (r : ι → ℝ) (hr : ∀ i, 0 ≤ r i) (k : ℕ) : 0 < 1 + ∑ i, r i ^ k := by
  have : 0 ≤ ∑ i, r i ^ k := Finset.sum_nonneg (fun i _ => pow_nonneg (hr i) k)
  linarith

/-- (SB1) rapports successifs croissants (log-convexité itérée). -/
theorem rapports_croissants (ι : Type) [Fintype ι] (r : ι → ℝ) (hr : ∀ i, 0 ≤ r i) (k k' : ℕ) (hkk : k ≤ k') :
    (1 + ∑ i, r i ^ (k + 1)) * (1 + ∑ i, r i ^ k') ≤ (1 + ∑ i, r i ^ k) * (1 + ∑ i, r i ^ (k' + 1)) := by
  induction k' with
  | zero =>
    have hk : k = 0 := by omega
    subst hk
    exact le_of_eq (by ring)
  | succ m ih =>
    rcases Nat.lt_or_ge k (m + 1) with hlt | hge
    · have hkm : k ≤ m := by omega
      have ih' := ih hkm
      have hconv := aux_Z_convexe ι r hr m
      have hZm := aux_Z_pos ι r hr m
      have hZk := aux_Z_pos ι r hr k
      have hZk1 := aux_Z_pos ι r hr (k + 1)
      have hZm1 := aux_Z_pos ι r hr (m + 1)
      have hZm2 := aux_Z_pos ι r hr (m + 2)
      -- Z(m) * [Z(k+1) Z(m+1)] ≤ Z(m) * [Z(k) Z(m+2)]
      have h1 : (1 + ∑ i, r i ^ (k + 1)) * (1 + ∑ i, r i ^ m) * (1 + ∑ i, r i ^ (m + 1))
          ≤ (1 + ∑ i, r i ^ k) * (1 + ∑ i, r i ^ (m + 1)) * (1 + ∑ i, r i ^ (m + 1)) :=
        mul_le_mul_of_nonneg_right ih' hZm1.le
      have h2 : (1 + ∑ i, r i ^ k) * ((1 + ∑ i, r i ^ (m + 1)) ^ 2)
          ≤ (1 + ∑ i, r i ^ k) * ((1 + ∑ i, r i ^ m) * (1 + ∑ i, r i ^ (m + 2))) :=
        mul_le_mul_of_nonneg_left hconv hZk.le
      have h3 : (1 + ∑ i, r i ^ m) * ((1 + ∑ i, r i ^ (k + 1)) * (1 + ∑ i, r i ^ (m + 1)))
          ≤ (1 + ∑ i, r i ^ m) * ((1 + ∑ i, r i ^ k) * (1 + ∑ i, r i ^ (m + 1 + 1))) := by
        nlinarith [h1, h2]
      exact le_of_mul_le_mul_left h3 hZm
    · have hk : k = m + 1 := by omega
      subst hk
      exact le_of_eq (by ring)

/-- (SB2) la graine (Rényi-2) décroît en temps à boîte fixée. -/
theorem graine_decroit_en_temps (ι : Type) [Fintype ι] (r : ι → ℝ) (hr : ∀ i, 0 ≤ r i) (n : ℕ) :
    2 * Real.log (1 + ∑ i, r i ^ (n + 1)) - Real.log (1 + ∑ i, r i ^ (2 * (n + 1)))
      ≤ 2 * Real.log (1 + ∑ i, r i ^ n) - Real.log (1 + ∑ i, r i ^ (2 * n)) := by
  have hA := rapports_croissants ι r hr n (2 * n) (by omega)
  have hB := rapports_croissants ι r hr n (2 * n + 1) (by omega)
  have e : 2 * (n + 1) = 2 * n + 1 + 1 := by ring
  rw [e]
  have hZn := aux_Z_pos ι r hr n
  have hZn1 := aux_Z_pos ι r hr (n + 1)
  have hZ2n := aux_Z_pos ι r hr (2 * n)
  have hZ2n1 := aux_Z_pos ι r hr (2 * n + 1)
  have hZ2n2 := aux_Z_pos ι r hr (2 * n + 1 + 1)
  -- Z(n+1)² Z(2n) ≤ Z(n)² Z(2n+2)
  have hkey : (1 + ∑ i, r i ^ (n + 1)) ^ 2 * (1 + ∑ i, r i ^ (2 * n))
      ≤ (1 + ∑ i, r i ^ n) ^ 2 * (1 + ∑ i, r i ^ (2 * n + 1 + 1)) := by
    have hmul := mul_le_mul hA hB (by positivity) (by positivity)
    have h3 : (1 + ∑ i, r i ^ (2 * n + 1)) * ((1 + ∑ i, r i ^ (n + 1)) ^ 2 * (1 + ∑ i, r i ^ (2 * n)))
        ≤ (1 + ∑ i, r i ^ (2 * n + 1)) * ((1 + ∑ i, r i ^ n) ^ 2 * (1 + ∑ i, r i ^ (2 * n + 1 + 1))) := by
      nlinarith [hmul]
    exact le_of_mul_le_mul_left h3 hZ2n1
  have hlog := Real.log_le_log (by positivity) hkey
  rw [Real.log_mul (by positivity) hZ2n.ne', Real.log_mul (by positivity) hZ2n2.ne',
    Real.log_pow, Real.log_pow] at hlog
  push_cast at hlog
  linarith

end GrainesSupplement

/-! ===== `CarreTardif`: a sharper doubling inequality ===== -/
namespace CarreTardif

open Real

/-- Défaut d'une suite : P_s(d) = 2 log(1 + s d) − log(1 + s (2d)). -/
noncomputable def Pseq (s : ℕ → ℝ) (d : ℕ) : ℝ :=
  2 * Real.log (1 + s d) - Real.log (1 + s (2 * d))

/-- Carré fin exact : Ψ(p) = 2 log (2 / (1 + √(1 − (e^p − 1)²))). -/
noncomputable def Psi (p : ℝ) : ℝ :=
  2 * Real.log (2 / (1 + Real.sqrt (1 - (Real.exp p - 1) ^ 2)))


theorem A6_P_nonneg (s : ℕ → ℝ) (d : ℕ) (hd : 3 ≤ d)
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k) :
    Real.log (1 + s d) ≤ Pseq s d := by
  have a := h0 d hd
  have b := h1 d (2 * d) hd (by omega)
  have b0 := h0 (2 * d) (by omega)
  have : Real.log (1 + s (2 * d)) ≤ Real.log (1 + s d) :=
    Real.log_le_log (by linarith) (by linarith)
  unfold Pseq; linarith

theorem A6_exp_P (s : ℕ → ℝ) (d : ℕ) (hd : 3 ≤ d)
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k) :
    Real.exp (Pseq s d) * (1 + s (2 * d)) = (1 + s d) ^ 2 := by
  have a := h0 d hd
  have b0 := h0 (2 * d) (by omega)
  have e : Pseq s d = Real.log ((1 + s d) ^ 2) - Real.log (1 + s (2 * d)) := by
    unfold Pseq; rw [Real.log_pow]; push_cast; ring
  rw [e, Real.exp_sub, Real.exp_log (by positivity), Real.exp_log (by linarith)]
  have : (0:ℝ) < 1 + s (2 * d) := by linarith
  field_simp


/-- (A2) carré tardif exact : la borne du carré fin vaut à tout temps d' ≥ 2d. -/
theorem carre_tardif_exact (s : ℕ → ℝ) (d d' : ℕ) (hd : 3 ≤ d) (hd' : 2 * d ≤ d')
    (h0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ s k)
    (h1 : ∀ k k' : ℕ, 3 ≤ k → k ≤ k' → s k' ≤ s k)
    (h2 : ∀ k : ℕ, 3 ≤ k → s (2 * k) ≤ s k ^ 2)
    (hp : Pseq s d ≤ Real.log 2) :
    Pseq s d' ≤ Psi (Pseq s d) := by
  have hd3 : 3 ≤ 2 * d := by omega
  have hsd' : s d' ≤ s (2 * d) := h1 (2 * d) d' hd3 hd'
  have hsd'0 : 0 ≤ s d' := h0 d' (by omega)
  have hlate1 : Real.log (1 + s d') ≤ Real.log (1 + s (2 * d)) := Real.log_le_log (by linarith) (by linarith)
  have hlate2 : 0 ≤ Real.log (1 + s (2 * d')) := Real.log_nonneg (by linarith [h0 (2 * d') (by omega)])
  have hPdef' : Pseq s d' = 2 * Real.log (1 + s d') - Real.log (1 + s (2 * d')) := rfl
  generalize Real.log (1 + s d') = A at *
  generalize Real.log (1 + s (2 * d')) = B at *
  generalize Pseq s d' = Pd' at *
  have hx := h0 d hd
  have hy := h0 (2 * d) (by omega)
  have hz := h0 (2 * (2 * d)) (by omega)
  have hyx := h1 d (2 * d) hd (by omega)
  have hyx2 := h2 d hd
  have hep := A6_exp_P s d hd h0 h1
  have hPl := A6_P_nonneg s d hd h0 h1
  have hp0 : 0 ≤ Pseq s d := le_trans (Real.log_nonneg (by linarith)) hPl
  have hPdef : Pseq s d = 2 * Real.log (1 + s d) - Real.log (1 + s (2 * d)) := rfl
  have hPdef2 : Pseq s (2 * d) = 2 * Real.log (1 + s (2 * d)) - Real.log (1 + s (2 * (2 * d))) := rfl
  generalize s d = x at *
  generalize s (2 * d) = y at *
  generalize s (2 * (2 * d)) = z at *
  have hy1 : y ≤ 1 := by
    by_contra hcon
    push_neg at hcon
    have l1 : Real.log (1 + y) ≤ Real.log (1 + x) := Real.log_le_log (by linarith) (by linarith)
    have l2 : Real.log 2 < Real.log (1 + y) := Real.log_lt_log (by norm_num) (by linarith)
    linarith
  have hexp2 : Real.exp (Pseq s d) ≤ 2 := by
    calc Real.exp (Pseq s d) ≤ Real.exp (Real.log 2) := Real.exp_le_exp.mpr hp
      _ = 2 := Real.exp_log (by norm_num)
  set Y := Real.exp (Pseq s d) - 1 with hYdef
  have hY0 : 0 ≤ Y := by have := Real.one_le_exp hp0; linarith
  have hY1 : Y ≤ 1 := by linarith
  have hYy : Y * (1 + y) = 2 * x + x ^ 2 - y := by
    have : Real.exp (Pseq s d) = Y + 1 := by rw [hYdef]; ring
    rw [this] at hep; nlinarith
  set q := Real.sqrt y with hq
  have hq0 : 0 ≤ q := Real.sqrt_nonneg y
  have hqq : q ^ 2 = y := Real.sq_sqrt hy
  have hqx : q ≤ x := by
    have := Real.sqrt_le_sqrt hyx2
    rwa [Real.sqrt_sq hx] at this
  have hYq : 2 * q ≤ Y * (1 + q ^ 2) := by
    rw [hqq, hYy]; nlinarith
  have hq1 : q ≤ 1 := by nlinarith
  have h1y : 0 < 1 + y := by linarith
  have hkey : (1 + y) ^ 2 * (1 - Y ^ 2) ≤ (1 - y) ^ 2 := by
    have h4 : (2 * q) ^ 2 ≤ (Y * (1 + q ^ 2)) ^ 2 := pow_le_pow_left₀ (by linarith) hYq 2
    rw [← hqq]
    nlinarith
  have hr : Real.sqrt (1 - Y ^ 2) ≤ (1 - y) / (1 + y) := by
    rw [Real.sqrt_le_iff]
    refine ⟨div_nonneg (by linarith) h1y.le, ?_⟩
    rw [div_pow, le_div_iff₀ (by positivity)]
    linarith
  have hr2 : (1 + y) * (1 + Real.sqrt (1 - Y ^ 2)) ≤ 2 := by
    have := (le_div_iff₀ h1y).mp hr
    nlinarith
  have hr0 : 0 ≤ Real.sqrt (1 - Y ^ 2) := Real.sqrt_nonneg _
  have h3 : 1 + y ≤ 2 / (1 + Real.sqrt (1 - Y ^ 2)) := by
    rw [le_div_iff₀ (by linarith)]; linarith
  have h8 : Real.log (1 + y) ≤ Real.log (2 / (1 + Real.sqrt (1 - Y ^ 2))) :=
    Real.log_le_log h1y h3
  unfold Psi
  change _ ≤ 2 * Real.log (2 / (1 + Real.sqrt (1 - Y ^ 2)))
  linarith

end CarreTardif

/-! ===== `AspectRationnel`: general power inequality, boxes of rational shape ===== -/
namespace AspectRationnel

open Real

/-- Défaut d'une suite : P_s(d) = 2 log(1 + s d) − log(1 + s (2d)). -/
noncomputable def Pseq (s : ℕ → ℝ) (d : ℕ) : ℝ :=
  2 * Real.log (1 + s d) - Real.log (1 + s (2 * d))

/-- (R1) Inégalité de puissance d'un spectre fini, exposants entiers 1 ≤ p ≤ q : (Σ a^q)^p ≤ (Σ a^p)^q. -/
theorem puissance_generale {ι : Type} [Fintype ι] (a : ι → ℝ) (ha : ∀ i, 0 ≤ a i) (p q : ℕ)
    (hp : 1 ≤ p) (hpq : p ≤ q) :
    (∑ i, a i ^ q) ^ p ≤ (∑ i, a i ^ p) ^ q := by
  classical
  rcases isEmpty_or_nonempty ι with hι | hι
  · have hp0 : p ≠ 0 := by omega
    have hq0 : q ≠ 0 := by omega
    simp [Finset.univ_eq_empty, hp0, hq0]
  · obtain ⟨j, -, hj⟩ := Finset.exists_max_image Finset.univ a Finset.univ_nonempty
    set S := ∑ i, a i ^ p with hS
    have hS0 : 0 ≤ S := Finset.sum_nonneg (fun i _ => pow_nonneg (ha i) p)
    have hle : a j ^ p ≤ S :=
      Finset.single_le_sum (f := fun i => a i ^ p) (fun i _ => pow_nonneg (ha i) p) (Finset.mem_univ j)
    have h1 : ∑ i, a i ^ q ≤ S * a j ^ (q - p) := by
      rw [hS, Finset.sum_mul]
      apply Finset.sum_le_sum
      intro i _
      have e : a i ^ q = a i ^ p * a i ^ (q - p) := by
        rw [← pow_add]; congr 1; omega
      rw [e]
      exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (ha i) (hj i (Finset.mem_univ i)) _) (pow_nonneg (ha i) p)
    have h2 : (∑ i, a i ^ q) ^ p ≤ (S * a j ^ (q - p)) ^ p :=
      pow_le_pow_left₀ (Finset.sum_nonneg (fun i _ => pow_nonneg (ha i) q)) h1 p
    have h3 : (S * a j ^ (q - p)) ^ p = S ^ p * (a j ^ p) ^ (q - p) := by
      rw [mul_pow, ← pow_mul, ← pow_mul, Nat.mul_comm (q - p) p]
    have h4 : (a j ^ p) ^ (q - p) ≤ S ^ (q - p) := pow_le_pow_left₀ (pow_nonneg (ha j) p) hle _
    calc (∑ i, a i ^ q) ^ p ≤ S ^ p * (a j ^ p) ^ (q - p) := by rw [← h3]; exact h2
      _ ≤ S ^ p * S ^ (q - p) := mul_le_mul_of_nonneg_left h4 (pow_nonneg hS0 p)
      _ = S ^ q := by rw [← pow_add]; congr 1; omega

/-- (R2) Forme suite de (R1) : pour s(d) = Σ r_i^d, s(q·k)^p ≤ s(p·k)^q. -/
theorem puissance_suite {ι : Type} [Fintype ι] (r : ι → ℝ) (hr : ∀ i, 0 ≤ r i) (k p q : ℕ)
    (hp : 1 ≤ p) (hpq : p ≤ q) :
    (∑ i, r i ^ (q * k)) ^ p ≤ (∑ i, r i ^ (p * k)) ^ q := by
  have h := puissance_generale (fun i => r i ^ k) (fun i => pow_nonneg (hr i) k) p q hp hpq
  have e1 : ∀ i, r i ^ (q * k) = (r i ^ k) ^ q := fun i => pow_mul' (r i) q k
  have e2 : ∀ i, r i ^ (p * k) = (r i ^ k) ^ p := fun i => pow_mul' (r i) p k
  simp only [e1, e2]
  exact h

/-- (R3) Graine d'aspect rationnel, forme TRACE : si la trace excitée au temps p·k est ≤ ε avec ε^q ≤ (1/92)^p,
et si la relation de puissance (R2) tient entre les temps p·k et q·k, le défaut au temps q·k est ≤ 1/46. -/
theorem graine_aspect_rationnel (s : ℕ → ℝ) (k p q : ℕ) (hp : 1 ≤ p) (hpq : p ≤ q) (hk : 3 ≤ p * k)
    (h0 : ∀ j : ℕ, 3 ≤ j → 0 ≤ s j)
    (hpow : s (q * k) ^ p ≤ s (p * k) ^ q)
    (ε : ℝ) (hε : ε ^ q ≤ (1 / 92 : ℝ) ^ p) (hs : s (p * k) ≤ ε) :
    Pseq s (q * k) ≤ 1 / 46 := by
  have hqk : 3 ≤ q * k := le_trans hk (Nat.mul_le_mul_right k hpq)
  have hx : 0 ≤ s (p * k) := h0 _ hk
  have ht : 0 ≤ s (q * k) := h0 _ hqk
  have hz : 0 ≤ s (2 * (q * k)) := h0 _ (by omega)
  have h1 : s (q * k) ^ p ≤ (1 / 92 : ℝ) ^ p :=
    le_trans hpow (le_trans (pow_le_pow_left₀ hx hs q) hε)
  have h2 : s (q * k) ≤ 1 / 92 := le_of_pow_le_pow_left₀ (by omega) (by norm_num) h1
  have h3 : Real.log (1 + s (q * k)) ≤ s (q * k) := by
    have := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 1 + s (q * k) by linarith)
    linarith
  have h4 : 0 ≤ Real.log (1 + s (2 * (q * k))) := Real.log_nonneg (by linarith)
  unfold Pseq
  linarith

/-- (R4) La constante 1/92 de (R3) ne peut pas être remplacée par 1/81 (aspect 4 : p = 1, q = 2, k = 3, ε = 1/9). -/
theorem graine_aspect_rationnel_presque_optimale :
    ∃ s : ℕ → ℝ, (∀ j : ℕ, 0 ≤ s j) ∧ s (2 * 3) ^ 1 ≤ s (1 * 3) ^ 2 ∧ s (1 * 3) ≤ 1 / 9 ∧
      ((1 : ℝ) / 9) ^ 2 ≤ (1 / 81) ^ 1 ∧ 1 / 46 < Pseq s (2 * 3) := by
  refine ⟨fun j => if j < 6 then 1 / 9 else if j < 12 then 1 / 81 else 0, ?_, ?_, ?_, ?_, ?_⟩
  · intro j
    by_cases h6 : j < 6
    · simp only [h6, if_true]; norm_num
    · by_cases h12 : j < 12
      · simp only [h6, h12, if_true, if_false]; norm_num
      · simp only [h6, h12, if_false]; norm_num
  · norm_num
  · norm_num
  · norm_num
  · unfold Pseq
    have e6 : (if (2 * 3 : ℕ) < 6 then (1 / 9 : ℝ) else if (2 * 3 : ℕ) < 12 then 1 / 81 else 0) = 1 / 81 := by norm_num
    have e12 : (if (2 * (2 * 3) : ℕ) < 6 then (1 / 9 : ℝ) else if (2 * (2 * 3) : ℕ) < 12 then 1 / 81 else 0) = 0 := by norm_num
    simp only [e6, e12]
    have hl : 1 - (1 + (1 / 81 : ℝ))⁻¹ ≤ Real.log (1 + 1 / 81) := Real.one_sub_inv_le_log_of_pos (by norm_num)
    have hz : Real.log (1 + (0 : ℝ)) = 0 := by norm_num
    rw [hz]
    norm_num at hl ⊢
    linarith

/-- (R5) Graine d'aspect rationnel, forme DÉFAUT, seuil de la forme exacte φ(ε) = 2 log(1+ε) − log(1+ε²) :
sous (m0)–(m2) et la relation de puissance, P(p·k) ≤ φ(ε) avec ε ≤ 1 et ε^q ≤ (1/92)^p ⇒ P(q·k) ≤ 1/46. -/
theorem graine_aspect_rationnel_P (s : ℕ → ℝ) (k p q : ℕ) (hp : 1 ≤ p) (hpq : p ≤ q) (hk : 3 ≤ p * k)
    (h0 : ∀ j : ℕ, 3 ≤ j → 0 ≤ s j)
    (h1 : ∀ j j' : ℕ, 3 ≤ j → j ≤ j' → s j' ≤ s j)
    (h2 : ∀ j : ℕ, 3 ≤ j → s (2 * j) ≤ s j ^ 2)
    (hpow : s (q * k) ^ p ≤ s (p * k) ^ q)
    (ε : ℝ) (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) (hε : ε ^ q ≤ (1 / 92 : ℝ) ^ p)
    (hgraine : Pseq s (p * k) ≤ 2 * Real.log (1 + ε) - Real.log (1 + ε ^ 2)) :
    Pseq s (q * k) ≤ 1 / 46 := by
  have hx : 0 ≤ s (p * k) := h0 _ hk
  have hy : 0 ≤ s (2 * (p * k)) := h0 _ (by omega)
  have hyx : s (2 * (p * k)) ≤ s (p * k) := h1 _ _ hk (by omega)
  have hyx2 : s (2 * (p * k)) ≤ s (p * k) ^ 2 := h2 _ hk
  have hP : Pseq s (p * k) = 2 * Real.log (1 + s (p * k)) - Real.log (1 + s (2 * (p * k))) := rfl
  have hxε : s (p * k) ≤ ε := by
    rw [hP] at hgraine
    generalize s (p * k) = x at *
    generalize s (2 * (p * k)) = y at *
    have l1 : Real.log (1 + y) ≤ Real.log (1 + x) := Real.log_le_log (by linarith) (by linarith)
    have l2 : Real.log (1 + y) ≤ Real.log (1 + x ^ 2) := Real.log_le_log (by linarith) (by linarith)
    have e1 : Real.log ((1 + ε) ^ 2) = 2 * Real.log (1 + ε) := by rw [Real.log_pow]; push_cast; ring
    have e2 : Real.log (2 * (1 + ε ^ 2)) = Real.log 2 + Real.log (1 + ε ^ 2) :=
      Real.log_mul (by norm_num) (by positivity)
    have l3 : Real.log ((1 + ε) ^ 2) ≤ Real.log (2 * (1 + ε ^ 2)) :=
      Real.log_le_log (by positivity) (by nlinarith [sq_nonneg (1 - ε)])
    have l4 : Real.log (1 + x) ≤ Real.log 2 := by linarith
    have hx1 : x ≤ 1 := by
      by_contra hcon
      push_neg at hcon
      have : Real.log 2 < Real.log (1 + x) := Real.log_lt_log (by norm_num) (by linarith)
      linarith
    have e3 : Real.log ((1 + x) ^ 2 * (1 + ε ^ 2)) = 2 * Real.log (1 + x) + Real.log (1 + ε ^ 2) := by
      rw [Real.log_mul (by positivity) (by positivity), Real.log_pow]; push_cast; ring
    have e4 : Real.log ((1 + ε) ^ 2 * (1 + x ^ 2)) = 2 * Real.log (1 + ε) + Real.log (1 + x ^ 2) := by
      rw [Real.log_mul (by positivity) (by positivity), Real.log_pow]; push_cast; ring
    have l5 : Real.log ((1 + x) ^ 2 * (1 + ε ^ 2)) ≤ Real.log ((1 + ε) ^ 2 * (1 + x ^ 2)) := by
      rw [e3, e4]; linarith
    have l6 : (1 + x) ^ 2 * (1 + ε ^ 2) ≤ (1 + ε) ^ 2 * (1 + x ^ 2) :=
      (Real.log_le_log_iff (by positivity) (by positivity)).mp l5
    have h7 : (x - ε) * (1 - ε * x) ≤ 0 := by nlinarith [l6]
    have h8 : ε * x ≤ 1 := by
      have := mul_le_mul hε1 hx1 hx (by norm_num : (0 : ℝ) ≤ 1)
      linarith
    by_contra hcon
    push_neg at hcon
    rcases lt_or_eq_of_le h8 with hlt | heq
    · have := mul_pos (sub_pos.mpr hcon) (sub_pos.mpr hlt)
      linarith
    · have : ε * x ≤ ε * 1 := mul_le_mul_of_nonneg_left hx1 hε0
      linarith
  exact graine_aspect_rationnel s k p q hp hpq hk h0 hpow ε hε hxε

/-- (R6) Le même pour un SPECTRE FINI s(d) = Σ r_i^d, 0 ≤ r_i ≤ 1 : aucune autre hypothèse que la graine. -/
theorem graine_aspect_rationnel_spectre {ι : Type} [Fintype ι] (r : ι → ℝ) (hr0 : ∀ i, 0 ≤ r i) (hr1 : ∀ i, r i ≤ 1)
    (k p q : ℕ) (hp : 1 ≤ p) (hpq : p ≤ q) (hk : 3 ≤ p * k)
    (ε : ℝ) (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) (hε : ε ^ q ≤ (1 / 92 : ℝ) ^ p)
    (hgraine : Pseq (fun d => ∑ i, r i ^ d) (p * k) ≤ 2 * Real.log (1 + ε) - Real.log (1 + ε ^ 2)) :
    Pseq (fun d => ∑ i, r i ^ d) (q * k) ≤ 1 / 46 := by
  have hm0 : ∀ j : ℕ, 3 ≤ j → 0 ≤ (fun d => ∑ i, r i ^ d) j :=
    fun j _ => Finset.sum_nonneg (fun i _ => pow_nonneg (hr0 i) j)
  have hm1 : ∀ j j' : ℕ, 3 ≤ j → j ≤ j' → (fun d => ∑ i, r i ^ d) j' ≤ (fun d => ∑ i, r i ^ d) j :=
    fun j j' _ hjj' => Finset.sum_le_sum (fun i _ => pow_le_pow_of_le_one (hr0 i) (hr1 i) hjj')
  have hm2 : ∀ j : ℕ, 3 ≤ j → (fun d => ∑ i, r i ^ d) (2 * j) ≤ (fun d => ∑ i, r i ^ d) j ^ 2 := by
    intro j _
    have h := puissance_suite r hr0 j 1 2 (le_refl 1) (by norm_num)
    simpa using h
  have hpw : (fun d => ∑ i, r i ^ d) (q * k) ^ p ≤ (fun d => ∑ i, r i ^ d) (p * k) ^ q :=
    puissance_suite r hr0 k p q hp hpq
  exact graine_aspect_rationnel_P (fun d => ∑ i, r i ^ d) k p q hp hpq hk hm0 hm1 hm2 hpw ε hε0 hε1 hε hgraine

end AspectRationnel

/-!
## Part M2: boxes of rational shape, and shape 4 with a sharper threshold

  * (M6) `Maitre.graine_aspect_rationnel_trou`: box of shape m = 2q/p ≥ 2, side 2·q·k and time p·k, threshold
        φ(ε) = 2 log(1+ε) − log(1+ε²) with ε ≤ 1 and ε^q ≤ (1/92)^p. Extra hypothesis `hpow`: s(q·k)^p ≤ s(p·k)^q on this section
        (true for every finite spectrum: `AspectRationnel.puissance_suite`; (m3) of part M is the case p = 2, q = 3).
  * (M7) `Maitre.graine_aspect4_exacte_trou`: box of shape 4 with the threshold Ψ(α₄(n)) ≤ 1/46 (and α₄(n) ≤ log 2).
  * (M8) `Maitre.non_vacuite_aspect_rationnel`: the hypotheses of (M6) can hold together (F ≡ 0, ε = 0, p = 1, q = 2, k = 3).
-/
namespace Maitre

open Real SeuilOptimal

/-- (M6) Box of rational shape m = 2q/p ≥ 2 ⇒ decay bound on every cube N ≥ 16·q·k. -/
theorem graine_aspect_rationnel_trou (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (k p q : ℕ) (hp : 1 ≤ p) (hpq : p ≤ q) (hk : 3 ≤ p * k)
    (sm : ℕ → ℝ) (Lm : ℝ) (hrepm : RepSeq3 F (2 * (q * k)) (2 * (q * k)) (2 * (q * k)) sm Lm)
    (hpow : sm (q * k) ^ p ≤ sm (p * k) ^ q)
    (ε : ℝ) (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) (hε : ε ^ q ≤ (1 / 92 : ℝ) ^ p)
    (H_aspect : Q F (2 * (q * k)) (2 * (q * k)) (2 * (q * k)) (p * k) ≤ 2 * Real.log (1 + ε) - Real.log (1 + ε ^ 2))
    (N : ℕ) (hN : 16 * (q * k) ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * (q * k)) ≤ N ∧ N < 2 ^ (j + 1) * (16 * (q * k)) ∧
      s (2 ^ j * (16 * (q * k))) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  have hqk : 3 ≤ q * k := le_trans hk (Nat.mul_le_mul_right k hpq)
  have e : ∀ d : ℕ, AspectRationnel.Pseq sm d = SeuilOptimal.Pseq sm d := fun _ => rfl
  have hx : AspectRationnel.Pseq sm (p * k) ≤ 2 * Real.log (1 + ε) - Real.log (1 + ε ^ 2) := by
    rw [e, ← Q_eq_Pseq hrepm (p * k) hk]; exact H_aspect
  have hy : AspectRationnel.Pseq sm (q * k) ≤ 1 / 46 :=
    AspectRationnel.graine_aspect_rationnel_P sm k p q hp hpq hk hrepm.1 hrepm.2.1 hrepm.2.2.1 hpow ε hε0 hε1 hε hx
  have hgraine : Q F (2 * (q * k)) (2 * (q * k)) (2 * (q * k)) (q * k) ≤ 1 / 46 := by
    rw [Q_eq_Pseq hrepm (q * k) hqk, ← e]; exact hy
  exact graine_une_boite_trou F hs12 hs23 hs34 hF (q * k) hqk hgraine N hN s L hrep

/-- (M7) Box of shape 4, sharper threshold: Ψ(α₄(n)) ≤ 1/46 and α₄(n) ≤ log 2 ⇒ decay bound on every cube N ≥ 32 n
(Ψ(p) = 2 log(2/(1+√(1−(e^p−1)²))) is `SeuilOptimal.Psi`; α₄(n) = 2 log Z((4n)³×n) − log Z((4n)³×2n)). -/
theorem graine_aspect4_exacte_trou (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (H_log2 : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n ≤ Real.log 2)
    (H_aspect4 : Psi (Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * (2 * n) ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * (2 * n)) ≤ N ∧ N < 2 ^ (j + 1) * (16 * (2 * n)) ∧
      s (2 ^ j * (16 * (2 * n))) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  have h4 : 3 ≤ 2 * (2 * n) := by omega
  obtain ⟨s4, L4, hrep4⟩ := hF (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) h4 h4 h4
  have hQ : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n = Pseq s4 n := Q_eq_Pseq hrep4 n hn
  rw [hQ] at H_log2 H_aspect4
  have hy : Pseq s4 (2 * n) ≤ Psi (Pseq s4 n) :=
    sq_fine_exact s4 n hn hrep4.1 hrep4.2.1 hrep4.2.2.1 H_log2
  have hgraine : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46 := by
    rw [Q_eq_Pseq hrep4 (2 * n) (by omega)]
    exact le_trans hy H_aspect4
  exact graine_une_boite_trou F hs12 hs23 hs34 hF (2 * n) (by omega) hgraine N hN s L hrep

/-- (M8) The hypotheses of (M6) can hold together (F ≡ 0, s ≡ 0, ε = 0; p = 1, q = 2, k = 3). -/
theorem non_vacuite_aspect_rationnel :
    ∃ (F : ℕ → ℕ → ℕ → ℕ → ℝ) (sm : ℕ → ℝ) (Lm : ℝ) (ε : ℝ),
      (∀ a b c d, F a b c d = F b a c d) ∧ (∀ a b c d, F a b c d = F a c b d) ∧ (∀ a b c d, F a b c d = F a b d c) ∧ HypSeq3 F ∧
      RepSeq3 F (2 * (2 * 3)) (2 * (2 * 3)) (2 * (2 * 3)) sm Lm ∧ sm (2 * 3) ^ 1 ≤ sm (1 * 3) ^ 2 ∧
      0 ≤ ε ∧ ε ≤ 1 ∧ ε ^ 2 ≤ (1 / 92 : ℝ) ^ 1 ∧
      Q F (2 * (2 * 3)) (2 * (2 * 3)) (2 * (2 * 3)) (1 * 3) ≤ 2 * Real.log (1 + ε) - Real.log (1 + ε ^ 2) := by
  refine ⟨fun _ _ _ _ => 0, fun _ => 0, 0, 0, fun _ _ _ _ => rfl, fun _ _ _ _ => rfl, fun _ _ _ _ => rfl, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro a b c _ _ _
    refine ⟨fun _ => 0, 0, fun _ _ => le_refl _, fun _ _ _ _ => le_refl _, fun _ _ => by norm_num, fun d _ => by simp⟩
  · refine ⟨fun _ _ => le_refl _, fun _ _ _ _ => le_refl _, fun _ _ => by norm_num, fun d _ => by simp⟩
  · norm_num
  · norm_num
  · norm_num
  · norm_num
  · unfold Q
    norm_num

end Maitre



/-!
# Additions: a superfluous hypothesis removed, spectral reading, uniqueness of the sequence form, an example
-/

/-! ===== `deux_moities` without the hypothesis `hvide` ===== -/
namespace Graines
open Real

theorem deux_moities_SANS_hvide (t : (Fin 3 → Bool) → ℝ) (ht : ∀ e, 0 ≤ t e) (s0 δ : ℝ)
    (hneutre : t (fun _ => false) ≤ 1 + s0)
    (htors : ∀ i : Fin 3, (∑ e, t e) - (∑ e, chi (fun j => decide (j = i)) e * t e) ≤ δ * ∑ e, t e)
    (hs0 : s0 ≤ 1 / 200) (hδ : δ ≤ 1 / 300) :
    2 * Real.log (∑ e, t e) ≤ 1 / 46 := by
  have hpar := aux_parite t ht
  simp only at hpar
  have hchi0 : ∀ e : Fin 3 → Bool, chi (fun _ => false) e = 1 := by
    intro e; simp [chi]
  have hZ0 : (∑ e, chi (fun _ => false) e * t e) = ∑ e, t e := by
    apply Finset.sum_congr rfl; intro e _; rw [hchi0 e]; ring
  rw [hZ0] at hpar
  have hflux : (∑ e ∈ Finset.univ.filter (fun e : Fin 3 → Bool => e ≠ (fun _ => false)), t e)
      = (∑ e, t e) - t (fun _ => false) := by
    rw [Finset.filter_ne', Finset.sum_erase_eq_sub (Finset.mem_univ _)]
  rw [hflux] at hpar
  have hsum3 : ∑ i : Fin 3, ((∑ e, t e) - ∑ e, chi (fun j => decide (j = i)) e * t e) ≤ 3 * (δ * ∑ e, t e) := by
    rw [Fin.sum_univ_three]
    linarith [htors 0, htors 1, htors 2]
  have hTnn : (0:ℝ) ≤ ∑ e, t e := Finset.sum_nonneg (fun e _ => ht e)
  have hδT : δ * (∑ e, t e) ≤ (1 / 300) * ∑ e, t e :=
    mul_le_mul_of_nonneg_right hδ hTnn
  have hT : (∑ e, t e) ≤ 201 / 199 := by linarith
  by_cases hT0 : (∑ e, t e) = 0
  · rw [hT0]; simp
  · have hTpos : (0:ℝ) < ∑ e, t e := lt_of_le_of_ne hTnn (Ne.symm hT0)
    have hlog : Real.log (∑ e, t e) ≤ (∑ e, t e) - 1 :=
      Real.log_le_sub_one_of_pos hTpos
    linarith

end Graines

/-! ===== `AuditB`: spectral reading of the decay bound ===== -/
namespace AuditB
open Real

noncomputable def sW : ℕ → ℝ := fun d => if d < 96 then 1 else 0

lemma sW_m0 : ∀ d : ℕ, 3 ≤ d → 0 ≤ sW d := by
  intro d _; unfold sW; split_ifs <;> norm_num
lemma sW_m1 : ∀ d d' : ℕ, 3 ≤ d → d ≤ d' → sW d' ≤ sW d := by
  intro d d' _ hdd; unfold sW; split_ifs <;> norm_num <;> omega
lemma sW_m2 : ∀ d : ℕ, 3 ≤ d → sW (2 * d) ≤ sW d ^ 2 := by
  intro d hd; unfold sW; split_ifs <;> norm_num <;> omega

lemma sW_conclusion : (2:ℕ) ^ 1 * 48 ≤ 96 ∧ 96 < 2 ^ (1 + 1) * 48 ∧
    sW (2 ^ 1 * 48) ≤ (43 / 46 : ℝ) ^ (2 ^ 1) := by
  refine ⟨by norm_num, by norm_num, ?_⟩
  have : sW (2 ^ 1 * 48) = 0 := by unfold sW; norm_num
  rw [this]; positivity

lemma sW_seed_not_bounded : ¬ (sW 48 ≤ 43 / 46) := by
  have : sW 48 = 1 := by unfold sW; norm_num
  rw [this]; norm_num

/-- NEGATIVE FINDING (b): (m0)-(m2) + the stated conclusion do NOT bound s at the seed scale m. -/
theorem conclusion_does_not_bound_seed :
    ∃ s : ℕ → ℝ, (∀ d : ℕ, 3 ≤ d → 0 ≤ s d) ∧ (∀ d d' : ℕ, 3 ≤ d → d ≤ d' → s d' ≤ s d) ∧
      (∀ d : ℕ, 3 ≤ d → s (2 * d) ≤ s d ^ 2) ∧
      (∃ j : ℕ, 2 ^ j * 48 ≤ 96 ∧ 96 < 2 ^ (j + 1) * 48 ∧ s (2 ^ j * 48) ≤ (43/46:ℝ) ^ (2 ^ j)) ∧
      ¬ (s 48 ≤ 43 / 46) :=
  ⟨sW, sW_m0, sW_m1, sW_m2, ⟨1, sW_conclusion⟩, sW_seed_not_bounded⟩

/-- POSITIVE (b): under the SPECTRAL form the conclusion DOES bound every mode at the seed scale. -/
theorem spectral_reading (ι : Type) [Fintype ι] (r : ι → ℝ) (hr0 : ∀ i, 0 ≤ r i)
    (m j : ℕ) (hbound : (∑ i, r i ^ (2 ^ j * m)) ≤ (43 / 46 : ℝ) ^ (2 ^ j)) :
    ∀ i, r i ^ m ≤ 43 / 46 := by
  intro i
  by_contra hcon
  push_neg at hcon
  have hp : (0:ℝ) ≤ 43 / 46 := by norm_num
  have hlt : (43 / 46 : ℝ) ^ (2 ^ j) < (r i ^ m) ^ (2 ^ j) :=
    pow_lt_pow_left₀ hcon hp (by positivity)
  have hle : r i ^ (2 ^ j * m) ≤ ∑ k, r k ^ (2 ^ j * m) :=
    Finset.single_le_sum (fun k _ => pow_nonneg (hr0 k) _) (Finset.mem_univ i)
  have e : r i ^ (2 ^ j * m) = (r i ^ m) ^ (2 ^ j) := by rw [pow_mul']
  rw [e] at hle
  linarith [hbound, hlt, hle]

/-- the witness sW is NOT of spectral form with ratios in [0,1] (so it does not contradict W2's paper claim):
    a finite sum of powers with r_i ≤ 1 that equals 1 at d=48 and 0 at d=96 is impossible. -/
theorem sW_not_spectral (ι : Type) [Fintype ι] (r : ι → ℝ) (hr0 : ∀ i, 0 ≤ r i)
    (hr1 : ∀ i, r i ≤ 1)
    (h48 : ∑ i, r i ^ 48 = 1) (h96 : ∑ i, r i ^ 96 = 0) : False := by
  have hnn : ∀ i ∈ (Finset.univ : Finset ι), 0 ≤ r i ^ 96 := fun i _ => pow_nonneg (hr0 i) _
  have hzero : ∀ i, r i ^ 96 = 0 := by
    have := (Finset.sum_eq_zero_iff_of_nonneg hnn).mp h96
    intro i; exact this i (Finset.mem_univ i)
  have hz : ∀ i, r i = 0 := by
    intro i
    by_contra hi
    have : (0:ℝ) < r i := lt_of_le_of_ne (hr0 i) (Ne.symm hi)
    have := pow_pos this 96
    rw [hzero i] at this; exact lt_irrefl _ this
  have : ∑ i, r i ^ 48 = 0 := by
    apply Finset.sum_eq_zero; intro i _; rw [hz i]; norm_num
  rw [this] at h48; exact zero_ne_one h48

end AuditB

/-! ===== `AuditC`: uniqueness of the sequence form ===== -/
namespace AuditC
open Real

/-- Helper: if (1+a d)·e^{dε} ≤ 1+B for all d ≥ 3, with a d ≥ 0 and ε > 0, then dε ≤ B for all d ≥ 3. -/
lemma growth_bound (a : ℕ → ℝ) (ha : ∀ d : ℕ, 3 ≤ d → 0 ≤ a d) (B ε : ℝ) (hε : 0 < ε)
    (h : ∀ d : ℕ, 3 ≤ d → (1 + a d) * Real.exp ((d : ℝ) * ε) ≤ 1 + B) :
    ∀ d : ℕ, 3 ≤ d → (d : ℝ) * ε ≤ B := by
  intro d hd
  have hpos : 0 < Real.exp ((d : ℝ) * ε) := Real.exp_pos _
  have h1 : (1:ℝ) ≤ 1 + a d := by linarith [ha d hd]
  have hE : Real.exp ((d : ℝ) * ε) ≤ (1 + a d) * Real.exp ((d : ℝ) * ε) := by
    nlinarith [hpos, h1]
  have hge : 1 + (d : ℝ) * ε ≤ Real.exp ((d : ℝ) * ε) := by
    have := Real.add_one_le_exp ((d : ℝ) * ε); linarith
  linarith [h d hd, hE, hge]

lemma arch (B ε : ℝ) (hε : 0 < ε) (h : ∀ d : ℕ, 3 ≤ d → (d : ℝ) * ε ≤ B) : False := by
  obtain ⟨M, hM⟩ := exists_nat_gt (B / ε)
  have hb := h (M + 3) (by omega)
  have hMr : B / ε < ((M + 3 : ℕ) : ℝ) := by
    have : (M : ℝ) ≤ ((M + 3 : ℕ) : ℝ) := by exact_mod_cast (by omega)
    linarith
  have hlt : B < ((M + 3 : ℕ) : ℝ) * ε := by rwa [div_lt_iff₀ hε] at hMr
  linarith

def RepSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c : ℕ) (s : ℕ → ℝ) (L : ℝ) : Prop :=
  (∀ d : ℕ, 3 ≤ d → 0 ≤ s d) ∧ (∀ d d' : ℕ, 3 ≤ d → d ≤ d' → s d' ≤ s d) ∧
    (∀ d : ℕ, 3 ≤ d → s (2 * d) ≤ s d ^ 2) ∧
    ∀ d : ℕ, 3 ≤ d → F a b c d = (d : ℝ) * L + Real.log (1 + s d)

/-- UNIQUENESS of the sequence representation on a section (uses only (m0) and (m1)). -/
theorem rep_unique {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {s s' : ℕ → ℝ} {L L' : ℝ}
    (h : RepSeq3 F a b c s L) (h' : RepSeq3 F a b c s' L') :
    L = L' ∧ ∀ d : ℕ, 3 ≤ d → s d = s' d := by
  obtain ⟨h0, h1, _, hF⟩ := h
  obtain ⟨h0', h1', _, hF'⟩ := h'
  have hmul : ∀ d : ℕ, 3 ≤ d → (1 + s d) * Real.exp ((d : ℝ) * (L - L')) = 1 + s' d := by
    intro d hd
    have hp : (0:ℝ) < 1 + s d := by linarith [h0 d hd]
    have hp' : (0:ℝ) < 1 + s' d := by linarith [h0' d hd]
    have e := (hF d hd).symm.trans (hF' d hd)
    have hr : Real.log (1 + s d) + (d : ℝ) * (L - L') = Real.log (1 + s' d) := by linarith
    have := congrArg Real.exp hr
    rwa [Real.exp_add, Real.exp_log hp, Real.exp_log hp'] at this
  have hmul' : ∀ d : ℕ, 3 ≤ d → (1 + s' d) * Real.exp ((d : ℝ) * (L' - L)) = 1 + s d := by
    intro d hd
    have e := hmul d hd
    have hE : Real.exp ((d : ℝ) * (L - L')) * Real.exp ((d : ℝ) * (L' - L)) = 1 := by
      rw [← Real.exp_add]; have : (d : ℝ) * (L - L') + (d : ℝ) * (L' - L) = 0 := by ring
      rw [this, Real.exp_zero]
    have hpos : 0 < Real.exp ((d : ℝ) * (L - L')) := Real.exp_pos _
    nlinarith [e, hE, hpos, Real.exp_pos ((d : ℝ) * (L' - L)), h0 d hd, h0' d hd]
  have hLL : L = L' := by
    by_contra hne
    have hε0 : L - L' ≠ 0 := by intro hz; apply hne; linarith
    rcases lt_or_gt_of_ne hε0 with hneg | hposε
    · have hε : (0:ℝ) < L' - L := by linarith
      have hb : ∀ d : ℕ, 3 ≤ d → (1 + s' d) * Real.exp ((d : ℝ) * (L' - L)) ≤ 1 + s 3 := by
        intro d hd
        rw [hmul' d hd]
        have := h1 3 d (le_refl 3) hd
        linarith
      exact arch (s 3) (L' - L) hε (growth_bound s' h0' (s 3) (L' - L) hε hb)
    · have hb : ∀ d : ℕ, 3 ≤ d → (1 + s d) * Real.exp ((d : ℝ) * (L - L')) ≤ 1 + s' 3 := by
        intro d hd
        rw [hmul d hd]
        have := h1' 3 d (le_refl 3) hd
        linarith
      exact arch (s' 3) (L - L') hposε (growth_bound s h0 (s' 3) (L - L') hposε hb)
  refine ⟨hLL, ?_⟩
  intro d hd
  have hp : (0:ℝ) < 1 + s d := by linarith [h0 d hd]
  have hp' : (0:ℝ) < 1 + s' d := by linarith [h0' d hd]
  have e := hmul d hd
  rw [hLL] at e
  have hz : ((d : ℝ) * (L' - L')) = 0 := by ring
  rw [hz, Real.exp_zero, mul_one] at e
  linarith

end AuditC

/-! ===== `Audit`: an example that satisfies the hypotheses with a nonzero test quantity ===== -/
namespace Audit
open Real

lemma binom_m2 (u : ℝ) (hu : 0 ≤ u) : ∀ V : ℕ, (1 + u ^ 2) ^ V - 1 ≤ ((1 + u) ^ V - 1) ^ 2 := by
  intro V
  induction V with
  | zero => norm_num
  | succ V ih =>
      have hB : (0:ℝ) ≤ (1 + u) ^ V - 1 := by
        have h : (1:ℝ) ≤ (1 + u) ^ V := one_le_pow₀ (by linarith)
        linarith
      have e1 : (1 + u ^ 2) ^ (V + 1) - 1 = ((1 + u ^ 2) ^ V - 1) * (1 + u ^ 2) + u ^ 2 := by
        rw [pow_succ]; ring
      have e2 : (1 + u) ^ (V + 1) - 1 = ((1 + u) ^ V - 1) * (1 + u) + u := by
        rw [pow_succ]; ring
      rw [e1, e2]
      nlinarith [ih, hB, hu, sq_nonneg u, mul_nonneg hB hu, mul_nonneg hu hu]

lemma nat_bound : ∀ n : ℕ, 1 ≤ n → n ^ 3 * 1000 ≤ 1000 ^ n := by
  intro n hn
  induction n, hn using Nat.le_induction with
  | base => norm_num
  | succ m hm ih =>
      have h8 : (m + 1) ^ 3 ≤ 8 * m ^ 3 := by nlinarith [hm, sq_nonneg m, m ^ 3]
      calc (m + 1) ^ 3 * 1000 ≤ (8 * m ^ 3) * 1000 := Nat.mul_le_mul_right 1000 h8
        _ = 8 * (m ^ 3 * 1000) := by ring
        _ ≤ 8 * 1000 ^ m := Nat.mul_le_mul_left 8 ih
        _ ≤ 1000 * 1000 ^ m := Nat.mul_le_mul_right _ (by norm_num)
        _ = 1000 ^ (m + 1) := by ring

noncomputable def h (x : ℕ) : ℝ := Real.log (1 + ((1:ℝ)/1000) ^ x)

noncomputable def Fm (a b c d : ℕ) : ℝ :=
  ((a:ℝ) * b * c) * h d + ((a:ℝ) * b * d) * h c + ((a:ℝ) * c * d) * h b + ((b:ℝ) * c * d) * h a

lemma h_nn (x : ℕ) : 0 ≤ h x := Real.log_nonneg (by
  have : (0:ℝ) ≤ ((1:ℝ)/1000) ^ x := by positivity
  linarith)

lemma h_le (x : ℕ) : h x ≤ ((1:ℝ)/1000) ^ x := by
  have hp : (0:ℝ) < 1 + ((1:ℝ)/1000) ^ x := by positivity
  have := Real.log_le_sub_one_of_pos hp
  unfold h; linarith

lemma Fm_s12 : ∀ a b c d, Fm a b c d = Fm b a c d := by intro a b c d; unfold Fm; ring
lemma Fm_s23 : ∀ a b c d, Fm a b c d = Fm a c b d := by intro a b c d; unfold Fm; ring
lemma Fm_s34 : ∀ a b c d, Fm a b c d = Fm a b d c := by intro a b c d; unfold Fm; ring

def RepSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c : ℕ) (s : ℕ → ℝ) (L : ℝ) : Prop :=
  (∀ d : ℕ, 3 ≤ d → 0 ≤ s d) ∧ (∀ d d' : ℕ, 3 ≤ d → d ≤ d' → s d' ≤ s d) ∧
    (∀ d : ℕ, 3 ≤ d → s (2 * d) ≤ s d ^ 2) ∧
    ∀ d : ℕ, 3 ≤ d → F a b c d = (d : ℝ) * L + Real.log (1 + s d)

def HypSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) : Prop :=
  ∀ a b c : ℕ, 3 ≤ a → 3 ≤ b → 3 ≤ c → ∃ (s : ℕ → ℝ) (L : ℝ), RepSeq3 F a b c s L

def Q (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c d : ℕ) : ℝ := 2 * F a b c d - F a b c (2 * d)

lemma Fm_rep (a b c : ℕ) :
    RepSeq3 Fm a b c (fun d => (1 + ((1:ℝ)/1000) ^ d) ^ (a * b * c) - 1)
      (((a:ℝ) * b) * h c + ((a:ℝ) * c) * h b + ((b:ℝ) * c) * h a) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro d _
    have : (1:ℝ) ≤ (1 + ((1:ℝ)/1000) ^ d) ^ (a * b * c) := one_le_pow₀ (by
      have : (0:ℝ) ≤ ((1:ℝ)/1000) ^ d := by positivity
      linarith)
    simp only []
    linarith
  · intro d d' _ hdd
    have h1 : ((1:ℝ)/1000) ^ d' ≤ ((1:ℝ)/1000) ^ d :=
      pow_le_pow_of_le_one (by norm_num) (by norm_num) hdd
    have h0 : (0:ℝ) ≤ 1 + ((1:ℝ)/1000) ^ d' := by positivity
    have := pow_le_pow_left₀ h0 (by linarith : 1 + ((1:ℝ)/1000) ^ d' ≤ 1 + ((1:ℝ)/1000) ^ d) (a * b * c)
    simp only []
    linarith
  · intro d _
    show (1 + ((1:ℝ)/1000) ^ (2 * d)) ^ (a * b * c) - 1
      ≤ ((1 + ((1:ℝ)/1000) ^ d) ^ (a * b * c) - 1) ^ 2
    have e : ((1:ℝ)/1000) ^ (2 * d) = (((1:ℝ)/1000) ^ d) ^ 2 := by rw [pow_mul']
    rw [e]
    exact binom_m2 _ (by positivity) _
  · intro d _
    have e : Real.log (1 + ((1 + ((1:ℝ)/1000) ^ d) ^ (a * b * c) - 1))
        = ((a * b * c : ℕ) : ℝ) * h d := by
      rw [show (1:ℝ) + ((1 + ((1:ℝ)/1000) ^ d) ^ (a * b * c) - 1)
          = (1 + ((1:ℝ)/1000) ^ d) ^ (a * b * c) by ring, Real.log_pow]
      unfold h; push_cast; ring
    rw [e]
    unfold Fm
    push_cast
    ring

theorem Fm_HypSeq3 : HypSeq3 Fm := fun a b c _ _ _ => ⟨_, _, Fm_rep a b c⟩

lemma Q_formula (n : ℕ) : Q Fm (2 * n) (2 * n) (2 * n) n = 8 * (n:ℝ) ^ 3 * (2 * h n - h (2 * n)) := by
  unfold Q Fm
  push_cast
  ring

theorem Fm_seed : ∀ n : ℕ, Q Fm (2 * n) (2 * n) (2 * n) n ≤ 1 / 46 := by
  intro n
  rcases Nat.eq_zero_or_pos n with hn | hn
  · subst hn; unfold Q Fm; norm_num
  · rw [Q_formula]
    have h1 : 2 * h n - h (2 * n) ≤ 2 * ((1:ℝ)/1000) ^ n := by
      have := h_nn (2 * n); have := h_le n; linarith
    have h2 : (8:ℝ) * (n:ℝ) ^ 3 ≥ 0 := by positivity
    have h3 : 8 * (n:ℝ) ^ 3 * (2 * h n - h (2 * n)) ≤ 8 * (n:ℝ) ^ 3 * (2 * ((1:ℝ)/1000) ^ n) :=
      mul_le_mul_of_nonneg_left h1 h2
    have hb := nat_bound n hn
    have hb' : ((n:ℝ) ^ 3 * 1000) ≤ (1000:ℝ) ^ n := by exact_mod_cast hb
    have hpos : (0:ℝ) < (1000:ℝ) ^ n := by positivity
    have h4 : (n:ℝ) ^ 3 * ((1:ℝ)/1000) ^ n ≤ 1 / 1000 := by
      rw [div_pow, one_pow, mul_one_div,
        div_le_div_iff₀ hpos (by norm_num : (0:ℝ) < 1000)]
      nlinarith [hb']
    nlinarith [h3, h4, h2]

theorem non_vacuite_graine_non_nulle :
    ∃ F : ℕ → ℕ → ℕ → ℕ → ℝ, (∀ a b c d, F a b c d = F b a c d) ∧ (∀ a b c d, F a b c d = F a c b d) ∧
      (∀ a b c d, F a b c d = F a b d c) ∧ HypSeq3 F ∧
      (∀ n : ℕ, Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46) ∧ 0 < Q F 6 6 6 3 := by
  refine ⟨Fm, Fm_s12, Fm_s23, Fm_s34, Fm_HypSeq3, Fm_seed, ?_⟩
  have e : Q Fm 6 6 6 3 = 8 * (3:ℝ) ^ 3 * (2 * h 3 - h 6) := by
    have := Q_formula 3
    norm_num at this ⊢
    linarith [this]
  rw [e]
  have key : h 6 < 2 * h 3 := by
    have h3pos : (0:ℝ) < ((1:ℝ)/1000) ^ 3 := by positivity
    have hp2 : (0:ℝ) < 1 + ((1:ℝ)/1000) ^ 6 := by positivity
    have e6 : ((1:ℝ)/1000) ^ 6 = (((1:ℝ)/1000) ^ 3) ^ 2 := by rw [← pow_mul']
    have hlt : 1 + ((1:ℝ)/1000) ^ 6 < (1 + ((1:ℝ)/1000) ^ 3) ^ 2 := by
      rw [e6]; nlinarith [h3pos]
    have := Real.log_lt_log hp2 hlt
    rw [Real.log_pow] at this
    unfold h
    push_cast at this ⊢
    linarith
  nlinarith [key]

end Audit

/-!
## Part M3: consequences for the functions F of part M

  * (M9)  `Maitre.representation_unique`: on a section, (L, s) is unique (for d ≥ 3).
  * (M10) `Maitre.non_vacuite_graine_non_nulle`: (W1), (W2) and the test hold together for some F with a nonzero test quantity.
  * (M11) `Maitre.graine_deux_moities_trou_sans_vide`: (M4) without the hypothesis `hvide`.
  * (M12) `Maitre.trou_lecture_spectrale`: if s(d) = Σ r_i^d, the common conclusion gives r_i^m ≤ 43/46 for each i.
  * (M13) `Maitre.graine_deux_moities_trou_spectral`: spectral form of (M11).
  * (M14) `Maitre.graine_une_boite_trou_spectral`: spectral form of (M1).
-/
namespace Maitre

open Real SeuilOptimal

/-- (M9) Unicité de la représentation en forme suite d'une section. -/
theorem representation_unique {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {s s' : ℕ → ℝ} {L L' : ℝ}
    (h : RepSeq3 F a b c s L) (h' : RepSeq3 F a b c s' L') :
    L = L' ∧ ∀ d : ℕ, 3 ≤ d → s d = s' d :=
  AuditC.rep_unique h h'

/-- (M10) Non-vacuité avec une graine non nulle. -/
theorem non_vacuite_graine_non_nulle :
    ∃ F : ℕ → ℕ → ℕ → ℕ → ℝ, (∀ a b c d, F a b c d = F b a c d) ∧ (∀ a b c d, F a b c d = F a c b d) ∧
      (∀ a b c d, F a b c d = F a b d c) ∧ HypSeq3 F ∧
      (∀ n : ℕ, Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46) ∧ 0 < Q F 6 6 6 3 :=
  Audit.non_vacuite_graine_non_nulle

/-- (M11) (H_neutre) ∧ (H_flux) à une taille ⇒ trou sur tous les cubes N ≥ 16 n, sans l'hypothèse `hvide`. -/
theorem graine_deux_moities_trou_sans_vide (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (sB : ℕ → ℝ) (LB : ℝ) (hrepB : RepSeq3 F (2 * n) (2 * n) (2 * n) sB LB)
    (t : (Fin 3 → Bool) → ℝ) (ht : ∀ e, 0 ≤ t e)
    (hsect : ∑ e, t e = 1 + sB n)
    (s0 δ : ℝ)
    (hneutre : t (fun _ => false) ≤ 1 + s0)
    (htors : ∀ i : Fin 3, (∑ e, t e) - (∑ e, Graines.chi (fun j => decide (j = i)) e * t e) ≤ δ * ∑ e, t e)
    (H_neutre : s0 ≤ 1 / 200) (H_flux : δ ≤ 1 / 300)
    (N : ℕ) (hN : 16 * n ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      s (2 ^ j * (16 * n)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  have h2m : 2 * Real.log (∑ e, t e) ≤ 1 / 46 :=
    Graines.deux_moities_SANS_hvide t ht s0 δ hneutre htors H_neutre H_flux
  have hup : Pseq sB n ≤ 2 * Real.log (1 + sB n) := by
    have := (Graines.encadrement sB n hn hrepB.1 hrepB.2.1).2
    rwa [Pseq_copies] at this
  have hgraine : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46 := by
    rw [Q_eq_Pseq hrepB n hn]
    rw [hsect] at h2m
    linarith
  exact graine_une_boite_trou F hs12 hs23 hs34 hF n hn hgraine N hN s L hrep

/-- (M12) Lecture spectrale de la conclusion commune : chaque rapport excité vérifie r^m ≤ 43/46. -/
theorem trou_lecture_spectrale (s : ℕ → ℝ) (m N : ℕ) (hm : 3 ≤ m)
    (hconcl : ∃ j : ℕ, 2 ^ j * m ≤ N ∧ N < 2 ^ (j + 1) * m ∧ s (2 ^ j * m) ≤ (43 / 46 : ℝ) ^ (2 ^ j))
    (ι : Type) [Fintype ι] (r : ι → ℝ) (hr0 : ∀ i, 0 ≤ r i)
    (hspec : ∀ d : ℕ, 3 ≤ d → s d = ∑ i, r i ^ d) :
    ∀ i, r i ^ m ≤ 43 / 46 := by
  obtain ⟨j, _, _, hj3⟩ := hconcl
  have h3 : 3 ≤ 2 ^ j * m := le_trans hm (Nat.le_mul_of_pos_left m (by positivity))
  rw [hspec _ h3] at hj3
  exact AuditB.spectral_reading ι r hr0 m j hj3

/-- (M13) Spectral form: (H_neutre) and (H_flux) at one size n ⇒ on every cube N ≥ 16 n whose section has the spectral form
s(d) = Σ r_i^d (r_i ≥ 0: ratios of the excited eigenvalues of the transfer matrix to the largest one), each r_i satisfies r_i^(16 n) ≤ 43/46. -/
theorem graine_deux_moities_trou_spectral (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (sB : ℕ → ℝ) (LB : ℝ) (hrepB : RepSeq3 F (2 * n) (2 * n) (2 * n) sB LB)
    (t : (Fin 3 → Bool) → ℝ) (ht : ∀ e, 0 ≤ t e)
    (hsect : ∑ e, t e = 1 + sB n)
    (s0 δ : ℝ)
    (hneutre : t (fun _ => false) ≤ 1 + s0)
    (htors : ∀ i : Fin 3, (∑ e, t e) - (∑ e, Graines.chi (fun j => decide (j = i)) e * t e) ≤ δ * ∑ e, t e)
    (H_neutre : s0 ≤ 1 / 200) (H_flux : δ ≤ 1 / 300)
    (N : ℕ) (hN : 16 * n ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L)
    (ι : Type) [Fintype ι] (r : ι → ℝ) (hr0 : ∀ i, 0 ≤ r i)
    (hspec : ∀ d : ℕ, 3 ≤ d → s d = ∑ i, r i ^ d) :
    ∀ i, r i ^ (16 * n) ≤ 43 / 46 :=
  trou_lecture_spectrale s (16 * n) N (by omega)
    (graine_deux_moities_trou_sans_vide F hs12 hs23 hs34 hF n hn sB LB hrepB t ht hsect s0 δ hneutre htors H_neutre H_flux N hN s L hrep)
    ι r hr0 hspec

/-- (M14) Le même à partir de la graine à une boîte : a₃(n) ≤ 1/46 ⇒ sur tout cube N ≥ 16 n de forme spectrale, r_i^(16 n) ≤ 43/46. -/
theorem graine_une_boite_trou_spectral (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 F N N N s L)
    (ι : Type) [Fintype ι] (r : ι → ℝ) (hr0 : ∀ i, 0 ≤ r i)
    (hspec : ∀ d : ℕ, 3 ≤ d → s d = ∑ i, r i ^ d) :
    ∀ i, r i ^ (16 * n) ≤ 43 / 46 :=
  trou_lecture_spectrale s (16 * n) N (by omega)
    (graine_une_boite_trou F hs12 hs23 hs34 hF n hn H_une_boite N hN s L hrep) ι r hr0 hspec

end Maitre


/-!
# Additions: doubling inequality for a finite spectrum, inequalities for finite laws, elongation

  * `CarreSpectral`: doubling inequality for sums of powers of a finite spectrum. It is false for the sequence form alone, see
        `Jour17.carre_spectral_faux_classe_suite`.
  * `Jour17`: inequalities for finite probability laws (J1 to J3, J10), a region for the statement with two inputs (J5), a criterion
        with two numbers (J6, J7), a counterexample (J8), and the core inequality without the hypothesis a_i ≤ 1 (J9).
  * `Jour17b`: elongation lemma in the sequence form (J11, J12).
-/

/-!
# Doubling inequality for a finite spectrum

For a_i ∈ [0,1] (a_i = r_i^d), z₁ = 1 + Σ a_i = Z(d)/λ₀^d, z₂ = 1 + Σ a_i² = Z(2d)/λ₀^{2d}, z₄ = 1 + Σ a_i⁴ = Z(4d)/λ₀^{4d},
Y(d) = (z₁² − z₂)/z₂ and Y(2d) = (z₂² − z₄)/z₄: Y(2d) ≤ Y(d)²/(2 − Y(d)²), with equality for a single state.
-/

namespace CarreSpectral

/-- (CS1) Cœur algébrique : 2 z₂² − (z₁² − z₂)² ≤ 2 z₄. -/
theorem coeur {ι : Type} [Fintype ι] (a : ι → ℝ) (ha0 : ∀ i, 0 ≤ a i) (ha1 : ∀ i, a i ≤ 1) :
    2 * (1 + ∑ i, a i ^ 2) ^ 2 - ((1 + ∑ i, a i) ^ 2 - (1 + ∑ i, a i ^ 2)) ^ 2 ≤ 2 * (1 + ∑ i, a i ^ 4) := by
  classical
  have hA0 : 0 ≤ ∑ i, a i := Finset.sum_nonneg (fun i _ => ha0 i)
  have hAA : (∑ i, a i) ^ 2 = ∑ i, ∑ j, a i * a j := by rw [sq, Finset.sum_mul_sum]
  have hBB : (∑ i, a i ^ 2) ^ 2 = ∑ i, ∑ j, a i ^ 2 * a j ^ 2 := by rw [sq, Finset.sum_mul_sum]
  have hg : ∀ i j, 0 ≤ a i * a j - a i ^ 2 * a j ^ 2 := by
    intro i j
    have h1 : a i * a j ≤ 1 := by
      have := mul_le_mul (ha1 i) (ha1 j) (ha0 j) (by norm_num : (0 : ℝ) ≤ 1)
      linarith
    have h0 : 0 ≤ a i * a j := mul_nonneg (ha0 i) (ha0 j)
    nlinarith [mul_nonneg h0 (sub_nonneg.mpr h1)]
  have hED : (∑ i, a i ^ 2) ^ 2 - ∑ i, a i ^ 4 ≤ (∑ i, a i) ^ 2 - ∑ i, a i ^ 2 := by
    have h1 : ∀ i, a i ^ 2 - a i ^ 4 ≤ ∑ j, (a i * a j - a i ^ 2 * a j ^ 2) := by
      intro i
      have h := Finset.single_le_sum (f := fun j => a i * a j - a i ^ 2 * a j ^ 2) (fun j _ => hg i j) (Finset.mem_univ i)
      have e : a i ^ 2 - a i ^ 4 = a i * a i - a i ^ 2 * a i ^ 2 := by ring
      rw [e]; exact h
    have h2 : ∑ i, (a i ^ 2 - a i ^ 4) ≤ ∑ i, ∑ j, (a i * a j - a i ^ 2 * a j ^ 2) :=
      Finset.sum_le_sum (fun i _ => h1 i)
    have h3 : ∑ i, ∑ j, (a i * a j - a i ^ 2 * a j ^ 2) = (∑ i, a i) ^ 2 - (∑ i, a i ^ 2) ^ 2 := by
      simp only [Finset.sum_sub_distrib]
      rw [hAA, hBB]
    have h4 : ∑ i, (a i ^ 2 - a i ^ 4) = ∑ i, a i ^ 2 - ∑ i, a i ^ 4 := by rw [Finset.sum_sub_distrib]
    linarith
  have hD : ∑ i, a i ^ 2 ≤ (∑ i, a i) ^ 2 := Finset.sum_sq_le_sq_sum_of_nonneg (fun i _ => ha0 i)
  generalize (∑ i, a i) = A at *
  generalize (∑ i, a i ^ 2) = B at *
  generalize (∑ i, a i ^ 4) = C at *
  nlinarith [hED, hD, hA0, mul_nonneg hA0 (sub_nonneg.mpr hD), sq_nonneg (A ^ 2 - B)]

/-- (CS2) Forme Y : si Y(d)² < 2 alors Y(2d) ≤ Y(d)²/(2 − Y(d)²). -/
theorem carre_Y {ι : Type} [Fintype ι] (a : ι → ℝ) (ha0 : ∀ i, 0 ≤ a i) (ha1 : ∀ i, a i ≤ 1)
    (hY : (((1 + ∑ i, a i) ^ 2 - (1 + ∑ i, a i ^ 2)) / (1 + ∑ i, a i ^ 2)) ^ 2 < 2) :
    ((1 + ∑ i, a i ^ 2) ^ 2 - (1 + ∑ i, a i ^ 4)) / (1 + ∑ i, a i ^ 4)
      ≤ (((1 + ∑ i, a i) ^ 2 - (1 + ∑ i, a i ^ 2)) / (1 + ∑ i, a i ^ 2)) ^ 2
        / (2 - (((1 + ∑ i, a i) ^ 2 - (1 + ∑ i, a i ^ 2)) / (1 + ∑ i, a i ^ 2)) ^ 2) := by
  have hcore := coeur a ha0 ha1
  have hB : 0 ≤ ∑ i, a i ^ 2 := Finset.sum_nonneg (fun i _ => by positivity)
  have hC : 0 ≤ ∑ i, a i ^ 4 := Finset.sum_nonneg (fun i _ => by positivity)
  generalize (∑ i, a i) = A at *
  generalize (∑ i, a i ^ 2) = B at *
  generalize (∑ i, a i ^ 4) = C at *
  have hB1 : 0 < 1 + B := by linarith
  have hC1 : 0 < 1 + C := by linarith
  set Y := ((1 + A) ^ 2 - (1 + B)) / (1 + B) with hYdef
  have hYz : Y * (1 + B) = (1 + A) ^ 2 - (1 + B) := by rw [hYdef]; field_simp
  have hpos : 0 < 2 - Y ^ 2 := by linarith
  have hW : (1 + B) ^ 2 * Y ^ 2 = ((1 + A) ^ 2 - (1 + B)) ^ 2 := by rw [← hYz]; ring
  rw [div_le_iff₀ hC1, div_mul_eq_mul_div, le_div_iff₀ hpos]
  nlinarith [hcore, hW]

/-- (CS3) Égalité pour un seul état. -/
theorem un_etat (u : ℝ) : 2 * (1 + u ^ 2) ^ 2 - ((1 + u) ^ 2 - (1 + u ^ 2)) ^ 2 = 2 * (1 + u ^ 4) := by
  ring

/-- (CS4) No statement here: the hypothesis `ha1` of (CS1) is not needed, see `Jour17.coeur_sans_ha1`. -/
theorem cs4_retire : True := trivial

/-- Défaut d'une suite (copie de `Graines.Pseq`). -/
noncomputable def Pseq (s : ℕ → ℝ) (d : ℕ) : ℝ :=
  2 * Real.log (1 + s d) - Real.log (1 + s (2 * d))

/-- (CS5) Forme défaut du carré fin spectral : si s(d) = Σ a_i, s(2d) = Σ a_i², s(4d) = Σ a_i⁴ avec a_i ∈ [0,1] (a_i = r_i^d),
et Y := e^{P(d)} − 1 vérifie Y² < 2, alors P(2d) ≤ log(2/(2 − Y²)) = −log(1 − Y²/2). -/
theorem carre_spectral_P (s : ℕ → ℝ) (d : ℕ) {ι : Type} [Fintype ι] (a : ι → ℝ) (ha0 : ∀ i, 0 ≤ a i) (ha1 : ∀ i, a i ≤ 1)
    (h1 : s d = ∑ i, a i) (h2 : s (2 * d) = ∑ i, a i ^ 2) (h4 : s (2 * (2 * d)) = ∑ i, a i ^ 4)
    (hY : (Real.exp (Pseq s d) - 1) ^ 2 < 2) :
    Pseq s (2 * d) ≤ Real.log (2 / (2 - (Real.exp (Pseq s d) - 1) ^ 2)) := by
  have hcore := coeur a ha0 ha1
  have hA : 0 ≤ ∑ i, a i := Finset.sum_nonneg (fun i _ => ha0 i)
  have hB : 0 ≤ ∑ i, a i ^ 2 := Finset.sum_nonneg (fun i _ => by positivity)
  have hC : 0 ≤ ∑ i, a i ^ 4 := Finset.sum_nonneg (fun i _ => by positivity)
  unfold Pseq at hY ⊢
  rw [h1, h2] at hY
  rw [h1, h2, h4]
  generalize (∑ i, a i) = A at *
  generalize (∑ i, a i ^ 2) = B at *
  generalize (∑ i, a i ^ 4) = C at *
  have hA1 : 0 < 1 + A := by linarith
  have hB1 : 0 < 1 + B := by linarith
  have hC1 : 0 < 1 + C := by linarith
  have hexp : Real.exp (2 * Real.log (1 + A) - Real.log (1 + B)) = (1 + A) ^ 2 / (1 + B) := by
    rw [Real.exp_sub, Real.exp_log hB1]
    congr 1
    have e : 2 * Real.log (1 + A) = Real.log ((1 + A) ^ 2) := by rw [Real.log_pow]; push_cast; ring
    rw [e]
    exact Real.exp_log (by positivity)
  rw [hexp] at hY ⊢
  set Y := (1 + A) ^ 2 / (1 + B) - 1 with hYdef
  have hYz : Y * (1 + B) = (1 + A) ^ 2 - (1 + B) := by rw [hYdef]; field_simp
  have hpos : 0 < 2 - Y ^ 2 := by linarith
  have hW : (1 + B) ^ 2 * Y ^ 2 = ((1 + A) ^ 2 - (1 + B)) ^ 2 := by rw [← hYz]; ring
  have key : (1 + B) ^ 2 / (1 + C) ≤ 2 / (2 - Y ^ 2) := by
    rw [div_le_iff₀ hC1, div_mul_eq_mul_div, le_div_iff₀ hpos]
    nlinarith [hcore, hW]
  have e : 2 * Real.log (1 + B) - Real.log (1 + C) = Real.log ((1 + B) ^ 2 / (1 + C)) := by
    rw [Real.log_div (by positivity) (by positivity), Real.log_pow]; push_cast; ring
  rw [e]
  exact Real.log_le_log (by positivity) key

end CarreSpectral



/-!
# Inequalities for finite laws, region for two inputs, criterion with two numbers

J1 to J3 and J10: inequalities for finite probability laws. J5: region for the statement with two inputs. J6 and J7: criterion with two
numbers. J8: the doubling inequality of `CarreSpectral` is false for the sequence form alone. J9: `coeur` without the hypothesis a_i ≤ 1.
-/

namespace Jour17
open Real

/-- Copy of `Graines.chi`: the character (−1)^{k·e} on (ℤ₂)³. -/
def chi (k e : Fin 3 → Bool) : ℝ :=
  if (((k 0 && e 0) ^^ (k 1 && e 1)) ^^ (k 2 && e 2)) then -1 else 1

/-- (J1) 6·e₃(p) ≥ 0 sous la forme 3 Σp² ≤ 2 Σp³ + 1, pour une loi de probabilité finie. -/
theorem cubique {ι : Type} [Fintype ι] (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) (hsum : ∑ i, p i = 1) :
    3 * ∑ i, p i ^ 2 ≤ 2 * ∑ i, p i ^ 3 + 1 := by
  classical
  have hle : ∀ i j, i ≠ j → p i + p j ≤ 1 := by
    intro i j hij
    have h := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ ({i, j} : Finset ι)) (fun k _ _ => hp k)
    rw [Finset.sum_pair hij] at h
    linarith
  have hoff : 0 ≤ ∑ i, ∑ j, (if i = j then 0 else p i * p j * (1 - p i - p j)) := by
    apply Finset.sum_nonneg; intro i _; apply Finset.sum_nonneg; intro j _
    split_ifs with h
    · exact le_refl _
    · exact mul_nonneg (mul_nonneg (hp i) (hp j)) (by linarith [hle i j h])
  have hfull : ∑ i, ∑ j, p i * p j * (1 - p i - p j) = 1 - 2 * ∑ i, p i ^ 2 := by
    have h1 : ∀ i, ∑ j, p i * p j * (1 - p i - p j) = p i * (1 - p i) - p i * ∑ j, p j ^ 2 := by
      intro i
      have h2 : ∀ j, p i * p j * (1 - p i - p j) = (p i * (1 - p i)) * p j - p i * p j ^ 2 := by intro j; ring
      simp_rw [h2]
      simp only [Finset.sum_sub_distrib, ← Finset.mul_sum, hsum]
      try ring
    simp_rw [h1]
    rw [Finset.sum_sub_distrib, ← Finset.sum_mul]
    have h3 : ∑ i, p i * (1 - p i) = 1 - ∑ i, p i ^ 2 := by
      have h4 : ∀ i, p i * (1 - p i) = p i - p i ^ 2 := by intro i; ring
      simp_rw [h4]; rw [Finset.sum_sub_distrib, hsum]
    rw [h3, hsum]; ring
  have hdiag : ∑ i, ∑ j, (if i = j then 0 else p i * p j * (1 - p i - p j))
      = ∑ i, ∑ j, p i * p j * (1 - p i - p j) - ∑ i, p i * p i * (1 - p i - p i) := by
    rw [← Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl; intro i _
    have h5 : ∀ j, (if i = j then 0 else p i * p j * (1 - p i - p j))
        = p i * p j * (1 - p i - p j) - (if i = j then p i * p j * (1 - p i - p j) else 0) := by
      intro j; split_ifs <;> ring
    simp_rw [h5]
    rw [Finset.sum_sub_distrib, Finset.sum_ite_eq, if_pos (Finset.mem_univ i)]
  have hd2 : ∑ i, p i * p i * (1 - p i - p i) = ∑ i, p i ^ 2 - 2 * ∑ i, p i ^ 3 := by
    have h6 : ∀ i, p i * p i * (1 - p i - p i) = p i ^ 2 - 2 * p i ^ 3 := by intro i; ring
    simp_rw [h6]; rw [Finset.sum_sub_distrib, ← Finset.mul_sum]
  rw [hdiag, hfull, hd2] at hoff
  linarith

/-- (J2) Variance de X = p_I sous p : Σp³ − c² ≥ (1 − c)(2c − 1)/2, c = Σp². -/
theorem variance_minoree {ι : Type} [Fintype ι] (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) (hsum : ∑ i, p i = 1) :
    (1 - ∑ i, p i ^ 2) * (2 * ∑ i, p i ^ 2 - 1) / 2 ≤ ∑ i, p i ^ 3 - (∑ i, p i ^ 2) ^ 2 := by
  have h := cubique p hp hsum
  have e : (1 - ∑ i, p i ^ 2) * (2 * ∑ i, p i ^ 2 - 1) / 2 = (3 * ∑ i, p i ^ 2 - 1) / 2 - (∑ i, p i ^ 2) ^ 2 := by ring
  rw [e]; linarith

/-- (J3) Pas (a) de (E-loc), pour une paire de poids a ≥ b > 0 avec a + b ≤ 1. -/
theorem paire (a b : ℝ) (hb : 0 < b) (hab : b ≤ a) (hs : a + b ≤ 1) :
    (a - b) * Real.log ((1 + (a - b)) / (1 - (a - b))) ≤ (a - b) * Real.log (a / b) := by
  have hd : 0 ≤ a - b := by linarith
  have h1 : 0 < 1 - (a - b) := by linarith
  have h2 : 0 < 1 + (a - b) := by linarith
  apply mul_le_mul_of_nonneg_left _ hd
  apply Real.log_le_log (div_pos h2 h1)
  rw [div_le_div_iff₀ h1 hb]
  nlinarith [mul_nonneg hd (by linarith : (0:ℝ) ≤ 1 - a - b)]

/-- Copy of `Graines.aux_parite`. -/
theorem aux_parite (t : (Fin 3 → Bool) → ℝ) (ht : ∀ e, 0 ≤ t e) :
    let Z : (Fin 3 → Bool) → ℝ := fun k => ∑ e, chi k e * t e
    let z0 : Fin 3 → Bool := fun _ => false
    let ei : Fin 3 → (Fin 3 → Bool) := fun i j => decide (j = i)
    (∑ e ∈ Finset.univ.filter (fun e => e ≠ z0), t e) ≤ (1 / 2) * ∑ i : Fin 3, (Z z0 - Z (ei i)) := by
  intro Z z0 ei
  have hZ : ∀ k, Z k = ∑ e, chi k e * t e := fun _ => rfl
  have hz0 : z0 = fun _ => false := rfl
  have hei : ∀ i, ei i = fun j => decide (j = i) := fun _ => rfl
  have hpoint : ∀ e : Fin 3 → Bool,
      (if e ≠ z0 then t e else 0) ≤ (1 / 2 : ℝ) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by
    intro e
    have hte := ht e
    fin_cases e <;>
      simp (config := {decide := true}) [chi, hz0, hei, Fin.sum_univ_three] at hte ⊢ <;>
      linarith
  have hsum : (1 / 2 : ℝ) * ∑ i : Fin 3, (Z z0 - Z (ei i))
      = ∑ e, (1 / 2 : ℝ) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by
    have hZe : ∀ i : Fin 3, Z z0 - Z (ei i) = ∑ e, (chi z0 e - chi (ei i) e) * t e := by
      intro i
      rw [hZ, hZ, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl (fun e _ => by ring)
    calc (1 / 2 : ℝ) * ∑ i : Fin 3, (Z z0 - Z (ei i))
        = (1 / 2) * ∑ i : Fin 3, ∑ e, (chi z0 e - chi (ei i) e) * t e := by simp only [hZe]
      _ = (1 / 2) * ∑ e, ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by rw [Finset.sum_comm]
      _ = ∑ e, (1 / 2) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e := by rw [Finset.mul_sum]
  calc ∑ e ∈ Finset.univ.filter (fun e => e ≠ z0), t e
      = ∑ e, (if e ≠ z0 then t e else 0) := by rw [Finset.sum_filter]
    _ ≤ ∑ e, (1 / 2 : ℝ) * ∑ i : Fin 3, (chi z0 e - chi (ei i) e) * t e :=
        Finset.sum_le_sum (fun e _ => hpoint e)
    _ = (1 / 2) * ∑ i : Fin 3, (Z z0 - Z (ei i)) := hsum.symm



/-- (J5) Région des deux moitiés (constantes rationnelles) : (1 + s0) ≤ (93/92)(1 − 3δ/2) suffit ; (s0, δ) = (1/200, 1/300) et (1/200, 3/775) en sont des points. -/
theorem deux_moities_region (t : (Fin 3 → Bool) → ℝ) (ht : ∀ e, 0 ≤ t e) (s0 δ : ℝ)
    (hneutre : t (fun _ => false) ≤ 1 + s0)
    (htors : ∀ i : Fin 3, (∑ e, t e) - (∑ e, chi (fun j => decide (j = i)) e * t e) ≤ δ * ∑ e, t e)
    (hδ : δ < 2 / 3) (hreg : 1 + s0 ≤ (93 / 92) * (1 - (3 / 2) * δ)) :
    2 * Real.log (∑ e, t e) ≤ 1 / 46 := by
  have hpar := aux_parite t ht
  simp only at hpar
  have hchi0 : ∀ e : Fin 3 → Bool, chi (fun _ => false) e = 1 := by
    intro e; simp [chi]
  have hZ0 : (∑ e, chi (fun _ => false) e * t e) = ∑ e, t e := by
    apply Finset.sum_congr rfl; intro e _; rw [hchi0 e]; ring
  rw [hZ0] at hpar
  have hflux : (∑ e ∈ Finset.univ.filter (fun e : Fin 3 → Bool => e ≠ (fun _ => false)), t e)
      = (∑ e, t e) - t (fun _ => false) := by
    rw [Finset.filter_ne', Finset.sum_erase_eq_sub (Finset.mem_univ _)]
  rw [hflux] at hpar
  have hsum3 : ∑ i : Fin 3, ((∑ e, t e) - ∑ e, chi (fun j => decide (j = i)) e * t e) ≤ 3 * (δ * ∑ e, t e) := by
    rw [Fin.sum_univ_three]
    linarith [htors 0, htors 1, htors 2]
  have hTnn : (0:ℝ) ≤ ∑ e, t e := Finset.sum_nonneg (fun e _ => ht e)
  have hpos : (0:ℝ) < 1 - (3 / 2) * δ := by linarith
  have hT1 : (∑ e, t e) * (1 - (3 / 2) * δ) ≤ (93 / 92) * (1 - (3 / 2) * δ) := by nlinarith
  have hT : (∑ e, t e) ≤ 93 / 92 := le_of_mul_le_mul_right hT1 hpos
  by_cases hT0 : (∑ e, t e) = 0
  · rw [hT0]; simp
  · have hTpos : (0:ℝ) < ∑ e, t e := lt_of_le_of_ne hTnn (Ne.symm hT0)
    have hlog : Real.log (∑ e, t e) ≤ (∑ e, t e) - 1 :=
      Real.log_le_sub_one_of_pos hTpos
    linarith

/-- (J5 bis) Le point (1/200, 3/775) est dans la région, le point (1/200, 1/258) n'y est pas. -/
theorem region_points :
    (1 + (1 / 200 : ℝ) ≤ (93 / 92) * (1 - (3 / 2) * (3 / 775))) ∧ ¬ (1 + (1 / 200 : ℝ) ≤ (93 / 92) * (1 - (3 / 2) * (1 / 258))) := by
  constructor <;> norm_num

/-- (J6) (K1) Si chaque rapport excité est ≤ ρ, la trace excitée perd au moins ρ^e en e pas de temps. -/
theorem trace_trou {ι : Type} [Fintype ι] (r : ι → ℝ) (hr0 : ∀ i, 0 ≤ r i) (ρ : ℝ) (hρ : ∀ i, r i ≤ ρ) (d e : ℕ) :
    ∑ i, r i ^ (d + e) ≤ ρ ^ e * ∑ i, r i ^ d := by
  rw [Finset.mul_sum]
  apply Finset.sum_le_sum
  intro i _
  have h1 : r i ^ e ≤ ρ ^ e := pow_le_pow_left₀ (hr0 i) (hρ i) e
  have h2 : 0 ≤ r i ^ d := pow_nonneg (hr0 i) d
  calc r i ^ (d + e) = r i ^ d * r i ^ e := pow_add _ _ _
    _ ≤ r i ^ d * ρ ^ e := mul_le_mul_of_nonneg_left h1 h2
    _ = ρ ^ e * r i ^ d := mul_comm _ _

/-- (J7) (K2), forme rationnelle : comptage S à la date d et trou ρ sur UNE section ; si ρ^e · S ≤ 1/92, le défaut de doublement à la date d + e est ≤ 1/46. -/
theorem deux_nombres {ι : Type} [Fintype ι] (r : ι → ℝ) (hr0 : ∀ i, 0 ≤ r i) (ρ S : ℝ) (hρ0 : 0 ≤ ρ) (hρ : ∀ i, r i ≤ ρ)
    (d e : ℕ) (hS : ∑ i, r i ^ d ≤ S) (hcrit : ρ ^ e * S ≤ 1 / 92) :
    2 * Real.log (1 + ∑ i, r i ^ (d + e)) - Real.log (1 + ∑ i, r i ^ (2 * (d + e))) ≤ 1 / 46 := by
  have hx : ∑ i, r i ^ (d + e) ≤ 1 / 92 := by
    have h1 := trace_trou r hr0 ρ hρ d e
    have h2 : ρ ^ e * ∑ i, r i ^ d ≤ ρ ^ e * S := mul_le_mul_of_nonneg_left hS (pow_nonneg hρ0 e)
    linarith
  have hx0 : 0 ≤ ∑ i, r i ^ (d + e) := Finset.sum_nonneg (fun i _ => pow_nonneg (hr0 i) _)
  have hy0 : 0 ≤ ∑ i, r i ^ (2 * (d + e)) := Finset.sum_nonneg (fun i _ => pow_nonneg (hr0 i) _)
  have hl1 : Real.log (1 + ∑ i, r i ^ (d + e)) ≤ ∑ i, r i ^ (d + e) := by
    have := Real.log_le_sub_one_of_pos (by linarith : (0:ℝ) < 1 + ∑ i, r i ^ (d + e))
    linarith
  have hl2 : 0 ≤ Real.log (1 + ∑ i, r i ^ (2 * (d + e))) := Real.log_nonneg (by linarith)
  linarith

/-- (J8) Le carré fin spectral Y(2d) ≤ Y(d)²/(2 − Y(d)²) est FAUX dans la classe suite (m0)–(m2) : s = (1/2, 1/4, 0). -/
theorem carre_spectral_faux_classe_suite :
    ∃ s1 s2 s4 : ℝ, 0 ≤ s4 ∧ s4 ≤ s2 ∧ s2 ≤ s1 ∧ s2 ≤ s1 ^ 2 ∧ s4 ≤ s2 ^ 2 ∧
      ((1 + s1) ^ 2 / (1 + s2) - 1) ^ 2 < 2 ∧
      ((1 + s1) ^ 2 / (1 + s2) - 1) ^ 2 / (2 - ((1 + s1) ^ 2 / (1 + s2) - 1) ^ 2) < (1 + s2) ^ 2 / (1 + s4) - 1 := by
  refine ⟨1/2, 1/4, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num⟩

/-- (J9) Core of the doubling inequality for a finite spectrum, without the hypothesis a_i ≤ 1. -/
theorem coeur_sans_ha1 {ι : Type} [Fintype ι] (a : ι → ℝ) (ha0 : ∀ i, 0 ≤ a i) :
    2 * (1 + ∑ i, a i ^ 2) ^ 2 - ((1 + ∑ i, a i) ^ 2 - (1 + ∑ i, a i ^ 2)) ^ 2 ≤ 2 * (1 + ∑ i, a i ^ 4) := by
  classical
  have key : ∀ s : Finset ι, 0 ≤ ∑ i ∈ s, a i ∧ 0 ≤ (∑ i ∈ s, a i) ^ 2 - ∑ i ∈ s, a i ^ 2 ∧
      2 * ((∑ i ∈ s, a i ^ 2) ^ 2 - ∑ i ∈ s, a i ^ 4) ≤ ((∑ i ∈ s, a i) ^ 2 - ∑ i ∈ s, a i ^ 2) ^ 2 := by
    intro s
    induction s using Finset.induction_on with
    | empty => simp
    | insert k s hk ih =>
      obtain ⟨hA, hD, hf⟩ := ih
      rw [Finset.sum_insert hk, Finset.sum_insert hk, Finset.sum_insert hk]
      have hu := ha0 k
      refine ⟨by linarith, ?_, ?_⟩
      · nlinarith [mul_nonneg hu hA]
      · nlinarith [mul_nonneg hu hA, mul_nonneg (mul_nonneg hu hA) hD, mul_nonneg (mul_nonneg hu hu) hD, sq_nonneg (a k)]
  obtain ⟨hA, hD, hf⟩ := key Finset.univ
  nlinarith [hA, hD, hf, mul_nonneg hA hD]

/-- série de x·(log(1+x) − log(1−x)) en puissances de x². -/
lemma serie_T {x : ℝ} (hx0 : 0 ≤ x) (hx1 : x < 1) :
    HasSum (fun k : ℕ => 2 * (1 / (2 * (k:ℝ) + 1)) * (x ^ 2) ^ (k + 1)) (x * (Real.log (1 + x) - Real.log (1 - x))) := by
  have h := (Real.hasSum_log_sub_log_of_abs_lt_one (x := x) (by rw [abs_lt]; constructor <;> linarith)).mul_left x
  exact (congrArg (fun f : ℕ → ℝ => HasSum f (x * (Real.log (1 + x) - Real.log (1 - x)))) (funext fun k => by ring)).mpr h

lemma paire_abs (a b : ℝ) (ha : 0 < a) (hb : 0 < b) (hs : a + b ≤ 1) :
    |a - b| * (Real.log (1 + |a - b|) - Real.log (1 - |a - b|)) ≤ (a - b) * Real.log (a / b) := by
  rcases le_total b a with h | h
  · have := paire a b hb h hs
    rw [abs_of_nonneg (by linarith)]
    have h1 : 0 < 1 - (a - b) := by linarith
    have h2 : 0 < 1 + (a - b) := by linarith
    rw [Real.log_div h2.ne' h1.ne'] at this
    exact this
  · have := paire b a ha h (by linarith)
    rw [abs_of_nonpos (by linarith)]
    have h1 : 0 < 1 - (b - a) := by linarith
    have h2 : 0 < 1 + (b - a) := by linarith
    rw [Real.log_div h2.ne' h1.ne'] at this
    have e : (a - b) * Real.log (a / b) = (b - a) * Real.log (b / a) := by
      rw [Real.log_div ha.ne' hb.ne', Real.log_div hb.ne' ha.ne']; ring
    rw [e]
    have e2 : -(a - b) = b - a := by ring
    rw [e2]; exact this

/-- moyenne des puissances sur les paires ordonnées i ≠ j. -/
lemma puissances_paires {ι : Type} [Fintype ι] [DecidableEq ι] (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) (hsum : ∑ i, p i = 1)
    (hc1 : ∑ i, p i ^ 2 < 1) (hvar : (1 - ∑ i, p i ^ 2) * (2 * ∑ i, p i ^ 2 - 1) / 2 ≤ ∑ i, p i ^ 3 - (∑ i, p i ^ 2) ^ 2)
    (hc : 1 / 2 ≤ ∑ i, p i ^ 2) (n : ℕ) :
    (1 - ∑ i, p i ^ 2) * (2 * ∑ i, p i ^ 2 - 1) ^ n
      ≤ ∑ i, ∑ j, (if i = j then 0 else p i * p j) * ((p i - p j) ^ 2) ^ n := by
  set c := ∑ i, p i ^ 2 with hcdef
  have hW : 0 < 1 - c := by linarith
  -- poids
  have hsumw : ∑ i, ∑ j, (if i = j then 0 else p i * p j) = 1 - c := by
    have h1 : ∀ i, ∑ j, (if i = j then 0 else p i * p j) = p i * 1 - p i * p i := by
      intro i
      have h2 : ∀ j, (if i = j then 0 else p i * p j) = p i * p j - (if i = j then p i * p j else 0) := by
        intro j; split_ifs <;> ring
      simp_rw [h2]
      rw [Finset.sum_sub_distrib, Finset.sum_ite_eq, if_pos (Finset.mem_univ i), ← Finset.mul_sum, hsum]
    simp_rw [h1]
    rw [Finset.sum_sub_distrib, ← Finset.sum_mul, hsum, hcdef]
    congr 1
    · ring
    · exact Finset.sum_congr rfl (fun i _ => by ring)
  have hmean : (1 - c) * (2 * c - 1) ≤ ∑ i, ∑ j, (if i = j then 0 else p i * p j) * (p i - p j) ^ 2 := by
    have h1 : ∑ i, ∑ j, (if i = j then 0 else p i * p j) * (p i - p j) ^ 2 = ∑ i, ∑ j, p i * p j * (p i - p j) ^ 2 := by
      apply Finset.sum_congr rfl; intro i _; apply Finset.sum_congr rfl; intro j _
      split_ifs with h
      · subst h; ring
      · rfl
    have h2 : ∑ i, ∑ j, p i * p j * (p i - p j) ^ 2 = 2 * (∑ i, p i ^ 3 - c ^ 2) := by
      have h3 : ∀ i, ∑ j, p i * p j * (p i - p j) ^ 2 = p i ^ 3 * 1 - 2 * p i ^ 2 * c + p i * ∑ j, p j ^ 3 := by
        intro i
        have h4 : ∀ j, p i * p j * (p i - p j) ^ 2 = p i ^ 3 * p j - 2 * p i ^ 2 * p j ^ 2 + p i * p j ^ 3 := by intro j; ring
        simp_rw [h4]
        simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, hsum, hcdef]
      simp_rw [h3]
      rw [Finset.sum_add_distrib, Finset.sum_sub_distrib]
      have e0 : ∑ i, p i ^ 3 * 1 = ∑ i, p i ^ 3 := by simp
      have e1 : ∑ x, p x * ∑ j, p j ^ 3 = ∑ j, p j ^ 3 := by rw [← Finset.sum_mul, hsum, one_mul]
      have e2 : ∑ i, 2 * p i ^ 2 * c = 2 * c * c := by rw [← Finset.sum_mul, ← Finset.mul_sum]
      rw [e0, e1, e2]; ring
    rw [h1, h2]; linarith
  have hJ := Real.pow_arith_mean_le_arith_mean_pow (Finset.univ : Finset (ι × ι))
      (fun x => (if x.1 = x.2 then 0 else p x.1 * p x.2) / (1 - c)) (fun x => (p x.1 - p x.2) ^ 2)
      (fun x _ => by
        apply div_nonneg _ hW.le
        split_ifs
        · exact le_refl _
        · exact mul_nonneg (hp _) (hp _))
      (by
        rw [← Finset.sum_div, Fintype.sum_prod_type, hsumw]; exact div_self hW.ne')
      (fun x _ => sq_nonneg _) n
  rw [Fintype.sum_prod_type, Fintype.sum_prod_type] at hJ
  simp only at hJ
  have hm : 2 * c - 1 ≤ ∑ i, ∑ j, (if i = j then 0 else p i * p j) / (1 - c) * (p i - p j) ^ 2 := by
    have e : ∑ i, ∑ j, (if i = j then 0 else p i * p j) / (1 - c) * (p i - p j) ^ 2
        = (∑ i, ∑ j, (if i = j then 0 else p i * p j) * (p i - p j) ^ 2) / (1 - c) := by
      rw [Finset.sum_div]; apply Finset.sum_congr rfl; intro i _
      rw [Finset.sum_div]; apply Finset.sum_congr rfl; intro j _; ring
    rw [e, le_div_iff₀ hW]; linarith
  have h0 : 0 ≤ 2 * c - 1 := by linarith
  have hpow : (2 * c - 1) ^ n ≤ (∑ i, ∑ j, (if i = j then 0 else p i * p j) / (1 - c) * (p i - p j) ^ 2) ^ n :=
    pow_le_pow_left₀ h0 hm n
  have hfin : ∑ i, ∑ j, (if i = j then 0 else p i * p j) / (1 - c) * ((p i - p j) ^ 2) ^ n
      = (∑ i, ∑ j, (if i = j then 0 else p i * p j) * ((p i - p j) ^ 2) ^ n) / (1 - c) := by
    rw [Finset.sum_div]; apply Finset.sum_congr rfl; intro i _
    rw [Finset.sum_div]; apply Finset.sum_congr rfl; intro j _; ring
  have hfinal := le_trans hpow hJ
  rw [hfin, le_div_iff₀ hW] at hfinal
  linarith

/-- (E-loc) avec la minoration de variance (J2) en hypothèse. -/
theorem E_loc_aux {ι : Type} [Fintype ι] (p : ι → ℝ) (hp : ∀ i, 0 < p i) (hsum : ∑ i, p i = 1)
    (hc : 1 / 2 ≤ ∑ i, p i ^ 2) (hc1 : ∑ i, p i ^ 2 < 1)
    (hvar : (1 - ∑ i, p i ^ 2) * (2 * ∑ i, p i ^ 2 - 1) / 2 ≤ ∑ i, p i ^ 3 - (∑ i, p i ^ 2) ^ 2) :
    (1 - ∑ i, p i ^ 2) * Real.sqrt (2 * ∑ i, p i ^ 2 - 1)
        * Real.log ((1 + Real.sqrt (2 * ∑ i, p i ^ 2 - 1)) / (1 - Real.sqrt (2 * ∑ i, p i ^ 2 - 1)))
      ≤ ∑ i, ∑ j, p i * p j * (p i - p j) * Real.log (p i / p j) := by
  classical
  have hp0 : ∀ i, 0 ≤ p i := fun i => (hp i).le
  have hpp := puissances_paires p hp0 hsum hc1 hvar hc
  set c := ∑ i, p i ^ 2 with hcdef
  set v := Real.sqrt (2 * c - 1) with hv
  have hv0 : 0 ≤ v := Real.sqrt_nonneg _
  have hv2 : v ^ 2 = 2 * c - 1 := Real.sq_sqrt (by linarith)
  have hv1 : v < 1 := by
    have h : v ^ 2 < 1 := by rw [hv2]; linarith
    nlinarith [hv0]
  have hple : ∀ i j, i ≠ j → p i + p j ≤ 1 := by
    intro i j hij
    have h := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ ({i, j} : Finset ι)) (fun k _ _ => hp0 k)
    rw [Finset.sum_pair hij] at h
    linarith
  have hd : ∀ i j, |p i - p j| < 1 := by
    intro i j
    by_cases hij : i = j
    · subst hij; simp
    · have h := hple i j hij
      rw [abs_lt]; constructor <;> linarith [hp i, hp j]
  have hserie_v := (serie_T hv0 hv1).mul_left (1 - c)
  have hserie_pairs : HasSum (fun k : ℕ => ∑ i, ∑ j, (if i = j then 0 else p i * p j) * (2 * (1 / (2 * (k:ℝ) + 1)) * ((|p i - p j|) ^ 2) ^ (k + 1)))
      (∑ i, ∑ j, (if i = j then 0 else p i * p j) * (|p i - p j| * (Real.log (1 + |p i - p j|) - Real.log (1 - |p i - p j|)))) := by
    apply hasSum_sum; intro i _
    apply hasSum_sum; intro j _
    exact (serie_T (abs_nonneg _) (hd i j)).mul_left _
  have hterm : ∀ k : ℕ, (1 - c) * (2 * (1 / (2 * (k:ℝ) + 1)) * (v ^ 2) ^ (k + 1))
      ≤ ∑ i, ∑ j, (if i = j then 0 else p i * p j) * (2 * (1 / (2 * (k:ℝ) + 1)) * ((|p i - p j|) ^ 2) ^ (k + 1)) := by
    intro k
    have h1 := hpp (k + 1)
    have hcoef : (0:ℝ) ≤ 2 * (1 / (2 * (k:ℝ) + 1)) := by positivity
    have e : ∑ i, ∑ j, (if i = j then 0 else p i * p j) * (2 * (1 / (2 * (k:ℝ) + 1)) * ((|p i - p j|) ^ 2) ^ (k + 1))
        = (2 * (1 / (2 * (k:ℝ) + 1))) * ∑ i, ∑ j, (if i = j then 0 else p i * p j) * ((p i - p j) ^ 2) ^ (k + 1) := by
      rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intro i _
      rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intro j _
      rw [sq_abs]; ring
    rw [e, hv2]
    have h2 := mul_le_mul_of_nonneg_left h1 hcoef
    linarith
  have hle := hasSum_le hterm hserie_v hserie_pairs
  have hA : ∑ i, ∑ j, (if i = j then 0 else p i * p j) * (|p i - p j| * (Real.log (1 + |p i - p j|) - Real.log (1 - |p i - p j|)))
      ≤ ∑ i, ∑ j, p i * p j * (p i - p j) * Real.log (p i / p j) := by
    apply Finset.sum_le_sum; intro i _; apply Finset.sum_le_sum; intro j _
    split_ifs with hij
    · subst hij; simp
    · have h := paire_abs (p i) (p j) (hp i) (hp j) (hple i j hij)
      have hw : 0 ≤ p i * p j := mul_nonneg (hp0 i) (hp0 j)
      have h2 := mul_le_mul_of_nonneg_left h hw
      linarith
  have hlog : Real.log ((1 + v) / (1 - v)) = Real.log (1 + v) - Real.log (1 - v) :=
    Real.log_div (by linarith) (by linarith)
  rw [hlog]
  have e3 : (1 - c) * v * (Real.log (1 + v) - Real.log (1 - v)) = (1 - c) * (v * (Real.log (1 + v) - Real.log (1 - v))) := by ring
  rw [e3]
  exact le_trans hle hA

/-- (J10) (E-loc): for a strictly positive finite law of purity c = Σp² ∈ [1/2, 1), with v = √(2c − 1):
(1 − c)·v·log((1+v)/(1−v)) ≤ Σ_i Σ_j p_i p_j (p_i − p_j) log(p_i/p_j). -/
theorem E_loc {ι : Type} [Fintype ι] (p : ι → ℝ) (hp : ∀ i, 0 < p i) (hsum : ∑ i, p i = 1)
    (hc : 1 / 2 ≤ ∑ i, p i ^ 2) (hc1 : ∑ i, p i ^ 2 < 1) :
    (1 - ∑ i, p i ^ 2) * Real.sqrt (2 * ∑ i, p i ^ 2 - 1)
        * Real.log ((1 + Real.sqrt (2 * ∑ i, p i ^ 2 - 1)) / (1 - Real.sqrt (2 * ∑ i, p i ^ 2 - 1)))
      ≤ ∑ i, ∑ j, p i * p j * (p i - p j) * Real.log (p i / p j) := by
  exact E_loc_aux p hp hsum hc hc1 (variance_minoree p (fun i => (hp i).le) hsum)

end Jour17




/-!
# Elongation lemma in the sequence form

(J11) and (J12) are contained in Lemma 2.5 ("elongation") of D. Bhattacharjee, U. Bhattacharya, J. M. Lockwood, T. Romanov, I. J. Sessford and
S. Singha Roy, "The Yang–Mills mass gap reduces to one cube at weak coupling" (2026, see `RELATED.md`). (J12) is its last bound.
The proof below uses an identity between three boxes and the decrease in time.
-/
namespace Jour17b

/-- Sequence form on the section `a×b×c`, as in the parts above. -/
def RepSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c : ℕ) (s : ℕ → ℝ) (L : ℝ) : Prop :=
  (∀ d : ℕ, 3 ≤ d → 0 ≤ s d) ∧ (∀ d d' : ℕ, 3 ≤ d → d ≤ d' → s d' ≤ s d) ∧
    (∀ d : ℕ, 3 ≤ d → s (2 * d) ≤ s d ^ 2) ∧
    ∀ d : ℕ, 3 ≤ d → F a b c d = (d : ℝ) * L + Real.log (1 + s d)

/-- (J11) Élongation, forme fine : (m₀ − T)·h_{(m,b,c)}(T) ≤ m·h_{(m₀,b,c)}(T) − (m − m₀)·h_{(T,b,c)}(m₀) pour m ≥ m₀ > T ≥ 3. -/
theorem elongation_fine (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d) (hs23 : ∀ a b c d, F a b c d = F a c b d) (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (b c T m0 m : ℕ) (hT : 3 ≤ T) (hTm0 : T < m0) (hm : m0 ≤ m)
    (sT s0 sm : ℕ → ℝ) (LT L0 Lm : ℝ)
    (hrepT : RepSeq3 F T b c sT LT) (hrep0 : RepSeq3 F m0 b c s0 L0) (hrepm : RepSeq3 F m b c sm Lm) :
    ((m0 : ℝ) - T) * Real.log (1 + sm T) ≤ (m : ℝ) * Real.log (1 + s0 T) - ((m : ℝ) - m0) * Real.log (1 + sT m0) := by
  have swap : ∀ a d, F a b c d = F d b c a := by
    intro a d
    rw [hs34 a b c d, hs23 a b d c, hs12 a d b c, hs23 d a b c, hs34 d b a c]
  obtain ⟨hT0, hT1, _, hTF⟩ := hrepT
  obtain ⟨h00, h01, _, h0F⟩ := hrep0
  obtain ⟨hm0', hm1, _, hmF⟩ := hrepm
  have h3m0 : 3 ≤ m0 := by omega
  have h3m : 3 ≤ m := by omega
  have e1 := swap T m0
  rw [hTF m0 h3m0, h0F T hT] at e1
  have e2 := swap T m
  rw [hTF m h3m, hmF T hT] at e2
  have e3 := swap m0 m
  rw [h0F m h3m, hmF m0 h3m0] at e3
  have mono1 : Real.log (1 + sT m) ≤ Real.log (1 + sT m0) :=
    Real.log_le_log (by linarith [hT0 m h3m]) (by linarith [hT1 m0 m h3m0 hm])
  have mono2 : Real.log (1 + sm m0) ≤ Real.log (1 + sm T) :=
    Real.log_le_log (by linarith [hm0' m0 h3m0]) (by linarith [hm1 T m0 hT hTm0.le])
  have pos3 : 0 ≤ Real.log (1 + s0 m) := Real.log_nonneg (by linarith [h00 m h3m])
  have hm0R : (0:ℝ) ≤ m0 := Nat.cast_nonneg m0
  have hTR : (0:ℝ) ≤ T := Nat.cast_nonneg T
  have key : (m0:ℝ) * Real.log (1 + sm T) = m * Real.log (1 + s0 T) - m * Real.log (1 + sT m0) + m0 * Real.log (1 + sT m)
      + T * Real.log (1 + sm m0) - T * Real.log (1 + s0 m) := by
    linear_combination (m:ℝ) * e1 - (m0:ℝ) * e2 + (T:ℝ) * e3
  have k1 := mul_le_mul_of_nonneg_left mono1 hm0R
  have k2 := mul_le_mul_of_nonneg_left mono2 hTR
  have k3 := mul_nonneg hTR pos3
  linarith

/-- (J12) Elongation (statement of Lemma 2.5 of the text cited above): h_{(m,b,c)}(T) ≤ (m/(m₀ − T))·h_{(m₀,b,c)}(T). -/
theorem elongation (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d) (hs23 : ∀ a b c d, F a b c d = F a c b d) (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (b c T m0 m : ℕ) (hT : 3 ≤ T) (hTm0 : T < m0) (hm : m0 ≤ m)
    (sT s0 sm : ℕ → ℝ) (LT L0 Lm : ℝ)
    (hrepT : RepSeq3 F T b c sT LT) (hrep0 : RepSeq3 F m0 b c s0 L0) (hrepm : RepSeq3 F m b c sm Lm) :
    Real.log (1 + sm T) ≤ (m : ℝ) / ((m0 : ℝ) - T) * Real.log (1 + s0 T) := by
  have hfine := elongation_fine F hs12 hs23 hs34 b c T m0 m hT hTm0 hm sT s0 sm LT L0 Lm hrepT hrep0 hrepm
  have hpos : (0:ℝ) < (m0:ℝ) - T := by
    have : (T:ℝ) < m0 := by exact_mod_cast hTm0
    linarith
  have hA : 0 ≤ Real.log (1 + sT m0) := Real.log_nonneg (by linarith [hrepT.1 m0 (by omega)])
  have hmm : (0:ℝ) ≤ (m:ℝ) - m0 := by
    have : (m0:ℝ) ≤ m := by exact_mod_cast hm
    linarith
  have h1 : ((m0:ℝ) - T) * Real.log (1 + sm T) ≤ (m:ℝ) * Real.log (1 + s0 T) := by nlinarith [mul_nonneg hmm hA]
  rw [div_mul_eq_mul_div, le_div_iff₀ hpos]
  linarith

end Jour17b

/-! ===== Wilson box: geometry and definitions ===== -/
noncomputable section

open scoped BigOperators Matrix

namespace BoiteWilson

open SeuilOptimal Maitre

/- NOTE (geometry of the periodic box). A site of the box a × b × c × d is a quadruple (`Site4`); a link (`Lien4`) is a site and one of
the four axes; a plaquette (`Face4`) is a site and a pair of axes i < j (`Plan`). `Config4 G a b c d` is the set of link fields with values
in G. `pas4` moves a site by one step along an axis, with periodic boundary conditions, and `bordCarre` lists the four links of a
plaquette: +i, +j, −i, −j. `Site3`, `Lien3`, `Face3`, `pas3` and `slice3` describe a spatial slice a × b × c in the same way. -/
/-! ## Geometry: a link is indexed by its origin and its axis -/

/-- Ne demande pas `[NeZero n]` : l'argument `x` donne déjà `0 < n`. -/
def suivant {n : ℕ} (x : Fin n) : Fin n :=
  ⟨(x.val + 1) % n, Nat.mod_lt _ (lt_of_le_of_lt (Nat.zero_le x.val) x.isLt)⟩

/-- Une seule orientation de référence par plan de coordonnées. -/
abbrev Plan (k : ℕ) := {p : Fin k × Fin k // p.1 < p.2}

abbrev Site4 (a b c d : ℕ) := Fin a × Fin b × Fin c × Fin d
abbrev Lien4 (a b c d : ℕ) := Site4 a b c d × Fin 4
abbrev Face4 (a b c d : ℕ) := Site4 a b c d × Plan 4
abbrev Config4 (G : Type*) (a b c d : ℕ) := Lien4 a b c d → G

def pas4 (a b c d : ℕ) (v : Site4 a b c d) (i : Fin 4) : Site4 a b c d :=
  let (x, y, z, t) := v
  if i = 0 then (suivant x, y, z, t)
  else if i = 1 then (x, suivant y, z, t)
  else if i = 2 then (x, y, suivant z, t)
  else (x, y, z, suivant t)

abbrev Site3 (a b c : ℕ) := Fin a × Fin b × Fin c
abbrev Lien3 (a b c : ℕ) := Site3 a b c × Fin 3
abbrev Face3 (a b c : ℕ) := Site3 a b c × Plan 3

def pas3 (a b c : ℕ) (v : Site3 a b c) (i : Fin 3) : Site3 a b c :=
  let (x, y, z) := v
  if i = 0 then (suivant x, y, z)
  else if i = 1 then (x, suivant y, z)
  else (x, y, suivant z)

/-- Mot basé en `v` : +i, +j, -i, -j. Un lien parcouru à rebours
    reste indexé par l'origine de son orientation positive. -/
def bordCarre {V : Type*} {k : ℕ} (pas : V → Fin k → V)
    (p : V × Plan k) : List ((V × Fin k) × Bool) :=
  let v := p.1
  let i := p.2.val.1
  let j := p.2.val.2
  [((v, i), true), ((pas v i, j), true),
   ((pas v j, i), false), ((v, j), false)]

def slice3 (a b c : ℕ) :
    TransfertFini.Slice (Site3 a b c) (Lien3 a b c) (Face3 a b c) where
  src := Prod.fst
  dst := fun e => pas3 a b c e.1 e.2
  face := bordCarre (pas3 a b c)


/-! ## Somme de Wilson non normalisée -/

variable {G : Type*} [Group G]

/- NOTE. `poids4 W a b c d U` is the product of the weights W over all plaquettes of the periodic box, for the link field U. -/
def poids4 (W : G → ℝ) (a b c d : ℕ) (U : Config4 G a b c d) : ℝ :=
  ∏ p : Face4 a b c d,
    W (TransfertFini.faceHol U (bordCarre (pas4 a b c d) p))

variable [Fintype G]

def Z4 (W : G → ℝ) (a b c d : ℕ) : ℝ :=
  ∑ U : Config4 G a b c d, poids4 W a b c d U

def F4 (W : G → ℝ) (a b c d : ℕ) : ℝ :=
  Real.log (Z4 W a b c d)


/-! ## Symmetry under permutations of the axes (auxiliary lemmas) -/

/-! Réindexation générale par une permutation des axes. -/

/-- Version du poids de Wilson pour une géométrie carrée abstraite. -/
def poidsGen {V : Type*} {k : ℕ} [Fintype V]
    (pas : V → Fin k → V) (W : G → ℝ) (U : V × Fin k → G) : ℝ :=
  ∏ p : V × Plan k, W (TransfertFini.faceHol U (bordCarre pas p))

/-- Version abstraite de la somme de Wilson. -/
def ZGen {V : Type*} {k : ℕ} [Fintype V] [DecidableEq V]
    (pas : V → Fin k → V) (W : G → ℝ) : ℝ :=
  ∑ U : (V × Fin k → G), poidsGen pas W U

/-- Une permutation des axes envoie un plan orienté sur le plan ordonné
    portant les deux axes images. -/
def planPerm {k : ℕ} (σ : Fin k ≃ Fin k) (p : Plan k) : Plan k :=
  if h : σ p.1.1 < σ p.1.2 then
    ⟨(σ p.1.1, σ p.1.2), h⟩
  else
    ⟨(σ p.1.2, σ p.1.1),
      lt_of_le_of_ne (not_lt.mp h) (by
        intro e
        have e' : p.1.2 = p.1.1 := σ.injective e
        exact (ne_of_gt p.2) e')⟩

lemma planPerm_left {k : ℕ} (σ : Fin k ≃ Fin k) (p : Plan k) :
    planPerm σ.symm (planPerm σ p) = p := by
  rcases p with ⟨⟨i, j⟩, hij⟩
  by_cases h : σ i < σ j
  · simp [planPerm, h, hij]
  · have hji : ¬ j < i := not_lt_of_ge hij.le
    simp [planPerm, h, hji]

/-- La réindexation des plans est bijective. -/
def planPermEquiv {k : ℕ} (σ : Fin k ≃ Fin k) : Plan k ≃ Plan k where
  toFun := planPerm σ
  invFun := planPerm σ.symm
  left_inv := planPerm_left σ
  right_inv p := by
    simpa using planPerm_left σ.symm p

/-- Transport d'une configuration le long d'une permutation des axes et
    d'une équivalence de sites compatible. -/
def configMap {V V' : Type*} {k : ℕ}
    (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (U : V × Fin k → G) : V' × Fin k → G :=
  fun l => U (s.symm l.1, σ.symm l.2)

/-- Le transport des configurations est une équivalence. -/
def configEquiv {V V' : Type*} {k : ℕ}
    (σ : Fin k ≃ Fin k) (s : V ≃ V') :
    ((V × Fin k → G)) ≃ ((V' × Fin k → G)) where
  toFun := configMap σ s
  invFun := configMap σ.symm s.symm
  left_inv U := by
    funext l
    rcases l with ⟨v, i⟩
    simp [configMap]
  right_inv U := by
    funext l
    rcases l with ⟨v, i⟩
    simp [configMap]

/-- Le mot transporté a la même holonomie si les axes restent ordonnés,
    et l'holonomie inverse sinon. -/
lemma faceHol_bordCarre_configMap
    {V V' : Type*} {k : ℕ}
    (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (pas : V → Fin k → V) (pas' : V' → Fin k → V')
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i))
    (U : V × Fin k → G) (v : V) (i j : Fin k) (hij : i < j) :
    TransfertFini.faceHol (configMap σ s U)
        (bordCarre pas' (s v, planPerm σ ⟨(i, j), hij⟩)) =
      if σ i < σ j then
        TransfertFini.faceHol U (bordCarre pas (v, ⟨(i, j), hij⟩))
      else
        (TransfertFini.faceHol U
          (bordCarre pas (v, ⟨(i, j), hij⟩)))⁻¹ := by
  by_cases h : σ i < σ j
  · simp [planPerm, h, bordCarre, TransfertFini.faceHol,
      configMap, ← hs]
  · simp [planPerm, h, bordCarre, TransfertFini.faceHol,
      configMap, ← hs, mul_inv_rev, mul_assoc]

/-- Le poids d'une plaquette est conservé, y compris lorsque le transport
    renverse l'orientation de son mot. -/
lemma poidsGen_face_configMap
    {V V' : Type*} {k : ℕ}
    (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (pas : V → Fin k → V) (pas' : V' → Fin k → V')
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i))
    (W : G → ℝ) (hi : ∀ u, W u⁻¹ = W u)
    (U : V × Fin k → G) (p : V × Plan k) :
    W (TransfertFini.faceHol U (bordCarre pas p)) =
      W (TransfertFini.faceHol (configMap σ s U)
        (bordCarre pas' (s p.1, planPerm σ p.2))) := by
  rcases p with ⟨v, ⟨⟨i, j⟩, hij⟩⟩
  have h := faceHol_bordCarre_configMap σ s pas pas' hs U v i j hij
  by_cases hσ : σ i < σ j
  · simp only [if_pos hσ] at h
    rw [h]
  · simp only [if_neg hσ] at h
    rw [h, hi]

/-- Réindexation simultanée du produit des plaquettes. -/
lemma poidsGen_configMap
    {V V' : Type*} {k : ℕ} [Fintype V] [Fintype V']
    (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (pas : V → Fin k → V) (pas' : V' → Fin k → V')
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i))
    (W : G → ℝ) (hi : ∀ u, W u⁻¹ = W u) (U : V × Fin k → G) :
    poidsGen pas W U = poidsGen pas' W (configMap σ s U) := by
  classical
  let e : (V × Plan k) ≃ (V' × Plan k) :=
    s.prodCongr (planPermEquiv σ)
  unfold poidsGen
  calc
    _ = ∏ p : V × Plan k,
        W (TransfertFini.faceHol (configMap σ s U)
          (bordCarre pas' (e p))) := by
      apply Finset.prod_congr rfl
      intro p _
      rcases p with ⟨v, q⟩
      exact poidsGen_face_configMap σ s pas pas' hs W hi U (v, q)
    _ = _ := by
      exact Equiv.prod_comp e
        (fun q : V' × Plan k =>
          W (TransfertFini.faceHol (configMap σ s U)
            (bordCarre pas' q)))

/-- Lemme général de réindexation par une permutation des axes. -/
theorem ZGen_perm
    {V V' : Type*} {k : ℕ}
    [Fintype V] [Fintype V'] [DecidableEq V] [DecidableEq V']
    (pas : V → Fin k → V) (pas' : V' → Fin k → V')
    (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (W : G → ℝ) (hi : ∀ u, W u⁻¹ = W u)
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i)) :
    ZGen pas W = ZGen pas' W := by
  classical
  unfold ZGen
  calc
    (∑ U, poidsGen pas W U) =
        ∑ U, poidsGen pas' W (configMap σ s U) := by
      apply Finset.sum_congr rfl
      intro U _
      exact poidsGen_configMap σ s pas pas' hs W hi U
    _ = _ := by
      simpa [configEquiv] using
        ((configEquiv σ s (G := G)).sum_comp (poidsGen pas' W))

/-- Échange des deux premières coordonnées d'un site. -/
def site12 (a b c d : ℕ) : Site4 a b c d ≃ Site4 b a c d where
  toFun v := (v.2.1, v.1, v.2.2.1, v.2.2.2)
  invFun v := (v.2.1, v.1, v.2.2.1, v.2.2.2)
  left_inv := by
    rintro ⟨x, y, z, t⟩
    rfl
  right_inv := by
    rintro ⟨x, y, z, t⟩
    rfl

/-- Échange des deux coordonnées médianes d'un site. -/
def site23 (a b c d : ℕ) : Site4 a b c d ≃ Site4 a c b d where
  toFun v := (v.1, v.2.2.1, v.2.1, v.2.2.2)
  invFun v := (v.1, v.2.2.1, v.2.1, v.2.2.2)
  left_inv := by
    rintro ⟨x, y, z, t⟩
    rfl
  right_inv := by
    rintro ⟨x, y, z, t⟩
    rfl

/-- Échange des deux dernières coordonnées d'un site. -/
def site34 (a b c d : ℕ) : Site4 a b c d ≃ Site4 a b d c where
  toFun v := (v.1, v.2.1, v.2.2.2, v.2.2.1)
  invFun v := (v.1, v.2.1, v.2.2.2, v.2.2.1)
  left_inv := by
    rintro ⟨x, y, z, t⟩
    rfl
  right_inv := by
    rintro ⟨x, y, z, t⟩
    rfl

lemma pas4_site12 (a b c d : ℕ) (v : Site4 a b c d) (i : Fin 4) :
    site12 a b c d (pas4 a b c d v i) =
      pas4 b a c d (site12 a b c d v) (Equiv.swap (0 : Fin 4) 1 i) := by
  rcases v with ⟨x, y, z, t⟩
  fin_cases i <;> simp [pas4, site12, Equiv.swap_apply_def]

lemma pas4_site23 (a b c d : ℕ) (v : Site4 a b c d) (i : Fin 4) :
    site23 a b c d (pas4 a b c d v i) =
      pas4 a c b d (site23 a b c d v) (Equiv.swap (1 : Fin 4) 2 i) := by
  rcases v with ⟨x, y, z, t⟩
  fin_cases i <;> simp [pas4, site23, Equiv.swap_apply_def]

lemma pas4_site34 (a b c d : ℕ) (v : Site4 a b c d) (i : Fin 4) :
    site34 a b c d (pas4 a b c d v i) =
      pas4 a b d c (site34 a b c d v) (Equiv.swap (2 : Fin 4) 3 i) := by
  rcases v with ⟨x, y, z, t⟩
  fin_cases i <;> simp [pas4, site34, Equiv.swap_apply_def]


/-! ## Symmetries in the form needed by the one-box theorem -/

theorem hs12 (W : G → ℝ) (hi : ∀ u, W u⁻¹ = W u) :
    ∀ a b c d, F4 W a b c d = F4 W b a c d := by
  intro a b c d
  exact congrArg Real.log
    (ZGen_perm (pas4 a b c d) (pas4 b a c d)
      (Equiv.swap (0 : Fin 4) 1) (site12 a b c d)
      W hi (pas4_site12 a b c d))

theorem hs23 (W : G → ℝ) (hi : ∀ u, W u⁻¹ = W u) :
    ∀ a b c d, F4 W a b c d = F4 W a c b d := by
  intro a b c d
  exact congrArg Real.log
    (ZGen_perm (pas4 a b c d) (pas4 a c b d)
      (Equiv.swap (1 : Fin 4) 2) (site23 a b c d)
      W hi (pas4_site23 a b c d))

theorem hs34 (W : G → ℝ) (hi : ∀ u, W u⁻¹ = W u) :
    ∀ a b c d, F4 W a b c d = F4 W a b d c := by
  intro a b c d
  exact congrArg Real.log
    (ZGen_perm (pas4 a b c d) (pas4 a b d c)
      (Equiv.swap (2 : Fin 4) 3) (site34 a b c d)
      W hi (pas4_site34 a b c d))


/-! ## Decomposition into time slices (auxiliary lemmas) -/

section Enumeration

variable {X H : Type*} [Fintype X] [DecidableEq X] [Fintype H]

/-- La liste des valeurs d'une fonction finie, dans l'ordre de `Fin n`. -/
def listeFin {A : Type*} : {n : ℕ} → (Fin n → A) → List A
  | 0, _ => []
  | _ + 1, q => q 0 :: listeFin (fun i => q i.succ)

/-- Décomposition d'une fonction sur `Fin (n+1)` en sa tête et sa queue. -/
def equivFinSucc (A : Type*) (n : ℕ) :
    (Fin (n + 1) → A) ≃ A × (Fin n → A) where
  toFun q := (q 0, fun i => q i.succ)
  invFun p := Fin.cons p.1 p.2
  left_inv q := by
    funext i
    exact Fin.cases rfl (fun _ => rfl) i
  right_inv p := by
    rcases p with ⟨a, q⟩
    apply Prod.ext
    · rfl
    · funext i
      rfl

/-- `enumWords` est aussi une somme sur les fonctions de domaine `Fin n`. -/
theorem enumWords_somme {A : Type*} [Fintype A]
    (n : ℕ) (f : List A → ℝ) :
    TransfertFini.enumWords n f = ∑ q : Fin n → A, f (listeFin q) := by
  induction n generalizing f with
  | zero =>
      simp [TransfertFini.enumWords, listeFin]
  | succ n ih =>
      calc
        TransfertFini.enumWords (n + 1) f =
            ∑ a : A, TransfertFini.enumWords n (fun w => f (a :: w)) := rfl
        _ = ∑ a : A, ∑ q : Fin n → A, f (a :: listeFin q) := by
          apply Finset.sum_congr rfl
          intro a _
          exact ih (fun w => f (a :: w))
        _ = ∑ p : A × (Fin n → A), f (p.1 :: listeFin p.2) := by
          rw [Fintype.sum_prod_type]
        _ = ∑ q : Fin (n + 1) → A, f (listeFin q) := by
          exact Fintype.sum_equiv (equivFinSucc A n).symm _ _
            (fun p => rfl)

/-- Les états visités par un chemin, y compris son état terminal. -/
def etatsChemin (x : X) {n : ℕ} (q : Fin n → X × H) : Fin (n + 1) → X :=
  Fin.cons x (fun i => (q i).1)

/-- Évaluation explicite d'un poids de chemin sur `listeFin`. -/
theorem slabWalk_listeFin (L : X → H → X → ℝ) {n : ℕ}
    (q : Fin n → X × H) (x y : X) :
    TransfertFini.slabWalk L (listeFin q) x y =
      (∏ i : Fin n,
        L (etatsChemin x q i.castSucc) (q i).2 (q i).1) *
        (if etatsChemin x q (Fin.last n) = y then 1 else 0) := by
  induction n generalizing x y with
  | zero =>
      simp [listeFin, TransfertFini.slabWalk,
        TransfertFini.walkWeight, etatsChemin]
  | succ n ih =>
      change L x (q 0).2 (q 0).1 *
        TransfertFini.slabWalk L (listeFin (fun i => q i.succ))
          (q 0).1 y = _
      rw [ih (q := fun i => q i.succ) (x := (q 0).1) (y := y)]
      have hs (i : Fin (n + 1)) :
          etatsChemin (q 0).1 (fun j => q j.succ) i =
            etatsChemin x q i.succ := by
        exact Fin.cases rfl (fun _ => rfl) i
      have hp :
          (∏ i : Fin n,
            L (etatsChemin (q 0).1 (fun j => q j.succ) i.castSucc)
              (q i.succ).2 (q i.succ).1) =
          ∏ i : Fin n,
            L (etatsChemin x q i.succ.castSucc)
              (q i.succ).2 (q i.succ).1 := by
        apply Finset.prod_congr rfl
        intro i _
        rw [hs i.castSucc]
        rfl
      have hlast :
          etatsChemin (q 0).1 (fun j => q j.succ) (Fin.last n) =
            etatsChemin x q (Fin.last (n + 1)) := by
        have he : (Fin.last n).succ = Fin.last (n + 1) := rfl
        rw [← he]
        exact hs (Fin.last n)
      rw [hp, hlast, Fin.prod_univ_succ]
      have hzero :
          etatsChemin x q (0 : Fin (n + 1)).castSucc = x := rfl
      rw [hzero, mul_assoc]

/-- Lettres reconstruites à partir des états spatiaux, des champs temporels
et du dernier état avant fermeture. -/
def lettresChemin {n : ℕ}
    (xs : Fin (n + 1) → X) (hs : Fin (n + 1) → H) (y : X) :
    Fin (n + 1) → X × H :=
  Fin.snoc
    (fun i : Fin n => (xs i.succ, hs i.castSucc))
    (y, hs (Fin.last n))

/-- Chemins ouverts, avant identification de leur dernier état. -/
def equivChemin (n : ℕ) :
    (X × (Fin (n + 1) → X × H)) ≃
      (((Fin (n + 1) → X) × (Fin (n + 1) → H)) × X) where
  toFun p :=
    ((Fin.cons p.1 (fun i : Fin n => (p.2 i.castSucc).1),
      fun t => (p.2 t).2), (p.2 (Fin.last n)).1)
  invFun d :=
    (d.1.1 0, lettresChemin d.1.1 d.1.2 d.2)
  left_inv p := by
    apply Prod.ext
    · rfl
    · funext t
      refine Fin.lastCases ?_ (fun i => ?_) t <;>
        simp [lettresChemin]
  right_inv d := by
    rcases d with ⟨⟨xs, hs⟩, y⟩
    apply Prod.ext
    · apply Prod.ext
      · funext t
        refine Fin.cases ?_ (fun i => ?_) t <;>
          simp [lettresChemin]
      · funext t
        refine Fin.lastCases ?_ (fun i => ?_) t <;>
          simp [lettresChemin]
    · simp [lettresChemin]

/-- Poids d'un chemin reconstruit, avant fermeture. -/
theorem slabWalk_lettresChemin (L : X → H → X → ℝ) (n : ℕ)
    (xs : Fin (n + 1) → X) (hs : Fin (n + 1) → H) (y : X) :
    TransfertFini.slabWalk L
        (listeFin (lettresChemin xs hs y)) (xs 0) (xs 0) =
      ((∏ i : Fin n,
          L (xs i.castSucc) (hs i.castSucc) (xs i.succ)) *
        L (xs (Fin.last n)) (hs (Fin.last n)) y) *
        (if y = xs 0 then 1 else 0) := by
  rw [slabWalk_listeFin]
  have hc (t : Fin (n + 1)) :
      etatsChemin (xs 0) (lettresChemin xs hs y) t.castSucc = xs t := by
    refine Fin.cases ?_ (fun i => ?_) t <;>
      simp [etatsChemin, lettresChemin]
  have hl :
      etatsChemin (xs 0) (lettresChemin xs hs y)
        (Fin.last (n + 1)) = y := by
    simp [etatsChemin, lettresChemin]
  rw [hl]
  simp_rw [hc]
  rw [Fin.prod_univ_castSucc]
  simp only [lettresChemin, Fin.snoc_castSucc, Fin.snoc_last]

lemma suivant_castSucc {n : ℕ} (i : Fin n) :
    suivant i.castSucc = i.succ := by
  apply Fin.ext
  change (i.val + 1) % (n + 1) = i.val + 1
  exact Nat.mod_eq_of_lt (by omega)

lemma suivant_last (n : ℕ) :
    suivant (Fin.last n) = (0 : Fin (n + 1)) := by
  apply Fin.ext
  change (n + 1) % (n + 1) = 0
  exact Nat.mod_self _

/-- Somme périodique comme produit sur les tranches d'une famille cyclique. -/
theorem periodicZ_somme (L : X → H → X → ℝ) (n : ℕ) :
    TransfertFini.periodicZ L (n + 1) =
      ∑ xs : Fin (n + 1) → X, ∑ hs : Fin (n + 1) → H,
        ∏ t : Fin (n + 1), L (xs t) (hs t) (xs (suivant t)) := by
  unfold TransfertFini.periodicZ
  simp_rw [enumWords_somme]
  calc
    (∑ x : X, ∑ q : Fin (n + 1) → X × H,
        TransfertFini.slabWalk L (listeFin q) x x) =
        ∑ p : X × (Fin (n + 1) → X × H),
          TransfertFini.slabWalk L (listeFin p.2) p.1 p.1 := by
      rw [Fintype.sum_prod_type]
    _ = ∑ d : (((Fin (n + 1) → X) × (Fin (n + 1) → H)) × X),
          TransfertFini.slabWalk L
            (listeFin (lettresChemin d.1.1 d.1.2 d.2))
            (d.1.1 0) (d.1.1 0) := by
      exact Fintype.sum_equiv (equivChemin (X := X) (H := H) n) _ _
        (fun p =>
          (congrArg
            (fun r : X × (Fin (n + 1) → X × H) =>
              TransfertFini.slabWalk L (listeFin r.2) r.1 r.1)
            ((equivChemin (X := X) (H := H) n).left_inv p)).symm)
    _ = ∑ d : (((Fin (n + 1) → X) × (Fin (n + 1) → H)) × X),
          ((∏ i : Fin n,
              L (d.1.1 i.castSucc) (d.1.2 i.castSucc)
                (d.1.1 i.succ)) *
            L (d.1.1 (Fin.last n)) (d.1.2 (Fin.last n)) d.2) *
            (if d.2 = d.1.1 0 then 1 else 0) := by
      apply Finset.sum_congr rfl
      intro d _
      exact slabWalk_lettresChemin L n d.1.1 d.1.2 d.2
    _ = ∑ p : (Fin (n + 1) → X) × (Fin (n + 1) → H),
          ∑ y : X,
            ((∏ i : Fin n,
                L (p.1 i.castSucc) (p.2 i.castSucc) (p.1 i.succ)) *
              L (p.1 (Fin.last n)) (p.2 (Fin.last n)) y) *
              (if y = p.1 0 then 1 else 0) := by
      rw [Fintype.sum_prod_type]
    _ = ∑ xs : Fin (n + 1) → X, ∑ hs : Fin (n + 1) → H,
          ∑ y : X,
            ((∏ i : Fin n,
                L (xs i.castSucc) (hs i.castSucc) (xs i.succ)) *
              L (xs (Fin.last n)) (hs (Fin.last n)) y) *
              (if y = xs 0 then 1 else 0) := by
      rw [Fintype.sum_prod_type]
    _ = ∑ xs : Fin (n + 1) → X, ∑ hs : Fin (n + 1) → H,
          ∏ t : Fin (n + 1), L (xs t) (hs t) (xs (suivant t)) := by
      apply Finset.sum_congr rfl
      intro xs _
      apply Finset.sum_congr rfl
      intro hs _
      calc
        (∑ y : X,
            ((∏ i : Fin n,
                L (xs i.castSucc) (hs i.castSucc) (xs i.succ)) *
              L (xs (Fin.last n)) (hs (Fin.last n)) y) *
              (if y = xs 0 then 1 else 0)) =
            (∏ i : Fin n,
              L (xs i.castSucc) (hs i.castSucc) (xs i.succ)) *
              L (xs (Fin.last n)) (hs (Fin.last n)) (xs 0) := by
          simp
        _ = ∏ t : Fin (n + 1),
              L (xs t) (hs t) (xs (suivant t)) := by
          rw [Fin.prod_univ_castSucc]
          simp only [suivant_castSucc, suivant_last]

end Enumeration

section Geometrie

/-- Inclusion des trois axes spatiaux dans les quatre axes. -/
def axe34 (i : Fin 3) : Fin 4 :=
  ⟨i.val, by omega⟩

def site4Of {a b c d : ℕ} (s : Site3 a b c) (t : Fin d) :
    Site4 a b c d :=
  (s.1, s.2.1, s.2.2, t)

def lienSpatial {a b c d : ℕ} (e : Lien3 a b c) (t : Fin d) :
    Lien4 a b c d :=
  (site4Of e.1 t, axe34 e.2)

def lienTemporel {a b c d : ℕ} (s : Site3 a b c) (t : Fin d) :
    Lien4 a b c d :=
  (site4Of s t, 3)

/-- Reconstruction d'un champ 4D à partir des champs spatiaux et temporels. -/
def configDe {G : Type*} {a b c d : ℕ}
    (xs : Fin d → Lien3 a b c → G) (hs : Fin d → Site3 a b c → G) :
    Config4 G a b c d :=
  fun e =>
    if hi : e.2.val < 3 then
      xs e.1.2.2.2
        ((e.1.1, e.1.2.1, e.1.2.2.1), ⟨e.2.val, hi⟩)
    else
      hs e.1.2.2.2 (e.1.1, e.1.2.1, e.1.2.2.1)

/-- Restriction d'un champ 4D aux champs spatiaux et temporels. -/
def configVers {G : Type*} {a b c d : ℕ} (U : Config4 G a b c d) :
    (Fin d → Lien3 a b c → G) × (Fin d → Site3 a b c → G) :=
  (fun t e => U (lienSpatial e t), fun t s => U (lienTemporel s t))

def configEquivTranches {G : Type*} (a b c d : ℕ) :
    Config4 G a b c d ≃
      (Fin d → Lien3 a b c → G) × (Fin d → Site3 a b c → G) where
  toFun := configVers
  invFun p := configDe p.1 p.2
  left_inv U := by
    funext e
    rcases e with ⟨⟨x, y, z, t⟩, i⟩
    fin_cases i <;>
      simp [configDe, configVers, lienSpatial, lienTemporel, axe34, site4Of]
  right_inv p := by
    rcases p with ⟨xs, hs⟩
    apply Prod.ext
    · funext t
      funext e
      rcases e with ⟨⟨x, y, z⟩, i⟩
      fin_cases i <;>
        simp [configDe, configVers, lienSpatial, axe34, site4Of]
    · funext t
      funext s
      rcases s with ⟨x, y, z⟩
      simp [configDe, configVers, lienTemporel, site4Of]

lemma configDe_spatial {G : Type*} {a b c d : ℕ}
    (xs : Fin d → Lien3 a b c → G) (hs : Fin d → Site3 a b c → G)
    (e : Lien3 a b c) (t : Fin d) :
    configDe xs hs (lienSpatial e t) = xs t e := by
  rcases e with ⟨⟨x, y, z⟩, i⟩
  simp [configDe, lienSpatial, axe34, site4Of]

lemma configDe_temporel {G : Type*} {a b c d : ℕ}
    (xs : Fin d → Lien3 a b c → G) (hs : Fin d → Site3 a b c → G)
    (s : Site3 a b c) (t : Fin d) :
    configDe xs hs (lienTemporel s t) = hs t s := by
  rcases s with ⟨x, y, z⟩
  simp [configDe, lienTemporel, site4Of]

def planSpatial (p : Plan 3) : Plan 4 :=
  ⟨(axe34 p.val.1, axe34 p.val.2), by
    change p.val.1.val < p.val.2.val
    exact p.property⟩

def planTemporel (i : Fin 3) : Plan 4 :=
  ⟨(axe34 i, 3), by
    change i.val < 3
    exact i.isLt⟩

def faceSpat {a b c d : ℕ} (t : Fin d) (p : Face3 a b c) :
    Face4 a b c d :=
  (site4Of p.1 t, planSpatial p.2)

def faceTemp {a b c d : ℕ} (t : Fin d) (e : Lien3 a b c) :
    Face4 a b c d :=
  (site4Of e.1 t, planTemporel e.2)

/-- Décomposition disjointe des faces 4D en faces spatiales et temporelles. -/
def faceFrom (a b c d : ℕ) :
    (Fin d × Face3 a b c) ⊕ (Fin d × Lien3 a b c) → Face4 a b c d
  | Sum.inl (t, p) => faceSpat t p
  | Sum.inr (t, e) => faceTemp t e

lemma site4Of_inj {a b c d : ℕ} {s s' : Site3 a b c} {t t' : Fin d}
    (h : site4Of s t = site4Of s' t') : s = s' ∧ t = t' := by
  have h' := congrArg
    (fun v : Site4 a b c d =>
      ((v.1, v.2.1, v.2.2.1), v.2.2.2)) h
  have hp : (s, t) = (s', t') := h'
  exact ⟨congrArg Prod.fst hp, congrArg Prod.snd hp⟩

lemma planSpatial_inj : Function.Injective planSpatial := by
  intro p q h
  apply Subtype.ext
  apply Prod.ext
  · apply Fin.ext
    exact congrArg (fun r : Plan 4 => r.val.1.val) h
  · apply Fin.ext
    exact congrArg (fun r : Plan 4 => r.val.2.val) h

lemma planTemporel_inj : Function.Injective planTemporel := by
  intro i j h
  apply Fin.ext
  exact congrArg (fun r : Plan 4 => r.val.1.val) h

lemma faceFrom_injective (a b c d : ℕ) :
    Function.Injective (faceFrom a b c d) := by
  intro u v h
  rcases u with (⟨t, s, p⟩ | ⟨t, s, i⟩)
  · rcases v with (⟨t', s', p'⟩ | ⟨t', s', i'⟩)
    · change faceSpat t (s, p) = faceSpat t' (s', p') at h
      have hs := congrArg Prod.fst h
      have hp := congrArg Prod.snd h
      obtain ⟨rfl, rfl⟩ := site4Of_inj hs
      have hp' : p = p' := planSpatial_inj hp
      subst p'
      rfl
    · have hc := congrArg (fun r : Face4 a b c d => r.2.val.2.val) h
      change p.val.2.val = 3 at hc
      have hj := p.val.2.isLt
      omega
  · rcases v with (⟨t', s', p'⟩ | ⟨t', s', i'⟩)
    · have hc := congrArg (fun r : Face4 a b c d => r.2.val.2.val) h
      change 3 = p'.val.2.val at hc
      have hj := p'.val.2.isLt
      omega
    · change faceTemp t (s, i) = faceTemp t' (s', i') at h
      have hs := congrArg Prod.fst h
      have hp := congrArg Prod.snd h
      obtain ⟨rfl, rfl⟩ := site4Of_inj hs
      have hi : i = i' := planTemporel_inj hp
      subst i'
      rfl

lemma faceFrom_surjective (a b c d : ℕ) :
    Function.Surjective (faceFrom a b c d) := by
  rintro ⟨⟨x, y, z, t⟩, ⟨⟨i, j⟩, hij⟩⟩
  have hij' : i.val < j.val := hij
  have hj4 := j.isLt
  by_cases hj : j.val = 3
  · have hi : i.val < 3 := by omega
    refine ⟨Sum.inr (t, ((x, y, z), ⟨i.val, hi⟩)), ?_⟩
    apply Prod.ext
    · rfl
    · apply Subtype.ext
      apply Prod.ext
      · apply Fin.ext
        rfl
      · apply Fin.ext
        exact hj.symm
  · have hj3 : j.val < 3 := by omega
    have hi3 : i.val < 3 := by omega
    refine ⟨Sum.inl
      (t, ((x, y, z), ⟨(⟨i.val, hi3⟩, ⟨j.val, hj3⟩), hij'⟩)), ?_⟩
    apply Prod.ext
    · rfl
    · apply Subtype.ext
      apply Prod.ext
      · apply Fin.ext
        rfl
      · apply Fin.ext
        rfl

def faceEquiv (a b c d : ℕ) :
    (Fin d × Face3 a b c) ⊕ (Fin d × Lien3 a b c) ≃ Face4 a b c d :=
  Equiv.ofBijective (faceFrom a b c d)
    ⟨faceFrom_injective a b c d, faceFrom_surjective a b c d⟩

lemma pas4_spatial {a b c d : ℕ} (s : Site3 a b c) (t : Fin d)
    (i : Fin 3) :
    pas4 a b c d (site4Of s t) (axe34 i) =
      site4Of (pas3 a b c s i) t := by
  fin_cases i <;> rfl

lemma bord_spatial {a b c d : ℕ} (t : Fin d) (p : Face3 a b c) :
    bordCarre (pas4 a b c d) (faceSpat t p) =
      (bordCarre (pas3 a b c) p).map
        (fun q => (lienSpatial q.1 t, q.2)) := by
  rcases p with ⟨s, p⟩
  simp [bordCarre, faceSpat, planSpatial, lienSpatial, pas4_spatial]

lemma bord_temporel {a b c d : ℕ} (t : Fin d) (s : Site3 a b c)
    (i : Fin 3) :
    bordCarre (pas4 a b c d) (faceTemp t (s, i)) =
      [((lienSpatial (s, i) t), true),
       ((lienTemporel (pas3 a b c s i) t), true),
       ((lienSpatial (s, i) (suivant t)), false),
       ((lienTemporel s t), false)] := by
  fin_cases i <;> rfl

lemma holSpatial (xs : Fin d → Lien3 a b c → G)
    (hs : Fin d → Site3 a b c → G) (t : Fin d) (p : Face3 a b c) :
    TransfertFini.faceHol (configDe xs hs)
        (bordCarre (pas4 a b c d) (faceSpat t p)) =
      TransfertFini.faceHol (xs t) (bordCarre (pas3 a b c) p) := by
  rw [bord_spatial]
  simp [TransfertFini.faceHol, List.map_map, Function.comp_def,
    configDe_spatial]

lemma holTemporel (xs : Fin d → Lien3 a b c → G)
    (hs : Fin d → Site3 a b c → G) (t : Fin d) (e : Lien3 a b c) :
    TransfertFini.faceHol (configDe xs hs)
        (bordCarre (pas4 a b c d) (faceTemp t e)) =
      xs t e * hs t (pas3 a b c e.1 e.2) *
        (xs (suivant t) e)⁻¹ * (hs t e.1)⁻¹ := by
  rcases e with ⟨s, i⟩
  rw [bord_temporel]
  simp [TransfertFini.faceHol, configDe_spatial, configDe_temporel,
    mul_assoc]

/-- Le poids 4D se factorise en poids spatiaux et temporels par tranche. -/
lemma poids4_decode (W : G → ℝ) (a b c d : ℕ)
    (xs : Fin d → Lien3 a b c → G) (hs : Fin d → Site3 a b c → G) :
    poids4 W a b c d (configDe xs hs) =
      ∏ t : Fin d,
        (TransfertFini.spatial (slice3 a b c) W (xs t) *
          TransfertFini.temporal (slice3 a b c) W
            (xs t) (hs t) (xs (suivant t))) := by
  unfold poids4
  calc
    _ = ∏ q : (Fin d × Face3 a b c) ⊕ (Fin d × Lien3 a b c),
          W (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceFrom a b c d q))) := by
      symm
      apply Fintype.prod_equiv (faceEquiv a b c d)
      intro q
      rfl
    _ = (∏ tp : Fin d × Face3 a b c,
          W (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceSpat tp.1 tp.2)))) *
        (∏ te : Fin d × Lien3 a b c,
          W (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceTemp te.1 te.2)))) := by
      rw [Fintype.prod_sum_type]
      rfl
    _ = (∏ t : Fin d,
          TransfertFini.spatial (slice3 a b c) W (xs t)) *
        (∏ t : Fin d,
          TransfertFini.temporal (slice3 a b c) W
            (xs t) (hs t) (xs (suivant t))) := by
      simp only [Fintype.prod_prod_type, holSpatial, holTemporel,
        TransfertFini.spatial, TransfertFini.temporal, slice3]
    _ = _ := by
      rw [Finset.prod_mul_distrib]

end Geometrie


/-! ## Découpage dans le quatrième axe -/

/-- L'égalité est pour tout temps non nul, y compris `d = 1`.
    Aucun facteur de volume de jauge : les deux sommes comptent les champs
    de liens, et non les orbites. -/
theorem Z4_eq_wilsonZ [DecidableEq G] (W : G → ℝ) (a b c d : ℕ)
    (hd : 0 < d) :
    Z4 W a b c d = TransfertFini.wilsonZ (slice3 a b c) W d := by
  classical
  cases d with
  | zero => omega
  | succ n =>
      unfold Z4
      calc
        (∑ U : Config4 G a b c (n + 1), poids4 W a b c (n + 1) U) =
            ∑ p : (Fin (n + 1) → Lien3 a b c → G) ×
                (Fin (n + 1) → Site3 a b c → G),
              poids4 W a b c (n + 1) (configDe p.1 p.2) := by
          symm
          exact Fintype.sum_equiv (configEquivTranches a b c (n + 1)).symm _ _
            (fun p => rfl)
        _ = ∑ xs : Fin (n + 1) → Lien3 a b c → G,
              ∑ hs : Fin (n + 1) → Site3 a b c → G,
                ∏ t : Fin (n + 1),
                  (TransfertFini.spatial (slice3 a b c) W (xs t) *
                    TransfertFini.temporal (slice3 a b c) W
                      (xs t) (hs t) (xs (suivant t))) := by
          rw [Fintype.sum_prod_type]
          apply Finset.sum_congr rfl
          intro xs _
          apply Finset.sum_congr rfl
          intro hs _
          exact poids4_decode W a b c (n + 1) xs hs
        _ = TransfertFini.periodicZ
              (TransfertFini.leftLocal
                (TransfertFini.spatial (slice3 a b c) W)
                (TransfertFini.temporal (slice3 a b c) W)) (n + 1) := by
          exact (periodicZ_somme
            (TransfertFini.leftLocal
              (TransfertFini.spatial (slice3 a b c) W)
              (TransfertFini.temporal (slice3 a b c) W)) n).symm
        _ = _ := rfl


/-! ## The leading eigenvalue is simple

`Perron.spectral_bridge_simple` gives a simple leading eigenvalue; `spectre_simple_Z4` uses it. -/

/-- Spectral form of `Z4`. The zero eigenvalues need no `log 0`, because only positive times are used. -/
theorem spectre_simple_Z4 [DecidableEq G] (W : G → ℝ)
    (hw : ∀ u, 0 < W u) (hc : Wilson.Central W)
    (hg : ∃ B : Matrix G G ℝ, ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r)
    (a b c : ℕ) :
    ∃ l : ℝ, 0 < l ∧ ∃ m : ℕ, ∃ z : Fin m → ℝ, (∀ j, 0 < z j) ∧
      ∀ t : ℕ, 0 < t → Z4 W a b c t = l ^ t * ColdBox.S z (t : ℝ) := by
  -- The simple leading eigenvalue comes from `Perron.spectral_bridge_simple`.
  let D := slice3 a b c
  let T := TransfertFini.wilsonT D W
  have hp : T.PosSemidef := Wilson.wilson_psd D W hc hg
  have he : ∀ x y, 0 < T x y := Wilson.entry_pos D W hw
  obtain ⟨l, hl, m, z, hz, htr⟩ :=
    Perron.spectral_bridge_simple T hp he 1 (by decide)
  refine ⟨l, hl, m, z, hz, ?_⟩
  intro t hpos
  calc
    Z4 W a b c t = TransfertFini.wilsonZ D W t :=
      Z4_eq_wilsonZ W a b c t hpos
    _ = (T ^ t).trace := TransfertFini.wilson_trace D W hw t
    _ = l ^ t * ColdBox.S z (t : ℝ) := by
      simpa only [Nat.cast_one, div_one] using htr t hpos

theorem hypSeq3_F4 (W : G → ℝ)
    (hw : ∀ u, 0 < W u) (hc : Wilson.Central W) (hi : ∀ u, W u⁻¹ = W u)
    (hg : ∃ B : Matrix G G ℝ, ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r) :
    HypSeq3 (F4 W) := by
  classical
  intro a b c _ _ _
  obtain ⟨l, hl, m, z, hz, hZ⟩ := spectre_simple_Z4 W hw hc hg a b c
  have hu : ∀ (d : ℝ) (j : Fin m), 0 ≤ ColdBox.w z d j :=
    fun d j => (Real.exp_pos _).le
  refine ⟨fun d : ℕ => ∑ j, ColdBox.w z (d : ℝ) j, Real.log l, ?_, ?_, ?_, ?_⟩
  · intro d _
    exact Finset.sum_nonneg (fun j _ => hu _ j)
  · intro d d' _ hdd'
    have hd : (d : ℝ) ≤ d' := by exact_mod_cast hdd'
    apply Finset.sum_le_sum
    intro j _
    exact Real.exp_le_exp.mpr (neg_le_neg (mul_le_mul_of_nonneg_right hd (hz j).le))
  · intro d _
    have hsq : ∀ j, ColdBox.w z (((2 * d : ℕ)) : ℝ) j = ColdBox.w z (d : ℝ) j ^ 2 := by
      intro j
      simp only [ColdBox.w]
      rw [sq, ← Real.exp_add]
      congr 1
      push_cast
      ring
    show ∑ j, ColdBox.w z (((2 * d : ℕ)) : ℝ) j ≤ (∑ j, ColdBox.w z (d : ℝ) j) ^ 2
    calc
      ∑ j, ColdBox.w z (((2 * d : ℕ)) : ℝ) j = ∑ j, ColdBox.w z (d : ℝ) j ^ 2 :=
        Finset.sum_congr rfl (fun j _ => hsq j)
      _ ≤ ∑ j, ColdBox.w z (d : ℝ) j * ∑ k, ColdBox.w z (d : ℝ) k := by
        apply Finset.sum_le_sum
        intro j _
        rw [sq]
        exact mul_le_mul_of_nonneg_left
          (Finset.single_le_sum (fun k _ => hu _ k) (Finset.mem_univ j)) (hu _ j)
      _ = (∑ j, ColdBox.w z (d : ℝ) j) ^ 2 := by
        rw [sq, Finset.sum_mul]
  · intro d hd
    have hd0 : 0 < d := by omega
    have hS : ColdBox.S z (d : ℝ) = 1 + ∑ j, ColdBox.w z (d : ℝ) j := by
      rw [ColdBox.S, tsum_fintype]
    have hpos : 0 < 1 + ∑ j, ColdBox.w z (d : ℝ) j :=
      add_pos_of_pos_of_nonneg one_pos (Finset.sum_nonneg (fun j _ => hu _ j))
    show Real.log (Z4 W a b c d) =
      (d : ℝ) * Real.log l + Real.log (1 + ∑ j, ColdBox.w z (d : ℝ) j)
    rw [hZ d hd0, hS, Real.log_mul (pow_pos hl d).ne' hpos.ne', Real.log_pow]


/-! ## Optional estimate of the test quantity: here `m₀` is kept -/

theorem Q_cold_tail (W : G → ℝ)
    (hw : ∀ u, 0 < W u) (hc : Wilson.Central W) (hi : ∀ u, W u⁻¹ = W u)
    (hg : ∃ B : Matrix G G ℝ, ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r)
    (a b c r : ℕ) (hr : 1 ≤ r) :
    ∃ m₀ : ℕ, 1 ≤ m₀ ∧ ∃ m : ℕ, ∃ z : Fin m → ℝ, (∀ j, 0 < z j) ∧
      ∀ t : ℕ, r ≤ t → ∀ K : ℝ, 0 < K →
        let v := (t : ℝ) / r
        Q (F4 W) a b c t ≤
          2 * Real.log ((m₀ : ℝ) + ColdBox.A z K v + Real.exp (-((v-1)*K)) *
            (Real.exp (Q (F4 W) a b c r) - (m₀ : ℝ) - ColdBox.A z K 1)) := by
  classical
  obtain ⟨m₀, hm₀, m, z, hz, hb⟩ :=
    Chaine.seed_cold_tail (slice3 a b c) W hw hc hi hg r hr
  refine ⟨m₀, hm₀, m, z, hz, ?_⟩
  intro t ht K hK
  have hQ : ∀ n : ℕ, 0 < n → Q (F4 W) a b c n =
      2 * Real.log (TransfertFini.wilsonZ (slice3 a b c) W n) -
        Real.log (TransfertFini.wilsonZ (slice3 a b c) W (2 * n)) := by
    intro n hn
    show 2 * Real.log (Z4 W a b c n) - Real.log (Z4 W a b c (2 * n)) = _
    rw [Z4_eq_wilsonZ W a b c n hn, Z4_eq_wilsonZ W a b c (2 * n) (by omega)]
  have h := hb t ht K hK
  dsimp only at h ⊢
  rw [hQ t (by omega), hQ r (by omega)]
  exact h


/-! ## Application finale : aucune hypothèse spectrale à la charge de l'appelant -/

theorem graine_une_boite_trou_Wilson (W : G → ℝ)
    (hw : ∀ u : G, 0 < W u)
    (hc : ∀ g u : G, W (g * u * g⁻¹) = W u)
    (hi : ∀ u : G, W u⁻¹ = W u)
    (hg : ∃ B : Matrix G G ℝ, ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r)
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 W) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N)
    (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 (F4 W) N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      s (2 ^ j * (16 * n)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  exact graine_une_boite_trou (F4 W)
    (hs12 W hi) (hs23 W hi) (hs34 W hi)
    (hypSeq3_F4 W hw hc hi hg) n hn H_une_boite N hN s L hrep

end BoiteWilson

end

/-!
# The Wilson weight of SU(2) on unit quaternions

`wilsonW β g = exp (β · Re g)` for `g ∈ unitary ℍ` (that is, `exp (β/2 · Re tr U)` for `U ∈ SU(2)`). Restricted to a finite subgroup
`G`, it is of Gram type for `β ≥ 0`, central, invariant under inversion and strictly positive.
For unit quaternions g⁻¹ = star g, and Re (u · star v) is the inner product of the coordinates of u and v; this gives the Gram property
through `GramExp.exp_gram_factor`. Re (x y) = Re (y x) gives centrality, and Re (star u) = Re u gives invariance under inversion.
-/

noncomputable section

open Matrix

namespace GramExp

private theorem gram_power_nonneg {ι : Type*} [Fintype ι] {n : ℕ}
    (x : ι → Fin n → ℝ) (k : ℕ) (v : ι → ℝ) :
    0 ≤ ∑ i, ∑ j, v i * v j * (∑ a, x i a * x j a) ^ k := by
  induction k generalizing v with
  | zero =>
      simp only [pow_zero, mul_one, ← Finset.mul_sum, ← Finset.sum_mul]
      exact mul_self_nonneg _
  | succ k ih =>
      calc
        0 ≤ ∑ a : Fin n, ∑ i, ∑ j,
              (v i * x i a) * (v j * x j a) * (∑ b, x i b * x j b) ^ k :=
          Finset.sum_nonneg fun a _ => ih (fun i => v i * x i a)
        _ = _ := by
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun j _ => ?_
          simp only [pow_succ, Finset.mul_sum]
          refine Finset.sum_congr rfl fun a _ => ?_
          ring

open NormedSpace in
private theorem gram_exp_series (t : ℝ) :
    HasSum (fun k : ℕ => t ^ k / (k.factorial : ℝ)) (Real.exp t) := by
  first
  | exact Real.hasSum_pow_div_factorial t
  | exact Real.hasSum_exp t
  | rw [Real.exp_eq_exp_ℝ]
    first
    | exact expSeries_div_hasSum_exp t
    | exact expSeries_div_hasSum_exp ℝ t
  | first
    | rw [Real.exp_eq_tsum]
    | rw [Real.exp_eq_tsum_div]
    first
    | exact (Real.summable_pow_div_factorial t).hasSum
    | exact (summable_pow_div_factorial t).hasSum
    | exact (expSeries_div_summable t).hasSum

private theorem gram_sum_series {I : Type*} (s : Finset I)
    (f : I → ℕ → ℝ) (z : I → ℝ) (h : ∀ i, HasSum (f i) (z i)) :
    HasSum (fun k => ∑ i ∈ s, f i k) (∑ i ∈ s, z i) := by
  classical
  induction s using Finset.induction_on with
  | empty =>
      simpa only [Finset.sum_empty] using
        (hasSum_zero : HasSum (fun _ : ℕ => (0 : ℝ)) 0)
  | @insert i s hi ih =>
      simpa only [Finset.sum_insert hi] using (h i).add ih

private theorem gram_exp_quad {ι : Type*} [Fintype ι] {n : ℕ}
    (x : ι → Fin n → ℝ) (β : ℝ) (hβ : 0 ≤ β) (v : ι → ℝ) :
    0 ≤ ∑ i, ∑ j, v i * v j * Real.exp (β * ∑ a, x i a * x j a) := by
  let g (i j : ι) : ℝ := ∑ a, x i a * x j a
  have hs : HasSum
      (fun k : ℕ => ∑ i, ∑ j,
        (v i * v j) * ((β * g i j) ^ k / (k.factorial : ℝ)))
      (∑ i, ∑ j, v i * v j * Real.exp (β * g i j)) := by
    apply gram_sum_series
    intro i
    apply gram_sum_series
    intro j
    exact (gram_exp_series (β * g i j)).mul_left (v i * v j)
  change 0 ≤ ∑ i, ∑ j, v i * v j * Real.exp (β * g i j)
  rw [← hs.tsum_eq]
  apply tsum_nonneg
  intro k
  calc
    0 ≤ (β ^ k / (k.factorial : ℝ)) * (∑ i, ∑ j, v i * v j * g i j ^ k) :=
      mul_nonneg (by positivity) (gram_power_nonneg x k v)
    _ = _ := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [mul_pow]
      ring

private theorem gram_psd_iff {ι : Type*} [Fintype ι] [DecidableEq ι]
    (M : Matrix ι ι ℝ) :
    M.PosSemidef ↔ M.IsHermitian ∧
      ∀ v : ι → ℝ, 0 ≤ ∑ i, ∑ j, v i * v j * M i j := by
  classical
  first
  | have hd : M.PosSemidef ↔ M.IsHermitian ∧
        ∀ v : ι → ℝ, 0 ≤ dotProduct v (M.mulVec v) := by
      first
      | rfl
      | exact Matrix.posSemidef_iff_dotProduct_mulVec
      | exact Matrix.posSemidef_iff_dotProduct_mulVec M
      | exact Matrix.posSemidef_iff_dotProduct_mulVec_nonneg
      | constructor
        · intro h
          exact ⟨h.1, fun v => h.dotProduct_mulVec_nonneg v⟩
        · rintro ⟨hm, h⟩
          exact ⟨hm, h⟩
    simpa only [Matrix.mulVec, dotProduct, Finset.mul_sum,
      mul_assoc, mul_left_comm, mul_comm] using hd
  | constructor
    · rintro ⟨hm, h⟩
      refine ⟨hm, fun v => ?_⟩
      simpa [Finsupp.sum_fintype, mul_assoc, mul_left_comm, mul_comm] using
        h (Finsupp.equivFunOnFinite.symm v)
    · rintro ⟨hm, h⟩
      refine ⟨hm, fun u => ?_⟩
      simpa [Finsupp.sum_fintype, mul_assoc, mul_left_comm, mul_comm] using
        h (fun i => u i)

private def gramQ {m : ℕ} (M : Fin m → Fin m → ℝ) (v : Fin m → ℝ) : ℝ :=
  ∑ i, ∑ j, v i * v j * M i j

-- Séparation de la première coordonnée du vecteur test.
private theorem gram_head_quad {m : ℕ} (M : Fin (m+1) → Fin (m+1) → ℝ)
    (hs : ∀ i j, M i j = M j i) (hq : ∀ u, 0 ≤ gramQ M u)
    (t : ℝ) (v : Fin m → ℝ) :
    0 ≤ t ^ 2 * M 0 0 + 2 * t * (∑ j, v j * M 0 j.succ) +
      gramQ (fun i j : Fin m => M i.succ j.succ) v := by
  have h₁ (j : Fin m) :
      t * v j * M 0 j.succ = t * (v j * M 0 j.succ) := by ring
  have h₂ (i : Fin m) :
      v i * t * M i.succ 0 = t * (v i * M 0 i.succ) := by
    rw [hs i.succ 0]
    ring
  calc
    0 ≤ gramQ M (Fin.cases t v) := hq _
    _ = _ := by
      simp [gramQ, Fin.sum_univ_succ, h₁, h₂, Finset.sum_add_distrib,
        ← Finset.mul_sum]
      ring

-- Factorisation par élimination symétrique, y compris lorsque le pivot est nul.
private theorem gram_factor_fin (m : ℕ) :
    ∀ M : Fin m → Fin m → ℝ, (∀ i j, M i j = M j i) →
      (∀ u, 0 ≤ gramQ M u) →
      ∃ B : Fin m → Fin m → ℝ, ∀ i j, M i j = ∑ r, B i r * B j r := by
  induction m with
  | zero =>
      intro M _ _
      exact ⟨M, fun i => Fin.elim0 i⟩
  | succ m ih =>
      intro M hs hq
      have ha : 0 ≤ M 0 0 := by
        simpa [gramQ] using gram_head_quad M hs hq 1 (fun _ => 0)
      have hrow (ha0 : M 0 0 = 0) (j : Fin m) : M 0 j.succ = 0 := by
        by_contra hn
        let v : Fin m → ℝ := fun k => if k = j then 1 else 0
        let q := gramQ (fun i k : Fin m => M i.succ k.succ) v
        have hv : (∑ k, v k * M 0 k.succ) = M 0 j.succ := by
          simp [v, ite_mul]
        let t := -(q + 1) / (2 * M 0 j.succ)
        have ht : 2 * t * M 0 j.succ = -(q + 1) := by
          calc
            _ = t * (2 * M 0 j.succ) := by ring
            _ = _ := div_mul_cancel₀ _ (mul_ne_zero (by norm_num) hn)
        have hh := gram_head_quad M hs hq t v
        rw [ha0, mul_zero, zero_add, hv, ht] at hh
        change 0 ≤ -(q + 1) + q at hh
        linarith only [hh]
      let d := Real.sqrt (M 0 0)
      let b (i : Fin m) := M 0 i.succ / d
      let C (i j : Fin m) := M i.succ j.succ - b i * b j
      have hdd : d ^ 2 = M 0 0 := Real.sq_sqrt ha
      have hb (j : Fin m) : d * b j = M 0 j.succ := by
        by_cases hd : d = 0
        · have ha0 : M 0 0 = 0 := by simpa [hd] using hdd.symm
          simp only [hd, zero_mul, hrow ha0 j]
        · exact (mul_comm d (b j)).trans (div_mul_cancel₀ _ hd)
      have hsC (i j : Fin m) : C i j = C j i := by
        dsimp only [C]
        rw [hs i.succ j.succ, mul_comm (b i) (b j)]
      have hqC (v : Fin m → ℝ) : 0 ≤ gramQ C v := by
        let z := ∑ j, v j * b j
        have hlin : (∑ j, v j * M 0 j.succ) = d * z := by
          dsimp only [z]
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun j _ => ?_
          rw [← hb j]
          ring
        have hsub : gramQ C v =
            gramQ (fun i j : Fin m => M i.succ j.succ) v - z ^ 2 := by
          have hr (i j : Fin m) : v i * v j * C i j =
              v i * v j * M i.succ j.succ - (v i * b i) * (v j * b j) := by
            dsimp only [C]
            ring
          simp only [gramQ, hr, Finset.sum_sub_distrib, ← Finset.mul_sum,
            ← Finset.sum_mul, z, pow_two]
        obtain ⟨t, ht⟩ : ∃ t : ℝ, t * d = -z := by
          by_cases hd : d = 0
          · refine ⟨0, ?_⟩
            simp [z, b, hd]
          · exact ⟨-z / d, div_mul_cancel₀ _ hd⟩
        have hh := gram_head_quad M hs hq t v
        rw [hlin, ← hdd] at hh
        have he : t ^ 2 * d ^ 2 + 2 * t * (d * z) = -(z ^ 2) := by
          calc
            _ = (t * d) ^ 2 + 2 * (t * d) * z := by ring
            _ = _ := by rw [ht]; ring
        rw [he] at hh
        rw [hsub]
        linarith only [hh]
      obtain ⟨A, hA⟩ := ih C hsC hqC
      let B : Fin (m+1) → Fin (m+1) → ℝ :=
        Fin.cases (Fin.cases d (fun _ => 0))
          (fun i => Fin.cases (b i) (A i))
      refine ⟨B, ?_⟩
      intro i
      refine Fin.cases ?_ (fun k => ?_) i
      · intro j
        refine Fin.cases ?_ (fun l => ?_) j
        · simpa [B, Fin.sum_univ_succ, pow_two] using hdd.symm
        · simpa [B, Fin.sum_univ_succ] using (hb l).symm
      · intro j
        refine Fin.cases ?_ (fun l => ?_) j
        · calc
            M k.succ 0 = M 0 k.succ := hs _ _
            _ = _ := by simpa [B, Fin.sum_univ_succ, mul_comm] using (hb k).symm
        · calc
            M k.succ l.succ = b k * b l + C k l := by dsimp only [C]; ring
            _ = _ := by simp [B, Fin.sum_univ_succ, hA k l]

theorem exp_gram_posSemidef {ι : Type*} [Fintype ι] [DecidableEq ι] {n : ℕ}
    (x : ι → Fin n → ℝ) (β : ℝ) (hβ : 0 ≤ β) :
    (Matrix.of fun i j => Real.exp (β * ∑ k, x i k * x j k)).PosSemidef := by
  apply (gram_psd_iff _).2
  constructor
  · apply Matrix.ext
    intro i j
    change Real.exp (β * ∑ k, x j k * x i k) = Real.exp (β * ∑ k, x i k * x j k)
    exact congrArg (fun t : ℝ => Real.exp (β * t))
      (Finset.sum_congr rfl fun k _ => mul_comm (x j k) (x i k))
  · intro v
    exact gram_exp_quad x β hβ v
theorem exp_gram_factor {ι : Type*} [Fintype ι] [DecidableEq ι] {n : ℕ}
    (x : ι → Fin n → ℝ) (β : ℝ) (hβ : 0 ≤ β) :
    ∃ B : Matrix ι ι ℝ, ∀ i j, Real.exp (β * ∑ k, x i k * x j k) = ∑ r, B i r * B j r := by
  classical
  let e := Fintype.equivFin ι
  let y : Fin (Fintype.card ι) → Fin n → ℝ := fun i => x (e.symm i)
  let M : Matrix (Fin (Fintype.card ι)) (Fin (Fintype.card ι)) ℝ :=
    Matrix.of fun i j => Real.exp (β * ∑ k, y i k * y j k)
  have hm : M.PosSemidef := exp_gram_posSemidef y β hβ
  obtain ⟨hs, hq⟩ := (gram_psd_iff M).1 hm
  have hsym (i j : Fin (Fintype.card ι)) : M i j = M j i :=
    congrArg (fun N : Matrix (Fin (Fintype.card ι)) (Fin (Fintype.card ι)) ℝ => N j i) hs
  obtain ⟨A, hA⟩ := gram_factor_fin (Fintype.card ι) M hsym hq
  refine ⟨fun i r => A (e i) (e r), fun i j => ?_⟩
  calc
    _ = M (e i) (e j) := by simp [M, y]
    _ = ∑ r, A (e i) r * A (e j) r := hA _ _
    _ = ∑ r, A (e i) (e r) * A (e j) (e r) :=
      (e.sum_comp (fun r => A (e i) r * A (e j) r)).symm
theorem exp_gram_mutant :
    ¬ ∀ (β : ℝ) (x : Fin 2 → Fin 1 → ℝ),
      (Matrix.of fun i j => Real.exp (β * ∑ k, x i k * x j k)).PosSemidef := by
  intro h
  let x : Fin 2 → Fin 1 → ℝ := fun i _ => if i = 0 then 1 else -1
  let v : Fin 2 → ℝ := fun i => if i = 0 then 1 else -1
  have hq := ((gram_psd_iff _).1 (h (-1) x)).2 v
  have hn : 0 ≤ Real.exp (-1) - Real.exp 1 - Real.exp 1 + Real.exp (-1) := by
    convert hq using 1
    norm_num [x, v, Matrix.of_apply, Fin.sum_univ_succ]
    ring
  have hlt : Real.exp (-1) < Real.exp 1 := Real.exp_lt_exp.mpr (by norm_num)
  linarith
end GramExp

namespace WilsonQuat
/- NOTE (weight of one plaquette). For a unit quaternion g, `wilsonW β g` = exp(β · Re g). A unit quaternion with real part r corresponds to
a matrix U in SU(2) with Tr U = 2r, so this weight is exp((β/2) · Re Tr U), and β is the usual β = 4/g² of the SU(2) Wilson action. -/
def wilsonW (β : ℝ) (g : unitary (Quaternion ℝ)) : ℝ :=
  Real.exp (β * (g : Quaternion ℝ).re)

/-! ### Auxiliary lemmas -/

/-- Les quatre coordonnées réelles `(re, imI, imJ, imK)` d'un quaternion. -/
def coords (q : Quaternion ℝ) : Fin 4 → ℝ := ![q.re, q.imI, q.imJ, q.imK]

theorem sum_coords (p q : Quaternion ℝ) :
    ∑ k, coords p k * coords q k =
      p.re * q.re + p.imI * q.imI + p.imJ * q.imJ + p.imK * q.imK := by
  rw [Fin.sum_univ_four]
  rfl

/-- `Re (p · q̄)` est le produit scalaire euclidien des coordonnées. -/
theorem re_mul_star (p q : Quaternion ℝ) :
    (p * star q).re = ∑ k, coords p k * coords q k := by
  rw [sum_coords, Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star,
    Quaternion.imJ_star, Quaternion.imK_star]
  ring

/-- `Re (p q) = Re (q p)`. -/
theorem re_mul_comm (p q : Quaternion ℝ) : (p * q).re = (q * p).re := by
  rw [Quaternion.re_mul, Quaternion.re_mul]
  ring

/-- Dans un sous-groupe de `unitary ℍ`, l'inverse est le conjugué. -/
theorem coe_mul_inv (G : Subgroup (unitary (Quaternion ℝ))) (u v : G) :
    (((u * v⁻¹ : G) : unitary (Quaternion ℝ)) : Quaternion ℝ) =
      ((u : unitary (Quaternion ℝ)) : Quaternion ℝ) *
        star ((v : unitary (Quaternion ℝ)) : Quaternion ℝ) := rfl

theorem coe_conj (G : Subgroup (unitary (Quaternion ℝ))) (a u : G) :
    (((a * u * a⁻¹ : G) : unitary (Quaternion ℝ)) : Quaternion ℝ) =
      ((a : unitary (Quaternion ℝ)) : Quaternion ℝ) *
        ((u : unitary (Quaternion ℝ)) : Quaternion ℝ) *
          star ((a : unitary (Quaternion ℝ)) : Quaternion ℝ) := rfl

theorem coe_inv' (G : Subgroup (unitary (Quaternion ℝ))) (u : G) :
    (((u⁻¹ : G) : unitary (Quaternion ℝ)) : Quaternion ℝ) =
      star ((u : unitary (Quaternion ℝ)) : Quaternion ℝ) := rfl

/-! ### Properties of the weight -/

theorem wilsonW_gram (β : ℝ) (hβ : 0 ≤ β) (G : Subgroup (unitary (Quaternion ℝ)))
    [Fintype G] [DecidableEq G] :
    ∃ B : Matrix G G ℝ, ∀ u v : G,
      wilsonW β ((u * v⁻¹ : G) : unitary (Quaternion ℝ)) = ∑ r, B u r * B v r := by
  obtain ⟨B, hB⟩ := GramExp.exp_gram_factor
    (fun u : G => coords ((u : unitary (Quaternion ℝ)) : Quaternion ℝ)) β hβ
  refine ⟨B, fun u v => ?_⟩
  rw [← hB u v]
  unfold wilsonW
  rw [coe_mul_inv, re_mul_star]
theorem wilsonW_central (β : ℝ) (G : Subgroup (unitary (Quaternion ℝ))) (a u : G) :
    wilsonW β ((a * u * a⁻¹ : G) : unitary (Quaternion ℝ)) = wilsonW β (u : unitary (Quaternion ℝ)) := by
  unfold wilsonW
  rw [coe_conj, re_mul_comm, ← mul_assoc, Unitary.coe_star_mul_self, one_mul]
theorem wilsonW_inv (β : ℝ) (G : Subgroup (unitary (Quaternion ℝ))) (u : G) :
    wilsonW β ((u⁻¹ : G) : unitary (Quaternion ℝ)) = wilsonW β (u : unitary (Quaternion ℝ)) := by
  unfold wilsonW
  rw [coe_inv', Quaternion.re_star]
theorem wilsonW_pos (β : ℝ) (g : unitary (Quaternion ℝ)) : 0 < wilsonW β g := by
  exact Real.exp_pos _
end WilsonQuat

end

/-! ===== Finite subgroups of SU(2), inside the unit quaternions ===== -/
noncomputable section

open scoped BigOperators Matrix

namespace BoiteWilson

open SeuilOptimal Maitre

/-- One-box theorem for the weight `W u = exp (β · Re u)`, restricted to a FINITE subgroup `G` of `unitary ℍ`. Positivity, centrality,
    invariance under inversion and the Gram property (for `β ≥ 0`) are proved in `WilsonQuat`; what remains is the quantitative
    hypothesis `H_une_boite`, the size `16 n ≤ N` and the representation `hrep`, as in `graine_une_boite_trou_Wilson`. -/
theorem graine_une_boite_trou_SU2fini (β : ℝ) (hβ : 0 ≤ β)
    (G : Subgroup (unitary (Quaternion ℝ))) [Fintype G]
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 (fun u : G => WilsonQuat.wilsonW β u)) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N)
    (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 (F4 (fun u : G => WilsonQuat.wilsonW β u)) N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      s (2 ^ j * (16 * n)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  classical
  exact graine_une_boite_trou_Wilson (fun u : G => WilsonQuat.wilsonW β u)
    (fun u => WilsonQuat.wilsonW_pos β u)
    (fun g u => WilsonQuat.wilsonW_central β G g u)
    (fun u => WilsonQuat.wilsonW_inv β G u)
    (WilsonQuat.wilsonW_gram β hβ G)
    n hn H_une_boite N hN s L hrep

end BoiteWilson

end


/-!
# Finite subgroups: explicit gap, decrease in time, and the binary tetrahedral group

  * E1: explicit gap per level for the spectral form of the section N³, without `hrep` (`BoiteWilson.trou_explicite_SU2fini`); the bound holds
        for every spectral representation (`BoiteWilson.trou_explicite_niveaux_SU2fini`, `BoiteWilson.trou_explicite_Wilson`).
  * E2: the quantity q(t) = 2 log S(t) − log S(2t) decreases with t > 0 for a spectral sum with positive weights
        (`DureeMonotone.qm_antitone`), two false variants, and a corollary for the Wilson box on a fixed section
        (`BoiteWilson.graine_decroit_duree_SU2fini`).
  * E3: the binary tetrahedral group 2T (the 24 Hurwitz units) as a subgroup of `unitary ℍ`, with 24 elements (`Tetraedral.T24`,
        `Tetraedral.card_T24`), and the corollaries for this group.
-/

/-! ===== E1: explicit gap per level (spectral form, without `hrep`) ===== -/
noncomputable section

open scoped BigOperators Matrix

namespace BoiteWilson

open SeuilOptimal Maitre

/-- (E1.0) Une représentation spectrale Z(t) = l^t (1 + Σ_k e^(−t z_k)) (t ≥ 1, niveaux z_k ≥ 0) de la section a×b×c
    donne la forme suite `RepSeq3` avec s(d) = Σ_k e^(−d z_k) et L = log l (même construction que `hypSeq3_F4`). -/
theorem repSeq3_of_spectre {G : Type*} [Group G] [Fintype G] (W : G → ℝ) (a b c : ℕ)
    (l : ℝ) (hl : 0 < l) (m : ℕ) (z : Fin m → ℝ) (hz : ∀ k, 0 ≤ z k)
    (hZ : ∀ t : ℕ, 0 < t → Z4 W a b c t = l ^ t * ColdBox.S z (t : ℝ)) :
    RepSeq3 (F4 W) a b c (fun d : ℕ => ∑ k, ColdBox.w z (d : ℝ) k) (Real.log l) := by
  have hu : ∀ (d : ℝ) (k : Fin m), 0 ≤ ColdBox.w z d k :=
    fun d k => (Real.exp_pos _).le
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro d _
    exact Finset.sum_nonneg (fun k _ => hu _ k)
  · intro d d' _ hdd'
    have hd : (d : ℝ) ≤ d' := by exact_mod_cast hdd'
    apply Finset.sum_le_sum
    intro k _
    exact Real.exp_le_exp.mpr (neg_le_neg (mul_le_mul_of_nonneg_right hd (hz k)))
  · intro d _
    have hsq : ∀ k, ColdBox.w z (((2 * d : ℕ)) : ℝ) k = ColdBox.w z (d : ℝ) k ^ 2 := by
      intro k
      simp only [ColdBox.w]
      rw [sq, ← Real.exp_add]
      congr 1
      push_cast
      ring
    show ∑ k, ColdBox.w z (((2 * d : ℕ)) : ℝ) k ≤ (∑ k, ColdBox.w z (d : ℝ) k) ^ 2
    calc
      ∑ k, ColdBox.w z (((2 * d : ℕ)) : ℝ) k = ∑ k, ColdBox.w z (d : ℝ) k ^ 2 :=
        Finset.sum_congr rfl (fun k _ => hsq k)
      _ ≤ ∑ k, ColdBox.w z (d : ℝ) k * ∑ i, ColdBox.w z (d : ℝ) i := by
        apply Finset.sum_le_sum
        intro k _
        rw [sq]
        exact mul_le_mul_of_nonneg_left
          (Finset.single_le_sum (fun i _ => hu _ i) (Finset.mem_univ k)) (hu _ k)
      _ = (∑ k, ColdBox.w z (d : ℝ) k) ^ 2 := by
        rw [sq, Finset.sum_mul]
  · intro d hd
    have hd0 : 0 < d := by omega
    have hS : ColdBox.S z (d : ℝ) = 1 + ∑ k, ColdBox.w z (d : ℝ) k := by
      rw [ColdBox.S, tsum_fintype]
    have hpos : 0 < 1 + ∑ k, ColdBox.w z (d : ℝ) k :=
      add_pos_of_pos_of_nonneg one_pos (Finset.sum_nonneg (fun k _ => hu _ k))
    show Real.log (Z4 W a b c d) =
      (d : ℝ) * Real.log l + Real.log (1 + ∑ k, ColdBox.w z (d : ℝ) k)
    rw [hZ d hd0, hS, Real.log_mul (pow_pos hl d).ne' hpos.ne', Real.log_pow]

/-- (E1, finite group, weight of Gram type) Explicit gap per level for EVERY spectral representation (l, z) of the section N³: at the
    dyadic time D = 2^j·16n given by the one-box theorem (D ≤ N < 2D), the excited sum satisfies Σ_k e^(−D z_k) ≤ (43/46)^(2^j), hence
    D·z_k ≥ 2^j·log(46/43) for each level, and z_k ≥ log(46/43)/(16 n) (lattice units). -/
theorem trou_explicite_Wilson {G : Type*} [Group G] [Fintype G] (W : G → ℝ)
    (hw : ∀ u : G, 0 < W u)
    (hc : ∀ g u : G, W (g * u * g⁻¹) = W u)
    (hi : ∀ u : G, W u⁻¹ = W u)
    (hg : ∃ B : Matrix G G ℝ, ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r)
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 W) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N)
    (l : ℝ) (hl : 0 < l) (m : ℕ) (z : Fin m → ℝ) (hz : ∀ k, 0 ≤ z k)
    (hZ : ∀ t : ℕ, 0 < t → Z4 W N N N t = l ^ t * ColdBox.S z (t : ℝ)) :
    (∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      ∑ k, Real.exp (-(((2 ^ j * (16 * n) : ℕ) : ℝ) * z k)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) ∧
      ∀ k, (2 : ℝ) ^ j * Real.log (46 / 43) ≤ ((2 ^ j * (16 * n) : ℕ) : ℝ) * z k) ∧
    ∀ k, Real.log (46 / 43) / (16 * n) ≤ z k := by
  have hrep := repSeq3_of_spectre W N N N l hl m z hz hZ
  obtain ⟨j, hj1, hj2, hj3⟩ :=
    graine_une_boite_trou_Wilson W hw hc hi hg n hn H_une_boite N hN _ _ hrep
  have hsum : ∑ k, Real.exp (-(((2 ^ j * (16 * n) : ℕ) : ℝ) * z k)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := hj3
  have hlev : ∀ k, (2 : ℝ) ^ j * Real.log (46 / 43) ≤ ((2 ^ j * (16 * n) : ℕ) : ℝ) * z k := by
    intro k
    have h1 : Real.exp (-(((2 ^ j * (16 * n) : ℕ) : ℝ) * z k)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) :=
      le_trans (Finset.single_le_sum (f := fun i => Real.exp (-(((2 ^ j * (16 * n) : ℕ) : ℝ) * z i)))
        (fun i _ => (Real.exp_pos _).le) (Finset.mem_univ k)) hsum
    have h2 := Real.log_le_log (Real.exp_pos _) h1
    rw [Real.log_exp, Real.log_pow] at h2
    have h3 : Real.log (43 / 46 : ℝ) = - Real.log (46 / 43) := by
      rw [← Real.log_inv, inv_div]
    rw [h3] at h2
    push_cast at h2 ⊢
    linarith
  refine ⟨⟨j, hj1, hj2, hsum, hlev⟩, ?_⟩
  intro k
  have hk := hlev k
  have hD : ((2 ^ j * (16 * n) : ℕ) : ℝ) * z k = (2 : ℝ) ^ j * (z k * (16 * n)) := by
    push_cast; ring
  rw [hD] at hk
  have h2j : (0 : ℝ) < 2 ^ j := by positivity
  have hn0 : (0 : ℝ) < n := by exact_mod_cast (by omega : 0 < n)
  have h16 : (0 : ℝ) < 16 * n := by positivity
  rw [div_le_iff₀ h16]
  exact le_of_mul_le_mul_left hk h2j

/-- (E1, finite subgroup of SU(2)) The same for the Wilson weight `exp (β · Re u)` on a finite subgroup of `unitary ℍ`, β ≥ 0: for EVERY
    spectral representation (l, z) of the section N³, each excited level satisfies z_k ≥ log(46/43)/(16 n). -/
theorem trou_explicite_niveaux_SU2fini (β : ℝ) (hβ : 0 ≤ β)
    (G : Subgroup (unitary (Quaternion ℝ))) [Fintype G]
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 (fun u : G => WilsonQuat.wilsonW β u)) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N)
    (l : ℝ) (hl : 0 < l) (m : ℕ) (z : Fin m → ℝ) (hz : ∀ k, 0 ≤ z k)
    (hZ : ∀ t : ℕ, 0 < t → Z4 (fun u : G => WilsonQuat.wilsonW β u) N N N t = l ^ t * ColdBox.S z (t : ℝ)) :
    (∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      ∑ k, Real.exp (-(((2 ^ j * (16 * n) : ℕ) : ℝ) * z k)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) ∧
      ∀ k, (2 : ℝ) ^ j * Real.log (46 / 43) ≤ ((2 ^ j * (16 * n) : ℕ) : ℝ) * z k) ∧
    ∀ k, Real.log (46 / 43) / (16 * n) ≤ z k := by
  classical
  exact trou_explicite_Wilson (fun u : G => WilsonQuat.wilsonW β u)
    (fun u => WilsonQuat.wilsonW_pos β u)
    (fun g u => WilsonQuat.wilsonW_central β G g u)
    (fun u => WilsonQuat.wilsonW_inv β G u)
    (WilsonQuat.wilsonW_gram β hβ G)
    n hn H_une_boite N hN l hl m z hz hZ

/-- (E1) Explicit gap, without a representation supplied by the caller. Hypotheses: β ≥ 0, G finite, n ≥ 3, `H_une_boite`, N ≥ 16 n.
    Conclusion: the section N³ has a spectral representation Z(N,N,N,t) = l^t (1 + Σ_k e^(−t z_k)) (t ≥ 1) with levels z_k > 0 (that of
    `spectre_simple_Z4`: simple leading eigenvalue, z_k = log(λ₀/λ_k) for the nonzero eigenvalues λ_k < λ₀ of the transfer matrix), and its
    levels satisfy, at the time D = 2^j·16n: Σ_k e^(−D z_k) ≤ (43/46)^(2^j) and D·z_k ≥ 2^j·log(46/43); hence z_k ≥ log(46/43)/(16 n). -/
theorem trou_explicite_SU2fini (β : ℝ) (hβ : 0 ≤ β)
    (G : Subgroup (unitary (Quaternion ℝ))) [Fintype G]
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 (fun u : G => WilsonQuat.wilsonW β u)) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ l : ℝ, 0 < l ∧ ∃ m : ℕ, ∃ z : Fin m → ℝ, (∀ k, 0 < z k) ∧
      (∀ t : ℕ, 0 < t → Z4 (fun u : G => WilsonQuat.wilsonW β u) N N N t = l ^ t * ColdBox.S z (t : ℝ)) ∧
      (∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
        ∑ k, Real.exp (-(((2 ^ j * (16 * n) : ℕ) : ℝ) * z k)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) ∧
        ∀ k, (2 : ℝ) ^ j * Real.log (46 / 43) ≤ ((2 ^ j * (16 * n) : ℕ) : ℝ) * z k) ∧
      ∀ k, Real.log (46 / 43) / (16 * n) ≤ z k := by
  classical
  obtain ⟨l, hl, m, z, hz, hZ⟩ := spectre_simple_Z4 (fun u : G => WilsonQuat.wilsonW β u)
    (fun u => WilsonQuat.wilsonW_pos β u) (fun g u => WilsonQuat.wilsonW_central β G g u)
    (WilsonQuat.wilsonW_gram β hβ G) N N N
  exact ⟨l, hl, m, z, hz, hZ,
    trou_explicite_niveaux_SU2fini β hβ G n hn H_une_boite N hN l hl m z (fun k => (hz k).le) hZ⟩

/-- (E1.V) Reading in terms of the eigenvalues of the transfer matrix. T = `TransfertFini.wilsonT (slice3 N N N) W` is the transfer matrix
    (symmetric, positive) of the section N³, with eigenvalues λ_i = `H.eigenvalues i` (with multiplicity). Under `H_une_boite` (n ≥ 3,
    N ≥ 16 n): the largest eigenvalue λ₀ = λ_{i₀} is > 0 and simple, every other one satisfies λ_i^(16 n) ≤ (43/46)·λ₀^(16 n), and for
    λ_i > 0 one has log(λ₀/λ_i) ≥ log(46/43)/(16 n) (lattice units). Simplicity is not assumed: it follows from the bound. -/
theorem trou_transfert_Wilson {G : Type*} [Group G] [Fintype G] [DecidableEq G] (W : G → ℝ)
    (hw : ∀ u : G, 0 < W u)
    (hc : ∀ g u : G, W (g * u * g⁻¹) = W u)
    (hi : ∀ u : G, W u⁻¹ = W u)
    (hg : ∃ B : Matrix G G ℝ, ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r)
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 W) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N)
    (H : (TransfertFini.wilsonT (slice3 N N N) W).IsHermitian) :
    ∃ i₀, 0 < H.eigenvalues i₀ ∧ (∀ i, H.eigenvalues i ≤ H.eigenvalues i₀) ∧
      (∀ i, i ≠ i₀ → H.eigenvalues i < H.eigenvalues i₀) ∧
      (∀ i, i ≠ i₀ → H.eigenvalues i ^ (16 * n) ≤ (43 / 46) * H.eigenvalues i₀ ^ (16 * n)) ∧
      (∀ i, i ≠ i₀ → 0 < H.eigenvalues i →
        Real.log (46 / 43) / (16 * n) ≤ Real.log (H.eigenvalues i₀ / H.eigenvalues i)) := by
  have hp : (TransfertFini.wilsonT (slice3 N N N) W).PosSemidef :=
    Wilson.wilson_psd (slice3 N N N) W hc hg
  have ha0 : ∀ i, 0 ≤ H.eigenvalues i := fun i => hp.eigenvalues_nonneg i
  -- traces des puissances (même calcul que `Spectre.moments`, pour les valeurs propres de H)
  have hmom : ∀ t : ℕ, 0 < t →
      ((TransfertFini.wilsonT (slice3 N N N) W) ^ t).trace = ∑ i, H.eigenvalues i ^ t := by
    let u := H.eigenvectorUnitary
    let U : Matrix _ _ ℝ := u.val
    let V : Matrix _ _ ℝ := star U
    have hvu : V * U = 1 := u.property.1
    have hspec : TransfertFini.wilsonT (slice3 N N N) W = U * Matrix.diagonal H.eigenvalues * V := by
      first
      | exact H.spectral_theorem
      | exact H.spectral_theorem.symm
      | rw [Matrix.mul_assoc]; exact H.spectral_theorem
    have hpow (k : ℕ) :
        (TransfertFini.wilsonT (slice3 N N N) W) ^ (k+1) =
          U * Matrix.diagonal (fun i => H.eigenvalues i ^ (k+1)) * V := by
      induction k with
      | zero => simpa using hspec
      | succ k ih =>
        calc
          (TransfertFini.wilsonT (slice3 N N N) W) ^ ((k+1)+1) =
              (TransfertFini.wilsonT (slice3 N N N) W) ^ (k+1) *
                TransfertFini.wilsonT (slice3 N N N) W := pow_succ _ _
          _ = (U * Matrix.diagonal (fun i => H.eigenvalues i ^ (k+1)) * V) *
                (U * Matrix.diagonal H.eigenvalues * V) := congrArg₂ (· * ·) ih hspec
          _ = U * (Matrix.diagonal (fun i => H.eigenvalues i ^ (k+1)) *
                Matrix.diagonal H.eigenvalues) * V := by
            calc
              _ = U * Matrix.diagonal (fun i => H.eigenvalues i ^ (k+1)) * (V * U) *
                    Matrix.diagonal H.eigenvalues * V := by simp only [Matrix.mul_assoc]
              _ = _ := by rw [hvu, mul_one]; simp only [Matrix.mul_assoc]
          _ = _ := by simp [Matrix.diagonal_mul_diagonal, pow_succ]
    intro t ht
    cases t with
    | zero => omega
    | succ k =>
      rw [hpow]
      calc
        _ = (V * (U * Matrix.diagonal (fun i => H.eigenvalues i ^ (k+1)))).trace :=
          Matrix.trace_mul_comm _ _
        _ = _ := by
          rw [← Matrix.mul_assoc, hvu, one_mul]
          simp [Matrix.trace, Matrix.diag]
  have hZ : ∀ t : ℕ, 0 < t → Z4 W N N N t = ∑ i, H.eigenvalues i ^ t := by
    intro t ht
    rw [Z4_eq_wilsonZ W N N N t ht, TransfertFini.wilson_trace (slice3 N N N) W hw t]
    exact hmom t ht
  -- la plus grande valeur propre
  obtain ⟨i₀, _, hi₀⟩ := Finset.exists_max_image (Finset.univ : Finset (Lien3 N N N → G))
    H.eigenvalues Finset.univ_nonempty
  have hmax : ∀ i, H.eigenvalues i ≤ H.eigenvalues i₀ := fun i => hi₀ i (Finset.mem_univ i)
  have htr : 0 < (TransfertFini.wilsonT (slice3 N N N) W).trace :=
    Finset.sum_pos (fun x _ => Wilson.entry_pos (slice3 N N N) W hw x x) Finset.univ_nonempty
  have hone : (TransfertFini.wilsonT (slice3 N N N) W).trace = ∑ i, H.eigenvalues i := by
    simpa using hmom 1 (by decide)
  have hl : 0 < H.eigenvalues i₀ := by
    by_contra h
    push_neg at h
    have h' : ∑ i, H.eigenvalues i ≤ 0 := Finset.sum_nonpos (fun i _ => (hmax i).trans h)
    linarith
  have hl0 : H.eigenvalues i₀ ≠ 0 := hl.ne'
  -- la forme suite, rapports r_i = λ_i / λ₀ (i ≠ i₀)
  let r : {i // i ≠ i₀} → ℝ := fun i => H.eigenvalues i.1 / H.eigenvalues i₀
  have hr0 : ∀ i, 0 ≤ r i := fun i => div_nonneg (ha0 i.1) hl.le
  have hr1 : ∀ i, r i ≤ 1 := fun i => (div_le_one hl).mpr (hmax i.1)
  let s : ℕ → ℝ := fun d => ∑ i : {i // i ≠ i₀}, r i ^ d
  have hs0 : ∀ d, 0 ≤ s d := fun d => Finset.sum_nonneg (fun i _ => pow_nonneg (hr0 i) d)
  have hsplit : ∀ d : ℕ, ∑ i, H.eigenvalues i ^ d = H.eigenvalues i₀ ^ d * (1 + s d) := by
    intro d
    rw [Fintype.sum_eq_add_sum_subtype_ne (fun i => H.eigenvalues i ^ d) i₀, mul_add, mul_one,
      Finset.mul_sum]
    congr 1
    apply Finset.sum_congr rfl
    intro i _
    show H.eigenvalues i.1 ^ d = H.eigenvalues i₀ ^ d * (H.eigenvalues i.1 / H.eigenvalues i₀) ^ d
    rw [div_pow, mul_div_assoc', mul_comm, mul_div_assoc, div_self (pow_ne_zero d hl0), mul_one]
  have hrep : RepSeq3 (F4 W) N N N s (Real.log (H.eigenvalues i₀)) := by
    refine ⟨fun d _ => hs0 d, ?_, ?_, ?_⟩
    · intro d d' _ hdd'
      apply Finset.sum_le_sum
      intro i _
      exact pow_le_pow_of_le_one (hr0 i) (hr1 i) hdd'
    · intro d _
      show ∑ i, r i ^ (2 * d) ≤ (∑ i, r i ^ d) ^ 2
      calc
        ∑ i, r i ^ (2 * d) = ∑ i, r i ^ d * r i ^ d :=
          Finset.sum_congr rfl (fun i _ => by rw [two_mul, pow_add])
        _ ≤ ∑ i, r i ^ d * ∑ k, r k ^ d := by
          apply Finset.sum_le_sum
          intro i _
          exact mul_le_mul_of_nonneg_left
            (Finset.single_le_sum (f := fun k => r k ^ d) (fun k _ => pow_nonneg (hr0 k) d)
              (Finset.mem_univ i)) (pow_nonneg (hr0 i) d)
        _ = (∑ i, r i ^ d) ^ 2 := by rw [sq, Finset.sum_mul]
    · intro d hd
      have hd0 : 0 < d := by omega
      show Real.log (Z4 W N N N d) = (d : ℝ) * Real.log (H.eigenvalues i₀) + Real.log (1 + s d)
      have h1 : 0 < 1 + s d := by linarith [hs0 d]
      rw [hZ d hd0, hsplit d, Real.log_mul (pow_pos hl d).ne' h1.ne', Real.log_pow]
  -- the one-box theorem, then each ratio
  obtain ⟨j, _, _, hj3⟩ :=
    graine_une_boite_trou_Wilson W hw hc hi hg n hn H_une_boite N hN s _ hrep
  have hlev : ∀ i : {i // i ≠ i₀}, r i ^ (16 * n) ≤ 43 / 46 := by
    intro i
    by_contra hcon
    push_neg at hcon
    have hp' : (0 : ℝ) ≤ 43 / 46 := by norm_num
    have hlt : (43 / 46 : ℝ) ^ (2 ^ j) < (r i ^ (16 * n)) ^ (2 ^ j) :=
      pow_lt_pow_left₀ hcon hp' (by positivity)
    have hle : r i ^ (2 ^ j * (16 * n)) ≤ s (2 ^ j * (16 * n)) :=
      Finset.single_le_sum (f := fun k => r k ^ (2 ^ j * (16 * n)))
        (fun k _ => pow_nonneg (hr0 k) _) (Finset.mem_univ i)
    have e : r i ^ (2 ^ j * (16 * n)) = (r i ^ (16 * n)) ^ (2 ^ j) := by rw [pow_mul']
    rw [e] at hle
    linarith
  have hpw : ∀ i, i ≠ i₀ →
      H.eigenvalues i ^ (16 * n) ≤ (43 / 46) * H.eigenvalues i₀ ^ (16 * n) := by
    intro i hi
    have h := hlev ⟨i, hi⟩
    have e : r ⟨i, hi⟩ ^ (16 * n) = H.eigenvalues i ^ (16 * n) / H.eigenvalues i₀ ^ (16 * n) :=
      div_pow _ _ _
    rw [e, div_le_iff₀ (pow_pos hl _)] at h
    exact h
  refine ⟨i₀, hl, hmax, ?_, hpw, ?_⟩
  · intro i hi
    by_contra hge
    push_neg at hge
    have h1 := pow_le_pow_left₀ hl.le hge (16 * n)
    have h2 := hpw i hi
    have h3 : 0 < H.eigenvalues i₀ ^ (16 * n) := pow_pos hl _
    linarith
  · intro i hi hpos
    have h := hlev ⟨i, hi⟩
    have hr : 0 < r ⟨i, hi⟩ := div_pos hpos hl
    have h2 := Real.log_le_log (pow_pos hr _) h
    rw [Real.log_pow] at h2
    have h3 : Real.log (43 / 46 : ℝ) = - Real.log (46 / 43) := by
      rw [← Real.log_inv, inv_div]
    have h4 : Real.log (r ⟨i, hi⟩) = - Real.log (H.eigenvalues i₀ / H.eigenvalues i) := by
      rw [← Real.log_inv, inv_div]
    rw [h3, h4] at h2
    have hn0 : (0 : ℝ) < n := by exact_mod_cast (by omega : 0 < n)
    have h16 : (0 : ℝ) < 16 * n := by positivity
    rw [div_le_iff₀ h16]
    push_cast at h2
    linarith

/-- (E1.V, SU(2) fini) La même pour le poids de Wilson `exp (β · Re u)` sur un sous-groupe fini de `unitary ℍ`, β ≥ 0
    (pour toute instance d'égalité décidable sur G, par exemple l'instance classique). -/
theorem trou_transfert_SU2fini (β : ℝ) (hβ : 0 ≤ β)
    (G : Subgroup (unitary (Quaternion ℝ))) [Fintype G] [DecidableEq G]
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 (fun u : G => WilsonQuat.wilsonW β u)) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N)
    (H : (TransfertFini.wilsonT (slice3 N N N) (fun u : G => WilsonQuat.wilsonW β u)).IsHermitian) :
    ∃ i₀, 0 < H.eigenvalues i₀ ∧ (∀ i, H.eigenvalues i ≤ H.eigenvalues i₀) ∧
      (∀ i, i ≠ i₀ → H.eigenvalues i < H.eigenvalues i₀) ∧
      (∀ i, i ≠ i₀ → H.eigenvalues i ^ (16 * n) ≤ (43 / 46) * H.eigenvalues i₀ ^ (16 * n)) ∧
      (∀ i, i ≠ i₀ → 0 < H.eigenvalues i →
        Real.log (46 / 43) / (16 * n) ≤ Real.log (H.eigenvalues i₀ / H.eigenvalues i)) :=
  trou_transfert_Wilson (fun u : G => WilsonQuat.wilsonW β u)
    (fun u => WilsonQuat.wilsonW_pos β u)
    (fun g u => WilsonQuat.wilsonW_central β G g u)
    (fun u => WilsonQuat.wilsonW_inv β G u)
    (WilsonQuat.wilsonW_gram β hβ G)
    n hn H_une_boite N hN H

/-- (E1.opt) The factor is exactly the one given by the one-box theorem: a single level z = log(46/43)/(16 n) gives equality at each dyadic
    time D = 2^j·16n, e^(−D z) = (43/46)^(2^j). Level by level, nothing stronger than z ≥ log(46/43)/(16 n) follows from its conclusion. -/
theorem trou_explicite_optimal (n : ℕ) (hn : 0 < n) (j : ℕ) :
    Real.exp (-(((2 ^ j * (16 * n) : ℕ) : ℝ) * (Real.log (46 / 43) / (16 * n)))) = (43 / 46 : ℝ) ^ (2 ^ j) := by
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn
  have hne : (16 : ℝ) * n ≠ 0 := by positivity
  have h3 : Real.log (43 / 46 : ℝ) = - Real.log (46 / 43) := by
    rw [← Real.log_inv, inv_div]
  have e : -(((2 ^ j * (16 * n) : ℕ) : ℝ) * (Real.log (46 / 43) / (16 * n))) =
      ((2 ^ j : ℕ) : ℝ) * Real.log (43 / 46) := by
    rw [h3]
    push_cast
    calc -((2 : ℝ) ^ j * (16 * n) * (Real.log (46 / 43) / (16 * n)))
        = -((2 : ℝ) ^ j * Real.log (46 / 43) * (((16 : ℝ) * n) * ((16 : ℝ) * n)⁻¹)) := by ring
      _ = (2 : ℝ) ^ j * -Real.log (46 / 43) := by rw [mul_inv_cancel₀ hne, mul_one]; ring
  rw [e, Real.exp_nat_mul, Real.exp_log (by norm_num)]

end BoiteWilson

end

/-! ===== E2: the test quantity decreases in time on a fixed section (space `ColdBox`, no gauge theory) ===== -/
noncomputable section

open scoped BigOperators

namespace DureeMonotone

open ColdBox

variable {ι : Type*}

/-- (E2.1) Log-convexité de la somme spectrale (Hölder, sous la forme de la convexité de `exp`) :
    pour a, b > 0 et des poids μ, ν ≥ 0 de somme 1, log Sm(μ a + ν b) ≤ μ log Sm(a) + ν log Sm(b). -/
theorem log_Sm_convexe (m₀ : ℕ) (hm : 1 ≤ m₀) (z : ι → ℝ)
    (hsum : ∀ t : ℝ, 0 < t → Summable (w z t))
    {a b μ ν : ℝ} (ha : 0 < a) (hb : 0 < b) (hμ : 0 ≤ μ) (hν : 0 ≤ ν) (hμν : μ + ν = 1) :
    Real.log (Sm m₀ z (μ * a + ν * b)) ≤
      μ * Real.log (Sm m₀ z a) + ν * Real.log (Sm m₀ z b) := by
  have hA : 0 < Sm m₀ z a := lt_of_lt_of_le one_pos (one_le_Sm hm z a)
  have hB : 0 < Sm m₀ z b := lt_of_lt_of_le one_pos (one_le_Sm hm z b)
  have hab : 0 < μ * a + ν * b := by
    rcases eq_or_lt_of_le hμ with h0 | hpos
    · have hν1 : ν = 1 := by linarith
      rw [← h0, hν1]; linarith
    · have := mul_pos hpos ha
      nlinarith [mul_nonneg hν hb.le]
  set K := Real.exp (μ * Real.log (Sm m₀ z a) + ν * Real.log (Sm m₀ z b)) with hKdef
  have hK : 0 < K := Real.exp_pos _
  have hconv : ∀ u v : ℝ, Real.exp (μ * u + ν * v) ≤ μ * Real.exp u + ν * Real.exp v := by
    intro u v
    have h := convexOn_exp.2 (Set.mem_univ u) (Set.mem_univ v) hμ hν hμν
    simpa only [smul_eq_mul] using h
  -- terme excité j
  have hterm : ∀ j, w z (μ * a + ν * b) j ≤
      K * (μ * (w z a j / Sm m₀ z a) + ν * (w z b j / Sm m₀ z b)) := by
    intro j
    have h := hconv (-(a * z j) - Real.log (Sm m₀ z a)) (-(b * z j) - Real.log (Sm m₀ z b))
    have e1 : Real.exp (μ * (-(a * z j) - Real.log (Sm m₀ z a)) +
        ν * (-(b * z j) - Real.log (Sm m₀ z b))) = w z (μ * a + ν * b) j / K := by
      rw [eq_div_iff hK.ne', hKdef, ← Real.exp_add, w]
      congr 1
      ring
    have e2 : Real.exp (-(a * z j) - Real.log (Sm m₀ z a)) = w z a j / Sm m₀ z a := by
      rw [Real.exp_sub, Real.exp_log hA, w]
    have e3 : Real.exp (-(b * z j) - Real.log (Sm m₀ z b)) = w z b j / Sm m₀ z b := by
      rw [Real.exp_sub, Real.exp_log hB, w]
    rw [e1, e2, e3, div_le_iff₀ hK] at h
    linarith [h]
  -- terme du vide
  have hvac : (1 : ℝ) ≤ K * (μ * (1 / Sm m₀ z a) + ν * (1 / Sm m₀ z b)) := by
    have h := hconv (-Real.log (Sm m₀ z a)) (-Real.log (Sm m₀ z b))
    have e1 : Real.exp (μ * (-Real.log (Sm m₀ z a)) + ν * (-Real.log (Sm m₀ z b))) = 1 / K := by
      rw [eq_div_iff hK.ne', hKdef, ← Real.exp_add]
      have : μ * (-Real.log (Sm m₀ z a)) + ν * (-Real.log (Sm m₀ z b)) +
          (μ * Real.log (Sm m₀ z a) + ν * Real.log (Sm m₀ z b)) = 0 := by ring
      rw [this, Real.exp_zero]
    have e2 : Real.exp (-Real.log (Sm m₀ z a)) = 1 / Sm m₀ z a := by
      rw [Real.exp_neg, Real.exp_log hA, one_div]
    have e3 : Real.exp (-Real.log (Sm m₀ z b)) = 1 / Sm m₀ z b := by
      rw [Real.exp_neg, Real.exp_log hB, one_div]
    rw [e1, e2, e3, div_le_iff₀ hK] at h
    linarith [h]
  -- sommation
  have hHa := (hsum a ha).hasSum
  have hHb := (hsum b hb).hasSum
  have hHab := (hsum _ hab).hasSum
  have hHr : HasSum (fun j => K * (μ * (w z a j / Sm m₀ z a) + ν * (w z b j / Sm m₀ z b)))
      (K * (μ * ((∑' j, w z a j) / Sm m₀ z a) + ν * ((∑' j, w z b j) / Sm m₀ z b))) :=
    (((hHa.div_const (Sm m₀ z a)).mul_left μ).add
      ((hHb.div_const (Sm m₀ z b)).mul_left ν)).mul_left K
  have htsum := hasSum_le hterm hHab hHr
  have hm0 : (0 : ℝ) ≤ m₀ := Nat.cast_nonneg m₀
  have hfin : Sm m₀ z (μ * a + ν * b) ≤ K := by
    have eA : Sm m₀ z a = (m₀ : ℝ) + ∑' j, w z a j := rfl
    have eB : Sm m₀ z b = (m₀ : ℝ) + ∑' j, w z b j := rfl
    have hsplit : K * (μ * ((m₀ : ℝ) + ∑' j, w z a j) / Sm m₀ z a +
        ν * ((m₀ : ℝ) + ∑' j, w z b j) / Sm m₀ z b) = K := by
      rw [← eA, ← eB, mul_div_assoc, mul_div_assoc, div_self hA.ne', div_self hB.ne', mul_one,
        mul_one, hμν, mul_one]
    calc Sm m₀ z (μ * a + ν * b) = (m₀ : ℝ) + ∑' j, w z (μ * a + ν * b) j := rfl
      _ ≤ (m₀ : ℝ) * (K * (μ * (1 / Sm m₀ z a) + ν * (1 / Sm m₀ z b))) +
          K * (μ * ((∑' j, w z a j) / Sm m₀ z a) + ν * ((∑' j, w z b j) / Sm m₀ z b)) :=
        add_le_add (le_mul_of_one_le_right hm0 hvac) htsum
      _ = K * (μ * ((m₀ : ℝ) + ∑' j, w z a j) / Sm m₀ z a +
          ν * ((m₀ : ℝ) + ∑' j, w z b j) / Sm m₀ z b) := by ring
      _ = K := hsplit
  calc Real.log (Sm m₀ z (μ * a + ν * b)) ≤ Real.log K :=
        Real.log_le_log (lt_of_lt_of_le one_pos (one_le_Sm hm z _)) hfin
    _ = μ * Real.log (Sm m₀ z a) + ν * Real.log (Sm m₀ z b) := by
        rw [hKdef, Real.log_exp]

/-- (E2) Decrease in time: for a spectral sum S(t) = m₀ + Σ_j exp(−t z_j) (m₀ ≥ 1, finitely many levels or summable at every time t > 0; no
    sign is required for the z_j), q(t) = 2 log S(t) − log S(2t) is non-increasing on t > 0.
    Proof: f = log S is convex (Hölder); with α = t'/(2t' − t) and γ = 2(t' − t)/(2t' − t), t' = α t + (1 − α) 2t', 2t = γ t + (1 − γ) 2t' and
    2α + γ = 2, hence 2 f(t') + f(2t) ≤ 2 f(t) + f(2t'). -/
theorem qm_antitone (m₀ : ℕ) (hm : 1 ≤ m₀) (z : ι → ℝ)
    (hsum : ∀ t : ℝ, 0 < t → Summable (w z t))
    {t t' : ℝ} (ht : 0 < t) (htt : t ≤ t') :
    qm m₀ z t' ≤ qm m₀ z t := by
  have ht' : 0 < t' := lt_of_lt_of_le ht htt
  have h2t' : 0 < 2 * t' := by linarith
  have hD : 0 < 2 * t' - t := by linarith
  set α := t' / (2 * t' - t) with hα
  set γ := 2 * (t' - t) / (2 * t' - t) with hγ
  have hα0 : 0 ≤ α := div_nonneg ht'.le hD.le
  have hα1 : 0 ≤ 1 - α := by
    rw [hα, sub_nonneg, div_le_one hD]; linarith
  have hγ0 : 0 ≤ γ := div_nonneg (by linarith) hD.le
  have hγ1 : 0 ≤ 1 - γ := by
    rw [hγ, sub_nonneg, div_le_one hD]; linarith
  have hαD : α * (2 * t' - t) = t' := by rw [hα]; exact div_mul_cancel₀ t' hD.ne'
  have hγD : γ * (2 * t' - t) = 2 * (t' - t) := by rw [hγ]; exact div_mul_cancel₀ _ hD.ne'
  have eα : α * t + (1 - α) * (2 * t') = t' := by linear_combination (-1 : ℝ) * hαD
  have eγ : γ * t + (1 - γ) * (2 * t') = 2 * t := by linear_combination (-1 : ℝ) * hγD
  have hαγ : 2 * α + γ = 2 := by
    have h0 : (2 * α + γ - 2) * (2 * t' - t) = 0 := by linear_combination 2 * hαD + hγD
    rcases mul_eq_zero.mp h0 with h | h
    · linarith
    · exact absurd h hD.ne'
  have h1 := log_Sm_convexe m₀ hm z hsum ht h2t' hα0 hα1 (by ring : α + (1 - α) = 1)
  have h2 := log_Sm_convexe m₀ hm z hsum ht h2t' hγ0 hγ1 (by ring : γ + (1 - γ) = 1)
  rw [eα] at h1
  rw [eγ] at h2
  have key : 2 * Real.log (Sm m₀ z t') + Real.log (Sm m₀ z (2 * t)) ≤
      2 * Real.log (Sm m₀ z t) + Real.log (Sm m₀ z (2 * t')) := by
    calc 2 * Real.log (Sm m₀ z t') + Real.log (Sm m₀ z (2 * t))
        ≤ 2 * (α * Real.log (Sm m₀ z t) + (1 - α) * Real.log (Sm m₀ z (2 * t'))) +
          (γ * Real.log (Sm m₀ z t) + (1 - γ) * Real.log (Sm m₀ z (2 * t'))) := by linarith
      _ = (2 * α + γ) * Real.log (Sm m₀ z t) +
          (3 - (2 * α + γ)) * Real.log (Sm m₀ z (2 * t')) := by ring
      _ = 2 * Real.log (Sm m₀ z t) + Real.log (Sm m₀ z (2 * t')) := by rw [hαγ]; ring
  unfold qm
  linarith [key]

/-- (E2, m₀ = 1) La même pour `ColdBox.q` (vide simple). -/
theorem q_antitone (z : ι → ℝ) (hsum : ∀ t : ℝ, 0 < t → Summable (w z t))
    {t t' : ℝ} (ht : 0 < t) (htt : t ≤ t') :
    q z t' ≤ q z t := by
  simpa only [qm_one] using qm_antitone 1 le_rfl z hsum ht htt

/-- (E2, spectre fini) Niveaux en nombre fini : la sommabilité est automatique. -/
theorem qm_antitone_fini {κ : Type*} [Fintype κ] (m₀ : ℕ) (hm : 1 ≤ m₀) (z : κ → ℝ)
    {t t' : ℝ} (ht : 0 < t) (htt : t ≤ t') :
    qm m₀ z t' ≤ qm m₀ z t :=
  qm_antitone m₀ hm z (fun _ _ => (hasSum_fintype _).summable) ht htt

/-- (E2, contre-exemple 1) Version fausse : sans la positivité des poids spectraux (positivité par réflexion), la graine peut croître.
    Un seul niveau ζ = log 2 de poids c = −1/2 (S(t) = 1 − 2^(−t)/2 > 0 pour t > 0) :
    S(1) = 3/4, S(2) = 7/8, S(4) = 31/32, donc q(1) = log(9/14) < q(2) = log(49/62). -/
theorem mutant_poids_signe :
    ¬ ∀ (c ζ : ℝ), 0 < ζ → (∀ t : ℝ, 0 < t → 0 < 1 + c * Real.exp (-(t * ζ))) →
      ∀ t t' : ℝ, 0 < t → t ≤ t' →
        2 * Real.log (1 + c * Real.exp (-(t' * ζ))) - Real.log (1 + c * Real.exp (-((2 * t') * ζ)))
          ≤ 2 * Real.log (1 + c * Real.exp (-(t * ζ))) - Real.log (1 + c * Real.exp (-((2 * t) * ζ))) := by
  intro h
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hpos : ∀ t : ℝ, 0 < t → 0 < 1 + (-1 / 2) * Real.exp (-(t * Real.log 2)) := by
    intro t ht
    have : Real.exp (-(t * Real.log 2)) < 1 := by
      have h' := Real.exp_lt_exp.mpr (show -(t * Real.log 2) < 0 by nlinarith [mul_pos ht hlog2])
      rwa [Real.exp_zero] at h'
    linarith
  have h12 := h (-1 / 2) (Real.log 2) hlog2 hpos 1 2 one_pos (by norm_num)
  have E : ∀ k : ℕ, Real.exp (-((k : ℝ) * Real.log 2)) = (1 / 2 : ℝ) ^ k := by
    intro k
    rw [Real.exp_neg, Real.exp_nat_mul, Real.exp_log (by norm_num : (0:ℝ) < 2), one_div, inv_pow]
  have e1 : Real.exp (-((1 : ℝ) * Real.log 2)) = 1 / 2 := by
    have := E 1; rw [Nat.cast_one, pow_one] at this; exact this
  have e2 : Real.exp (-((2 : ℝ) * Real.log 2)) = 1 / 4 := by
    have := E 2; rw [Nat.cast_ofNat] at this; rw [this]; norm_num
  have e2' : Real.exp (-((2 * 1 : ℝ) * Real.log 2)) = 1 / 4 := by rw [mul_one]; exact e2
  have e4 : Real.exp (-((2 * 2 : ℝ) * Real.log 2)) = 1 / 16 := by
    have := E 4; rw [Nat.cast_ofNat] at this
    rw [show (2 * 2 : ℝ) = 4 by norm_num, this]; norm_num
  rw [e1, e2, e2', e4] at h12
  have v1 : (1 : ℝ) + -1 / 2 * (1 / 2) = 3 / 4 := by norm_num
  have v2 : (1 : ℝ) + -1 / 2 * (1 / 4) = 7 / 8 := by norm_num
  have v4 : (1 : ℝ) + -1 / 2 * (1 / 16) = 31 / 32 := by norm_num
  rw [v1, v2, v4] at h12
  have eL : 2 * Real.log (7 / 8 : ℝ) - Real.log (31 / 32) = Real.log (49 / 62) := by
    rw [show (49 / 62 : ℝ) = (7 / 8) ^ 2 / (31 / 32) by norm_num,
      Real.log_div (by norm_num : ((7 : ℝ) / 8) ^ 2 ≠ 0) (by norm_num : (31 / 32 : ℝ) ≠ 0), Real.log_pow]
    push_cast; ring
  have eR : 2 * Real.log (3 / 4 : ℝ) - Real.log (7 / 8) = Real.log (9 / 14) := by
    rw [show (9 / 14 : ℝ) = (3 / 4) ^ 2 / (7 / 8) by norm_num,
      Real.log_div (by norm_num : ((3 : ℝ) / 4) ^ 2 ≠ 0) (by norm_num : (7 / 8 : ℝ) ≠ 0), Real.log_pow]
    push_cast; ring
  rw [eL, eR] at h12
  have hlt : Real.log (9 / 14 : ℝ) < Real.log (49 / 62) :=
    Real.log_lt_log (by norm_num) (by norm_num)
  linarith

/-- (E2, contre-exemple 2) Version fausse : l'hypothèse t > 0 ne peut pas être retirée
    (un niveau z = 1 : S(t) = 1 + e^(−t), q(t) = log(1 + 1/cosh t) est paire) : q(−1) < q(0). -/
theorem mutant_temps_negatif :
    ¬ (∀ t t' : ℝ, t ≤ t' → q (fun _ : Unit => (1 : ℝ)) t' ≤ q (fun _ : Unit => (1 : ℝ)) t) := by
  intro h
  have hS : ∀ d : ℝ, S (fun _ : Unit => (1 : ℝ)) d = 1 + Real.exp (-d) := by
    intro d
    simp only [S, w, mul_one, tsum_fintype, Finset.univ_unique, Finset.sum_singleton]
  have h0 := h (-1) 0 (by norm_num)
  unfold q at h0
  simp only [hS] at h0
  have a1 : Real.exp (-(0 : ℝ)) = 1 := by rw [neg_zero, Real.exp_zero]
  have a2 : Real.exp (-(2 * 0 : ℝ)) = 1 := by rw [mul_zero, neg_zero, Real.exp_zero]
  have a3 : Real.exp (-(-1 : ℝ)) = Real.exp 1 := by rw [neg_neg]
  have a4 : Real.exp (-(2 * -1 : ℝ)) = Real.exp 1 ^ 2 := by
    rw [show (-(2 * -1 : ℝ)) = ((2 : ℕ) : ℝ) * 1 by norm_num, Real.exp_nat_mul]
  rw [a1, a2, a3, a4] at h0
  have hepos : 0 < Real.exp 1 := Real.exp_pos 1
  have he1 : (1 : ℝ) < Real.exp 1 := by
    have h' := Real.exp_lt_exp.mpr (one_pos : (0 : ℝ) < 1)
    rwa [Real.exp_zero] at h'
  have hlog : Real.log ((1 + Real.exp 1) ^ 2 / (1 + Real.exp 1 ^ 2)) < Real.log 2 := by
    apply Real.log_lt_log (by positivity)
    rw [div_lt_iff₀ (by positivity)]
    nlinarith
  rw [Real.log_div (by positivity) (by positivity), Real.log_pow] at hlog
  have e11 : (1 : ℝ) + 1 = 2 := by norm_num
  rw [e11] at h0
  push_cast at hlog
  linarith

end DureeMonotone

end

/-! ===== E2 (continued): corollary for the Wilson box on a fixed section (integer times) ===== -/
noncomputable section

open scoped BigOperators Matrix

namespace BoiteWilson

open SeuilOptimal Maitre

/-- (E2.W0) Sur une section a×b×c en représentation spectrale, la graine Q au temps t ≥ 1 est le q des niveaux. -/
theorem Q_eq_q_spectre {G : Type*} [Group G] [Fintype G] (W : G → ℝ) (a b c : ℕ)
    (l : ℝ) (hl : 0 < l) (m : ℕ) (z : Fin m → ℝ)
    (hZ : ∀ t : ℕ, 0 < t → Z4 W a b c t = l ^ t * ColdBox.S z (t : ℝ))
    (t : ℕ) (ht : 0 < t) :
    Q (F4 W) a b c t = ColdBox.q z (t : ℝ) := by
  have hS : ∀ d : ℝ, 0 < ColdBox.S z d := fun d =>
    lt_of_lt_of_le one_pos (le_add_of_nonneg_right (tsum_nonneg (fun j => (Real.exp_pos _).le)))
  unfold Q F4 ColdBox.q
  rw [hZ t ht, hZ (2 * t) (by omega), Real.log_mul (pow_pos hl t).ne' (hS (t : ℝ)).ne',
    Real.log_mul (pow_pos hl (2 * t)).ne' (hS ((2 * t : ℕ) : ℝ)).ne', Real.log_pow, Real.log_pow]
  push_cast
  ring

/-- (E2.W) Boîte de Wilson à section fixée a×b×c (groupe fini, poids positif, central, de Gram) :
    la graine Q(t) = 2 log Z(a,b,c,t) − log Z(a,b,c,2t) décroît avec la durée entière t ≥ 1. -/
theorem graine_decroit_duree_Wilson {G : Type*} [Group G] [Fintype G] (W : G → ℝ)
    (hw : ∀ u, 0 < W u) (hc : Wilson.Central W)
    (hg : ∃ B : Matrix G G ℝ, ∀ u v, W (u * v⁻¹) = ∑ r, B u r * B v r)
    (a b c : ℕ) {t t' : ℕ} (ht : 0 < t) (htt : t ≤ t') :
    Q (F4 W) a b c t' ≤ Q (F4 W) a b c t := by
  classical
  obtain ⟨l, hl, m, z, _, hZ⟩ := spectre_simple_Z4 W hw hc hg a b c
  rw [Q_eq_q_spectre W a b c l hl m z hZ t' (by omega), Q_eq_q_spectre W a b c l hl m z hZ t ht]
  exact DureeMonotone.q_antitone z (fun _ _ => (hasSum_fintype _).summable)
    (by exact_mod_cast ht) (by exact_mod_cast htt)

/-- (E2, SU(2) fini) La même pour le poids de Wilson `exp (β · Re u)` sur un sous-groupe fini de `unitary ℍ`, β ≥ 0. -/
theorem graine_decroit_duree_SU2fini (β : ℝ) (hβ : 0 ≤ β)
    (G : Subgroup (unitary (Quaternion ℝ))) [Fintype G]
    (a b c : ℕ) {t t' : ℕ} (ht : 0 < t) (htt : t ≤ t') :
    Q (F4 (fun u : G => WilsonQuat.wilsonW β u)) a b c t' ≤
      Q (F4 (fun u : G => WilsonQuat.wilsonW β u)) a b c t := by
  classical
  exact graine_decroit_duree_Wilson (fun u : G => WilsonQuat.wilsonW β u)
    (fun u => WilsonQuat.wilsonW_pos β u) (fun g u => WilsonQuat.wilsonW_central β G g u)
    (WilsonQuat.wilsonW_gram β hβ G) a b c ht htt

end BoiteWilson

end

/-! ===== E4: the test on one box at very strong coupling, for finite subgroups (a crude bound) =====
From e^(−β) ≤ exp(β · Re u) ≤ e^β (|Re u| ≤ 1) one gets Q(a,b,c,d) ≤ 24·abcd·β, hence a₃(n) = Q((2n)³, n) ≤ 192 n⁴ β ≤ 1/46 as soon as
192 n⁴ β ≤ 1/46 (n = 3: β ≤ 1/715392). This is only an explicit example in which the hypotheses hold. -/
noncomputable section

open scoped BigOperators Matrix

namespace BoiteWilson

open SeuilOptimal Maitre

/-- La partie réelle d'un quaternion unitaire est dans [−1, 1]. -/
theorem re_unitaire (g : unitary (Quaternion ℝ)) :
    -1 ≤ (g : Quaternion ℝ).re ∧ (g : Quaternion ℝ).re ≤ 1 := by
  have h := congrArg (fun q : Quaternion ℝ => q.re) (Unitary.coe_star_mul_self g)
  have h1 : (1 : Quaternion ℝ).re = 1 := rfl
  simp only [Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
    Quaternion.imK_star] at h
  rw [h1] at h
  constructor
  · nlinarith [sq_nonneg ((g : Quaternion ℝ).imI), sq_nonneg ((g : Quaternion ℝ).imJ),
      sq_nonneg ((g : Quaternion ℝ).imK), sq_nonneg ((g : Quaternion ℝ).re + 1)]
  · nlinarith [sq_nonneg ((g : Quaternion ℝ).imI), sq_nonneg ((g : Quaternion ℝ).imJ),
      sq_nonneg ((g : Quaternion ℝ).imK), sq_nonneg ((g : Quaternion ℝ).re - 1)]

/-- e^(−β) ≤ wilsonW β g ≤ e^β pour β ≥ 0. -/
theorem wilsonW_bornes (β : ℝ) (hβ : 0 ≤ β) (g : unitary (Quaternion ℝ)) :
    Real.exp (-β) ≤ WilsonQuat.wilsonW β g ∧ WilsonQuat.wilsonW β g ≤ Real.exp β := by
  obtain ⟨h1, h2⟩ := re_unitaire g
  unfold WilsonQuat.wilsonW
  constructor
  · exact Real.exp_le_exp.mpr (by nlinarith)
  · exact Real.exp_le_exp.mpr (by nlinarith)

/-- (E4.1) Encadrement grossier : si e^(−β) ≤ W ≤ e^β, alors |G|^(4V) e^(−β·6V) ≤ Z4 ≤ |G|^(4V) e^(β·6V), V = a b c d
    (4V liens, 6V plaquettes). -/
theorem Z4_encadrement {G : Type*} [Group G] [Fintype G] (W : G → ℝ) (β : ℝ)
    (hlo : ∀ g, Real.exp (-β) ≤ W g) (hhi : ∀ g, W g ≤ Real.exp β) (a b c d : ℕ) :
    (Fintype.card G : ℝ) ^ (4 * (a * b * c * d)) * Real.exp (-β) ^ (6 * (a * b * c * d)) ≤ Z4 W a b c d ∧
      Z4 W a b c d ≤ (Fintype.card G : ℝ) ^ (4 * (a * b * c * d)) * Real.exp β ^ (6 * (a * b * c * d)) := by
  have hP : Fintype.card (Plan 4) = 6 := by decide
  have hL : Fintype.card (Lien4 a b c d) = 4 * (a * b * c * d) := by
    simp only [Lien4, Site4, Fintype.card_prod, Fintype.card_fin]; ring
  have hF : Fintype.card (Face4 a b c d) = 6 * (a * b * c * d) := by
    simp only [Face4, Site4, Fintype.card_prod, Fintype.card_fin, hP]; ring
  have hC : Fintype.card (Config4 G a b c d) = Fintype.card G ^ (4 * (a * b * c * d)) := by
    show Fintype.card (Lien4 a b c d → G) = _
    rw [Fintype.card_fun, hL]
  have hW0 : ∀ g, 0 ≤ W g := fun g => le_trans (Real.exp_pos _).le (hlo g)
  have hsomme : ∀ c0 : ℝ, ∑ _U : Config4 G a b c d, c0 =
      (Fintype.card G : ℝ) ^ (4 * (a * b * c * d)) * c0 := by
    intro c0
    rw [Finset.sum_const, Finset.card_univ, hC, nsmul_eq_mul]
    push_cast
    ring
  have hprod : ∀ c0 : ℝ, ∏ _p : Face4 a b c d, c0 = c0 ^ (6 * (a * b * c * d)) := by
    intro c0
    rw [Finset.prod_const, Finset.card_univ, hF]
  unfold Z4 poids4
  constructor
  · rw [← hprod, ← hsomme]
    apply Finset.sum_le_sum
    intro U _
    first
    | exact Finset.prod_le_prod₀ (fun _ _ => (Real.exp_pos _).le) (fun p _ => hlo _)
    | exact Finset.prod_le_prod (fun _ _ => (Real.exp_pos _).le) (fun p _ => hlo _)
  · rw [← hprod, ← hsomme]
    apply Finset.sum_le_sum
    intro U _
    first
    | exact Finset.prod_le_prod₀ (fun _ _ => hW0 _) (fun p _ => hhi _)
    | exact Finset.prod_le_prod (fun _ _ => hW0 _) (fun p _ => hhi _)

/-- (E4.2) Q(a,b,c,d) ≤ 24·abcd·β sous e^(−β) ≤ W ≤ e^β. -/
theorem Q_fort_couplage {G : Type*} [Group G] [Fintype G] (W : G → ℝ) (β : ℝ)
    (hlo : ∀ g, Real.exp (-β) ≤ W g) (hhi : ∀ g, W g ≤ Real.exp β) (a b c d : ℕ) :
    Q (F4 W) a b c d ≤ 24 * ((a * b * c * d : ℕ) : ℝ) * β := by
  have hCpos : (0 : ℝ) < Fintype.card G := by exact_mod_cast Fintype.card_pos
  obtain ⟨hlo1, hup1⟩ := Z4_encadrement W β hlo hhi a b c d
  obtain ⟨hlo2, _⟩ := Z4_encadrement W β hlo hhi a b c (2 * d)
  have hZ1 : 0 < Z4 W a b c d := lt_of_lt_of_le (by positivity) hlo1
  have h1 : Real.log (Z4 W a b c d) ≤ ((4 * (a * b * c * d) : ℕ) : ℝ) * Real.log (Fintype.card G) +
      ((6 * (a * b * c * d) : ℕ) : ℝ) * β := by
    calc Real.log (Z4 W a b c d)
        ≤ Real.log ((Fintype.card G : ℝ) ^ (4 * (a * b * c * d)) * Real.exp β ^ (6 * (a * b * c * d))) :=
          Real.log_le_log hZ1 hup1
      _ = _ := by
          rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_pow, Real.log_exp]
  have h2 : ((4 * (a * b * c * (2 * d)) : ℕ) : ℝ) * Real.log (Fintype.card G) -
      ((6 * (a * b * c * (2 * d)) : ℕ) : ℝ) * β ≤ Real.log (Z4 W a b c (2 * d)) := by
    calc ((4 * (a * b * c * (2 * d)) : ℕ) : ℝ) * Real.log (Fintype.card G) -
          ((6 * (a * b * c * (2 * d)) : ℕ) : ℝ) * β
        = Real.log ((Fintype.card G : ℝ) ^ (4 * (a * b * c * (2 * d))) *
            Real.exp (-β) ^ (6 * (a * b * c * (2 * d)))) := by
          rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_pow, Real.log_exp]
          ring
      _ ≤ Real.log (Z4 W a b c (2 * d)) := Real.log_le_log (by positivity) hlo2
  unfold Q F4
  push_cast at h1 h2 ⊢
  linarith

/-- (E4.3) The test on one box holds at very strong coupling, for every finite subgroup of SU(2): if β ≥ 0 and 192 n⁴ β ≤ 1/46, then
    `H_une_boite` holds (a₃(n) ≤ 1/46). -/
theorem H_une_boite_fort_couplage (β : ℝ) (hβ : 0 ≤ β)
    (G : Subgroup (unitary (Quaternion ℝ))) [Fintype G]
    (n : ℕ) (hβn : 192 * (n : ℝ) ^ 4 * β ≤ 1 / 46) :
    Q (F4 (fun u : G => WilsonQuat.wilsonW β u)) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46 := by
  have hb := Q_fort_couplage (fun u : G => WilsonQuat.wilsonW β u) β
    (fun g => (wilsonW_bornes β hβ g).1) (fun g => (wilsonW_bornes β hβ g).2) (2 * n) (2 * n) (2 * n) n
  calc Q (F4 (fun u : G => WilsonQuat.wilsonW β u)) (2 * n) (2 * n) (2 * n) n
      ≤ 24 * (((2 * n) * (2 * n) * (2 * n) * n : ℕ) : ℝ) * β := hb
    _ = 192 * (n : ℝ) ^ 4 * β := by push_cast; ring
    _ ≤ 1 / 46 := hβn

/-- (E4.4) Explicit gap at very strong coupling (192 n⁴ β ≤ 1/46, n ≥ 3, N ≥ 16 n): for every finite subgroup of SU(2), the conclusion of
    `trou_explicite_SU2fini`. -/
theorem trou_fort_couplage_SU2fini (β : ℝ) (hβ : 0 ≤ β)
    (G : Subgroup (unitary (Quaternion ℝ))) [Fintype G]
    (n : ℕ) (hn : 3 ≤ n) (hβn : 192 * (n : ℝ) ^ 4 * β ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ l : ℝ, 0 < l ∧ ∃ m : ℕ, ∃ z : Fin m → ℝ, (∀ k, 0 < z k) ∧
      (∀ t : ℕ, 0 < t → Z4 (fun u : G => WilsonQuat.wilsonW β u) N N N t = l ^ t * ColdBox.S z (t : ℝ)) ∧
      (∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
        ∑ k, Real.exp (-(((2 ^ j * (16 * n) : ℕ) : ℝ) * z k)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) ∧
        ∀ k, (2 : ℝ) ^ j * Real.log (46 / 43) ≤ ((2 ^ j * (16 * n) : ℕ) : ℝ) * z k) ∧
      ∀ k, Real.log (46 / 43) / (16 * n) ≤ z k :=
  trou_explicite_SU2fini β hβ G n hn (H_une_boite_fort_couplage β hβ G n hβn) N hN

end BoiteWilson

end

/-! ===== E3: the binary tetrahedral group 2T (24 Hurwitz units) inside the unit quaternions ===== -/
noncomputable section

namespace Tetraedral

/-- Coordonnées DOUBLÉES (2 re, 2 imI, 2 imJ, 2 imK) d'un quaternion. -/
abbrev Q4 := ℤ × ℤ × ℤ × ℤ

/-- Les 24 unités de Hurwitz ±1, ±i, ±j, ±k, (±1 ± i ± j ± k)/2, en coordonnées doublées. -/
def liste24 : List Q4 :=
  [(2, 0, 0, 0), (-2, 0, 0, 0), (0, 2, 0, 0), (0, -2, 0, 0),
   (0, 0, 2, 0), (0, 0, -2, 0), (0, 0, 0, 2), (0, 0, 0, -2),
   (1, 1, 1, 1), (1, 1, 1, -1), (1, 1, -1, 1), (1, 1, -1, -1),
   (1, -1, 1, 1), (1, -1, 1, -1), (1, -1, -1, 1), (1, -1, -1, -1),
   (-1, 1, 1, 1), (-1, 1, 1, -1), (-1, 1, -1, 1), (-1, 1, -1, -1),
   (-1, -1, 1, 1), (-1, -1, 1, -1), (-1, -1, -1, 1), (-1, -1, -1, -1)]

/-- Produit de Hamilton des coordonnées doublées (le produit des quaternions vaut le quart de ce vecteur). -/
def prod4 (x y : Q4) : Q4 :=
  (x.1 * y.1 - x.2.1 * y.2.1 - x.2.2.1 * y.2.2.1 - x.2.2.2 * y.2.2.2,
   x.1 * y.2.1 + x.2.1 * y.1 + x.2.2.1 * y.2.2.2 - x.2.2.2 * y.2.2.1,
   x.1 * y.2.2.1 - x.2.1 * y.2.2.2 + x.2.2.1 * y.1 + x.2.2.2 * y.2.1,
   x.1 * y.2.2.2 + x.2.1 * y.2.2.1 - x.2.2.1 * y.2.1 + x.2.2.2 * y.1)

def moitie (x : Q4) : Q4 := (x.1 / 2, x.2.1 / 2, x.2.2.1 / 2, x.2.2.2 / 2)

def double (x : Q4) : Q4 := (2 * x.1, 2 * x.2.1, 2 * x.2.2.1, 2 * x.2.2.2)

def conj4 (x : Q4) : Q4 := (x.1, -x.2.1, -x.2.2.1, -x.2.2.2)

def norme4 (x : Q4) : ℤ := x.1 * x.1 + x.2.1 * x.2.1 + x.2.2.1 * x.2.2.1 + x.2.2.2 * x.2.2.2

/-- Vérification finie (calcul exact sur ℤ, réduit par le noyau, 576 produits) : la liste est stable par produit. -/
theorem verif_produit : ∀ x ∈ liste24, ∀ y ∈ liste24,
    double (moitie (prod4 x y)) = prod4 x y ∧ moitie (prod4 x y) ∈ liste24 := by
  decide

theorem verif_conj : ∀ x ∈ liste24, conj4 x ∈ liste24 := by
  decide

theorem verif_norme : ∀ x ∈ liste24, norme4 x = 4 := by
  decide

theorem verif_nodup : liste24.Nodup := by
  decide

theorem verif_long : liste24.length = 24 := rfl

/-- Le quaternion réel de coordonnées doublées x. -/
def toQ (x : Q4) : Quaternion ℝ :=
  ⟨(x.1 : ℝ) / 2, (x.2.1 : ℝ) / 2, (x.2.2.1 : ℝ) / 2, (x.2.2.2 : ℝ) / 2⟩

@[simp] theorem toQ_re (x : Q4) : (toQ x).re = (x.1 : ℝ) / 2 := rfl
@[simp] theorem toQ_imI (x : Q4) : (toQ x).imI = (x.2.1 : ℝ) / 2 := rfl
@[simp] theorem toQ_imJ (x : Q4) : (toQ x).imJ = (x.2.2.1 : ℝ) / 2 := rfl
@[simp] theorem toQ_imK (x : Q4) : (toQ x).imK = (x.2.2.2 : ℝ) / 2 := rfl

theorem toQ_mul (x y h : Q4) (hd : double h = prod4 x y) : toQ x * toQ y = toQ h := by
  obtain ⟨a, b, c, d⟩ := x
  obtain ⟨a', b', c', d'⟩ := y
  obtain ⟨p, q, r, s⟩ := h
  simp only [double, prod4, Prod.mk.injEq] at hd
  obtain ⟨h1, h2, h3, h4⟩ := hd
  have r1 : (2 : ℝ) * p = a * a' - b * b' - c * c' - d * d' := by exact_mod_cast h1
  have r2 : (2 : ℝ) * q = a * b' + b * a' + c * d' - d * c' := by exact_mod_cast h2
  have r3 : (2 : ℝ) * r = a * c' - b * d' + c * a' + d * b' := by exact_mod_cast h3
  have r4 : (2 : ℝ) * s = a * d' + b * c' - c * b' + d * a' := by exact_mod_cast h4
  ext
  · simp only [Quaternion.re_mul, toQ_re, toQ_imI, toQ_imJ, toQ_imK]; linear_combination r1 / (-4)
  · simp only [Quaternion.imI_mul, toQ_re, toQ_imI, toQ_imJ, toQ_imK]; linear_combination r2 / (-4)
  · simp only [Quaternion.imJ_mul, toQ_re, toQ_imI, toQ_imJ, toQ_imK]; linear_combination r3 / (-4)
  · simp only [Quaternion.imK_mul, toQ_re, toQ_imI, toQ_imJ, toQ_imK]; linear_combination r4 / (-4)

theorem star_toQ (x : Q4) : star (toQ x) = toQ (conj4 x) := by
  obtain ⟨a, b, c, d⟩ := x
  ext <;> simp [conj4, neg_div]

theorem toQ_unitaire (x : Q4) (hx : norme4 x = 4) : toQ x ∈ unitary (Quaternion ℝ) := by
  obtain ⟨a, b, c, d⟩ := x
  simp only [norme4] at hx
  have hr : (a : ℝ) * a + b * b + c * c + d * d = 4 := by exact_mod_cast hx
  have h1 : star (toQ (a, b, c, d)) * toQ (a, b, c, d) = 1 := by
    ext
    · show _ = (1 : ℝ)
      simp only [Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
        Quaternion.imK_star, toQ_re, toQ_imI, toQ_imJ, toQ_imK]
      linear_combination hr / 4
    · show _ = (0 : ℝ)
      simp only [Quaternion.imI_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
        Quaternion.imK_star, toQ_re, toQ_imI, toQ_imJ, toQ_imK]
      ring
    · show _ = (0 : ℝ)
      simp only [Quaternion.imJ_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
        Quaternion.imK_star, toQ_re, toQ_imI, toQ_imJ, toQ_imK]
      ring
    · show _ = (0 : ℝ)
      simp only [Quaternion.imK_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
        Quaternion.imK_star, toQ_re, toQ_imI, toQ_imJ, toQ_imK]
      ring
  have h2 : toQ (a, b, c, d) * star (toQ (a, b, c, d)) = 1 := by
    ext
    · show _ = (1 : ℝ)
      simp only [Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
        Quaternion.imK_star, toQ_re, toQ_imI, toQ_imJ, toQ_imK]
      linear_combination hr / 4
    · show _ = (0 : ℝ)
      simp only [Quaternion.imI_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
        Quaternion.imK_star, toQ_re, toQ_imI, toQ_imJ, toQ_imK]
      ring
    · show _ = (0 : ℝ)
      simp only [Quaternion.imJ_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
        Quaternion.imK_star, toQ_re, toQ_imI, toQ_imJ, toQ_imK]
      ring
    · show _ = (0 : ℝ)
      simp only [Quaternion.imK_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
        Quaternion.imK_star, toQ_re, toQ_imI, toQ_imJ, toQ_imK]
      ring
  exact ⟨h1, h2⟩

theorem toQ_injective : Function.Injective toQ := by
  intro x y hxy
  obtain ⟨a, b, c, d⟩ := x
  obtain ⟨a', b', c', d'⟩ := y
  have h1 := congrArg (fun q : Quaternion ℝ => q.re) hxy
  have h2 := congrArg (fun q : Quaternion ℝ => q.imI) hxy
  have h3 := congrArg (fun q : Quaternion ℝ => q.imJ) hxy
  have h4 := congrArg (fun q : Quaternion ℝ => q.imK) hxy
  simp only [toQ_re, toQ_imI, toQ_imJ, toQ_imK] at h1 h2 h3 h4
  have e1 : a = a' := by
    have : (a : ℝ) = a' := by linarith
    exact_mod_cast this
  have e2 : b = b' := by
    have : (b : ℝ) = b' := by linarith
    exact_mod_cast this
  have e3 : c = c' := by
    have : (c : ℝ) = c' := by linarith
    exact_mod_cast this
  have e4 : d = d' := by
    have : (d : ℝ) = d' := by linarith
    exact_mod_cast this
  rw [e1, e2, e3, e4]

/-- LE GROUPE BINAIRE TÉTRAÉDRAL 2T ⊂ SU(2) = unitary ℍ : les 24 unités de Hurwitz. -/
def T24 : Subgroup (unitary (Quaternion ℝ)) where
  carrier := {u | ∃ x ∈ liste24, (u : Quaternion ℝ) = toQ x}
  one_mem' := by
    refine ⟨(2, 0, 0, 0), by decide, ?_⟩
    ext
    · show (1 : ℝ) = ((2 : ℤ) : ℝ) / 2
      norm_num
    · show (0 : ℝ) = ((0 : ℤ) : ℝ) / 2
      norm_num
    · show (0 : ℝ) = ((0 : ℤ) : ℝ) / 2
      norm_num
    · show (0 : ℝ) = ((0 : ℤ) : ℝ) / 2
      norm_num
  mul_mem' := by
    rintro u v ⟨x, hx, hux⟩ ⟨y, hy, hvy⟩
    obtain ⟨hd, hmem⟩ := verif_produit x hx y hy
    refine ⟨moitie (prod4 x y), hmem, ?_⟩
    show (u : Quaternion ℝ) * (v : Quaternion ℝ) = _
    rw [hux, hvy]
    exact toQ_mul x y _ hd
  inv_mem' := by
    rintro u ⟨x, hx, hux⟩
    refine ⟨conj4 x, verif_conj x hx, ?_⟩
    show star (u : Quaternion ℝ) = _
    rw [hux, star_toQ]

theorem mem_T24 (u : unitary (Quaternion ℝ)) :
    u ∈ T24 ↔ ∃ x ∈ liste24, (u : Quaternion ℝ) = toQ x := Iff.rfl

/-- L'élément unitaire de coordonnées doublées x (le neutre si x n'est pas de norme 4). -/
def toU (x : Q4) : unitary (Quaternion ℝ) :=
  if h : norme4 x = 4 then ⟨toQ x, toQ_unitaire x h⟩ else 1

theorem coe_toU (x : Q4) (hx : x ∈ liste24) :
    ((toU x : unitary (Quaternion ℝ)) : Quaternion ℝ) = toQ x := by
  unfold toU
  rw [dif_pos (verif_norme x hx)]

open Classical in
/-- Les 24 éléments, comme ensemble fini de quaternions unitaires. -/
def fin24 : Finset (unitary (Quaternion ℝ)) := liste24.toFinset.image toU

theorem mem_fin24 (u : unitary (Quaternion ℝ)) : u ∈ fin24 ↔ u ∈ T24 := by
  classical
  unfold fin24
  rw [Finset.mem_image, mem_T24]
  constructor
  · rintro ⟨x, hx, rfl⟩
    rw [List.mem_toFinset] at hx
    exact ⟨x, hx, coe_toU x hx⟩
  · rintro ⟨x, hx, hu⟩
    refine ⟨x, List.mem_toFinset.mpr hx, ?_⟩
    apply Subtype.ext
    rw [coe_toU x hx, hu]

instance instFintypeT24 : Fintype T24 := Fintype.subtype fin24 mem_fin24

/-- (E3) 2T a exactement 24 éléments. -/
theorem card_T24 : Fintype.card T24 = 24 := by
  classical
  rw [Fintype.card_of_subtype fin24 mem_fin24]
  unfold fin24
  rw [Finset.card_image_of_injOn, List.toFinset_card_of_nodup verif_nodup, verif_long]
  intro x hx y hy hxy
  rw [Finset.mem_coe, List.mem_toFinset] at hx hy
  apply toQ_injective
  rw [← coe_toU x hx, ← coe_toU y hy, hxy]

open SeuilOptimal Maitre BoiteWilson

/-- (E3) The one-box theorem for the Wilson weight on the binary tetrahedral group 2T (24 elements), β ≥ 0: the remaining hypotheses are
    β ≥ 0, n ≥ 3, `H_une_boite`, N ≥ 16 n and `hrep`. -/
theorem graine_une_boite_trou_tetraedral (β : ℝ) (hβ : 0 ≤ β)
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 (fun u : T24 => WilsonQuat.wilsonW β u)) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N)
    (s : ℕ → ℝ) (L : ℝ) (hrep : RepSeq3 (F4 (fun u : T24 => WilsonQuat.wilsonW β u)) N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      s (2 ^ j * (16 * n)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) :=
  graine_une_boite_trou_SU2fini β hβ T24 n hn H_une_boite N hN s L hrep

/-- (E3, corollaire de E1) Trou explicite canonique pour 2T, sans `hrep` : hypothèses β ≥ 0, n ≥ 3, `H_une_boite`, N ≥ 16 n. -/
theorem trou_explicite_tetraedral (β : ℝ) (hβ : 0 ≤ β)
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 (fun u : T24 => WilsonQuat.wilsonW β u)) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ l : ℝ, 0 < l ∧ ∃ m : ℕ, ∃ z : Fin m → ℝ, (∀ k, 0 < z k) ∧
      (∀ t : ℕ, 0 < t → Z4 (fun u : T24 => WilsonQuat.wilsonW β u) N N N t = l ^ t * ColdBox.S z (t : ℝ)) ∧
      (∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
        ∑ k, Real.exp (-(((2 ^ j * (16 * n) : ℕ) : ℝ) * z k)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) ∧
        ∀ k, (2 : ℝ) ^ j * Real.log (46 / 43) ≤ ((2 ^ j * (16 * n) : ℕ) : ℝ) * z k) ∧
      ∀ k, Real.log (46 / 43) / (16 * n) ≤ z k :=
  trou_explicite_SU2fini β hβ T24 n hn H_une_boite N hN

/-- (E3, corollaire de E2) Pour 2T, à section fixée, la graine décroît avec la durée entière t ≥ 1. -/
theorem graine_decroit_duree_tetraedral (β : ℝ) (hβ : 0 ≤ β)
    (a b c : ℕ) {t t' : ℕ} (ht : 0 < t) (htt : t ≤ t') :
    Q (F4 (fun u : T24 => WilsonQuat.wilsonW β u)) a b c t' ≤
      Q (F4 (fun u : T24 => WilsonQuat.wilsonW β u)) a b c t :=
  graine_decroit_duree_SU2fini β hβ T24 a b c ht htt

/-- (E3, corollaire de E1.V) Pour 2T : sous `H_une_boite`, valeurs propres du transfert de la section N³. -/
theorem trou_transfert_tetraedral (β : ℝ) (hβ : 0 ≤ β) [DecidableEq T24]
    (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (F4 (fun u : T24 => WilsonQuat.wilsonW β u)) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N)
    (H : (TransfertFini.wilsonT (slice3 N N N) (fun u : T24 => WilsonQuat.wilsonW β u)).IsHermitian) :
    ∃ i₀, 0 < H.eigenvalues i₀ ∧ (∀ i, H.eigenvalues i ≤ H.eigenvalues i₀) ∧
      (∀ i, i ≠ i₀ → H.eigenvalues i < H.eigenvalues i₀) ∧
      (∀ i, i ≠ i₀ → H.eigenvalues i ^ (16 * n) ≤ (43 / 46) * H.eigenvalues i₀ ^ (16 * n)) ∧
      (∀ i, i ≠ i₀ → 0 < H.eigenvalues i →
        Real.log (46 / 43) / (16 * n) ≤ Real.log (H.eigenvalues i₀ / H.eigenvalues i)) :=
  trou_transfert_SU2fini β hβ T24 n hn H_une_boite N hN H

/-- (E3 + E4) Example: for 2T, 0 ≤ β ≤ 1/715392 (= 1/(46·192·3⁴)) and every section N³ with N ≥ 48, the transfer matrix has a simple leading
    eigenvalue and every other eigenvalue satisfies λ^48 ≤ (43/46)·λ₀^48; for λ > 0, log(λ₀/λ) ≥ log(46/43)/48 (lattice units). -/
theorem trou_fort_couplage_tetraedral (β : ℝ) (hβ : 0 ≤ β) (hβ' : β ≤ 1 / 715392) [DecidableEq T24]
    (N : ℕ) (hN : 48 ≤ N)
    (H : (TransfertFini.wilsonT (slice3 N N N) (fun u : T24 => WilsonQuat.wilsonW β u)).IsHermitian) :
    ∃ i₀, 0 < H.eigenvalues i₀ ∧ (∀ i, H.eigenvalues i ≤ H.eigenvalues i₀) ∧
      (∀ i, i ≠ i₀ → H.eigenvalues i < H.eigenvalues i₀) ∧
      (∀ i, i ≠ i₀ → H.eigenvalues i ^ 48 ≤ (43 / 46) * H.eigenvalues i₀ ^ 48) ∧
      (∀ i, i ≠ i₀ → 0 < H.eigenvalues i →
        Real.log (46 / 43) / 48 ≤ Real.log (H.eigenvalues i₀ / H.eigenvalues i)) := by
  have hβn : 192 * ((3 : ℕ) : ℝ) ^ 4 * β ≤ 1 / 46 := by
    push_cast
    linarith
  have h := trou_transfert_SU2fini β hβ T24 3 le_rfl
    (H_une_boite_fort_couplage β hβ T24 3 hβn) N hN H
  have e3 : (16 * 3 : ℕ) = 48 := by norm_num
  have e' : (16 : ℝ) * ((3 : ℕ) : ℝ) = 48 := by norm_num
  rw [e3, e'] at h
  exact h

end Tetraedral

end


-- ===== Part: summable excited weights =====
section
/-! The one-box theorem with SUMMABLE excited weights (index ℕ instead of a finite type). The three definitions of `SeuilOptimal` are copied from
the parts above; the one-box theorem for functions F is taken as a hypothesis (`MaitreUneBoite`) and supplied further down. -/

namespace ChaineHaar

open SeuilOptimal

def MaitreUneBoite : Prop :=
  ∀ (F : ℕ → ℕ → ℕ → ℕ → ℝ),
    (∀ a b c d, F a b c d = F b a c d) →
    (∀ a b c d, F a b c d = F a c b d) →
    (∀ a b c d, F a b c d = F a b d c) →
    HypSeq3 F → ∀ n : ℕ, 3 ≤ n →
    Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46 →
    ∀ N : ℕ, 16 * n ≤ N → ∀ (s : ℕ → ℝ) (L : ℝ), RepSeq3 F N N N s L →
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      s (2 ^ j * (16 * n)) ≤ (43 / 46 : ℝ) ^ (2 ^ j)

namespace Sommable

def RepPoids (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c : ℕ) (l : ℝ) (r : ℕ → ℝ) : Prop :=
  0 < l ∧ (∀ k, 0 ≤ r k) ∧ (∀ k, r k ≤ 1) ∧ Summable (fun k => r k ^ 3) ∧
    ∀ d : ℕ, 3 ≤ d → F a b c d = (d : ℝ) * Real.log l + Real.log (1 + ∑' k, r k ^ d)

def HypPoids (F : ℕ → ℕ → ℕ → ℕ → ℝ) : Prop :=
  ∀ a b c : ℕ, 3 ≤ a → 3 ≤ b → 3 ≤ c → ∃ (l : ℝ) (r : ℕ → ℝ), RepPoids F a b c l r

private theorem poids_pow_antitone {x : ℝ} (h0 : 0 ≤ x) (h1 : x ≤ 1)
    {p q : ℕ} (hpq : p ≤ q) : x ^ q ≤ x ^ p := by
  have ht : x ^ (q - p) ≤ 1 := by
    first
    | exact pow_le_one₀ h0 h1
    | exact pow_le_one₀ h0 h1 (q - p)
    | exact pow_le_one h0 h1
    | exact pow_le_one h0 h1 (q - p)
  calc
    x ^ q = x ^ (p + (q - p)) :=
      congrArg (fun e : ℕ => x ^ e) (by omega)
    _ = x ^ p * x ^ (q - p) := pow_add x p (q - p)
    _ ≤ x ^ p * 1 := mul_le_mul_of_nonneg_left ht (pow_nonneg h0 p)
    _ = x ^ p := mul_one _

private theorem poids_tsum_mono {f g : ℕ → ℝ} (hf : Summable f) (hg : Summable g)
    (hle : ∀ k, f k ≤ g k) : (∑' k, f k) ≤ ∑' k, g k := by
  first
  | exact Summable.tsum_le_tsum hle hf hg
  | exact hf.tsum_le_tsum hle hg
  | exact hf.tsum_le_tsum hg hle
  | exact tsum_le_tsum hle hf hg

private theorem poids_le_tsum {f : ℕ → ℝ} (hf : Summable f)
    (h0 : ∀ k, 0 ≤ f k) (k : ℕ) : f k ≤ ∑' i, f i := by
  first
  | exact hf.le_tsum k (fun i _ => h0 i)
  | exact hf.le_tsum k h0
  | exact Summable.le_tsum k (fun i _ => h0 i) hf
  | exact le_tsum k (fun i _ => h0 i) hf
  | simpa only [Finset.sum_singleton] using
      hf.sum_le_tsum ({k} : Finset ℕ) (fun i _ => h0 i)

theorem summable_pow_of_cube {r : ℕ → ℝ} (h0 : ∀ k, 0 ≤ r k) (h1 : ∀ k, r k ≤ 1)
    (hs : Summable (fun k => r k ^ 3)) (d : ℕ) (hd : 3 ≤ d) :
    Summable (fun k => r k ^ d) := by
  exact Summable.of_nonneg_of_le (fun k => pow_nonneg (h0 k) d)
    (fun k => poids_pow_antitone (h0 k) (h1 k) hd) hs

theorem repSeq3_of_repPoids {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {l : ℝ} {r : ℕ → ℝ}
    (h : RepPoids F a b c l r) :
    RepSeq3 F a b c (fun d => ∑' k, r k ^ d) (Real.log l) := by
  unfold RepPoids at h
  obtain ⟨_hl, h0, h1, hs, hF⟩ := h
  unfold RepSeq3
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro d _hd
    exact tsum_nonneg (fun k => pow_nonneg (h0 k) d)
  · intro d d' hd hdd'
    have hd' : 3 ≤ d' := hd.trans hdd'
    refine poids_tsum_mono (summable_pow_of_cube h0 h1 hs d' hd')
      (summable_pow_of_cube h0 h1 hs d hd) ?_
    intro k
    first
    | exact pow_le_pow_of_le_one (h0 k) (h1 k) hdd'
    | exact poids_pow_antitone (h0 k) (h1 k) hdd'
  · intro d hd
    let S : ℝ := ∑' k, r k ^ d
    change (∑' k, r k ^ (2 * d)) ≤ S ^ 2
    have hSd : Summable (fun k => r k ^ d) := summable_pow_of_cube h0 h1 hs d hd
    have hS2d : Summable (fun k => r k ^ (2 * d)) :=
      summable_pow_of_cube h0 h1 hs (2 * d) (by omega)
    have hmul : HasSum (fun k => r k ^ d * S) (S * S) :=
      hSd.hasSum.mul_right S
    calc
      (∑' k, r k ^ (2 * d)) ≤ ∑' k, r k ^ d * S := by
        refine poids_tsum_mono hS2d hmul.summable ?_
        intro k
        have hk : r k ^ d ≤ S := poids_le_tsum hSd (fun i => pow_nonneg (h0 i) d) k
        change r k ^ (2 * d) ≤ r k ^ d * S
        rw [Nat.mul_comm 2 d, pow_mul, pow_two]
        exact mul_le_mul_of_nonneg_left hk (pow_nonneg (h0 k) d)
      _ = S * S := hmul.tsum_eq
      _ = S ^ 2 := (pow_two S).symm
  · exact hF

theorem hypSeq3_of_hypPoids {F : ℕ → ℕ → ℕ → ℕ → ℝ} (h : HypPoids F) : HypSeq3 F := by
  unfold HypSeq3
  unfold HypPoids at h
  intro a b c ha hb hc
  obtain ⟨l, r, hrep⟩ := h a b c ha hb hc
  exact ⟨(fun d => ∑' k, r k ^ d), Real.log l, repSeq3_of_repPoids hrep⟩

theorem lecture_poids (r : ℕ → ℝ) (h0 : ∀ k, 0 ≤ r k) (m j : ℕ)
    (hs : Summable (fun k => r k ^ (2 ^ j * m)))
    (hb : ∑' k, r k ^ (2 ^ j * m) ≤ (43 / 46 : ℝ) ^ (2 ^ j)) :
    ∀ k, r k ^ m ≤ 43 / 46 := by
  intro k
  by_contra hnle
  have hk : (43 / 46 : ℝ) < r k ^ m := lt_of_not_ge hnle
  have hq : (0 : ℝ) ≤ 43 / 46 := by norm_num
  have hj : 0 < (2 : ℕ) ^ j := by positivity
  have hlt : (43 / 46 : ℝ) ^ (2 ^ j) < (r k ^ m) ^ (2 ^ j) := by
    first
    | exact pow_lt_pow_left₀ hk hq (ne_of_gt hj)
    | exact pow_lt_pow_left₀ hq hk (ne_of_gt hj)
    | exact pow_lt_pow_left₀ hk hq hj
    | exact pow_lt_pow_left₀ hq hk hj
  have hpow : (r k ^ m) ^ (2 ^ j) = r k ^ (2 ^ j * m) := by
    rw [Nat.mul_comm (2 ^ j) m, pow_mul]
  rw [hpow] at hlt
  have hterm : r k ^ (2 ^ j * m) ≤ ∑' i, r i ^ (2 ^ j * m) :=
    poids_le_tsum hs (fun i => pow_nonneg (h0 i) _) k
  exact (not_lt_of_ge (hterm.trans hb)) hlt

theorem graine_une_boite_trou_poids (hM : MaitreUneBoite) (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypPoids F) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (l : ℝ) (r : ℕ → ℝ) (hrep : RepPoids F N N N l r) :
    (∀ k, r k ^ (16 * n) ≤ 43 / 46) ∧
      ∀ k, 0 < r k → Real.log (46 / 43) / (16 * n) ≤ -Real.log (r k) := by
  have hF' : HypSeq3 F := hypSeq3_of_hypPoids hF
  let s : ℕ → ℝ := fun d => ∑' k, r k ^ d
  let L : ℝ := Real.log l
  have hrep' : RepSeq3 F N N N s L := repSeq3_of_repPoids hrep
  unfold MaitreUneBoite at hM
  obtain ⟨j, _hj₁, _hj₂, hj⟩ :=
    hM F hs12 hs23 hs34 hF' n hn H_une_boite N hN s L hrep'
  change (∑' k, r k ^ (2 ^ j * (16 * n))) ≤ (43 / 46 : ℝ) ^ (2 ^ j) at hj
  unfold RepPoids at hrep
  obtain ⟨_hl, h0, h1, hs, _hval⟩ := hrep
  have hjpos : 0 < (2 : ℕ) ^ j := by positivity
  have hd : 3 ≤ 2 ^ j * (16 * n) := by
    calc
      3 ≤ 16 * n := by omega
      _ = 1 * (16 * n) := (one_mul _).symm
      _ ≤ 2 ^ j * (16 * n) :=
        Nat.mul_le_mul_right (16 * n) (show 1 ≤ (2 : ℕ) ^ j by omega)
  have hsum : Summable (fun k => r k ^ (2 ^ j * (16 * n))) :=
    summable_pow_of_cube h0 h1 hs _ hd
  have hall : ∀ k, r k ^ (16 * n) ≤ 43 / 46 :=
    lecture_poids r h0 (16 * n) j hsum hj
  refine ⟨hall, ?_⟩
  intro k hk
  have hlog := Real.log_le_log (pow_pos hk (16 * n)) (hall k)
  rw [Real.log_pow] at hlog
  push_cast at hlog
  have hrev : Real.log (46 / 43 : ℝ) = -Real.log (43 / 46 : ℝ) := by
    rw [Real.log_div (by norm_num : (46 : ℝ) ≠ 0) (by norm_num : (43 : ℝ) ≠ 0),
      Real.log_div (by norm_num : (43 : ℝ) ≠ 0) (by norm_num : (46 : ℝ) ≠ 0)]
    ring
  have hnR : 0 < (n : ℝ) := by
    exact_mod_cast (show 0 < n by omega)
  have hden : 0 < (16 : ℝ) * (n : ℝ) := mul_pos (by norm_num) hnR
  try push_cast
  apply (div_le_iff₀ hden).2
  rw [hrev]
  calc
    -Real.log (43 / 46 : ℝ) ≤ -((16 : ℝ) * (n : ℝ) * Real.log (r k)) :=
      neg_le_neg hlog
    _ = -Real.log (r k) * (16 * (n : ℝ)) := by ring

end Sommable

end ChaineHaar

end

-- ===== Part: powers of eigenvalues =====
section
/-! Passage from a representation by powers of eigenvalues, Z(d) = Σ' μ_k^d, to relative weights, Z(d) = l^d (1 + Σ' r_k^d), with l the largest
eigenvalue and r_k ∈ [0, 1]. The leading eigenvalue is not assumed to be simple. -/

namespace ChaineHaar

namespace Sommable

def RepPuissances (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c : ℕ) (μ : ℕ → ℝ) : Prop :=
  (∀ k, 0 ≤ μ k) ∧ Summable (fun k => μ k ^ 3) ∧ (∃ k, 0 < μ k) ∧
    ∀ d : ℕ, 3 ≤ d → F a b c d = Real.log (∑' k, μ k ^ d)

def HypPuissances (F : ℕ → ℕ → ℕ → ℕ → ℝ) : Prop :=
  ∀ a b c : ℕ, 3 ≤ a → 3 ≤ b → 3 ≤ c → ∃ μ : ℕ → ℝ, RepPuissances F a b c μ

theorem exists_max_of_summable {μ : ℕ → ℝ} (h0 : ∀ k, 0 ≤ μ k)
    (hs : Summable (fun k => μ k ^ 3)) (hpos : ∃ k, 0 < μ k) :
    ∃ k₀ : ℕ, 0 < μ k₀ ∧ ∀ k, μ k ≤ μ k₀ := by
  obtain ⟨k₁, hk₁⟩ := hpos
  have ht : Filter.Tendsto (fun k : ℕ => μ k ^ 3) Filter.atTop (nhds (0 : ℝ)) :=
    hs.tendsto_atTop_zero
  obtain ⟨K, hK⟩ :=
    Filter.eventually_atTop.1 ((tendsto_order.1 ht).2 _ (pow_pos hk₁ 3))
  have htail (k : ℕ) (hk : K ≤ k) : μ k < μ k₁ := by
    by_contra! hle
    first
    | exact (not_le_of_gt (hK k hk)) (pow_le_pow_left₀ hk₁.le hle 3)
    | have hp := mul_nonneg (sub_nonneg.mpr hle)
        (add_nonneg (add_nonneg (sq_nonneg (μ k))
          (mul_nonneg (h0 k) hk₁.le)) (sq_nonneg (μ k₁)))
      nlinarith only [hp, hK k hk]
  let s : Finset ℕ := Finset.range (max K (k₁ + 1))
  have hk₁s : k₁ ∈ s :=
    Finset.mem_range.2 (lt_of_lt_of_le (Nat.lt_succ_self k₁) (le_max_right K (k₁ + 1)))
  obtain ⟨k₀, _, hmax⟩ := Finset.exists_max_image s μ ⟨k₁, hk₁s⟩
  have hk₁le : μ k₁ ≤ μ k₀ := hmax k₁ hk₁s
  refine ⟨k₀, lt_of_lt_of_le hk₁ hk₁le, ?_⟩
  intro k
  by_cases hk : k < max K (k₁ + 1)
  · exact hmax k (Finset.mem_range.2 hk)
  · have hKk : K ≤ k := (le_max_left K (k₁ + 1)).trans (le_of_not_gt hk)
    exact (htail k hKk).le.trans hk₁le

theorem repPoids_of_repPuissances {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {μ : ℕ → ℝ}
    (h : RepPuissances F a b c μ) :
    ∃ k₀ : ℕ, 0 < μ k₀ ∧ (∀ k, μ k ≤ μ k₀) ∧
      RepPoids F a b c (μ k₀) (fun k => if k = k₀ then 0 else μ k / μ k₀) := by
  unfold RepPuissances at h
  obtain ⟨hμ, hs, hpos, hF⟩ := h
  obtain ⟨k₀, hl, hmax⟩ := exists_max_of_summable hμ hs hpos
  let r : ℕ → ℝ := fun k => if k = k₀ then 0 else μ k / μ k₀
  refine ⟨k₀, hl, hmax, ?_⟩
  change RepPoids F a b c (μ k₀) r
  have hr₀ (k : ℕ) : 0 ≤ r k := by
    by_cases hk : k = k₀
    · simp [r, hk]
    · simpa only [r, if_neg hk] using div_nonneg (hμ k) hl.le
  have hr₁ (k : ℕ) : r k ≤ 1 := by
    by_cases hk : k = k₀
    · simp [r, hk]
    · simp only [r, if_neg hk]
      apply (div_le_iff₀ hl).2
      simpa only [one_mul] using hmax k
  have hsDiv : Summable (fun k : ℕ => μ k ^ 3 / μ k₀ ^ 3) := by
    first
    | exact hs.div_const _
    | simpa only [div_eq_mul_inv] using hs.mul_right ((μ k₀ ^ 3)⁻¹)
  have hrs : Summable (fun k : ℕ => r k ^ 3) := by
    refine _root_.Summable.of_nonneg_of_le (fun k => pow_nonneg (hr₀ k) 3) ?_ hsDiv
    intro k
    by_cases hk : k = k₀
    · simp only [r, if_pos hk, zero_pow (by decide : (3 : ℕ) ≠ 0)]
      exact div_nonneg (pow_nonneg (hμ k) 3) (pow_nonneg hl.le 3)
    · simp [r, hk, div_pow]
  unfold RepPoids
  refine ⟨hl, hr₀, hr₁, hrs, ?_⟩
  intro d hd
  have hd₀ : d ≠ 0 := by omega
  have hsd : Summable (fun k : ℕ => μ k ^ d) := by
    refine _root_.Summable.of_nonneg_of_le (fun k => pow_nonneg (hμ k) d) ?_
      (hs.mul_left (μ k₀ ^ (d - 3)))
    intro k
    calc
      μ k ^ d = μ k ^ (d - 3) * μ k ^ 3 := by
        rw [← pow_add, Nat.sub_add_cancel hd]
      _ ≤ μ k₀ ^ (d - 3) * μ k ^ 3 := by
        refine mul_le_mul_of_nonneg_right ?_ (pow_nonneg (hμ k) 3)
        first
        | exact pow_le_pow_left₀ (hμ k) (hmax k) _
        | gcongr
  let g : ℕ → ℝ := fun k => if k = k₀ then 0 else μ k ^ d
  have hg : Summable g := by
    refine _root_.Summable.of_nonneg_of_le ?_ ?_ hsd
    · intro k
      by_cases hk : k = k₀
      · simp [g, hk]
      · simpa only [g, if_neg hk] using pow_nonneg (hμ k) d
    · intro k
      by_cases hk : k = k₀
      · simpa only [g, if_pos hk] using pow_nonneg (hμ k) d
      · simp [g, hk]
  have hsplit : (∑' k : ℕ, μ k ^ d) = μ k₀ ^ d + ∑' k, g k := by
    first
    | simpa only [g] using hsd.tsum_eq_add_tsum_ite k₀
    | simpa only [g, eq_comm, add_comm] using hsd.tsum_eq_add_tsum_ite k₀
    | let u : ℕ → ℝ := fun k => if k = k₀ then μ k₀ ^ d else 0
      have hu : HasSum u (μ k₀ ^ d) := by
        first
        | simpa only [u, eq_comm] using hasSum_ite_eq k₀ (μ k₀ ^ d)
        | simpa only [u, eq_comm] using hasSum_ite_eq k₀ (fun _ : ℕ => μ k₀ ^ d)
      have hpoint (k : ℕ) : μ k ^ d = u k + g k := by
        by_cases hk : k = k₀ <;> simp [u, g, hk]
      exact (tsum_congr hpoint).trans (hu.add hg.hasSum).tsum_eq
  have hterm (k : ℕ) : r k ^ d = g k / μ k₀ ^ d := by
    by_cases hk : k = k₀
    · simp [r, g, hk, zero_pow hd₀]
    · simp [r, g, hk, div_pow]
  have hratio : (∑' k : ℕ, r k ^ d) = (∑' k : ℕ, g k) / μ k₀ ^ d := by
    calc
      (∑' k : ℕ, r k ^ d) = ∑' k : ℕ, g k / μ k₀ ^ d := tsum_congr hterm
      _ = (∑' k : ℕ, g k) / μ k₀ ^ d := by
        first
        | exact (hg.hasSum.div_const _).tsum_eq
        | simpa only [tsum_div_const]
  have hp : μ k₀ ^ d ≠ 0 := ne_of_gt (pow_pos hl d)
  have hfactor : (∑' k : ℕ, μ k ^ d) =
      μ k₀ ^ d * (1 + ∑' k : ℕ, r k ^ d) := by
    rw [hsplit, hratio, mul_add, mul_one]
    first
    | rw [mul_comm (μ k₀ ^ d), div_mul_cancel₀ _ hp]
    | field_simp [hp] <;> ring
  have hsum₀ : 0 ≤ ∑' k : ℕ, r k ^ d :=
    tsum_nonneg (fun k => pow_nonneg (hr₀ k) d)
  have hsumpos : 0 < 1 + ∑' k : ℕ, r k ^ d :=
    add_pos_of_pos_of_nonneg zero_lt_one hsum₀
  rw [hF d hd, hfactor, Real.log_mul hp (ne_of_gt hsumpos), Real.log_pow] <;> ring

theorem hypPoids_of_hypPuissances {F : ℕ → ℕ → ℕ → ℕ → ℝ} (h : HypPuissances F) :
    HypPoids F := by
  unfold HypPoids
  unfold HypPuissances at h
  intro a b c ha hb hc
  obtain ⟨μ, hμ⟩ := h a b c ha hb hc
  obtain ⟨k₀, _, _, hr⟩ := repPoids_of_repPuissances hμ
  exact ⟨μ k₀, (fun k => if k = k₀ then 0 else μ k / μ k₀), hr⟩

end Sommable

end ChaineHaar

end

-- ===== Part: even sizes and even times =====
section
/-! The one-box theorem at EVEN sizes, fed by three trace facts at even times (Hilbert–Schmidt form: no spectral theorem, no trace class, no
positivity, no simple leading eigenvalue). With `G a b c d = F (2a) (2b) (2c) (2d)`, the one-box theorem (hypothesis `MaitreUneBoite`) is applied
to `G`. The definitions of `SeuilOptimal` and `MaitreUneBoite` are copied. -/

namespace ChaineHaar

open SeuilOptimal

namespace Pair

def doubleTailles (F : ℕ → ℕ → ℕ → ℕ → ℝ) : ℕ → ℕ → ℕ → ℕ → ℝ :=
  fun a b c d => F (2 * a) (2 * b) (2 * c) (2 * d)
/- ATTRIBUTION: interface modelled on `PowerFacts` of `MassGap/DoublingPower.lean` (Sessford, Apache-2.0), modified. -/
def FaitsPairs (A : ℕ → ℝ) (lam : ℝ) : Prop :=
  0 < lam ∧ ∀ j : ℕ, 3 ≤ j →
    lam ^ (2 * j) ≤ A (2 * j) ∧
    A (2 * (j + 1)) ≤ lam ^ 2 * A (2 * j) ∧
    A (2 * (2 * j)) ≤ lam ^ (2 * (2 * j)) * (1 + (A (2 * j) / lam ^ (2 * j) - 1) ^ 2)

def HypPairs (F : ℕ → ℕ → ℕ → ℕ → ℝ) : Prop :=
  ∀ a b c : ℕ, 3 ≤ a → 3 ≤ b → 3 ≤ c → ∃ (A : ℕ → ℝ) (lam : ℝ), FaitsPairs A lam ∧
    ∀ j : ℕ, 3 ≤ j → F (2 * a) (2 * b) (2 * c) (2 * j) = Real.log (A (2 * j))

theorem repSeq3_of_faitsPairs {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {A : ℕ → ℝ} {lam : ℝ}
    (h : FaitsPairs A lam)
    (hA : ∀ j : ℕ, 3 ≤ j → F (2 * a) (2 * b) (2 * c) (2 * j) = Real.log (A (2 * j))) :
    RepSeq3 (doubleTailles F) a b c (fun d => A (2 * d) / lam ^ (2 * d) - 1) (2 * Real.log lam) := by
  unfold FaitsPairs at h
  rcases h with ⟨hlam, hf⟩
  have hp (j : ℕ) : 0 < lam ^ (2 * j) := pow_pos hlam _
  have hstep (j : ℕ) (hj : 3 ≤ j) :
      A (2 * (j + 1)) / lam ^ (2 * (j + 1)) - 1 ≤
        A (2 * j) / lam ^ (2 * j) - 1 := by
    have he : lam ^ (2 * (j + 1)) = lam ^ 2 * lam ^ (2 * j) := by
      rw [Nat.mul_add, Nat.mul_one, pow_add, mul_comm (lam ^ (2 * j)) (lam ^ 2)]
    apply sub_le_sub_right
    rw [he]
    apply (div_le_div_iff₀ (mul_pos (pow_pos hlam 2) (hp j)) (hp j)).2
    calc
      A (2 * (j + 1)) * lam ^ (2 * j) ≤
          (lam ^ 2 * A (2 * j)) * lam ^ (2 * j) :=
        mul_le_mul_of_nonneg_right (hf j hj).2.1 (hp j).le
      _ = A (2 * j) * (lam ^ 2 * lam ^ (2 * j)) := by ring
  unfold RepSeq3
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro d hd
    apply sub_nonneg.mpr
    apply (le_div_iff₀ (hp d)).2
    simpa only [one_mul] using (hf d hd).1
  · intro d d' hd hdd'
    induction hdd' with
    | refl => exact le_rfl
    | step hdk ih => exact le_trans (hstep _ (le_trans hd hdk)) ih
  · intro d hd
    have hdiv :
        A (2 * (2 * d)) / lam ^ (2 * (2 * d)) ≤
          1 + (A (2 * d) / lam ^ (2 * d) - 1) ^ 2 := by
      apply (div_le_iff₀ (hp (2 * d))).2
      calc
        A (2 * (2 * d)) ≤
            lam ^ (2 * (2 * d)) * (1 + (A (2 * d) / lam ^ (2 * d) - 1) ^ 2) :=
          (hf d hd).2.2
        _ = (1 + (A (2 * d) / lam ^ (2 * d) - 1) ^ 2) * lam ^ (2 * (2 * d)) :=
          mul_comm _ _
    apply (sub_le_iff_le_add).2
    simpa only [add_comm] using hdiv
  · intro d hd
    change F (2 * a) (2 * b) (2 * c) (2 * d) =
      (d : ℝ) * (2 * Real.log lam) +
        Real.log (1 + (A (2 * d) / lam ^ (2 * d) - 1))
    have hpos : 0 < A (2 * d) := lt_of_lt_of_le (hp d) (hf d hd).1
    have harg : 1 + (A (2 * d) / lam ^ (2 * d) - 1) = A (2 * d) / lam ^ (2 * d) := by
      ring
    rw [hA d hd, harg, Real.log_div (ne_of_gt hpos) (ne_of_gt (hp d)), Real.log_pow]
    push_cast
    ring

theorem hypSeq3_doubleTailles {F : ℕ → ℕ → ℕ → ℕ → ℝ} (h : HypPairs F) :
    HypSeq3 (doubleTailles F) := by
  unfold HypPairs at h
  unfold HypSeq3
  intro a b c ha hb hc
  rcases h a b c ha hb hc with ⟨A, lam, hfa, hA⟩
  exact ⟨fun d => A (2 * d) / lam ^ (2 * d) - 1,
    2 * Real.log lam, repSeq3_of_faitsPairs hfa hA⟩

theorem Q_doubleTailles (F : ℕ → ℕ → ℕ → ℕ → ℝ) (n : ℕ) :
    Q (doubleTailles F) (2 * n) (2 * n) (2 * n) n =
      Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) := by
  rfl

theorem graine_une_boite_trou_pair (hM : MaitreUneBoite) (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypPairs F) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (A : ℕ → ℝ) (lam : ℝ) (hfa : FaitsPairs A lam)
    (hA : ∀ j : ℕ, 3 ≤ j → F (2 * N) (2 * N) (2 * N) (2 * j) = Real.log (A (2 * j))) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      A (2 * (2 ^ j * (16 * n))) / lam ^ (2 * (2 ^ j * (16 * n))) - 1 ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  have hseed : Q (doubleTailles F) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46 := by
    rw [Q_doubleTailles]
    exact H_une_boite
  unfold MaitreUneBoite at hM
  exact hM (doubleTailles F)
    (fun a b c d => hs12 (2 * a) (2 * b) (2 * c) (2 * d))
    (fun a b c d => hs23 (2 * a) (2 * b) (2 * c) (2 * d))
    (fun a b c d => hs34 (2 * a) (2 * b) (2 * c) (2 * d))
    (hypSeq3_doubleTailles hF) n hn hseed N hN
    (fun d => A (2 * d) / lam ^ (2 * d) - 1) (2 * Real.log lam)
    (repSeq3_of_faitsPairs hfa hA)

end Pair

end ChaineHaar

end

-- ===== Part: corollaries =====
section
namespace ChaineHaar

open SeuilOptimal

namespace Sommable

theorem graine_une_boite_trou_puissances (hM : MaitreUneBoite) (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypPuissances F) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (μ : ℕ → ℝ) (hrep : RepPuissances F N N N μ) :
    ∃ k₀ : ℕ, 0 < μ k₀ ∧ (∀ k, μ k ≤ μ k₀) ∧
      (∀ k, k ≠ k₀ → μ k ^ (16 * n) ≤ 43 / 46 * μ k₀ ^ (16 * n)) ∧
      (∀ k, k ≠ k₀ → μ k < μ k₀) ∧
      (∀ k, k ≠ k₀ → 0 < μ k → Real.log (46 / 43) / (16 * n) ≤ Real.log (μ k₀ / μ k)) := by
  obtain ⟨k₀, hpos, hmax, hRP⟩ := repPoids_of_repPuissances hrep
  have h := graine_une_boite_trou_poids hM F hs12 hs23 hs34
    (hypPoids_of_hypPuissances hF) n hn H_une_boite N hN
    (μ k₀) (fun k => if k = k₀ then 0 else μ k / μ k₀) hRP
  have hp : 0 < μ k₀ ^ (16 * n) := pow_pos hpos _
  have hpow (k : ℕ) (hk : k ≠ k₀) :
      μ k ^ (16 * n) ≤ (43 / 46 : ℝ) * μ k₀ ^ (16 * n) := by
    have hr : (μ k / μ k₀) ^ (16 * n) ≤ (43 / 46 : ℝ) := by
      simpa only [if_neg hk] using h.1 k
    rw [div_pow] at hr
    exact (div_le_iff₀ hp).1 hr
  refine ⟨k₀, hpos, hmax, hpow, ?_, ?_⟩
  · intro k hk
    apply lt_of_le_of_ne (hmax k)
    intro he
    have hb := hpow k hk
    rw [he] at hb
    have hlt : (43 / 46 : ℝ) * μ k₀ ^ (16 * n) < μ k₀ ^ (16 * n) := by
      simpa only [one_mul] using
        (mul_lt_mul_of_pos_right (by norm_num : (43 / 46 : ℝ) < 1) hp)
    exact (not_le_of_gt hlt) hb
  · intro k hk hkpos
    have hrpos : 0 < (if k = k₀ then 0 else μ k / μ k₀) := by
      rw [if_neg hk]
      exact div_pos hkpos hpos
    have hlog : -Real.log (μ k / μ k₀) = Real.log (μ k₀ / μ k) := by
      rw [Real.log_div (ne_of_gt hkpos) (ne_of_gt hpos),
        Real.log_div (ne_of_gt hpos) (ne_of_gt hkpos)]
      ring
    simpa only [if_neg hk, hlog] using h.2 k hrpos

end Sommable

end ChaineHaar

end

-- ===== Part: Haar measure of SU(2), definition of Z and F, symmetries =====
section
noncomputable section

namespace ChaineHaar.Geo

open BoiteWilson

variable {G : Type*} [Group G]

/-- Le mot transporté a la même holonomie si les axes restent ordonnés,
    et l'holonomie inverse sinon. -/
lemma faceHol_bordCarre_configMap
    {V V' : Type*} {k : ℕ}
    (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (pas : V → Fin k → V) (pas' : V' → Fin k → V')
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i))
    (U : V × Fin k → G) (v : V) (i j : Fin k) (hij : i < j) :
    TransfertFini.faceHol (configMap σ s U)
        (bordCarre pas' (s v, planPerm σ ⟨(i, j), hij⟩)) =
      if σ i < σ j then
        TransfertFini.faceHol U (bordCarre pas (v, ⟨(i, j), hij⟩))
      else
        (TransfertFini.faceHol U
          (bordCarre pas (v, ⟨(i, j), hij⟩)))⁻¹ := by
  by_cases h : σ i < σ j
  · simp [planPerm, h, bordCarre, TransfertFini.faceHol,
      configMap, ← hs]
  · simp [planPerm, h, bordCarre, TransfertFini.faceHol,
      configMap, ← hs, mul_inv_rev, mul_assoc]

/-- Le poids d'une plaquette est conservé, y compris lorsque le transport
    renverse l'orientation de son mot. -/
lemma poidsGen_face_configMap
    {V V' : Type*} {k : ℕ}
    (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (pas : V → Fin k → V) (pas' : V' → Fin k → V')
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i))
    (W : G → ℝ) (hi : ∀ u, W u⁻¹ = W u)
    (U : V × Fin k → G) (p : V × Plan k) :
    W (TransfertFini.faceHol U (bordCarre pas p)) =
      W (TransfertFini.faceHol (configMap σ s U)
        (bordCarre pas' (s p.1, planPerm σ p.2))) := by
  rcases p with ⟨v, ⟨⟨i, j⟩, hij⟩⟩
  have h := faceHol_bordCarre_configMap σ s pas pas' hs U v i j hij
  by_cases hσ : σ i < σ j
  · simp only [if_pos hσ] at h
    rw [h]
  · simp only [if_neg hσ] at h
    rw [h, hi]

/-- Réindexation simultanée du produit des plaquettes. -/
lemma poidsGen_configMap
    {V V' : Type*} {k : ℕ} [Fintype V] [Fintype V']
    (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (pas : V → Fin k → V) (pas' : V' → Fin k → V')
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i))
    (W : G → ℝ) (hi : ∀ u, W u⁻¹ = W u) (U : V × Fin k → G) :
    poidsGen pas W U = poidsGen pas' W (configMap σ s U) := by
  classical
  let e : (V × Plan k) ≃ (V' × Plan k) :=
    s.prodCongr (planPermEquiv σ)
  unfold poidsGen
  calc
    _ = ∏ p : V × Plan k,
        W (TransfertFini.faceHol (configMap σ s U)
          (bordCarre pas' (e p))) := by
      apply Finset.prod_congr rfl
      intro p _
      rcases p with ⟨v, q⟩
      exact poidsGen_face_configMap σ s pas pas' hs W hi U (v, q)
    _ = _ := by
      exact Equiv.prod_comp e
        (fun q : V' × Plan k =>
          W (TransfertFini.faceHol (configMap σ s U)
            (bordCarre pas' q)))


end ChaineHaar.Geo


end


open scoped BigOperators

noncomputable section

namespace ChaineHaar.Haar

open MeasureTheory BoiteWilson

instance instMeasurableSpaceSU2 : MeasurableSpace (unitary (Quaternion ℝ)) := borel (unitary (Quaternion ℝ))

instance instBorelSpaceSU2 : BorelSpace (unitary (Quaternion ℝ)) := ⟨rfl⟩

private theorem norm_eq_one_of_mem_unitary_quaternion
    (q : Quaternion ℝ) (hq : q ∈ unitary (Quaternion ℝ)) : ‖q‖ = 1 := by
  first
  | exact CStarRing.norm_of_mem_unitary hq
  | have hunit : star q * q = 1 := by
      first
      | exact hq.1
      | exact hq.2
    have hmul : ‖star q * q‖ = ‖star q‖ * ‖q‖ := by
      first
      | exact norm_mul _ _
      | exact Quaternion.norm_mul _ _
    have hstar : ‖star q‖ = ‖q‖ := by
      first
      | exact norm_star q
      | exact Quaternion.norm_star q
      | simpa [Quaternion.norm_def]
    have hone : ‖(1 : Quaternion ℝ)‖ = 1 := by
      first
      | exact norm_one
      | exact Quaternion.norm_one
      | simpa [Quaternion.norm_def]
    have hn : ‖q‖ * ‖q‖ = 1 := calc
      ‖q‖ * ‖q‖ = ‖star q‖ * ‖q‖ := by rw [hstar]
      _ = ‖star q * q‖ := hmul.symm
      _ = ‖(1 : Quaternion ℝ)‖ := congrArg (fun z : Quaternion ℝ => ‖z‖) hunit
      _ = 1 := hone
    have hzero : (‖q‖ - 1) * (‖q‖ + 1) = 0 := by
      nlinarith only [hn]
    rcases mul_eq_zero.mp hzero with h | h
    · exact sub_eq_zero.mp h
    · linarith only [h, norm_nonneg q]

private theorem abs_re_le_one_unitary_quaternion
    (u : unitary (Quaternion ℝ)) : |(u : Quaternion ℝ).re| ≤ 1 := by
  first
  | calc
      |(u : Quaternion ℝ).re| ≤ ‖(u : Quaternion ℝ)‖ :=
        Quaternion.abs_re_le_norm _
      _ = 1 := norm_eq_one_of_mem_unitary_quaternion _ u.property
  | let q : Quaternion ℝ := u
    have hunit : star q * q = 1 := by
      first
      | exact u.property.1
      | exact u.property.2
    have hmul (x y : Quaternion ℝ) :
        (x * y).re = x.re * y.re - x.imI * y.imI - x.imJ * y.imJ - x.imK * y.imK := by
      first
      | rfl
      | exact Quaternion.re_mul _ _
      | exact Quaternion.mul_re _ _
    have hr : (star q * q).re = 1 :=
      congrArg (fun z : Quaternion ℝ => z.re) hunit
    have hsquares : q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 = 1 := by
      rw [hmul] at hr
      first
      | simp only [Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
          Quaternion.imK_star] at hr
        linear_combination hr
      | simp at hr
        linear_combination hr
    change |q.re| ≤ 1
    rw [abs_le]
    constructor <;>
      nlinarith only [hsquares, sq_nonneg q.imI, sq_nonneg q.imJ, sq_nonneg q.imK,
        sq_nonneg (q.re - 1), sq_nonneg (q.re + 1)]

private theorem prod_le_prod_real_of_nonneg {ι : Type*} (s : Finset ι) (f g : ι → ℝ)
    (hf : ∀ i, 0 ≤ f i) (hfg : ∀ i, f i ≤ g i) :
    (∏ i ∈ s, f i) ≤ ∏ i ∈ s, g i := by
  classical
  have h (t : Finset ι) :
      0 ≤ (∏ i ∈ t, f i) ∧ (∏ i ∈ t, f i) ≤ (∏ i ∈ t, g i) := by
    induction t using Finset.induction_on with
    | empty => simp
    | @insert i t hit ih =>
        simp only [Finset.prod_insert hit]
        exact ⟨mul_nonneg (hf i) ih.1,
          mul_le_mul (hfg i) ih.2 ih.1 ((hf i).trans (hfg i))⟩
  exact (h s).2

theorem compactSpace_SU2 : CompactSpace (unitary (Quaternion ℝ)) := by
  have hc : IsClosed (unitary (Quaternion ℝ) : Set (Quaternion ℝ)) := by
    first
    | exact isClosed_unitary
    | exact isClosed_unitary (Quaternion ℝ)
    | exact Unitary.isClosed
    | exact Unitary.isClosed (Quaternion ℝ)
    | have h₁ : IsClosed {q : Quaternion ℝ | star q * q = 1} :=
        isClosed_eq (continuous_star.mul continuous_id) continuous_const
      have h₂ : IsClosed {q : Quaternion ℝ | q * star q = 1} :=
        isClosed_eq (continuous_id.mul continuous_star) continuous_const
      first
      | exact h₁.inter h₂
      | exact h₂.inter h₁
  have hb : Bornology.IsBounded (unitary (Quaternion ℝ) : Set (Quaternion ℝ)) := by
    have hball : Bornology.IsBounded (Metric.closedBall (0 : Quaternion ℝ) 1) := by
      first
      | exact Metric.isBounded_closedBall
      | exact Metric.isBounded_closedBall (0 : Quaternion ℝ) 1
    apply hball.subset
    intro q hq
    have hn : ‖q‖ = 1 := norm_eq_one_of_mem_unitary_quaternion q hq
    simpa only [Metric.mem_closedBall, dist_zero_right, hn] using (le_refl (1 : ℝ))
  have hk : IsCompact (unitary (Quaternion ℝ) : Set (Quaternion ℝ)) := by
    first
    | exact Metric.isCompact_of_isClosed_isBounded hc hb
    | exact isCompact_of_isClosed_isBounded hc hb
  first
  | exact isCompact_iff_compactSpace.mp hk
  | exact (isCompact_iff_compactSpace _).mp hk
  | exact hk.compactSpace

instance instCompactSpaceSU2 : CompactSpace (unitary (Quaternion ℝ)) := compactSpace_SU2

/- NOTE (Haar measure). `haarSU2` is the Haar measure of the compact group of unit quaternions, normalised to total mass 1. -/
def haarSU2 : Measure (unitary (Quaternion ℝ)) :=
  Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ)))

theorem isProbabilityMeasure_haarSU2 : IsProbabilityMeasure haarSU2 := by
  constructor
  simpa [haarSU2] using
    (Measure.haarMeasure_self
      (K₀ := (⊤ : TopologicalSpace.PositiveCompacts (unitary (Quaternion ℝ)))))

instance instIsProbabilityMeasureHaarSU2 : IsProbabilityMeasure haarSU2 := isProbabilityMeasure_haarSU2

/- NOTE (partition function). `ZHaar β a b c d` is the integral of the Wilson weight over all links of the periodic box a × b × c × d, for the
product of the normalised Haar measures. `FHaar β a b c d` is its logarithm. -/
def ZHaar (β : ℝ) (a b c d : ℕ) : ℝ :=
  ∫ U, poids4 (WilsonQuat.wilsonW β) a b c d U ∂(Measure.pi fun _ : Lien4 a b c d => haarSU2)

def FHaar (β : ℝ) (a b c d : ℕ) : ℝ := Real.log (ZHaar β a b c d)

theorem wilsonW_inv_SU2 (β : ℝ) (u : unitary (Quaternion ℝ)) :
    WilsonQuat.wilsonW β u⁻¹ = WilsonQuat.wilsonW β u := by
  unfold WilsonQuat.wilsonW
  have h : ((u⁻¹ : unitary (Quaternion ℝ)) : Quaternion ℝ) = star (u : Quaternion ℝ) :=
    rfl
  rw [h, Quaternion.re_star]

theorem continuous_poidsGen {V : Type*} [Fintype V] {k : ℕ} (pas : V → Fin k → V) (β : ℝ) :
    Continuous (poidsGen pas (WilsonQuat.wilsonW β)) := by
  have hRe : Continuous (fun q : Quaternion ℝ => q.re) := by
    first
    | exact Quaternion.continuous_re
    | exact Quaternion.continuous_re _
    | exact Quaternion.lipschitzWith_re.continuous
  have hW : Continuous (WilsonQuat.wilsonW β) := by
    unfold WilsonQuat.wilsonW
    exact Real.continuous_exp.comp (continuous_const.mul (hRe.comp continuous_subtype_val))
  have happ (l : V × Fin k) :
      Continuous (fun U : V × Fin k → unitary (Quaternion ℝ) => U l) :=
    continuous_apply l
  unfold poidsGen
  first
  | refine continuous_finsetProd _ ?_
  | refine continuous_finset_prod _ ?_
  intro p _
  refine hW.comp ?_
  let v := p.1
  let i := p.2.val.1
  let j := p.2.val.2
  change Continuous (fun U : V × Fin k → unitary (Quaternion ℝ) =>
    U (v, i) * (U (pas v i, j) *
      ((U (pas v j, i))⁻¹ * ((U (v, j))⁻¹ * 1))))
  exact (happ (v, i)).mul ((happ (pas v i, j)).mul
    ((happ (pas v j, i)).inv.mul ((happ (v, j)).inv.mul continuous_const)))

theorem ZHaar_pos (β : ℝ) (a b c d : ℕ) : 0 < ZHaar β a b c d := by
  classical
  let μ : Measure (Config4 (unitary (Quaternion ℝ)) a b c d) :=
    Measure.pi fun _ : Lien4 a b c d => haarSU2
  let f : Config4 (unitary (Quaternion ℝ)) a b c d → ℝ :=
    poidsGen (pas4 a b c d) (WilsonQuat.wilsonW β)
  let lo : ℝ := Real.exp (-|β|) ^ Fintype.card (Face4 a b c d)
  let hi : ℝ := Real.exp |β| ^ Fintype.card (Face4 a b c d)
  haveI : IsProbabilityMeasure μ := by
    dsimp only [μ]
    first
    | infer_instance
    | constructor
      simp [Measure.pi_univ]
  have harg (u : unitary (Quaternion ℝ)) : |β * (u : Quaternion ℝ).re| ≤ |β| := by
    rw [abs_mul]
    simpa only [mul_one] using
      mul_le_mul_of_nonneg_left (abs_re_le_one_unitary_quaternion u) (abs_nonneg β)
  have hWlo (u : unitary (Quaternion ℝ)) :
      Real.exp (-|β|) ≤ WilsonQuat.wilsonW β u := by
    unfold WilsonQuat.wilsonW
    exact Real.exp_le_exp.mpr (abs_le.mp (harg u)).1
  have hWhi (u : unitary (Quaternion ℝ)) :
      WilsonQuat.wilsonW β u ≤ Real.exp |β| := by
    unfold WilsonQuat.wilsonW
    exact Real.exp_le_exp.mpr (abs_le.mp (harg u)).2
  have hlo (U : Config4 (unitary (Quaternion ℝ)) a b c d) : lo ≤ f U := by
    calc
      lo = ∏ _p : Face4 a b c d, Real.exp (-|β|) := by
        simp [lo, Finset.prod_const]
      _ ≤ f U := by
        dsimp only [f, poidsGen]
        exact prod_le_prod_real_of_nonneg Finset.univ _ _
          (fun _ => (Real.exp_pos _).le) (fun _ => hWlo _)
  have hhi (U : Config4 (unitary (Quaternion ℝ)) a b c d) : f U ≤ hi := by
    calc
      f U ≤ ∏ _p : Face4 a b c d, Real.exp |β| := by
        dsimp only [f, poidsGen]
        exact prod_le_prod_real_of_nonneg Finset.univ _ _
          (fun _ => (Real.exp_pos _).le) (fun _ => hWhi _)
      _ = hi := by simp [hi, Finset.prod_const]
  have hpos : 0 < lo := pow_pos (Real.exp_pos _) _
  have hcont : Continuous f := continuous_poidsGen (pas4 a b c d) β
  have hm : AEStronglyMeasurable f μ := by
    first
    | exact hcont.aestronglyMeasurable
    | exact hcont.measurable.aestronglyMeasurable
  have hb : ∀ᵐ U ∂μ, ‖f U‖ ≤ hi :=
    Filter.Eventually.of_forall fun U => by
      rw [Real.norm_eq_abs, abs_of_nonneg (hpos.le.trans (hlo U))]
      exact hhi U
  have hf : Integrable f μ := by
    first
    | exact (integrable_const (μ := μ) hi).mono' hm hb
    | exact Integrable.of_bound hm hi hb
  change 0 < ∫ U, f U ∂μ
  calc
    0 < lo := hpos
    _ = ∫ _U, lo ∂μ := by
      symm
      first
      | simpa [integral_const, measureReal_def]
      | simpa [integral_const, measureReal_univ_eq_one]
      | simpa [integral_const, probReal_univ]
    _ ≤ ∫ U, f U ∂μ := integral_mono (integrable_const lo) hf hlo

theorem integral_poidsGen_perm {V V' : Type*} [Fintype V] [Fintype V'] {k : ℕ}
    (pas : V → Fin k → V) (pas' : V' → Fin k → V') (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i)) (β : ℝ) :
    ∫ U, poidsGen pas (WilsonQuat.wilsonW β) U ∂(Measure.pi fun _ : V × Fin k => haarSU2) =
      ∫ U, poidsGen pas' (WilsonQuat.wilsonW β) U ∂(Measure.pi fun _ : V' × Fin k => haarSU2) := by
  classical
  let μ := Measure.pi fun _ : V × Fin k => haarSU2
  let ν := Measure.pi fun _ : V' × Fin k => haarSU2
  let e : ((V × Fin k) → unitary (Quaternion ℝ)) ≃ᵐ
      ((V' × Fin k) → unitary (Quaternion ℝ)) :=
    MeasurableEquiv.arrowCongr' (s.prodCongr σ) (MeasurableEquiv.refl (unitary (Quaternion ℝ)))
  have hcfg (U : V × Fin k → unitary (Quaternion ℝ)) : e U = configMap σ s U := by
    first
    | rfl
    | funext l
      rcases l with ⟨v, i⟩
      rfl
  have he : MeasurePreserving e μ ν := by
    dsimp only [e, μ, ν]
    first
    | apply measurePreserving_arrowCongr' <;>
        first
        | exact MeasurePreserving.id _
        | intro i; exact MeasurePreserving.id _
        | infer_instance
    | apply MeasurableEquiv.measurePreserving_arrowCongr' <;>
        first
        | exact MeasurePreserving.id _
        | intro i; exact MeasurePreserving.id _
        | infer_instance
    | apply MeasurePreserving.arrowCongr' <;>
        first
        | exact MeasurePreserving.id _
        | intro i; exact MeasurePreserving.id _
        | infer_instance
  calc
    ∫ U, poidsGen pas (WilsonQuat.wilsonW β) U ∂μ =
        ∫ U, poidsGen pas' (WilsonQuat.wilsonW β) (e U) ∂μ := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun U =>
        (ChaineHaar.Geo.poidsGen_configMap σ s pas pas' hs
          (WilsonQuat.wilsonW β) (wilsonW_inv_SU2 β) U).trans
          (congrArg (poidsGen pas' (WilsonQuat.wilsonW β)) (hcfg U).symm)
    _ = ∫ U, poidsGen pas' (WilsonQuat.wilsonW β) U ∂ν := by
      first
      | exact he.integral_comp' (poidsGen pas' (WilsonQuat.wilsonW β))
      | exact he.integral_comp e.measurableEmbedding (poidsGen pas' (WilsonQuat.wilsonW β))

theorem FHaar_s12 (β : ℝ) : ∀ a b c d, FHaar β a b c d = FHaar β b a c d := by
  intro a b c d
  unfold FHaar ZHaar
  congr 1
  exact integral_poidsGen_perm (pas4 a b c d) (pas4 b a c d)
    (Equiv.swap 0 1) (site12 a b c d) (pas4_site12 a b c d) β

theorem FHaar_s23 (β : ℝ) : ∀ a b c d, FHaar β a b c d = FHaar β a c b d := by
  intro a b c d
  unfold FHaar ZHaar
  congr 1
  exact integral_poidsGen_perm (pas4 a b c d) (pas4 a c b d)
    (Equiv.swap 1 2) (site23 a b c d) (pas4_site23 a b c d) β

theorem FHaar_s34 (β : ℝ) : ∀ a b c d, FHaar β a b c d = FHaar β a b d c := by
  intro a b c d
  unfold FHaar ZHaar
  congr 1
  exact integral_poidsGen_perm (pas4 a b c d) (pas4 a b d c)
    (Equiv.swap 2 3) (site34 a b c d) (pas4_site34 a b c d) β

end ChaineHaar.Haar

end

end

-- ===== Part: decomposition into time slices =====
section
noncomputable section

namespace ChaineHaar.Geo

open BoiteWilson

variable {G : Type*} [Group G] {a b c d : ℕ}

lemma holSpatial (xs : Fin d → Lien3 a b c → G)
    (hs : Fin d → Site3 a b c → G) (t : Fin d) (p : Face3 a b c) :
    TransfertFini.faceHol (configDe xs hs)
        (bordCarre (pas4 a b c d) (faceSpat t p)) =
      TransfertFini.faceHol (xs t) (bordCarre (pas3 a b c) p) := by
  rw [bord_spatial]
  simp [TransfertFini.faceHol, List.map_map, Function.comp_def,
    configDe_spatial]

lemma holTemporel (xs : Fin d → Lien3 a b c → G)
    (hs : Fin d → Site3 a b c → G) (t : Fin d) (e : Lien3 a b c) :
    TransfertFini.faceHol (configDe xs hs)
        (bordCarre (pas4 a b c d) (faceTemp t e)) =
      xs t e * hs t (pas3 a b c e.1 e.2) *
        (xs (suivant t) e)⁻¹ * (hs t e.1)⁻¹ := by
  rcases e with ⟨s, i⟩
  rw [bord_temporel]
  simp [TransfertFini.faceHol, configDe_spatial, configDe_temporel,
    mul_assoc]

/-- Le poids 4D se factorise en poids spatiaux et temporels par tranche. -/
lemma poids4_decode (W : G → ℝ) (a b c d : ℕ)
    (xs : Fin d → Lien3 a b c → G) (hs : Fin d → Site3 a b c → G) :
    poids4 W a b c d (configDe xs hs) =
      ∏ t : Fin d,
        (TransfertFini.spatial (slice3 a b c) W (xs t) *
          TransfertFini.temporal (slice3 a b c) W
            (xs t) (hs t) (xs (suivant t))) := by
  unfold poids4
  calc
    _ = ∏ q : (Fin d × Face3 a b c) ⊕ (Fin d × Lien3 a b c),
          W (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceFrom a b c d q))) := by
      symm
      apply Fintype.prod_equiv (faceEquiv a b c d)
      intro q
      rfl
    _ = (∏ tp : Fin d × Face3 a b c,
          W (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceSpat tp.1 tp.2)))) *
        (∏ te : Fin d × Lien3 a b c,
          W (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceTemp te.1 te.2)))) := by
      rw [Fintype.prod_sum_type]
      rfl
    _ = (∏ t : Fin d,
          TransfertFini.spatial (slice3 a b c) W (xs t)) *
        (∏ t : Fin d,
          TransfertFini.temporal (slice3 a b c) W
            (xs t) (hs t) (xs (suivant t))) := by
      simp only [Fintype.prod_prod_type, holSpatial, holTemporel,
        TransfertFini.spatial, TransfertFini.temporal, slice3]
    _ = _ := by
      rw [Finset.prod_mul_distrib]

end ChaineHaar.Geo


end


noncomputable section

namespace ChaineHaar.Haar

open MeasureTheory BoiteWilson

private abbrev TranchePair (a b c d : ℕ) :=
  (Fin d → Lien3 a b c → unitary (Quaternion ℝ)) ×
    (Fin d → Site3 a b c → unitary (Quaternion ℝ))

private def trancheLienEquiv (a b c d : ℕ) :
    (Fin d × Lien3 a b c) ⊕ (Fin d × Site3 a b c) ≃ Lien4 a b c d where
  toFun := Sum.elim (fun q => lienSpatial q.2 q.1) (fun q => lienTemporel q.2 q.1)
  invFun l :=
    if h : l.2.val < 3 then
      Sum.inl (l.1.2.2.2, ((l.1.1, l.1.2.1, l.1.2.2.1), ⟨l.2.val, h⟩))
    else
      Sum.inr (l.1.2.2.2, (l.1.1, l.1.2.1, l.1.2.2.1))
  left_inv := by
    rintro (⟨t, ⟨x, y, z⟩, i⟩ | ⟨t, x, y, z⟩)
    · simp [lienSpatial, site4Of, axe34, i.isLt]
    · simp [lienTemporel, site4Of]
  right_inv := by
    rintro ⟨⟨x, y, z, t⟩, i⟩
    fin_cases i <;> rfl

private theorem measurable_configDe_aux (a b c d : ℕ) :
    Measurable (fun p : TranchePair a b c d => configDe p.1 p.2) := by
  apply measurable_pi_lambda
  intro l
  obtain ⟨q, rfl⟩ := (trancheLienEquiv a b c d).surjective l
  rcases q with (⟨t, e⟩ | ⟨t, x⟩)
  · change Measurable (fun p : TranchePair a b c d =>
      configDe p.1 p.2 (lienSpatial e t))
    simp only [configDe_spatial]
    exact (measurable_pi_apply e).comp
      ((measurable_pi_apply t).comp measurable_fst)
  · change Measurable (fun p : TranchePair a b c d =>
      configDe p.1 p.2 (lienTemporel x t))
    simp only [configDe_temporel]
    exact (measurable_pi_apply x).comp
      ((measurable_pi_apply t).comp measurable_snd)

private theorem tranche_measurableSet_pi {ι Ω : Type*} [Fintype ι] [MeasurableSpace Ω]
    (s : ι → Set Ω) (hs : ∀ i, MeasurableSet (s i)) :
    MeasurableSet (Set.univ.pi s) := by
  first
  | exact MeasurableSet.univ_pi hs
  | exact MeasurableSet.pi (Set.to_countable _) (fun i _ => hs i)
  | exact MeasurableSet.pi Set.countable_univ (fun i _ => hs i)

private theorem tranche_pi_rectangle {ι κ Ω : Type*} [Fintype ι] [Fintype κ]
    [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (s : ι → κ → Set Ω) (hs : ∀ i j, MeasurableSet (s i j)) :
    (Measure.pi fun _ : ι => Measure.pi fun _ : κ => μ)
      (Set.univ.pi fun i => Set.univ.pi (s i)) =
        ∏ i : ι, ∏ j : κ, μ (s i j) := by
  classical
  have h (i : ι) : MeasurableSet (Set.univ.pi (s i)) :=
    tranche_measurableSet_pi (s i) (hs i)
  calc
    _ = ∏ i : ι, (Measure.pi fun _ : κ => μ) (Set.univ.pi (s i)) := by
      apply Measure.pi_pi <;> assumption
    _ = _ := by
      apply Finset.prod_congr rfl
      intro i _
      have hi := hs i
      apply Measure.pi_pi <;> assumption

def mesTranches (a b c d : ℕ) :
    Measure ((Fin d → Lien3 a b c → unitary (Quaternion ℝ)) × (Fin d → Site3 a b c → unitary (Quaternion ℝ))) :=
  (Measure.pi fun _ : Fin d => Measure.pi fun _ : Lien3 a b c => haarSU2).prod
    (Measure.pi fun _ : Fin d => Measure.pi fun _ : Site3 a b c => haarSU2)

theorem measurePreserving_configDe (a b c d : ℕ) :
    MeasurePreserving
      (fun p : (Fin d → Lien3 a b c → unitary (Quaternion ℝ)) × (Fin d → Site3 a b c → unitary (Quaternion ℝ)) =>
        configDe p.1 p.2)
      (mesTranches a b c d) (Measure.pi fun _ : Lien4 a b c d => haarSU2) := by
  classical
  let f : TranchePair a b c d → Config4 (unitary (Quaternion ℝ)) a b c d :=
    fun p => configDe p.1 p.2
  have hf : Measurable f := measurable_configDe_aux a b c d
  refine ⟨hf, ?_⟩
  change Measure.map f (mesTranches a b c d) = Measure.pi (fun _ : Lien4 a b c d => haarSU2)
  haveI : IsFiniteMeasure (mesTranches a b c d) := by
    unfold mesTranches
    infer_instance
  haveI : IsFiniteMeasure (Measure.map f (mesTranches a b c d)) := by
    constructor
    rw [Measure.map_apply hf MeasurableSet.univ, Set.preimage_univ]
    exact measure_lt_top _ _
  have hrect (s : Lien4 a b c d → Set (unitary (Quaternion ℝ)))
      (hs : ∀ l, MeasurableSet (s l)) :
      Measure.map f (mesTranches a b c d) (Set.univ.pi s) =
        ∏ l : Lien4 a b c d, haarSU2 (s l) := by
    let A (t : Fin d) := Set.univ.pi fun e : Lien3 a b c => s (lienSpatial e t)
    let B (t : Fin d) := Set.univ.pi fun x : Site3 a b c => s (lienTemporel x t)
    have hpre : f ⁻¹' (Set.univ.pi s) = (Set.univ.pi A) ×ˢ (Set.univ.pi B) := by
      apply Set.ext
      intro p
      simp only [Set.mem_preimage, Set.mem_prod, A, B, Set.mem_pi,
        Set.mem_univ, true_implies]
      constructor
      · intro h
        constructor
        · intro t e
          simpa only [f, configDe_spatial] using h (lienSpatial e t)
        · intro t x
          simpa only [f, configDe_temporel] using h (lienTemporel x t)
      · rintro ⟨hx, hh⟩ l
        obtain ⟨q, rfl⟩ := (trancheLienEquiv a b c d).surjective l
        rcases q with (⟨t, e⟩ | ⟨t, x⟩)
        · change configDe p.1 p.2 (lienSpatial e t) ∈ s (lienSpatial e t)
          rw [configDe_spatial]
          exact hx t e
        · change configDe p.1 p.2 (lienTemporel x t) ∈ s (lienTemporel x t)
          rw [configDe_temporel]
          exact hh t x
    have hA : MeasurableSet (Set.univ.pi A) :=
      tranche_measurableSet_pi A fun t =>
        tranche_measurableSet_pi (fun e : Lien3 a b c => s (lienSpatial e t))
          (fun e => hs (lienSpatial e t))
    have hB : MeasurableSet (Set.univ.pi B) :=
      tranche_measurableSet_pi B fun t =>
        tranche_measurableSet_pi (fun x : Site3 a b c => s (lienTemporel x t))
          (fun x => hs (lienTemporel x t))
    have hprod :
        mesTranches a b c d ((Set.univ.pi A) ×ˢ (Set.univ.pi B)) =
          (Measure.pi fun _ : Fin d => Measure.pi fun _ : Lien3 a b c => haarSU2)
            (Set.univ.pi A) *
          (Measure.pi fun _ : Fin d => Measure.pi fun _ : Site3 a b c => haarSU2)
            (Set.univ.pi B) := by
      unfold mesTranches
      apply Measure.prod_prod <;> assumption
    have hprodA :
        (Measure.pi fun _ : Fin d => Measure.pi fun _ : Lien3 a b c => haarSU2)
          (Set.univ.pi A) =
            ∏ t : Fin d, ∏ e : Lien3 a b c, haarSU2 (s (lienSpatial e t)) :=
      tranche_pi_rectangle haarSU2
        (fun (t : Fin d) (e : Lien3 a b c) => s (lienSpatial e t))
        (fun t e => hs (lienSpatial e t))
    have hprodB :
        (Measure.pi fun _ : Fin d => Measure.pi fun _ : Site3 a b c => haarSU2)
          (Set.univ.pi B) =
            ∏ t : Fin d, ∏ x : Site3 a b c, haarSU2 (s (lienTemporel x t)) :=
      tranche_pi_rectangle haarSU2
        (fun (t : Fin d) (x : Site3 a b c) => s (lienTemporel x t))
        (fun t x => hs (lienTemporel x t))
    rw [Measure.map_apply hf (tranche_measurableSet_pi s hs), hpre, hprod, hprodA, hprodB]
    calc
      _ = ∏ q : (Fin d × Lien3 a b c) ⊕ (Fin d × Site3 a b c),
          haarSU2 (s (trancheLienEquiv a b c d q)) := by
        simp only [Fintype.prod_sum_type, Fintype.prod_prod_type] <;> rfl
      _ = _ := Equiv.prod_comp (trancheLienEquiv a b c d) (fun l => haarSU2 (s l))
  first
  | symm
    apply Measure.pi_eq <;> exact hrect
  | apply Measure.pi_eq <;> exact hrect

theorem ZHaar_tranches (β : ℝ) (a b c d : ℕ) :
    ZHaar β a b c d =
      ∫ p, ∏ t : Fin d,
        (TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) (p.1 t) *
          TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) (p.1 t) (p.2 t) (p.1 (suivant t)))
        ∂(mesTranches a b c d) := by
  let f : TranchePair a b c d → Config4 (unitary (Quaternion ℝ)) a b c d :=
    fun p => configDe p.1 p.2
  let w : Config4 (unitary (Quaternion ℝ)) a b c d → ℝ :=
    poids4 (WilsonQuat.wilsonW β) a b c d
  have hf : Measurable f := (measurePreserving_configDe a b c d).measurable
  have hmap : Measure.map f (mesTranches a b c d) =
      Measure.pi (fun _ : Lien4 a b c d => haarSU2) :=
    (measurePreserving_configDe a b c d).map_eq
  have hwc : Continuous w := continuous_poidsGen (pas4 a b c d) β
  have hw : AEStronglyMeasurable w (Measure.map f (mesTranches a b c d)) := by
    first
    | exact hwc.aestronglyMeasurable
    | exact hwc.measurable.aestronglyMeasurable
  unfold ZHaar
  calc
    _ = ∫ U, w U ∂(Measure.map f (mesTranches a b c d)) := by
      rw [hmap] <;> rfl
    _ = ∫ p, w (f p) ∂(mesTranches a b c d) := by
      first
      | exact integral_map hf.aemeasurable hw
      | exact integral_map hf hw
    _ = _ := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun p =>
        ChaineHaar.Geo.poids4_decode (WilsonQuat.wilsonW β) a b c d p.1 p.2

end ChaineHaar.Haar

end

end

-- ===== Part: bounded kernels, iterates and cyclic integrals =====
section
/-! Bounded kernels on a probability space. -/

noncomputable section

namespace ChaineHaar.Noyau

open MeasureTheory
open scoped BigOperators

variable {X : Type*} [MeasurableSpace X]

/- ATTRIBUTION. `Borne`, `conv`, `iter` and `hs` are the definitions `Bdd`, `conv`, `iter` and `hs` of `MassGap/KernelPower.lean`, and `cyc` is the
definition `cyc` of `MassGap/CyclicKernel.lean`, in "Entroptics Mass Gap" (Ikailo John Sessford, Copyright 2026 Ikailo Inc., Apache-2.0, release
v0.4.3, DOI 10.5281/zenodo.24296197). Modified: `Bdd` and its fields are renamed, and `noncomputable` is given by the section. The lemmas below
that are marked "after ..." follow lemmas of these two modules. -/
/- NOTE. For a probability measure μ: conv μ a c x z = ∫ a(x,y) c(y,z) dμ(y); iter μ k i is the kernel of the power i + 1; hs μ h = ∫∫ h(x,z)² is the
squared Hilbert–Schmidt norm; cyc μ a m is the cyclic integral of m copies of a, that is, the trace of the m-th power. `EstPropre μ k φ c` says that
φ is a bounded measurable eigenfunction of the kernel k, with ∫ φ² = 1 and eigenvalue c ≠ 0, and that |c| bounds the L² norm of the operator:
∫ (K g)² ≤ c² ∫ g² for every bounded measurable g. -/
structure Borne (k : X → X → ℝ) : Prop where
  mes : Measurable (Function.uncurry k)
  borne : ∃ C : ℝ, ∀ x y, |k x y| ≤ C

def conv (μ : Measure X) (a c : X → X → ℝ) : X → X → ℝ :=
  fun x z => ∫ y, a x y * c y z ∂μ

def iter (μ : Measure X) (k : X → X → ℝ) : ℕ → X → X → ℝ
  | 0 => k
  | i + 1 => conv μ k (iter μ k i)

def hs (μ : Measure X) (h : X → X → ℝ) : ℝ :=
  ∫ x, ∫ z, h x z ^ 2 ∂μ ∂μ

def cyc (μ : Measure X) (a : X → X → ℝ) (m : ℕ) : ℝ :=
  ∫ W : Fin m → X, ∏ t, a (W t) (W (finRotate m t)) ∂(Measure.pi fun _ => μ)

def EstPropre (μ : Measure X) (k : X → X → ℝ) (φ : X → ℝ) (c : ℝ) : Prop :=
  Measurable φ ∧ (∃ B : ℝ, ∀ x, |φ x| ≤ B) ∧ ∫ x, φ x ^ 2 ∂μ = 1 ∧ c ≠ 0 ∧
    (∀ x, ∫ y, k x y * φ y ∂μ = c * φ x) ∧
    ∀ g : X → ℝ, Measurable g → (∃ B : ℝ, ∀ x, |g x| ≤ B) →
      ∫ x, (∫ y, k x y * g y ∂μ) ^ 2 ∂μ ≤ c ^ 2 * ∫ x, g x ^ 2 ∂μ

private theorem paire_mes {Y : Type*} [MeasurableSpace Y]
    {k : X → X → ℝ} (hk : Borne k) {f g : Y → X}
    (hf : Measurable f) (hg : Measurable g) :
    Measurable (fun w => k (f w) (g w)) := by
  first
  | exact hk.mes.comp (hf.prodMk hg)
  | exact hk.mes.comp (hf.prod_mk hg)

private theorem borne_positive {k : X → X → ℝ} (hk : Borne k) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x y, |k x y| ≤ C := by
  obtain ⟨C, hC⟩ := hk.borne
  exact ⟨max C 0, le_max_right _ _, fun x y => (hC x y).trans (le_max_left _ _)⟩

private theorem integrable_borne_aux {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) [IsFiniteMeasure ν] {f : Y → ℝ}
    (hf : Measurable f) (C : ℝ) (hC : ∀ y, |f y| ≤ C) :
    Integrable f ν := by
  refine (integrable_const C).mono' hf.aestronglyMeasurable ?_
  exact Filter.Eventually.of_forall fun y => by
    simpa only [Real.norm_eq_abs] using hC y

private theorem integral_const_prob_aux {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) [IsProbabilityMeasure ν] (c : ℝ) :
    (∫ _ : Y, c ∂ν) = c := by
  simp [integral_const, Measure.real, measure_univ]

private theorem conv_borne_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {a c : X → X → ℝ} (ha : Borne a) (hc : Borne c) :
    Borne (conv μ a c) := by
  constructor
  · have hm : Measurable
        (fun p : (X × X) × X => a p.1.1 p.2 * c p.2 p.1.2) :=
      (paire_mes ha (measurable_fst.comp measurable_fst) measurable_snd).mul
        (paire_mes hc measurable_snd (measurable_snd.comp measurable_fst))
    have hsm : StronglyMeasurable
        (fun p : X × X => ∫ y, a p.1 y * c y p.2 ∂μ) := by
      first
      | exact hm.stronglyMeasurable.integral_prod_right'
      | exact hm.stronglyMeasurable.integral_prod_right' μ
      | exact hm.stronglyMeasurable.integral_prod_right
      | exact hm.stronglyMeasurable.integral_prod_right μ
    exact hsm.measurable
  · obtain ⟨A, hA₀, hA⟩ := borne_positive ha
    obtain ⟨C, _, hC⟩ := borne_positive hc
    refine ⟨A * C, fun x z => ?_⟩
    have hle : ∀ y, ‖a x y * c y z‖ ≤ A * C := by
      intro y
      rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_mul (hA x y) (hC y z) (abs_nonneg _) hA₀
    rw [conv, ← Real.norm_eq_abs]
    calc
      _ ≤ ∫ _ : X, A * C ∂μ :=
        norm_integral_le_of_norm_le (integrable_const _)
          (Filter.Eventually.of_forall hle)
      _ = A * C := integral_const_prob_aux μ (A * C)

private theorem iter_borne_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (i : ℕ) :
    Borne (iter μ k i) := by
  induction i with
  | zero => exact hk
  | succ i ih => exact conv_borne_aux μ hk ih

/- ATTRIBUTION: after `conv_assoc` of `MassGap/KernelPower.lean` (Sessford, Apache-2.0), modified. -/
private theorem conv_assoc_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {a b c : X → X → ℝ} (ha : Borne a) (hb : Borne b) (hc : Borne c) :
    conv μ (conv μ a b) c = conv μ a (conv μ b c) := by
  funext x z
  obtain ⟨A, hA₀, hA⟩ := borne_positive ha
  obtain ⟨B, hB₀, hB⟩ := borne_positive hb
  obtain ⟨C, _, hC⟩ := borne_positive hc
  have hm : Measurable (fun p : X × X => (a x p.2 * b p.2 p.1) * c p.1 z) :=
    ((paire_mes ha measurable_const measurable_snd).mul
      (paire_mes hb measurable_snd measurable_fst)).mul
        (paire_mes hc measurable_fst measurable_const)
  have hi : Integrable (fun p : X × X => (a x p.2 * b p.2 p.1) * c p.1 z)
      (μ.prod μ) := by
    apply integrable_borne_aux (μ.prod μ) hm (A * B * C)
    intro p
    simp only [abs_mul]
    exact mul_le_mul (mul_le_mul (hA x p.2) (hB p.2 p.1) (abs_nonneg _) hA₀)
      (hC p.1 z) (abs_nonneg _) (mul_nonneg hA₀ hB₀)
  change (∫ y, (∫ t, a x t * b t y ∂μ) * c y z ∂μ) =
    ∫ t, a x t * (∫ y, b t y * c y z ∂μ) ∂μ
  calc
    _ = ∫ y, ∫ t, (a x t * b t y) * c y z ∂μ ∂μ := by
      apply integral_congr_ae
      refine Filter.Eventually.of_forall fun y => ?_
      change (∫ t, a x t * b t y ∂μ) * c y z =
        ∫ t, (a x t * b t y) * c y z ∂μ
      rw [integral_mul_const]
    _ = ∫ t, ∫ y, (a x t * b t y) * c y z ∂μ ∂μ := by
      first
      | exact integral_integral_swap hi
      | exact integral_integral_swap _ hi
    _ = _ := by
      apply integral_congr_ae
      refine Filter.Eventually.of_forall fun t => ?_
      change (∫ y, (a x t * b t y) * c y z ∂μ) =
        a x t * (∫ y, b t y * c y z ∂μ)
      simp only [mul_assoc, integral_const_mul]

/- ATTRIBUTION: after `iter_add` of `MassGap/KernelPower.lean` (Sessford, Apache-2.0), modified. -/
private theorem iter_add_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (i l : ℕ) :
    iter μ k (i + l + 1) = conv μ (iter μ k i) (iter μ k l) := by
  induction i with
  | zero => simp only [Nat.zero_add, iter]
  | succ i ih =>
    have hn : i.succ + l + 1 = (i + l + 1) + 1 := by omega
    rw [hn]
    change conv μ k (iter μ k (i + l + 1)) =
      conv μ (conv μ k (iter μ k i)) (iter μ k l)
    rw [ih]
    exact (conv_assoc_aux μ hk (iter_borne_aux μ hk i) (iter_borne_aux μ hk l)).symm

/- ATTRIBUTION: after `iter_symm` of `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0), modified. -/
private theorem iter_symm_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (i : ℕ) :
    ∀ x z, iter μ k i x z = iter μ k i z x := by
  induction i with
  | zero => exact hsym
  | succ i ih =>
    intro x z
    have he : iter μ k (i + 1) = conv μ (iter μ k i) k := by
      simpa only [Nat.add_zero, iter] using (iter_add_aux μ hk i 0)
    change (∫ y, k x y * iter μ k i y z ∂μ) = iter μ k (i + 1) z x
    rw [he]
    change (∫ y, k x y * iter μ k i y z ∂μ) =
      ∫ y, iter μ k i z y * k y x ∂μ
    apply integral_congr_ae
    refine Filter.Eventually.of_forall fun y => ?_
    change k x y * iter μ k i y z = iter μ k i z y * k y x
    rw [hsym x y, ih y z]
    exact mul_comm _ _

private theorem mes_prod_aux {Y ι : Type*} [MeasurableSpace Y] [Fintype ι]
    {f : ι → Y → ℝ} (hf : ∀ i, Measurable (f i)) :
    Measurable (fun y => ∏ i, f i y) := by
  classical
  have h (s : Finset ι) : Measurable (fun y => ∏ i ∈ s, f i y) := by
    induction s using Finset.induction_on with
    | empty => simpa only [Finset.prod_empty] using
        (measurable_const : Measurable (fun _ : Y => (1 : ℝ)))
    | @insert i s hi ih =>
      have he : (fun y : Y => ∏ j ∈ insert i s, f j y) =
          f i * (fun y : Y => ∏ j ∈ s, f j y) := by
        funext y
        change (∏ j ∈ insert i s, f j y) = f i y * (∏ j ∈ s, f j y)
        exact Finset.prod_insert hi
      rw [he]
      exact (hf i).mul ih
  exact h Finset.univ

/- ATTRIBUTION: after `abs_prod_le` of `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0), modified. -/
private theorem abs_prod_borne_aux {ι : Type*} [Fintype ι]
    (f : ι → ℝ) (C : ℝ) (hC : ∀ i, |f i| ≤ C) :
    |∏ i, f i| ≤ C ^ Fintype.card ι := by
  classical
  have h (s : Finset ι) : |∏ i ∈ s, f i| ≤ ∏ _i ∈ s, C := by
    induction s using Finset.induction_on with
    | empty => simp
    | @insert i s hi ih =>
      simp only [Finset.prod_insert hi, abs_mul]
      exact mul_le_mul (hC i) ih (abs_nonneg _) ((abs_nonneg _).trans (hC i))
  simpa only [Finset.prod_const, Finset.card_univ] using h Finset.univ

private def ajout_g {m : ℕ} (x : X) (V : Fin m → X) : Fin (m + 1) → X :=
  @Fin.cons m (fun _ : Fin (m + 1) => X) x V

private def ajout_d {m : ℕ} (V : Fin m → X) (z : X) : Fin (m + 1) → X :=
  @Fin.snoc m (fun _ : Fin (m + 1) => X) V z

private theorem ajout_g_zero_aux {m : ℕ} (x : X) (V : Fin m → X) :
    ajout_g x V 0 = x := by
  simp only [ajout_g, Fin.cons_zero]

private theorem ajout_g_succ_aux {m : ℕ} (x : X) (V : Fin m → X) (i : Fin m) :
    ajout_g x V i.succ = V i := by
  simp only [ajout_g, Fin.cons_succ]

private theorem ajout_d_last_aux {m : ℕ} (V : Fin m → X) (z : X) :
    ajout_d V z (Fin.last m) = z := by
  simp only [ajout_d, Fin.snoc_last]

private theorem ajout_d_cast_aux {m : ℕ} (V : Fin m → X) (z : X) (i : Fin m) :
    ajout_d V z i.castSucc = V i := by
  simp only [ajout_d, Fin.snoc_castSucc]

private theorem pi_split_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {m : ℕ} (F : (Fin (m + 1) → X) → ℝ) :
    (∫ W, F W ∂(Measure.pi fun _ => μ)) =
      ∫ p : X × (Fin m → X), F (ajout_g p.1 p.2)
        ∂(μ.prod (Measure.pi fun _ => μ)) := by
  let G : X × (Fin m → X) → ℝ := fun p => F (ajout_g p.1 p.2)
  have hp := measurePreserving_piFinSuccAbove
    (fun _ : Fin (m + 1) => μ) (0 : Fin (m + 1))
  change (∫ W, F W ∂(Measure.pi fun _ => μ)) =
    ∫ p, G p ∂(μ.prod (Measure.pi fun _ => μ))
  rw [← hp.integral_comp' G]
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun W => ?_
  change F W = F (ajout_g (W 0) (fun i => W ((0 : Fin (m + 1)).succAbove i)))
  apply congrArg F
  funext i
  refine Fin.cases ?_ (fun t => ?_) i
  · simp only [ajout_g_zero_aux]
  · simp [ajout_g_succ_aux]

/- ATTRIBUTION: after `integral_cons` of `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0), modified. -/
private theorem pi_split_fubini_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {m : ℕ} {F : (Fin (m + 1) → X) → ℝ} (hF : Measurable F)
    (C : ℝ) (hC : ∀ W, |F W| ≤ C) :
    (∫ W, F W ∂(Measure.pi fun _ => μ)) =
      ∫ x, ∫ V : Fin m → X, F (ajout_g x V) ∂(Measure.pi fun _ => μ) ∂μ := by
  have hm : Measurable (fun p : X × (Fin m → X) => ajout_g p.1 p.2) := by
    apply measurable_pi_lambda
    intro i
    refine Fin.cases ?_ (fun t => ?_) i
    · simpa only [ajout_g_zero_aux] using
        (measurable_fst : Measurable (fun p : X × (Fin m → X) => p.1))
    · simp only [ajout_g_succ_aux]
      exact (measurable_pi_apply t).comp measurable_snd
  have hi : Integrable (fun p : X × (Fin m → X) => F (ajout_g p.1 p.2))
      (μ.prod (Measure.pi fun _ => μ)) :=
    integrable_borne_aux _ (hF.comp hm) C (fun p => hC (ajout_g p.1 p.2))
  rw [pi_split_aux μ F]
  first
  | exact integral_prod _ hi
  | exact integral_prod hi

/- ATTRIBUTION: `chemin` and the lemmas on it follow `chain`, `chain_succ` and `chain_eq_iter` of `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0),
modified. -/
private def chemin (k : X → X → ℝ) (x z : X) {m : ℕ} (V : Fin m → X) : ℝ :=
  ∏ t : Fin (m + 1), k (ajout_g x V t) (ajout_d V z t)

private theorem chemin_mes_aux {k : X → X → ℝ} (hk : Borne k)
    (x z : X) (m : ℕ) : Measurable (chemin k x z : (Fin m → X) → ℝ) := by
  have h₁ (i : Fin (m + 1)) : Measurable (fun V : Fin m → X => ajout_g x V i) := by
    refine Fin.cases ?_ (fun t => ?_) i
    · simpa only [ajout_g_zero_aux] using
        (measurable_const : Measurable (fun _ : Fin m → X => x))
    · simpa only [ajout_g_succ_aux] using
        (measurable_pi_apply t : Measurable (fun V : Fin m → X => V t))
  have h₂ (i : Fin (m + 1)) : Measurable (fun V : Fin m → X => ajout_d V z i) := by
    refine Fin.lastCases ?_ (fun t => ?_) i
    · simpa only [ajout_d_last_aux] using
        (measurable_const : Measurable (fun _ : Fin m → X => z))
    · simpa only [ajout_d_cast_aux] using
        (measurable_pi_apply t : Measurable (fun V : Fin m → X => V t))
  unfold chemin
  exact mes_prod_aux (fun i => paire_mes hk (h₁ i) (h₂ i))

private theorem chemin_cons_aux (k : X → X → ℝ) (x y z : X)
    {m : ℕ} (V : Fin m → X) :
    chemin k x z (ajout_g y V) = k x y * chemin k y z V := by
  have hzero : ajout_d (ajout_g y V) z (0 : Fin (m + 2)) = y := by
    have h : (0 : Fin (m + 1)).castSucc = (0 : Fin (m + 2)) := by
      apply Fin.ext
      simp
    rw [← h, ajout_d_cast_aux, ajout_g_zero_aux]
  have htail (i : Fin (m + 1)) :
      ajout_d (ajout_g y V) z i.succ = ajout_d V z i := by
    refine Fin.lastCases ?_ (fun t => ?_) i
    · have h : (Fin.last m).succ = Fin.last (m + 1) := by
        apply Fin.ext
        rfl
      simp only [h, ajout_d_last_aux]
    · have h : t.castSucc.succ = t.succ.castSucc := by
        apply Fin.ext
        rfl
      simp only [h, ajout_d_cast_aux, ajout_g_succ_aux]
  change
    (∏ t : Fin (m + 2), k (ajout_g x (ajout_g y V) t) (ajout_d (ajout_g y V) z t)) =
      k x y * (∏ t : Fin (m + 1), k (ajout_g y V t) (ajout_d V z t))
  rw [Fin.prod_univ_succ]
  simp only [ajout_g_zero_aux, hzero, ajout_g_succ_aux, htail]

private theorem chemin_integral_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (m : ℕ) (x z : X) :
    (∫ V : Fin m → X, chemin k x z V ∂(Measure.pi fun _ => μ)) = iter μ k m x z := by
  induction m generalizing x z with
  | zero =>
    have h (V : Fin 0 → X) : chemin k x z V = k x z := by
      unfold chemin
      rw [Fin.prod_univ_one, ajout_g_zero_aux]
      have h0 : (0 : Fin 1) = Fin.last 0 := rfl
      rw [h0, ajout_d_last_aux]
    simp only [h, iter, integral_const_prob_aux]
  | succ m ih =>
    obtain ⟨C, hC⟩ := hk.borne
    have hb (W : Fin (m + 1) → X) :
        |chemin k x z W| ≤ C ^ Fintype.card (Fin (m + 2)) :=
      abs_prod_borne_aux (fun t : Fin (m + 2) => k (ajout_g x W t) (ajout_d W z t))
        C (fun t => hC (ajout_g x W t) (ajout_d W z t))
    rw [pi_split_fubini_aux μ (chemin_mes_aux hk x z (m + 1)) _ hb]
    change (∫ y, ∫ V : Fin m → X, chemin k x z (ajout_g y V)
      ∂(Measure.pi fun _ => μ) ∂μ) = ∫ y, k x y * iter μ k m y z ∂μ
    simp only [chemin_cons_aux, integral_const_mul, ih]

private theorem rotation_last_aux (m : ℕ) :
    finRotate (m + 1) (Fin.last m) = 0 := by
  first
  | exact finRotate_succ_apply_last m
  | exact finRotate_last m
  | simpa
  | rw [finRotate_succ_apply] <;> simpa
  | apply Fin.ext
    change (m + 1) % (m + 1) = 0
    exact Nat.mod_self _

private theorem rotation_cast_aux {m : ℕ} (i : Fin m) :
    finRotate (m + 1) i.castSucc = i.succ := by
  have hlt : i.val + 1 < m + 1 := Nat.succ_lt_succ i.isLt
  have hm : 1 < m + 1 := by omega
  first
  | exact finRotate_succ_apply_castSucc i
  | exact finRotate_apply_castSucc i
  | simpa
  | apply Fin.ext
    change (i.val + 1) % (m + 1) = i.val + 1
    exact Nat.mod_eq_of_lt hlt
  | rw [finRotate_succ_apply] <;> first
    | simpa
    | apply Fin.ext
      first
      | change (i.val + 1) % (m + 1) = i.val + 1
        exact Nat.mod_eq_of_lt hlt
      | change (i.val + 1 % (m + 1)) % (m + 1) = i.val + 1
        rw [Nat.mod_eq_of_lt hm, Nat.mod_eq_of_lt hlt]

private theorem cycle_cons_aux (k : X → X → ℝ) (x : X) {m : ℕ} (V : Fin m → X) :
    (∏ t : Fin (m + 1), k (ajout_g x V t) (ajout_g x V (finRotate (m + 1) t))) =
      chemin k x x V := by
  unfold chemin
  apply Finset.prod_congr rfl
  intro i _
  apply congrArg (k (ajout_g x V i))
  refine Fin.lastCases ?_ (fun t => ?_) i
  · simp only [rotation_last_aux, ajout_g_zero_aux, ajout_d_last_aux]
  · simp only [rotation_cast_aux, ajout_g_succ_aux, ajout_d_cast_aux]

/- ATTRIBUTION: after `cyc_succ` of `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0), modified. -/
private theorem cyc_succ_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (m : ℕ) :
    cyc μ k (m + 1) = ∫ x, iter μ k m x x ∂μ := by
  let F : (Fin (m + 1) → X) → ℝ :=
    fun W => ∏ t, k (W t) (W (finRotate (m + 1) t))
  have hm : Measurable F :=
    mes_prod_aux (fun t =>
      paire_mes hk (measurable_pi_apply t) (measurable_pi_apply (finRotate (m + 1) t)))
  obtain ⟨C, hC⟩ := hk.borne
  have hb (W : Fin (m + 1) → X) : |F W| ≤ C ^ Fintype.card (Fin (m + 1)) :=
    abs_prod_borne_aux _ C (fun t => hC (W t) (W (finRotate (m + 1) t)))
  change (∫ W, F W ∂(Measure.pi fun _ => μ)) = _
  rw [pi_split_fubini_aux μ hm _ hb]
  simp only [F, cycle_cons_aux, chemin_integral_aux μ hk]

/- ATTRIBUTION: after `cyc_even` of `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0), modified. -/
theorem cyc_pair (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Borne k)
    (hsym : ∀ x y, k x y = k y x) (j : ℕ) (hj : 1 ≤ j) :
    cyc μ k (2 * j) = hs μ (iter μ k (j - 1)) := by
  have hlen : 2 * j = (j - 1 + (j - 1) + 1) + 1 := by omega
  rw [hlen, cyc_succ_aux μ hk, iter_add_aux μ hk]
  unfold conv hs
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun x => ?_
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun y => ?_
  change iter μ k (j - 1) x y * iter μ k (j - 1) y x =
    iter μ k (j - 1) x y ^ 2
  rw [iter_symm_aux μ hk hsym (j - 1) y x, pow_two]

end ChaineHaar.Noyau

end

end

-- ===== Part: the transfer kernel between two time slices =====
section
noncomputable section

namespace ChaineHaar.Noyau

open MeasureTheory

variable {X : Type*} [MeasurableSpace X]

end ChaineHaar.Noyau

end

noncomputable section

namespace ChaineHaar.Haar

open MeasureTheory BoiteWilson

/- NOTE (transfer kernel). `mesTranche a b c` is the product Haar measure on the links of the spatial slice a × b × c. `noyauT β a b c x y` is the
one-step transfer kernel between two slice fields x and y: the square roots of the spatial weights of x and of y, times the integral over the
temporal links h of the weight of the temporal plaquettes between x and y. -/
def mesTranche (a b c : ℕ) : Measure (Lien3 a b c → unitary (Quaternion ℝ)) :=
  Measure.pi fun _ : Lien3 a b c => haarSU2

def noyauT (β : ℝ) (a b c : ℕ) (x y : Lien3 a b c → unitary (Quaternion ℝ)) : ℝ :=
  Real.sqrt (TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) x) *
    (∫ h, TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) x h y
      ∂(Measure.pi fun _ : Site3 a b c => haarSU2)) *
    Real.sqrt (TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) y)

private theorem cyc_integrable_of_continuous_comp
    {Ω Y : Type*} [MeasurableSpace Ω]
    [TopologicalSpace Y] [CompactSpace Y] [MeasurableSpace Y] [OpensMeasurableSpace Y]
    (μ : Measure Ω) [IsFiniteMeasure μ] {w : Y → ℝ} {g : Ω → Y}
    (hw : Continuous w) (hg : Measurable g) :
    Integrable (w ∘ g) μ := by
  have hbdd : BddAbove (Set.range (fun y => ‖w y‖)) := by
    first
    | exact (isCompact_range hw.norm).bddAbove
    | simpa only [Set.image_univ] using (isCompact_univ.image hw.norm).bddAbove
  obtain ⟨C, hC⟩ := hbdd
  have hb : ∀ᵐ x ∂μ, ‖(w ∘ g) x‖ ≤ C :=
    Filter.Eventually.of_forall fun x => hC (Set.mem_range_self (g x))
  have hm : AEStronglyMeasurable (w ∘ g) μ :=
    (hw.measurable.comp hg).aestronglyMeasurable
  first
  | exact (integrable_const (μ := μ) C).mono' hm hb
  | exact Integrable.of_bound hm C hb

private theorem cyc_continuous_temporal
    {Ω : Type*} [TopologicalSpace Ω] (β : ℝ) (a b c : ℕ)
    {x y : Ω → Lien3 a b c → unitary (Quaternion ℝ)}
    {h : Ω → Site3 a b c → unitary (Quaternion ℝ)}
    (hx : Continuous x) (hh : Continuous h) (hy : Continuous y) :
    Continuous (fun p =>
      TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) (x p) (h p) (y p)) := by
  have hRe : Continuous (fun q : Quaternion ℝ => q.re) := by
    first
    | exact Quaternion.continuous_re
    | exact Quaternion.continuous_re _
    | exact Quaternion.lipschitzWith_re.continuous
  have hW : Continuous (WilsonQuat.wilsonW β) := by
    unfold WilsonQuat.wilsonW
    exact Real.continuous_exp.comp (continuous_const.mul (hRe.comp continuous_subtype_val))
  unfold TransfertFini.temporal
  first
  | refine continuous_finsetProd _ ?_
  | refine continuous_finset_prod _ ?_
  intro e _
  have hxe : Continuous (fun p => x p e) := (continuous_apply e).comp hx
  have hye : Continuous (fun p => y p e) := (continuous_apply e).comp hy
  have hd : Continuous (fun p => h p ((slice3 a b c).dst e)) :=
    (continuous_apply ((slice3 a b c).dst e)).comp hh
  have hs : Continuous (fun p => h p ((slice3 a b c).src e)) :=
    (continuous_apply ((slice3 a b c).src e)).comp hh
  exact hW.comp (((hxe.mul hd).mul hye.inv).mul hs.inv)

private theorem cyc_suivant_eq_finRotate {n : ℕ} (t : Fin n) :
    suivant t = finRotate n t := by
  cases n with
  | zero => exact Fin.elim0 t
  | succ n =>
    rw [finRotate_succ_apply] <;> apply Fin.ext
    all_goals
      first
      | rfl
      | change (t.val + 1) % (n + 1) =
          (t.val + 1 % (n + 1)) % (n + 1)
        first
        | rw [Nat.add_mod_mod]
        | cases n with
          | zero => simp
          | succ n => rw [Nat.mod_eq_of_lt (show 1 < n.succ + 1 by omega)]

/- NOTE (trace formula). The partition function of the box a × b × c × d is the cyclic integral of d copies of the transfer kernel, that is, the
trace of its d-th power.
ATTRIBUTION: the statement corresponds to `RectTransfer.ZR_eq_cyc` of "Entroptics Mass Gap" (Sessford, Apache-2.0), for another form of the
lattice and of the kernel. -/
theorem ZHaar_cyc (β : ℝ) (a b c d : ℕ) :
    ZHaar β a b c d = Noyau.cyc (mesTranche a b c) (noyauT β a b c) d := by
  classical
  let μx : Measure (Fin d → Lien3 a b c → unitary (Quaternion ℝ)) :=
    Measure.pi fun _ : Fin d => mesTranche a b c
  let μh : Measure (Site3 a b c → unitary (Quaternion ℝ)) :=
    Measure.pi fun _ : Site3 a b c => haarSU2
  let ν : Measure (Fin d → Site3 a b c → unitary (Quaternion ℝ)) :=
    Measure.pi fun _ : Fin d => μh
  haveI : IsProbabilityMeasure μx := by
    dsimp only [μx, mesTranche]
    infer_instance
  haveI : IsProbabilityMeasure μh := by
    dsimp only [μh]
    infer_instance
  haveI : IsProbabilityMeasure ν := by
    dsimp only [ν]
    infer_instance
  let D := TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β)
  let T := TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β)
  let A := fun x y => ∫ h, T x h y ∂μh
  let F : TranchePair a b c d → ℝ :=
    fun p => ∏ t : Fin d, (D (p.1 t) * T (p.1 t) (p.2 t) (p.1 (suivant t)))

  have hD0 (x : Lien3 a b c → unitary (Quaternion ℝ)) : 0 ≤ D x := by
    dsimp only [D, TransfertFini.spatial, WilsonQuat.wilsonW]
    exact Finset.prod_nonneg fun _ _ => (Real.exp_pos _).le

  have hFi : Integrable F (μx.prod ν) := by
    let w : Config4 (unitary (Quaternion ℝ)) a b c d → ℝ :=
      poids4 (WilsonQuat.wilsonW β) a b c d
    let g : TranchePair a b c d → Config4 (unitary (Quaternion ℝ)) a b c d :=
      fun p => configDe p.1 p.2
    have hw : Continuous w := continuous_poidsGen (pas4 a b c d) β
    have hg : Measurable g := (measurePreserving_configDe a b c d).measurable
    have hFg : F = w ∘ g := by
      funext p
      exact (ChaineHaar.Geo.poids4_decode (WilsonQuat.wilsonW β) a b c d p.1 p.2).symm
    rw [hFg]
    exact cyc_integrable_of_continuous_comp (μx.prod ν) hw hg

  have hinner (xs : Fin d → Lien3 a b c → unitary (Quaternion ℝ)) :
      (∫ hs, F (xs, hs) ∂ν) =
        (∏ t : Fin d, D (xs t)) * (∏ t : Fin d, A (xs t) (xs (suivant t))) := by
    let f : Fin d → (Site3 a b c → unitary (Quaternion ℝ)) → ℝ :=
      fun t h => T (xs t) h (xs (suivant t))
    have hfc (t : Fin d) : Continuous (f t) :=
      cyc_continuous_temporal (Ω := Site3 a b c → unitary (Quaternion ℝ)) β a b c
        (x := fun _ => xs t) (h := id) (y := fun _ => xs (suivant t))
        continuous_const continuous_id continuous_const
    have hfi (t : Fin d) : Integrable (f t) μh :=
      cyc_integrable_of_continuous_comp (g := id) μh (hfc t) measurable_id
    have hprod :
        (∫ hs, (∏ t : Fin d, f t (hs t)) ∂ν) =
          ∏ t : Fin d, (∫ h, f t h ∂μh) := by
      dsimp only [ν]
      apply MeasureTheory.integral_fintype_prod_eq_prod <;>
        first
        | exact hfi
        | exact fun t => (hfc t).aestronglyMeasurable
        | exact fun t => (hfc t).measurable.aestronglyMeasurable
        | exact fun t => (hfc t).measurable.aemeasurable
        | exact fun t => (hfc t).measurable
        | infer_instance
    calc
      (∫ hs, F (xs, hs) ∂ν) =
          ∫ hs, (∏ t : Fin d, D (xs t)) * (∏ t : Fin d, f t (hs t)) ∂ν := by
        apply integral_congr_ae
        exact Filter.Eventually.of_forall fun hs => by
          change (∏ t : Fin d, (D (xs t) * f t (hs t))) = _
          rw [Finset.prod_mul_distrib]
      _ = (∏ t : Fin d, D (xs t)) * (∫ hs, (∏ t : Fin d, f t (hs t)) ∂ν) := by
        first
        | exact integral_mul_left _ _
        | exact integral_const_mul _ _
        | apply integral_mul_left
        | apply integral_const_mul
        | simp only [← smul_eq_mul, integral_smul]
      _ = _ := by rw [hprod] <;> rfl

  have hcycle (xs : Fin d → Lien3 a b c → unitary (Quaternion ℝ)) :
      (∏ t : Fin d, D (xs t)) * (∏ t : Fin d, A (xs t) (xs (suivant t))) =
        ∏ t : Fin d, noyauT β a b c (xs t) (xs (finRotate d t)) := by
    let s : Fin d → ℝ := fun t => Real.sqrt (D (xs t))
    have hs : (∏ t : Fin d, D (xs t)) =
        (∏ t : Fin d, s t) * (∏ t : Fin d, s t) := by
      calc
        _ = ∏ t : Fin d, (s t * s t) := by
          apply Finset.prod_congr rfl
          intro t _
          exact (Real.mul_self_sqrt (hD0 (xs t))).symm
        _ = _ := by rw [Finset.prod_mul_distrib]
    have hrot : (∏ t : Fin d, s (finRotate d t)) = ∏ t : Fin d, s t :=
      Equiv.prod_comp (finRotate d) s
    have hA : (∏ t : Fin d, A (xs t) (xs (suivant t))) =
        ∏ t : Fin d, A (xs t) (xs (finRotate d t)) := by
      simp only [cyc_suivant_eq_finRotate]
    change _ = ∏ t : Fin d, (s t * A (xs t) (xs (finRotate d t)) * s (finRotate d t))
    simp only [hs, hA, Finset.prod_mul_distrib, hrot] <;> ac_rfl

  rw [ZHaar_tranches]
  change (∫ p, F p ∂(μx.prod ν)) = _
  calc
    _ = ∫ xs, (∫ hs, F (xs, hs) ∂ν) ∂μx := by
      first
      | exact integral_prod F hFi
      | exact integral_prod hFi
      | apply integral_prod <;> exact hFi
    _ = ∫ xs, (∏ t : Fin d, noyauT β a b c (xs t) (xs (finRotate d t))) ∂μx := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun xs => (hinner xs).trans (hcycle xs)
    _ = _ := rfl

end ChaineHaar.Haar

end

end

-- ===== Part: trace facts from an eigenfunction =====
section
/-! Bounded kernels on a probability space (continued). -/

noncomputable section

namespace ChaineHaar.Noyau

open MeasureTheory

variable {X : Type*} [MeasurableSpace X]

set_option maxHeartbeats 1000000

private structure AuxCtl {S : Type*} [MeasurableSpace S] (f : S → ℝ) : Prop where
  mes : Measurable f
  bd : ∃ C : ℝ, 0 ≤ C ∧ ∀ s, |f s| ≤ C

section Auxiliaires

variable {S T U : Type*} [MeasurableSpace S] [MeasurableSpace T] [MeasurableSpace U]

private theorem aux_meas_pair {f : S → T} {g : S → U}
    (hf : Measurable f) (hg : Measurable g) : Measurable (fun s => (f s, g s)) := by
  first
  | exact hf.prodMk hg
  | exact hf.prod_mk hg

private theorem AuxCtl.of_bound {f : S → ℝ} (hf : Measurable f)
    (h : ∃ C : ℝ, ∀ s, |f s| ≤ C) : AuxCtl f := by
  obtain ⟨C, hC⟩ := h
  exact ⟨hf, ⟨max C 0, le_max_right _ _, fun s => (hC s).trans (le_max_left _ _)⟩⟩

private theorem AuxCtl.comp {f : T → ℝ} (hf : AuxCtl f)
    {g : S → T} (hg : Measurable g) : AuxCtl (fun s => f (g s)) := by
  obtain ⟨C, hC, h⟩ := hf.bd
  exact ⟨hf.mes.comp hg, ⟨C, hC, fun s => h (g s)⟩⟩

private theorem AuxCtl.cutLeft {f : S × T → ℝ} (hf : AuxCtl f) (s : S) :
    AuxCtl (fun t => f (s, t)) :=
  hf.comp (aux_meas_pair measurable_const measurable_id)

private theorem AuxCtl.cutRight {f : S × T → ℝ} (hf : AuxCtl f) (t : T) :
    AuxCtl (fun s => f (s, t)) :=
  hf.comp (aux_meas_pair measurable_id measurable_const)

private theorem AuxCtl.flip {f : S × T → ℝ} (hf : AuxCtl f) :
    AuxCtl (fun p : T × S => f (p.2, p.1)) :=
  hf.comp (aux_meas_pair measurable_snd measurable_fst)

private theorem AuxCtl.mul {f g : S → ℝ} (hf : AuxCtl f) (hg : AuxCtl g) :
    AuxCtl (fun s => f s * g s) := by
  obtain ⟨C, hC, hF⟩ := hf.bd
  obtain ⟨D, hD, hG⟩ := hg.bd
  refine ⟨hf.mes.mul hg.mes, ⟨C * D, mul_nonneg hC hD, ?_⟩⟩
  intro s
  rw [abs_mul]
  exact mul_le_mul (hF s) (hG s) (abs_nonneg _) hC

private theorem AuxCtl.add {f g : S → ℝ} (hf : AuxCtl f) (hg : AuxCtl g) :
    AuxCtl (fun s => f s + g s) := by
  obtain ⟨C, hC, hF⟩ := hf.bd
  obtain ⟨D, hD, hG⟩ := hg.bd
  refine ⟨hf.mes.add hg.mes, ⟨C + D, add_nonneg hC hD, ?_⟩⟩
  intro s
  calc
    |f s + g s| ≤ |f s| + |g s| := by
      simpa only [Real.norm_eq_abs] using norm_add_le (f s) (g s)
    _ ≤ C + D := add_le_add (hF s) (hG s)

private theorem AuxCtl.neg {f : S → ℝ} (hf : AuxCtl f) : AuxCtl (fun s => -f s) := by
  obtain ⟨C, hC, hF⟩ := hf.bd
  exact ⟨hf.mes.neg, ⟨C, hC, fun s => by simpa only [abs_neg] using hF s⟩⟩

private theorem AuxCtl.sub {f g : S → ℝ} (hf : AuxCtl f) (hg : AuxCtl g) :
    AuxCtl (fun s => f s - g s) := by
  simpa only [sub_eq_add_neg] using hf.add hg.neg

private theorem AuxCtl.sq {f : S → ℝ} (hf : AuxCtl f) : AuxCtl (fun s => f s ^ 2) := by
  simpa only [pow_two] using hf.mul hf

private theorem AuxCtl.scale {f : S → ℝ} (hf : AuxCtl f) (d : ℝ) :
    AuxCtl (fun s => d * f s) := by
  have hd : AuxCtl (fun _ : S => d) :=
    ⟨measurable_const, ⟨|d|, abs_nonneg _, fun _ => le_rfl⟩⟩
  exact hd.mul hf

private theorem AuxCtl.integrable {f : S → ℝ} (hf : AuxCtl f)
    (μ : Measure S) [IsFiniteMeasure μ] : Integrable f μ := by
  obtain ⟨C, _, hC⟩ := hf.bd
  have h : ∀ᵐ s ∂μ, ‖f s‖ ≤ C :=
    Filter.Eventually.of_forall (fun s => by simpa only [Real.norm_eq_abs] using hC s)
  first
  | exact Integrable.of_bound hf.mes.aestronglyMeasurable C h
  | exact memLp_one_iff_integrable.mp (MemLp.of_bound hf.mes.aestronglyMeasurable C h)

private theorem aux_integral_const_mul (μ : Measure S) (d : ℝ) (f : S → ℝ) :
    (∫ s, d * f s ∂μ) = d * (∫ s, f s ∂μ) := by
  first
  | exact MeasureTheory.integral_const_mul d f
  | exact MeasureTheory.integral_const_mul f d
  | change (∫ s, d • f s ∂μ) = d • (∫ s, f s ∂μ)
    first
    | exact MeasureTheory.integral_smul d f
    | exact MeasureTheory.integral_smul d
    | rw [MeasureTheory.integral_smul]

private theorem aux_integral_mul_const (μ : Measure S) (d : ℝ) (f : S → ℝ) :
    (∫ s, f s * d ∂μ) = (∫ s, f s ∂μ) * d := by
  calc
    (∫ s, f s * d ∂μ) = ∫ s, d * f s ∂μ :=
      integral_congr_ae (Filter.Eventually.of_forall (fun s => mul_comm (f s) d))
    _ = d * (∫ s, f s ∂μ) := aux_integral_const_mul μ d f
    _ = _ := mul_comm _ _

private theorem AuxCtl.integ {f : S × T → ℝ} (hf : AuxCtl f)
    (ν : Measure T) [IsProbabilityMeasure ν] : AuxCtl (fun s => ∫ t, f (s, t) ∂ν) := by
  refine ⟨?_, ?_⟩
  · first
    | exact Measurable.integral_prod_right' hf.mes
    | exact Measurable.integral_prod_right hf.mes
    | exact Measurable.integral_prod_right' ν hf.mes
    | exact Measurable.integral_prod_right ν hf.mes
    | exact Measurable.integral_prod_right' hf.mes ν
    | exact Measurable.integral_prod_right hf.mes ν
    | apply StronglyMeasurable.measurable
      first
      | exact StronglyMeasurable.integral_prod_right' hf.mes.stronglyMeasurable
      | exact StronglyMeasurable.integral_prod_right hf.mes.stronglyMeasurable
      | exact StronglyMeasurable.integral_prod_right' ν hf.mes.stronglyMeasurable
      | exact StronglyMeasurable.integral_prod_right ν hf.mes.stronglyMeasurable
  · obtain ⟨C, hC, h⟩ := hf.bd
    refine ⟨C, hC, fun s => ?_⟩
    have hi := (hf.cutLeft s).integrable ν
    calc
      |∫ t, f (s, t) ∂ν| = ‖∫ t, f (s, t) ∂ν‖ := (Real.norm_eq_abs _).symm
      _ ≤ ∫ t, ‖f (s, t)‖ ∂ν := by
        first
        | exact norm_integral_le_integral_norm _
        | exact norm_integral_le_integral_norm
      _ ≤ ∫ _ : T, C ∂ν :=
        integral_mono hi.norm (integrable_const C)
          (fun t => by simpa only [Real.norm_eq_abs] using h (s, t))
      _ = C := by simp

private theorem AuxCtl.swap {f : S × T → ℝ} (hf : AuxCtl f)
    (μ : Measure S) (ν : Measure T) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] :
    (∫ s, ∫ t, f (s, t) ∂ν ∂μ) = ∫ t, ∫ s, f (s, t) ∂μ ∂ν := by
  have hi : Integrable (Function.uncurry (fun s t => f (s, t))) (μ.prod ν) :=
    hf.integrable (μ.prod ν)
  first
  | exact integral_integral_swap hi
  | exact integral_integral_swap (f := fun s t => f (s, t)) hi
  | exact integral_integral_swap (μ := μ) (ν := ν) hi
  | exact (integral_integral_swap hi).symm

private theorem aux_cs (μ : Measure S) [IsProbabilityMeasure μ]
    {f g : S → ℝ} (hf : AuxCtl f) (hg : AuxCtl g) :
    (∫ s, f s * g s ∂μ) ^ 2 ≤ (∫ s, f s ^ 2 ∂μ) * (∫ s, g s ^ 2 ∂μ) := by
  let A := ∫ s, f s ^ 2 ∂μ
  let B := ∫ s, g s ^ 2 ∂μ
  let M := ∫ s, f s * g s ∂μ
  have hB : 0 ≤ B := integral_nonneg (fun s => sq_nonneg (g s))
  have hquad (t : ℝ) : 0 ≤ A - 2 * t * M + t ^ 2 * B := by
    have hpoint (s : S) :
        (f s - t * g s) ^ 2 = f s ^ 2 - (2 * t) * (f s * g s) + t ^ 2 * g s ^ 2 := by
      ring
    have h₁ := hf.sq
    have h₂ := (hf.mul hg).scale (2 * t)
    have h₃ := hg.sq.scale (t ^ 2)
    have h : 0 ≤ ∫ s, f s ^ 2 - (2 * t) * (f s * g s) + t ^ 2 * g s ^ 2 ∂μ :=
      integral_nonneg (fun s => by rw [← hpoint s]; exact sq_nonneg _)
    rw [integral_add ((h₁.sub h₂).integrable μ) (h₃.integrable μ),
      integral_sub (h₁.integrable μ) (h₂.integrable μ),
      aux_integral_const_mul μ (2 * t) (fun s => f s * g s),
      aux_integral_const_mul μ (t ^ 2) (fun s => g s ^ 2)] at h
    exact h
  change M ^ 2 ≤ A * B
  by_cases hb : B = 0
  · by_cases hm : M = 0
    · rw [hb, hm] <;> norm_num
    · have ht := hquad ((A + 1) / (2 * M))
      have he : 2 * ((A + 1) / (2 * M)) * M = A + 1 := by
        field_simp [hm] <;> ring
      rw [hb, he] at ht
      simp only [mul_zero, add_zero] at ht
      linarith only [ht]
  · have ht := mul_nonneg hB (hquad (M / B))
    have he : B * (A - 2 * (M / B) * M + (M / B) ^ 2 * B) = A * B - M ^ 2 := by
      field_simp [hb] <;> ring
    rw [he] at ht
    exact sub_nonneg.mp ht

end Auxiliaires

private theorem aux_of_borne {k : X → X → ℝ} (hk : Borne k) :
    AuxCtl (Function.uncurry k) := by
  obtain ⟨C, hC⟩ := hk.borne
  exact AuxCtl.of_bound hk.mes ⟨C, fun p => hC p.1 p.2⟩

private theorem aux_to_borne {k : X → X → ℝ} (hk : AuxCtl (Function.uncurry k)) :
    Borne k := by
  obtain ⟨C, _, hC⟩ := hk.bd
  exact ⟨hk.mes, ⟨C, fun x z => hC (x, z)⟩⟩

private theorem aux_conv (μ : Measure X) [IsProbabilityMeasure μ] {a b : X → X → ℝ}
    (ha : AuxCtl (Function.uncurry a)) (hb : AuxCtl (Function.uncurry b)) :
    AuxCtl (Function.uncurry (conv μ a b)) := by
  have h₁ : AuxCtl (fun p : (X × X) × X => a p.1.1 p.2) :=
    ha.comp (aux_meas_pair (measurable_fst.comp measurable_fst) measurable_snd)
  have h₂ : AuxCtl (fun p : (X × X) × X => b p.2 p.1.2) :=
    hb.comp (aux_meas_pair measurable_snd (measurable_snd.comp measurable_fst))
  exact (h₁.mul h₂).integ μ

private theorem aux_iter (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : AuxCtl (Function.uncurry k)) (i : ℕ) :
    AuxCtl (Function.uncurry (iter μ k i)) := by
  induction i with
  | zero => exact hk
  | succ i ih => exact aux_conv μ hk ih

private theorem aux_conv_assoc (μ : Measure X) [IsProbabilityMeasure μ] {a b d : X → X → ℝ}
    (ha : AuxCtl (Function.uncurry a)) (hb : AuxCtl (Function.uncurry b))
    (hd : AuxCtl (Function.uncurry d)) :
    conv μ (conv μ a b) d = conv μ a (conv μ b d) := by
  funext x z
  have h : AuxCtl (fun p : X × X => (a x p.1 * b p.1 p.2) * d p.2 z) :=
    (((ha.cutLeft x).comp measurable_fst).mul hb).mul
      ((hd.cutRight z).comp measurable_snd)
  calc
    conv μ (conv μ a b) d x z =
        ∫ t, ∫ y, (a x y * b y t) * d t z ∂μ ∂μ := by
      simp only [conv]
      apply integral_congr_ae
      exact Filter.Eventually.of_forall
        (fun t => (aux_integral_mul_const μ (d t z) (fun y => a x y * b y t)).symm)
    _ = ∫ y, ∫ t, (a x y * b y t) * d t z ∂μ ∂μ := (h.swap μ μ).symm
    _ = conv μ a (conv μ b d) x z := by
      simp only [conv, mul_assoc]
      apply integral_congr_ae
      exact Filter.Eventually.of_forall
        (fun y => aux_integral_const_mul μ (a x y) (fun t => b y t * d t z))

/- ATTRIBUTION: after `iter_add` of `MassGap/KernelPower.lean` (Sessford, Apache-2.0), modified. -/
private theorem aux_iter_mul (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : AuxCtl (Function.uncurry k)) (i l : ℕ) :
    iter μ k (i + l + 1) = conv μ (iter μ k i) (iter μ k l) := by
  induction i with
  | zero => simpa only [Nat.zero_add] using
      (show iter μ k (l + 1) = conv μ (iter μ k 0) (iter μ k l) from rfl)
  | succ i ih =>
      have hi : i.succ + l + 1 = (i + l + 1) + 1 := by omega
      rw [hi]
      change conv μ k (iter μ k (i + l + 1)) =
        conv μ (conv μ k (iter μ k i)) (iter μ k l)
      rw [ih, aux_conv_assoc μ hk (aux_iter μ hk i) (aux_iter μ hk l)]

private theorem aux_conv_add_left (μ : Measure X) [IsProbabilityMeasure μ] {a b d : X → X → ℝ}
    (ha : AuxCtl (Function.uncurry a)) (hb : AuxCtl (Function.uncurry b))
    (hd : AuxCtl (Function.uncurry d)) (x z : X) :
    conv μ (fun u v => a u v + b u v) d x z = conv μ a d x z + conv μ b d x z := by
  simp only [conv, add_mul]
  exact integral_add (((ha.cutLeft x).mul (hd.cutRight z)).integrable μ)
    (((hb.cutLeft x).mul (hd.cutRight z)).integrable μ)

private theorem aux_conv_add_right (μ : Measure X) [IsProbabilityMeasure μ] {a b d : X → X → ℝ}
    (ha : AuxCtl (Function.uncurry a)) (hb : AuxCtl (Function.uncurry b))
    (hd : AuxCtl (Function.uncurry d)) (x z : X) :
    conv μ a (fun u v => b u v + d u v) x z = conv μ a b x z + conv μ a d x z := by
  simp only [conv, mul_add]
  exact integral_add (((ha.cutLeft x).mul (hb.cutRight z)).integrable μ)
    (((ha.cutLeft x).mul (hd.cutRight z)).integrable μ)

private theorem aux_conv_scale_left (μ : Measure X) (d : ℝ) (a b : X → X → ℝ) (x z : X) :
    conv μ (fun u v => d * a u v) b x z = d * conv μ a b x z := by
  simp only [conv, mul_assoc]
  exact aux_integral_const_mul μ d (fun y => a x y * b y z)

private theorem aux_conv_scale_right (μ : Measure X) (d : ℝ) (a b : X → X → ℝ) (x z : X) :
    conv μ a (fun u v => d * b u v) x z = d * conv μ a b x z := by
  calc
    conv μ a (fun u v => d * b u v) x z = ∫ y, d * (a x y * b y z) ∂μ := by
      unfold conv
      apply integral_congr_ae
      exact Filter.Eventually.of_forall (fun y => by ring)
    _ = d * conv μ a b x z :=
      aux_integral_const_mul μ d (fun y => a x y * b y z)

private theorem aux_hs_nonneg (μ : Measure X) (h : X → X → ℝ) : 0 ≤ hs μ h := by
  exact integral_nonneg (fun x => integral_nonneg (fun z => sq_nonneg (h x z)))

private theorem aux_hs_quad (μ : Measure X) [IsProbabilityMeasure μ] {k h : X → X → ℝ}
    (hk : AuxCtl (Function.uncurry k)) (hh : AuxCtl (Function.uncurry h)) {c : ℝ}
    (Q : ∀ g : X → ℝ, Measurable g → (∃ B : ℝ, ∀ y, |g y| ≤ B) →
      (∫ x, (∫ y, k x y * g y ∂μ) ^ 2 ∂μ) ≤ c ^ 2 * (∫ x, g x ^ 2 ∂μ)) :
    hs μ (conv μ k h) ≤ c ^ 2 * hs μ h := by
  have h₁ : AuxCtl (fun p : X × X => conv μ k h p.1 p.2 ^ 2) :=
    (aux_conv μ hk hh).sq
  have h₂ : AuxCtl (fun p : X × X => h p.1 p.2 ^ 2) := hh.sq
  have h₃ := (h₂.flip.integ μ).scale (c ^ 2)
  calc
    hs μ (conv μ k h) = ∫ z, ∫ x, conv μ k h x z ^ 2 ∂μ ∂μ := h₁.swap μ μ
    _ ≤ ∫ z, c ^ 2 * (∫ y, h y z ^ 2 ∂μ) ∂μ := by
      apply integral_mono ((h₁.flip.integ μ).integrable μ) (h₃.integrable μ)
      intro z
      obtain ⟨B, _, hB⟩ := (hh.cutRight z).bd
      exact Q (fun y => h y z) (hh.cutRight z).mes ⟨B, hB⟩
    _ = c ^ 2 * hs μ h := by
      rw [aux_integral_const_mul μ (c ^ 2) (fun z => ∫ y, h y z ^ 2 ∂μ)]
      exact congrArg (fun t : ℝ => c ^ 2 * t) (h₂.swap μ μ).symm

private theorem aux_hs_split (μ : Measure X) [IsProbabilityMeasure μ]
    {f R : X → X → ℝ} {φ : X → ℝ} {D : ℝ}
    (hR : AuxCtl (Function.uncurry R)) (hφ : AuxCtl φ)
    (hnorm : (∫ x, φ x ^ 2 ∂μ) = 1)
    (horth : ∀ x, (∫ z, R x z * φ z ∂μ) = 0)
    (hsplit : ∀ x z, f x z = D * (φ x * φ z) + R x z) :
    hs μ f = D ^ 2 + hs μ R := by
  have hx (x : X) : (∫ z, f x z ^ 2 ∂μ) = D ^ 2 * φ x ^ 2 + (∫ z, R x z ^ 2 ∂μ) := by
    have b₁ : AuxCtl (fun z => (D * φ x) ^ 2 * φ z ^ 2) :=
      hφ.sq.scale ((D * φ x) ^ 2)
    have b₂ : AuxCtl (fun z => (2 * (D * φ x)) * (R x z * φ z)) :=
      ((hR.cutLeft x).mul hφ).scale (2 * (D * φ x))
    have b₃ : AuxCtl (fun z => R x z ^ 2) := (hR.cutLeft x).sq
    calc
      (∫ z, f x z ^ 2 ∂μ) =
          ∫ z, ((D * φ x) ^ 2 * φ z ^ 2 +
            (2 * (D * φ x)) * (R x z * φ z)) + R x z ^ 2 ∂μ := by
        apply integral_congr_ae
        refine Filter.Eventually.of_forall (fun z => ?_)
        change f x z ^ 2 =
          (D * φ x) ^ 2 * φ z ^ 2 + (2 * (D * φ x)) * (R x z * φ z) + R x z ^ 2
        rw [hsplit x z]
        ring
      _ = (∫ z, (D * φ x) ^ 2 * φ z ^ 2 + (2 * (D * φ x)) * (R x z * φ z) ∂μ) +
          (∫ z, R x z ^ 2 ∂μ) :=
        integral_add ((b₁.add b₂).integrable μ) (b₃.integrable μ)
      _ = _ := by
        rw [integral_add (b₁.integrable μ) (b₂.integrable μ),
          aux_integral_const_mul μ ((D * φ x) ^ 2) (fun z => φ z ^ 2),
          aux_integral_const_mul μ (2 * (D * φ x)) (fun z => R x z * φ z),
          hnorm, horth x]
        simp only [mul_zero, add_zero, mul_one, mul_pow]
  have b₁ : AuxCtl (fun x => D ^ 2 * φ x ^ 2) := hφ.sq.scale (D ^ 2)
  have b₂ : AuxCtl (fun x => ∫ z, R x z ^ 2 ∂μ) := hR.sq.integ μ
  calc
    hs μ f = ∫ x, D ^ 2 * φ x ^ 2 + (∫ z, R x z ^ 2 ∂μ) ∂μ :=
      integral_congr_ae (Filter.Eventually.of_forall hx)
    _ = (∫ x, D ^ 2 * φ x ^ 2 ∂μ) + hs μ R :=
      integral_add (b₁.integrable μ) (b₂.integrable μ)
    _ = D ^ 2 + hs μ R := by
      rw [aux_integral_const_mul μ (D ^ 2) (fun x => φ x ^ 2), hnorm, mul_one]

private theorem aux_normalize (A B : ℝ) (hA : A ≠ 0) :
    A ^ 2 + B ^ 2 = A ^ 2 * (1 + ((A + B) / A - 1) ^ 2) := by
  have hdiv : (A + B) / A - 1 = B / A := by
    field_simp [hA] <;> ring
  rw [hdiv]
  field_simp [hA] <;> ring

/- ATTRIBUTION: name and statement of `hs_conv_le_mul` of `MassGap/KernelPower.lean` (Sessford, Apache-2.0), modified (`Borne` for `Bdd`, explicit μ,
another proof). -/
theorem hs_conv_le_mul (μ : Measure X) [IsProbabilityMeasure μ] {a c : X → X → ℝ}
    (ha : Borne a) (hc : Borne c) :
    hs μ (conv μ a c) ≤ hs μ a * hs μ c := by
  let A : X → ℝ := fun x => ∫ y, a x y ^ 2 ∂μ
  let D : X → ℝ := fun z => ∫ y, c y z ^ 2 ∂μ
  have ha' := aux_of_borne ha
  have hc' := aux_of_borne hc
  have hA : AuxCtl A := ha'.sq.integ μ
  have hC : AuxCtl (fun p : X × X => c p.1 p.2 ^ 2) := hc'.sq
  have hD : AuxCtl D := hC.flip.integ μ
  have hAD : AuxCtl (fun p : X × X => A p.1 * D p.2) :=
    (hA.comp measurable_fst).mul (hD.comp measurable_snd)
  have hP : AuxCtl (fun p : X × X => conv μ a c p.1 p.2 ^ 2) :=
    (aux_conv μ ha' hc').sq
  calc
    hs μ (conv μ a c) ≤ ∫ x, ∫ z, A x * D z ∂μ ∂μ := by
      unfold hs
      apply integral_mono ((hP.integ μ).integrable μ) ((hAD.integ μ).integrable μ)
      intro x
      apply integral_mono ((hP.cutLeft x).integrable μ) ((hAD.cutLeft x).integrable μ)
      intro z
      exact aux_cs μ (ha'.cutLeft x) (hc'.cutRight z)
    _ = ∫ x, A x * (∫ z, D z ∂μ) ∂μ :=
      integral_congr_ae
        (Filter.Eventually.of_forall (fun x => aux_integral_const_mul μ (A x) D))
    _ = (∫ x, A x ∂μ) * (∫ z, D z ∂μ) :=
      aux_integral_mul_const μ (∫ z, D z ∂μ) A
    _ = hs μ a * hs μ c :=
      congrArg (fun t : ℝ => (∫ x, A x ∂μ) * t) (hC.swap μ μ).symm

/- ATTRIBUTION: the statement is modelled on `powerFacts` of `MassGap/KernelPower.lean` and on `PowerFacts` of `MassGap/DoublingPower.lean` (Sessford,
Apache-2.0), modified. -/
theorem faitsPairs_of_estPropre (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Borne k)
    (hsym : ∀ x y, k x y = k y x) {φ : X → ℝ} {c : ℝ} (hφ : EstPropre μ k φ c) :
    0 < |c| ∧ ∀ j : ℕ, 3 ≤ j →
      |c| ^ (2 * j) ≤ hs μ (iter μ k (j - 1)) ∧
      hs μ (iter μ k (j + 1 - 1)) ≤ |c| ^ 2 * hs μ (iter μ k (j - 1)) ∧
      hs μ (iter μ k (2 * j - 1)) ≤
        |c| ^ (2 * (2 * j)) * (1 + (hs μ (iter μ k (j - 1)) / |c| ^ (2 * j) - 1) ^ 2) := by
  rcases hφ with ⟨hmφ, hbφ, hnorm, hc, heig, hQ⟩
  have hφ' : AuxCtl φ := AuxCtl.of_bound hmφ hbφ
  have hk' := aux_of_borne hk
  let p : X → X → ℝ := fun x z => φ x * φ z
  let r : X → X → ℝ := fun x z => k x z - c * p x z
  let v : X → X → ℝ := fun x _ => φ x
  have hp : AuxCtl (Function.uncurry p) :=
    (hφ'.comp measurable_fst).mul (hφ'.comp measurable_snd)
  have hpScale (d : ℝ) : AuxCtl (Function.uncurry (fun u w => d * p u w)) :=
    hp.scale d
  have hr : AuxCtl (Function.uncurry r) := hk'.sub (hp.scale c)
  have hv : AuxCtl (Function.uncurry v) := hφ'.comp measurable_fst
  have hkr₀ : k = fun x z => c * p x z + r x z := by
    funext x z
    change k x z = c * p x z + (k x z - c * p x z)
    ring
  have hrsym (x z : X) : r x z = r z x := by
    dsimp only [r, p]
    rw [hsym x z]
    ring
  have hz (x : X) : (∫ y, r x y * φ y ∂μ) = 0 := by
    have b₁ : AuxCtl (fun y => k x y * φ y) := (hk'.cutLeft x).mul hφ'
    have b₂ : AuxCtl (fun y => (c * φ x) * φ y ^ 2) := hφ'.sq.scale (c * φ x)
    calc
      (∫ y, r x y * φ y ∂μ) =
          ∫ y, k x y * φ y - (c * φ x) * φ y ^ 2 ∂μ := by
        apply integral_congr_ae
        exact Filter.Eventually.of_forall (fun y => by dsimp only [r, p]; ring)
      _ = (∫ y, k x y * φ y ∂μ) - (∫ y, (c * φ x) * φ y ^ 2 ∂μ) :=
        integral_sub (b₁.integrable μ) (b₂.integrable μ)
      _ = 0 := by
        rw [aux_integral_const_mul μ (c * φ x) (fun y => φ y ^ 2),
          heig x, hnorm, mul_one, sub_self]
  have hpr : conv μ p r = fun _ _ => 0 := by
    funext x z
    calc
      conv μ p r x z = ∫ y, φ x * (r z y * φ y) ∂μ := by
        unfold conv
        apply integral_congr_ae
        refine Filter.Eventually.of_forall (fun y => ?_)
        change (φ x * φ y) * r y z = φ x * (r z y * φ y)
        rw [hrsym y z]
        ring
      _ = 0 := by
        rw [aux_integral_const_mul μ (φ x) (fun y => r z y * φ y), hz z, mul_zero]
  have hrv : conv μ r v = fun _ _ => 0 := by
    funext x z
    exact hz x
  have hleft (i : ℕ) : conv μ p (iter μ r i) = fun _ _ => 0 := by
    cases i with
    | zero => exact hpr
    | succ i =>
        change conv μ p (conv μ r (iter μ r i)) = (fun _ _ => 0)
        rw [← aux_conv_assoc μ hp hr (aux_iter μ hr i), hpr]
        funext x z
        simp [conv]
  have hright (i : ℕ) : conv μ (iter μ r i) v = fun _ _ => 0 := by
    induction i with
    | zero => exact hrv
    | succ i ih =>
        change conv μ (conv μ r (iter μ r i)) v = (fun _ _ => 0)
        rw [aux_conv_assoc μ hr (aux_iter μ hr i) hv, ih]
        funext x z
        simp [conv]
  have hkp (x z : X) : conv μ k p x z = c * p x z := by
    calc
      conv μ k p x z = ∫ y, (k x y * φ y) * φ z ∂μ := by
        simp only [conv, p, mul_assoc]
      _ = c * p x z := by
        rw [aux_integral_mul_const μ (φ z) (fun y => k x y * φ y), heig x]
        simp only [p, mul_assoc]
  have hdecomp (i : ℕ) :
      iter μ k i = fun x z => c ^ (i + 1) * p x z + iter μ r i x z := by
    induction i with
    | zero => simpa only [iter, Nat.zero_add, pow_one] using hkr₀
    | succ i ih =>
        funext x z
        have hi := aux_iter μ hr i
        have hkr : conv μ k (iter μ r i) x z = conv μ r (iter μ r i) x z := by
          calc
            conv μ k (iter μ r i) x z =
                conv μ (fun u w => c * p u w + r u w) (iter μ r i) x z :=
              congrArg (fun a => conv μ a (iter μ r i) x z) hkr₀
            _ = conv μ (fun u w => c * p u w) (iter μ r i) x z +
                conv μ r (iter μ r i) x z :=
              aux_conv_add_left μ (a := fun u w => c * p u w) (hpScale c) hr hi x z
            _ = _ := by
              rw [aux_conv_scale_left μ c p (iter μ r i) x z, hleft i]
              simp only [mul_zero, zero_add]
        change conv μ k (iter μ k i) x z =
          c ^ ((i + 1) + 1) * p x z + conv μ r (iter μ r i) x z
        rw [ih, aux_conv_add_right μ (b := fun u w => c ^ (i + 1) * p u w)
          hk' (hpScale (c ^ (i + 1))) hi x z,
          aux_conv_scale_right μ (c ^ (i + 1)) k p x z, hkp x z, hkr, pow_succ c (i + 1)]
        ring
  have hsplit (i : ℕ) : hs μ (iter μ k i) = c ^ (2 * (i + 1)) + hs μ (iter μ r i) := by
    have horth (x : X) : (∫ z, iter μ r i x z * φ z ∂μ) = 0 :=
      congrFun (congrFun (hright i) x) x
    have hd (x z : X) :
        iter μ k i x z = c ^ (i + 1) * (φ x * φ z) + iter μ r i x z :=
      congrFun (congrFun (hdecomp i) x) z
    calc
      hs μ (iter μ k i) = (c ^ (i + 1)) ^ 2 + hs μ (iter μ r i) :=
        aux_hs_split μ (aux_iter μ hr i) hφ' hnorm horth hd
      _ = _ := by rw [← pow_mul, Nat.mul_comm (i + 1) 2]
  have hcabs : 0 < |c| := abs_pos.mpr hc
  have habs₂ : |c| ^ 2 = c ^ 2 := by
    calc
      |c| ^ 2 = |c * c| := by rw [abs_mul, pow_two]
      _ = c ^ 2 := by rw [abs_of_nonneg (mul_self_nonneg c), pow_two]
  have habs (n : ℕ) : |c| ^ (2 * n) = c ^ (2 * n) := by
    simp only [pow_mul, habs₂]
  refine ⟨hcabs, ?_⟩
  intro j hj
  have hj₁ : j - 1 + 1 = j := by omega
  have hj₂ : 2 * j - 1 + 1 = 2 * j := by omega
  have hjd : (j - 1) + (j - 1) + 1 = 2 * j - 1 := by omega
  have hs₁ : hs μ (iter μ k (j - 1)) = |c| ^ (2 * j) + hs μ (iter μ r (j - 1)) := by
    rw [hsplit, hj₁, habs]
  have hs₂ : hs μ (iter μ k (2 * j - 1)) =
      |c| ^ (2 * (2 * j)) + hs μ (iter μ r (2 * j - 1)) := by
    rw [hsplit, hj₂, habs]
  refine ⟨?_, ?_, ?_⟩
  · rw [hs₁]
    exact le_add_of_nonneg_right (aux_hs_nonneg μ _)
  · have hej : j + 1 - 1 = (j - 1) + 1 := by omega
    rw [hej, habs₂]
    change hs μ (conv μ k (iter μ k (j - 1))) ≤ c ^ 2 * hs μ (iter μ k (j - 1))
    exact aux_hs_quad μ hk' (aux_iter μ hk' (j - 1)) hQ
  · have hconv : hs μ (iter μ r (2 * j - 1)) ≤ (hs μ (iter μ r (j - 1))) ^ 2 := by
      rw [← hjd, aux_iter_mul μ hr (j - 1) (j - 1), pow_two]
      exact hs_conv_le_mul μ (aux_to_borne (aux_iter μ hr (j - 1)))
        (aux_to_borne (aux_iter μ hr (j - 1)))
    calc
      hs μ (iter μ k (2 * j - 1)) ≤
          |c| ^ (2 * (2 * j)) + (hs μ (iter μ r (j - 1))) ^ 2 := by
        rw [hs₂]
        exact add_le_add (le_refl _) hconv
      _ = |c| ^ (2 * (2 * j)) *
          (1 + (hs μ (iter μ k (j - 1)) / |c| ^ (2 * j) - 1) ^ 2) := by
        have hpwr : |c| ^ (2 * (2 * j)) = (|c| ^ (2 * j)) ^ 2 := by
          calc
            |c| ^ (2 * (2 * j)) = |c| ^ ((2 * j) * 2) :=
              congrArg (fun n : ℕ => |c| ^ n) (Nat.mul_comm 2 (2 * j))
            _ = _ := pow_mul _ _ _
        have hpos : 0 < |c| ^ (2 * j) := pow_pos hcabs _
        rw [hs₁, hpwr]
        exact aux_normalize _ _ (ne_of_gt hpos)

end ChaineHaar.Noyau

end

end

-- ===== Corollaries: the one-box theorem supplied, then applied to SU(2) with Haar measure =====
section

namespace ChaineHaar

open SeuilOptimal

theorem maitreUneBoite : MaitreUneBoite := by
  exact fun F h12 h23 h34 hF n hn hQ N hN s L hr => Maitre.graine_une_boite_trou F h12 h23 h34 hF n hn hQ N hN s L hr

theorem graine_une_boite_trou_sommable (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : Sommable.HypPoids F) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (l : ℝ) (r : ℕ → ℝ) (hrep : Sommable.RepPoids F N N N l r) :
    (∀ k, r k ^ (16 * n) ≤ 43 / 46) ∧
      ∀ k, 0 < r k → Real.log (46 / 43) / (16 * n) ≤ -Real.log (r k) := by
  exact Sommable.graine_une_boite_trou_poids maitreUneBoite F hs12 hs23 hs34 hF n hn H_une_boite N hN l r hrep

theorem graine_une_boite_trou_tailles_paires (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : Pair.HypPairs F) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (A : ℕ → ℝ) (lam : ℝ) (hfa : Pair.FaitsPairs A lam)
    (hA : ∀ j : ℕ, 3 ≤ j → F (2 * N) (2 * N) (2 * N) (2 * j) = Real.log (A (2 * j))) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      A (2 * (2 ^ j * (16 * n))) / lam ^ (2 * (2 ^ j * (16 * n))) - 1 ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  exact Pair.graine_une_boite_trou_pair maitreUneBoite F hs12 hs23 hs34 hF n hn H_une_boite N hN A lam hfa hA

theorem graine_une_boite_trou_SU2Haar_pair (β : ℝ)
    (hF : Pair.HypPairs (Haar.FHaar β)) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (A : ℕ → ℝ) (lam : ℝ) (hfa : Pair.FaitsPairs A lam)
    (hA : ∀ j : ℕ, 3 ≤ j → Haar.FHaar β (2 * N) (2 * N) (2 * N) (2 * j) = Real.log (A (2 * j))) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      A (2 * (2 ^ j * (16 * n))) / lam ^ (2 * (2 ^ j * (16 * n))) - 1 ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  exact Pair.graine_une_boite_trou_pair maitreUneBoite (Haar.FHaar β) (Haar.FHaar_s12 β) (Haar.FHaar_s23 β)
    (Haar.FHaar_s34 β) hF n hn H_une_boite N hN A lam hfa hA

theorem graine_une_boite_trou_SU2Haar_puissances (β : ℝ)
    (hF : Sommable.HypPuissances (Haar.FHaar β)) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (Haar.FHaar β) (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (μ : ℕ → ℝ) (hrep : Sommable.RepPuissances (Haar.FHaar β) N N N μ) :
    ∃ k₀ : ℕ, 0 < μ k₀ ∧ (∀ k, μ k ≤ μ k₀) ∧
      (∀ k, k ≠ k₀ → μ k ^ (16 * n) ≤ 43 / 46 * μ k₀ ^ (16 * n)) ∧
      (∀ k, k ≠ k₀ → μ k < μ k₀) ∧
      (∀ k, k ≠ k₀ → 0 < μ k → Real.log (46 / 43) / (16 * n) ≤ Real.log (μ k₀ / μ k)) := by
  exact Sommable.graine_une_boite_trou_puissances maitreUneBoite (Haar.FHaar β) (Haar.FHaar_s12 β)
    (Haar.FHaar_s23 β) (Haar.FHaar_s34 β) hF n hn H_une_boite N hN μ hrep

end ChaineHaar

end



/-
ATTRIBUTION. From here to the end of `namespace MassGap.KernelEigen`: excerpts of "Entroptics Mass Gap", Copyright 2026 Ikailo Inc., licensed under
the Apache License, Version 2.0 (Ikailo John Sessford, release v0.4.3, DOI 10.5281/zenodo.24296197, directory `research/lean/MassGap/`).
Modified: only the declarations needed here are kept; the import lines and the other declarations are left out; `namespace`, `open` and `end` lines
were added where a cut removed them; one documentation comment was reworded (it is marked). The bodies of the declarations are unchanged.
-/

-- Modified excerpt of `SlabKernelOperator.lean`, lines 66–68, 78–254, 267–276, 308–313, 334–385.
namespace MassGap.SlabKernelOperator

open MeasureTheory

section Abstract

variable {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]

/-- The kernel acting on a function: `kernelFun K ν f x = ∫ y, K x y * f y ∂ν`. No hypothesis on
`K`, `ν` or `f` is required to write it down; integrability is supplied by the callers.

DERIVED: no numeral. -/
noncomputable def kernelFun (K : X → Y → ℝ) (ν : Measure Y) (f : Y → ℝ) (x : X) : ℝ :=
  ∫ y, K x y * f y ∂ν

variable {K : X → Y → ℝ} {C : ℝ} {μ : Measure X} {ν : Measure Y}

/-- A row of a bounded kernel is an `L²` vector. Given joint measurability of `K` and the uniform
bound `|K x y| ≤ C`, the function `K x` is in `MemLp _ 2 ν` at every `x`. The measure is only
required to be finite here, not a probability measure; the proof is `MemLp.of_bound`.

DERIVED: the `2` is the `L²` exponent — the one exponent at which Mathlib's `Lp` carries an inner
product, which is what Cauchy–Schwarz is used through. It is not a chosen parameter. -/
theorem memLp_row (hK : Measurable (Function.uncurry K)) (hKb : ∀ x y, |K x y| ≤ C)
    (ν : Measure Y) [IsFiniteMeasure ν] (x : X) : MemLp (K x) 2 ν := by
  have hm : Measurable (K x) := hK.comp measurable_prodMk_left
  refine MemLp.of_bound hm.aestronglyMeasurable C (Filter.Eventually.of_forall (fun y => ?_))
  simpa [Real.norm_eq_abs] using hKb x y

/-- The kernel row times an integrable function is integrable. `f` is assumed integrable for `ν` and
`K` bounded by `C`, and the product is bounded times integrable (`Integrable.bdd_mul`). No
finiteness assumption on `ν` is needed.

DERIVED: no numeral. -/
theorem integrable_row_mul (hK : Measurable (Function.uncurry K)) (hKb : ∀ x y, |K x y| ≤ C)
    {f : Y → ℝ} (hf : Integrable f ν) (x : X) :
    Integrable (fun y => K x y * f y) ν := by
  have hm : Measurable (K x) := hK.comp measurable_prodMk_left
  refine hf.bdd_mul (c := C) hm.aestronglyMeasurable (Filter.Eventually.of_forall (fun y => ?_))
  simpa [Real.norm_eq_abs] using hKb x y

/-- The pointwise Cauchy–Schwarz bound: `|kernelFun K ν f x| ≤ C * ‖f‖` at every `x`, not merely at
almost every `x`. The kernel row is an `L²(ν)` vector of norm at most `C` — this is where `ν` being
a probability measure is used, since `Lp.norm_le_of_ae_bound` otherwise carries a factor of the
total mass — the pairing with `f` is the `L²` inner product, and `abs_real_inner_le_norm` bounds it.

DERIVED: the `2` is the `L²` exponent, as in `memLp_row`. The `0` is the sign tested in
`hC0 : 0 ≤ C`, required by `Lp.norm_le_of_ae_bound`. `C` is the caller's kernel bound. -/
theorem abs_kernelFun_le (hK : Measurable (Function.uncurry K)) (hC0 : 0 ≤ C)
    (hKb : ∀ x y, |K x y| ≤ C) [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) (x : X) :
    |kernelFun K ν (f : Y → ℝ) x| ≤ C * ‖f‖ := by
  have hrow : MemLp (K x) 2 ν := memLp_row hK hKb ν x
  set R : Lp ℝ 2 ν := hrow.toLp (K x) with hR
  have hcoe : (R : Y → ℝ) =ᵐ[ν] K x := hrow.coeFn_toLp
  have hinner : (inner ℝ R f : ℝ) = kernelFun K ν (f : Y → ℝ) x := by
    rw [L2.inner_def]
    unfold kernelFun
    refine integral_congr_ae ?_
    filter_upwards [hcoe] with y hy
    have hmul : (inner ℝ ((R : Y → ℝ) y) ((f : Y → ℝ) y) : ℝ)
        = (R : Y → ℝ) y * (f : Y → ℝ) y := by
      rw [RCLike.inner_apply]; simp [mul_comm]
    rw [hmul, hy]
  have hnormR : ‖R‖ ≤ C := by
    have hb : ∀ᵐ y ∂ν, ‖(R : Y → ℝ) y‖ ≤ C := by
      filter_upwards [hcoe] with y hy
      rw [hy]
      simpa [Real.norm_eq_abs] using hKb x y
    have h := Lp.norm_le_of_ae_bound (f := R) hC0 hb
    have hmu : measureUnivNNReal ν = 1 := by simp [measureUnivNNReal]
    rw [hmu] at h
    simpa using h
  calc |kernelFun K ν (f : Y → ℝ) x| = |(inner ℝ R f : ℝ)| := by rw [hinner]
    _ ≤ ‖R‖ * ‖f‖ := abs_real_inner_le_norm _ _
    _ ≤ C * ‖f‖ := mul_le_mul_of_nonneg_right hnormR (norm_nonneg f)

/-- The image `x ↦ ∫ K x y * f y ∂ν` is strongly measurable, from
`StronglyMeasurable.integral_prod_right'`. This needs joint measurability of `K` and `SFinite ν`,
and it is the only Fubini-flavoured input in the file.

DERIVED: the `2` is the `L²` exponent. -/
theorem stronglyMeasurable_kernelFun (hK : Measurable (Function.uncurry K))
    [SFinite ν] (f : Lp ℝ 2 ν) : StronglyMeasurable (kernelFun K ν (f : Y → ℝ)) :=
  StronglyMeasurable.integral_prod_right'
    (hK.stronglyMeasurable.mul ((Lp.stronglyMeasurable f).comp_measurable measurable_snd))

/-- The image is in `L²(μ)`: it is a strongly measurable function bounded by `C * ‖f‖` on a finite
measure space. The bound is `abs_kernelFun_le`'s, so it is uniform in `x`. `μ` need only be finite;
`ν` must be a probability measure, because `abs_kernelFun_le` requires that.

DERIVED: the `2`s are the `L²` exponent. The `0` is the sign tested in `hC0 : 0 ≤ C`. -/
theorem memLp_kernelFun (hK : Measurable (Function.uncurry K)) (hC0 : 0 ≤ C)
    (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) [IsFiniteMeasure μ] [IsProbabilityMeasure ν]
    (f : Lp ℝ 2 ν) : MemLp (kernelFun K ν (f : Y → ℝ)) 2 μ := by
  refine MemLp.of_bound (stronglyMeasurable_kernelFun hK f).aestronglyMeasurable (C * ‖f‖)
    (Filter.Eventually.of_forall (fun x => ?_))
  simpa [Real.norm_eq_abs] using abs_kernelFun_le hK hC0 hKb f x

/-- The operator as a bare `LinearMap` `Lp ℝ 2 ν →ₗ[ℝ] Lp ℝ 2 μ`. It carries the kernel, the bound
`C` and the two proofs as explicit arguments, so two different bounds give two different terms.
Additivity and homogeneity are linearity of the integral, moved across the almost-everywhere classes
with `Lp.ext`; integrability of each row product comes from `integrable_row_mul`. Both measures are
probability measures here.

DERIVED: the `2`s are the `L²` exponent. The `0` is the sign tested in `hC0 : 0 ≤ C`. -/
noncomputable def kernelLM (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] :
    Lp ℝ 2 ν →ₗ[ℝ] Lp ℝ 2 μ where
  toFun f := (memLp_kernelFun hK hC0 hKb μ f).toLp _
  map_add' f g := by
    refine Lp.ext ?_
    filter_upwards [(memLp_kernelFun hK hC0 hKb μ (f + g)).coeFn_toLp,
      Lp.coeFn_add ((memLp_kernelFun hK hC0 hKb μ f).toLp _)
        ((memLp_kernelFun hK hC0 hKb μ g).toLp _),
      (memLp_kernelFun hK hC0 hKb μ f).coeFn_toLp,
      (memLp_kernelFun hK hC0 hKb μ g).coeFn_toLp] with x h1 h2 h3 h4
    rw [h1, h2]
    simp only [Pi.add_apply]
    rw [h3, h4]
    have hf : Integrable (fun y => K x y * (f : Y → ℝ) y) ν :=
      integrable_row_mul hK hKb ((Lp.memLp f).integrable one_le_two) x
    have hg : Integrable (fun y => K x y * (g : Y → ℝ) y) ν :=
      integrable_row_mul hK hKb ((Lp.memLp g).integrable one_le_two) x
    unfold kernelFun
    rw [← integral_add hf hg]
    refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_add f g] with y hy
    rw [hy]
    simp only [Pi.add_apply]
    ring
  map_smul' c f := by
    refine Lp.ext ?_
    filter_upwards [(memLp_kernelFun hK hC0 hKb μ (c • f)).coeFn_toLp,
      Lp.coeFn_smul c ((memLp_kernelFun hK hC0 hKb μ f).toLp _),
      (memLp_kernelFun hK hC0 hKb μ f).coeFn_toLp] with x h1 h2 h3
    rw [RingHom.id_apply]
    rw [h1, h2]
    simp only [Pi.smul_apply, smul_eq_mul]
    rw [h3]
    unfold kernelFun
    rw [← integral_const_mul]
    refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_smul c f] with y hy
    rw [hy]
    simp only [Pi.smul_apply, smul_eq_mul]
    ring

/-- The linear map's value, as a function, agrees `μ`-almost everywhere with `kernelFun K ν f`. It
is `MemLp.coeFn_toLp` at `memLp_kernelFun`, and it is what every later `filter_upwards` rewrites
through.

DERIVED: the `2`s are the `L²` exponent. The `0` is the sign tested in `hC0 : 0 ≤ C`. -/
theorem coeFn_kernelLM (hK : Measurable (Function.uncurry K)) (hC0 : 0 ≤ C)
    (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) :
    ((kernelLM K C hK hC0 hKb μ ν f : Lp ℝ 2 μ) : X → ℝ)
      =ᵐ[μ] kernelFun K ν (f : Y → ℝ) :=
  (memLp_kernelFun hK hC0 hKb μ f).coeFn_toLp

/-- The operator as a `ContinuousLinearMap` `Lp ℝ 2 ν →L[ℝ] Lp ℝ 2 μ`, built from `kernelLM` by
`LinearMap.mkContinuous` with the constant `C`. Continuity comes from the pointwise bound
`abs_kernelFun_le` promoted to an `L²(μ)` norm bound by `Lp.norm_le_of_ae_bound`, where `μ` being a
probability measure removes the total-mass factor.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign tested in `hC0 : 0 ≤ C`. `C` is the
caller's kernel bound. -/
noncomputable def kernelCLM (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] :
    Lp ℝ 2 ν →L[ℝ] Lp ℝ 2 μ :=
  LinearMap.mkContinuous (kernelLM K C hK hC0 hKb μ ν) C (fun f => by
    have hb : ∀ᵐ x ∂μ, ‖((kernelLM K C hK hC0 hKb μ ν f : Lp ℝ 2 μ) : X → ℝ) x‖ ≤ C * ‖f‖ := by
      filter_upwards [coeFn_kernelLM hK hC0 hKb μ ν f] with x hx
      rw [hx]
      simpa [Real.norm_eq_abs] using abs_kernelFun_le hK hC0 hKb f x
    have h := Lp.norm_le_of_ae_bound (f := kernelLM K C hK hC0 hKb μ ν f)
      (mul_nonneg hC0 (norm_nonneg f)) hb
    have hmu : measureUnivNNReal μ = 1 := by simp [measureUnivNNReal]
    rw [hmu] at h
    simpa using h)

/-- The operator's value, as a function, agrees `μ`-almost everywhere with `kernelFun K ν f`. It is
`coeFn_kernelLM` transported along the definition of `kernelCLM`.

DERIVED: the `2`s are the `L²` exponent. The `0` is the sign tested in `hC0 : 0 ≤ C`. -/
theorem coeFn_kernelCLM (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) :
    ((kernelCLM K C hK hC0 hKb μ ν f : Lp ℝ 2 μ) : X → ℝ)
      =ᵐ[μ] kernelFun K ν (f : Y → ℝ) :=
  coeFn_kernelLM hK hC0 hKb μ ν f

/-- The constant function `1` as an `L²(ν)` vector, via `memLp_const` at a probability measure. It
is the test vector used by `le_kernelCLM_one` and `kernelCLM_ne_zero`.

DERIVED: the `1` is the constant function's value, not a level. The `2` is the `L²` exponent. -/
noncomputable def oneLp (ν : Measure Y) [IsProbabilityMeasure ν] : Lp ℝ 2 ν :=
  (memLp_const (1 : ℝ)).toLp _

/-- Under a uniform lower bound `ε ≤ K x y`, the image of `oneLp ν` is at least `ε` at
`μ`-almost every `x`. The kernel action at `oneLp` is `∫ y, K x y ∂ν` and `integral_mono` against
the constant `ε` gives the bound; `ν` being a probability measure is what makes `∫ ε ∂ν = ε`. No
sign hypothesis is placed on `ε` here.

DERIVED: the `1` is `oneLp`'s constant, and it is also the total mass of `ν` that turns `∫ ε ∂ν`
into `ε`; the `0` is the sign tested in `hC0 : 0 ≤ C`. The `2`s are the `L²` exponent. `ε` is the
caller's lower bound. -/
theorem le_kernelCLM_one (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] {ε : ℝ} (hKlb : ∀ x y, ε ≤ K x y) :
    ∀ᵐ x ∂μ, ε ≤ ((kernelCLM K C hK hC0 hKb μ ν (oneLp ν) : Lp ℝ 2 μ) : X → ℝ) x := by
  filter_upwards [coeFn_kernelCLM K C hK hC0 hKb μ ν (oneLp ν)] with x hx
  rw [hx]
  have hK1 : kernelFun K ν ((oneLp ν : Lp ℝ 2 ν) : Y → ℝ) x = ∫ y, K x y ∂ν := by
    unfold kernelFun
    refine integral_congr_ae ?_
    filter_upwards [(memLp_const (1 : ℝ) (μ := ν) (p := 2)).coeFn_toLp] with y hy
    rw [show ((oneLp ν : Lp ℝ 2 ν) : Y → ℝ) y = (1 : ℝ) from hy]
    ring
  rw [hK1]
  have hint : Integrable (K x) ν := (memLp_row hK hKb ν x).integrable one_le_two
  have hmono : ∫ _y : Y, ε ∂ν ≤ ∫ y, K x y ∂ν :=
    integral_mono (integrable_const ε) hint (fun y => hKlb x y)
  simpa using hmono

/-- With a uniform lower bound `ε ≤ K x y` at some `ε > 0`, `kernelCLM` is not the zero operator.
If it were, its value at `oneLp ν` would vanish `μ`-almost everywhere, while `le_kernelCLM_one`
puts that value at or above `ε` on a set of full measure; a probability measure's
almost-everywhere filter is not the bottom filter, so the two cannot both hold. This also excludes a
trivial domain, since the zero space admits only the zero operator.

DERIVED: the `0`s are the sign tested in `hC0 : 0 ≤ C`, the strict sign in `hε : 0 < ε`, and the
operator being excluded in `≠ 0`. The `2`s are the `L²` exponent. `ε` is the caller's. -/
theorem kernelCLM_ne_zero (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] {ε : ℝ} (hε : 0 < ε)
    (hKlb : ∀ x y, ε ≤ K x y) :
    kernelCLM K C hK hC0 hKb μ ν ≠ 0 := by
  intro hzero
  have hval : (kernelCLM K C hK hC0 hKb μ ν) (oneLp ν) = 0 := by rw [hzero]; rfl
  have hae : ∀ᵐ x ∂μ, ((kernelCLM K C hK hC0 hKb μ ν (oneLp ν) : Lp ℝ 2 μ) : X → ℝ) x = 0 := by
    rw [hval]
    filter_upwards [Lp.coeFn_zero ℝ 2 μ] with x _
    simp
  have hcontra : ∀ᵐ _x ∂μ, False := by
    filter_upwards [hae, le_kernelCLM_one K C hK hC0 hKb μ ν hKlb] with x h0 hlb
    rw [h0] at hlb
    exact absurd hlb (not_le.mpr hε)
  exact hcontra.exists.elim (fun _ h => h)

end Abstract

end MassGap.SlabKernelOperator

-- Modified excerpt of `SlabTransferAdjoint.lean`, lines 94–111, 120–266, 639–649.
namespace MassGap.SlabTransferAdjoint

open MeasureTheory MassGap.SlabKernelOperator

section Pairing

variable {X : Type*} [MeasurableSpace X]

/-- The real `L²` inner product is the integral of the product.

DERIVED: the `2` is the `L²` exponent — the one exponent at which Mathlib's `Lp` carries an inner
product. It is not a chosen parameter. -/
theorem real_inner_Lp (μ : Measure X) (f g : Lp ℝ 2 μ) :
    (inner ℝ f g : ℝ) = ∫ x, (f : X → ℝ) x * (g : X → ℝ) x ∂μ := by
  rw [L2.inner_def]
  refine integral_congr_ae (Filter.Eventually.of_forall (fun x => ?_))
  have hmul : (inner ℝ ((f : X → ℝ) x) ((g : X → ℝ) x) : ℝ)
      = (f : X → ℝ) x * (g : X → ℝ) x := by
    rw [RCLike.inner_apply]; simp [mul_comm]
  exact hmul

end Pairing

section Adjoint

variable {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]

/-- The transposed kernel. `Kᵀ y x = K x y`.

DERIVED: no numeral. -/
def kernelTranspose (K : X → Y → ℝ) : Y → X → ℝ := fun y x => K x y

/-- The transpose of a jointly measurable kernel is jointly measurable.

DERIVED: no numeral. -/
theorem measurable_kernelTranspose {K : X → Y → ℝ} (hK : Measurable (Function.uncurry K)) :
    Measurable (Function.uncurry (kernelTranspose K)) := hK.comp measurable_swap

omit [MeasurableSpace X] [MeasurableSpace Y] in
/-- The transpose carries the same uniform bound.

DERIVED: `C` is the caller's kernel bound; no numeral of this file's own. -/
theorem abs_kernelTranspose_le {K : X → Y → ℝ} {C : ℝ} (hKb : ∀ x y, |K x y| ≤ C) :
    ∀ y x, |kernelTranspose K y x| ≤ C := fun y x => hKb x y

/-- The pairing of the operator's image, as an iterated integral. No Fubini here — this is the
definition of the `L²` pairing with the operator's value substituted.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign condition `hC0` places on the kernel
bound `C`. -/
theorem inner_kernelCLM_left (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) (g : Lp ℝ 2 μ) :
    (inner ℝ (kernelCLM K C hK hC0 hKb μ ν f) g : ℝ)
      = ∫ x, ∫ y, (g : X → ℝ) x * (K x y * (f : Y → ℝ) y) ∂ν ∂μ := by
  rw [real_inner_Lp]
  refine integral_congr_ae ?_
  filter_upwards [coeFn_kernelCLM K C hK hC0 hKb μ ν f] with x hx
  rw [hx, integral_const_mul]
  unfold kernelFun
  ring

/-- The product integrand is integrable: `|g(x) · K(x,y) · f(y)| ≤ C · |g(x)| · |f(y)|`, and the right-hand side is a product of two
`L¹` functions on two probability spaces. (Comment modified from the original.)

DERIVED: the `2`s are the `L²` exponent; `C` is the caller's kernel bound. -/
theorem integrable_kernel_pair {K : X → Y → ℝ} {C : ℝ} (hK : Measurable (Function.uncurry K))
    (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) (g : Lp ℝ 2 μ) :
    Integrable (Function.uncurry
      (fun (x : X) (y : Y) => (g : X → ℝ) x * (K x y * (f : Y → ℝ) y))) (μ.prod ν) := by
  show Integrable
    (fun z : X × Y => (g : X → ℝ) z.1 * (K z.1 z.2 * (f : Y → ℝ) z.2)) (μ.prod ν)
  have hgi : Integrable (fun x => |(g : X → ℝ) x|) μ :=
    ((Lp.memLp g).integrable one_le_two).abs
  have hfi : Integrable (fun y => |(f : Y → ℝ) y|) ν :=
    ((Lp.memLp f).integrable one_le_two).abs
  have hprod : Integrable
      (fun z : X × Y => |(g : X → ℝ) z.1| * |(f : Y → ℝ) z.2|) (μ.prod ν) :=
    hgi.mul_prod hfi
  have hm : StronglyMeasurable
      (fun z : X × Y => (g : X → ℝ) z.1 * (K z.1 z.2 * (f : Y → ℝ) z.2)) :=
    ((Lp.stronglyMeasurable g).comp_measurable measurable_fst).mul
      (hK.stronglyMeasurable.mul ((Lp.stronglyMeasurable f).comp_measurable measurable_snd))
  refine Integrable.mono' (hprod.const_mul C) hm.aestronglyMeasurable
    (Filter.Eventually.of_forall (fun z => ?_))
  rw [Real.norm_eq_abs, abs_mul, abs_mul]
  calc |(g : X → ℝ) z.1| * (|K z.1 z.2| * |(f : Y → ℝ) z.2|)
      = (|(g : X → ℝ) z.1| * |(f : Y → ℝ) z.2|) * |K z.1 z.2| := by ring
    _ ≤ (|(g : X → ℝ) z.1| * |(f : Y → ℝ) z.2|) * C :=
        mul_le_mul_of_nonneg_left (hKb _ _) (mul_nonneg (abs_nonneg _) (abs_nonneg _))
    _ = C * (|(g : X → ℝ) z.1| * |(f : Y → ℝ) z.2|) := by ring

/-- The adjoint of a kernel operator is the operator of the transposed kernel.

It identifies `T†` concretely rather than asserting that it exists, which turns self-adjointness of
`T` into symmetry of `K`.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign condition `hC0` places on `C`; `C` is
the caller's kernel bound. -/
theorem adjoint_kernelCLM (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] :
    ContinuousLinearMap.adjoint (kernelCLM K C hK hC0 hKb μ ν)
      = kernelCLM (kernelTranspose K) C (measurable_kernelTranspose hK) hC0
          (abs_kernelTranspose_le hKb) ν μ := by
  refine ContinuousLinearMap.ext (fun g => ?_)
  refine ext_inner_left ℝ (fun v => ?_)
  rw [ContinuousLinearMap.adjoint_inner_right,
    inner_kernelCLM_left K C hK hC0 hKb μ ν v g]
  have hR : (inner ℝ v (kernelCLM (kernelTranspose K) C (measurable_kernelTranspose hK) hC0
        (abs_kernelTranspose_le hKb) ν μ g) : ℝ)
      = ∫ y, ∫ x, (g : X → ℝ) x * (K x y * (v : Y → ℝ) y) ∂μ ∂ν := by
    rw [real_inner_Lp]
    refine integral_congr_ae ?_
    filter_upwards [coeFn_kernelCLM (kernelTranspose K) C (measurable_kernelTranspose hK) hC0
      (abs_kernelTranspose_le hKb) ν μ g] with y hy
    rw [hy]
    simp only [kernelFun, kernelTranspose]
    have hstep : (∫ x, (g : X → ℝ) x * (K x y * (v : Y → ℝ) y) ∂μ)
        = (∫ x, K x y * (g : X → ℝ) x ∂μ) * (v : Y → ℝ) y := by
      have h0 : (∫ x, (g : X → ℝ) x * (K x y * (v : Y → ℝ) y) ∂μ)
          = ∫ x, (K x y * (g : X → ℝ) x) * (v : Y → ℝ) y ∂μ :=
        integral_congr_ae (Filter.Eventually.of_forall (fun x => by ring))
      rw [h0, integral_mul_const]
    rw [hstep]
    ring
  rw [hR]
  exact integral_integral_swap (integrable_kernel_pair hK hKb μ ν v g)

/-- The operator is determined by the kernel, the proof arguments being irrelevant.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign condition `hC0` places on the kernel
bound `C`. -/
theorem kernelCLM_congr {K K' : X → Y → ℝ} {C : ℝ} (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C)
    (hK' : Measurable (Function.uncurry K')) (hKb' : ∀ x y, |K' x y| ≤ C)
    (μ : Measure X) (ν : Measure Y) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    (h : K = K') :
    kernelCLM K C hK hC0 hKb μ ν = kernelCLM K' C hK' hC0 hKb' μ ν := by
  subst h; rfl

end Adjoint

section SelfAdjoint

variable {X : Type*} [MeasurableSpace X]

/-- A symmetric kernel gives a self-adjoint operator. On one space, self-adjointness is exactly
kernel symmetry, through `adjoint_kernelCLM`.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign condition `hC0` places on `C`; `C` is
the caller's kernel bound. -/
theorem isSelfAdjoint_kernelCLM_of_symm (K : X → X → ℝ) (C : ℝ)
    (hK : Measurable (Function.uncurry K)) (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C)
    (μ : Measure X) [IsProbabilityMeasure μ] (hsymm : ∀ x y, K x y = K y x) :
    IsSelfAdjoint (kernelCLM K C hK hC0 hKb μ μ) := by
  have hstar : star (kernelCLM K C hK hC0 hKb μ μ)
      = ContinuousLinearMap.adjoint (kernelCLM K C hK hC0 hKb μ μ) :=
    ContinuousLinearMap.star_eq_adjoint _
  have hT : kernelTranspose K = K := by
    funext y x
    exact hsymm x y
  show star (kernelCLM K C hK hC0 hKb μ μ) = _
  rw [hstar, adjoint_kernelCLM K C hK hC0 hKb μ μ]
  exact kernelCLM_congr (measurable_kernelTranspose hK) hC0 (abs_kernelTranspose_le hKb)
    hK hKb μ μ hT

end SelfAdjoint

section L2

variable {X : Type*} [MeasurableSpace X] {μ : Measure X}

/-- `‖g‖² = ∫ g²` in `L²`. -/
theorem norm_sq_eq_integral (g : Lp ℝ 2 μ) : ‖g‖ ^ 2 = ∫ x, (g : X → ℝ) x ^ 2 ∂μ := by
  rw [← real_inner_self_eq_norm_sq, L2.inner_def]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  simp [sq]

end L2

end MassGap.SlabTransferAdjoint

-- Excerpt of `KernelEigen.lean`, lines 21–290.
namespace MassGap.KernelEigen

open MeasureTheory Real Filter Topology MassGap.SlabKernelOperator
open scoped BoundedContinuousFunction

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {k : X → X → ℝ} (hkc : Continuous (Function.uncurry k)) {C : ℝ} (hC0 : 0 ≤ C)
  (hkb : ∀ x y, |k x y| ≤ C)

include hkc in
theorem kmeas : Measurable (Function.uncurry k) := hkc.measurable

include hkc in
/-- A uniform modulus of continuity in the first variable (tube lemma over the compact `X`). -/
theorem modulus {ε : ℝ} (hε : 0 < ε) (x₀ : X) : ∀ᶠ x in 𝓝 x₀, ∀ y, |k x y - k x₀ y| ≤ ε := by
  have h := (isCompact_univ (X := X)).eventually_forall_of_forall_eventually
    (x₀ := x₀) (P := fun x y => |k x y - k x₀ y| ≤ ε) (fun y _ => by
      have h1 := Metric.tendsto_nhds.mp (hkc.tendsto (x₀, y)) (ε / 2) (half_pos hε)
      have hc2 : Continuous fun z : X × X => Function.uncurry k (x₀, z.2) :=
        hkc.comp (continuous_const.prodMk continuous_snd)
      have h2 := Metric.tendsto_nhds.mp (hc2.tendsto (x₀, y)) (ε / 2) (half_pos hε)
      filter_upwards [h1, h2] with z hz1 hz2
      simp only [Function.uncurry, Real.dist_eq] at hz1 hz2
      have : |k z.1 z.2 - k x₀ z.2| ≤ |k z.1 z.2 - k x₀ y| + |k x₀ z.2 - k x₀ y| := by
        calc |k z.1 z.2 - k x₀ z.2| = |(k z.1 z.2 - k x₀ y) - (k x₀ z.2 - k x₀ y)| := by ring_nf
          _ ≤ _ := abs_sub _ _
      linarith)
  filter_upwards [h] with x hx y
  exact hx y (Set.mem_univ y)

include hkc hkb in
theorem kernelFun_sub_le {ε : ℝ} (hε : 0 ≤ ε) (f : Lp ℝ 2 μ) {x x₀ : X}
    (hb : ∀ y, |k x y - k x₀ y| ≤ ε) :
    |kernelFun k μ (f : X → ℝ) x - kernelFun k μ (f : X → ℝ) x₀| ≤ ε * ‖f‖ := by
  have hkm := kmeas hkc
  set D : X → X → ℝ := fun _ y => k x y - k x₀ y
  have hDm : Measurable (Function.uncurry D) :=
    ((hkm.comp (measurable_const.prodMk measurable_snd)).sub
      (hkm.comp (measurable_const.prodMk measurable_snd)))
  have hDb : ∀ a y, |D a y| ≤ ε := fun _ y => hb y
  have hf1 : Integrable (f : X → ℝ) μ := (Lp.memLp f).integrable one_le_two
  have e : kernelFun k μ (f : X → ℝ) x - kernelFun k μ (f : X → ℝ) x₀
      = kernelFun D μ (f : X → ℝ) x := by
    unfold kernelFun
    rw [← integral_sub (integrable_row_mul hkm hkb hf1 x) (integrable_row_mul hkm hkb hf1 x₀)]
    congr 1; funext y; simp only [D]; ring
  rw [e]
  exact abs_kernelFun_le hDm hε hDb f x

include hkc hC0 hkb in
theorem continuous_kernelFun (f : Lp ℝ 2 μ) : Continuous (kernelFun k μ (f : X → ℝ)) := by
  rw [continuous_iff_continuousAt]
  intro x₀
  rw [ContinuousAt, Metric.tendsto_nhds]
  intro ε hε
  filter_upwards [modulus hkc (ε := ε / (‖f‖ + 1)) (by positivity) x₀] with x hx
  rw [Real.dist_eq]
  have h := kernelFun_sub_le hkc hkb (by positivity) f hx
  have : ε / (‖f‖ + 1) * ‖f‖ < ε := by
    rw [div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]
    nlinarith [norm_nonneg f]
  linarith

/-- The image of `f` as a bounded continuous function. -/
noncomputable def imgBCF (f : Lp ℝ 2 μ) : X →ᵇ ℝ :=
  BoundedContinuousFunction.mkOfCompact ⟨kernelFun k μ (f : X → ℝ), continuous_kernelFun hkc hC0 hkb f⟩

include hkc in
theorem toLp_imgBCF (f : Lp ℝ 2 μ) :
    BoundedContinuousFunction.toLp (E := ℝ) 2 μ ℝ (imgBCF hkc hC0 hkb f)
      = kernelCLM k C (kmeas hkc) hC0 hkb μ μ f := by
  apply Lp.ext
  filter_upwards [BoundedContinuousFunction.coeFn_toLp (E := ℝ) 2 μ ℝ (imgBCF hkc hC0 hkb f),
    coeFn_kernelCLM k C (kmeas hkc) hC0 hkb μ μ f] with x h1 h2
  rw [h1, h2]; rfl

include hkc hC0 hkb in
/-- Compactness: from a sequence in the unit ball, a subsequence whose images converge in `L²`. -/
theorem exists_subseq (f : ℕ → Lp ℝ 2 μ) (hf : ∀ n, ‖f n‖ ≤ 1) :
    ∃ φ : ℕ → ℕ, StrictMono φ ∧ ∃ g : Lp ℝ 2 μ,
      Tendsto (fun i => kernelCLM k C (kmeas hkc) hC0 hkb μ μ (f (φ i))) atTop (𝓝 g) := by
  set G : ℕ → X →ᵇ ℝ := fun n => imgBCF hkc hC0 hkb (f n)
  set A : Set (X →ᵇ ℝ) := Set.range G
  have hin : ∀ (h : X →ᵇ ℝ) (x : X), h ∈ A → h x ∈ Set.Icc (-C) C := by
    rintro h x ⟨n, rfl⟩
    have := abs_kernelFun_le (kmeas hkc) hC0 hkb (f n) x
    have h2 : C * ‖f n‖ ≤ C := by nlinarith [hf n, norm_nonneg (f n)]
    exact abs_le.mp (this.trans h2)
  have heq : Equicontinuous ((↑) : A → X → ℝ) := by
    intro x₀
    rw [Metric.equicontinuousAt_iff_right]
    intro ε hε
    filter_upwards [modulus hkc (ε := ε / 2) (by positivity) x₀] with x hx
    rintro ⟨h, ⟨n, rfl⟩⟩
    have := kernelFun_sub_le hkc hkb (by positivity) (f n) hx
    have h2 : ε / 2 * ‖f n‖ ≤ ε / 2 := by nlinarith [hf n, norm_nonneg (f n)]
    change dist (kernelFun k μ (f n : X → ℝ) x₀) (kernelFun k μ (f n : X → ℝ) x) < ε
    rw [Real.dist_eq, abs_sub_comm]
    linarith
  have hcpt := BoundedContinuousFunction.arzela_ascoli (Set.Icc (-C) C) isCompact_Icc A hin heq
  obtain ⟨a, -, φ, hφ, hlim⟩ := hcpt.tendsto_subseq (fun n => subset_closure ⟨n, rfl⟩)
  refine ⟨φ, hφ, BoundedContinuousFunction.toLp (E := ℝ) 2 μ ℝ a, ?_⟩
  have := ((BoundedContinuousFunction.toLp (E := ℝ) 2 μ ℝ).continuous.tendsto a).comp hlim
  refine this.congr (fun i => ?_)
  simp only [Function.comp_apply, G]
  exact toLp_imgBCF hkc hC0 hkb (f (φ i))

include hkc hC0 hkb in
/-- An `L²` eigenvector at `±‖K‖`. -/
theorem exists_eigen_Lp (hsym : ∀ x y, k x y = k y x)
    (hpos : 0 < ‖kernelCLM k C (kmeas hkc) hC0 hkb μ μ‖) :
    ∃ ψ : Lp ℝ 2 μ, ‖ψ‖ = 1 ∧ ∃ c : ℝ, |c| = ‖kernelCLM k C (kmeas hkc) hC0 hkb μ μ‖ ∧
      kernelCLM k C (kmeas hkc) hC0 hkb μ μ ψ = c • ψ := by
  set K := kernelCLM k C (kmeas hkc) hC0 hkb μ μ with hK
  set lam := ‖K‖ with hlam
  have hsa : IsSelfAdjoint K := MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm k C
    (kmeas hkc) hC0 hkb μ hsym
  have hS : (K : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ).IsSymmetric := hsa.isSymmetric
  have hsymm : ∀ u v, inner ℝ (K u) v = inner ℝ u (K v) := fun u v => hS u v
  -- maximizing unit vectors
  have hsup := ContinuousLinearMap.norm_eq_iSup_rayleighQuotient (T := K) hS
  have hchoose : ∀ n : ℕ, ∃ f : Lp ℝ 2 μ, ‖f‖ = 1 ∧
      lam - lam / (n + 2) < |inner ℝ (K f) f| := by
    intro n
    have hε : 0 < lam / (n + 2) := by positivity
    have hlt : lam - lam / (n + 2) < ⨆ x, |K.rayleighQuotient x| := by rw [← hsup]; linarith
    obtain ⟨x, hx⟩ := exists_lt_of_lt_ciSup hlt
    have hx0 : x ≠ 0 := by
      rintro rfl
      simp at hx
      have : lam / ((n : ℝ) + 2) < lam := by
        rw [div_lt_iff₀ (by positivity)]; nlinarith
      linarith
    have hn : ‖x‖ ≠ 0 := norm_ne_zero_iff.mpr hx0
    refine ⟨(‖x‖⁻¹ : ℝ) • x, ?_, ?_⟩
    · rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hn]
    · have hrs := K.rayleigh_smul x (c := (‖x‖⁻¹ : ℝ)) (inv_ne_zero hn)
      have hunit : ‖(‖x‖⁻¹ : ℝ) • x‖ = 1 := by
        rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hn]
      have hrq : K.rayleighQuotient ((‖x‖⁻¹ : ℝ) • x) = inner ℝ (K ((‖x‖⁻¹ : ℝ) • x)) ((‖x‖⁻¹ : ℝ) • x) := by
        rw [ContinuousLinearMap.rayleighQuotient, ContinuousLinearMap.reApplyInnerSelf_apply,
          hunit]
        simp
      rw [← hrq, hrs]
      exact hx
  choose f hf1 hfr using hchoose
  -- `‖K fₙ‖ → λ`
  have hKf_le : ∀ n, ‖K (f n)‖ ≤ lam := fun n => by
    have := K.le_opNorm (f n); rw [hf1 n, mul_one] at this; exact this
  have hKf_ge : ∀ n, |inner ℝ (K (f n)) (f n)| ≤ ‖K (f n)‖ := fun n => by
    have := abs_real_inner_le_norm (K (f n)) (f n); rw [hf1 n, mul_one] at this; exact this
  have hlow : Tendsto (fun n : ℕ => lam - lam / ((n : ℝ) + 2)) atTop (𝓝 lam) := by
    have : Tendsto (fun n : ℕ => lam / ((n : ℝ) + 2)) atTop (𝓝 0) := by
      apply Tendsto.div_atTop tendsto_const_nhds
      exact tendsto_atTop_add_const_right _ 2 tendsto_natCast_atTop_atTop
    simpa using tendsto_const_nhds.sub this
  have hKf : Tendsto (fun n => ‖K (f n)‖) atTop (𝓝 lam) :=
    tendsto_of_tendsto_of_tendsto_of_le_of_le hlow tendsto_const_nhds
      (fun n => ((hfr n).le.trans (hKf_ge n))) hKf_le
  -- `‖K² fₙ − λ² fₙ‖ → 0`
  set A := K.comp K with hA
  have hAf : ∀ n, ‖A (f n) - lam ^ 2 • f n‖ ^ 2 ≤ 2 * lam ^ 2 * (lam ^ 2 - ‖K (f n)‖ ^ 2) := by
    intro n
    have h1 : inner ℝ (A (f n)) (f n) = ‖K (f n)‖ ^ 2 := by
      simp only [hA, ContinuousLinearMap.comp_apply]
      rw [hsymm, real_inner_self_eq_norm_sq]
    have h2 : ‖A (f n)‖ ≤ lam ^ 2 := by
      calc ‖A (f n)‖ = ‖K (K (f n))‖ := rfl
        _ ≤ lam * ‖K (f n)‖ := K.le_opNorm _
        _ ≤ lam * lam := mul_le_mul_of_nonneg_left (hKf_le n) (norm_nonneg _)
        _ = lam ^ 2 := by ring
    have h3 : ‖A (f n) - lam ^ 2 • f n‖ ^ 2
        = ‖A (f n)‖ ^ 2 - 2 * lam ^ 2 * inner ℝ (A (f n)) (f n) + lam ^ 4 := by
      rw [@norm_sub_sq_real, norm_smul, hf1 n, inner_smul_right, Real.norm_eq_abs,
        abs_of_nonneg (by positivity)]
      ring
    rw [h3, h1]
    have : ‖A (f n)‖ ^ 2 ≤ lam ^ 4 := by
      have := pow_le_pow_left₀ (norm_nonneg _) h2 2; nlinarith
    nlinarith
  have hres : Tendsto (fun n => A (f n) - lam ^ 2 • f n) atTop (𝓝 0) := by
    rw [tendsto_zero_iff_norm_tendsto_zero]
    have hb : Tendsto (fun n => Real.sqrt (2 * lam ^ 2 * (lam ^ 2 - ‖K (f n)‖ ^ 2))) atTop (𝓝 0) := by
      have : Tendsto (fun n => 2 * lam ^ 2 * (lam ^ 2 - ‖K (f n)‖ ^ 2)) atTop (𝓝 (2 * lam ^ 2 * (lam ^ 2 - lam ^ 2))) :=
        tendsto_const_nhds.mul (tendsto_const_nhds.sub (hKf.pow 2))
      have h2 := (Real.continuous_sqrt.tendsto _).comp this
      simp only [sub_self, mul_zero, Real.sqrt_zero, Function.comp_def] at h2
      exact h2
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds hb (fun n => norm_nonneg _)
      (fun n => ?_)
    rw [← Real.sqrt_sq (norm_nonneg _)]
    exact Real.sqrt_le_sqrt (hAf n)
  -- the subsequence
  obtain ⟨φ, hφ, g, hg⟩ := exists_subseq hkc hC0 hkb f (fun n => (hf1 n).le)
  have hAg : Tendsto (fun i => A (f (φ i))) atTop (𝓝 (K g)) := by
    have := (K.continuous.tendsto g).comp hg
    simpa [hA, Function.comp_def] using this
  have hl2 : 0 < lam ^ 2 := by positivity
  have hfconv : Tendsto (fun i => f (φ i)) atTop (𝓝 ((lam ^ 2)⁻¹ • K g)) := by
    have h1 : Tendsto (fun i => A (f (φ i)) - (A (f (φ i)) - lam ^ 2 • f (φ i))) atTop
        (𝓝 (K g - 0)) := hAg.sub (hres.comp hφ.tendsto_atTop)
    have h2 : Tendsto (fun i => (lam ^ 2)⁻¹ • (A (f (φ i)) - (A (f (φ i)) - lam ^ 2 • f (φ i))))
        atTop (𝓝 ((lam ^ 2)⁻¹ • (K g - 0))) := h1.const_smul _
    simp only [sub_sub_cancel, sub_zero, smul_smul, inv_mul_cancel₀ hl2.ne', one_smul] at h2
    exact h2
  set ψ := (lam ^ 2)⁻¹ • K g
  have hψ1 : ‖ψ‖ = 1 := by
    have := (continuous_norm.tendsto ψ).comp hfconv
    simp only [Function.comp_def, hf1] at this
    exact tendsto_nhds_unique this tendsto_const_nhds
  have hAψ : A ψ = lam ^ 2 • ψ := by
    have h1 : Tendsto (fun i => A (f (φ i))) atTop (𝓝 (A ψ)) :=
      (A.continuous.tendsto ψ).comp hfconv
    have h2 : Tendsto (fun i => A (f (φ i))) atTop (𝓝 (lam ^ 2 • ψ)) := by
      have := ((hres.comp hφ.tendsto_atTop).add (hfconv.const_smul (lam ^ 2)))
      simpa using this
    exact tendsto_nhds_unique h1 h2
  -- an eigenvector of `K`
  set u := K ψ + lam • ψ
  by_cases hu : u = 0
  · refine ⟨ψ, hψ1, -lam, by simp [abs_of_pos hpos], ?_⟩
    have : K ψ = -(lam • ψ) := eq_neg_of_add_eq_zero_left hu
    rw [this, neg_smul]
  · have hKu : K u = lam • u := by
      have e : K (K ψ) = lam ^ 2 • ψ := hAψ
      simp only [u, map_add, map_smul, e, smul_add, smul_smul]
      rw [show lam ^ 2 = lam * lam by ring, add_comm]
    have hun : ‖u‖ ≠ 0 := norm_ne_zero_iff.mpr hu
    refine ⟨‖u‖⁻¹ • u, ?_, lam, abs_of_pos hpos, ?_⟩
    · rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hun]
    · rw [map_smul, hKu, smul_comm]

include hkc hC0 hkb in
/-- A pointwise eigenfunction at `±‖K‖`. -/
theorem exists_eigen (hsym : ∀ x y, k x y = k y x)
    (hpos : 0 < ‖kernelCLM k C (kmeas hkc) hC0 hkb μ μ‖) :
    ∃ φ : X → ℝ, Measurable φ ∧ (∃ B, ∀ x, |φ x| ≤ B) ∧ ∫ x, φ x ^ 2 ∂μ = 1 ∧
      ∃ c : ℝ, |c| = ‖kernelCLM k C (kmeas hkc) hC0 hkb μ μ‖ ∧
        ∀ z, ∫ y, k z y * φ y ∂μ = c * φ z := by
  obtain ⟨ψ, hψ1, c, hc, hKψ⟩ := exists_eigen_Lp hkc hC0 hkb hsym hpos
  have hc0 : c ≠ 0 := by intro h; rw [h, abs_zero] at hc; linarith
  set φ : X → ℝ := fun z => c⁻¹ * kernelFun k μ (ψ : X → ℝ) z
  have hφψ : φ =ᵐ[μ] (ψ : X → ℝ) := by
    filter_upwards [coeFn_kernelCLM k C (kmeas hkc) hC0 hkb μ μ ψ,
      Lp.coeFn_smul c ψ] with z h1 h2
    have h3 := congrArg (fun v : Lp ℝ 2 μ => (v : X → ℝ)) hKψ
    simp only [φ]
    rw [← h1]
    have : ((kernelCLM k C (kmeas hkc) hC0 hkb μ μ ψ : Lp ℝ 2 μ) : X → ℝ) z
        = ((c • ψ : Lp ℝ 2 μ) : X → ℝ) z := by rw [hKψ]
    rw [this, h2]; simp [hc0]
  refine ⟨φ, measurable_const.mul (stronglyMeasurable_kernelFun (kmeas hkc) ψ).measurable,
    ⟨|c|⁻¹ * (C * ‖ψ‖), fun x => ?_⟩, ?_, c, hc, fun z => ?_⟩
  · simp only [φ]; rw [abs_mul, abs_inv]
    exact mul_le_mul_of_nonneg_left (abs_kernelFun_le (kmeas hkc) hC0 hkb ψ x) (by positivity)
  · have : ∫ x, φ x ^ 2 ∂μ = ∫ x, (ψ : X → ℝ) x ^ 2 ∂μ := by
      refine integral_congr_ae ?_
      filter_upwards [hφψ] with x hx; rw [hx]
    rw [this, ← SlabTransferAdjoint.norm_sq_eq_integral, hψ1, one_pow]
  · have h1 : ∫ y, k z y * φ y ∂μ = kernelFun k μ (ψ : X → ℝ) z := by
      unfold kernelFun
      refine integral_congr_ae ?_
      filter_upwards [hφψ] with y hy; rw [hy]
    rw [h1]; simp only [φ]; field_simp


end MassGap.KernelEigen



namespace ChaineHaar.Noyau

open MeasureTheory
open MassGap.SlabKernelOperator

/-- Existence of an eigenfunction for a continuous, symmetric, strictly positive kernel. Existence and the pointwise equation come from
`MassGap.KernelEigen.exists_eigen` of I. J. Sessford (v0.4.3, DOI 10.5281/zenodo.24296197). The operator norm is applied to the representative
in `Lp` of each bounded measurable function. -/
theorem existe_estPropre {X : Type*} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X]
    [MeasurableSpace X] [BorelSpace X] (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hc : Continuous (Function.uncurry k)) (hsym : ∀ x y, k x y = k y x) (hpos : ∀ x y, 0 < k x y) :
    ∃ φ : X → ℝ, ∃ c : ℝ, EstPropre μ k φ c := by
  letI : Nonempty X := nonempty_of_isProbabilityMeasure μ
  obtain ⟨pmin, _, hmin⟩ := (isCompact_univ (X := X × X)).exists_isMinOn
    Set.univ_nonempty hc.continuousOn
  obtain ⟨pmax, _, hmax⟩ := (isCompact_univ (X := X × X)).exists_isMaxOn
    Set.univ_nonempty hc.continuousOn
  let ε := k pmin.1 pmin.2
  let C := k pmax.1 pmax.2
  have hε : 0 < ε := hpos _ _
  have hC : 0 ≤ C := (hpos pmax.1 pmax.2).le
  have hLower (x y : X) : ε ≤ k x y := isMinOn_iff.mp hmin (x, y) (Set.mem_univ _)
  have hBound (x y : X) : |k x y| ≤ C := by
    rw [abs_of_pos (hpos x y)]
    exact isMaxOn_iff.mp hmax (x, y) (Set.mem_univ _)
  have hMeas := MassGap.KernelEigen.kmeas hc
  let T := kernelCLM k C hMeas hC hBound μ μ
  have hT : 0 < ‖T‖ := norm_pos_iff.mpr
    (kernelCLM_ne_zero k C hMeas hC hBound μ μ hε hLower)
  obtain ⟨φ, hφmeas, hφbound, hφnorm, c, hcabs, hφeigen⟩ :=
    MassGap.KernelEigen.exists_eigen (μ := μ) hc hC hBound hsym hT
  have hcT : |c| = ‖T‖ := hcabs
  have hc0 : c ≠ 0 := abs_pos.mp (hcT.symm ▸ hT)
  refine ⟨φ, c, hφmeas, hφbound, hφnorm, hc0, hφeigen, ?_⟩
  intro g hg ⟨B, hB⟩
  have hgLp : MemLp g 2 μ := MemLp.of_bound hg.aestronglyMeasurable B
    (Filter.Eventually.of_forall fun x => by simpa only [Real.norm_eq_abs] using hB x)
  let G := hgLp.toLp g
  have hG : (G : X → ℝ) =ᵐ[μ] g := hgLp.coeFn_toLp
  have hGnorm : ‖G‖ ^ 2 = ∫ x, g x ^ 2 ∂μ := by
    rw [MassGap.SlabTransferAdjoint.norm_sq_eq_integral]
    apply integral_congr_ae
    filter_upwards [hG] with x hx
    rw [hx]
  have hTG : (T G : X → ℝ) =ᵐ[μ] fun x => ∫ y, k x y * g y ∂μ := by
    filter_upwards [coeFn_kernelCLM k C hMeas hC hBound μ μ G] with x hx
    change (T G : X → ℝ) x = kernelFun k μ (G : X → ℝ) x at hx
    rw [hx]
    unfold kernelFun
    apply integral_congr_ae
    filter_upwards [hG] with y hy
    rw [hy]
  have hTGnorm : ‖T G‖ ^ 2 = ∫ x, (∫ y, k x y * g y ∂μ) ^ 2 ∂μ := by
    rw [MassGap.SlabTransferAdjoint.norm_sq_eq_integral]
    apply integral_congr_ae
    filter_upwards [hTG] with x hx
    rw [hx]
  calc
    (∫ x, (∫ y, k x y * g y ∂μ) ^ 2 ∂μ) = ‖T G‖ ^ 2 := hTGnorm.symm
    _ ≤ (‖T‖ * ‖G‖) ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (T.le_opNorm G) 2
    _ = c ^ 2 * ∫ x, g x ^ 2 ∂μ := by rw [mul_pow, ← hcT, sq_abs, hGnorm]

end ChaineHaar.Noyau




open MeasureTheory

namespace RelaisHaar

/-- La Haar normalisée est invariante par inversion, même sur un groupe non commutatif. -/
theorem inversion {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [LocallyCompactSpace G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [μ.IsHaarMeasure] [IsProbabilityMeasure μ] : μ.IsInvInvariant := by
  letI : μ.IsMulRightInvariant := by
    constructor
    intro g
    letI : IsProbabilityMeasure (μ.map (· * g)) :=
      (Measure.isProbabilityMeasure_map_iff (measurable_mul_const g).aemeasurable).2 inferInstance
    exact Measure.isHaarMeasure_eq_of_isProbabilityMeasure (μ.map (· * g)) μ
  letI : IsProbabilityMeasure μ.inv := by
    change IsProbabilityMeasure (μ.map Inv.inv)
    exact (Measure.isProbabilityMeasure_map_iff measurable_inv.aemeasurable).2 inferInstance
  letI : μ.inv.IsHaarMeasure := { toIsMulLeftInvariant := inferInstance
                                  toIsFiniteMeasureOnCompacts := inferInstance
                                  toIsOpenPosMeasure := inferInstance }
  exact ⟨Measure.isHaarMeasure_eq_of_isProbabilityMeasure μ.inv μ⟩

end RelaisHaar



open MeasureTheory

namespace RelaisHaar

/-- Le renversement du temps inverse la plaquette, puis la conjugue au site source. -/
theorem plaquetteRenversee {G : Type*} [Group G] (W : G → ℝ)
    (hconj : ∀ s p, W (s * p * s⁻¹) = W p) (hinv : ∀ p, W p⁻¹ = W p)
    (x y s d : G) :
    W (x * d * y⁻¹ * s⁻¹) = W (y * d⁻¹ * x⁻¹ * s) := by
  calc
    _ = W ((x * d * y⁻¹ * s⁻¹)⁻¹) := (hinv _).symm
    _ = W (s⁻¹ * (x * d * y⁻¹ * s⁻¹)⁻¹ * (s⁻¹)⁻¹) := (hconj _ _).symm
    _ = _ := by simp [mul_assoc]

/-- La partie temporelle du noyau est symétrique pour toute mesure
    des liens temporels invariante par inversion. -/
theorem temporelSymetrique {V E G : Type*} [Fintype E] [Group G]
    [MeasurableSpace G] [MeasurableInv G]
    (μ : Measure (V → G)) [μ.IsInvInvariant] (src dst : E → V) (W : G → ℝ)
    (hconj : ∀ s p, W (s * p * s⁻¹) = W p) (hinv : ∀ p, W p⁻¹ = W p)
    (x y : E → G) :
    (∫ h, ∏ e, W (x e * h (dst e) * (y e)⁻¹ * (h (src e))⁻¹) ∂μ) =
      ∫ h, ∏ e, W (y e * h (dst e) * (x e)⁻¹ * (h (src e))⁻¹) ∂μ := by
  let F := fun h : V → G => ∏ e, W (y e * h (dst e) * (x e)⁻¹ * (h (src e))⁻¹)
  calc
    _ = ∫ h, F h⁻¹ ∂μ := by
      apply integral_congr_ae
      apply Filter.Eventually.of_forall
      intro h
      apply Finset.prod_congr rfl
      intro e _
      simpa [Pi.inv_apply] using plaquetteRenversee W hconj hinv (x e) (y e) (h (src e)) (h (dst e))
    _ = _ := integral_inv_eq_self F μ

end RelaisHaar


noncomputable section

namespace ChaineHaar.Haar

open MeasureTheory BoiteWilson

theorem isInvInvariant_haarSU2 : haarSU2.IsInvInvariant := by
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  exact RelaisHaar.inversion haarSU2

theorem noyauT_continu (β : ℝ) (a b c : ℕ) : Continuous (Function.uncurry (noyauT β a b c)) := by
  let X := Lien3 a b c → unitary (Quaternion ℝ)
  let H := Site3 a b c → unitary (Quaternion ℝ)
  let μ : Measure H := Measure.pi fun _ : Site3 a b c => haarSU2
  let D := TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β)
  let T := TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β)
  let f := fun (p : X × X) (h : H) => T p.1 h p.2
  letI : IsProbabilityMeasure μ := by dsimp [μ]; infer_instance
  have hD : Continuous D := continuous_poidsGen (pas3 a b c) β
  have hf : Continuous f.uncurry :=
    cyc_continuous_temporal β a b c (x := fun p : (X × X) × H => p.1.1)
      (h := fun p => p.2) (y := fun p => p.1.2)
      (continuous_fst.comp continuous_fst) continuous_snd (continuous_snd.comp continuous_fst)
  have hA : Continuous (fun p : X × X => ∫ h, f p h ∂μ) := by
    simpa only [Measure.restrict_univ] using
      (continuous_parametric_integral_of_continuous (μ := μ) hf (isCompact_univ (X := H)))
  exact (((Real.continuous_sqrt.comp hD).comp continuous_fst).mul hA).mul
    ((Real.continuous_sqrt.comp hD).comp continuous_snd)

theorem noyauT_symm (β : ℝ) (a b c : ℕ) (x y : Lien3 a b c → unitary (Quaternion ℝ)) :
    noyauT β a b c x y = noyauT β a b c y x := by
  let L := slice3 a b c
  let μ := Measure.pi fun _ : Site3 a b c => haarSU2
  letI : μ.IsInvInvariant :=
    @Measure.pi.isInvInvariant (Site3 a b c) (fun _ => unitary (Quaternion ℝ))
      inferInstance (fun _ => instMeasurableSpaceSU2) (fun _ => haarSU2)
      (fun _ => inferInstance) (fun _ => inferInstance)
      (fun _ => ⟨continuous_inv.measurable⟩) (fun _ => isInvInvariant_haarSU2)
  let W := WilsonQuat.wilsonW β
  have hconj (s p : unitary (Quaternion ℝ)) : W (s * p * s⁻¹) = W p :=
    WilsonQuat.wilsonW_central β ⊤ ⟨s, trivial⟩ ⟨p, trivial⟩
  have hT : (∫ h, TransfertFini.temporal L W x h y ∂μ) =
      ∫ h, TransfertFini.temporal L W y h x ∂μ :=
    RelaisHaar.temporelSymetrique μ L.src L.dst W hconj (wilsonW_inv_SU2 β) x y
  unfold noyauT
  rw [hT]
  ring

theorem noyauT_pos (β : ℝ) (a b c : ℕ) (x y : Lien3 a b c → unitary (Quaternion ℝ)) :
    0 < noyauT β a b c x y := by
  let H := Site3 a b c → unitary (Quaternion ℝ)
  let μ : Measure H := Measure.pi fun _ : Site3 a b c => haarSU2
  let T := fun h : H => TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) x h y
  letI : IsProbabilityMeasure μ := by dsimp [μ]; infer_instance
  have hD (z : Lien3 a b c → unitary (Quaternion ℝ)) :
      0 < TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) z :=
    Finset.prod_pos fun _ _ => Real.exp_pos _
  have hT (h : H) : 0 < T h := Finset.prod_pos fun _ _ => Real.exp_pos _
  have hc : Continuous T := cyc_continuous_temporal β a b c (x := fun _ : H => x)
    (h := id) (y := fun _ => y) continuous_const continuous_id continuous_const
  have hs : Function.support T = Set.univ :=
    Set.eq_univ_of_forall fun h => (hT h).ne'
  have hA : 0 < ∫ h, T h ∂μ := by
    apply (integral_pos_iff_support_of_nonneg (fun h => (hT h).le)
      (hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace T))).2
    simp [hs]
  exact mul_pos (mul_pos (Real.sqrt_pos.2 (hD x)) hA) (Real.sqrt_pos.2 (hD y))

theorem noyauT_borne (β : ℝ) (a b c : ℕ) : Noyau.Borne (noyauT β a b c) := by
  have hc := noyauT_continu β a b c
  obtain ⟨p, _, hp⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hc.continuousOn
  refine ⟨hc.measurable, (noyauT β a b c) p.1 p.2, fun x y => ?_⟩
  rw [abs_of_pos (noyauT_pos β a b c x y)]
  exact isMaxOn_iff.mp hp (x, y) (Set.mem_univ _)

end ChaineHaar.Haar

end


noncomputable section

namespace ChaineHaar

open MeasureTheory SeuilOptimal

theorem hypPairs_FHaar (β : ℝ) (hβ : 0 ≤ β) : Pair.HypPairs (Haar.FHaar β) := by
  intro a b c _ _ _
  let μ := Haar.mesTranche (2 * a) (2 * b) (2 * c)
  let k := Haar.noyauT β (2 * a) (2 * b) (2 * c)
  letI : IsProbabilityMeasure μ := by
    dsimp [μ, Haar.mesTranche]
    infer_instance
  have hk : Noyau.Borne k := Haar.noyauT_borne β (2 * a) (2 * b) (2 * c)
  have hsym := Haar.noyauT_symm β (2 * a) (2 * b) (2 * c)
  obtain ⟨φ, lam, hφ⟩ := Noyau.existe_estPropre μ (k := k)
    (Haar.noyauT_continu β (2 * a) (2 * b) (2 * c)) hsym
    (Haar.noyauT_pos β (2 * a) (2 * b) (2 * c))
  have hf := Noyau.faitsPairs_of_estPropre μ hk hsym hφ
  refine ⟨Noyau.cyc μ k, |lam|, ⟨hf.1, ?_⟩, ?_⟩
  · intro j hj
    rw [Noyau.cyc_pair μ hk hsym j (by omega),
      Noyau.cyc_pair μ hk hsym (j + 1) (by omega),
      Noyau.cyc_pair μ hk hsym (2 * j) (by omega)]
    exact hf.2 j hj
  · intro j _
    exact congrArg Real.log (Haar.ZHaar_cyc β (2 * a) (2 * b) (2 * c) (2 * j))

theorem graine_une_boite_trou_SU2Haar_pair_inconditionnel (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (A : ℕ → ℝ) (lam : ℝ) (hfa : Pair.FaitsPairs A lam)
    (hA : ∀ j : ℕ, 3 ≤ j → Haar.FHaar β (2 * N) (2 * N) (2 * N) (2 * j) = Real.log (A (2 * j))) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      A (2 * (2 ^ j * (16 * n))) / lam ^ (2 * (2 ^ j * (16 * n))) - 1 ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  exact graine_une_boite_trou_SU2Haar_pair β (hypPairs_FHaar β hβ) n hn H_une_boite N hN A lam hfa hA

end ChaineHaar

end










/-!
# Excerpts of `MassGap.KernelPower` and `MassGap.KernelGap` (Ikailo John Sessford)

ATTRIBUTION. "Entroptics Mass Gap", Copyright 2026 Ikailo Inc., licensed under the Apache License, Version 2.0, release v0.4.3, DOI
10.5281/zenodo.24296197. The excerpts are `KernelPower.lean`, lines 4 to 512 (without the `import` lines and the section `Facts`), and
`KernelGap.lean`, lines 4 to 262 (up to the end of `norm_opPow_sq_le`; `gap_of_excited`, `transferData` and `gapAt_half` are left out, although the
heading of the module mentions them). Modified: only these cuts, and the `end` lines that close the section and the namespaces left open.
-/

/-!
# MassGap.KernelPower — iterated kernels, Hilbert–Schmidt bounds, and the four trace facts

For a bounded measurable kernel `k` on a probability space `(X, μ)`:

* `conv μ a c x z = ∫ a x y · c y z dμ(y)` and `iter μ k i = k^{∗(i+1)}` (`iter 0 = k`).
* `hs μ h = ∫∫ h(x,z)² dμ dμ`, the squared Hilbert–Schmidt norm of the kernel `h`.

Proved here, with no trace-class or spectral theory:

* `conv_assoc`, `iter_add` — `k^{∗(i+l+2)} = k^{∗(i+1)} ∗ k^{∗(l+1)}` (Fubini on bounded kernels).
* `hs_conv_le_mul` — `hs (a ∗ c) ≤ hs a · hs c` (Cauchy–Schwarz pointwise).
* `hs_conv_le_norm` — `hs (k ∗ c) ≤ ‖K‖² · hs c`, `K` the `L²` operator of `k`.
* `iter_decomp`, `hs_iter_decomp` — given a normalised eigenfunction `φ` of a symmetric `k` with
  eigenvalue `c`, and `r = k − c φ⊗φ`: `k^{∗(i+1)} = c^{i+1} φ⊗φ + r^{∗(i+1)}` pointwise, and
  `hs(k^{∗(i+1)}) = c^{2(i+1)} + hs(r^{∗(i+1)})`.
* `rem_cont`, `rem_symm` — `r = rem k c φ` is continuous for continuous `k`, `φ`, and symmetric
  for symmetric `k`.
* `powerFacts` — with `|c| = ‖K‖ > 0` and `a m = hs(k^{∗(m/2)})`, the four trace facts
  `DoublingPower.PowerFacts a |c| s m` hold at every even `m ≥ 2`.
* `opPow_coe`, `norm_opPow_sq_le` — `(K^(i+1) f)` is `k^{∗(i+1)}` applied to `f`, and for `f ⊥ φ`,
  `‖K^j f‖² ≤ hs(r^{∗j}) ‖f‖²`.

`a m` is the cyclic integral of `m` copies of `k` when `m` is even: `∫∫ k^{∗j}(x,z) k^{∗j}(z,x)` is
`hs(k^{∗j})` for symmetric `k`. That identification is made where the lattice supplies `k`.
-/

namespace MassGap.KernelPower

open MeasureTheory Real MassGap.SlabKernelOperator

variable {X : Type*} [MeasurableSpace X]

/-- Kernel composition. -/
noncomputable def conv (μ : Measure X) (a c : X → X → ℝ) : X → X → ℝ :=
  fun x z => ∫ y, a x y * c y z ∂μ

/-- `iter μ k i = k^{∗(i+1)}`. -/
noncomputable def iter (μ : Measure X) (k : X → X → ℝ) : ℕ → X → X → ℝ
  | 0 => k
  | i + 1 => conv μ k (iter μ k i)

/-- Squared Hilbert–Schmidt norm of a kernel. -/
noncomputable def hs (μ : Measure X) (h : X → X → ℝ) : ℝ := ∫ x, ∫ z, h x z ^ 2 ∂μ ∂μ

/-- A bounded jointly measurable kernel. -/
structure Bdd (h : X → X → ℝ) : Prop where
  meas : Measurable (Function.uncurry h)
  bdd : ∃ C, ∀ x y, |h x y| ≤ C

variable {μ : Measure X} [IsProbabilityMeasure μ]

/-! ## Integrability bookkeeping -/

theorem integrable_of_bdd {α : Type*} [MeasurableSpace α] {ν : Measure α} [IsFiniteMeasure ν]
    {f : α → ℝ} (hm : Measurable f) {C : ℝ} (hb : ∀ x, |f x| ≤ C) : Integrable f ν :=
  Integrable.of_bound hm.aestronglyMeasurable C
    (Filter.Eventually.of_forall fun x => by simpa [Real.norm_eq_abs] using hb x)

theorem measurable_integral_right {F : X → X → ℝ} (hF : Measurable (Function.uncurry F)) :
    Measurable (fun x => ∫ y, F x y ∂μ) :=
  (hF.stronglyMeasurable.integral_prod_right' (ν := μ)).measurable

theorem abs_integral_le {f : X → ℝ} {C : ℝ} (hb : ∀ y, |f y| ≤ C) : |∫ y, f y ∂μ| ≤ C := by
  have h := norm_integral_le_of_norm_le_const (μ := μ) (f := f) (C := C)
    (Filter.Eventually.of_forall fun y => by simpa [Real.norm_eq_abs] using hb y)
  simpa [Real.norm_eq_abs] using h

theorem Bdd.row {h : X → X → ℝ} (hh : Bdd h) (x : X) : Measurable (h x) :=
  hh.meas.comp measurable_prodMk_left

theorem Bdd.col {h : X → X → ℝ} (hh : Bdd h) (z : X) : Measurable (fun y => h y z) :=
  hh.meas.comp measurable_prodMk_right

theorem Bdd.add {a c : X → X → ℝ} (ha : Bdd a) (hc : Bdd c) : Bdd (fun x y => a x y + c x y) := by
  obtain ⟨Ca, hCa⟩ := ha.bdd
  obtain ⟨Cc, hCc⟩ := hc.bdd
  refine ⟨ha.meas.add hc.meas, Ca + Cc, fun x y => ?_⟩
  exact (abs_add_le _ _).trans (add_le_add (hCa x y) (hCc x y))

theorem Bdd.conv {a c : X → X → ℝ} (ha : Bdd a) (hc : Bdd c) : Bdd (conv μ a c) := by
  obtain ⟨Ca, hCa⟩ := ha.bdd
  obtain ⟨Cc, hCc⟩ := hc.bdd
  refine ⟨?_, Ca * Cc, fun x z => ?_⟩
  · have hm : Measurable (fun p : (X × X) × X => a p.1.1 p.2 * c p.2 p.1.2) :=
      (ha.meas.comp (measurable_fst.fst.prodMk measurable_snd)).mul
        (hc.meas.comp (measurable_snd.prodMk measurable_fst.snd))
    exact (hm.stronglyMeasurable.integral_prod_right' (ν := μ)).measurable
  · apply abs_integral_le
    intro y
    rw [abs_mul]
    exact mul_le_mul (hCa x y) (hCc y z) (abs_nonneg _) ((abs_nonneg _).trans (hCa x y))

theorem Bdd.iter {k : X → X → ℝ} (hk : Bdd k) : ∀ i, Bdd (iter μ k i)
  | 0 => hk
  | i + 1 => hk.conv (Bdd.iter hk i)

theorem Bdd.mul_swap_integrable {F : X → X → ℝ} (hF : Measurable (Function.uncurry F)) {C : ℝ}
    (hb : ∀ x y, |F x y| ≤ C) : Integrable (Function.uncurry F) (μ.prod μ) :=
  integrable_of_bdd hF (fun p => hb p.1 p.2)

theorem swap_bdd {F : X → X → ℝ} (hF : Measurable (Function.uncurry F)) {C : ℝ}
    (hb : ∀ x y, |F x y| ≤ C) :
    ∫ x, ∫ y, F x y ∂μ ∂μ = ∫ y, ∫ x, F x y ∂μ ∂μ :=
  integral_integral_swap (Bdd.mul_swap_integrable hF hb)

/-- `x ↦ ∫ F(x,·)²` is integrable for a bounded measurable kernel. -/
theorem integrable_rowsq {F : X → X → ℝ} (hF : Bdd F) :
    Integrable (fun x => ∫ z, F x z ^ 2 ∂μ) μ := by
  obtain ⟨C, hC⟩ := hF.bdd
  exact integrable_of_bdd (measurable_integral_right (hF.meas.pow_const 2)) (C := C ^ 2)
    (fun x => abs_integral_le fun z => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hC x z) 2)

/-- `‖Kᵀ‖²_HS = ‖K‖²_HS`. -/
theorem hs_swap {F : X → X → ℝ} (hF : Bdd F) : hs μ (fun x z => F z x) = hs μ F := by
  obtain ⟨D, hD⟩ := hF.bdd
  exact swap_bdd (μ := μ) (F := fun x z => F z x ^ 2) ((hF.meas.comp measurable_swap).pow_const 2)
    (C := D ^ 2) (fun x z => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hD z x) 2)

/-! ## Associativity and powers -/

theorem conv_assoc {a b c : X → X → ℝ} (ha : Bdd a) (hb : Bdd b) (hc : Bdd c) :
    conv μ a (conv μ b c) = conv μ (conv μ a b) c := by
  funext x w
  obtain ⟨Ca, hCa⟩ := ha.bdd
  obtain ⟨Cb, hCb⟩ := hb.bdd
  obtain ⟨Cc, hCc⟩ := hc.bdd
  have hF : Measurable (Function.uncurry (fun y z => a x y * (b y z * c z w))) :=
    ((ha.row x).comp measurable_fst).mul
      (hb.meas.mul ((hc.col w).comp measurable_snd))
  have hFb : ∀ y z, |a x y * (b y z * c z w)| ≤ Ca * (Cb * Cc) := by
    intro y z
    rw [abs_mul, abs_mul]
    have h0a : 0 ≤ Ca := (abs_nonneg _).trans (hCa x y)
    have h0b : 0 ≤ Cb := (abs_nonneg _).trans (hCb y z)
    exact mul_le_mul (hCa x y) (mul_le_mul (hCb y z) (hCc z w) (abs_nonneg _) h0b)
      (by positivity) h0a
  unfold conv
  calc ∫ y, a x y * (∫ z, b y z * c z w ∂μ) ∂μ
      = ∫ y, ∫ z, a x y * (b y z * c z w) ∂μ ∂μ := by
        congr 1; funext y; rw [integral_const_mul]
    _ = ∫ z, ∫ y, a x y * (b y z * c z w) ∂μ ∂μ := swap_bdd hF hFb
    _ = ∫ z, (∫ y, a x y * b y z ∂μ) * c z w ∂μ := by
        congr 1; funext z; rw [← integral_mul_const]; congr 1; funext y; ring

theorem iter_add {k : X → X → ℝ} (hk : Bdd k) (i l : ℕ) :
    iter μ k (i + l + 1) = conv μ (iter μ k i) (iter μ k l) := by
  induction i with
  | zero => simp [iter]
  | succ i ih =>
    have e : i + 1 + l + 1 = (i + l + 1) + 1 := by omega
    rw [e]
    change conv μ k (iter μ k (i + l + 1)) = conv μ (conv μ k (iter μ k i)) (iter μ k l)
    rw [ih, conv_assoc hk (hk.iter i) (hk.iter l)]

/-! ## Hilbert–Schmidt inequalities -/

/-- Cauchy–Schwarz for integrals, by the discriminant. -/
theorem sq_integral_mul_le {α : Type*} [MeasurableSpace α] {ν : Measure α} {f g : α → ℝ}
    (hf : Integrable (fun x => f x ^ 2) ν) (hg : Integrable (fun x => g x ^ 2) ν)
    (hfg : Integrable (fun x => f x * g x) ν) :
    (∫ x, f x * g x ∂ν) ^ 2 ≤ (∫ x, f x ^ 2 ∂ν) * (∫ x, g x ^ 2 ∂ν) := by
  have key : ∀ t : ℝ, 0 ≤ (∫ x, g x ^ 2 ∂ν) * (t * t) + (-2 * ∫ x, f x * g x ∂ν) * t
      + ∫ x, f x ^ 2 ∂ν := by
    intro t
    have i1 : Integrable (fun x => f x ^ 2 - 2 * t * (f x * g x)) ν := hf.sub (hfg.const_mul (2 * t))
    have i2 : Integrable (fun x => 2 * t * (f x * g x)) ν := hfg.const_mul (2 * t)
    have i3 : Integrable (fun x => t ^ 2 * g x ^ 2) ν := hg.const_mul (t ^ 2)
    have h0 : 0 ≤ ∫ x, (f x ^ 2 - 2 * t * (f x * g x) + t ^ 2 * g x ^ 2) ∂ν := by
      apply integral_nonneg
      intro x
      have : f x ^ 2 - 2 * t * (f x * g x) + t ^ 2 * g x ^ 2 = (f x - t * g x) ^ 2 := by ring
      simp only [this]; positivity
    rw [integral_add i1 i3, integral_sub hf i2, integral_const_mul, integral_const_mul] at h0
    nlinarith
  have := discrim_le_zero key
  unfold discrim at this
  nlinarith

omit [IsProbabilityMeasure μ] in
theorem hs_nonneg (h : X → X → ℝ) : 0 ≤ hs μ h :=
  integral_nonneg fun _ => integral_nonneg fun _ => sq_nonneg _

theorem hs_conv_le_mul {a c : X → X → ℝ} (ha : Bdd a) (hc : Bdd c) :
    hs μ (conv μ a c) ≤ hs μ a * hs μ c := by
  obtain ⟨Ca, hCa⟩ := ha.bdd
  obtain ⟨Cc, hCc⟩ := hc.bdd
  have hCa0 : ∀ x y, |a x y| ^ 2 ≤ Ca ^ 2 := fun x y =>
    pow_le_pow_left₀ (abs_nonneg _) (hCa x y) 2
  have hCc0 : ∀ x y, |c x y| ^ 2 ≤ Cc ^ 2 := fun x y =>
    pow_le_pow_left₀ (abs_nonneg _) (hCc x y) 2
  set A : X → ℝ := fun x => ∫ y, a x y ^ 2 ∂μ with hA
  set B : X → ℝ := fun z => ∫ y, c y z ^ 2 ∂μ with hB
  have hAm : Measurable A := measurable_integral_right (F := fun x y => a x y ^ 2) (ha.meas.pow_const 2)
  have hBm : Measurable B :=
    measurable_integral_right (F := fun z y => c y z ^ 2)
      ((hc.meas.comp measurable_swap).pow_const 2)
  have hAb : ∀ x, |A x| ≤ Ca ^ 2 := fun x => abs_integral_le fun y => by
    rw [abs_pow]; exact hCa0 x y
  have hBb : ∀ z, |B z| ≤ Cc ^ 2 := fun z => abs_integral_le fun y => by
    rw [abs_pow]; exact hCc0 y z
  have hpt : ∀ x z, conv μ a c x z ^ 2 ≤ A x * B z := by
    intro x z
    apply sq_integral_mul_le
    · exact integrable_of_bdd ((ha.row x).pow_const 2) (fun y => by rw [abs_pow]; exact hCa0 x y)
    · exact integrable_of_bdd ((hc.col z).pow_const 2) (fun y => by rw [abs_pow]; exact hCc0 y z)
    · refine integrable_of_bdd ((ha.row x).mul (hc.col z)) (C := Ca * Cc) (fun y => ?_)
      rw [abs_mul]
      exact mul_le_mul (hCa x y) (hCc y z) (abs_nonneg _) ((abs_nonneg _).trans (hCa x y))
  have hconv := (ha.conv (μ := μ) hc)
  obtain ⟨Cv, hCv⟩ := hconv.bdd
  have hinner : ∀ x, ∫ z, conv μ a c x z ^ 2 ∂μ ≤ ∫ z, A x * B z ∂μ := by
    intro x
    refine integral_mono_of_nonneg (Filter.Eventually.of_forall fun z => sq_nonneg _) ?_
      (Filter.Eventually.of_forall fun z => hpt x z)
    exact integrable_of_bdd (measurable_const.mul hBm) (C := Ca ^ 2 * Cc ^ 2) (fun z => by
      rw [abs_mul]; exact mul_le_mul (hAb x) (hBb z) (abs_nonneg _) (by positivity))
  have hB_int : ∫ z, B z ∂μ = hs μ c := by
    rw [hB]; exact hs_swap hc
  calc hs μ (conv μ a c) = ∫ x, ∫ z, conv μ a c x z ^ 2 ∂μ ∂μ := rfl
    _ ≤ ∫ x, ∫ z, A x * B z ∂μ ∂μ := by
        refine integral_mono_of_nonneg
          (Filter.Eventually.of_forall fun x => integral_nonneg fun z => sq_nonneg _) ?_
          (Filter.Eventually.of_forall hinner)
        refine integrable_of_bdd ?_ (C := Ca ^ 2 * Cc ^ 2) (fun x => ?_)
        · simp_rw [integral_const_mul]; exact hAm.mul measurable_const
        · rw [integral_const_mul, abs_mul]
          exact mul_le_mul (hAb x) (abs_integral_le hBb) (abs_nonneg _) (by positivity)
    _ = (∫ x, A x ∂μ) * ∫ z, B z ∂μ := by
        simp_rw [integral_const_mul]; rw [integral_mul_const]
    _ = hs μ a * hs μ c := by rw [hB_int]; rfl

section Operator

variable {k : X → X → ℝ} {C : ℝ} (hkm : Measurable (Function.uncurry k)) (hC0 : 0 ≤ C)
  (hkb : ∀ x y, |k x y| ≤ C)

omit [IsProbabilityMeasure μ] in
/-- `kernelFun` depends on `f` only through its a.e. class. -/
theorem kernelFun_congr {h : X → X → ℝ} {f g : X → ℝ} (hfg : f =ᵐ[μ] g) (x : X) :
    kernelFun h μ f x = kernelFun h μ g x := by
  unfold kernelFun
  refine integral_congr_ae ?_
  filter_upwards [hfg] with y hy
  rw [hy]

include hkm hC0 hkb in
/-- `hs (k ∗ c) ≤ ‖K‖² · hs c`. -/
theorem hs_conv_le_norm {c : X → X → ℝ} (hc : Bdd c) :
    hs μ (conv μ k c) ≤ ‖kernelCLM k C hkm hC0 hkb μ μ‖ ^ 2 * hs μ c := by
  obtain ⟨Cc, hCc⟩ := hc.bdd
  set K := kernelCLM k C hkm hC0 hkb μ μ
  have hcol : ∀ z, MemLp (fun y => c y z) 2 μ := fun z =>
    MemLp.of_bound (hc.col z).aestronglyMeasurable Cc
      (Filter.Eventually.of_forall fun y => by simpa [Real.norm_eq_abs] using hCc y z)
  have hz : ∀ z, ∫ x, conv μ k c x z ^ 2 ∂μ ≤ ‖K‖ ^ 2 * ∫ y, c y z ^ 2 ∂μ := by
    intro z
    set g : Lp ℝ 2 μ := (hcol z).toLp _
    have hgc : (g : X → ℝ) =ᵐ[μ] fun y => c y z := (hcol z).coeFn_toLp
    have h1 : ‖K g‖ ^ 2 = ∫ x, conv μ k c x z ^ 2 ∂μ := by
      rw [SlabTransferAdjoint.norm_sq_eq_integral]
      refine integral_congr_ae ?_
      filter_upwards [coeFn_kernelCLM k C hkm hC0 hkb μ μ g] with x hx
      rw [hx, kernelFun_congr hgc x]
      rfl
    have h2 : ‖g‖ ^ 2 = ∫ y, c y z ^ 2 ∂μ := by
      rw [SlabTransferAdjoint.norm_sq_eq_integral]
      refine integral_congr_ae ?_
      filter_upwards [hgc] with y hy
      rw [hy]
    have h3 : ‖K g‖ ^ 2 ≤ ‖K‖ ^ 2 * ‖g‖ ^ 2 := by
      rw [← mul_pow]
      exact pow_le_pow_left₀ (norm_nonneg _) (K.le_opNorm g) 2
    rw [← h1, ← h2]; exact h3
  have hconv := (Bdd.conv (μ := μ) ⟨hkm, C, hkb⟩ hc)
  obtain ⟨Cv, hCv⟩ := hconv.bdd
  have hm1 : Measurable (Function.uncurry (fun x z => conv μ k c x z ^ 2)) := hconv.meas.pow_const 2
  have hm2 : Measurable (Function.uncurry (fun z y => c y z ^ 2)) :=
    (hc.meas.comp measurable_swap).pow_const 2
  calc hs μ (conv μ k c) = ∫ x, ∫ z, conv μ k c x z ^ 2 ∂μ ∂μ := rfl
    _ = ∫ z, ∫ x, conv μ k c x z ^ 2 ∂μ ∂μ :=
        swap_bdd hm1 (C := Cv ^ 2) (fun x z => by
          rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hCv x z) 2)
    _ ≤ ∫ z, ‖K‖ ^ 2 * ∫ y, c y z ^ 2 ∂μ ∂μ := by
        refine integral_mono_of_nonneg
          (Filter.Eventually.of_forall fun z => integral_nonneg fun x => sq_nonneg _) ?_
          (Filter.Eventually.of_forall hz)
        refine integrable_of_bdd (measurable_const.mul (measurable_integral_right hm2))
          (C := ‖K‖ ^ 2 * Cc ^ 2) (fun z => ?_)
        rw [abs_mul, abs_of_nonneg (by positivity : (0 : ℝ) ≤ ‖K‖ ^ 2)]
        exact mul_le_mul_of_nonneg_left (abs_integral_le fun y => by
          rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hCc y z) 2) (by positivity)
    _ = ‖K‖ ^ 2 * ∫ z, ∫ y, c y z ^ 2 ∂μ ∂μ := integral_const_mul _ _
    _ = ‖K‖ ^ 2 * hs μ c := congrArg (‖K‖ ^ 2 * ·) (hs_swap hc)

include hkm hC0 hkb in
/-- `hs(k^{∗(i+l+1)}) ≤ ‖K‖^{2l} hs(k^{∗(i+1)})`. -/
theorem hs_iter_le (i l : ℕ) :
    hs μ (iter μ k (i + l)) ≤ ‖kernelCLM k C hkm hC0 hkb μ μ‖ ^ (2 * l) * hs μ (iter μ k i) := by
  have hk : Bdd k := ⟨hkm, C, hkb⟩
  induction l with
  | zero => simp
  | succ l ih =>
    have e : i + (l + 1) = (i + l) + 1 := by omega
    rw [e]
    change hs μ (conv μ k (iter μ k (i + l))) ≤ _
    calc hs μ (conv μ k (iter μ k (i + l)))
        ≤ ‖kernelCLM k C hkm hC0 hkb μ μ‖ ^ 2 * hs μ (iter μ k (i + l)) :=
          hs_conv_le_norm hkm hC0 hkb (hk.iter (i + l))
      _ ≤ ‖kernelCLM k C hkm hC0 hkb μ μ‖ ^ 2 *
            (‖kernelCLM k C hkm hC0 hkb μ μ‖ ^ (2 * l) * hs μ (iter μ k i)) :=
          mul_le_mul_of_nonneg_left ih (by positivity)
      _ = _ := by ring

end Operator

/-! ## The eigen-decomposition -/

section Eigen

variable {k : X → X → ℝ} (hk : Bdd k) (hsym : ∀ x y, k x y = k y x)
  {φ : X → ℝ} (hφm : Measurable φ) {B : ℝ} (hφb : ∀ x, |φ x| ≤ B)
  (hφ1 : ∫ x, φ x ^ 2 ∂μ = 1) {c : ℝ} (heig : ∀ z, ∫ y, k z y * φ y ∂μ = c * φ z)

/-- The remainder kernel `k − c φ⊗φ`. -/
def rem (k : X → X → ℝ) (c : ℝ) (φ : X → ℝ) : X → X → ℝ := fun x y => k x y - c * φ x * φ y

omit [MeasurableSpace X] in
/-- The remainder of a continuous kernel and a continuous `φ` is continuous. -/
theorem rem_cont [TopologicalSpace X] (hkc : Continuous (Function.uncurry k))
    (hφc : Continuous φ) : Continuous (Function.uncurry (rem k c φ)) := by
  have e : Function.uncurry (rem k c φ) = fun p : X × X => k p.1 p.2 - c * φ p.1 * φ p.2 := rfl
  rw [e]
  exact hkc.sub ((continuous_const.mul (hφc.comp continuous_fst)).mul (hφc.comp continuous_snd))

omit [MeasurableSpace X] in
include hsym in
/-- The remainder of a symmetric kernel is symmetric. -/
theorem rem_symm (x y : X) : rem k c φ x y = rem k c φ y x := by
  unfold MassGap.KernelPower.rem; rw [hsym]; ring

include hk hφm hφb in
theorem Bdd.rem : Bdd (rem k c φ) := by
  obtain ⟨Ck, hCk⟩ := hk.bdd
  refine ⟨hk.meas.sub ((measurable_const.mul (hφm.comp measurable_fst)).mul
    (hφm.comp measurable_snd)), Ck + |c| * B * B, fun x y => ?_⟩
  unfold MassGap.KernelPower.rem
  have hB0 : 0 ≤ B := (abs_nonneg _).trans (hφb x)
  calc |k x y - c * φ x * φ y| ≤ |k x y| + |c * φ x * φ y| := abs_sub _ _
    _ ≤ Ck + |c| * B * B := by
        rw [abs_mul, abs_mul]
        exact add_le_add (hCk x y) (mul_le_mul (mul_le_mul_of_nonneg_left (hφb x) (abs_nonneg _))
          (hφb y) (abs_nonneg _) (by positivity))

theorem integrable_mul_of_bdd {f g : X → ℝ} (hf : Measurable f) (hg : Measurable g) {Cf Cg : ℝ}
    (hfb : ∀ x, |f x| ≤ Cf) (hgb : ∀ x, |g x| ≤ Cg) : Integrable (fun x => f x * g x) μ :=
  integrable_of_bdd (hf.mul hg) (C := Cf * Cg) (fun x => by
    rw [abs_mul]; exact mul_le_mul (hfb x) (hgb x) (abs_nonneg _) ((abs_nonneg _).trans (hfb x)))

include hk hφm hφb hφ1 heig in
theorem rem_row_orth (z : X) : ∫ y, rem k c φ z y * φ y ∂μ = 0 := by
  obtain ⟨Ck, hCk⟩ := hk.bdd
  unfold MassGap.KernelPower.rem
  have e : (fun y => (k z y - c * φ z * φ y) * φ y)
      = fun y => k z y * φ y - (c * φ z) * φ y ^ 2 := by funext y; ring
  rw [e, integral_sub (integrable_mul_of_bdd (hk.row z) hφm (hCk z) hφb)
    ((integrable_of_bdd (hφm.pow_const 2) (C := B ^ 2) (fun y => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hφb y) 2)).const_mul _),
    integral_const_mul, hφ1, heig z]
  ring

include hk hsym hφm hφb hφ1 heig in
theorem rem_col_orth (z : X) : ∫ y, φ y * rem k c φ y z ∂μ = 0 := by
  have e : (fun y => φ y * rem k c φ y z) = fun y => rem k c φ z y * φ y := by
    funext y; unfold MassGap.KernelPower.rem; rw [hsym y z]; ring
  rw [e]; exact rem_row_orth hk hφm hφb hφ1 heig z

include hk hsym hφm hφb hφ1 heig in
theorem iter_rem_col_orth : ∀ (i : ℕ) (z : X), ∫ y, φ y * iter μ (rem k c φ) i y z ∂μ = 0
  | 0, z => rem_col_orth hk hsym hφm hφb hφ1 heig z
  | i + 1, z => by
    have hr := Bdd.rem hk hφm hφb (c := c)
    have hri := hr.iter (μ := μ) i
    obtain ⟨Cr, hCr⟩ := hr.bdd
    obtain ⟨Ci, hCi⟩ := hri.bdd
    have hF : Measurable (Function.uncurry
        (fun y w => φ y * (rem k c φ y w * iter μ (rem k c φ) i w z))) :=
      (hφm.comp measurable_fst).mul (hr.meas.mul ((hri.col z).comp measurable_snd))
    have hFb : ∀ y w, |φ y * (rem k c φ y w * iter μ (rem k c φ) i w z)| ≤ B * (Cr * Ci) := by
      intro y w
      rw [abs_mul, abs_mul]
      exact mul_le_mul (hφb y) (mul_le_mul (hCr y w) (hCi w z) (abs_nonneg _)
        ((abs_nonneg _).trans (hCr y w))) (by positivity) ((abs_nonneg _).trans (hφb y))
    change ∫ y, φ y * (∫ w, rem k c φ y w * iter μ (rem k c φ) i w z ∂μ) ∂μ = 0
    calc ∫ y, φ y * (∫ w, rem k c φ y w * iter μ (rem k c φ) i w z ∂μ) ∂μ
        = ∫ y, ∫ w, φ y * (rem k c φ y w * iter μ (rem k c φ) i w z) ∂μ ∂μ := by
          congr 1; funext y; rw [integral_const_mul]
      _ = ∫ w, ∫ y, φ y * (rem k c φ y w * iter μ (rem k c φ) i w z) ∂μ ∂μ := swap_bdd hF hFb
      _ = ∫ w, (∫ y, φ y * rem k c φ y w ∂μ) * iter μ (rem k c φ) i w z ∂μ := by
          congr 1; funext w; rw [← integral_mul_const]; congr 1; funext y; ring
      _ = 0 := by simp [rem_col_orth hk hsym hφm hφb hφ1 heig]

include hk hφm hφb hφ1 heig in
theorem iter_rem_row_orth : ∀ (i : ℕ) (x : X), ∫ z, iter μ (rem k c φ) i x z * φ z ∂μ = 0
  | 0, x => rem_row_orth hk hφm hφb hφ1 heig x
  | i + 1, x => by
    have hr := Bdd.rem hk hφm hφb (c := c)
    have hri := hr.iter (μ := μ) i
    obtain ⟨Cr, hCr⟩ := hr.bdd
    obtain ⟨Ci, hCi⟩ := hri.bdd
    have hF : Measurable (Function.uncurry
        (fun z w => rem k c φ x w * (iter μ (rem k c φ) i w z * φ z))) :=
      ((hr.row x).comp measurable_snd).mul
        ((hri.meas.comp measurable_swap).mul (hφm.comp measurable_fst))
    have hFb : ∀ z w, |rem k c φ x w * (iter μ (rem k c φ) i w z * φ z)| ≤ Cr * (Ci * B) := by
      intro z w
      rw [abs_mul, abs_mul]
      exact mul_le_mul (hCr x w) (mul_le_mul (hCi w z) (hφb z) (abs_nonneg _)
        ((abs_nonneg _).trans (hCi w z))) (by positivity) ((abs_nonneg _).trans (hCr x w))
    change ∫ z, (∫ w, rem k c φ x w * iter μ (rem k c φ) i w z ∂μ) * φ z ∂μ = 0
    calc ∫ z, (∫ w, rem k c φ x w * iter μ (rem k c φ) i w z ∂μ) * φ z ∂μ
        = ∫ z, ∫ w, rem k c φ x w * (iter μ (rem k c φ) i w z * φ z) ∂μ ∂μ := by
          congr 1; funext z; rw [← integral_mul_const]; congr 1; funext w; ring
      _ = ∫ w, ∫ z, rem k c φ x w * (iter μ (rem k c φ) i w z * φ z) ∂μ ∂μ := swap_bdd hF hFb
      _ = ∫ w, rem k c φ x w * (∫ z, iter μ (rem k c φ) i w z * φ z ∂μ) ∂μ := by
          congr 1; funext w; rw [integral_const_mul]
      _ = 0 := by simp [iter_rem_row_orth i]

include hk hsym hφm hφb hφ1 heig in
/-- `k^{∗(i+1)} = c^{i+1} φ⊗φ + r^{∗(i+1)}` pointwise. -/
theorem iter_decomp : ∀ (i : ℕ) (x z : X),
    iter μ k i x z = c ^ (i + 1) * φ x * φ z + iter μ (rem k c φ) i x z
  | 0, x, z => by simp [iter, rem]
  | i + 1, x, z => by
    have hr := Bdd.rem hk hφm hφb (c := c)
    have hri := hr.iter (μ := μ) i
    obtain ⟨Cr, hCr⟩ := hr.bdd
    obtain ⟨Ci, hCi⟩ := hri.bdd
    have IH := iter_decomp i
    change ∫ y, k x y * iter μ k i y z ∂μ = _
    have e1 : (fun y => k x y * iter μ k i y z)
        = fun y => (c * φ x * c ^ (i + 1) * φ z) * φ y ^ 2
          + ((c * φ x) * (φ y * iter μ (rem k c φ) i y z)
          + ((c ^ (i + 1) * φ z) * (rem k c φ x y * φ y)
          + rem k c φ x y * iter μ (rem k c φ) i y z)) := by
      funext y; rw [IH y z]; unfold MassGap.KernelPower.rem; ring
    have hφ2 : Integrable (fun y => φ y ^ 2) μ := integrable_of_bdd (hφm.pow_const 2) (C := B ^ 2)
      (fun y => by rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hφb y) 2)
    have i2 : Integrable (fun y => φ y * iter μ (rem k c φ) i y z) μ :=
      integrable_mul_of_bdd hφm (hri.col z) hφb (fun y => hCi y z)
    have i3 : Integrable (fun y => rem k c φ x y * φ y) μ :=
      integrable_mul_of_bdd (hr.row x) hφm (fun y => hCr x y) hφb
    have i4 : Integrable (fun y => rem k c φ x y * iter μ (rem k c φ) i y z) μ :=
      integrable_mul_of_bdd (hr.row x) (hri.col z) (fun y => hCr x y) (fun y => hCi y z)
    have j1 : Integrable (fun y => (c * φ x * c ^ (i + 1) * φ z) * φ y ^ 2) μ := hφ2.const_mul _
    have j2 : Integrable (fun y => (c * φ x) * (φ y * iter μ (rem k c φ) i y z)) μ := i2.const_mul _
    have j3 : Integrable (fun y => (c ^ (i + 1) * φ z) * (rem k c φ x y * φ y)) μ := i3.const_mul _
    have j34 : Integrable (fun y => (c ^ (i + 1) * φ z) * (rem k c φ x y * φ y)
        + rem k c φ x y * iter μ (rem k c φ) i y z) μ := j3.add i4
    have j234 : Integrable (fun y => (c * φ x) * (φ y * iter μ (rem k c φ) i y z)
        + ((c ^ (i + 1) * φ z) * (rem k c φ x y * φ y)
        + rem k c φ x y * iter μ (rem k c φ) i y z)) μ := j2.add j34
    rw [e1, integral_add j1 j234, integral_add j2 j34, integral_add j3 i4,
      integral_const_mul, integral_const_mul, integral_const_mul, hφ1, iter_rem_col_orth hk hsym hφm hφb hφ1 heig i z,
      rem_row_orth hk hφm hφb hφ1 heig x]
    change _ = _ + conv μ (rem k c φ) (iter μ (rem k c φ) i) x z
    unfold conv
    ring

include hk hsym hφm hφb hφ1 heig in
/-- `hs(k^{∗(i+1)}) = c^{2(i+1)} + hs(r^{∗(i+1)})`. -/
theorem hs_iter_decomp (i : ℕ) :
    hs μ (iter μ k i) = c ^ (2 * (i + 1)) + hs μ (iter μ (rem k c φ) i) := by
  have hr := Bdd.rem hk hφm hφb (c := c)
  have hri := hr.iter (μ := μ) i
  obtain ⟨Ci, hCi⟩ := hri.bdd
  have hφ2 : Integrable (fun y => φ y ^ 2) μ := integrable_of_bdd (hφm.pow_const 2) (C := B ^ 2)
    (fun y => by rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hφb y) 2)
  have hpt : ∀ x, ∫ z, iter μ k i x z ^ 2 ∂μ
      = c ^ (2 * (i + 1)) * φ x ^ 2 + ∫ z, iter μ (rem k c φ) i x z ^ 2 ∂μ := by
    intro x
    have e : (fun z => iter μ k i x z ^ 2)
        = fun z => (c ^ (2 * (i + 1)) * φ x ^ 2) * φ z ^ 2
          + ((2 * c ^ (i + 1) * φ x) * (iter μ (rem k c φ) i x z * φ z)
          + iter μ (rem k c φ) i x z ^ 2) := by
      funext z; rw [iter_decomp hk hsym hφm hφb hφ1 heig i x z]; ring
    have i2 : Integrable (fun z => iter μ (rem k c φ) i x z * φ z) μ :=
      integrable_mul_of_bdd (hri.row x) hφm (fun z => hCi x z) hφb
    have i3 : Integrable (fun z => iter μ (rem k c φ) i x z ^ 2) μ :=
      integrable_of_bdd ((hri.row x).pow_const 2) (C := Ci ^ 2) (fun z => by
        rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hCi x z) 2)
    have j1 : Integrable (fun z => (c ^ (2 * (i + 1)) * φ x ^ 2) * φ z ^ 2) μ := hφ2.const_mul _
    have j2 : Integrable (fun z => (2 * c ^ (i + 1) * φ x) * (iter μ (rem k c φ) i x z * φ z)) μ :=
      i2.const_mul _
    have j23 : Integrable (fun z => (2 * c ^ (i + 1) * φ x) * (iter μ (rem k c φ) i x z * φ z)
        + iter μ (rem k c φ) i x z ^ 2) μ := j2.add i3
    rw [e, integral_add j1 j23, integral_add j2 i3, integral_const_mul, integral_const_mul, hφ1,
      iter_rem_row_orth hk hφm hφb hφ1 heig i x]
    ring
  unfold hs
  simp_rw [hpt]
  have i4 : Integrable (fun x => ∫ z, iter μ (rem k c φ) i x z ^ 2 ∂μ) μ := integrable_rowsq hri
  have j1 : Integrable (fun x => c ^ (2 * (i + 1)) * φ x ^ 2) μ := hφ2.const_mul _
  rw [integral_add j1 i4, integral_const_mul, hφ1, mul_one]

end Eigen

end MassGap.KernelPower


/-!
# MassGap.KernelGap — the transfer gap of a symmetric kernel operator from its trace facts

`K` is the `L²(μ)` operator of a bounded measurable symmetric kernel `k`, and `φ` a normalised
eigenfunction, `∫ k(z,y)φ(y) = c φ(z)` with `|c| = ‖K‖ > 0`. `vac = φ` in `L²`.

* `opPow_coe` — `K^(i+1) f` is the iterated kernel `k^{∗(i+1)}` applied to `f`, a.e.
* `norm_opPow_sq_le` — for `f ⊥ vac` and `j ≥ 1`: `‖K^j f‖² ≤ hs(r^{∗j}) ‖f‖²`, with `r = k − cφ⊗φ`.
* `root_extract` — on a real inner product space, for `T` self-adjoint with `T v = c v` and
  `‖T^h g‖² ≤ S‖g‖²` on `v⊥`: `‖T^n f‖^(2^k) ≤ S ‖f‖^(2^k)` on `v⊥` whenever `2h = 2^k n`.
* `gap_of_excited` — if the relative excited weight at `m = 2^k n` (`n` even) is at most
  `(1/2)^(2^k)`, then `‖K^n f‖ ≤ ½ ‖K‖^n ‖f‖` for every `f ⊥ vac`.
* `transferData`, `gapAt_half` — the normalised `n`-step transfer `‖K‖^{-n} K^n` with vacuum `vac`
  as a `Transfer.TransferData` on `L²`, and `TransferGap.GapAt` at `r = 1/2` for it.
-/

namespace MassGap.KernelGap

open MeasureTheory Real MassGap.SlabKernelOperator MassGap.KernelPower

variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]

/-! ## Root extraction on an inner product space -/

section Abstract

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem pow_symm {T : E →L[ℝ] E} (hT : ∀ u w, inner ℝ (T u) w = inner ℝ u (T w)) :
    ∀ (p : ℕ) (u w : E), inner ℝ ((T ^ p) u) w = inner ℝ u ((T ^ p) w)
  | 0, u, w => by simp
  | p + 1, u, w => by
    rw [pow_succ, ContinuousLinearMap.mul_apply, ContinuousLinearMap.mul_apply, pow_symm hT p, hT]
    congr 1
    rw [← ContinuousLinearMap.mul_apply, ← ContinuousLinearMap.mul_apply, ← pow_succ', ← pow_succ]

theorem norm_pow_sq_le {T : E →L[ℝ] E} (hT : ∀ u w, inner ℝ (T u) w = inner ℝ u (T w))
    (p : ℕ) (f : E) : ‖(T ^ p) f‖ ^ 2 ≤ ‖f‖ * ‖(T ^ (2 * p)) f‖ := by
  rw [← real_inner_self_eq_norm_sq ((T ^ p) f), pow_symm hT, ← ContinuousLinearMap.mul_apply, ← pow_add,
    show p + p = 2 * p by ring]
  exact real_inner_le_norm f ((T ^ (2 * p)) f)

theorem norm_pow_chain {T : E →L[ℝ] E} (hT : ∀ u w, inner ℝ (T u) w = inner ℝ u (T w))
    (n : ℕ) (f : E) : ∀ i : ℕ, ‖(T ^ n) f‖ ^ (2 ^ i) ≤ ‖f‖ ^ (2 ^ i - 1) * ‖(T ^ (2 ^ i * n)) f‖
  | 0 => by simp
  | i + 1 => by
    have IH := norm_pow_chain hT n f i
    have h1 := norm_pow_sq_le hT (2 ^ i * n) f
    have hpos : 1 ≤ 2 ^ i := Nat.one_le_two_pow
    calc ‖(T ^ n) f‖ ^ (2 ^ (i + 1)) = (‖(T ^ n) f‖ ^ (2 ^ i)) ^ 2 := by
          rw [← pow_mul, pow_succ]
      _ ≤ (‖f‖ ^ (2 ^ i - 1) * ‖(T ^ (2 ^ i * n)) f‖) ^ 2 :=
          pow_le_pow_left₀ (by positivity) IH 2
      _ = ‖f‖ ^ (2 * (2 ^ i - 1)) * ‖(T ^ (2 ^ i * n)) f‖ ^ 2 := by rw [mul_pow, ← pow_mul]; ring_nf
      _ ≤ ‖f‖ ^ (2 * (2 ^ i - 1)) * (‖f‖ * ‖(T ^ (2 * (2 ^ i * n))) f‖) :=
          mul_le_mul_of_nonneg_left h1 (by positivity)
      _ = ‖f‖ ^ (2 ^ (i + 1) - 1) * ‖(T ^ (2 ^ (i + 1) * n)) f‖ := by
          have e1 : 2 * (2 ^ i * n) = 2 ^ (i + 1) * n := by ring
          have e2 : 2 ^ (i + 1) - 1 = 2 * (2 ^ i - 1) + 1 := by
            rw [pow_succ]; omega
          rw [e1, e2, pow_succ]; ring

theorem norm_pow_apply_le (T : E →L[ℝ] E) (u : E) : ∀ n : ℕ, ‖(T ^ n) u‖ ≤ ‖T‖ ^ n * ‖u‖
  | 0 => by simp
  | n + 1 => by
    rw [pow_succ', ContinuousLinearMap.mul_apply, pow_succ']
    calc ‖T ((T ^ n) u)‖ ≤ ‖T‖ * ‖(T ^ n) u‖ := T.le_opNorm _
      _ ≤ ‖T‖ * (‖T‖ ^ n * ‖u‖) := mul_le_mul_of_nonneg_left (norm_pow_apply_le T u n) (norm_nonneg _)
      _ = ‖T‖ * ‖T‖ ^ n * ‖u‖ := by ring

theorem orth_pow {T : E →L[ℝ] E} (hT : ∀ u w, inner ℝ (T u) w = inner ℝ u (T w)) {v : E} {c : ℝ}
    (hv : T v = c • v) (p : ℕ) {f : E} (hf : inner ℝ f v = 0) : inner ℝ ((T ^ p) f) v = 0 := by
  have hvp : (T ^ p) v = c ^ p • v := by
    induction p with
    | zero => simp
    | succ p ih => rw [pow_succ', ContinuousLinearMap.mul_apply, ih, map_smul, hv, smul_smul,
        pow_succ]
  rw [pow_symm hT, hvp, inner_smul_right, hf, mul_zero]

theorem root_extract {T : E →L[ℝ] E} (hT : ∀ u w, inner ℝ (T u) w = inner ℝ u (T w)) {v : E}
    {c : ℝ} (hv : T v = c • v) {h : ℕ} {S : ℝ} (hS0 : 0 ≤ S)
    (hS : ∀ g : E, inner ℝ g v = 0 → ‖(T ^ h) g‖ ^ 2 ≤ S * ‖g‖ ^ 2) {k n : ℕ}
    (hkn : 2 * h = 2 ^ k * n) {f : E} (hf : inner ℝ f v = 0) :
    ‖(T ^ n) f‖ ^ (2 ^ k) ≤ S * ‖f‖ ^ (2 ^ k) := by
  have hchain := norm_pow_chain hT n f k
  have h2 : ‖(T ^ (2 * h)) f‖ ≤ S * ‖f‖ := by
    have hf' := orth_pow hT hv h hf
    have a1 := hS _ hf'
    have a2 := hS f hf
    rw [two_mul, pow_add, ContinuousLinearMap.mul_apply] at *
    have : ‖(T ^ h) ((T ^ h) f)‖ ^ 2 ≤ (S * ‖f‖) ^ 2 := by
      calc _ ≤ S * ‖(T ^ h) f‖ ^ 2 := a1
        _ ≤ S * (S * ‖f‖ ^ 2) := mul_le_mul_of_nonneg_left a2 hS0
        _ = (S * ‖f‖) ^ 2 := by ring
    exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) two_ne_zero).mp this
  rw [hkn] at h2
  have hpos : 1 ≤ 2 ^ k := Nat.one_le_two_pow
  calc ‖(T ^ n) f‖ ^ (2 ^ k) ≤ ‖f‖ ^ (2 ^ k - 1) * ‖(T ^ (2 ^ k * n)) f‖ := hchain
    _ ≤ ‖f‖ ^ (2 ^ k - 1) * (S * ‖f‖) := mul_le_mul_of_nonneg_left h2 (by positivity)
    _ = S * ‖f‖ ^ (2 ^ k - 1 + 1) := by rw [pow_succ]; ring
    _ = S * ‖f‖ ^ (2 ^ k) := by rw [Nat.sub_add_cancel hpos]

end Abstract

/-! ## The kernel operator -/

section Kernel

variable {k : X → X → ℝ} {C : ℝ} (hkm : Measurable (Function.uncurry k)) (hC0 : 0 ≤ C)
  (hkb : ∀ x y, |k x y| ≤ C)

include hkm hC0 hkb in
/-- `K^(i+1) f` is `k^{∗(i+1)}` applied to `f`. -/
theorem opPow_coe (f : Lp ℝ 2 μ) : ∀ i : ℕ,
    (((kernelCLM k C hkm hC0 hkb μ μ) ^ (i + 1)) f : X → ℝ) =ᵐ[μ] kernelFun (iter μ k i) μ f
  | 0 => by simpa [iter] using coeFn_kernelCLM k C hkm hC0 hkb μ μ f
  | i + 1 => by
    have IH := opPow_coe f i
    have hk : Bdd k := ⟨hkm, C, hkb⟩
    have hki := hk.iter (μ := μ) i
    obtain ⟨Ci, hCi⟩ := hki.bdd
    rw [pow_succ', ContinuousLinearMap.mul_apply]
    filter_upwards [coeFn_kernelCLM k C hkm hC0 hkb μ μ (((kernelCLM k C hkm hC0 hkb μ μ) ^ (i + 1)) f)]
      with x hx
    rw [hx, kernelFun_congr IH x]
    -- Fubini
    have hf1 : Integrable (f : X → ℝ) μ := (Lp.memLp f).integrable one_le_two
    have hfm : Measurable (f : X → ℝ) := (Lp.stronglyMeasurable f).measurable
    have hF : Integrable (Function.uncurry (fun y z => k x y * (iter μ k i y z * (f : X → ℝ) z)))
        (μ.prod μ) := by
      refine Integrable.mono' ((hf1.norm.comp_snd μ).const_mul (C * Ci)) ?_ ?_
      · exact (((hk.row x).comp measurable_fst).mul
          (hki.meas.mul (hfm.comp measurable_snd))).aestronglyMeasurable
      · refine Filter.Eventually.of_forall fun p => ?_
        simp only [Function.uncurry, Real.norm_eq_abs, abs_mul]
        have h0 : 0 ≤ C := hC0
        have h1 : 0 ≤ Ci := (abs_nonneg _).trans (hCi p.1 p.2)
        calc |k x p.1| * (|iter μ k i p.1 p.2| * |(f : X → ℝ) p.2|)
            ≤ C * (Ci * |(f : X → ℝ) p.2|) :=
              mul_le_mul (hkb x p.1) (mul_le_mul_of_nonneg_right (hCi p.1 p.2) (abs_nonneg _))
                (by positivity) h0
          _ = C * Ci * |(f : X → ℝ) p.2| := by ring
    unfold kernelFun
    calc ∫ y, k x y * (∫ z, iter μ k i y z * (f : X → ℝ) z ∂μ) ∂μ
        = ∫ y, ∫ z, k x y * (iter μ k i y z * (f : X → ℝ) z) ∂μ ∂μ := by
          congr 1; funext y; rw [integral_const_mul]
      _ = ∫ z, ∫ y, k x y * (iter μ k i y z * (f : X → ℝ) z) ∂μ ∂μ :=
          integral_integral_swap hF
      _ = ∫ z, iter μ k (i + 1) x z * (f : X → ℝ) z ∂μ := by
          congr 1; funext z
          change _ = (∫ y, k x y * iter μ k i y z ∂μ) * (f : X → ℝ) z
          rw [← integral_mul_const]; congr 1; funext y; ring

/-- `∫ (∫ h(x,y) f(y))² ≤ hs h · ‖f‖²`. -/
theorem integral_kernelFun_sq_le {h : X → X → ℝ} (hh : Bdd h) (f : Lp ℝ 2 μ) :
    ∫ x, kernelFun h μ (f : X → ℝ) x ^ 2 ∂μ ≤ hs μ h * ‖f‖ ^ 2 := by
  obtain ⟨Ch, hCh⟩ := hh.bdd
  have hCh0 : ∀ x y, |h x y| ^ 2 ≤ Ch ^ 2 := fun x y => pow_le_pow_left₀ (abs_nonneg _) (hCh x y) 2
  have hf2 : Integrable (fun y => (f : X → ℝ) y ^ 2) μ := (Lp.memLp f).integrable_sq
  have hf1 : Integrable (f : X → ℝ) μ := (Lp.memLp f).integrable one_le_two
  have hnf : ‖f‖ ^ 2 = ∫ y, (f : X → ℝ) y ^ 2 ∂μ := SlabTransferAdjoint.norm_sq_eq_integral f
  have hpt : ∀ x, kernelFun h μ (f : X → ℝ) x ^ 2 ≤ (∫ y, h x y ^ 2 ∂μ) * ‖f‖ ^ 2 := by
    intro x
    rw [hnf]
    exact sq_integral_mul_le
      (integrable_of_bdd ((hh.row x).pow_const 2) (fun y => by rw [abs_pow]; exact hCh0 x y))
      hf2 (integrable_row_mul hh.meas hCh hf1 x)
  rw [hs, ← integral_mul_const]
  refine integral_mono_of_nonneg (Filter.Eventually.of_forall fun x => sq_nonneg _) ?_
    (Filter.Eventually.of_forall hpt)
  exact (integrable_rowsq hh).mul_const _

end Kernel

section Eigen

variable {k : X → X → ℝ} {C : ℝ} (hkm : Measurable (Function.uncurry k)) (hC0 : 0 ≤ C)
  (hkb : ∀ x y, |k x y| ≤ C) (hsym : ∀ x y, k x y = k y x)
  {φ : X → ℝ} (hφm : Measurable φ) {B : ℝ} (hφb : ∀ x, |φ x| ≤ B)
  (hφ1 : ∫ x, φ x ^ 2 ∂μ = 1) {c : ℝ} (heig : ∀ z, ∫ y, k z y * φ y ∂μ = c * φ z)

include hφm hφb in
theorem memLp_φ : MemLp φ 2 μ :=
  MemLp.of_bound hφm.aestronglyMeasurable B
    (Filter.Eventually.of_forall fun x => by simpa [Real.norm_eq_abs] using hφb x)

/-- The vacuum: `φ` as an `L²` vector. -/
noncomputable def vac (hφm : Measurable φ) (hφb : ∀ x, |φ x| ≤ B) : Lp ℝ 2 μ :=
  (memLp_φ (μ := μ) hφm hφb).toLp φ

include hφ1 in
theorem norm_vac : ‖vac (μ := μ) hφm hφb‖ = 1 := by
  have h := SlabTransferAdjoint.norm_sq_eq_integral (vac (μ := μ) hφm hφb)
  have : ∫ x, ((vac (μ := μ) hφm hφb : Lp ℝ 2 μ) : X → ℝ) x ^ 2 ∂μ = 1 := by
    rw [← hφ1]
    refine integral_congr_ae ?_
    filter_upwards [(memLp_φ (μ := μ) hφm hφb).coeFn_toLp] with x hx
    unfold vac; rw [hx]
  rw [this] at h
  nlinarith [norm_nonneg (vac (μ := μ) hφm hφb), sq_nonneg (‖vac (μ := μ) hφm hφb‖ - 1)]

theorem inner_vac (f : Lp ℝ 2 μ) :
    inner ℝ f (vac (μ := μ) hφm hφb) = ∫ y, φ y * (f : X → ℝ) y ∂μ := by
  rw [L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [(memLp_φ (μ := μ) hφm hφb).coeFn_toLp] with y hy
  unfold vac; rw [hy]; simp [mul_comm]

include heig in
theorem K_vac : kernelCLM k C hkm hC0 hkb μ μ (vac (μ := μ) hφm hφb) = c • vac (μ := μ) hφm hφb := by
  apply Lp.ext
  filter_upwards [coeFn_kernelCLM k C hkm hC0 hkb μ μ (vac (μ := μ) hφm hφb),
    Lp.coeFn_smul c (vac (μ := μ) hφm hφb), (memLp_φ (μ := μ) hφm hφb).coeFn_toLp] with z h1 h2 h3
  rw [h1, h2, Pi.smul_apply, smul_eq_mul]
  change kernelFun k μ (((memLp_φ (μ := μ) hφm hφb).toLp φ : Lp ℝ 2 μ) : X → ℝ) z
    = c * (((memLp_φ (μ := μ) hφm hφb).toLp φ : Lp ℝ 2 μ) : X → ℝ) z
  rw [h3, kernelFun_congr (memLp_φ (μ := μ) hφm hφb).coeFn_toLp z]
  exact heig z

include hkm hC0 hkb hsym hφ1 heig in
/-- `‖K^j f‖² ≤ hs(r^{∗j}) ‖f‖²` for `f ⊥ vac`, `j ≥ 1`. -/
theorem norm_opPow_sq_le (j : ℕ) (hj : 1 ≤ j) (f : Lp ℝ 2 μ)
    (hf : inner ℝ f (vac (μ := μ) hφm hφb) = 0) :
    ‖((kernelCLM k C hkm hC0 hkb μ μ) ^ j) f‖ ^ 2
      ≤ hs μ (iter μ (rem k c φ) (j - 1)) * ‖f‖ ^ 2 := by
  have hk : Bdd k := ⟨hkm, C, hkb⟩
  have hr := Bdd.rem hk hφm hφb (c := c)
  have hj' : j - 1 + 1 = j := Nat.sub_add_cancel hj
  have hcoe := opPow_coe hkm hC0 hkb f (j - 1)
  rw [hj'] at hcoe
  have hf0 : ∫ y, φ y * (f : X → ℝ) y ∂μ = 0 := by rw [← inner_vac hφm hφb f]; exact hf
  have hf1 : Integrable (f : X → ℝ) μ := (Lp.memLp f).integrable one_le_two
  have hrj := hr.iter (μ := μ) (j - 1)
  obtain ⟨Cr, hCr⟩ := hrj.bdd
  have hpt : ∀ x, kernelFun (iter μ k (j - 1)) μ (f : X → ℝ) x
      = kernelFun (iter μ (rem k c φ) (j - 1)) μ (f : X → ℝ) x := by
    intro x
    unfold kernelFun
    have e : (fun y => iter μ k (j - 1) x y * (f : X → ℝ) y)
        = fun y => (c ^ (j - 1 + 1) * φ x) * (φ y * (f : X → ℝ) y)
          + iter μ (rem k c φ) (j - 1) x y * (f : X → ℝ) y := by
      funext y; rw [iter_decomp hk hsym hφm hφb hφ1 heig (j - 1) x y]; ring
    have i1 : Integrable (fun y => φ y * (f : X → ℝ) y) μ := by
      have := hf1.bdd_mul (c := B) hφm.aestronglyMeasurable
        (Filter.Eventually.of_forall fun y => by simpa [Real.norm_eq_abs] using hφb y)
      simpa using this
    have i2 : Integrable (fun y => iter μ (rem k c φ) (j - 1) x y * (f : X → ℝ) y) μ :=
      integrable_row_mul hrj.meas hCr hf1 x
    have j1 : Integrable (fun y => (c ^ (j - 1 + 1) * φ x) * (φ y * (f : X → ℝ) y)) μ :=
      i1.const_mul _
    rw [e, integral_add j1 i2, integral_const_mul, hf0, mul_zero, zero_add]
  rw [SlabTransferAdjoint.norm_sq_eq_integral]
  calc ∫ x, ((((kernelCLM k C hkm hC0 hkb μ μ) ^ j) f : Lp ℝ 2 μ) : X → ℝ) x ^ 2 ∂μ
      = ∫ x, kernelFun (iter μ (rem k c φ) (j - 1)) μ (f : X → ℝ) x ^ 2 ∂μ := by
        refine integral_congr_ae ?_
        filter_upwards [hcoe] with x hx
        rw [hx, hpt]
    _ ≤ _ := integral_kernelFun_sq_le hrj f

end Eigen

end MassGap.KernelGap


/-!
# The gap in operator form

The bound of the one-box theorem at even times (`graine_une_boite_trou_SU2Haar_pair_inconditionnel`) is combined with
`MassGap.KernelGap.norm_opPow_sq_le` and `MassGap.KernelPower.hs_iter_decomp` (I. J. Sessford, excerpts above, Apache-2.0). `KernelGap` already derives
an operator bound from an excess of this type; this part applies it to the excess bounded here (threshold 1/46, base 43/46).
-/

#eval Lean.versionString

namespace ChaineHaar

open MeasureTheory SeuilOptimal

/-- La mesure d'une tranche est une probabilité (produit de mesures de Haar normalisées). -/
instance instIsProbabilityMeasureMesTranche (a b c : ℕ) :
    IsProbabilityMeasure (Haar.mesTranche a b c) := by
  unfold Haar.mesTranche
  infer_instance

section Raccord

variable {X : Type*} [MeasurableSpace X]

/-- R1. Les itérés de la chaîne et ceux de `KernelPower` coïncident. -/
theorem iter_eq_kernelPower (μ : Measure X) (k : X → X → ℝ) (i : ℕ) :
    Noyau.iter μ k i = MassGap.KernelPower.iter μ k i := by
  induction i with
  | zero => rfl
  | succ i ih => exact congrArg (Noyau.conv μ k) ih

/-- R2. Les normes de Hilbert–Schmidt de la chaîne et de `KernelPower` coïncident. -/
theorem hs_eq_kernelPower (μ : Measure X) (h : X → X → ℝ) :
    Noyau.hs μ h = MassGap.KernelPower.hs μ h := by
  rfl

/-- R3. Un noyau `Noyau.Borne` est `KernelPower.Bdd`. -/
theorem bdd_of_borne {k : X → X → ℝ} (hk : Noyau.Borne k) : MassGap.KernelPower.Bdd k := by
  exact ⟨hk.mes, hk.borne⟩

/-- R4. L'excès de trace relatif à l'échelle `D` borne le poids du reste `k − c φ⊗φ`. -/
theorem hs_rem_le_of_exces (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Noyau.Borne k) (hsym : ∀ x y, k x y = k y x) {φ : X → ℝ} {c : ℝ}
    (hφ : Noyau.EstPropre μ k φ c) {D : ℕ} (hD : 1 ≤ D) {ε : ℝ}
    (hexc : Noyau.cyc μ k (2 * D) / |c| ^ (2 * D) - 1 ≤ ε) :
    MassGap.KernelPower.hs μ
        (MassGap.KernelPower.iter μ (MassGap.KernelPower.rem k c φ) (D - 1))
      ≤ ε * |c| ^ (2 * D) := by
  obtain ⟨hφm, ⟨B, hφb⟩, hφ1, hc0, heig, -⟩ := hφ
  have hcyc : Noyau.cyc μ k (2 * D) = Noyau.hs μ (Noyau.iter μ k (D - 1)) :=
    Noyau.cyc_pair μ hk hsym D hD
  rw [iter_eq_kernelPower, hs_eq_kernelPower] at hcyc
  have hdec := MassGap.KernelPower.hs_iter_decomp (bdd_of_borne hk) hsym hφm hφb hφ1 heig (D - 1)
  rw [Nat.sub_add_cancel hD] at hdec
  have hcabs : c ^ (2 * D) = |c| ^ (2 * D) := by
    rw [pow_mul, pow_mul, sq_abs]
  have hpos : 0 < |c| ^ (2 * D) := pow_pos (abs_pos.mpr hc0) _
  rw [hcyc, hdec, hcabs, add_div, div_self hpos.ne'] at hexc
  have h2 : MassGap.KernelPower.hs μ
      (MassGap.KernelPower.iter μ (MassGap.KernelPower.rem k c φ) (D - 1)) / |c| ^ (2 * D)
        ≤ ε := by
    linarith
  exact (div_le_iff₀ hpos).mp h2

/- ATTRIBUTION: the step from the excess to the operator bound follows `gap_of_excited` of `MassGap/KernelGap.lean` (Sessford, Apache-2.0), modified. -/
/-- R5. Borne de `K^D` sur l'orthogonal de `φ`, à partir de l'excès de trace à l'échelle `D`. -/
theorem borne_operateur_orthogonal (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Noyau.Borne k) (hsym : ∀ x y, k x y = k y x) {C : ℝ}
    (hkm : Measurable (Function.uncurry k)) (hC0 : 0 ≤ C) (hkb : ∀ x y, |k x y| ≤ C)
    {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) {D : ℕ} (hD : 1 ≤ D) {ε : ℝ}
    (hexc : Noyau.cyc μ k (2 * D) / |c| ^ (2 * D) - 1 ≤ ε) (f : Lp ℝ 2 μ)
    (hf : ∫ y, φ y * (f : X → ℝ) y ∂μ = 0) :
    ‖((MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ) ^ D) f‖ ^ 2
      ≤ ε * |c| ^ (2 * D) * ‖f‖ ^ 2 := by
  have hrem := hs_rem_le_of_exces μ hk hsym hφ hD hexc
  obtain ⟨hφm, ⟨B, hφb⟩, hφ1, -, heig, -⟩ := hφ
  have hf' := (MassGap.KernelGap.inner_vac hφm hφb f).trans hf
  exact (MassGap.KernelGap.norm_opPow_sq_le hkm hC0 hkb hsym hφm hφb hφ1 heig D hD f hf').trans
    (mul_le_mul_of_nonneg_right hrem (sq_nonneg _))

end Raccord

/-- R6. Une borne sur `‖K^D f‖` pour un vecteur propre `f ≠ 0` borne sa valeur propre. -/
theorem valeur_propre_le_of_borne {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (K : E →L[ℝ] E) {D : ℕ} {M : ℝ} {f : E} (hf0 : f ≠ 0) {lam : ℝ} (hfl : K f = lam • f)
    (hb : ‖(K ^ D) f‖ ^ 2 ≤ M * ‖f‖ ^ 2) :
    |lam| ^ (2 * D) ≤ M := by
  have hpow : ∀ m : ℕ, (K ^ m) f = lam ^ m • f := by
    intro m
    induction m with
    | zero => simp
    | succ m ih =>
      rw [pow_succ' K m, ContinuousLinearMap.mul_apply, ih, map_smul, hfl, smul_smul, ← pow_succ]
  have hnorm : ‖(K ^ D) f‖ = |lam| ^ D * ‖f‖ := by
    rw [hpow D, norm_smul, Real.norm_eq_abs, abs_pow]
  have hf2 : 0 < ‖f‖ ^ 2 := pow_pos (norm_pos_iff.mpr hf0) 2
  rw [hnorm, mul_pow, ← pow_mul, mul_comm D 2] at hb
  exact le_of_mul_le_mul_right hb hf2

/-- R7. Racine `2D`-ième, avec `D = 2^j · 16 n` : le facteur par pas est `q^(1/(32 n))`. -/
theorem racine_par_pas {a b q : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hq : 0 ≤ q) {j n : ℕ}
    (hn : 1 ≤ n)
    (h : a ^ (2 * (2 ^ j * (16 * n))) ≤ q ^ (2 ^ j) * b ^ (2 * (2 ^ j * (16 * n)))) :
    a ≤ q ^ ((1 : ℝ) / (32 * (n : ℝ))) * b := by
  have hn0 : (n : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hD0 : 2 * (2 ^ j * (16 * n)) ≠ 0 :=
    mul_ne_zero two_ne_zero (mul_ne_zero (pow_ne_zero j two_ne_zero) (by omega))
  have key : (q ^ ((1 : ℝ) / (32 * (n : ℝ)))) ^ (2 * (2 ^ j * (16 * n))) = q ^ (2 ^ j) := by
    rw [← Real.rpow_natCast (q ^ ((1 : ℝ) / (32 * (n : ℝ)))) (2 * (2 ^ j * (16 * n))),
      ← Real.rpow_mul hq, ← Real.rpow_natCast q (2 ^ j)]
    congr 1
    rw [one_div_mul_eq_div, div_eq_iff (mul_ne_zero (by norm_num) hn0)]
    push_cast
    ring
  have h2 : a ^ (2 * (2 ^ j * (16 * n)))
      ≤ (q ^ ((1 : ℝ) / (32 * (n : ℝ))) * b) ^ (2 * (2 ^ j * (16 * n))) := by
    rw [mul_pow, key]
    exact h
  exact (pow_le_pow_iff_left₀ ha (mul_nonneg (Real.rpow_nonneg hq _) hb) hD0).mp h2

/-- R8. `existe_estPropre`, avec la borne `C` et l'égalité `|c| = ‖K‖` exportées. -/
theorem existe_estPropre_norme {Y : Type*} [TopologicalSpace Y] [CompactSpace Y]
    [SecondCountableTopology Y] [MeasurableSpace Y] [BorelSpace Y] (μ : Measure Y)
    [IsProbabilityMeasure μ] {k : Y → Y → ℝ} (hc : Continuous (Function.uncurry k))
    (hsym : ∀ x y, k x y = k y x) (hpos : ∀ x y, 0 < k x y) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |k x y| ≤ C) (φ : Y → ℝ) (c : ℝ),
      Noyau.EstPropre μ k φ c ∧
      |c| = ‖MassGap.SlabKernelOperator.kernelCLM k C (MassGap.KernelEigen.kmeas hc) hC0 hkb μ μ‖ := by
  letI : Nonempty Y := nonempty_of_isProbabilityMeasure μ
  obtain ⟨pmin, _, hmin⟩ := (isCompact_univ (X := Y × Y)).exists_isMinOn
    Set.univ_nonempty hc.continuousOn
  obtain ⟨pmax, _, hmax⟩ := (isCompact_univ (X := Y × Y)).exists_isMaxOn
    Set.univ_nonempty hc.continuousOn
  let ε := k pmin.1 pmin.2
  let C := k pmax.1 pmax.2
  have hε : 0 < ε := hpos _ _
  have hC : 0 ≤ C := (hpos pmax.1 pmax.2).le
  have hLower (x y : Y) : ε ≤ k x y := isMinOn_iff.mp hmin (x, y) (Set.mem_univ _)
  have hBound (x y : Y) : |k x y| ≤ C := by
    rw [abs_of_pos (hpos x y)]
    exact isMaxOn_iff.mp hmax (x, y) (Set.mem_univ _)
  have hMeas := MassGap.KernelEigen.kmeas hc
  let T := MassGap.SlabKernelOperator.kernelCLM k C hMeas hC hBound μ μ
  have hT : 0 < ‖T‖ := norm_pos_iff.mpr
    (MassGap.SlabKernelOperator.kernelCLM_ne_zero k C hMeas hC hBound μ μ hε hLower)
  obtain ⟨φ, hφmeas, hφbound, hφnorm, c, hcabs, hφeigen⟩ :=
    MassGap.KernelEigen.exists_eigen (μ := μ) hc hC hBound hsym hT
  have hcT : |c| = ‖T‖ := hcabs
  have hc0 : c ≠ 0 := abs_pos.mp (hcT.symm ▸ hT)
  refine ⟨C, hC, hBound, φ, c, ⟨hφmeas, hφbound, hφnorm, hc0, hφeigen, ?_⟩, hcT⟩
  intro g hg ⟨B, hB⟩
  have hgLp : MemLp g 2 μ := MemLp.of_bound hg.aestronglyMeasurable B
    (Filter.Eventually.of_forall fun x => by simpa only [Real.norm_eq_abs] using hB x)
  let G := hgLp.toLp g
  have hG : (G : Y → ℝ) =ᵐ[μ] g := hgLp.coeFn_toLp
  have hGnorm : ‖G‖ ^ 2 = ∫ x, g x ^ 2 ∂μ := by
    rw [MassGap.SlabTransferAdjoint.norm_sq_eq_integral]
    apply integral_congr_ae
    filter_upwards [hG] with x hx
    rw [hx]
  have hTG : (T G : Y → ℝ) =ᵐ[μ] fun x => ∫ y, k x y * g y ∂μ := by
    filter_upwards [MassGap.SlabKernelOperator.coeFn_kernelCLM k C hMeas hC hBound μ μ G]
      with x hx
    change (T G : Y → ℝ) x = MassGap.SlabKernelOperator.kernelFun k μ (G : Y → ℝ) x at hx
    rw [hx]
    unfold MassGap.SlabKernelOperator.kernelFun
    apply integral_congr_ae
    filter_upwards [hG] with y hy
    rw [hy]
  have hTGnorm : ‖T G‖ ^ 2 = ∫ x, (∫ y, k x y * g y ∂μ) ^ 2 ∂μ := by
    rw [MassGap.SlabTransferAdjoint.norm_sq_eq_integral]
    apply integral_congr_ae
    filter_upwards [hTG] with x hx
    rw [hx]
  calc
    (∫ x, (∫ y, k x y * g y ∂μ) ^ 2 ∂μ) = ‖T G‖ ^ 2 := hTGnorm.symm
    _ ≤ (‖T‖ * ‖G‖) ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (T.le_opNorm G) 2
    _ = c ^ 2 * ∫ x, g x ^ 2 ∂μ := by rw [mul_pow, ← hcT, sq_abs, hGnorm]

/-- L'opérateur de transfert sur `L²` de la tranche de côtés `2N`, pour une borne `C` du noyau. -/
noncomputable def transfertL2 (β : ℝ) (N : ℕ) (C : ℝ) (hC0 : 0 ≤ C)
    (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C) :
    Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N)) →L[ℝ]
      Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N)) :=
  MassGap.SlabKernelOperator.kernelCLM (Haar.noyauT β (2 * N) (2 * N) (2 * N)) C
    (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β (2 * N) (2 * N) (2 * N))) hC0 hkb
    (Haar.mesTranche (2 * N) (2 * N) (2 * N)) (Haar.mesTranche (2 * N) (2 * N) (2 * N))

/-- Auxiliaire. Les faits pairs de `Noyau.cyc μ k` au niveau `|c|` pour une fonction propre `φ`
(le raisonnement de `hypPairs_FHaar`, pour une mesure de probabilité et un noyau borné symétrique quelconques). -/
theorem faitsPairs_cyc_of_estPropre {Y : Type*} [MeasurableSpace Y] (μ : Measure Y)
    [IsProbabilityMeasure μ] {k : Y → Y → ℝ} (hk : Noyau.Borne k)
    (hsym : ∀ x y, k x y = k y x) {φ : Y → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) :
    Pair.FaitsPairs (Noyau.cyc μ k) |c| := by
  have hf := Noyau.faitsPairs_of_estPropre μ hk hsym hφ
  refine ⟨hf.1, fun i hi => ?_⟩
  rw [Noyau.cyc_pair μ hk hsym i (by omega),
    Noyau.cyc_pair μ hk hsym (i + 1) (by omega),
    Noyau.cyc_pair μ hk hsym (2 * i) (by omega)]
  exact hf.2 i hi

/-- R9. Le trou sous forme d'opérateur pour SU(2) (mesure de Haar), sous l'hypothèse `Q ≤ 1/46`
de la boîte `(4n)³ × 2n` : pour la fonction propre `φ` de valeur propre `c`, `|c| = ‖K‖`, et
`D = 2^j · 16 n ≤ N < 2D`, on a `‖K^D f‖² ≤ (43/46)^(2^j) · ‖K‖^(2D) · ‖f‖²` pour toute `f`
orthogonale à `φ`. -/
theorem trou_operateur_SU2Haar (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ)
      (j : ℕ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      ∀ f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N)),
        ∫ y, φ y * (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche (2 * N) (2 * N) (2 * N)) = 0 →
        ‖((transfertL2 β N C hC0 hkb) ^ (2 ^ j * (16 * n))) f‖ ^ 2
          ≤ (43 / 46 : ℝ) ^ (2 ^ j) * ‖transfertL2 β N C hC0 hkb‖ ^ (2 * (2 ^ j * (16 * n)))
            * ‖f‖ ^ 2 := by
  have hk := Haar.noyauT_borne β (2 * N) (2 * N) (2 * N)
  have hsym := Haar.noyauT_symm β (2 * N) (2 * N) (2 * N)
  obtain ⟨C, hC0, hkb, φ, c, hφ, hnorm⟩ :=
    existe_estPropre_norme (Haar.mesTranche (2 * N) (2 * N) (2 * N))
      (Haar.noyauT_continu β (2 * N) (2 * N) (2 * N)) hsym
      (Haar.noyauT_pos β (2 * N) (2 * N) (2 * N))
  have hfa := faitsPairs_cyc_of_estPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N)) hk hsym hφ
  have hA : ∀ i : ℕ, 3 ≤ i → Haar.FHaar β (2 * N) (2 * N) (2 * N) (2 * i)
      = Real.log (Noyau.cyc (Haar.mesTranche (2 * N) (2 * N) (2 * N))
          (Haar.noyauT β (2 * N) (2 * N) (2 * N)) (2 * i)) :=
    fun i _ => congrArg Real.log (Haar.ZHaar_cyc β (2 * N) (2 * N) (2 * N) (2 * i))
  obtain ⟨j, hj1, hj2, hexc⟩ :=
    graine_une_boite_trou_SU2Haar_pair_inconditionnel β hβ n hn H_une_boite N hN _ _ hfa hA
  have hnorm' : |c| = ‖transfertL2 β N C hC0 hkb‖ := hnorm
  refine ⟨C, hC0, hkb, φ, c, j, hφ, hnorm', hj1, hj2, fun f hf0 => ?_⟩
  have hD : 1 ≤ 2 ^ j * (16 * n) :=
    Nat.one_le_iff_ne_zero.mpr (mul_ne_zero (pow_ne_zero j two_ne_zero) (by omega))
  have h := borne_operateur_orthogonal (Haar.mesTranche (2 * N) (2 * N) (2 * N)) hk hsym
    (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β (2 * N) (2 * N) (2 * N))) hC0 hkb hφ hD
    hexc f hf0
  rw [← hnorm']
  exact h

/-- R10. Écart entre la valeur propre dominante `c` (`|c| = ‖K‖`) et toute valeur propre dont un
vecteur propre est orthogonal à `φ` : `|λ| ≤ (43/46)^(1/(32 n)) · ‖K‖`, pour tout `N ≥ 16 n`. -/
theorem ecart_valeurs_propres_SU2Haar (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      ∀ (f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N))) (lam : ℝ), f ≠ 0 →
        transfertL2 β N C hC0 hkb f = lam • f →
        ∫ y, φ y * (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche (2 * N) (2 * N) (2 * N)) = 0 →
        |lam| ≤ (43 / 46 : ℝ) ^ ((1 : ℝ) / (32 * (n : ℝ))) * ‖transfertL2 β N C hC0 hkb‖ := by
  obtain ⟨C, hC0, hkb, φ, c, j, hφ, hnorm, -, -, hb⟩ :=
    trou_operateur_SU2Haar β hβ n hn H_une_boite N hN
  refine ⟨C, hC0, hkb, φ, c, hφ, hnorm, fun f lam hf0 hfl hf => ?_⟩
  exact racine_par_pas (abs_nonneg lam) (norm_nonneg _) (by norm_num) (by omega)
    (valeur_propre_le_of_borne (transfertL2 β N C hC0 hkb) hf0 hfl (hb f hf))

end ChaineHaar


/-!
# The test on one box at very strong coupling, for Haar measure

For `β ≥ 0`, the defect `Q (FHaar β) a b c d` is at most `24·abcd·β` (the argument of `Q_fort_couplage`, with the integral for the normalised Haar
measure instead of a sum). The test for the box `(4n)³ × 2n` therefore holds as soon as `3072·n⁴·β ≤ 1/46`.
-/

namespace ChaineHaar

open MeasureTheory SeuilOptimal

/-- W1. Encadrement de `ZHaar` pour `β ≥ 0` : `e^(−β)^(6V) ≤ ZHaar β a b c d ≤ e^β^(6V)`, `V = a b c d` (6V plaquettes). -/
theorem ZHaar_encadrement (β : ℝ) (hβ : 0 ≤ β) (a b c d : ℕ) :
    Real.exp (-β) ^ (6 * (a * b * c * d)) ≤ Haar.ZHaar β a b c d ∧
      Haar.ZHaar β a b c d ≤ Real.exp β ^ (6 * (a * b * c * d)) := by
  classical
  let μ : Measure (BoiteWilson.Config4 (unitary (Quaternion ℝ)) a b c d) :=
    Measure.pi fun _ : BoiteWilson.Lien4 a b c d => Haar.haarSU2
  let f : BoiteWilson.Config4 (unitary (Quaternion ℝ)) a b c d → ℝ :=
    BoiteWilson.poidsGen (BoiteWilson.pas4 a b c d) (WilsonQuat.wilsonW β)
  have hP : Fintype.card (BoiteWilson.Plan 4) = 6 := by decide
  have hF : Fintype.card (BoiteWilson.Face4 a b c d) = 6 * (a * b * c * d) := by
    simp only [BoiteWilson.Face4, BoiteWilson.Site4, Fintype.card_prod, Fintype.card_fin, hP]
    ring
  haveI : IsProbabilityMeasure μ := by
    dsimp only [μ]
    infer_instance
  have hWlo (u : unitary (Quaternion ℝ)) : Real.exp (-β) ≤ WilsonQuat.wilsonW β u :=
    (BoiteWilson.wilsonW_bornes β hβ u).1
  have hWhi (u : unitary (Quaternion ℝ)) : WilsonQuat.wilsonW β u ≤ Real.exp β :=
    (BoiteWilson.wilsonW_bornes β hβ u).2
  have hlo (U : BoiteWilson.Config4 (unitary (Quaternion ℝ)) a b c d) :
      Real.exp (-β) ^ Fintype.card (BoiteWilson.Face4 a b c d) ≤ f U := by
    calc Real.exp (-β) ^ Fintype.card (BoiteWilson.Face4 a b c d)
        = ∏ _p : BoiteWilson.Face4 a b c d, Real.exp (-β) := by
          simp [Finset.prod_const]
      _ ≤ f U := by
        dsimp only [f, BoiteWilson.poidsGen]
        -- prod_le_prod₀ (Mathlib de Lean 4.34) ou prod_le_prod (Lean 4.32), comme dans Z4_encadrement
        first
        | exact Finset.prod_le_prod₀ (fun _ _ => (Real.exp_pos _).le) (fun p _ => hWlo _)
        | exact Finset.prod_le_prod (fun _ _ => (Real.exp_pos _).le) (fun p _ => hWlo _)
  have hhi (U : BoiteWilson.Config4 (unitary (Quaternion ℝ)) a b c d) :
      f U ≤ Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d) := by
    calc f U
        ≤ ∏ _p : BoiteWilson.Face4 a b c d, Real.exp β := by
          dsimp only [f, BoiteWilson.poidsGen]
          -- prod_le_prod₀ (Mathlib de Lean 4.34) ou prod_le_prod (Lean 4.32), comme dans Z4_encadrement
          first
          | exact Finset.prod_le_prod₀
              (fun _ _ => le_trans (Real.exp_pos _).le (hWlo _)) (fun p _ => hWhi _)
          | exact Finset.prod_le_prod
              (fun _ _ => le_trans (Real.exp_pos _).le (hWlo _)) (fun p _ => hWhi _)
      _ = Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d) := by
          simp [Finset.prod_const]
  have hpos : 0 < Real.exp (-β) ^ Fintype.card (BoiteWilson.Face4 a b c d) :=
    pow_pos (Real.exp_pos _) _
  have hcont : Continuous f := by
    exact Haar.continuous_poidsGen (BoiteWilson.pas4 a b c d) β
  have hm : AEStronglyMeasurable f μ := by
    exact hcont.aestronglyMeasurable
  have hb : ∀ᵐ U ∂μ, ‖f U‖ ≤ Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d) :=
    Filter.Eventually.of_forall fun U => by
      rw [Real.norm_eq_abs, abs_of_nonneg (hpos.le.trans (hlo U))]
      exact hhi U
  have hf : Integrable f μ := by
    exact (integrable_const (μ := μ)
      (Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d))).mono' hm hb
  have c1 : ∫ _U, Real.exp (-β) ^ Fintype.card (BoiteWilson.Face4 a b c d) ∂μ
      = Real.exp (-β) ^ Fintype.card (BoiteWilson.Face4 a b c d) := by
    simpa [integral_const, measureReal_def]
  have c2 : ∫ _U, Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d) ∂μ
      = Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d) := by
    simpa [integral_const, measureReal_def]
  have hint1 : Real.exp (-β) ^ Fintype.card (BoiteWilson.Face4 a b c d) ≤ ∫ U, f U ∂μ :=
    calc Real.exp (-β) ^ Fintype.card (BoiteWilson.Face4 a b c d)
        = ∫ _U, Real.exp (-β) ^ Fintype.card (BoiteWilson.Face4 a b c d) ∂μ := c1.symm
      _ ≤ ∫ U, f U ∂μ :=
        integral_mono
          (integrable_const (Real.exp (-β) ^ Fintype.card (BoiteWilson.Face4 a b c d))) hf hlo
  have hint2 : ∫ U, f U ∂μ ≤ Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d) :=
    calc ∫ U, f U ∂μ
        ≤ ∫ _U, Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d) ∂μ :=
          integral_mono hf
            (integrable_const (Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d))) hhi
      _ = Real.exp β ^ Fintype.card (BoiteWilson.Face4 a b c d) := c2
  constructor
  · rw [hF] at hint1
    exact hint1
  · rw [hF] at hint2
    exact hint2

/-- W2. `Q (FHaar β) a b c d ≤ 24·abcd·β` pour `β ≥ 0`. -/
theorem Q_fort_couplage_Haar (β : ℝ) (hβ : 0 ≤ β) (a b c d : ℕ) :
    Q (Haar.FHaar β) a b c d ≤ 24 * ((a * b * c * d : ℕ) : ℝ) * β := by
  obtain ⟨hlo1, hup1⟩ := ZHaar_encadrement β hβ a b c d
  obtain ⟨hlo2, _⟩ := ZHaar_encadrement β hβ a b c (2 * d)
  have hZ1 : 0 < Haar.ZHaar β a b c d := Haar.ZHaar_pos β a b c d
  have h1 : Real.log (Haar.ZHaar β a b c d) ≤ ((6 * (a * b * c * d) : ℕ) : ℝ) * β := by
    calc Real.log (Haar.ZHaar β a b c d)
        ≤ Real.log (Real.exp β ^ (6 * (a * b * c * d))) := Real.log_le_log hZ1 hup1
      _ = ((6 * (a * b * c * d) : ℕ) : ℝ) * β := by
          rw [Real.log_pow, Real.log_exp]
  have hZ2 : 0 < Real.exp (-β) ^ (6 * (a * b * c * (2 * d))) := pow_pos (Real.exp_pos _) _
  have h2 : -(((6 * (a * b * c * (2 * d)) : ℕ) : ℝ) * β)
      ≤ Real.log (Haar.ZHaar β a b c (2 * d)) := by
    calc -(((6 * (a * b * c * (2 * d)) : ℕ) : ℝ) * β)
        = Real.log (Real.exp (-β) ^ (6 * (a * b * c * (2 * d)))) := by
          rw [Real.log_pow, Real.log_exp]
          ring
      _ ≤ Real.log (Haar.ZHaar β a b c (2 * d)) := Real.log_le_log hZ2 hlo2
  unfold Q Haar.FHaar
  push_cast at h1 h2 ⊢
  linarith

/-- W3. La graine de la paire est vraie à très fort couplage : si `3072·n⁴·β ≤ 1/46`, le défaut de la boîte
`(4n)³ × 2n` est au plus `1/46`. -/
theorem graine_fort_couplage_SU2Haar (β : ℝ) (hβ : 0 ≤ β) (n : ℕ)
    (hβn : 3072 * (n : ℝ) ^ 4 * β ≤ 1 / 46) :
    Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46 := by
  have hb := Q_fort_couplage_Haar β hβ (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n)
  calc Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n)
      ≤ 24 * (((2 * (2 * n)) * (2 * (2 * n)) * (2 * (2 * n)) * (2 * n) : ℕ) : ℝ) * β := hb
    _ = 3072 * (n : ℝ) ^ 4 * β := by push_cast; ring
    _ ≤ 1 / 46 := hβn

/-- W4. `trou_operateur_SU2Haar` sans hypothèse ouverte, à très fort couplage (`3072·n⁴·β ≤ 1/46`). -/
theorem trou_operateur_SU2Haar_fort_couplage (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 3 ≤ n)
    (hβn : 3072 * (n : ℝ) ^ 4 * β ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ)
      (j : ℕ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      ∀ f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N)),
        ∫ y, φ y * (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche (2 * N) (2 * N) (2 * N)) = 0 →
        ‖((transfertL2 β N C hC0 hkb) ^ (2 ^ j * (16 * n))) f‖ ^ 2
          ≤ (43 / 46 : ℝ) ^ (2 ^ j) * ‖transfertL2 β N C hC0 hkb‖ ^ (2 * (2 ^ j * (16 * n)))
            * ‖f‖ ^ 2 := by
  exact trou_operateur_SU2Haar β hβ n hn (graine_fort_couplage_SU2Haar β hβ n hβn) N hN

/-- W5. `ecart_valeurs_propres_SU2Haar` sans hypothèse ouverte, à très fort couplage (`3072·n⁴·β ≤ 1/46`). -/
theorem ecart_valeurs_propres_SU2Haar_fort_couplage (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 3 ≤ n)
    (hβn : 3072 * (n : ℝ) ^ 4 * β ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      ∀ (f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N))) (lam : ℝ), f ≠ 0 →
        transfertL2 β N C hC0 hkb f = lam • f →
        ∫ y, φ y * (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche (2 * N) (2 * N) (2 * N)) = 0 →
        |lam| ≤ (43 / 46 : ℝ) ^ ((1 : ℝ) / (32 * (n : ℝ))) * ‖transfertL2 β N C hC0 hkb‖ := by
  exact ecart_valeurs_propres_SU2Haar β hβ n hn (graine_fort_couplage_SU2Haar β hβ n hβn) N hN

end ChaineHaar

/-!
# The leading eigenvalue is simple and separated from the others

Under the bound for the eigenvectors orthogonal to `φ` (`ecart_valeurs_propres_SU2Haar`), every eigenvalue `λ ≠ c` has modulus at most `q·‖K‖`, one
has `q·‖K‖ < |c|`, and every eigenvector for `c` is almost everywhere a multiple of `φ`.
-/

namespace ChaineHaar

open MeasureTheory SeuilOptimal

/-- S1. Énoncé général. Pour une mesure de probabilité `μ`, un noyau `k` symétrique, mesurable et borné par `C ≥ 0`, une fonction
propre `φ` de valeur propre `c` avec `|c| = ‖K‖` (`K = kernelCLM k C …`), et `q < 1` tel que tout vecteur propre orthogonal à `φ`
ait une valeur propre de module au plus `q·‖K‖` : toute valeur propre `λ ≠ c` vérifie `|λ| ≤ q·‖K‖` ; `q·‖K‖ < |c|` ; tout
vecteur propre de `c` est presque partout un multiple de `φ`. -/
theorem simple_et_separee_of_borne_orth {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hsym : ∀ x y, k x y = k y x) {C : ℝ}
    (hkm : Measurable (Function.uncurry k)) (hC0 : 0 ≤ C) (hkb : ∀ x y, |k x y| ≤ C)
    {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c)
    (hnorm : |c| = ‖MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ‖) {q : ℝ} (hq : q < 1)
    (hborne : ∀ (f : Lp ℝ 2 μ) (lam : ℝ), f ≠ 0 →
      MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ f = lam • f →
      ∫ y, φ y * (f : X → ℝ) y ∂μ = 0 →
      |lam| ≤ q * ‖MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ‖) :
    (∀ (f : Lp ℝ 2 μ) (lam : ℝ), f ≠ 0 →
      MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ f = lam • f → lam ≠ c →
      |lam| ≤ q * ‖MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ‖) ∧
    q * ‖MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ‖ < |c| ∧
    (∀ (f : Lp ℝ 2 μ), MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ f = c • f →
      ∃ a : ℝ, (f : X → ℝ) =ᵐ[μ] fun y => a * φ y) := by
  obtain ⟨hφm, ⟨B, hφb⟩, hφ1, hc0, heig, -⟩ := hφ
  set K := MassGap.SlabKernelOperator.kernelCLM k C hkm hC0 hkb μ μ with hK
  set v := MassGap.KernelGap.vac (μ := μ) hφm hφb with hv
  have hKv : K v = c • v := MassGap.KernelGap.K_vac hkm hC0 hkb hφm hφb heig
  have hv1 : ‖v‖ = 1 := MassGap.KernelGap.norm_vac hφm hφb hφ1
  have hint : ∀ f : Lp ℝ 2 μ, inner ℝ f v = ∫ y, φ y * (f : X → ℝ) y ∂μ :=
    fun f => MassGap.KernelGap.inner_vac hφm hφb f
  have hsa : IsSelfAdjoint K :=
    MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm k C hkm hC0 hkb μ hsym
  have hS : (K : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ).IsSymmetric := hsa.isSymmetric
  have hsymm : ∀ u w : Lp ℝ 2 μ, inner ℝ (K u) w = inner ℝ u (K w) := fun u w => hS u w
  have hcpos : 0 < |c| := abs_pos.mpr hc0
  -- `q·‖K‖ = q·|c| < |c|`
  have hsep : q * ‖K‖ < |c| := by
    have h : q * |c| < |c| := by
      have h2 := mul_lt_mul_of_pos_right hq hcpos
      rwa [one_mul] at h2
    calc q * ‖K‖ = q * |c| := by rw [hnorm]
      _ < |c| := h
  -- linéarité de `K`
  have hKadd : ∀ u w : Lp ℝ 2 μ, K (u - w) = K u - K w := by
    intro u w
    first
      | exact map_sub K u w
      | exact ContinuousLinearMap.map_sub K u w
      | exact map_sub (K : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ) u w
      | simp
  have hKsmul : ∀ (r : ℝ) (w : Lp ℝ 2 μ), K (r • w) = r • K w := by
    intro r w
    first
      | exact map_smul K r w
      | exact ContinuousLinearMap.map_smulₛₗ K r w
      | exact map_smul (K : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ) r w
      | simp
  refine ⟨?_, hsep, ?_⟩
  · -- toute valeur propre `lam ≠ c` est bornée par `q·‖K‖`
    intro f lam hf0 hfl hlam
    have e1 : inner ℝ (K f) v = lam * inner ℝ f v := by
      rw [hfl, real_inner_smul_left]
    have e2 : inner ℝ (K f) v = c * inner ℝ f v := by
      have h2 := hsymm f v
      rw [hKv, real_inner_smul_right] at h2
      exact h2
    have hne : lam - c ≠ 0 := sub_ne_zero.mpr hlam
    have horth : inner ℝ f v = 0 := by
      have h1 : (lam - c) * inner ℝ f v = 0 := by
        rw [sub_mul, sub_eq_zero]
        exact e1.symm.trans e2
      rcases mul_eq_zero.mp h1 with h | h
      · exact absurd h hne
      · exact h
    exact hborne f lam hf0 hfl ((hint f).symm.trans horth)
  · -- tout vecteur propre de `c` est un multiple de `φ`
    intro f hf
    have hgv0 : inner ℝ (f - (inner ℝ f v) • v) v = 0 := by
      rw [inner_sub_left, real_inner_smul_left, real_inner_self_eq_norm_sq, hv1]
      ring
    have hg : K (f - (inner ℝ f v) • v) = c • (f - (inner ℝ f v) • v) := by
      rw [hKadd, hKsmul, hf, hKv, smul_sub, smul_comm]
    by_cases hgz : f - (inner ℝ f v) • v = 0
    · refine ⟨inner ℝ f v, ?_⟩
      set a := inner ℝ f v with ha
      have h1 : f = a • v := sub_eq_zero.mp hgz
      have hvcoe : (v : X → ℝ) =ᵐ[μ] φ := by
        filter_upwards [(MassGap.KernelGap.memLp_φ (μ := μ) hφm hφb).coeFn_toLp] with y hy
        exact hy
      rw [h1]
      filter_upwards [Lp.coeFn_smul a v, hvcoe] with y hy1 hy2
      simp only [hy1, Pi.smul_apply, hy2, smul_eq_mul]
    · exfalso
      have horth2 := (hint (f - (inner ℝ f v) • v)).symm.trans hgv0
      have hle := hborne (f - (inner ℝ f v) • v) c hgz hg horth2
      linarith

/-- S2. Pour SU(2) avec la mesure de Haar, sous la graine à une boîte (`n ≥ 3`, `N ≥ 16n`) : la valeur propre `c` de module
`‖K‖` est séparée (toute valeur propre `λ ≠ c` a un module au plus `(43/46)^(1/(32n))·‖K‖`, et ce nombre est `< |c|`) et simple
(tout vecteur propre de `c` est presque partout un multiple de `φ`). -/
theorem valeur_propre_dominante_simple_SU2Haar (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 3 ≤ n)
    (H_une_boite : Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      (∀ (f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N))) (lam : ℝ), f ≠ 0 →
        transfertL2 β N C hC0 hkb f = lam • f → lam ≠ c →
        |lam| ≤ (43 / 46 : ℝ) ^ ((1 : ℝ) / (32 * (n : ℝ))) * ‖transfertL2 β N C hC0 hkb‖) ∧
      (43 / 46 : ℝ) ^ ((1 : ℝ) / (32 * (n : ℝ))) * ‖transfertL2 β N C hC0 hkb‖ < |c| ∧
      (∀ (f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N))),
        transfertL2 β N C hC0 hkb f = c • f →
        ∃ a : ℝ, (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ)
          =ᵐ[Haar.mesTranche (2 * N) (2 * N) (2 * N)] fun y => a * φ y) := by
  obtain ⟨C, hC0, hkb, φ, c, hφ, hnorm, hb⟩ :=
    ecart_valeurs_propres_SU2Haar β hβ n hn H_une_boite N hN
  have hn0 : 0 < n := by omega
  have hnpos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn0
  have hq : (43 / 46 : ℝ) ^ ((1 : ℝ) / (32 * (n : ℝ))) < 1 := by
    refine Real.rpow_lt_one (by norm_num) (by norm_num) ?_
    exact div_pos one_pos (mul_pos (by norm_num) hnpos)
  obtain ⟨h1, h2, h3⟩ :=
    simple_et_separee_of_borne_orth
      (μ := Haar.mesTranche (2 * N) (2 * N) (2 * N))
      (k := Haar.noyauT β (2 * N) (2 * N) (2 * N))
      (hsym := Haar.noyauT_symm β (2 * N) (2 * N) (2 * N))
      (C := C)
      (hkm := MassGap.KernelEigen.kmeas (Haar.noyauT_continu β (2 * N) (2 * N) (2 * N)))
      (hC0 := hC0) (hkb := hkb) (φ := φ) (c := c) (hφ := hφ) (hnorm := hnorm)
      (q := (43 / 46 : ℝ) ^ ((1 : ℝ) / (32 * (n : ℝ)))) (hq := hq) (hborne := hb)
  exact ⟨C, hC0, hkb, φ, c, hφ, hnorm, h1, h2, h3⟩

/-- S3. La même conclusion sans hypothèse ouverte, à très fort couplage (`0 ≤ β`, `3072·n⁴·β ≤ 1/46`). -/
theorem valeur_propre_dominante_simple_SU2Haar_fort_couplage (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 3 ≤ n)
    (hβn : 3072 * (n : ℝ) ^ 4 * β ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      (∀ (f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N))) (lam : ℝ), f ≠ 0 →
        transfertL2 β N C hC0 hkb f = lam • f → lam ≠ c →
        |lam| ≤ (43 / 46 : ℝ) ^ ((1 : ℝ) / (32 * (n : ℝ))) * ‖transfertL2 β N C hC0 hkb‖) ∧
      (43 / 46 : ℝ) ^ ((1 : ℝ) / (32 * (n : ℝ))) * ‖transfertL2 β N C hC0 hkb‖ < |c| ∧
      (∀ (f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N))),
        transfertL2 β N C hC0 hkb f = c • f →
        ∃ a : ℝ, (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ)
          =ᵐ[Haar.mesTranche (2 * N) (2 * N) (2 * N)] fun y => a * φ y) := by
  exact valeur_propre_dominante_simple_SU2Haar β hβ n hn
    (graine_fort_couplage_SU2Haar β hβ n hβn) N hN

end ChaineHaar


namespace ChaineHaar
open MeasureTheory SeuilOptimal

theorem minore_noyau_compact {Y : Type*} [TopologicalSpace Y] [CompactSpace Y] [Nonempty Y]
    {k : Y → Y → ℝ} (hc : Continuous (Function.uncurry k)) (hpos : ∀ x y, 0 < k x y) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ x y, ε ≤ k x y := by
  obtain ⟨p, _, hp⟩ := (isCompact_univ (X := Y × Y)).exists_isMinOn
    Set.univ_nonempty hc.continuousOn
  exact ⟨k p.1 p.2, hpos _ _, fun x y => isMinOn_iff.mp hp (x, y) (Set.mem_univ _)⟩

theorem noyauT_minore (β : ℝ) (a b d : ℕ) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ x y, ε ≤ Haar.noyauT β a b d x y := by
  exact minore_noyau_compact (Haar.noyauT_continu β a b d) (Haar.noyauT_pos β a b d)

theorem estPropre_neg {X : Type*} [MeasurableSpace X] {μ : Measure X} {k : X → X → ℝ}
    {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) :
    Noyau.EstPropre μ k (fun x => -φ x) c := by
  rcases hφ with ⟨hm, ⟨B,hB⟩, hn, hc, he, hmax⟩
  refine ⟨hm.neg, ⟨B, fun x => by simpa only [abs_neg] using hB x⟩, ?_, hc, ?_, hmax⟩
  · simpa only [neg_sq] using hn
  · intro x
    simp only [mul_neg, integral_neg, he x]

theorem integrale_abs_pos_estPropre {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) :
    0 < ∫ x, |φ x| ∂μ := by
  rcases hφ with ⟨hm, ⟨B,hB⟩, hn, _⟩
  have hi : Integrable (fun x => |φ x|) μ :=
    (integrable_const B).mono' hm.abs.aestronglyMeasurable
      (Filter.Eventually.of_forall fun x => by simpa only [Real.norm_eq_abs, abs_abs] using hB x)
  have hz : (∫ x, |φ x| ∂μ) ≠ 0 := by
    intro hz
    have ha := (integral_eq_zero_iff_of_nonneg (fun x => abs_nonneg (φ x)) hi).mp hz
    have hsq : (fun x => φ x ^ 2) =ᵐ[μ] fun _ => (0 : ℝ) := by
      filter_upwards [ha] with x hx
      have hzero : φ x = 0 := abs_eq_zero.mp hx
      simp [hzero]
    have hsq0 := integral_congr_ae hsq
    simpa [hn] using hsq0
  exact lt_of_le_of_ne (integral_nonneg fun x => abs_nonneg (φ x)) (Ne.symm hz)

end ChaineHaar

namespace ChaineHaar

open MeasureTheory SeuilOptimal

private theorem integrable_carre_borne {X : Type*} [MeasurableSpace X] {μ : Measure X}
    [IsProbabilityMeasure μ] {f : X → ℝ} (hf : Measurable f) {B : ℝ} (hB : ∀ x, |f x| ≤ B) :
    Integrable (fun x => f x ^ 2) μ := by
  refine MassGap.KernelPower.integrable_of_bdd (hf.pow_const 2) (C := B ^ 2) (fun x => ?_)
  rw [abs_pow]
  exact pow_le_pow_left₀ (abs_nonneg _) (hB x) 2

private theorem borne_moment {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Noyau.Borne k) {g : X → ℝ} (hg : Measurable g)
    {B : ℝ} (hB : ∀ x, |g x| ≤ B) :
    ∃ D : ℝ, Measurable (fun x => ∫ y, k x y * g y ∂μ) ∧
      ∀ x, |∫ y, k x y * g y ∂μ| ≤ D := by
  obtain ⟨C, hC⟩ := hk.borne
  refine ⟨C * B, MassGap.KernelPower.measurable_integral_right
    (F := fun x y => k x y * g y) (hk.mes.mul (hg.comp measurable_snd)), fun x => ?_⟩
  exact MassGap.KernelPower.abs_integral_le (fun y => by
    rw [abs_mul]
    exact mul_le_mul (hC x y) (hB y) (abs_nonneg _) ((abs_nonneg _).trans (hC x y)))

/-- P3. La forme sur `|φ|` est au plus `|c|` : `∫ |φ| · K|φ| ≤ |c|` (Cauchy–Schwarz, puis dernière composante
d'`EstPropre` appliquée à `g = |φ|`). -/
theorem forme_abs_le_estPropre {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Noyau.Borne k) {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) :
    ∫ x, |φ x| * (∫ y, k x y * |φ y| ∂μ) ∂μ ≤ |c| := by
  rcases hφ with ⟨hm, ⟨B, hB⟩, hn, _, _, hmax⟩
  let g : X → ℝ := fun x => |φ x|
  let F : X → ℝ := fun x => ∫ y, k x y * g y ∂μ
  have hg : Measurable g := hm.abs
  have hgb (x : X) : |g x| ≤ B := by simpa only [g, abs_abs] using hB x
  obtain ⟨D, hFm, hFb⟩ := borne_moment μ hk hg hgb
  have hgn : (∫ x, g x ^ 2 ∂μ) = 1 := by simpa only [g, sq_abs] using hn
  have hF := hmax g hg ⟨B, hgb⟩
  change (∫ x, F x ^ 2 ∂μ) ≤ c ^ 2 * (∫ x, g x ^ 2 ∂μ) at hF
  have hcs := MassGap.KernelPower.sq_integral_mul_le
    (ν := μ) (integrable_carre_borne hg hgb) (integrable_carre_borne hFm hFb)
    (MassGap.KernelPower.integrable_mul_of_bdd hg hFm hgb hFb)
  rw [hgn, one_mul] at hcs
  rw [hgn, mul_one] at hF
  exact (le_abs_self _).trans (sq_le_sq.mp (hcs.trans hF))

/-- P4. Minoration ponctuelle par le minorant `ε` du noyau : pour `|s| ≤ 1` et tout `x`,
`ε (|φ x| ∫|φ| + s φ x ∫ φ) ≤ |φ x| (K|φ|)(x) + s c φ(x)²` (on intègre en `y` l'inégalité
`ε F ≤ k F`, avec `F = |φ x||φ y| + s φ x φ y ≥ 0`). -/
theorem minoration_ponctuelle_estPropre {X : Type*} [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Noyau.Borne k) {ε : ℝ} (hlow : ∀ x y, ε ≤ k x y)
    {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) {s : ℝ} (hs : |s| ≤ 1) (x : X) :
    ε * (|φ x| * (∫ y, |φ y| ∂μ) + s * φ x * (∫ y, φ y ∂μ))
      ≤ |φ x| * (∫ y, k x y * |φ y| ∂μ) + s * c * φ x ^ 2 := by
  rcases hφ with ⟨hm, ⟨B, hB⟩, _, _, he, _⟩
  obtain ⟨D, hD⟩ := hk.borne
  have ha (y : X) : |(|φ y|)| ≤ B := by simpa only [abs_abs] using hB y
  have iφ : Integrable φ μ := MassGap.KernelPower.integrable_of_bdd hm hB
  have iabs : Integrable (fun y => |φ y|) μ :=
    MassGap.KernelPower.integrable_of_bdd hm.abs ha
  have iKφ := MassGap.KernelPower.integrable_mul_of_bdd (μ := μ)
    ((bdd_of_borne hk).row x) hm (hD x) hB
  have iKabs := MassGap.KernelPower.integrable_mul_of_bdd (μ := μ)
    ((bdd_of_borne hk).row x) hm.abs (hD x) ha
  let a := |φ x|
  let b := s * φ x
  have hnon (y : X) : 0 ≤ a * |φ y| + b * φ y := by
    have hab : |b * φ y| ≤ a * |φ y| := by
      dsimp only [a, b]
      rw [abs_mul, abs_mul]
      calc
        |s| * |φ x| * |φ y| ≤ 1 * |φ x| * |φ y| :=
          mul_le_mul_of_nonneg_right
            (mul_le_mul_of_nonneg_right hs (abs_nonneg _)) (abs_nonneg _)
        _ = |φ x| * |φ y| := by rw [one_mul]
    linarith only [(abs_le.mp hab).1]
  have h := integral_mono ((iabs.const_mul (ε * a)).add (iφ.const_mul (ε * b)))
    ((iKabs.const_mul a).add (iKφ.const_mul b)) (fun y => by
      calc
        (ε * a) * |φ y| + (ε * b) * φ y = ε * (a * |φ y| + b * φ y) := by ring
        _ ≤ k x y * (a * |φ y| + b * φ y) :=
          mul_le_mul_of_nonneg_right (hlow x y) (hnon y)
        _ = a * (k x y * |φ y|) + b * (k x y * φ y) := by ring)
  simp only [Pi.add_apply] at h
  rw [integral_add (iabs.const_mul (ε * a)) (iφ.const_mul (ε * b)),
    integral_add (iKabs.const_mul a) (iKφ.const_mul b)] at h
  simp only [integral_const_mul, he x, a, b] at h
  calc
    _ = ε * |φ x| * (∫ y, |φ y| ∂μ) + ε * (s * φ x) * (∫ y, φ y ∂μ) := by ring
    _ ≤ |φ x| * (∫ y, k x y * |φ y| ∂μ) + s * φ x * (c * φ x) := h
    _ = _ := by ring

/-- P5. Minoration intégrée : pour `|s| ≤ 1`, `ε ((∫|φ|)² + s (∫φ)²) ≤ ∫ |φ| · K|φ| + s c` (intégrale en `x` de P4,
avec `∫ φ² = 1`). -/
theorem minoration_forme_estPropre {X : Type*} [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Noyau.Borne k) {ε : ℝ} (hlow : ∀ x y, ε ≤ k x y)
    {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) {s : ℝ} (hs : |s| ≤ 1) :
    ε * ((∫ x, |φ x| ∂μ) ^ 2 + s * (∫ x, φ x ∂μ) ^ 2)
      ≤ (∫ x, |φ x| * (∫ y, k x y * |φ y| ∂μ) ∂μ) + s * c := by
  have hdata := hφ
  rcases hdata with ⟨hm, ⟨B, hB⟩, hn, _, _, _⟩
  let A := ∫ x, |φ x| ∂μ
  let I := ∫ x, φ x ∂μ
  let F : X → ℝ := fun x => ∫ y, k x y * |φ y| ∂μ
  have ha (y : X) : |(|φ y|)| ≤ B := by simpa only [abs_abs] using hB y
  have iφ : Integrable φ μ := MassGap.KernelPower.integrable_of_bdd hm hB
  have iabs : Integrable (fun y => |φ y|) μ :=
    MassGap.KernelPower.integrable_of_bdd hm.abs ha
  have isq := integrable_carre_borne (μ := μ) hm hB
  obtain ⟨D, hFm, hFb⟩ := borne_moment μ hk hm.abs ha
  have iabsK := MassGap.KernelPower.integrable_mul_of_bdd (μ := μ) hm.abs hFm ha hFb
  have h := integral_mono ((iabs.const_mul (ε * A)).add (iφ.const_mul (ε * s * I)))
    (iabsK.add (isq.const_mul (s * c))) (fun x => by
      calc
        (ε * A) * |φ x| + (ε * s * I) * φ x =
            ε * (|φ x| * A + s * φ x * I) := by ring
        _ ≤ |φ x| * F x + s * c * φ x ^ 2 :=
          minoration_ponctuelle_estPropre μ hk hlow hφ hs x)
  simp only [Pi.add_apply] at h
  rw [integral_add (iabs.const_mul (ε * A)) (iφ.const_mul (ε * s * I)),
    integral_add iabsK (isq.const_mul (s * c))] at h
  simp only [integral_const_mul, hn, mul_one] at h
  change (ε * A) * A + (ε * s * I) * I ≤ (∫ x, |φ x| * F x ∂μ) + s * c at h
  change ε * (A ^ 2 + s * I ^ 2) ≤ (∫ x, |φ x| * F x ∂μ) + s * c
  calc
    _ = (ε * A) * A + (ε * s * I) * I := by ring
    _ ≤ _ := h

/-- P6. Si `c > 0` et `∫ φ = ∫ |φ| > 0`, alors `φ` est presque partout égale à `|φ|`, et l'équation propre ponctuelle donne
`φ x ≥ ε (∫ |φ|) / c > 0` en TOUT point. -/
theorem minore_of_integrale_abs {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Noyau.Borne k) {ε : ℝ} (hε : 0 < ε) (hlow : ∀ x y, ε ≤ k x y)
    {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) (hc : 0 < c)
    (hint : ∫ x, φ x ∂μ = ∫ x, |φ x| ∂μ) (hA : 0 < ∫ x, |φ x| ∂μ) :
    ∃ m : ℝ, 0 < m ∧ ∀ x, m ≤ φ x := by
  rcases hφ with ⟨hm, ⟨B, hB⟩, _, _, he, _⟩
  obtain ⟨D, hD⟩ := hk.borne
  have ha (y : X) : |(|φ y|)| ≤ B := by simpa only [abs_abs] using hB y
  have iφ : Integrable φ μ := MassGap.KernelPower.integrable_of_bdd hm hB
  have iabs : Integrable (fun y => |φ y|) μ :=
    MassGap.KernelPower.integrable_of_bdd hm.abs ha
  have hz : (∫ y, |φ y| - φ y ∂μ) = 0 := by
    rw [integral_sub iabs iφ, hint, sub_self]
  have hae := (integral_eq_zero_iff_of_nonneg
    (fun y => sub_nonneg.mpr (le_abs_self (φ y))) (iabs.sub iφ)).mp hz
  refine ⟨ε * (∫ y, |φ y| ∂μ) / c, div_pos (mul_pos hε hA) hc, fun x => ?_⟩
  apply (div_le_iff₀ hc).2
  calc
    ε * (∫ y, |φ y| ∂μ) = ∫ y, ε * |φ y| ∂μ := by rw [integral_const_mul]
    _ ≤ ∫ y, k x y * |φ y| ∂μ := integral_mono (iabs.const_mul ε)
      (MassGap.KernelPower.integrable_mul_of_bdd ((bdd_of_borne hk).row x) hm.abs (hD x) ha)
      (fun y => mul_le_mul_of_nonneg_right (hlow x y) (abs_nonneg _))
    _ = ∫ y, k x y * φ y ∂μ := by
      apply integral_congr_ae
      filter_upwards [hae] with y hy
      rw [sub_eq_zero.mp hy]
    _ = φ x * c := (he x).trans (mul_comm _ _)

/-- P7. Signe (transcription en `L²` de `Perron.strictSign`). Pour un noyau borné minoré par `ε > 0` sur un espace de
probabilité, toute fonction propre au sens d'`EstPropre` a une valeur propre `c > 0` et un signe strict constant, avec un
minorant uniforme : `φ ≥ m > 0` partout, ou `φ ≤ -m < 0` partout. Aucune symétrie du noyau n'est requise : la dernière
composante d'`EstPropre` (`|c| ≥ ‖K‖` sur les fonctions bornées) en tient lieu. -/
theorem signe_estPropre {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Noyau.Borne k) {ε : ℝ} (hε : 0 < ε) (hlow : ∀ x y, ε ≤ k x y)
    {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) :
    0 < c ∧ ((∃ m : ℝ, 0 < m ∧ ∀ x, m ≤ φ x) ∨ (∃ m : ℝ, 0 < m ∧ ∀ x, φ x ≤ -m)) := by
  have hA := integrale_abs_pos_estPropre μ hφ
  have hup := forme_abs_le_estPropre μ hk hφ
  have hc : 0 < c := by
    rcases lt_or_gt_of_ne hφ.2.2.2.1 with hneg | hpos
    · have hplus := minoration_forme_estPropre μ hk hlow hφ (s := 1) (by simp)
      simp only [one_mul] at hplus
      have hposL := mul_pos hε (add_pos_of_pos_of_nonneg (pow_pos hA 2)
        (sq_nonneg (∫ x, φ x ∂μ)))
      rw [abs_of_neg hneg] at hup
      linarith
    · exact hpos
  have hminus := minoration_forme_estPropre μ hk hlow hφ (s := -1) (by simp)
  simp only [neg_one_mul] at hminus
  rw [abs_of_pos hc] at hup
  have hsquares : (∫ x, |φ x| ∂μ) ^ 2 ≤ (∫ x, φ x ∂μ) ^ 2 := by
    by_contra! hlt
    have hp := mul_pos hε (sub_pos.mpr hlt)
    linarith
  have hEq : |∫ x, φ x ∂μ| = ∫ x, |φ x| ∂μ := by
    apply le_antisymm (abs_integral_le_integral_abs)
    rw [← abs_of_pos hA]
    exact sq_le_sq.mp hsquares
  refine ⟨hc, ?_⟩
  by_cases hI : 0 ≤ ∫ x, φ x ∂μ
  · left
    rw [abs_of_nonneg hI] at hEq
    exact minore_of_integrale_abs μ hk hε hlow hφ hc hEq hA
  · right
    rw [abs_of_neg (lt_of_not_ge hI)] at hEq
    have hnEq : (∫ x, -φ x ∂μ) = ∫ x, |-φ x| ∂μ := by
      simpa only [integral_neg, abs_neg] using hEq
    have hnA : 0 < ∫ x, |-φ x| ∂μ := by simpa only [abs_neg] using hA
    obtain ⟨m, hm, hmf⟩ :=
      minore_of_integrale_abs μ hk hε hlow (estPropre_neg hφ) hc hnEq hnA
    exact ⟨m, hm, fun x => (le_neg.mp (hmf x))⟩

/-- P8. Forme générale : un noyau continu, symétrique, strictement positif sur un compact a une fonction propre
`φ ≥ m > 0` (en tout point) à la valeur propre `c = ‖K‖ > 0` (`existe_estPropre_norme`, puis P0, P7 et P1). -/
theorem existe_estPropre_positive {Y : Type*} [TopologicalSpace Y] [CompactSpace Y]
    [SecondCountableTopology Y] [MeasurableSpace Y] [BorelSpace Y] (μ : Measure Y)
    [IsProbabilityMeasure μ] {k : Y → Y → ℝ} (hc : Continuous (Function.uncurry k))
    (hsym : ∀ x y, k x y = k y x) (hpos : ∀ x y, 0 < k x y) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |k x y| ≤ C) (φ : Y → ℝ) (c : ℝ),
      Noyau.EstPropre μ k φ c ∧
      c = ‖MassGap.SlabKernelOperator.kernelCLM k C (MassGap.KernelEigen.kmeas hc) hC0 hkb μ μ‖ ∧
      0 < c ∧ ∃ m : ℝ, 0 < m ∧ ∀ x, m ≤ φ x := by
  letI : Nonempty Y := nonempty_of_isProbabilityMeasure μ
  obtain ⟨C, hC, hkb, φ, c, hφ, hnorm⟩ := existe_estPropre_norme μ hc hsym hpos
  obtain ⟨ε, hε, hlow⟩ := minore_noyau_compact hc hpos
  obtain ⟨hcpos, hsign⟩ := signe_estPropre μ ⟨MassGap.KernelEigen.kmeas hc, ⟨C, hkb⟩⟩
    hε hlow hφ
  rw [abs_of_pos hcpos] at hnorm
  rcases hsign with hφpos | ⟨m, hm, hφneg⟩
  · exact ⟨C, hC, hkb, φ, c, hφ, hnorm, hcpos, hφpos⟩
  · exact ⟨C, hC, hkb, (fun x => -φ x), c, estPropre_neg hφ, hnorm, hcpos,
      m, hm, fun x => le_neg.mp (hφneg x)⟩

/-- P9. Pour SU(2) avec la mesure de Haar, sur la tranche `(2N)³`, pour tout `β` réel : la valeur propre dominante est
`c = ‖K‖ > 0` (et non `-‖K‖`), avec une fonction propre `φ ≥ m > 0` en tout point. -/
theorem valeur_propre_positive_SU2Haar (β : ℝ) (N : ℕ) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      c = ‖transfertL2 β N C hC0 hkb‖ ∧ 0 < c ∧ ∃ m : ℝ, 0 < m ∧ ∀ x, m ≤ φ x := by
  exact existe_estPropre_positive (Haar.mesTranche (2 * N) (2 * N) (2 * N))
    (Haar.noyauT_continu β (2 * N) (2 * N) (2 * N))
    (Haar.noyauT_symm β (2 * N) (2 * N) (2 * N))
    (Haar.noyauT_pos β (2 * N) (2 * N) (2 * N))

/-- P10. Toute fonction propre (au sens d'`EstPropre`) du noyau de Haar d'une tranche quelconque, pour tout `β` réel, a une
valeur propre `> 0` et un signe strict constant. Appliqué aux `φ` et `c` de `trou_operateur_SU2Haar`,
`ecart_valeurs_propres_SU2Haar` et du bloc S, il donne `c > 0`, donc `c = |c| = ‖K‖`, sans rien changer à ces énoncés. -/
theorem signe_estPropre_SU2Haar (β : ℝ) (a b d : ℕ)
    {φ : (BoiteWilson.Lien3 a b d → unitary (Quaternion ℝ)) → ℝ} {c : ℝ}
    (hφ : Noyau.EstPropre (Haar.mesTranche a b d) (Haar.noyauT β a b d) φ c) :
    0 < c ∧ ((∃ m : ℝ, 0 < m ∧ ∀ x, m ≤ φ x) ∨ (∃ m : ℝ, 0 < m ∧ ∀ x, φ x ≤ -m)) := by
  obtain ⟨ε, hε, hlow⟩ := noyauT_minore β a b d
  exact signe_estPropre (Haar.mesTranche a b d) (Haar.noyauT_borne β a b d) hε hlow hφ

end ChaineHaar


/-! The lemma below repeats the proof of `faitsPairs_of_estPropre`, whose identities between indices hold from `1 ≤ j` on. -/

noncomputable section

namespace ChaineHaar.Noyau

open MeasureTheory

variable {X : Type*} [MeasurableSpace X]

set_option maxHeartbeats 1000000 in
theorem faitsPairs_of_estPropre_un (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Borne k)
    (hsym : ∀ x y, k x y = k y x) {φ : X → ℝ} {c : ℝ} (hφ : EstPropre μ k φ c) :
    0 < |c| ∧ ∀ j : ℕ, 1 ≤ j →
      |c| ^ (2 * j) ≤ hs μ (iter μ k (j - 1)) ∧
      hs μ (iter μ k (j + 1 - 1)) ≤ |c| ^ 2 * hs μ (iter μ k (j - 1)) ∧
      hs μ (iter μ k (2 * j - 1)) ≤
        |c| ^ (2 * (2 * j)) * (1 + (hs μ (iter μ k (j - 1)) / |c| ^ (2 * j) - 1) ^ 2) := by
  rcases hφ with ⟨hmφ, hbφ, hnorm, hc, heig, hQ⟩
  have hφ' : AuxCtl φ := AuxCtl.of_bound hmφ hbφ
  have hk' := aux_of_borne hk
  let p : X → X → ℝ := fun x z => φ x * φ z
  let r : X → X → ℝ := fun x z => k x z - c * p x z
  let v : X → X → ℝ := fun x _ => φ x
  have hp : AuxCtl (Function.uncurry p) :=
    (hφ'.comp measurable_fst).mul (hφ'.comp measurable_snd)
  have hpScale (d : ℝ) : AuxCtl (Function.uncurry (fun u w => d * p u w)) :=
    hp.scale d
  have hr : AuxCtl (Function.uncurry r) := hk'.sub (hp.scale c)
  have hv : AuxCtl (Function.uncurry v) := hφ'.comp measurable_fst
  have hkr₀ : k = fun x z => c * p x z + r x z := by
    funext x z
    change k x z = c * p x z + (k x z - c * p x z)
    ring
  have hrsym (x z : X) : r x z = r z x := by
    dsimp only [r, p]
    rw [hsym x z]
    ring
  have hz (x : X) : (∫ y, r x y * φ y ∂μ) = 0 := by
    have b₁ : AuxCtl (fun y => k x y * φ y) := (hk'.cutLeft x).mul hφ'
    have b₂ : AuxCtl (fun y => (c * φ x) * φ y ^ 2) := hφ'.sq.scale (c * φ x)
    calc
      (∫ y, r x y * φ y ∂μ) =
          ∫ y, k x y * φ y - (c * φ x) * φ y ^ 2 ∂μ := by
        apply integral_congr_ae
        exact Filter.Eventually.of_forall (fun y => by dsimp only [r, p]; ring)
      _ = (∫ y, k x y * φ y ∂μ) - (∫ y, (c * φ x) * φ y ^ 2 ∂μ) :=
        integral_sub (b₁.integrable μ) (b₂.integrable μ)
      _ = 0 := by
        rw [aux_integral_const_mul μ (c * φ x) (fun y => φ y ^ 2),
          heig x, hnorm, mul_one, sub_self]
  have hpr : conv μ p r = fun _ _ => 0 := by
    funext x z
    calc
      conv μ p r x z = ∫ y, φ x * (r z y * φ y) ∂μ := by
        unfold conv
        apply integral_congr_ae
        refine Filter.Eventually.of_forall (fun y => ?_)
        change (φ x * φ y) * r y z = φ x * (r z y * φ y)
        rw [hrsym y z]
        ring
      _ = 0 := by
        rw [aux_integral_const_mul μ (φ x) (fun y => r z y * φ y), hz z, mul_zero]
  have hrv : conv μ r v = fun _ _ => 0 := by
    funext x z
    exact hz x
  have hleft (i : ℕ) : conv μ p (iter μ r i) = fun _ _ => 0 := by
    cases i with
    | zero => exact hpr
    | succ i =>
        change conv μ p (conv μ r (iter μ r i)) = (fun _ _ => 0)
        rw [← aux_conv_assoc μ hp hr (aux_iter μ hr i), hpr]
        funext x z
        simp [conv]
  have hright (i : ℕ) : conv μ (iter μ r i) v = fun _ _ => 0 := by
    induction i with
    | zero => exact hrv
    | succ i ih =>
        change conv μ (conv μ r (iter μ r i)) v = (fun _ _ => 0)
        rw [aux_conv_assoc μ hr (aux_iter μ hr i) hv, ih]
        funext x z
        simp [conv]
  have hkp (x z : X) : conv μ k p x z = c * p x z := by
    calc
      conv μ k p x z = ∫ y, (k x y * φ y) * φ z ∂μ := by
        simp only [conv, p, mul_assoc]
      _ = c * p x z := by
        rw [aux_integral_mul_const μ (φ z) (fun y => k x y * φ y), heig x]
        simp only [p, mul_assoc]
  have hdecomp (i : ℕ) :
      iter μ k i = fun x z => c ^ (i + 1) * p x z + iter μ r i x z := by
    induction i with
    | zero => simpa only [iter, Nat.zero_add, pow_one] using hkr₀
    | succ i ih =>
        funext x z
        have hi := aux_iter μ hr i
        have hkr : conv μ k (iter μ r i) x z = conv μ r (iter μ r i) x z := by
          calc
            conv μ k (iter μ r i) x z =
                conv μ (fun u w => c * p u w + r u w) (iter μ r i) x z :=
              congrArg (fun a => conv μ a (iter μ r i) x z) hkr₀
            _ = conv μ (fun u w => c * p u w) (iter μ r i) x z +
                conv μ r (iter μ r i) x z :=
              aux_conv_add_left μ (a := fun u w => c * p u w) (hpScale c) hr hi x z
            _ = _ := by
              rw [aux_conv_scale_left μ c p (iter μ r i) x z, hleft i]
              simp only [mul_zero, zero_add]
        change conv μ k (iter μ k i) x z =
          c ^ ((i + 1) + 1) * p x z + conv μ r (iter μ r i) x z
        rw [ih, aux_conv_add_right μ (b := fun u w => c ^ (i + 1) * p u w)
          hk' (hpScale (c ^ (i + 1))) hi x z,
          aux_conv_scale_right μ (c ^ (i + 1)) k p x z, hkp x z, hkr, pow_succ c (i + 1)]
        ring
  have hsplit (i : ℕ) : hs μ (iter μ k i) = c ^ (2 * (i + 1)) + hs μ (iter μ r i) := by
    have horth (x : X) : (∫ z, iter μ r i x z * φ z ∂μ) = 0 :=
      congrFun (congrFun (hright i) x) x
    have hd (x z : X) :
        iter μ k i x z = c ^ (i + 1) * (φ x * φ z) + iter μ r i x z :=
      congrFun (congrFun (hdecomp i) x) z
    calc
      hs μ (iter μ k i) = (c ^ (i + 1)) ^ 2 + hs μ (iter μ r i) :=
        aux_hs_split μ (aux_iter μ hr i) hφ' hnorm horth hd
      _ = _ := by rw [← pow_mul, Nat.mul_comm (i + 1) 2]
  have hcabs : 0 < |c| := abs_pos.mpr hc
  have habs₂ : |c| ^ 2 = c ^ 2 := by
    calc
      |c| ^ 2 = |c * c| := by rw [abs_mul, pow_two]
      _ = c ^ 2 := by rw [abs_of_nonneg (mul_self_nonneg c), pow_two]
  have habs (n : ℕ) : |c| ^ (2 * n) = c ^ (2 * n) := by
    simp only [pow_mul, habs₂]
  refine ⟨hcabs, ?_⟩
  intro j hj
  have hj₁ : j - 1 + 1 = j := by omega
  have hj₂ : 2 * j - 1 + 1 = 2 * j := by omega
  have hjd : (j - 1) + (j - 1) + 1 = 2 * j - 1 := by omega
  have hs₁ : hs μ (iter μ k (j - 1)) = |c| ^ (2 * j) + hs μ (iter μ r (j - 1)) := by
    rw [hsplit, hj₁, habs]
  have hs₂ : hs μ (iter μ k (2 * j - 1)) =
      |c| ^ (2 * (2 * j)) + hs μ (iter μ r (2 * j - 1)) := by
    rw [hsplit, hj₂, habs]
  refine ⟨?_, ?_, ?_⟩
  · rw [hs₁]
    exact le_add_of_nonneg_right (aux_hs_nonneg μ _)
  · have hej : j + 1 - 1 = (j - 1) + 1 := by omega
    rw [hej, habs₂]
    change hs μ (conv μ k (iter μ k (j - 1))) ≤ c ^ 2 * hs μ (iter μ k (j - 1))
    exact aux_hs_quad μ hk' (aux_iter μ hk' (j - 1)) hQ
  · have hconv : hs μ (iter μ r (2 * j - 1)) ≤ (hs μ (iter μ r (j - 1))) ^ 2 := by
      rw [← hjd, aux_iter_mul μ hr (j - 1) (j - 1), pow_two]
      exact hs_conv_le_mul μ (aux_to_borne (aux_iter μ hr (j - 1)))
        (aux_to_borne (aux_iter μ hr (j - 1)))
    calc
      hs μ (iter μ k (2 * j - 1)) ≤
          |c| ^ (2 * (2 * j)) + (hs μ (iter μ r (j - 1))) ^ 2 := by
        rw [hs₂]
        exact add_le_add (le_refl _) hconv
      _ = |c| ^ (2 * (2 * j)) *
          (1 + (hs μ (iter μ k (j - 1)) / |c| ^ (2 * j) - 1) ^ 2) := by
        have hpwr : |c| ^ (2 * (2 * j)) = (|c| ^ (2 * j)) ^ 2 := by
          calc
            |c| ^ (2 * (2 * j)) = |c| ^ ((2 * j) * 2) :=
              congrArg (fun n : ℕ => |c| ^ n) (Nat.mul_comm 2 (2 * j))
            _ = _ := pow_mul _ _ _
        have hpos : 0 < |c| ^ (2 * j) := pow_pos hcabs _
        rw [hs₁, hpwr]
        exact aux_normalize _ _ (ne_of_gt hpos)

end ChaineHaar.Noyau

end

noncomputable section
namespace DureesCourtes
open SeuilOptimal

def RepSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c : ℕ) (s : ℕ → ℝ) (L : ℝ) : Prop :=
  (∀ d : ℕ, 1 ≤ d → 0 ≤ s d) ∧ (∀ d d' : ℕ, 1 ≤ d → d ≤ d' → s d' ≤ s d) ∧
    (∀ d : ℕ, 1 ≤ d → s (2 * d) ≤ s d ^ 2) ∧
    ∀ d : ℕ, 1 ≤ d → F a b c d = (d : ℝ) * L + Real.log (1 + s d)

/-- Entrée du critère en forme suite. -/
def HypSeq3 (F : ℕ → ℕ → ℕ → ℕ → ℝ) : Prop :=
  ∀ a b c : ℕ, 1 ≤ a → 1 ≤ b → 1 ≤ c → ∃ (s : ℕ → ℝ) (L : ℝ), RepSeq3 F a b c s L
theorem B6_sec (F : ℕ → ℕ → ℕ → ℕ → ℝ) (hF : HypSeq3 F) (a b c : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c) :
    ∃ s : ℕ → ℝ, (∀ k : ℕ, 1 ≤ k → 0 ≤ s k) ∧ (∀ k k' : ℕ, 1 ≤ k → k ≤ k' → s k' ≤ s k) ∧
      (∀ k : ℕ, 1 ≤ k → s (2 * k) ≤ s k ^ 2) ∧ ∀ d : ℕ, 1 ≤ d → Q F a b c d = Pseq s d := by
  obtain ⟨s, L, h0, h1, h2, hFd⟩ := hF a b c ha hb hc
  refine ⟨s, h0, h1, h2, fun d hd => ?_⟩
  unfold Q Pseq
  rw [hFd d hd, hFd (2 * d) (by omega)]
  push_cast
  ring

theorem B6_Qnn (F : ℕ → ℕ → ℕ → ℕ → ℝ) (hF : HypSeq3 F) (a b c d : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c)
    (hd : 1 ≤ d) : 0 ≤ Q F a b c d := by
  obtain ⟨s, h0, h1, h2, hQ⟩ := B6_sec F hF a b c ha hb hc
  rw [hQ d hd]
  unfold Pseq
  have hx := h0 d hd
  have hy := h0 (2 * d) (by omega)
  have hyx : s (2 * d) ≤ s d := h1 d (2 * d) hd (by omega)
  have : Real.log (1 + s (2 * d)) ≤ Real.log (1 + s d) := Real.log_le_log (by linarith) (by linarith)
  have : 0 ≤ Real.log (1 + s d) := Real.log_nonneg (by linarith)
  linarith

theorem B6_Asq (F : ℕ → ℕ → ℕ → ℕ → ℝ) (hF : HypSeq3 F) (a b c n : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c)
    (hn : 1 ≤ n) :
    Real.exp (Q F a b c n) - 1 < 2 → Q F a b c (2 * n) ≤ PsiA (Real.exp (Q F a b c n) - 1) := by
  obtain ⟨s, h0, h1, h2, hQ⟩ := B6_sec F hF a b c ha hb hc
  rw [hQ n hn, hQ (2 * n) (by omega)]

  -- La dilatation des indices transporte les lemmes scalaires initiaux sans en modifier les constantes.
  let t := fun k : ℕ => s (k / 3)
  have ht0 : ∀ k : ℕ, 3 ≤ k → 0 ≤ t k := fun k hk => h0 _ (by omega)
  have ht1 : ∀ k l : ℕ, 3 ≤ k → k ≤ l → t l ≤ t k :=
    fun k l hk hkl => h1 (k/3) (l/3) (by omega) (by omega)
  have ht2 : ∀ k : ℕ, 3 ≤ k → t (2*k) ≤ t k ^ 2 := by
    intro k hk
    exact le_trans (h1 (2 * (k/3)) ((2*k)/3) (by omega) (by omega)) (h2 _ (by omega))
  have h := B6_sq_fine_alg t (3 * n) (by omega) ht0 ht1 ht2
  have he (m : ℕ) : Pseq t (3*m) = Pseq s m := by
    unfold Pseq t
    rw [show 3*m/3 = m by omega, show 2*(3*m)/3 = 2*m by omega]
  rw [he n, show 2*(3*n) = 3*(2*n) by ring, he (2*n)] at h
  exact h

/-- Structural reduction of (S4) to the numerical chain: symmetry of `F`, the sequence form, the rectangle identity
and the fine square (S1) on each section. -/
theorem a3_doublement_of_chain (hc : Chain46) (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 1 ≤ n)
    (hx : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46) :
    Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 43 * (Q F (2 * n) (2 * n) (2 * n) n) ^ 2 ∧
      Delta F (2 * n) ≤ 74 * (Q F (2 * n) (2 * n) (2 * n) n) ^ 2 := by
  have h2 : 1 ≤ 2 * n := by omega
  have h4 : 1 ≤ 2 * (2 * n) := by omega
  have e5 : F (2 * n) (2 * n) (2 * n) n = F n (2 * n) (2 * n) (2 * n) := (hs34 (2 * n) (2 * n) (2 * n) n).trans ((hs23 (2 * n) (2 * n) n (2 * n)).trans ((hs12 (2 * n) n (2 * n) (2 * n))))
  have e6 : F (2 * (2 * n)) (2 * n) (2 * n) n = F n (2 * n) (2 * n) (2 * (2 * n)) := (hs12 (2 * (2 * n)) (2 * n) (2 * n) n).trans ((hs23 (2 * n) (2 * (2 * n)) (2 * n) n).trans ((hs34 (2 * n) (2 * n) (2 * (2 * n)) n).trans ((hs23 (2 * n) (2 * n) n (2 * (2 * n))).trans ((hs12 (2 * n) n (2 * n) (2 * (2 * n)))))))
  have e7 : F (2 * n) (2 * n) (2 * n) (2 * (2 * n)) = F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) := (hs34 (2 * n) (2 * n) (2 * n) (2 * (2 * n))).trans ((hs23 (2 * n) (2 * n) (2 * (2 * n)) (2 * n)).trans ((hs12 (2 * n) (2 * (2 * n)) (2 * n) (2 * n))))
  have e8 : F (2 * (2 * n)) (2 * n) (2 * n) n = F (2 * (2 * n)) n (2 * n) (2 * n) := (hs34 (2 * (2 * n)) (2 * n) (2 * n) n).trans ((hs23 (2 * (2 * n)) (2 * n) n (2 * n)))
  have e9 : F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n = F (2 * (2 * n)) n (2 * n) (2 * (2 * n)) := (hs23 (2 * (2 * n)) (2 * (2 * n)) (2 * n) n).trans ((hs34 (2 * (2 * n)) (2 * n) (2 * (2 * n)) n).trans ((hs23 (2 * (2 * n)) (2 * n) n (2 * (2 * n)))))
  have e10 : F (2 * (2 * n)) (2 * n) (2 * n) (2 * (2 * n)) = F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) := (hs34 (2 * (2 * n)) (2 * n) (2 * n) (2 * (2 * n))).trans ((hs23 (2 * (2 * n)) (2 * n) (2 * (2 * n)) (2 * n)))
  have e11 : F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n = F (2 * (2 * n)) (2 * (2 * n)) n (2 * n) := (hs34 (2 * (2 * n)) (2 * (2 * n)) (2 * n) n)
  have e12 : F (2 * (2 * n)) (2 * (2 * n)) n (2 * (2 * n)) = F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n := (hs34 (2 * (2 * n)) (2 * (2 * n)) n (2 * (2 * n)))
  have e13 : F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * (2 * n)) = F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) := (hs34 (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * (2 * n)))
  have xA := B6_Qnn F hF n (2 * n) (2 * n) (2 * n) hn h2 h2 h2
  have xB := B6_Qnn F hF (2 * (2 * n)) n (2 * n) (2 * n) h4 hn h2 h2
  have xC := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) n (2 * n) h4 h4 hn h2
  have hB1n := B6_Qnn F hF (2 * (2 * n)) (2 * n) (2 * n) n h4 h2 h2 hn
  have hB2n := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) (2 * n) n h4 h4 h2 hn
  have hB3n := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n h4 h4 h4 hn
  have hB0n := B6_Qnn F hF (2 * n) (2 * n) (2 * n) n h2 h2 h2 hn
  have hA0n := B6_Qnn F hF (2 * n) (2 * n) (2 * n) (2 * n) h2 h2 h2 h2
  have hA1n := B6_Qnn F hF (2 * (2 * n)) (2 * n) (2 * n) (2 * n) h4 h2 h2 h2
  have hA2n := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) h4 h4 h2 h2
  have hA3n := B6_Qnn F hF (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) h4 h4 h4 h2
  have s0 := B6_Asq F hF (2 * n) (2 * n) (2 * n) n h2 h2 h2 hn
  have s1 := B6_Asq F hF (2 * (2 * n)) (2 * n) (2 * n) n h4 h2 h2 hn
  have s2 := B6_Asq F hF (2 * (2 * n)) (2 * (2 * n)) (2 * n) n h4 h4 h2 hn
  have s3 := B6_Asq F hF (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n h4 h4 h4 hn
  have hD2 : Delta F (2 * n) =
      8 * Q F (2 * n) (2 * n) (2 * n) (2 * n) + 4 * Q F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) +
      2 * Q F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) + Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) := by
    unfold Delta Q
    rw [e7, e10, e13]; ring
  have hB1 : Q F (2 * (2 * n)) (2 * n) (2 * n) n ≤ 2 * Q F (2 * n) (2 * n) (2 * n) n + Q F (2 * n) (2 * n) (2 * n) (2 * n) := by
    unfold Q at xA ⊢
    have r : 2 * F (2 * (2 * n)) (2 * n) (2 * n) n - F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) = 2 * (2 * F (2 * n) (2 * n) (2 * n) n - F (2 * n) (2 * n) (2 * n) (2 * n))
        - 2 * (2 * F n (2 * n) (2 * n) (2 * n) - F n (2 * n) (2 * n) (2 * (2 * n))) + (2 * F (2 * n) (2 * n) (2 * n) (2 * n) - F (2 * n) (2 * n) (2 * n) (2 * (2 * n))) := by
      rw [e5, e6, e7]; ring
    linarith
  have hB2 : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n ≤ 2 * Q F (2 * (2 * n)) (2 * n) (2 * n) n + Q F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) := by
    unfold Q at xB ⊢
    have r : 2 * F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n - F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) = 2 * (2 * F (2 * (2 * n)) (2 * n) (2 * n) n - F (2 * (2 * n)) (2 * n) (2 * n) (2 * n))
        - 2 * (2 * F (2 * (2 * n)) n (2 * n) (2 * n) - F (2 * (2 * n)) n (2 * n) (2 * (2 * n))) + (2 * F (2 * (2 * n)) (2 * n) (2 * n) (2 * n) - F (2 * (2 * n)) (2 * n) (2 * n) (2 * (2 * n))) := by
      rw [e8, e9, e10]; ring
    linarith
  have hB3 : Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n ≤ 2 * Q F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n + Q F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) := by
    unfold Q at xC ⊢
    have r : 2 * F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) n - F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) = 2 * (2 * F (2 * (2 * n)) (2 * (2 * n)) (2 * n) n - F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n))
        - 2 * (2 * F (2 * (2 * n)) (2 * (2 * n)) n (2 * n) - F (2 * (2 * n)) (2 * (2 * n)) n (2 * (2 * n))) + (2 * F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * n) - F (2 * (2 * n)) (2 * (2 * n)) (2 * n) (2 * (2 * n))) := by
      rw [e11, e12, e13]; ring
    linarith
  have hcall := hc (Q F (2 * n) (2 * n) (2 * n) n) _ _ _ _ _ _ _ _ hB0n hx rfl hB1n hB2n hB3n hA0n hA1n hA2n hA3n
    hB1 hB2 hB3 s0 s1 s2 s3
  obtain ⟨c1, c2⟩ := hcall
  exact ⟨c1, by rw [hD2]; exact c2⟩

/-- (S4) Récurrence fermée sur a₃(n) = Q F (2n) (2n) (2n) n (temps n sur la section (2n)³) :
sous a₃(n) ≤ 1/46, a₃(2n) ≤ 43 a₃(n)² et Δ(2n) ≤ 74 a₃(n)². -/
theorem a3_doublement (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 1 ≤ n)
    (hx : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46) :
    Q F (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 43 * (Q F (2 * n) (2 * n) (2 * n) n) ^ 2 ∧
      Delta F (2 * n) ≤ 74 * (Q F (2 * n) (2 * n) (2 * n) n) ^ 2 := by
  exact a3_doublement_of_chain chain46 F hs12 hs23 hs34 hF n hn hx

theorem retour {F : ℕ → ℕ → ℕ → ℕ → ℝ} (h : HypSeq3 F) :
    SeuilOptimal.HypSeq3 F := by
  intro a b c ha hb hc
  obtain ⟨s, L, hs0, hs1, hs2, hs3⟩ := h a b c (by omega) (by omega) (by omega)
  exact ⟨s, L, fun d _hd => hs0 d (by omega), fun d e _hd => hs1 d e (by omega),
    fun d _hd => hs2 d (by omega), fun d _hd => hs3 d (by omega)⟩

theorem graine_une_boite_trou (F : ℕ → ℕ → ℕ → ℕ → ℝ)
    (hs12 : ∀ a b c d, F a b c d = F b a c d)
    (hs23 : ∀ a b c d, F a b c d = F a c b d)
    (hs34 : ∀ a b c d, F a b c d = F a b d c)
    (hF : HypSeq3 F) (n : ℕ) (hn : 1 ≤ n)
    (H_une_boite : Q F (2 * n) (2 * n) (2 * n) n ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (s : ℕ → ℝ) (L : ℝ) (hrep : SeuilOptimal.RepSeq3 F N N N s L) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      s (2 ^ j * (16 * n)) ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  have hpos : ∀ k : ℕ, 1 ≤ 2 ^ k * n := fun k => le_trans hn (Nat.le_mul_of_pos_left n (by positivity))
  have h0 : ∀ k : ℕ, 0 ≤ Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n) :=
    fun k => B6_Qnn F hF _ _ _ _ (by have := hpos k; omega) (by have := hpos k; omega) (by have := hpos k; omega) (hpos k)
  have hS4 : ∀ k : ℕ, Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n) ≤ 1 / 46 →
      Q F (2 * (2 ^ (k + 1) * n)) (2 * (2 ^ (k + 1) * n)) (2 * (2 ^ (k + 1) * n)) (2 ^ (k + 1) * n)
        ≤ 43 * (Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n)) ^ 2 ∧
      Delta F (2 ^ (k + 1) * n) ≤ 74 * (Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n)) ^ 2 := by
    intro k hk
    have h := a3_doublement F hs12 hs23 hs34 hF (2 ^ k * n) (hpos k) hk
    have e : 2 ^ (k + 1) * n = 2 * (2 ^ k * n) := by ring
    rw [e]
    exact h
  have ha0 : Q F (2 * (2 ^ 0 * n)) (2 * (2 ^ 0 * n)) (2 * (2 ^ 0 * n)) (2 ^ 0 * n) ≤ 1 / 46 := by
    simpa using H_une_boite
  have hD4 : Delta F (2 ^ 4 * n) ≤ 1 / 46 :=
    UneBoite.compo_D4 (fun k => Q F (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 * (2 ^ k * n)) (2 ^ k * n))
      (fun k => Delta F (2 ^ k * n)) h0 hS4 ha0
  have e16 : 2 ^ 4 * n = 16 * n := by norm_num
  rw [e16] at hD4
  have hF := retour hF
  have h16 : 3 ≤ 16 * n := by omega
  obtain ⟨j, hj1, hj2, hj3⟩ := trou_seq3_seuil46 F hs12 hs23 hs34 hF (16 * n) h16 hD4 N hN s L hrep
  have hD0 : 0 ≤ Delta F (16 * n) :=
    le_trans (a3_le_Delta F hs12 hs23 hs34 hF (16 * n) h16).1 (a3_le_Delta F hs12 hs23 hs34 hF (16 * n) h16).2
  refine ⟨j, hj1, hj2, le_trans hj3 ?_⟩
  exact pow_le_pow_left₀ (by positivity) (by linarith) _

namespace Paire
def doubleTailles (F : ℕ → ℕ → ℕ → ℕ → ℝ) : ℕ → ℕ → ℕ → ℕ → ℝ :=
  fun a b c d => F (2 * a) (2 * b) (2 * c) (2 * d)
/- ATTRIBUTION: interface modelled on `PowerFacts` of `MassGap/DoublingPower.lean` (Sessford, Apache-2.0), modified. -/
def FaitsPairs (A : ℕ → ℝ) (lam : ℝ) : Prop :=
  0 < lam ∧ ∀ j : ℕ, 1 ≤ j →
    lam ^ (2 * j) ≤ A (2 * j) ∧
    A (2 * (j + 1)) ≤ lam ^ 2 * A (2 * j) ∧
    A (2 * (2 * j)) ≤ lam ^ (2 * (2 * j)) * (1 + (A (2 * j) / lam ^ (2 * j) - 1) ^ 2)

def HypPairs (F : ℕ → ℕ → ℕ → ℕ → ℝ) : Prop :=
  ∀ a b c : ℕ, 1 ≤ a → 1 ≤ b → 1 ≤ c → ∃ (A : ℕ → ℝ) (lam : ℝ), FaitsPairs A lam ∧
    ∀ j : ℕ, 1 ≤ j → F (2 * a) (2 * b) (2 * c) (2 * j) = Real.log (A (2 * j))

theorem repSeq3_of_faitsPairs {F : ℕ → ℕ → ℕ → ℕ → ℝ} {a b c : ℕ} {A : ℕ → ℝ} {lam : ℝ}
    (h : FaitsPairs A lam)
    (hA : ∀ j : ℕ, 1 ≤ j → F (2 * a) (2 * b) (2 * c) (2 * j) = Real.log (A (2 * j))) :
    RepSeq3 (doubleTailles F) a b c (fun d => A (2 * d) / lam ^ (2 * d) - 1) (2 * Real.log lam) := by
  unfold FaitsPairs at h
  rcases h with ⟨hlam, hf⟩
  have hp (j : ℕ) : 0 < lam ^ (2 * j) := pow_pos hlam _
  have hstep (j : ℕ) (hj : 1 ≤ j) :
      A (2 * (j + 1)) / lam ^ (2 * (j + 1)) - 1 ≤
        A (2 * j) / lam ^ (2 * j) - 1 := by
    have he : lam ^ (2 * (j + 1)) = lam ^ 2 * lam ^ (2 * j) := by
      rw [Nat.mul_add, Nat.mul_one, pow_add, mul_comm (lam ^ (2 * j)) (lam ^ 2)]
    apply sub_le_sub_right
    rw [he]
    apply (div_le_div_iff₀ (mul_pos (pow_pos hlam 2) (hp j)) (hp j)).2
    calc
      A (2 * (j + 1)) * lam ^ (2 * j) ≤
          (lam ^ 2 * A (2 * j)) * lam ^ (2 * j) :=
        mul_le_mul_of_nonneg_right (hf j hj).2.1 (hp j).le
      _ = A (2 * j) * (lam ^ 2 * lam ^ (2 * j)) := by ring
  unfold RepSeq3
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro d hd
    apply sub_nonneg.mpr
    apply (le_div_iff₀ (hp d)).2
    simpa only [one_mul] using (hf d hd).1
  · intro d d' hd hdd'
    induction hdd' with
    | refl => exact le_rfl
    | step hdk ih => exact le_trans (hstep _ (le_trans hd hdk)) ih
  · intro d hd
    have hdiv :
        A (2 * (2 * d)) / lam ^ (2 * (2 * d)) ≤
          1 + (A (2 * d) / lam ^ (2 * d) - 1) ^ 2 := by
      apply (div_le_iff₀ (hp (2 * d))).2
      calc
        A (2 * (2 * d)) ≤
            lam ^ (2 * (2 * d)) * (1 + (A (2 * d) / lam ^ (2 * d) - 1) ^ 2) :=
          (hf d hd).2.2
        _ = (1 + (A (2 * d) / lam ^ (2 * d) - 1) ^ 2) * lam ^ (2 * (2 * d)) :=
          mul_comm _ _
    apply (sub_le_iff_le_add).2
    simpa only [add_comm] using hdiv
  · intro d hd
    change F (2 * a) (2 * b) (2 * c) (2 * d) =
      (d : ℝ) * (2 * Real.log lam) +
        Real.log (1 + (A (2 * d) / lam ^ (2 * d) - 1))
    have hpos : 0 < A (2 * d) := lt_of_lt_of_le (hp d) (hf d hd).1
    have harg : 1 + (A (2 * d) / lam ^ (2 * d) - 1) = A (2 * d) / lam ^ (2 * d) := by
      ring
    rw [hA d hd, harg, Real.log_div (ne_of_gt hpos) (ne_of_gt (hp d)), Real.log_pow]
    push_cast
    ring

theorem hypSeq3_doubleTailles {F : ℕ → ℕ → ℕ → ℕ → ℝ} (h : HypPairs F) :
    HypSeq3 (doubleTailles F) := by
  unfold HypPairs at h
  unfold HypSeq3
  intro a b c ha hb hc
  rcases h a b c ha hb hc with ⟨A, lam, hfa, hA⟩
  exact ⟨fun d => A (2 * d) / lam ^ (2 * d) - 1,
    2 * Real.log lam, repSeq3_of_faitsPairs hfa hA⟩

end Paire

open MeasureTheory ChaineHaar

theorem hypPairs_FHaar (β : ℝ) (hβ : 0 ≤ β) : Paire.HypPairs (Haar.FHaar β) := by
  intro a b c _ _ _
  let μ := Haar.mesTranche (2 * a) (2 * b) (2 * c)
  let k := Haar.noyauT β (2 * a) (2 * b) (2 * c)
  letI : IsProbabilityMeasure μ := by
    dsimp [μ, Haar.mesTranche]
    infer_instance
  have hk : Noyau.Borne k := Haar.noyauT_borne β (2 * a) (2 * b) (2 * c)
  have hsym := Haar.noyauT_symm β (2 * a) (2 * b) (2 * c)
  obtain ⟨φ, lam, hφ⟩ := Noyau.existe_estPropre μ (k := k)
    (Haar.noyauT_continu β (2 * a) (2 * b) (2 * c)) hsym
    (Haar.noyauT_pos β (2 * a) (2 * b) (2 * c))
  have hf := Noyau.faitsPairs_of_estPropre_un μ hk hsym hφ
  refine ⟨Noyau.cyc μ k, |lam|, ⟨hf.1, ?_⟩, ?_⟩
  · intro j hj
    rw [Noyau.cyc_pair μ hk hsym j (by omega),
      Noyau.cyc_pair μ hk hsym (j + 1) (by omega),
      Noyau.cyc_pair μ hk hsym (2 * j) (by omega)]
    exact hf.2 j hj
  · intro j _
    exact congrArg Real.log (Haar.ZHaar_cyc β (2 * a) (2 * b) (2 * c) (2 * j))

theorem graine_une_boite_trou_SU2Haar_pair_inconditionnel (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 1 ≤ n)
    (H_une_boite : Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) (A : ℕ → ℝ) (lam : ℝ) (hfa : Pair.FaitsPairs A lam)
    (hA : ∀ j : ℕ, 3 ≤ j → Haar.FHaar β (2 * N) (2 * N) (2 * N) (2 * j) = Real.log (A (2 * j))) :
    ∃ j : ℕ, 2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      A (2 * (2 ^ j * (16 * n))) / lam ^ (2 * (2 ^ j * (16 * n))) - 1 ≤ (43 / 46 : ℝ) ^ (2 ^ j) := by
  let F := Haar.FHaar β
  have hr : SeuilOptimal.RepSeq3 (ChaineHaar.Pair.doubleTailles F) N N N
      (fun j => A (2 * j) / lam ^ (2 * j) - 1) (2 * Real.log lam) :=
    ChaineHaar.Pair.repSeq3_of_faitsPairs hfa hA
  exact graine_une_boite_trou (Paire.doubleTailles F)
    (fun a b c d => Haar.FHaar_s12 β (2*a) (2*b) (2*c) (2*d))
    (fun a b c d => Haar.FHaar_s23 β (2*a) (2*b) (2*c) (2*d))
    (fun a b c d => Haar.FHaar_s34 β (2*a) (2*b) (2*c) (2*d))
    (Paire.hypSeq3_doubleTailles (hypPairs_FHaar β hβ)) n hn H_une_boite N hN _ _ hr

theorem trou_operateur_SU2Haar (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 1 ≤ n)
    (H_une_boite : Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ)
      (j : ℕ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      2 ^ j * (16 * n) ≤ N ∧ N < 2 ^ (j + 1) * (16 * n) ∧
      ∀ f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N)),
        ∫ y, φ y * (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche (2 * N) (2 * N) (2 * N)) = 0 →
        ‖((transfertL2 β N C hC0 hkb) ^ (2 ^ j * (16 * n))) f‖ ^ 2
          ≤ (43 / 46 : ℝ) ^ (2 ^ j) * ‖transfertL2 β N C hC0 hkb‖ ^ (2 * (2 ^ j * (16 * n)))
            * ‖f‖ ^ 2 := by
  have hk := Haar.noyauT_borne β (2 * N) (2 * N) (2 * N)
  have hsym := Haar.noyauT_symm β (2 * N) (2 * N) (2 * N)
  obtain ⟨C, hC0, hkb, φ, c, hφ, hnorm⟩ :=
    existe_estPropre_norme (Haar.mesTranche (2 * N) (2 * N) (2 * N))
      (Haar.noyauT_continu β (2 * N) (2 * N) (2 * N)) hsym
      (Haar.noyauT_pos β (2 * N) (2 * N) (2 * N))
  have hfa := faitsPairs_cyc_of_estPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N)) hk hsym hφ
  have hA : ∀ i : ℕ, 3 ≤ i → Haar.FHaar β (2 * N) (2 * N) (2 * N) (2 * i)
      = Real.log (Noyau.cyc (Haar.mesTranche (2 * N) (2 * N) (2 * N))
          (Haar.noyauT β (2 * N) (2 * N) (2 * N)) (2 * i)) :=
    fun i _ => congrArg Real.log (Haar.ZHaar_cyc β (2 * N) (2 * N) (2 * N) (2 * i))
  obtain ⟨j, hj1, hj2, hexc⟩ :=
    graine_une_boite_trou_SU2Haar_pair_inconditionnel β hβ n hn H_une_boite N hN _ _ hfa hA
  have hnorm' : |c| = ‖transfertL2 β N C hC0 hkb‖ := hnorm
  refine ⟨C, hC0, hkb, φ, c, j, hφ, hnorm', hj1, hj2, fun f hf0 => ?_⟩
  have hD : 1 ≤ 2 ^ j * (16 * n) :=
    Nat.one_le_iff_ne_zero.mpr (mul_ne_zero (pow_ne_zero j two_ne_zero) (by omega))
  have h := borne_operateur_orthogonal (Haar.mesTranche (2 * N) (2 * N) (2 * N)) hk hsym
    (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β (2 * N) (2 * N) (2 * N))) hC0 hkb hφ hD
    hexc f hf0
  rw [← hnorm']
  exact h

/-- R10. Écart entre la valeur propre dominante `c` (`|c| = ‖K‖`) et toute valeur propre dont un
vecteur propre est orthogonal à `φ` : `|λ| ≤ (43/46)^(1/(32 n)) · ‖K‖`, pour tout `N ≥ 16 n`. -/
theorem ecart_valeurs_propres_SU2Haar (β : ℝ) (hβ : 0 ≤ β) (n : ℕ) (hn : 1 ≤ n)
    (H_une_boite : Q (Haar.FHaar β) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * n) ≤ 1 / 46)
    (N : ℕ) (hN : 16 * n ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      ∀ (f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N))) (lam : ℝ), f ≠ 0 →
        transfertL2 β N C hC0 hkb f = lam • f →
        ∫ y, φ y * (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche (2 * N) (2 * N) (2 * N)) = 0 →
        |lam| ≤ (43 / 46 : ℝ) ^ ((1 : ℝ) / (32 * (n : ℝ))) * ‖transfertL2 β N C hC0 hkb‖ := by
  obtain ⟨C, hC0, hkb, φ, c, j, hφ, hnorm, -, -, hb⟩ :=
    trou_operateur_SU2Haar β hβ n hn H_une_boite N hN
  refine ⟨C, hC0, hkb, φ, c, hφ, hnorm, fun f lam hf0 hfl hf => ?_⟩
  exact racine_par_pas (abs_nonneg lam) (norm_nonneg _) (by norm_num) (by omega)
    (valeur_propre_le_of_borne (transfertL2 β N C hC0 hkb) hf0 hfl (hb f hf))

theorem trou_operateur_SU2Haar_8 (β : ℝ) (hβ : 0 ≤ β)
    (H_une_boite : Q (Haar.FHaar β) 8 8 8 4 ≤ 1 / 46)
    (N : ℕ) (hN : 32 ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ)
      (j : ℕ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      2 ^ j * (32) ≤ N ∧ N < 2 ^ (j + 1) * (32) ∧
      ∀ f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N)),
        ∫ y, φ y * (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche (2 * N) (2 * N) (2 * N)) = 0 →
        ‖((transfertL2 β N C hC0 hkb) ^ (2 ^ j * (32))) f‖ ^ 2
          ≤ (43 / 46 : ℝ) ^ (2 ^ j) * ‖transfertL2 β N C hC0 hkb‖ ^ (2 * (2 ^ j * (32)))
            * ‖f‖ ^ 2 := by
  exact trou_operateur_SU2Haar β hβ 2 (by decide) H_une_boite N hN

theorem ecart_valeurs_propres_SU2Haar_8 (β : ℝ) (hβ : 0 ≤ β)
    (H_une_boite : Q (Haar.FHaar β) 8 8 8 4 ≤ 1 / 46)
    (N : ℕ) (hN : 32 ≤ N) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2 * N) (2 * N) (2 * N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) (c : ℝ),
      Noyau.EstPropre (Haar.mesTranche (2 * N) (2 * N) (2 * N))
        (Haar.noyauT β (2 * N) (2 * N) (2 * N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      ∀ (f : Lp ℝ 2 (Haar.mesTranche (2 * N) (2 * N) (2 * N))) (lam : ℝ), f ≠ 0 →
        transfertL2 β N C hC0 hkb f = lam • f →
        ∫ y, φ y * (f : (BoiteWilson.Lien3 (2 * N) (2 * N) (2 * N) → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche (2 * N) (2 * N) (2 * N)) = 0 →
        |lam| ≤ (43 / 46 : ℝ) ^ ((1 : ℝ) / 64) * ‖transfertL2 β N C hC0 hkb‖ := by
  rw [show (64 : ℝ) = 32 * ((2 : ℕ) : ℝ) by norm_num]
  exact ecart_valeurs_propres_SU2Haar β hβ 2 (by decide) H_une_boite N hN

end DureesCourtes
end










/- Orthogonal splitting, with the same remainder kernel for all times. ATTRIBUTION: the statement of `scission_hs_commune` corresponds to `hs_iter_decomp` of `MassGap/KernelPower.lean` (Sessford, Apache-2.0); the proof is another one. -/
noncomputable section
namespace ChaineHaar.Noyau
open MeasureTheory
variable {X : Type*} [MeasurableSpace X]

set_option maxHeartbeats 1000000 in
theorem scission_hs_commune (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Borne k) (hsym : ∀ x y, k x y = k y x) {φ : X → ℝ} {c : ℝ}
    (hφ : EstPropre μ k φ c) :
    ∃ r : X → X → ℝ, Borne r ∧ (∀ x y, r x y = r y x) ∧
      ∀ i : ℕ, hs μ (iter μ k i) = |c| ^ (2 * (i+1)) + hs μ (iter μ r i) := by
  rcases hφ with ⟨hmφ, hbφ, hnorm, hc, heig, hQ⟩
  have hφ' : AuxCtl φ := AuxCtl.of_bound hmφ hbφ
  have hk' := aux_of_borne hk
  let p : X → X → ℝ := fun x z => φ x * φ z
  let r : X → X → ℝ := fun x z => k x z - c * p x z
  let v : X → X → ℝ := fun x _ => φ x
  have hp : AuxCtl (Function.uncurry p) :=
    (hφ'.comp measurable_fst).mul (hφ'.comp measurable_snd)
  have hpScale (d : ℝ) : AuxCtl (Function.uncurry (fun u w => d * p u w)) :=
    hp.scale d
  have hr : AuxCtl (Function.uncurry r) := hk'.sub (hp.scale c)
  have hv : AuxCtl (Function.uncurry v) := hφ'.comp measurable_fst
  have hkr₀ : k = fun x z => c * p x z + r x z := by
    funext x z
    change k x z = c * p x z + (k x z - c * p x z)
    ring
  have hrsym (x z : X) : r x z = r z x := by
    dsimp only [r, p]
    rw [hsym x z]
    ring
  have hz (x : X) : (∫ y, r x y * φ y ∂μ) = 0 := by
    have b₁ : AuxCtl (fun y => k x y * φ y) := (hk'.cutLeft x).mul hφ'
    have b₂ : AuxCtl (fun y => (c * φ x) * φ y ^ 2) := hφ'.sq.scale (c * φ x)
    calc
      (∫ y, r x y * φ y ∂μ) =
          ∫ y, k x y * φ y - (c * φ x) * φ y ^ 2 ∂μ := by
        apply integral_congr_ae
        exact Filter.Eventually.of_forall (fun y => by dsimp only [r, p]; ring)
      _ = (∫ y, k x y * φ y ∂μ) - (∫ y, (c * φ x) * φ y ^ 2 ∂μ) :=
        integral_sub (b₁.integrable μ) (b₂.integrable μ)
      _ = 0 := by
        rw [aux_integral_const_mul μ (c * φ x) (fun y => φ y ^ 2),
          heig x, hnorm, mul_one, sub_self]
  have hpr : conv μ p r = fun _ _ => 0 := by
    funext x z
    calc
      conv μ p r x z = ∫ y, φ x * (r z y * φ y) ∂μ := by
        unfold conv
        apply integral_congr_ae
        refine Filter.Eventually.of_forall (fun y => ?_)
        change (φ x * φ y) * r y z = φ x * (r z y * φ y)
        rw [hrsym y z]
        ring
      _ = 0 := by
        rw [aux_integral_const_mul μ (φ x) (fun y => r z y * φ y), hz z, mul_zero]
  have hrv : conv μ r v = fun _ _ => 0 := by
    funext x z
    exact hz x
  have hleft (i : ℕ) : conv μ p (iter μ r i) = fun _ _ => 0 := by
    cases i with
    | zero => exact hpr
    | succ i =>
        change conv μ p (conv μ r (iter μ r i)) = (fun _ _ => 0)
        rw [← aux_conv_assoc μ hp hr (aux_iter μ hr i), hpr]
        funext x z
        simp [conv]
  have hright (i : ℕ) : conv μ (iter μ r i) v = fun _ _ => 0 := by
    induction i with
    | zero => exact hrv
    | succ i ih =>
        change conv μ (conv μ r (iter μ r i)) v = (fun _ _ => 0)
        rw [aux_conv_assoc μ hr (aux_iter μ hr i) hv, ih]
        funext x z
        simp [conv]
  have hkp (x z : X) : conv μ k p x z = c * p x z := by
    calc
      conv μ k p x z = ∫ y, (k x y * φ y) * φ z ∂μ := by
        simp only [conv, p, mul_assoc]
      _ = c * p x z := by
        rw [aux_integral_mul_const μ (φ z) (fun y => k x y * φ y), heig x]
        simp only [p, mul_assoc]
  have hdecomp (i : ℕ) :
      iter μ k i = fun x z => c ^ (i + 1) * p x z + iter μ r i x z := by
    induction i with
    | zero => simpa only [iter, Nat.zero_add, pow_one] using hkr₀
    | succ i ih =>
        funext x z
        have hi := aux_iter μ hr i
        have hkr : conv μ k (iter μ r i) x z = conv μ r (iter μ r i) x z := by
          calc
            conv μ k (iter μ r i) x z =
                conv μ (fun u w => c * p u w + r u w) (iter μ r i) x z :=
              congrArg (fun a => conv μ a (iter μ r i) x z) hkr₀
            _ = conv μ (fun u w => c * p u w) (iter μ r i) x z +
                conv μ r (iter μ r i) x z :=
              aux_conv_add_left μ (a := fun u w => c * p u w) (hpScale c) hr hi x z
            _ = _ := by
              rw [aux_conv_scale_left μ c p (iter μ r i) x z, hleft i]
              simp only [mul_zero, zero_add]
        change conv μ k (iter μ k i) x z =
          c ^ ((i + 1) + 1) * p x z + conv μ r (iter μ r i) x z
        rw [ih, aux_conv_add_right μ (b := fun u w => c ^ (i + 1) * p u w)
          hk' (hpScale (c ^ (i + 1))) hi x z,
          aux_conv_scale_right μ (c ^ (i + 1)) k p x z, hkp x z, hkr, pow_succ c (i + 1)]
        ring
  have hsplit (i : ℕ) : hs μ (iter μ k i) = c ^ (2 * (i + 1)) + hs μ (iter μ r i) := by
    have horth (x : X) : (∫ z, iter μ r i x z * φ z ∂μ) = 0 :=
      congrFun (congrFun (hright i) x) x
    have hd (x z : X) :
        iter μ k i x z = c ^ (i + 1) * (φ x * φ z) + iter μ r i x z :=
      congrFun (congrFun (hdecomp i) x) z
    calc
      hs μ (iter μ k i) = (c ^ (i + 1)) ^ 2 + hs μ (iter μ r i) :=
        aux_hs_split μ (aux_iter μ hr i) hφ' hnorm horth hd
      _ = _ := by rw [← pow_mul, Nat.mul_comm (i + 1) 2]
  have habs₂ : |c| ^ 2 = c ^ 2 := by
    calc
      |c| ^ 2 = |c * c| := by rw [abs_mul, pow_two]
      _ = c ^ 2 := by rw [abs_of_nonneg (mul_self_nonneg c), pow_two]
  have habs (n : ℕ) : |c| ^ (2 * n) = c ^ (2 * n) := by
    simp only [pow_mul, habs₂]
  refine ⟨r, aux_to_borne hr, hrsym, ?_⟩
  intro i
  rw [habs]
  exact hsplit i

end ChaineHaar.Noyau
end

/-! Convention: `iter μ k i` is the kernel of the power `i+1`. -/

noncomputable section

namespace ChaineHaar.Noyau

open MeasureTheory

variable {X : Type*} [MeasurableSpace X]
/- ATTRIBUTION: statement of `iter_symm` of `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0), modified. -/
private theorem milieux_iter_symm (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (i : ℕ) :
    ∀ x z, iter μ k i x z = iter μ k i z x := by
  induction i with
  | zero => exact hsym
  | succ i ih =>
    intro x z
    have hcomm : iter μ k (i + 1) = conv μ (iter μ k i) k := by
      simpa only [Nat.add_zero, iter] using aux_iter_mul μ (aux_of_borne hk) i 0
    change (∫ y, k x y * iter μ k i y z ∂μ) = iter μ k (i + 1) z x
    rw [hcomm]
    change (∫ y, k x y * iter μ k i y z ∂μ) =
      ∫ y, iter μ k i z y * k y x ∂μ
    apply integral_congr_ae
    refine Filter.Eventually.of_forall fun y => ?_
    change k x y * iter μ k i y z = iter μ k i z y * k y x
    rw [hsym x y, ih y z]
    exact mul_comm _ _

private theorem milieux_produit_diagonal (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (i j : ℕ) :
    (∫ x, ∫ z, iter μ k i x z * iter μ k j x z ∂μ ∂μ) =
      ∫ x, iter μ k (i + j + 1) x x ∂μ := by
  rw [aux_iter_mul μ (aux_of_borne hk) i j]
  unfold conv
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun x => ?_
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun z => ?_
  change iter μ k i x z * iter μ k j x z = iter μ k i x z * iter μ k j z x
  rw [milieux_iter_symm μ hk hsym j z x]

/-- Log-convexité des normes de Hilbert–Schmidt au carré des puissances entières. -/
theorem hs_iter_milieu (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (i j n : ℕ) (hn : i + j = 2 * n) :
    hs μ (iter μ k n) ^ 2 ≤ hs μ (iter μ k i) * hs μ (iter μ k j) := by
  let f : X × X → ℝ := Function.uncurry (iter μ k i)
  let g : X × X → ℝ := Function.uncurry (iter μ k j)
  have hf : AuxCtl f := aux_iter μ (aux_of_borne hk) i
  have hg : AuxCtl g := aux_iter μ (aux_of_borne hk) j
  have hcs := aux_cs (μ.prod μ) hf hg
  rw [integral_prod (fun p => f p * g p) ((hf.mul hg).integrable (μ.prod μ)),
    integral_prod (fun p => f p ^ 2) (hf.sq.integrable (μ.prod μ)),
    integral_prod (fun p => g p ^ 2) (hg.sq.integrable (μ.prod μ))] at hcs
  change (∫ x, ∫ z, iter μ k i x z * iter μ k j x z ∂μ ∂μ) ^ 2 ≤
    hs μ (iter μ k i) * hs μ (iter μ k j) at hcs
  have he : i + j + 1 = n + n + 1 := by omega
  have hm : (∫ x, ∫ z, iter μ k i x z * iter μ k j x z ∂μ ∂μ) = hs μ (iter μ k n) := by
    calc
      _ = ∫ x, iter μ k (i + j + 1) x x ∂μ := milieux_produit_diagonal μ hk hsym i j
      _ = ∫ x, iter μ k (n + n + 1) x x ∂μ := by rw [he]
      _ = ∫ x, ∫ z, iter μ k n x z * iter μ k n x z ∂μ ∂μ :=
        (milieux_produit_diagonal μ hk hsym n n).symm
      _ = _ := by simp only [hs, pow_two]
  rw [hm] at hcs
  exact hcs

private theorem hs_iter_milieu_normalise (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x)
    (a : ℝ) (ha : 0 < a) (i j n : ℕ) (hn : i + j = 2 * n) :
    (hs μ (iter μ k n) / a ^ (2 * (n + 1))) ^ 2 ≤
      (hs μ (iter μ k i) / a ^ (2 * (i + 1))) * (hs μ (iter μ k j) / a ^ (2 * (j + 1))) := by
  have he : (a ^ (2 * (n + 1))) ^ 2 = a ^ (2 * (i + 1)) * a ^ (2 * (j + 1)) := by
    rw [← pow_mul, ← pow_add]
    congr 1
    omega
  rw [div_pow, div_mul_div_comm, he]
  exact div_le_div_of_nonneg_right (hs_iter_milieu μ hk hsym i j n hn) (by positivity)

/-- Les trois milieux aux temps pairs 6, 8 et 12 pour le même noyau normalisé par `a`. -/
theorem hs_iter_milieux_pairs (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (a : ℝ) (ha : 0 < a) :
    let r (j : ℕ) := hs μ (iter μ k (j - 1)) / a ^ (2 * j)
    r 3 ^ 2 ≤ r 2 * r 4 ∧ r 4 ^ 2 ≤ r 2 * r 6 ∧ r 6 ^ 2 ≤ r 4 * r 8 := by
  dsimp only
  exact ⟨hs_iter_milieu_normalise μ hk hsym a ha 1 3 2 (by decide),
    hs_iter_milieu_normalise μ hk hsym a ha 1 5 3 (by decide),
    hs_iter_milieu_normalise μ hk hsym a ha 3 7 5 (by decide)⟩

end ChaineHaar.Noyau

end


/- Les durées physiques sont 2*j. Les moments ci-dessous ont le même noyau résiduel
   et la même normalisation dominante, y compris pour la durée chaude 4. -/
noncomputable section
namespace ChaineHaar.Noyau
open MeasureTheory
/- ATTRIBUTION: after `excited` of `MassGap/KernelPower.lean` (Sessford, Apache-2.0), modified: the eigenvalue and the remainder kernel are arguments. -/
def momentResiduel {X : Type*} [MeasurableSpace X] (μ : Measure X)
    (r : X → X → ℝ) (lam : ℝ) (j : ℕ) : ℝ :=
  hs μ (iter μ r (j - 1)) / lam ^ (2 * j)

end ChaineHaar.Noyau

end

/-! The time attached to the ratio `momentResiduel μ r lam j` is `2*j`. -/

noncomputable section

namespace ChaineHaar.Noyau

open MeasureTheory

variable {X : Type*} [MeasurableSpace X]

/-- Milieu des rapports résiduels, avec des indices en demi-durées. -/
theorem momentResiduel_milieu (μ : Measure X) [IsProbabilityMeasure μ]
    {r : X → X → ℝ} (hr : Borne r) (hsym : ∀ x y, r x y = r y x)
    (lam : ℝ) (hlam : 0 < lam) (i j n : ℕ) (hi : 1 ≤ i) (hj : 1 ≤ j) (hn : 1 ≤ n)
    (hij : i + j = 2 * n) :
    momentResiduel μ r lam n ^ 2 ≤ momentResiduel μ r lam i * momentResiduel μ r lam j := by
  have hindex : (i - 1) + (j - 1) = 2 * (n - 1) := by omega
  have hi' : i - 1 + 1 = i := by omega
  have hj' : j - 1 + 1 = j := by omega
  have hn' : n - 1 + 1 = n := by omega
  simpa only [momentResiduel, hi', hj', hn'] using
    hs_iter_milieu_normalise μ hr hsym lam hlam (i - 1) (j - 1) (n - 1) hindex

/-- Carré du rapport résiduel par convolution du même noyau. -/
theorem momentResiduel_double_le (μ : Measure X) [IsProbabilityMeasure μ]
    {r : X → X → ℝ} (hr : Borne r) (lam : ℝ) (hlam : 0 < lam) (j : ℕ) (hj : 1 ≤ j) :
    momentResiduel μ r lam (2 * j) ≤ momentResiduel μ r lam j ^ 2 := by
  have hindex : (j - 1) + (j - 1) + 1 = 2 * j - 1 := by omega
  have hconv : iter μ r (2 * j - 1) = conv μ (iter μ r (j - 1)) (iter μ r (j - 1)) := by
    rw [← hindex]
    exact aux_iter_mul μ (aux_of_borne hr) (j - 1) (j - 1)
  have hji : Borne (iter μ r (j - 1)) := aux_to_borne (aux_iter μ (aux_of_borne hr) (j - 1))
  have hsq : hs μ (iter μ r (2 * j - 1)) ≤ hs μ (iter μ r (j - 1)) ^ 2 := by
    rw [hconv, pow_two]
    exact hs_conv_le_mul μ hji hji
  have hpow : (lam ^ (2 * j)) ^ 2 = lam ^ (2 * (2 * j)) := by
    rw [← pow_mul]
    congr 1
    omega
  unfold momentResiduel
  rw [div_pow, hpow]
  exact div_le_div_of_nonneg_right hsq (pow_nonneg hlam.le _)

end ChaineHaar.Noyau
end

noncomputable section
namespace AxePair

abbrev Table := ℕ → ℕ → ℕ → ℕ → ℝ
structure Profil (F : ℕ → ℝ) (R : ℕ → ℝ) : Prop where
  nn : ∀ i, 1 ≤ i → 0 ≤ R i
  mono : ∀ i j, 1 ≤ i → i ≤ j → R j ≤ R i
  carre : ∀ i, 1 ≤ i → R (2*i) ≤ (R i)^2
  milieu : ∀ i j k, 1 ≤ i → 1 ≤ j → 1 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j
  forme : ∃ a : ℝ, ∀ i, 1 ≤ i → F i = (i:ℝ) * a + Real.log (1 + R i)

structure Boite (F : Table) (R : Table) : Prop where
  courbe : ∀ a b c, Profil (F a b c) (R a b c)
  perm : ∀ a b c d, F a b c d = F b c a d
  derniere : ∀ a b c d, F a b c d = F a b d c

end AxePair
end

noncomputable section
namespace ChaineHaar.Haar
open MeasureTheory SeuilOptimal BoiteWilson
theorem profil_pair (β : ℝ) (a b c : ℕ) :
    ∃ R, AxePair.Profil (fun j => FHaar β a b c (2*j)) R := by
  let μ := mesTranche a b c
  let k := noyauT β a b c
  letI : IsProbabilityMeasure μ := by dsimp [μ, mesTranche]; infer_instance
  have hk : Noyau.Borne k := noyauT_borne β a b c
  have hsym := noyauT_symm β a b c
  obtain ⟨φ, e, he⟩ := Noyau.existe_estPropre μ (k := k)
    (noyauT_continu β a b c) hsym (noyauT_pos β a b c)
  have hf := Noyau.faitsPairs_of_estPropre_un μ hk hsym he
  obtain ⟨r, hr, hrsym, hsplit⟩ := Noyau.scission_hs_commune μ hk hsym he
  let lam := |e|
  have hl : 0 < lam := hf.1
  let R := Noyau.momentResiduel μ r lam
  let Z (j : ℕ) := ZHaar β a b c (2*j)
  have hcyc (j : ℕ) (hj : 1 ≤ j) : Z j = Noyau.hs μ (Noyau.iter μ k (j-1)) :=
    (ZHaar_cyc β a b c (2*j)).trans (Noyau.cyc_pair μ hk hsym j hj)
  have hn (j : ℕ) : 0 ≤ R j := by
    apply div_nonneg _ (pow_nonneg hl.le _)
    exact integral_nonneg (fun x => integral_nonneg (fun y => sq_nonneg _))
  have hz (j : ℕ) (hj : 1 ≤ j) : Z j = lam^(2*j) * (1 + R j) := by
    rw [hcyc j hj, hsplit, show j-1+1 = j by omega]
    change lam^(2*j) + _ = lam^(2*j) *
      (1 + Noyau.hs μ (Noyau.iter μ r (j-1)) / lam^(2*j))
    field_simp [hl.ne']
  have hstep (j : ℕ) (hj : 1 ≤ j) : Z (j+1) ≤ lam^2 * Z j := by
    rw [hcyc (j+1) (by omega), hcyc j hj]
    exact (hf.2 j hj).2.1

  refine ⟨R, fun j _ => hn j, ?_, ?_, ?_, 2 * Real.log lam, ?_⟩
  · intro i j hi hij
    induction j, hij using Nat.le_induction with
    | base => exact le_rfl
    | succ j hj ih =>
      apply le_trans _ ih
      have h := hstep j (by omega)
      rw [hz (j+1) (by omega), hz j (by omega), show 2*(j+1) = 2+2*j by omega,
          pow_add, ← mul_assoc] at h
      have he := le_of_mul_le_mul_left h (show (0:ℝ) < lam^2 * lam^(2*j) by positivity)
      linarith
  · exact Noyau.momentResiduel_double_le μ hr lam hl
  · exact Noyau.momentResiduel_milieu μ hr hrsym lam hl
  · intro j hj
    have hp : 0 < 1 + R j := by linarith [hn j]
    change Real.log (Z j) = _
    rw [hz j hj, Real.log_mul (by positivity) hp.ne', Real.log_pow]
    push_cast
    ring

theorem boite_paire (β : ℝ) :
    ∃ R, AxePair.Boite (ChaineHaar.Pair.doubleTailles (FHaar β)) R := by
  choose r hr using profil_pair β
  refine ⟨(fun a b c => r (2*a) (2*b) (2*c)), (fun a b c => hr (2*a) (2*b) (2*c)), ?_, ?_⟩
  · intro a b c d
    unfold Pair.doubleTailles
    rw [FHaar_s12 β (2*a) (2*b) (2*c) (2*d), FHaar_s23 β (2*b) (2*a) (2*c) (2*d)]
  · intro a b c d
    exact FHaar_s34 β (2*a) (2*b) (2*c) (2*d)

end ChaineHaar.Haar
end

end Module_Commun

end D4
