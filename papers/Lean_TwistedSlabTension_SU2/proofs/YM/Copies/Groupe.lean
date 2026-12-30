import YM.Copies.Critere
import Mathlib.Data.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.Reindex
import Mathlib.Data.ZMod.Basic

/-!
# NEW FILE. The copies group `(SU(2)^Ω ⋊ Ω) · (Pauli matrices on two factors)`

`Ω` is a finite additive commutative group; it is also the set of copies, and it acts on itself by
translation. The Pauli part is the same for all copies. The representation space is `ℂ² ⊗ ℂ^Ω ⊗ ℂ⁴`.
We build the closed matrix group as a `Gauge` and prove the weakened hypothesis `Gauge.Simple` for it.
Every element outside the identity component has trace zero (`split`).
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open Matrix Function Filter Set
open scoped Topology Matrix.Norms.Frobenius

/-- Positions of the two Pauli factors. -/
abbrev V := ZMod 2 × ZMod 2

def sgn (γ w : V) : ℤ := if γ.1*w.1 + γ.2*w.2 = 0 then 1 else -1
lemma sgn_add : ∀ γ w w' : V, sgn γ (w+w') = sgn γ w * sgn γ w' := by decide
lemma sgn_add_left : ∀ γ γ' w : V, sgn (γ+γ') w = sgn γ w * sgn γ' w := by decide
lemma sgn_sq : ∀ γ w : V, sgn γ w * sgn γ w = 1 := by decide
lemma sgn_neg : ∀ γ w : V, sgn γ (-w) = sgn γ w := by decide
lemma sgn_zero : ∀ w : V, sgn 0 w = 1 := by decide
lemma sgn_sum : ∀ γ : V, γ ≠ 0 → ∑ w, sgn γ w = 0 := by decide
lemma sgn_or : ∀ γ w : V, sgn γ w = 1 ∨ sgn γ w = -1 := by decide

variable (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

/-- colour index, copy, Pauli index -/
abbrev Idx := Fin S.repDim × (Ω × V)

variable {Ω}

/-- translation by `a` on the copies, times one Pauli matrix `X^α Z^γ` -/
def B (a : Ω) (α γ : V) : Matrix (Idx Ω) (Idx Ω) ℂ := Matrix.of fun p q =>
  if p.1 = q.1 ∧ p.2 = (a,α) + q.2 then (sgn γ q.2.2 : ℂ) else 0

def J0 : (Ω → M2) →ₐ[ℂ] Matrix (Idx Ω) (Idx Ω) ℂ where
  toFun x := Matrix.blockDiagonal (fun p : Ω × V => x p.1)
  map_one' := Matrix.blockDiagonal_one
  map_mul' x y := Matrix.blockDiagonal_mul _ _
  map_zero' := Matrix.blockDiagonal_zero
  map_add' x y := Matrix.blockDiagonal_add _ _
  commutes' c := by
    rw [Algebra.algebraMap_eq_smul_one, Algebra.algebraMap_eq_smul_one, ← Matrix.blockDiagonal_one, ← Matrix.blockDiagonal_smul]
    rfl

lemma J0_apply (x : Ω → M2) (p q : Idx Ω) :
    J0 x p q = if p.2 = q.2 then x p.2.1 p.1 q.1 else 0 :=
  Matrix.blockDiagonal_apply (fun p : Ω × V => x p.1) p q

lemma B_mul (a : Ω) (α γ : V) (M : Matrix (Idx Ω) (Idx Ω) ℂ) (p r : Idx Ω) :
    (B a α γ * M) p r = (sgn γ (p.2.2 - α) : ℂ) * M (p.1, p.2 - (a,α)) r := by
  rw [Matrix.mul_apply, Finset.sum_eq_single (p.1, p.2 - (a,α))]
  · simp [B]
  · intro q _ hq
    have : ¬ (p.1 = q.1 ∧ p.2 = (a,α) + q.2) := by
      rintro ⟨h1,h2⟩
      exact hq (Prod.ext h1.symm (by rw [h2]; abel))
    simp [B, this]
  · simp

lemma mul_B (a : Ω) (α γ : V) (M : Matrix (Idx Ω) (Idx Ω) ℂ) (r q : Idx Ω) :
    (M * B a α γ) r q = M r (q.1, (a,α) + q.2) * (sgn γ q.2.2 : ℂ) := by
  rw [Matrix.mul_apply, Finset.sum_eq_single (q.1, (a,α) + q.2)]
  · simp [B]
  · intro p _ hp
    have : ¬ (p.1 = q.1 ∧ p.2 = (a,α) + q.2) := by
      rintro ⟨h1,h2⟩
      exact hp (Prod.ext h1 h2)
    simp [B, this]
  · simp

lemma B_J (a : Ω) (α γ : V) (x : Ω → M2) :
    B a α γ * J0 x = J0 (fun i => x (i - a)) * B a α γ := by
  ext p q
  rw [B_mul, mul_B, J0_apply, J0_apply]
  by_cases h : p.2 = (a,α) + q.2
  · have h' : p.2 - (a,α) = q.2 := by rw [h]; abel
    have h2 : p.2.2 - α = q.2.2 := congr_arg Prod.snd h'
    simp only [if_pos h, if_pos h', h2]
    rw [mul_comm]; rfl
  · have h' : ¬ p.2 - (a,α) = q.2 := fun e => h (by rw [← e]; abel)
    simp only [if_neg h, if_neg h', mul_zero, zero_mul]

lemma B_B (a a' : Ω) (α α' γ γ' : V) :
    B a α γ * B a' α' γ' = (sgn γ α' : ℂ) • B (a+a') (α+α') (γ+γ') := by
  ext p q
  rw [mul_B, Matrix.smul_apply]
  simp only [B, Matrix.of_apply, smul_eq_mul]
  have e : (a,α) + ((a',α') + q.2) = (a+a',α+α') + q.2 := by rw [← add_assoc]; rfl
  rw [e]
  split
  · rw [show ((a',α') + q.2).2 = α' + q.2.2 from rfl, sgn_add, sgn_add_left]; push_cast; ring
  · simp

lemma B_zero : B (0:Ω) 0 0 = 1 := by
  ext p q
  simp only [B, Matrix.of_apply, sgn_zero, Matrix.one_apply, Int.cast_one]
  have : (((0:Ω),(0:V)) + q.2) = q.2 := by rw [show ((0:Ω),(0:V)) = 0 from rfl, zero_add]
  rw [this]
  by_cases h : p = q
  · subst h; simp
  · rw [if_neg h, if_neg]; rintro ⟨h1,h2⟩; exact h (Prod.ext h1 h2)

lemma star_B (a : Ω) (α γ : V) : star (B a α γ) = (sgn γ α : ℂ) • B (-a) (-α) γ := by
  ext p q
  rw [Matrix.star_apply, Matrix.smul_apply]
  simp only [B, Matrix.of_apply, smul_eq_mul]
  by_cases h : q.1 = p.1 ∧ q.2 = (a,α) + p.2
  · have h' : p.1 = q.1 ∧ p.2 = (-a,-α) + q.2 := ⟨h.1.symm, by
      rw [h.2, ← add_assoc]; rw [show ((-a,-α) : Ω × V) + (a,α) = 0 by ext <;> simp]; simp⟩
    rw [if_pos h, if_pos h', show q.2.2 = α + p.2.2 from congr_arg Prod.snd h.2, sgn_add]
    have := sgn_sq γ α
    rw [show ((sgn γ α : ℤ) : ℂ) * ((sgn γ α * sgn γ p.2.2 : ℤ) : ℂ) = ((sgn γ α * sgn γ α * sgn γ p.2.2 : ℤ) : ℂ) by push_cast; ring, this, one_mul]
    simp
  · have h' : ¬ (p.1 = q.1 ∧ p.2 = (-a,-α) + q.2) := by
      rintro ⟨h1,h2⟩
      refine h ⟨h1.symm, ?_⟩
      rw [h2, ← add_assoc, show ((a,α) : Ω × V) + (-a,-α) = 0 by ext <;> simp, zero_add]
    rw [if_neg h, if_neg h']; simp

lemma star_J0 (x : Ω → M2) : star (J0 x) = J0 (fun i => star (x i)) :=
  Matrix.blockDiagonal_conjTranspose _

lemma trace_JB (x : Ω → M2) (a : Ω) (α γ : V) (h : ¬ (a = 0 ∧ α = 0 ∧ γ = 0)) :
    (J0 x * B a α γ).trace = 0 := by
  rw [Matrix.trace]
  simp only [Matrix.diag_apply, mul_B, J0_apply]
  by_cases h0 : (a,α) = (0 : Ω × V)
  · have hγ : γ ≠ 0 := fun hγ => h ⟨congr_arg Prod.fst h0, congr_arg Prod.snd h0, hγ⟩
    simp only [h0, zero_add, if_true]
    rw [Fintype.sum_prod_type]
    refine Finset.sum_eq_zero fun s _ => ?_
    rw [Fintype.sum_prod_type]
    refine Finset.sum_eq_zero fun i _ => ?_
    change ∑ w : V, x i s s * ((sgn γ w : ℤ) : ℂ) = 0
    rw [← Finset.mul_sum, ← Int.cast_sum, sgn_sum γ hγ, Int.cast_zero, mul_zero]
  · refine Finset.sum_eq_zero fun p _ => ?_
    have : ¬ p.2 = (a,α) + p.2 := fun e => h0 (by simpa using e.symm)
    simp [this]
/-! ### The closed matrix group -/

lemma B_star (a : Ω) (α γ : V) : B a α γ * star (B a α γ) = 1 := by
  rw [star_B, mul_smul_comm, B_B, smul_smul, add_neg_cancel, add_neg_cancel]
  have h : ∀ γ : V, γ + γ = 0 := by decide
  rw [h, B_zero, sgn_neg, ← Int.cast_mul, sgn_sq, Int.cast_one, one_smul]

lemma J0_inj : Injective (J0 (Ω := Ω)) := by
  intro x y h
  have h' : (fun p : Ω × V => x p.1) = fun p : Ω × V => y p.1 :=
    Matrix.blockDiagonal_injective (show Matrix.blockDiagonal (fun p : Ω × V => x p.1) =
      Matrix.blockDiagonal (fun p : Ω × V => y p.1) from h)
  funext i
  exact congr_fun h' (i,0)

/-- `±u` is in SU(2). -/
lemma signed (c : ℤ) (hc : c = 1 ∨ c = -1) (u : S.El) : ∃ v : S.El, S.mat v = (c : ℂ) • S.mat u := by
  rcases hc with rfl | rfl
  · exact ⟨u, by simp⟩
  · have hu : (-(u.val)).val.det = 1 := by
      change (-(S.mat u)).det = 1
      have h1 : (S.mat u).det = 1 := u.property
      rw [Matrix.det_neg, h1]; change (-1 : ℂ)^(Fintype.card (Fin 2)) * 1 = 1; simp
    refine ⟨⟨-u.val, hu⟩, ?_⟩
    change -(S.mat u) = _
    simp

variable (Ω)

def dimIdx : ℕ := Fintype.card (Idx Ω) - 1

lemma dimIdx_succ : dimIdx Ω + 1 = Fintype.card (Idx Ω) := by
  haveI : Nonempty (Idx Ω) := ⟨(⟨0, S.dimPos⟩, (0, 0))⟩
  exact Nat.succ_pred_eq_of_pos Fintype.card_pos

def ν : Idx Ω ≃ Fin (dimIdx Ω + 1) :=
  (Fintype.equivFin (Idx Ω)).trans (finCongr (dimIdx_succ Ω).symm)

def ρ : Matrix (Idx Ω) (Idx Ω) ℂ ≃ₐ[ℂ] Matrix (Fin (dimIdx Ω + 1)) (Fin (dimIdx Ω + 1)) ℂ :=
  Matrix.reindexAlgEquiv ℂ ℂ (ν Ω)

lemma star_ρ (M : Matrix (Idx Ω) (Idx Ω) ℂ) : star (ρ Ω M) = ρ Ω (star M) := rfl

lemma ρ_cont : Continuous (ρ Ω) := (ρ Ω).toLinearMap.continuous_of_finiteDimensional

lemma trace_ρ (M : Matrix (Idx Ω) (Idx Ω) ℂ) : (ρ Ω M).trace = M.trace := by
  change ∑ i, M ((ν Ω).symm i) ((ν Ω).symm i) = ∑ i, M i i
  exact Equiv.sum_comp (ν Ω).symm fun i => M i i

/-- The general element of the group. -/
def T (g : Ω → S.El) (a : Ω) (α γ : V) : Matrix (Fin (dimIdx Ω + 1)) (Fin (dimIdx Ω + 1)) ℂ :=
  ρ Ω (J0 (fun i => S.mat (g i)) * B a α γ)

lemma T_mem (g : Ω → S.El) (a : Ω) (α γ : V) : T Ω g a α γ ∈ GaugeU (dimIdx Ω) := by
  apply Matrix.mem_unitaryGroup_iff.mpr
  unfold T
  rw [star_ρ, star_mul, ← map_mul, star_J0,
    show J0 (fun i => S.mat (g i)) * B a α γ * (star (B a α γ) * J0 fun i => star (S.mat (g i))) =
      J0 (fun i => S.mat (g i)) * (B a α γ * star (B a α γ)) * J0 (fun i => star (S.mat (g i))) by
        simp only [mul_assoc], B_star, mul_one, ← map_mul]
  have : ((fun i => S.mat (g i)) * fun i => star (S.mat (g i))) = 1 := funext fun i => S.mat_mul_star (g i)
  rw [this, map_one, map_one]

lemma J0_smul (c : ℂ) (x : Ω → M2) : c • J0 x = J0 (fun i => c • x i) := (map_smul J0 c x).symm

lemma T_mul (g g' : Ω → S.El) (a a' : Ω) (α α' γ γ' : V) :
    ∃ g'', T Ω g a α γ * T Ω g' a' α' γ' = T Ω g'' (a+a') (α+α') (γ+γ') := by
  choose g'' h using fun i => signed (sgn γ α') (sgn_or γ α') (g i * g' (i - a))
  refine ⟨g'', ?_⟩
  unfold T
  rw [← map_mul]
  congr 1
  calc
    _ = J0 (fun i => S.mat (g i)) * (B a α γ * J0 (fun i => S.mat (g' i))) * B a' α' γ' := by simp only [mul_assoc]
    _ = J0 (fun i => S.mat (g i)) * J0 (fun i => S.mat (g' (i - a))) * (B a α γ * B a' α' γ') := by
      rw [B_J]; simp only [mul_assoc]
    _ = _ := by
      rw [B_B, mul_smul_comm, ← smul_mul_assoc, ← map_mul, J0_smul]
      congr 2
      funext i
      rw [h i, S.mat_mul]; rfl

lemma T_star (g : Ω → S.El) (a : Ω) (α γ : V) :
    ∃ g'', star (T Ω g a α γ) = T Ω g'' (-a) (-α) γ := by
  choose g'' h using fun i => signed (sgn γ α) (sgn_or γ α) (g (i - -a))⁻¹
  refine ⟨g'', ?_⟩
  unfold T
  rw [star_ρ, star_mul, star_J0, star_B, smul_mul_assoc, B_J, ← smul_mul_assoc, J0_smul]
  congr 3
  funext i
  rw [h i, S.mat_inv]

lemma T_cont (a : Ω) (α γ : V) : Continuous fun g : Ω → S.El => T Ω g a α γ := by
  refine (ρ_cont Ω).comp (Continuous.mul ?_ continuous_const)
  exact ((J0 (Ω := Ω)).toLinearMap.continuous_of_finiteDimensional).comp
    (continuous_pi fun i => S.continuous_mat.comp (continuous_apply i))

/-- **The copies group**, as a closed matrix group in the sense of the public files. -/
def groupe : Gauge where
  n := dimIdx Ω
  imageGroup := {
    carrier := {u | ∃ g a α γ, u.val = T Ω g a α γ}
    one_mem' := ⟨1,0,0,0, by
      change (1 : Matrix _ _ ℂ) = _
      unfold T
      rw [B_zero, mul_one, show (fun i : Ω => S.mat ((1 : Ω → S.El) i)) = 1 from funext fun _ => S.mat_one, map_one, map_one]⟩
    mul_mem' := by
      rintro u v ⟨g,a,α,γ,h⟩ ⟨g',a',α',γ',h'⟩
      obtain ⟨g'',e⟩ := T_mul Ω g g' a a' α α' γ γ'
      exact ⟨g'',_,_,_, by change u.val * v.val = _; rw [h, h', e]⟩
    inv_mem' := by
      rintro u ⟨g,a,α,γ,h⟩
      obtain ⟨g'',e⟩ := T_star Ω g a α γ
      exact ⟨g'',_,_,_, by change star u.val = _; rw [h, e]⟩ }
  closed_imageGroup := by
    have hc : IsClosed (⋃ b : Ω × V × V, range fun g : Ω → S.El => T Ω g b.1 b.2.1 b.2.2) :=
      isClosed_iUnion_of_finite fun b => (isCompact_range (T_cont Ω b.1 b.2.1 b.2.2)).isClosed
    convert hc.preimage (continuous_subtype_val (p := fun M => M ∈ GaugeU (dimIdx Ω))) using 1
    ext u
    constructor
    · rintro ⟨g,a,α,γ,h⟩
      exact Set.mem_iUnion.mpr ⟨(a,α,γ), g, h.symm⟩
    · intro hu
      obtain ⟨b,g,h⟩ := Set.mem_iUnion.mp hu
      exact ⟨g,b.1,b.2.1,b.2.2,h.symm⟩

/-- The copies group has the structure asked by the criterion. -/
def donnees : CopyData (groupe Ω) Ω where
  J := ((ρ Ω).toAlgHom.comp J0 : (Ω → M2) →ₐ[ℂ] Matrix (Fin (dimIdx Ω + 1)) (Fin (dimIdx Ω + 1)) ℂ)
  inj := (ρ Ω).injective.comp J0_inj
  has g := ⟨⟨⟨T Ω g 0 0 0, T_mem Ω g 0 0 0⟩, ⟨g,0,0,0,rfl⟩⟩, by
    change T Ω g 0 0 0 = ρ Ω (J0 (fun i => S.mat (g i)))
    unfold T; rw [B_zero, mul_one]⟩
  split := by
    rintro ⟨u,g,a,α,γ,h⟩
    by_cases h0 : a = 0 ∧ α = 0 ∧ γ = 0
    · obtain ⟨rfl,rfl,rfl⟩ := h0
      left
      refine ⟨g, ?_⟩
      change u.val = ρ Ω (J0 (fun i => S.mat (g i)))
      rw [h]; unfold T; rw [B_zero, mul_one]
    · right
      have ht : (T Ω g a α γ).trace = 0 := by
        unfold T; rw [trace_ρ]; exact trace_JB _ a α γ h0
      rw [← h] at ht
      exact ht
  moves i j := by
    refine ⟨⟨⟨T Ω 1 (j-i) 0 0, T_mem Ω 1 (j-i) 0 0⟩, ⟨1,_,_,_,rfl⟩⟩, fun x => ?_⟩
    have hT : T Ω 1 (j-i) 0 0 = ρ Ω (B (j-i) 0 0) := by
      unfold T
      rw [show (fun i : Ω => S.mat ((1 : Ω → S.El) i)) = 1 from funext fun _ => S.mat_one, map_one, one_mul]
    change T Ω 1 (j-i) 0 0 * ρ Ω (J0 (Pi.single i x)) * star (T Ω 1 (j-i) 0 0) = ρ Ω (J0 (Pi.single j x))
    rw [hT, star_ρ, ← map_mul, ← map_mul, B_J, mul_assoc, B_star, mul_one]
    congr 2
    funext l
    by_cases hl : l = j
    · subst hl; rw [sub_sub_cancel, Pi.single_eq_same, Pi.single_eq_same]
    · rw [Pi.single_eq_of_ne hl, Pi.single_eq_of_ne]
      intro e; apply hl
      have := congr_arg (· + (j - i)) e
      simpa using this

/-- **The copies group satisfies the weakened hypothesis of the renormalization proof.** -/
theorem groupe_simple : (groupe Ω).Simple := (donnees Ω).simple
end YM.Copies
