import KP_Cube

/-! # The Wilson cube `[0,2]^(n+1)` written on the lattice

Vertices `x : Fin (n+1) → Fin 3`; a gauge field gives a unit quaternion `U x μ` to the link from
`x` in direction `μ`; Wilson action `Σ_{plaquettes} Re hol`. The links at the centre are free, all
the others are fixed to an arbitrary boundary field `ω`. The wall `x₀ = 1` carries the free links
in the directions `≠ 0` (field `B`); the two free links in direction `0` are integrated (`k`).

**Theorem** `wilson_cube_density_le`: `p_ω(B) ≤ p_1(1)` for every `β ≥ 0`, `ω`, `B`. -/

open MeasureTheory

namespace YM.MK

attribute [local irreducible] haarG zz
set_option maxHeartbeats 1000000

section
variable {n : ℕ}

/-- Vertices of `[0,2]^(n+1)`. -/
abbrev Vx (n : ℕ) := Fin (n+1) → Fin 3

/-- A gauge field (values on pairs `(x, μ)` with `x μ = 2`, which are not links, are unused). -/
abbrev Fld (n : ℕ) := Vx n → Fin (n+1) → G

/-- The neighbour `x + e_μ`. -/
def up (x : Vx n) (μ : Fin (n+1)) : Vx n := Function.update x μ (x μ + 1)

/-- The holonomy of the plaquette `(x, μ, ν)`. -/
noncomputable def hol (U : Fld n) (x : Vx n) (μ ν : Fin (n+1)) : G :=
  U x μ * U (up x μ) ν * (U (up x ν) μ)⁻¹ * (U x ν)⁻¹

/-- The Wilson action: the sum of `Re hol` over all plaquettes of the cube. -/
noncomputable def wilsonS (U : Fld n) : ℝ :=
  ∑ μ, ∑ ν, if μ < ν then ∑ x, (if x μ ≠ 2 ∧ x ν ≠ 2 then rg (hol U x μ ν) else 0) else 0

/-- The link `(x, μ)` is not contained in the boundary of the cube. -/
def Inner (x : Vx n) (μ : Fin (n+1)) : Prop := x μ ≠ 2 ∧ ∀ κ, κ ≠ μ → x κ = 1

instance (x : Vx n) (μ : Fin (n+1)) : Decidable (Inner x μ) := by unfold Inner; infer_instance

/-- The values of the free links: `k 0, k 1` towards `x₀ = 0, 2` and `B` in the wall, all
oriented from the centre outwards. -/
noncomputable def freeVal (k : Fin 2 → G) (B : Wl n → G) (x : Vx n) (μ : Fin (n+1)) : G :=
  Fin.cases (motive := fun _ => G) (if x 0 = 0 then (k 0)⁻¹ else k 1)
    (fun ρ => if x ρ.succ = 1 then B (ρ, true) else (B (ρ, false))⁻¹) μ

/-- The field with boundary values `ω` and free links `k`, `B`. -/
noncomputable def assemble (ω : Fld n) (k : Fin 2 → G) (B : Wl n → G) : Fld n :=
  fun x μ => if Inner x μ then freeVal k B x μ else ω x μ

/-- The vertex of the plaquette in the plane `(μ,ν)` through the centre, in the quadrant `(i,j)`. -/
def pl (μ ν : Fin (n+1)) (i j : Fin 2) : Vx n :=
  Function.update (Function.update (fun _ => (1 : Fin 3)) μ i.castSucc) ν j.castSucc

variable {μ ν : Fin (n+1)}

lemma pl_left (h : μ ≠ ν) (i j : Fin 2) : pl μ ν i j μ = i.castSucc := by
  unfold pl; rw [Function.update_of_ne h, Function.update_self]

lemma pl_right (i j : Fin 2) : pl μ ν i j ν = j.castSucc := by
  unfold pl; rw [Function.update_self]

lemma pl_other {κ : Fin (n+1)} (h1 : κ ≠ μ) (h2 : κ ≠ ν) (i j : Fin 2) : pl μ ν i j κ = 1 := by
  unfold pl; rw [Function.update_of_ne h2, Function.update_of_ne h1]

/-- A sum over all plaquettes of a plane: those off the centre, plus the four central ones. -/
lemma plane_split (h : μ ≠ ν) (f : Vx n → ℝ) :
    (∑ x, if x μ ≠ 2 ∧ x ν ≠ 2 then f x else 0)
      = (∑ x, if (x μ ≠ 2 ∧ x ν ≠ 2) ∧ ¬ (∀ κ, κ ≠ μ → κ ≠ ν → x κ = 1) then f x else 0)
        + ∑ i, ∑ j, f (pl μ ν i j) := by
  have c : ∀ a : Fin 3, a ≠ 2 → ∃ i : Fin 2, i.castSucc = a := by decide
  have c2 : ∀ i : Fin 2, i.castSucc ≠ (2 : Fin 3) := by decide
  have split : ∀ x : Vx n, (if x μ ≠ 2 ∧ x ν ≠ 2 then f x else 0)
      = (if (x μ ≠ 2 ∧ x ν ≠ 2) ∧ ¬ (∀ κ, κ ≠ μ → κ ≠ ν → x κ = 1) then f x else 0)
        + (if (x μ ≠ 2 ∧ x ν ≠ 2) ∧ (∀ κ, κ ≠ μ → κ ≠ ν → x κ = 1) then f x else 0) := by
    intro x
    by_cases a : x μ ≠ 2 ∧ x ν ≠ 2
    · by_cases b : (∀ κ, κ ≠ μ → κ ≠ ν → x κ = 1)
      · rw [if_pos a, if_neg (fun h => h.2 b), if_pos (And.intro a b), zero_add]
      · rw [if_pos a, if_pos (And.intro a b), if_neg (fun h => b h.2), add_zero]
    · rw [if_neg a, if_neg (fun h => a h.1), if_neg (fun h => a h.1), add_zero]
  simp_rw [split]
  rw [Finset.sum_add_distrib]
  congr 1
  rw [← Finset.sum_filter, ← Fintype.sum_prod_type']
  have e : Finset.univ.filter (fun x : Vx n =>
        (x μ ≠ 2 ∧ x ν ≠ 2) ∧ (∀ κ, κ ≠ μ → κ ≠ ν → x κ = 1))
      = Finset.univ.image (fun p : Fin 2 × Fin 2 => pl μ ν p.1 p.2) := by
    ext x
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_image]
    constructor
    · rintro ⟨⟨a, b⟩, d⟩
      obtain ⟨i, hi⟩ := c _ a
      obtain ⟨j, hj⟩ := c _ b
      refine ⟨(i, j), funext (fun κ => ?_)⟩
      by_cases h2 : κ = ν
      · subst h2; rw [pl_right]; exact hj
      by_cases h1 : κ = μ
      · subst h1; rw [pl_left h]; exact hi
      rw [pl_other h1 h2, d κ h1 h2]
    · rintro ⟨⟨i, j⟩, rfl⟩
      refine ⟨⟨?_, ?_⟩, fun κ h1 h2 => pl_other h1 h2 _ _⟩
      · rw [pl_left h]; exact c2 _
      · rw [pl_right]; exact c2 _
  rw [e, Finset.sum_image]
  intro p _ q _ hpq
  have h1 : pl (n := n) μ ν p.1 p.2 μ = pl μ ν q.1 q.2 μ := congrFun hpq μ
  have h2 : pl (n := n) μ ν p.1 p.2 ν = pl μ ν q.1 q.2 ν := congrFun hpq ν
  rw [pl_left h, pl_left h] at h1
  rw [pl_right, pl_right] at h2
  exact Prod.ext (Fin.castSucc_injective _ h1) (Fin.castSucc_injective _ h2)

/-- A plaquette off the centre only sees the boundary field. -/
lemma hol_off (ω : Fld n) (k : Fin 2 → G) (B : Wl n → G) (x : Vx n) {κ : Fin (n+1)}
    (h1 : κ ≠ μ) (h2 : κ ≠ ν) (hx : x κ ≠ 1) :
    hol (assemble ω k B) x μ ν = hol ω x μ ν := by
  have off : ∀ (y : Vx n) (lam : Fin (n+1)), κ ≠ lam → y κ = x κ →
      assemble ω k B y lam = ω y lam := by
    intro y lam hl hy
    unfold assemble
    rw [if_neg]
    exact fun hI => hx (hy ▸ hI.2 κ hl)
  unfold hol
  rw [off x μ h1 rfl, off (up x μ) ν h2 (Function.update_of_ne h1 _ _),
    off (up x ν) μ h1 (Function.update_of_ne h2 _ _), off x ν h2 rfl]

/-- The four links of a central plaquette. -/
lemma links (h : μ ≠ ν) (ω : Fld n) (k : Fin 2 → G) (B : Wl n → G) (i j : Fin 2) :
    let x := pl μ ν i j
    let U := assemble ω k B
    U x μ = (if j = 1 then freeVal k B x μ else ω x μ) ∧
    U (up x μ) ν = (if i = 0 then freeVal k B (up x μ) ν else ω (up x μ) ν) ∧
    U (up x ν) μ = (if j = 0 then freeVal k B (up x ν) μ else ω (up x ν) μ) ∧
    U x ν = (if i = 1 then freeVal k B x ν else ω x ν) := by
  intro x U
  have key : ∀ (y : Vx n) (a b : Fin (n+1)) (v : Fin 3), a ≠ b → y a ≠ 2 → y b = v →
      (∀ κ, κ ≠ a → κ ≠ b → y κ = 1) →
      U y a = if v = 1 then freeVal k B y a else ω y a := by
    intro y a b v hab ha hb ho
    have : Inner y a ↔ v = 1 := by
      constructor
      · intro hI; rw [← hb]; exact hI.2 b hab.symm
      · intro hv
        refine ⟨ha, fun κ hκ => ?_⟩
        by_cases hk : κ = b
        · rw [hk, hb, hv]
        · exact ho κ hκ hk
    show (if Inner y a then _ else _) = _
    simp only [this]
  have v1 : ∀ i : Fin 2, (i.castSucc = (1 : Fin 3)) = (i = 1) := by decide
  have v0 : ∀ i : Fin 2, (i.castSucc + 1 = (1 : Fin 3)) = (i = 0) := by decide
  have n2 : ∀ i : Fin 2, i.castSucc ≠ (2 : Fin 3) := by decide
  have xμ : x μ = i.castSucc := pl_left h i j
  have xν : x ν = j.castSucc := pl_right i j
  have xo : ∀ κ, κ ≠ μ → κ ≠ ν → x κ = 1 := fun κ a b => pl_other a b i j
  have uμμ : up x μ μ = i.castSucc + 1 := by unfold up; rw [Function.update_self, xμ]
  have uμν : up x μ ν = j.castSucc := by unfold up; rw [Function.update_of_ne h.symm, xν]
  have uνν : up x ν ν = j.castSucc + 1 := by unfold up; rw [Function.update_self, xν]
  have uνμ : up x ν μ = i.castSucc := by unfold up; rw [Function.update_of_ne h, xμ]
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [key x μ ν _ h (by rw [xμ]; exact n2 i) xν xo]; simp only [v1]
  · rw [key (up x μ) ν μ _ h.symm (by rw [uμν]; exact n2 j) uμμ
      (fun κ a b => by unfold up; rw [Function.update_of_ne b]; exact xo κ b a)]
    simp only [v0]
  · rw [key (up x ν) μ ν _ h (by rw [uνμ]; exact n2 i) uνν
      (fun κ a b => by unfold up; rw [Function.update_of_ne b]; exact xo κ a b)]
    simp only [v0]
  · rw [key x ν μ _ h.symm (by rw [xν]; exact n2 j) xμ (fun κ a b => xo κ b a)]; simp only [v1]

/-! ### Staples -/

/-- Staples of the plaquettes in the planes `(0, ρ+1)`: two boundary links. -/
noncomputable def sideT (ω : Fld n) (i : Fin 2) (w : Wl n) : G :=
  let j : Fin 2 := if w.2 then 1 else 0
  let ν := w.1.succ
  let x := pl 0 ν i j
  if i = 0 then
    (if j = 0 then (ω x 0)⁻¹ * ω x ν else (ω (up x ν) 0)⁻¹ * (ω x ν)⁻¹)
  else
    (if j = 0 then ω x 0 * ω (up x 0) ν else ω (up x ν) 0 * (ω (up x 0) ν)⁻¹)

/-- Staples of the wall plaquettes: two boundary links. -/
noncomputable def wallL (ω : Fld n) (p : Pr n) : G :=
  let i : Fin 2 := if p.1.1.2 then 1 else 0
  let j : Fin 2 := if p.1.2.2 then 1 else 0
  let μ := p.1.1.1.succ
  let ν := p.1.2.1.succ
  let x := pl μ ν i j
  if i = 0 then
    (if j = 0 then (ω x ν)⁻¹ * ω x μ else ω x ν * ω (up x ν) μ)
  else
    (if j = 0 then (ω (up x μ) ν)⁻¹ * (ω x μ)⁻¹ else ω (up x μ) ν * (ω (up x ν) μ)⁻¹)

lemma rg_conj {a b : G} (c : G) (h : a = c * b * c⁻¹) : rg a = rg b := by
  rw [h, rg_comm]; congr 1; group

lemma rg_conj_inv {a b : G} (c : G) (h : a⁻¹ = c * b * c⁻¹) : rg a = rg b := by
  rw [← rg_inv a]; exact rg_conj c h

lemma fv0 (k : Fin 2 → G) (B : Wl n → G) (x : Vx n) :
    freeVal k B x 0 = if x 0 = 0 then (k 0)⁻¹ else k 1 := rfl

lemma fvs (k : Fin 2 → G) (B : Wl n → G) (x : Vx n) (ρ : Fin n) :
    freeVal k B x ρ.succ = if x ρ.succ = 1 then B (ρ, true) else (B (ρ, false))⁻¹ := rfl

/-- The side plaquette in quadrant `(i,j)` of the plane `(0, ρ+1)`. -/
lemma side_plaq (ω : Fld n) (k : Fin 2 → G) (B : Wl n → G) (ρ : Fin n) (i j : Fin 2) :
    rg (hol (assemble ω k B) (pl 0 ρ.succ i j) 0 ρ.succ)
      = rg ((k i)⁻¹ * B (ρ, decide (j = 1)) * sideT ω i (ρ, decide (j = 1))) := by
  have h : (0 : Fin (n+1)) ≠ ρ.succ := (Fin.succ_ne_zero ρ).symm
  obtain ⟨l1, l2, l3, l4⟩ := links h ω k B i j
  have a0 : pl 0 ρ.succ i j 0 = i.castSucc := pl_left h i j
  have a1 : pl 0 ρ.succ i j ρ.succ = j.castSucc := pl_right i j
  have b0 : up (pl 0 ρ.succ i j) ρ.succ 0 = i.castSucc := by
    unfold up; rw [Function.update_of_ne h, a0]
  have b1 : up (pl 0 ρ.succ i j) 0 ρ.succ = j.castSucc := by
    unfold up; rw [Function.update_of_ne h.symm, a1]
  unfold hol
  rw [l1, l2, l3, l4]
  simp only [fv0, fvs, a0, a1, b0, b1]
  unfold sideT
  fin_cases i <;> fin_cases j <;> simp
  · exact rg_conj_inv (ω (pl 0 ρ.succ 0 0) ρ.succ) (by group)
  · exact rg_conj 1 (by group)
  · exact rg_conj (ω (pl 0 ρ.succ 1 0) 0 * ω (up (pl 0 ρ.succ 1 0) 0) ρ.succ) (by group)
  · exact rg_conj_inv (k 1) (by group)

/-- The wall plaquette in quadrant `(i,j)` of the plane `(ρ+1, ρ'+1)`. -/
lemma wall_plaq (ω : Fld n) (k : Fin 2 → G) (B : Wl n → G) (ρ ρ' : Fin n) (hr : ρ < ρ')
    (i j : Fin 2) :
    rg (hol (assemble ω k B) (pl ρ.succ ρ'.succ i j) ρ.succ ρ'.succ)
      = rg (B (ρ, decide (i = 1)) * wallL ω ⟨((ρ, decide (i = 1)), (ρ', decide (j = 1))), hr⟩
          * (B (ρ', decide (j = 1)))⁻¹) := by
  have h : ρ.succ ≠ ρ'.succ := fun e => hr.ne (Fin.succ_injective _ e)
  obtain ⟨l1, l2, l3, l4⟩ := links h ω k B i j
  have a0 : pl ρ.succ ρ'.succ i j ρ.succ = i.castSucc := pl_left h i j
  have a1 : pl ρ.succ ρ'.succ i j ρ'.succ = j.castSucc := pl_right i j
  have b0 : up (pl ρ.succ ρ'.succ i j) ρ'.succ ρ.succ = i.castSucc := by
    unfold up; rw [Function.update_of_ne h, a0]
  have b1 : up (pl ρ.succ ρ'.succ i j) ρ.succ ρ'.succ = j.castSucc := by
    unfold up; rw [Function.update_of_ne h.symm, a1]
  unfold hol
  rw [l1, l2, l3, l4]
  simp only [fvs, a0, a1, b0, b1]
  unfold wallL
  fin_cases i <;> fin_cases j <;> simp
  · exact rg_conj (ω (pl ρ.succ ρ'.succ 0 0) ρ.succ * (B (ρ', false))⁻¹) (by group)
  · exact rg_conj_inv (B (ρ, false))⁻¹ (by group)
  · exact rg_conj_inv (B (ρ', false))⁻¹ (by group)
  · exact rg_conj 1 (by group)

/-- The plaquettes off the centre: a constant depending on the boundary field only. -/
noncomputable def offS (ω : Fld n) : ℝ :=
  ∑ μ, ∑ ν, if μ < ν then
    ∑ x, (if (x μ ≠ 2 ∧ x ν ≠ 2) ∧ ¬ (∀ κ, κ ≠ μ → κ ≠ ν → x κ = 1)
      then rg (hol ω x μ ν) else 0) else 0

/-- **Decomposition of the Wilson action.** -/
theorem wilsonS_eq (ω : Fld n) (k : Fin 2 → G) (B : Wl n → G) :
    wilsonS (assemble ω k B)
      = offS ω + action (sideT ω) (wallL ω) (fun a => (k a)⁻¹) B := by
  set U := assemble ω k B with hU
  set C : Fin (n+1) → Fin (n+1) → ℝ := fun μ ν =>
    if μ < ν then ∑ i, ∑ j, rg (hol U (pl μ ν i j) μ ν) else 0 with hC
  have dec : wilsonS U = offS ω + ∑ μ, ∑ ν, C μ ν := by
    unfold wilsonS offS
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl (fun μ _ => ?_)
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl (fun ν _ => ?_)
    by_cases h : μ < ν
    · simp only [hC, if_pos h]
      rw [plane_split h.ne]
      congr 1
      refine Finset.sum_congr rfl (fun x _ => ?_)
      by_cases c : (x μ ≠ 2 ∧ x ν ≠ 2) ∧ ¬ (∀ κ, κ ≠ μ → κ ≠ ν → x κ = 1)
      · rw [if_pos c, if_pos c]
        obtain ⟨κ, hκ⟩ := not_forall.1 c.2
        obtain ⟨h1, hκ⟩ := Classical.not_imp.1 hκ
        obtain ⟨h2, hκ⟩ := Classical.not_imp.1 hκ
        rw [hU, hol_off ω k B x h1 h2 hκ]
      · rw [if_neg c, if_neg c]
    · simp [hC, if_neg h]
  have side : ∑ ρ : Fin n, C 0 ρ.succ
      = ∑ a, ∑ w, rg ((k a)⁻¹ * B w * sideT ω a w) := by
    have e : ∀ ρ : Fin n, C 0 ρ.succ = ∑ a, ∑ s : Bool,
        rg ((k a)⁻¹ * B (ρ, s) * sideT ω a (ρ, s)) := by
      intro ρ
      simp only [hC, if_pos (Fin.succ_pos ρ)]
      refine Finset.sum_congr rfl (fun i _ => ?_)
      rw [Fin.sum_univ_two, Fintype.sum_bool, hU, side_plaq, side_plaq, add_comm]
      rfl
    simp_rw [e]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl (fun a _ => ?_)
    rw [Fintype.sum_prod_type]
  have wall : ∑ ρ : Fin n, ∑ ρ' : Fin n, C ρ.succ ρ'.succ
      = ∑ p : Pr n, rg (B p.1.1 * wallL ω p * (B p.1.2)⁻¹) := by
    set F : Wl n × Wl n → ℝ := fun q => if h : q.1.1 < q.2.1 then
      rg (B q.1 * wallL ω ⟨q, h⟩ * (B q.2)⁻¹) else 0 with hF
    have r1 : ∑ p : Pr n, rg (B p.1.1 * wallL ω p * (B p.1.2)⁻¹) = ∑ q, F q := by
      have z : ∑ q ∈ Finset.univ.filter (fun q : Wl n × Wl n => q.1.1 < q.2.1), F q = ∑ q, F q := by
        refine Finset.sum_filter_of_ne (fun q _ hq => ?_)
        by_contra c
        exact hq (by simp only [hF, dif_neg c])
      rw [← z, Finset.sum_subtype (p := fun q : Wl n × Wl n => q.1.1 < q.2.1)
        (Finset.univ.filter (fun q : Wl n × Wl n => q.1.1 < q.2.1)) (by simp) F]
      refine Finset.sum_congr rfl (fun p _ => ?_)
      simp only [hF, dif_pos p.2]
    have r2 : ∑ q, F q = ∑ ρ : Fin n, ∑ ρ' : Fin n, ∑ s : Bool, ∑ s' : Bool,
        F ((ρ, s), (ρ', s')) := by
      rw [Fintype.sum_prod_type, Fintype.sum_prod_type]
      refine Finset.sum_congr rfl (fun ρ _ => ?_)
      simp_rw [Fintype.sum_prod_type]
      rw [Finset.sum_comm]
    rw [r1, r2]
    refine Finset.sum_congr rfl (fun ρ _ => Finset.sum_congr rfl (fun ρ' _ => ?_))
    by_cases h : ρ < ρ'
    · simp only [hC, if_pos (Fin.succ_lt_succ_iff.2 h), Fin.sum_univ_two, Fintype.sum_bool, hF,
        dif_pos h, hU, wall_plaq ω k B ρ ρ' h]
      simp
      ring
    · simp [hC, hF, Fin.succ_lt_succ_iff, h]
  rw [dec]
  unfold action
  rw [← side, ← wall, Fin.sum_univ_succ, Fin.sum_univ_succ]
  have z0 : C 0 0 = 0 := by simp [hC]
  have zs : ∀ ρ : Fin n, ∑ ν, C ρ.succ ν = ∑ ρ' : Fin n, C ρ.succ ρ'.succ := by
    intro ρ
    rw [Fin.sum_univ_succ]
    have : C ρ.succ 0 = 0 := by simp [hC]
    rw [this, zero_add]
  simp_rw [zs]
  rw [z0, zero_add]

/-! ### The density of the wall field -/

/-- The Wilson weight of the wall field `B`, the two transverse links being integrated. -/
noncomputable def cubeWeight (β : ℝ) (ω : Fld n) (B : Wl n → G) : ℝ :=
  ∫ k, Real.exp (β * wilsonS (assemble ω k B)) ∂(muS (Fin 2))

/-- The density of the wall field with respect to the product Haar measure. -/
noncomputable def wallDensity (β : ℝ) (ω : Fld n) (B : Wl n → G) : ℝ :=
  cubeWeight β ω B / ∫ B', cubeWeight β ω B' ∂(muS (Wl n))

lemma cont_exp_action (β : ℝ) (T : Fin 2 → Wl n → G) (L : Pr n → G) (B : Wl n → G) :
    Continuous (fun k : Fin 2 → G => Real.exp (β * action T L k B)) := by
  refine Real.continuous_exp.comp (Continuous.mul continuous_const ?_)
  unfold action
  refine Continuous.add (continuous_finset_sum _ (fun a _ =>
    continuous_finset_sum _ (fun w _ => ?_))) continuous_const
  exact cont_rg.comp (((continuous_apply a).mul continuous_const).mul continuous_const)

attribute [local irreducible] action

/-- The two transverse links may be oriented either way (Haar is invariant under inversion). -/
lemma integral_inv_action (β : ℝ) (T : Fin 2 → Wl n → G) (L : Pr n → G) (B : Wl n → G) :
    ∫ k, Real.exp (β * action T L (fun a => (k a)⁻¹) B) ∂(muS (Fin 2))
      = wallWeight β T L B := by
  have mp : MeasurePreserving (fun (k : Fin 2 → G) a => (k a)⁻¹) (muS (Fin 2)) (muS (Fin 2)) := by
    unfold muS
    exact measurePreserving_pi (fun _ => haarG) (fun _ => haarG)
      (f := fun _ g => g⁻¹) (fun _ => Measure.measurePreserving_inv haarG)
  have c : Continuous (fun k : Fin 2 → G => Real.exp (β * action T L k B)) :=
    cont_exp_action β T L B
  unfold wallWeight
  conv_rhs => rw [← mp.map_eq]
  exact (integral_map mp.measurable.aemeasurable c.aestronglyMeasurable).symm

lemma cubeWeight_eq (β : ℝ) (ω : Fld n) (B : Wl n → G) :
    cubeWeight β ω B = Real.exp (β * offS ω) * wallWeight β (sideT ω) (wallL ω) B := by
  unfold cubeWeight
  simp_rw [wilsonS_eq, mul_add, Real.exp_add]
  rw [integral_const_mul, integral_inv_action]

lemma sideT_one : sideT (1 : Fld n) = 1 := by
  funext i w; simp [sideT]

lemma wallL_one : wallL (1 : Fld n) = 1 := by
  funext p; simp [wallL]

/-- **The Wilson cube with its median wall**: for every `β ≥ 0`, every boundary field `ω` and
every wall field `B`, `p_ω(B) ≤ p_1(1)`. -/
theorem wilson_cube_density_le (β : ℝ) (hβ : 0 ≤ β) (ω : Fld n) (B : Wl n → G) :
    wallDensity β ω B ≤ wallDensity β (1 : Fld n) (1 : Wl n → G) := by
  have key : ∀ (ω : Fld n) (B : Wl n → G), wallDensity β ω B
      = wallWeight β (sideT ω) (wallL ω) B / cubeZ β (sideT ω) (wallL ω) := by
    intro ω B
    unfold wallDensity cubeZ
    simp_rw [cubeWeight_eq]
    rw [integral_const_mul, mul_div_mul_left _ _ (Real.exp_pos _).ne']
  rw [key, key, sideT_one, wallL_one,
    div_le_div_iff₀ (cubeZ_pos β hβ _ _) (cubeZ_pos β hβ _ _)]
  exact cube_pinning β hβ (sideT ω) (wallL ω) B

end

end YM.MK

#print axioms YM.MK.wilsonS_eq
#print axioms YM.MK.wilson_cube_density_le



