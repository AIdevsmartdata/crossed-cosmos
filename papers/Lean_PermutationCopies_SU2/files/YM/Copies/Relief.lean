import YM.Copies.Couleurs
import YM.Copies.Contrat

/-!
# NEW FILE. The fields of the sectors on `ℤ⁴` : the lift of one component, up to a gauge transformation

For a field of the copies theory above the seam field `holo s t`, with SU(2) variables `Z` on the components of the covering,
the lift to `ℤ⁴` based at `y` is a gauge transform of a field with values in `SU(2)^81`, whose copy `k` is a gauge transform of
`relief` (the lift of the component with the explicit signs of `Contrat.lean`), translated to the site above `(y,k)`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators

/-! ### Signs on `ℤ⁴` -/

lemma signe_deux {z z' : ℤ} (h : z = 1 ∨ z = -1) (h' : z' = 1 ∨ z' = -1) : z * z' = 1 ∨ z * z' = -1 := by
  rcases h with rfl | rfl <;> rcases h' with rfl | rfl <;> simp

/-- Two sign fields with the same plaquettes differ by a gauge transformation. -/
lemma signes_jauge {a a' : Cover → Axis → ℤ} (ha : ∀ z i, a z i = 1 ∨ a z i = -1) (ha' : ∀ z i, a' z i = 1 ∨ a' z i = -1)
    (h : ∀ z i j, i < j → a z i * a (z + step i) j * a (z + step j) i * a z j =
      a' z i * a' (z + step i) j * a' (z + step j) i * a' z j) :
    ∃ r : Cover → ℤ, (∀ z, r z = 1 ∨ r z = -1) ∧ ∀ z i, a' z i = r z * a z i * r (z + step i) := by
  let u : Links ℤ ℤˣ := fun e => if a e.1 e.2 * a' e.1 e.2 = 1 then 1 else -1
  have hu (z : Cover) (i : Axis) : ((u (z,i) : ℤˣ) : ℤ) = a z i * a' z i := by
    change ((if a z i * a' z i = 1 then (1:ℤˣ) else -1 : ℤˣ) : ℤ) = _
    rcases signe_deux (ha z i) (ha' z i) with h | h <;> rw [h] <;> simp
  have hf : ∀ p : Face ℤ, faceValue u p = 1 := by
    rintro ⟨z,⟨⟨i,j⟩,hij⟩⟩
    have hij : i < j := hij
    unfold faceValue
    rw [face_eq]
    apply Units.ext
    simp only [Units.val_mul, Int.units_inv_eq_self, Units.val_one, hu]
    have h1 := h z i j hij
    have sq (x : ℤ) (hx : x = 1 ∨ x = -1) : x * x = 1 := by rcases hx with rfl | rfl <;> norm_num
    calc _ = (a z i * a (z + step i) j * a (z + step j) i * a z j) *
          (a' z i * a' (z + step i) j * a' (z + step j) i * a' z j) := by ring
      _ = 1 := by
        rw [h1]
        exact sq _ (signe_deux (signe_deux (signe_deux (ha' _ _) (ha' _ _)) (ha' _ _)) (ha' _ _))
  refine ⟨fun z => ((travel u 0 (route 0 z 1) : ℤˣ) : ℤ), fun z => ?_, fun z i => ?_⟩
  · change ((travel u 0 (route 0 z 1) : ℤˣ) : ℤ) = 1 ∨ ((travel u 0 (route 0 z 1) : ℤˣ) : ℤ) = -1
    rcases Int.units_eq_one_or (travel u 0 (route 0 z 1)) with h | h <;> rw [h] <;> simp
  · change a' z i = ((travel u 0 (route 0 z 1) : ℤˣ) : ℤ) * a z i * ((travel u 0 (route 0 (z + step i) 1) : ℤˣ) : ℤ)
    have h1 := congr_arg (fun v : ℤˣ => (v : ℤ)) (poincare hf z i)
    simp only [Units.val_mul, hu] at h1
    rw [← h1]
    have sq (x : ℤ) (hx : x = 1 ∨ x = -1) : x * x = 1 := by rcases hx with rfl | rfl <;> norm_num
    have hk : ((travel u 0 (route 0 z 1) : ℤˣ) : ℤ) = 1 ∨ ((travel u 0 (route 0 z 1) : ℤˣ) : ℤ) = -1 := by
      rcases Int.units_eq_one_or (travel u 0 (route 0 z 1)) with h | h <;> rw [h] <;> simp
    have h2 := sq _ hk
    have h3 := sq _ (ha z i)
    calc a' z i = (((travel u 0 (route 0 z 1) : ℤˣ) : ℤ) * ((travel u 0 (route 0 z 1) : ℤˣ) : ℤ)) * (a z i * a z i) * a' z i := by rw [h2, h3]; ring
      _ = _ := by ring

/-- The same for fields. -/
lemma champs_jauge {a a' : Cover → Axis → ℤ} (ha : ∀ z i, a z i = 1 ∨ a z i = -1) (ha' : ∀ z i, a' z i = 1 ∨ a' z i = -1)
    (h : ∀ z i j, i < j → a z i * a (z + step i) j * a (z + step j) i * a z j =
      a' z i * a' (z + step i) j * a' (z + step j) i * a' z j) (V : CoverConfig S) :
    ∃ t : Cover → S.El, (fun e => el (a' e.1 e.2) * V e) = Lattice.gauge t (fun e => el (a e.1 e.2) * V e) := by
  obtain ⟨r,hr,h1⟩ := signes_jauge ha ha' h
  refine ⟨fun z => el (r z), ?_⟩
  funext ⟨z,i⟩
  change el (a' z i) * V (z,i) = el (r z) * (el (a z i) * V (z,i)) * (el (r (z + step i)))⁻¹
  rw [h1, el_inv, ← el_mul (signe_deux (hr z) (ha z i)) (hr _), ← el_mul (hr z) (ha z i)]
  calc _ = el (r z) * el (a z i) * (el (r (z + step i)) * V (z,i)) := by group
    _ = el (r z) * el (a z i) * (V (z,i) * el (r (z + step i))) := by rw [el_comm (r (z + step i)) (V (z,i))]
    _ = _ := by group

/-! ### The explicit signs -/

lemma plafond_succ {L : ℕ} (hL : 0 < L) (z : ℤ) : plafond (z+1) L = plafond z L + if (L:ℤ) ∣ z then 1 else 0 := by
  have hL' : (0:ℤ) < L := by exact_mod_cast hL
  have h1 := Int.emod_add_mul_ediv (-z) L
  have h2 := Int.emod_nonneg (-z) hL'.ne'
  have h3 := Int.emod_lt_of_pos (-z) hL'
  unfold plafond
  by_cases hd : (L:ℤ) ∣ z
  · rw [if_pos hd]
    have h0 : (-z) % (L:ℤ) = 0 := Int.emod_eq_zero_of_dvd (dvd_neg.mpr hd)
    have h4 : (-(z+1)) / (L:ℤ) = (-z)/(L:ℤ) - 1 := by
      have := (Int.ediv_emod_unique (a := -(z+1)) (r := (L:ℤ)-1) (q := (-z)/(L:ℤ) - 1) hL').mpr
        ⟨by rw [h0] at h1; linarith, by linarith, by linarith⟩
      exact this.1
    rw [h4]; ring
  · rw [if_neg hd]
    have h0 : (-z) % (L:ℤ) ≠ 0 := fun h => hd (dvd_neg.mp (Int.dvd_of_emod_eq_zero h))
    have h5 : 1 ≤ (-z) % (L:ℤ) := by omega
    have h4 : (-(z+1)) / (L:ℤ) = (-z)/(L:ℤ) := by
      have := (Int.ediv_emod_unique (a := -(z+1)) (r := (-z) % (L:ℤ) - 1) (q := (-z)/(L:ℤ)) hL').mpr
        ⟨by linarith, by linarith, by linarith⟩
      exact this.1
    rw [h4]; ring

def parite (m : ℤ) : ℤ := (-1)^m.natAbs
lemma parite_or (m : ℤ) : parite m = 1 ∨ parite m = -1 := neg_one_pow_eq_or ℤ _
lemma parite_succ (m : ℤ) : parite (m+1) = - parite m := by
  unfold parite
  rcases Int.even_or_odd m with h | h
  · have h1 : Odd (m+1).natAbs := Int.natAbs_odd.mpr h.add_one
    have h2 : Even m.natAbs := Int.natAbs_even.mpr h
    rw [h1.neg_one_pow, h2.neg_one_pow]
  · have h1 : Even (m+1).natAbs := Int.natAbs_even.mpr h.add_one
    have h2 : Odd m.natAbs := Int.natAbs_odd.mpr h
    rw [h1.neg_one_pow, h2.neg_one_pow]; norm_num

lemma signeZ_or (s : Bool) (L : Fin 4 → ℕ) (z : Cover) (μ : Axis) : signeZ s L z μ = 1 ∨ signeZ s L z μ = -1 := by
  unfold signeZ; split_ifs <;> first | exact parite_or _ | exact Or.inl rfl

/-- The plaquettes of the explicit signs. -/
lemma signeZ_face (s : Bool) (L : Fin 4 → ℕ) (hL : ∀ i, 0 < L i) (z : Cover) (i j : Axis) (hij : i < j) :
    signeZ s L z i * signeZ s L (z + step i) j * signeZ s L (z + step j) i * signeZ s L z j =
      if kap s i j = true ∧ (L i : ℤ) ∣ z i ∧ (L j : ℤ) ∣ z j then -1 else 1 := by
  have hne : ∀ (a m : Axis), a ≠ m → (z + step m : Cover) a = z a := fun a m h => by simp [step_apply, h]
  have heq : ∀ m : Axis, (z + step m : Cover) m = z m + 1 := fun m => by simp [step_apply]
  have e0 (z : Cover) : signeZ s L z 0 = 1 := rfl
  have e2 (z : Cover) : signeZ s L z 2 = 1 := rfl
  have e1 (z : Cover) : signeZ s L z 1 = if (L 1 : ℤ) ∣ z 1 then parite (plafond (z 0) (L 0)) else 1 := rfl
  have e3 (z : Cover) : signeZ s L z 3 = if s = true ∧ (L 3 : ℤ) ∣ z 3 then parite (plafond (z 2) (L 2)) else 1 := rfl
  have sq (x : ℤ) (hx : x = 1 ∨ x = -1) : x * x = 1 := by rcases hx with rfl | rfl <;> norm_num
  have hk0 : kap s 0 1 = true := by cases s <;> rfl
  have hk02 : kap s 0 2 = false := by cases s <;> rfl
  have hk03 : kap s 0 3 = false := by cases s <;> rfl
  have hk12 : kap s 1 2 = false := by cases s <;> rfl
  have hk13 : kap s 1 3 = false := by cases s <;> rfl
  have hk23 : kap s 2 3 = s := by cases s <;> rfl
  have pl : (i = 0 ∧ j = 1) ∨ (i = 0 ∧ j = 2) ∨ (i = 0 ∧ j = 3) ∨ (i = 1 ∧ j = 2) ∨ (i = 1 ∧ j = 3) ∨ (i = 2 ∧ j = 3) := by
    revert hij; revert i j; decide
  have key (m : ℤ) (l : ℕ) (hl : 0 < l) : parite (plafond (m+1) l) * parite (plafond m l) = if (l:ℤ) ∣ m then -1 else 1 := by
    rw [plafond_succ hl]
    by_cases h : (l:ℤ) ∣ m
    · rw [if_pos h, if_pos h, parite_succ, neg_mul, sq _ (parite_or _)]
    · rw [if_neg h, if_neg h, add_zero, sq _ (parite_or _)]
  rcases pl with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
  · rw [e0, e0, e1, e1, hne 1 0 (by decide), heq 0, hk0]
    by_cases h : (L 1 : ℤ) ∣ z 1
    · simp only [if_pos h, one_mul, mul_one, key _ _ (hL 0)]
      simp [h]
    · simp [h]
  · rw [e0, e0, e2, e2, hk02]; simp
  · rw [e0, e0, e3, e3, hne 3 0 (by decide), hne 2 0 (by decide), hk03]
    split_ifs <;> simp_all [sq _ (parite_or _)]
  · rw [e1, e1, e2, e2, hne 1 2 (by decide), hne 0 2 (by decide), hk12]
    split_ifs <;> simp_all [sq _ (parite_or _)]
  · rw [e1, e1, e3, e3, hne 1 3 (by decide), hne 0 3 (by decide), hne 3 1 (by decide), hne 2 1 (by decide), hk13]
    have a1 := sq _ (parite_or (plafond (z 0) (L 0)))
    have a2 := sq _ (parite_or (plafond (z 2) (L 2)))
    split_ifs <;> simp_all <;> nlinarith
  · rw [e2, e2, e3, e3, hne 3 2 (by decide), heq 2, hk23]
    cases s
    · simp
    · by_cases h : (L 3 : ℤ) ∣ z 3
      · simp only [true_and, if_pos h, one_mul, mul_one, key _ _ (hL 2)]
        simp [h]
      · simp [h]

lemma modulo_zero (L : Fin 4 → ℕ) (z : Cover) (i : Fin 4) : modulo L z i = 0 ↔ (L i : ℤ) ∣ z i :=
  ZMod.intCast_zmod_eq_zero_iff_dvd _ _

lemma modulo_add (L : Fin 4 → ℕ) (z z' : Cover) : modulo L (z + z') = modulo L z + modulo L z' := by
  funext i; exact Int.cast_add _ _
lemma modulo_step (L : Fin 4 → ℕ) (i : Axis) : modulo L (step i) = Pi.single i 1 := by
  funext j
  change (((step i : Cover) j : ℤ) : ZMod (L j)) = _
  rw [step_apply]
  by_cases h : j = i
  · subst h; simp
  · simp [h]
lemma modulo_rep {L : Fin 4 → ℕ} [∀ i, NeZero (L i)] (Y : PlanLean2.Site L) : modulo L (rep4 Y) = Y := by
  funext i
  change ((((Y i).val : ℕ) : ℤ) : ZMod (L i)) = Y i
  rw [Int.cast_natCast, ZMod.natCast_zmod_val]
end YM.Copies
