import YM.Copies.Groupe
import YM.Copies.Secteur

/-!
# NEW FILE. The identity component of the copies group is the centralizer of a finite set

`K Ω` is the subgroup `SU(2)^Ω`. It is normal. Outside of it the price of a group element is exactly one.
The quotient map and the finite set `F Ω` (signs on the copies, and the Pauli matrices) satisfy `Detects`,
so `sector_kept` applies to the copies group: the sector of a flat finite part does not move in a blocking
step, for every tag and every field.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open Matrix Function
open scoped Matrix.Norms.Frobenius

variable (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

lemma V_two : ∀ γ : V, γ + γ = 0 := by decide

/-- The matrix of a group element, with the explicit size of the indices. -/
def mt (u : (groupe Ω).El) : Matrix (Fin (dimIdx Ω + 1)) (Fin (dimIdx Ω + 1)) ℂ := u.val.val
lemma mt_mul (u v : (groupe Ω).El) : mt Ω (u*v) = mt Ω u * mt Ω v := rfl
lemma mt_inv (u : (groupe Ω).El) : mt Ω u⁻¹ = star (mt Ω u) := rfl
lemma mt_one : mt Ω 1 = 1 := rfl
lemma mt_inj : Injective (mt Ω) := (groupe Ω).mat_injective
lemma mt_form (u : (groupe Ω).El) : ∃ g a α γ, mt Ω u = T Ω g a α γ := u.property
lemma mt_exists (g : Ω → S.El) (a : Ω) (α γ : V) : ∃ u : (groupe Ω).El, mt Ω u = T Ω g a α γ :=
  ⟨⟨⟨T Ω g a α γ, T_mem Ω g a α γ⟩, ⟨g,a,α,γ,rfl⟩⟩, rfl⟩

lemma T_plain (g : Ω → S.El) : T Ω g 0 0 0 = ρ Ω (J0 fun i => S.mat (g i)) := by
  unfold T; rw [B_zero, mul_one]
lemma T_pauli (a : Ω) (α γ : V) : T Ω 1 a α γ = ρ Ω (B a α γ) := by
  unfold T
  rw [show (fun i : Ω => S.mat ((1 : Ω → S.El) i)) = 1 from funext fun _ => S.mat_one, map_one, one_mul]
lemma T_one : T Ω 1 0 0 0 = 1 := by rw [T_pauli, B_zero, map_one]

/-- `SU(2)^Ω` inside the copies group. -/
def K : Subgroup (groupe Ω).El where
  carrier := {u | ∃ g : Ω → S.El, mt Ω u = T Ω g 0 0 0}
  one_mem' := ⟨1, by rw [mt_one, T_one]⟩
  mul_mem' := by
    rintro u v ⟨g,h⟩ ⟨g',h'⟩
    obtain ⟨g'',e⟩ := T_mul Ω g g' 0 0 0 0 0 0
    exact ⟨g'', by rw [mt_mul, h, h', e]; simp only [add_zero]⟩
  inv_mem' := by
    rintro u ⟨g,h⟩
    obtain ⟨g'',e⟩ := T_star Ω g 0 0 0
    exact ⟨g'', by rw [mt_inv, h, e]; simp only [neg_zero]⟩

lemma mem_K {u : (groupe Ω).El} : u ∈ K Ω ↔ ∃ g : Ω → S.El, mt Ω u = T Ω g 0 0 0 := Iff.rfl

instance K_normal : (K Ω).Normal := by
  constructor
  rintro n ⟨g,hn⟩ u
  obtain ⟨h,a,α,γ,hu⟩ := mt_form Ω u
  obtain ⟨g1,e1⟩ := T_mul Ω h g a 0 α 0 γ 0
  obtain ⟨g2,e2⟩ := T_star Ω h a α γ
  obtain ⟨g3,e3⟩ := T_mul Ω g1 g2 (a+0) (-a) (α+0) (-α) (γ+0) γ
  refine ⟨g3, ?_⟩
  rw [mt_mul, mt_mul, mt_inv, hu, hn, e1, e2, e3]
  simp only [add_zero, add_neg_cancel, V_two]

/-- Outside the identity component the price is exactly one, whatever the SU(2) variables are. -/
theorem price_one (u : (groupe Ω).El) (hu : u ∉ K Ω) : (groupe Ω).price u = 1 := by
  obtain ⟨g,a,α,γ,h⟩ := mt_form Ω u
  have h0 : ¬ (a = 0 ∧ α = 0 ∧ γ = 0) := by
    rintro ⟨rfl,rfl,rfl⟩
    exact hu ⟨g,h⟩
  have ht : (mt Ω u).trace = 0 := by
    rw [h]; unfold T; rw [trace_ρ]; exact trace_JB _ a α γ h0
  unfold Gauge.price
  rw [show ((groupe Ω).mat u).trace = 0 from ht]
  simp

/-- Signs on the copies, and Pauli matrices. -/
def F : Set (groupe Ω).El :=
  {f | ∃ z : Ω → ℤ, (∀ i, z i = 1 ∨ z i = -1) ∧ mt Ω f = ρ Ω (J0 fun i => ((z i : ℤ) : ℂ) • (1 : M2))} ∪
  {f | ∃ α γ : V, mt Ω f = ρ Ω (B 0 α γ)}

lemma sgn_detects : ∀ α γ : V, (∀ α' γ' : V, sgn γ α' = sgn γ' α) → α = 0 ∧ γ = 0 := by decide

lemma commute_iff (a u : (groupe Ω).El) (M N : Matrix (Idx Ω) (Idx Ω) ℂ) (ha : mt Ω a = ρ Ω M)
    (hu : mt Ω u = ρ Ω N) : a * u = u * a ↔ M * N = N * M := by
  constructor
  · intro h
    have h' := congr_arg (mt Ω) h
    rw [mt_mul, mt_mul, ha, hu, ← map_mul, ← map_mul] at h'
    exact (ρ Ω).injective h'
  · intro h
    apply mt_inj Ω
    rw [mt_mul, mt_mul, ha, hu, ← map_mul, ← map_mul, h]

lemma signs_exist (z : Ω → ℤ) (hz : ∀ i, z i = 1 ∨ z i = -1) :
    ∃ f : (groupe Ω).El, mt Ω f = ρ Ω (J0 fun i => ((z i : ℤ) : ℂ) • (1 : M2)) := by
  choose g h using fun i => signed (z i) (hz i) 1
  obtain ⟨u,hu⟩ := mt_exists Ω g 0 0 0
  refine ⟨u, ?_⟩
  rw [hu, T_plain]; congr 2; funext i; rw [h i, S.mat_one]

lemma pauli_exist (α γ : V) : ∃ f : (groupe Ω).El, mt Ω f = ρ Ω (B 0 α γ) := by
  obtain ⟨u,hu⟩ := mt_exists Ω 1 0 α γ
  exact ⟨u, by rw [hu, T_pauli]⟩

/-- **The identity component is the centralizer of a finite set.** -/
theorem detects : Detects (QuotientGroup.mk' (K Ω)) (F Ω) := by
  constructor
  · intro u hu f hf
    obtain ⟨g,hg⟩ := (QuotientGroup.eq_one_iff u).mp hu
    rw [T_plain] at hg
    rcases hf with ⟨z,-,h⟩ | ⟨α,γ,h⟩
    · refine (commute_iff Ω f u _ _ h hg).mpr ?_
      rw [← map_mul, ← map_mul]
      congr 1; funext i
      change ((z i : ℤ) : ℂ) • (1 : M2) * S.mat (g i) = S.mat (g i) * (((z i : ℤ) : ℂ) • (1 : M2))
      rw [smul_mul_assoc, mul_smul_comm, one_mul, mul_one]
    · refine (commute_iff Ω f u _ _ h hg).mpr ?_
      rw [B_J]; simp only [sub_zero]
  · intro u hu
    obtain ⟨g,a,α,γ,h⟩ := mt_form Ω u
    have hu' : mt Ω u = ρ Ω (J0 (fun i => S.mat (g i)) * B a α γ) := h
    -- the translation is zero
    have ha : a = 0 := by
      let z : Ω → ℤ := fun i => if i = 0 then -1 else 1
      have hz : ∀ i, z i = 1 ∨ z i = -1 := fun i => by
        change (if i = 0 then (-1:ℤ) else 1) = 1 ∨ (if i = 0 then (-1:ℤ) else 1) = -1
        split <;> simp
      obtain ⟨f,hf⟩ := signs_exist Ω z hz
      have hc := (commute_iff Ω f u _ _ hf hu').mp (hu f (Or.inl ⟨z,hz,hf⟩))
      have h1 := congr_arg (· * star (B a α γ)) hc
      simp only [mul_assoc, B_star, mul_one] at h1
      rw [← mul_assoc (B a α γ), B_J, mul_assoc, B_star, mul_one, ← map_mul, ← map_mul] at h1
      have h2 := congr_fun (J0_inj h1) 0
      change ((z 0 : ℤ) : ℂ) • (1 : M2) * S.mat (g 0) = S.mat (g 0) * (((z (0 - a) : ℤ) : ℂ) • (1 : M2)) at h2
      rw [smul_mul_assoc, mul_smul_comm, one_mul, mul_one] at h2
      have h3 := congr_arg (· * star (S.mat (g 0))) h2
      simp only [smul_mul_assoc, S.mat_mul_star] at h3
      have h4 : ((z 0 : ℤ) : ℂ) = ((z (0 - a) : ℤ) : ℂ) := by
        have := congr_fun (congr_fun h3 ⟨0,S.dimPos⟩) ⟨0,S.dimPos⟩
        simpa using this
      have h5 : z 0 = z (0 - a) := by exact_mod_cast h4
      by_contra hne
      have : (0 - a) ≠ 0 := by simpa using hne
      simp only [z, if_true, if_neg this] at h5
      omega
    subst ha
    have hs : ∀ α' γ' : V, sgn γ α' = sgn γ' α := by
      intro α' γ'
      obtain ⟨f,hf⟩ := pauli_exist Ω α' γ'
      have hc := (commute_iff Ω f u _ _ hf hu').mp (hu f (Or.inr ⟨α',γ',hf⟩))
      rw [← mul_assoc, B_J, mul_assoc, mul_assoc] at hc
      simp only [sub_zero] at hc
      have h1 := congr_arg (star (J0 fun i => S.mat (g i)) * ·) hc
      simp only [← mul_assoc] at h1
      rw [star_J0, ← map_mul, show ((fun i => star (S.mat (g i))) * fun i => S.mat (g i)) = 1 from
        funext fun i => S.mat_star_mul (g i), map_one, one_mul, one_mul, B_B, B_B, add_comm α' α, add_comm γ' γ] at h1
      have h2 := congr_arg (· * star (B (0+0 : Ω) (α+α') (γ+γ'))) h1
      simp only [smul_mul_assoc, B_star] at h2
      have h3 := congr_fun (congr_fun h2 (⟨0,S.dimPos⟩,0)) (⟨0,S.dimPos⟩,0)
      have h4 : ((sgn γ' α : ℤ) : ℂ) = ((sgn γ α' : ℤ) : ℂ) := by simpa using h3
      exact (by exact_mod_cast h4 : sgn γ' α = sgn γ α').symm
    obtain ⟨rfl,rfl⟩ := sgn_detects α γ hs
    exact (QuotientGroup.eq_one_iff _).mpr ⟨g,h⟩
end YM.Copies
