import YM.Copies.L7.Vide.CheckVide
import YM.Copies.L7.Vide.Vides

/-!
# The four flat fields of the box, and the form of a field in the Landau gauge

* `vacuum_of_critical`: a critical field of small action is gauge equivalent to one of the four flat fields.
* `good_of_small`: a field of small action has a small representative in the Landau gauge.
* `rel_of_form`, `form_of_rel`: the form of the statement and the relative field.
* `phi_le`: one half of the uniqueness.
-/

set_option linter.unusedSectionVars false

open Quaternion Finset

noncomputable section

namespace IsolatedVacuum

variable {N n₃ n₄ : ℕ} [NeZero N] [NeZero n₃] [NeZero n₄]

/-! ### The four flat fields -/

/-- The flat field as data on a finite commutative group. -/
def vac (z₃ z₄ : ℤˣ) : Vide.Data (Site N n₃ n₄) := data 0 (vacuum z₃ z₄) (vacuum_su2 z₃ z₄)

lemma vac_e (z₃ z₄ : ℤˣ) : (vac z₃ z₄ : Vide.Data (Site N n₃ n₄)).e = step := rfl

lemma vac_flat (z₃ z₄ : ℤˣ) : (vac z₃ z₄ : Vide.Data (Site N n₃ n₄)).Flat :=
  fun _ _ hij x => vacuum_flat z₃ z₄ hij x

lemma vac_closed (z₃ z₄ : ℤˣ) (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) :
    (vac z₃ z₄ : Vide.Data (Site N n₃ n₄)).Closed N n₃ n₄ := closed 0 _ _ h₃ h₄

/-- The holonomy at `0` of a field which is `1` on a line except at the seam. -/
lemma T_line {G : Type*} [AddCommGroup G] (D : Vide.Data G) (i : Fin 4) (n : ℕ) [NeZero n]
    (q : ℍ[ℝ]) (h : ∀ m : ℕ, D.U (m • D.e i) i = if (m : ZMod n) = -1 then q else 1) :
    D.T i n 0 = q := by
  have aux : ∀ m, m < n → D.T i m 0 = 1 := by
    intro m
    induction m with
    | zero => intro _; rfl
    | succ m ih =>
      intro hm
      have hne : (m : ZMod n) ≠ -1 := by
        intro he
        have h1 : ((m + 1 : ℕ) : ZMod n) = 0 := by push_cast; rw [he]; simp
        have h2 := Nat.le_of_dvd (Nat.succ_pos m) ((ZMod.natCast_eq_zero_iff _ _).1 h1)
        omega
      rw [Vide.Data.T, ih (by omega), zero_add, h, if_neg hne, one_mul]
  obtain ⟨k, hk⟩ : ∃ k, n = k + 1 := ⟨n - 1, by have := NeZero.pos n; omega⟩
  subst hk
  have he : ((k : ℕ) : ZMod (k + 1)) = -1 := by
    have h1 : ((k + 1 : ℕ) : ZMod (k + 1)) = 0 := ZMod.natCast_self _
    push_cast at h1
    exact eq_neg_of_add_eq_zero_left h1
  rw [Vide.Data.T, aux k (by omega), zero_add, h, if_pos he, one_mul]

lemma vac_T0 (z₃ z₄ : ℤˣ) : (vac z₃ z₄ : Vide.Data (Site N n₃ n₄)).T 0 N 0 = Vide.qI :=
  T_line _ 0 N _ fun m => by simp [vac, data, vacuum, step, Vide.qI]

lemma vac_T1 (z₃ z₄ : ℤˣ) : (vac z₃ z₄ : Vide.Data (Site N n₃ n₄)).T 1 N 0 = Vide.qJ :=
  T_line _ 1 N _ fun m => by simp [vac, data, vacuum, step, Vide.qJ]

lemma vac_T2 (z₃ z₄ : ℤˣ) :
    (vac z₃ z₄ : Vide.Data (Site N n₃ n₄)).T 2 n₃ 0 = ((z₃ : ℤ) : ℍ[ℝ]) :=
  T_line _ 2 n₃ _ fun m => by simp [vac, data, vacuum, step]

lemma vac_T3 (z₃ z₄ : ℤˣ) :
    (vac z₃ z₄ : Vide.Data (Site N n₃ n₄)).T 3 n₄ 0 = ((z₄ : ℤ) : ℍ[ℝ]) :=
  T_line _ 3 n₄ _ fun m => by simp [vac, data, vacuum, step]

/-! ### Coordinates of the box -/

/-- The sides of the box. -/
def side (N n₃ n₄ : ℕ) : Fin 4 → ℕ
  | 0 => N
  | 1 => N
  | 2 => n₃
  | 3 => n₄

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
/-- The coordinates of a site. -/
def coord : (i : Fin 4) → Site N n₃ n₄ →+ ZMod (side N n₃ n₄ i)
  | 0 => AddMonoidHom.fst _ _
  | 1 => (AddMonoidHom.fst _ _).comp (AddMonoidHom.snd _ _)
  | 2 => (AddMonoidHom.fst _ _).comp ((AddMonoidHom.snd _ _).comp (AddMonoidHom.snd _ _))
  | 3 => (AddMonoidHom.snd _ _).comp ((AddMonoidHom.snd _ _).comp (AddMonoidHom.snd _ _))

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma coord_one (i : Fin 4) : coord i (step i : Site N n₃ n₄) = 1 := by
  fin_cases i <;> rfl

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma coord_zero (i j : Fin 4) (h : i ≠ j) : coord i (step j : Site N n₃ n₄) = 0 := by
  fin_cases i <;> fin_cases j <;> first | exact absurd rfl h | rfl

/-- The steps generate the box. -/
lemma generate (p : Site N n₃ n₄ → Prop) (h0 : p 0) (h : ∀ x i, p x → p (x + step i))
    (x : Site N n₃ n₄) : p x := by
  have h2 : ∀ (i : Fin 4) (m : ℕ) (y : Site N n₃ n₄), p y → p (y + m • step i) := by
    intro i m
    induction m with
    | zero => intro y hy; simpa using hy
    | succ m ih => intro y hy; rw [succ_nsmul, ← add_assoc]; exact h _ i (ih y hy)
  have e : x = 0 + x.1.val • step 0 + x.2.1.val • step 1 + x.2.2.1.val • step 2 +
      x.2.2.2.val • step 3 := by
    obtain ⟨a, b, c, d⟩ := x
    simp [step]
  rw [e]
  exact h2 3 _ _ (h2 2 _ _ (h2 1 _ _ (h2 0 _ _ h0)))

/-! ### A critical field of small action is gauge equivalent to one of the four flat fields -/

lemma vacuum_of_critical (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) (U : Field N n₃ n₄) (hU : IsSU2 U)
    (hS : Vide.act (step : Fin 4 → Site N n₃ n₄) (fun i j x => fluxSign 0 x i j) U ≤ 1 / 10 ^ 5)
    (hc : ∀ ξ : Field N n₃ n₄, (∀ x i, (ξ x i).re = 0) →
      deriv (fun t : ℝ => Vide.act (step : Fin 4 → Site N n₃ n₄) (fun i j x => fluxSign 0 x i j)
        (fun x i => NormedSpace.exp (t • ξ x i) * U x i)) 0 = 0) :
    ∃ (z : ℤˣ × ℤˣ) (g : Site N n₃ n₄ → ℍ[ℝ]), (∀ x, ‖g x‖ = 1) ∧
      ∀ i x, (vac z.1 z.2).rel g U i x = 1 := by
  have C := closed 0 U hU h₃ h₄
  have hS' : (data 0 U hU).S ≤ 1 / 10 ^ 4 := by
    rw [Vide.Data.S_eq_act]
    exact hS.trans (by norm_num)
  have hD : (data 0 U hU).DivFree := Vide.Data.divFree_of_critical hc
  have hF : (data 0 U hU).Flat := fun i j hij x => Vide.Data.P_eq_one C hD hS' hij x
  -- the holonomies at `0`
  have s03 : ∀ x, (data 0 U hU).sgn 0 3 N n₄ x = 1 := by
    intro x
    refine prod_eq_one fun l _ => prod_eq_one fun r _ => ?_
    simp [data, fluxSign]
  have s13 : ∀ x, (data 0 U hU).sgn 1 3 N n₄ x = 1 := by
    intro x
    refine prod_eq_one fun l _ => prod_eq_one fun r _ => ?_
    simp [data, fluxSign]
  have h01 := Vide.Data.holonomy_flat (hF 0 1 (by decide)) C.per0 C.per1 0
  have h02 := Vide.Data.holonomy_flat (hF 0 2 (by decide)) C.per0 C.per2 0
  have h12 := Vide.Data.holonomy_flat (hF 1 2 (by decide)) C.per1 C.per2 0
  have h03 := Vide.Data.holonomy_flat (hF 0 3 (by decide)) C.per0 C.per3 0
  have h13 := Vide.Data.holonomy_flat (hF 1 3 (by decide)) C.per1 C.per3 0
  rw [C.sgn01, neg_one_smul] at h01
  rw [C.sgn02, one_smul] at h02
  rw [C.sgn12, one_smul] at h12
  rw [s03, one_smul] at h03
  rw [s13, one_smul] at h13
  have na := (data 0 U hU).norm_T 0 N 0
  have nb := (data 0 U hU).norm_T 1 N 0
  have sign_of : ∀ c : ℍ[ℝ], c = 1 ∨ c = -1 → ∃ z : ℤˣ, c = ((z : ℤ) : ℍ[ℝ]) := by
    rintro c (h | h)
    · exact ⟨1, by rw [h]; simp⟩
    · exact ⟨-1, by rw [h]; simp⟩
  obtain ⟨z₃, hz₃⟩ := sign_of _ (Vide.real_of_comm na nb h01 ((data 0 U hU).norm_T 2 n₃ 0) h02 h12)
  obtain ⟨z₄, hz₄⟩ := sign_of _ (Vide.real_of_comm na nb h01 ((data 0 U hU).norm_T 3 n₄ 0) h03 h13)
  obtain ⟨u, hu, hI, hJ⟩ := Vide.exists_conj na nb h01
  have V := vac_closed (N := N) (n₃ := n₃) (n₄ := n₄) z₃ z₄ h₃ h₄
  obtain ⟨g, hg, h1⟩ := Vide.Data.flat_equiv (A := vac z₃ z₄) (C := data 0 U hU)
    (vac_flat z₃ z₄) hF rfl rfl (n := side N n₃ n₄)
    (by
      intro i
      fin_cases i
      · exact NeZero.pos N
      · exact NeZero.pos N
      · exact NeZero.pos n₃
      · exact NeZero.pos n₄)
    (by
      intro i
      fin_cases i
      · exact V.per0
      · exact V.per1
      · exact V.per2
      · exact V.per3)
    coord coord_one coord_zero generate hu
    (by
      intro i
      fin_cases i
      · change (vac z₃ z₄).T 0 N 0 * u = u * (data 0 U hU).T 0 N 0
        rw [vac_T0]; exact hI
      · change (vac z₃ z₄).T 1 N 0 * u = u * (data 0 U hU).T 1 N 0
        rw [vac_T1]; exact hJ
      · change (vac z₃ z₄).T 2 n₃ 0 * u = u * (data 0 U hU).T 2 n₃ 0
        rw [vac_T2, hz₃]; exact Int.cast_comm _ _
      · change (vac z₃ z₄).T 3 n₄ 0 * u = u * (data 0 U hU).T 3 n₄ 0
        rw [vac_T3, hz₄]; exact Int.cast_comm _ _)
  exact ⟨(z₃, z₄), g, hg, h1⟩

/-- Every field of small action has a small representative in the Landau gauge. -/
lemma good_of_small (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) (U : Field N n₃ n₄) (hU : IsSU2 U)
    (hS : action 0 U ≤ 1 / 10 ^ 5) : ∃ z : ℤˣ × ℤˣ, (vac z.1 z.2).Good U := by
  rw [action_eq] at hS
  exact Vide.Data.landau_exists (B := fun z : ℤˣ × ℤˣ => vac z.1 z.2) (fun _ => rfl) (fun _ => rfl)
    (fun z => vac_flat z.1 z.2) (fun z => vac_closed z.1 z.2 h₃ h₄)
    (fun U hU hS hc => vacuum_of_critical h₃ h₄ U hU hS hc) hU hS

/-! ### The form of the statement -/

lemma rel_of_form {U : Field N n₃ n₄} {z₃ z₄ : ℤˣ} {g : Site N n₃ n₄ → ℍ[ℝ]} {a : Field N n₃ n₄}
    (F : LandauForm U z₃ z₄ g a) (i : Fin 4) (x : Site N n₃ n₄) :
    (vac z₃ z₄).rel g U i x = (Real.sqrt (1 - ‖a x i‖ ^ 2) : ℝ) + a x i := by
  have h := F.field x i
  have e : (vac z₃ z₄).rel g U i x =
      g x * U x i * star (g (x + step i)) * star (vacuum z₃ z₄ x i) := rfl
  rw [e, h, mul_assoc, Vide.mul_star_of_unit (vacuum_su2 z₃ z₄ x i), mul_one]

lemma form_im {U : Field N n₃ n₄} {z₃ z₄ : ℤˣ} {g : Site N n₃ n₄ → ℍ[ℝ]} {a : Field N n₃ n₄}
    (F : LandauForm U z₃ z₄ g a) (i : Fin 4) (x : Site N n₃ n₄) :
    ((vac z₃ z₄).rel g U i x).im = a x i := by
  have h := F.imaginary x i
  rw [rel_of_form F]
  ext <;> simp [h]

lemma form_re {U : Field N n₃ n₄} {z₃ z₄ : ℤˣ} {g : Site N n₃ n₄ → ℍ[ℝ]} {a : Field N n₃ n₄}
    (F : LandauForm U z₃ z₄ g a) (i : Fin 4) (x : Site N n₃ n₄) :
    0 ≤ ((vac z₃ z₄).rel g U i x).re := by
  have h := F.imaginary x i
  rw [rel_of_form F]
  simp [h, Real.sqrt_nonneg]

lemma form_dv {U : Field N n₃ n₄} {z₃ z₄ : ℤˣ} {g : Site N n₃ n₄ → ℍ[ℝ]} {a : Field N n₃ n₄}
    (F : LandauForm U z₃ z₄ g a) :
    (vac z₃ z₄).dv (fun i x => ((vac z₃ z₄).rel g U i x).im) = 0 := by
  simp only [form_im F]
  funext x
  have h := F.landau x
  rw [Fin.sum_univ_four] at h
  exact h

/-- A small representative in the Landau gauge gives the form of the statement. -/
lemma form_of_rel {U : Field N n₃ n₄} (hU : IsSU2 U) {z₃ z₄ : ℤˣ} {g : Site N n₃ n₄ → ℍ[ℝ]}
    (hg : ∀ x, ‖g x‖ = 1) (hr : ∀ i x, 0 ≤ ((vac z₃ z₄).rel g U i x).re)
    (hd : (vac z₃ z₄).dv (fun i x => ((vac z₃ z₄).rel g U i x).im) = 0) :
    LandauForm U z₃ z₄ g (fun x i => ((vac z₃ z₄).rel g U i x).im) where
  gauge := hg
  imaginary := fun x μ => by simp
  field := by
    intro x i
    obtain ⟨w, hw⟩ : ∃ w, w = (vac z₃ z₄).rel g U i x := ⟨_, rfl⟩
    have n := Vide.normsq_re_im w
    rw [hw, Vide.Data.norm_rel hg hU i x, ← hw] at n
    have hw0 : 0 ≤ w.re := hw ▸ hr i x
    have e : Real.sqrt (1 - ‖w.im‖ ^ 2) = w.re := by
      rw [show 1 - ‖w.im‖ ^ 2 = w.re ^ 2 by linarith, Real.sqrt_sq hw0]
    have h := congrFun (congrFun (Vide.Data.rel_mul (B := vac z₃ z₄) g U) x) i
    have h2 : (vac z₃ z₄).rel g U i x * vacuum z₃ z₄ x i = g x * U x i * star (g (x + step i)) := h
    rw [← h2, ← hw, e, Quaternion.re_add_im]
  landau := by
    intro x
    have h := congrFun hd x
    rw [Fin.sum_univ_four]
    exact h

/-! ### Uniqueness -/

/-- The sign between two of the flat fields. -/
def sig (z₃ z₄ w₃ w₄ : ℤˣ) (i : Fin 4) (x : Site N n₃ n₄) : ℝ :=
  ![1, 1, if x.2.2.1 = -1 then (((z₃ * w₃ : ℤˣ) : ℤ) : ℝ) else 1,
    if x.2.2.2 = -1 then (((z₄ * w₄ : ℤˣ) : ℤ) : ℝ) else 1] i

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma sig_zero (z₃ z₄ w₃ w₄ : ℤˣ) (x : Site N n₃ n₄) : sig z₃ z₄ w₃ w₄ 0 x = 1 := rfl
omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma sig_one (z₃ z₄ w₃ w₄ : ℤˣ) (x : Site N n₃ n₄) : sig z₃ z₄ w₃ w₄ 1 x = 1 := rfl
omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma sig_two (z₃ z₄ w₃ w₄ : ℤˣ) (x : Site N n₃ n₄) : sig z₃ z₄ w₃ w₄ 2 x =
    if x.2.2.1 = -1 then (((z₃ * w₃ : ℤˣ) : ℤ) : ℝ) else 1 := rfl
omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma sig_three (z₃ z₄ w₃ w₄ : ℤˣ) (x : Site N n₃ n₄) : sig z₃ z₄ w₃ w₄ 3 x =
    if x.2.2.2 = -1 then (((z₄ * w₄ : ℤˣ) : ℤ) : ℝ) else 1 := rfl

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma sig_sq (z₃ z₄ w₃ w₄ : ℤˣ) (i : Fin 4) (x : Site N n₃ n₄) :
    sig z₃ z₄ w₃ w₄ i x * sig z₃ z₄ w₃ w₄ i x = 1 := by
  have key : ∀ (p : Prop) [Decidable p] (z : ℤˣ),
      (if p then ((z : ℤ) : ℝ) else 1) * (if p then ((z : ℤ) : ℝ) else 1) = 1 := by
    intro p _ z
    split_ifs
    · rcases Int.units_eq_one_or z with h | h <;> rw [h] <;> simp
    · exact one_mul 1
  fin_cases i
  · change sig z₃ z₄ w₃ w₄ 0 x * sig z₃ z₄ w₃ w₄ 0 x = 1
    rw [sig_zero, one_mul]
  · change sig z₃ z₄ w₃ w₄ 1 x * sig z₃ z₄ w₃ w₄ 1 x = 1
    rw [sig_one, one_mul]
  · change sig z₃ z₄ w₃ w₄ 2 x * sig z₃ z₄ w₃ w₄ 2 x = 1
    rw [sig_two]; exact key _ _
  · change sig z₃ z₄ w₃ w₄ 3 x * sig z₃ z₄ w₃ w₄ 3 x = 1
    rw [sig_three]; exact key _ _

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma vacuum_0 (z₃ z₄ : ℤˣ) (x : Site N n₃ n₄) :
    vacuum z₃ z₄ x 0 = if x.1 = -1 then ⟨0, 1, 0, 0⟩ else 1 := rfl
omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma vacuum_1 (z₃ z₄ : ℤˣ) (x : Site N n₃ n₄) :
    vacuum z₃ z₄ x 1 = if x.2.1 = -1 then ⟨0, 0, 1, 0⟩ else 1 := rfl
omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma vacuum_2 (z₃ z₄ : ℤˣ) (x : Site N n₃ n₄) :
    vacuum z₃ z₄ x 2 = if x.2.2.1 = -1 then ((z₃ : ℤ) : ℍ[ℝ]) else 1 := rfl
omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma vacuum_3 (z₃ z₄ : ℤˣ) (x : Site N n₃ n₄) :
    vacuum z₃ z₄ x 3 = if x.2.2.2 = -1 then ((z₄ : ℤ) : ℍ[ℝ]) else 1 := rfl

lemma sign_key (p : Prop) [Decidable p] (z w : ℤˣ) : (if p then ((w : ℤ) : ℍ[ℝ]) else 1) =
    (if p then (((z * w : ℤˣ) : ℤ) : ℝ) else 1) • (if p then ((z : ℤ) : ℍ[ℝ]) else 1) := by
  split_ifs
  · rcases Int.units_eq_one_or z with h | h <;> rcases Int.units_eq_one_or w with h' | h' <;>
      rw [h, h'] <;> simp
  · rw [one_smul]

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma sig_vacuum (z₃ z₄ w₃ w₄ : ℤˣ) (i : Fin 4) (x : Site N n₃ n₄) :
    vacuum w₃ w₄ x i = sig z₃ z₄ w₃ w₄ i x • vacuum z₃ z₄ x i := by
  have h : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by omega
  rcases h with h | h | h | h <;> rw [h]
  · rw [vacuum_0, vacuum_0, sig_zero, one_smul]
  · rw [vacuum_1, vacuum_1, sig_one, one_smul]
  · rw [vacuum_2, vacuum_2, sig_two]; exact sign_key _ _ _
  · rw [vacuum_3, vacuum_3, sig_three]; exact sign_key _ _ _

/-- One half of the uniqueness: the gauge functional of a small representative is at most that of any other
transform, with the square of the covariant differences of the transition function. -/
lemma phi_le (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) {U : Field N n₃ n₄} (hU : IsSU2 U) {z₃ z₄ w₃ w₄ : ℤˣ}
    {g g' : Site N n₃ n₄ → ℍ[ℝ]} {a : Field N n₃ n₄} (F : LandauForm U z₃ z₄ g a)
    (hs : ∑ x, ∑ μ, ‖a x μ‖ ^ 4 < 1 / 10 ^ 8) (hg' : ∀ x, ‖g' x‖ = 1) :
    1 / 2 * ∑ i, ∑ x, ‖(vac z₃ z₄).sh (sig z₃ z₄ w₃ w₄) (fun x => g' x * star (g x)) i x -
        g' x * star (g x)‖ ^ 2 ≤ (vac w₃ w₄).phi g' U - (vac z₃ z₄).phi g U := by
  have hq : ∀ i, Vide.qua (fun x => ((vac z₃ z₄).rel g U i x).im) ≤ 1 / 10 ^ 8 := by
    intro i
    rw [sum_comm] at hs
    simp only [form_im F]
    refine le_trans ?_ hs.le
    exact single_le_sum (f := fun i => ∑ x, ‖a x i‖ ^ 4)
      (fun i _ => sum_nonneg fun x _ => by positivity) (mem_univ i)
  have h := Vide.Data.no_copies (vac_flat z₃ z₄) (vac_closed z₃ z₄ h₃ h₄)
    (fun i x => Vide.Data.norm_rel F.gauge hU i x) (form_re F) (form_dv F) hq
    (sig_sq z₃ z₄ w₃ w₄) (sig_zero z₃ z₄ w₃ w₄) (sig_one z₃ z₄ w₃ w₄)
    (h := fun x => g' x * star (g x))
    (fun x => by rw [norm_mul, Quaternion.norm_star, hg', F.gauge, one_mul])
  refine h.trans (le_of_eq ?_)
  have tr := fun i x => Vide.Data.rel_transition (B := vac z₃ z₄) (B' := vac w₃ w₄)
    ((vac_e w₃ w₄).trans (vac_e z₃ z₄).symm)
    (σ := sig z₃ z₄ w₃ w₄) (fun i x => sig_vacuum z₃ z₄ w₃ w₄ i x) (g := g') F.gauge U i x
  simp only [tr, sum_sub_distrib, Vide.Data.phi]

end IsolatedVacuum
