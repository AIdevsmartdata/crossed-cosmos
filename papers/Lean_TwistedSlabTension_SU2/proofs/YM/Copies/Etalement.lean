import YM.Copies.Relief

/-!
# NEW FILE. The rows of the density on the fields of a sector, copy by copy

`champ Fe s Z` is the field of the copies theory above the seam field `holo s t`, with SU(2) variables `Z` on the components.
`ligne_champ` : a row of transported curvatures of this field, in any signed channel, has as square norm the mean over the
copies of the same row on the lift of the component (`ligne` and `relief` of `Contrat.lean`).
`forme_champ` : the quadratic part of the exponent of the density is the mean of the forms `forme` of the components.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators

section general
variable {Ω : Type} [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω] {n : Side}

omit [Fintype Ω] [DecidableEq Ω] in
/-- A flat finite part has a primitive on `ℤ⁴`. -/
lemma primitive {s₀ : Edge (Site n) → Fin3 Ω} (hs : FlatPart s₀) (y : Site n) :
    ∃ κ : Cover → Fin3 Ω, κ 0 = 0 ∧ ∀ z i, κ (z + step i) = κ z + s₀ (wrap n z + y, i) := by
  let W : Links ℤ (Multiplicative (Fin3 Ω)) := fun e => Multiplicative.ofAdd (s₀ (wrap n e.1 + y, e.2))
  have hf : ∀ p : Face ℤ, faceValue W p = 1 := by
    rintro ⟨z,⟨⟨i,j⟩,hij⟩⟩
    unfold faceValue
    rw [face_eq]
    have h2 : s₀ (wrap n z + y, i) + s₀ (wrap n z + y + step i, j) =
      s₀ (wrap n z + y, j) + s₀ (wrap n z + y + step j, i) := hs (wrap n z + y, ⟨(i,j),hij⟩)
    have e (k : Axis) : wrap n (z + step k) + y = wrap n z + y + step k := by rw [map_add, wrap_step]; abel
    change Multiplicative.ofAdd (s₀ (wrap n z + y, i)) * Multiplicative.ofAdd (s₀ (wrap n (z + step i) + y, j)) *
      (Multiplicative.ofAdd (s₀ (wrap n (z + step j) + y, i)))⁻¹ * (Multiplicative.ofAdd (s₀ (wrap n z + y, j)))⁻¹ = 1
    rw [e, e, ← ofAdd_add, ← ofAdd_neg, ← ofAdd_neg, ← ofAdd_add, ← ofAdd_add, ← ofAdd_zero]
    congr 1
    rw [h2]; abel
  refine ⟨fun z => Multiplicative.toAdd (travel W 0 (route 0 z 1)), ?_, fun z i => ?_⟩
  · have : route (0:Cover) 0 1 = [] := by unfold route axisRoute; simp [straight, allAxes]
    change Multiplicative.toAdd (travel W 0 (route 0 0 1)) = 0
    rw [this]; rfl
  · have := congr_arg Multiplicative.toAdd (poincare hf z i)
    rw [toAdd_mul] at this
    exact this.symm

lemma mat_el {z : ℤ} (hz : z = 1 ∨ z = -1) (u : S.El) : S.mat (el z * u) = (z:ℂ) • S.mat u := by
  rcases hz with rfl | rfl
  · simp [el]
  · rw [show el (-1) = negOne by simp [el], mat_neg_mul]; simp

/-- Transport of a link by finite parts. -/
lemma elt_transport (a b : Fin3 Ω) (X : Ω → S.El) :
    elt 1 a * elt X b * (elt 1 (a+b))⁻¹ = emb Ω fun k => el (sg a b) * X (k - a.1) := by
  rw [mul_inv_eq_iff_eq_mul, ← elt_eq]
  apply mt_inj Ω
  rw [mt_mul, mt_elt, mt_elt, mt_elt, T_T, T_pauli]
  unfold T
  rw [map_mul]
  have h : (fun i => S.mat (el (sg a b) * X (i - a.1))) = fun i => (sg a b : ℂ) • S.mat ((1 : Ω → S.El) i * X (i - a.1)) := by
    funext i; rw [mat_el (sg_or a b)]; simp
  rw [h, ← J0_smul, map_smul, smul_mul_assoc]

omit [Fintype Ω] [DecidableEq Ω] in
/-- The Pauli signs around a face, after transport. -/
lemma sg_transport (κ b₁ b₂ b₃ b₄ : Fin3 Ω) (h : b₁ + b₂ = b₄ + b₃) :
    sg κ b₁ * sg (κ + b₁) b₂ * sg (κ + b₄) b₃ * sg κ b₄ = sg b₁ b₂ * sg b₄ b₃ := by
  have h1 : b₁.2.1 + b₂.2.1 = b₄.2.1 + b₃.2.1 := congr_arg (fun x : Fin3 Ω => x.2.1) h
  have h2 : sgn κ.2.2 b₁.2.1 * sgn κ.2.2 b₂.2.1 = sgn κ.2.2 b₄.2.1 * sgn κ.2.2 b₃.2.1 := by
    rw [← sgn_add, ← sgn_add, h1]
  unfold sg
  change sgn κ.2.2 b₁.2.1 * sgn (κ.2.2 + b₁.2.2) b₂.2.1 * sgn (κ.2.2 + b₄.2.2) b₃.2.1 * sgn κ.2.2 b₄.2.1 = _
  rw [sgn_add_left, sgn_add_left]
  calc _ = (sgn κ.2.2 b₁.2.1 * sgn κ.2.2 b₂.2.1) * (sgn κ.2.2 b₄.2.1 * sgn κ.2.2 b₃.2.1) * (sgn b₁.2.2 b₂.2.1 * sgn b₄.2.2 b₃.2.1) := by ring
    _ = _ := by
      rw [h2, mul_mul_mul_comm (sgn κ.2.2 b₄.2.1), sgn_sq, sgn_sq]; ring
end general

variable {n : Side} {r : ℕ} [NeZero r] {C : Type} [Fintype C] {t : ZMod 9} (Fe : Feuilles r C t)

/-- The field of the copies theory with SU(2) variables `Z` on the components of the covering. -/
def champ (s : Bool) (Z : C × Lien (big n.val r) → S.El) : Config (groupe Om) n :=
  fun e => elt (spread Fe s Z e) (seam n (holo s t) e)

/-- One component. -/
def compo (Z : C × Lien (big n.val r) → S.El) (c : C) : Lien (big n.val r) → S.El := fun l => Z (c,l)

/-- **The lift to `ℤ⁴` of a field of a sector.** -/
theorem lift_form (s : Bool) (Z : C × Lien (big n.val r) → S.El) (y : Site n) :
    ∃ (g : Cover → (groupe Om).El) (w : Links ℤ (Om → S.El)),
      Lattice.gauge g (expandAt y (champ Fe s Z)) = (fun e => emb Om (w e)) ∧
      ∀ k : Om, ∃ t' : Cover → S.El, (fun e => w e k) = Lattice.gauge t'
        (translate (rep4 (idx Fe (y,k)).2) (relief s (big n.val r) (compo Z (idx Fe (y,k)).1))) := by
  obtain ⟨κ,hκ0,hκ⟩ := primitive (seam_flat (n := n) (holo s t)) y
  refine ⟨fun z => elt 1 (κ z), fun e k => el (sg (κ e.1) (seam n (holo s t) (wrap n e.1 + y, e.2))) *
    spread Fe s Z (wrap n e.1 + y, e.2) (k - (κ e.1).1), ?_, fun k => ?_⟩
  · funext ⟨z,i⟩
    change elt 1 (κ z) * elt (spread Fe s Z (wrap n z + y, i)) (seam n (holo s t) (wrap n z + y, i)) *
      (elt 1 (κ (z + step i)))⁻¹ = _
    rw [hκ]; exact elt_transport _ _ _
  · have hw (z : Cover) (j : Axis) : wrap n (z + step j) + y = wrap n z + y + step j := by rw [map_add, wrap_step]; abel
    have hk (z : Cover) (j : Axis) : k - (κ (z + step j)).1 = k - (κ z).1 - (seam n (holo s t) (wrap n z + y, j)).1 := by
      rw [hκ, Prod.fst_add]; abel
    have hstep (z : Cover) (j : Axis) : idx Fe (wrap n (z + step j) + y, k - (κ (z + step j)).1) =
        ((idx Fe (wrap n z + y, k - (κ z).1)).1, (idx Fe (wrap n z + y, k - (κ z).1)).2 + Pi.single j 1) := by
      rw [hw, hk]; exact idx_step Fe s (wrap n z + y) j (k - (κ z).1)
    have hpl (z : Cover) : idx Fe (wrap n z + y, k - (κ z).1) =
        ((idx Fe (y,k)).1, (idx Fe (y,k)).2 + modulo (big n.val r) z) := by
      have h1 := const_of_steps (fun z => ((idx Fe (wrap n z + y, k - (κ z).1)).1,
          (idx Fe (wrap n z + y, k - (κ z).1)).2 - modulo (big n.val r) z)) (fun z j => by
        rw [hstep, modulo_add, modulo_step]
        refine Prod.ext rfl ?_
        change _ + _ - (_ + _) = _ - _
        abel) z
      have m0 : modulo (big n.val r) 0 = 0 := by funext i; exact Int.cast_zero
      rw [map_zero, zero_add, hκ0, m0, sub_zero] at h1
      have h2 : k - (0 : Fin3 Om).1 = k := sub_zero k
      rw [h2] at h1
      have h4 : (idx Fe (wrap n z + y, k - (κ z).1)).1 = (idx Fe (y,k)).1 := (Prod.mk.inj h1).1
      refine Prod.ext h4 ?_
      have h3 : (idx Fe (wrap n z + y, k - (κ z).1)).2 - modulo (big n.val r) z = (idx Fe (y,k)).2 := (Prod.mk.inj h1).2
      change _ = (idx Fe (y,k)).2 + modulo (big n.val r) z
      rw [← h3]; abel
    -- the two sign fields
    let L := big n.val r
    let c := (idx Fe (y,k)).1
    let Y := (idx Fe (y,k)).2
    have hL (i : Fin 4) : 0 < L i := Nat.pos_of_ne_zero (NeZero.ne _)
    let a : Cover → Axis → ℤ := fun z i => sg (κ z) (seam n (holo s t) (wrap n z + y, i)) * eta Fe s (wrap n z + y) i (k - (κ z).1)
    let a' : Cover → Axis → ℤ := fun z i => signeZ s L (z + rep4 Y) i
    let V : CoverConfig S := fun e => Z (c, (Y + modulo L e.1, e.2))
    have ha (z : Cover) (i : Axis) : a z i = 1 ∨ a z i = -1 := signe_deux (sg_or _ _) (eta_or ..)
    have ha' (z : Cover) (i : Axis) : a' z i = 1 ∨ a' z i = -1 := signeZ_or ..
    have hfa (z : Cover) (i j : Axis) (hij : i < j) : a z i * a (z + step i) j * a (z + step j) i * a z j =
        a' z i * a' (z + step i) j * a' (z + step j) i * a' z j := by
      have e1 := eta_face Fe s (wrap n z + y) i j hij (k - (κ z).1)
      have e2 := signeZ_face s L hL (z + rep4 Y) i j hij
      have e3 := sg_transport (κ z) (seam n (holo s t) (wrap n z + y, i)) (seam n (holo s t) (wrap n z + y + step i, j))
        (seam n (holo s t) (wrap n z + y + step j, i)) (seam n (holo s t) (wrap n z + y, j))
        (seam_flat (n := n) (holo s t) (wrap n z + y, ⟨(i,j),hij⟩))
      have h2 : a' z i * a' (z + step i) j * a' (z + step j) i * a' z j =
          if kap s i j = true ∧ (L i : ℤ) ∣ (z + rep4 Y) i ∧ (L j : ℤ) ∣ (z + rep4 Y) j then -1 else 1 := by
        rw [← e2]
        change signeZ s L (z + rep4 Y) i * signeZ s L (z + step i + rep4 Y) j * signeZ s L (z + step j + rep4 Y) i * signeZ s L (z + rep4 Y) j = _
        rw [show z + step i + rep4 Y = z + rep4 Y + step i by abel, show z + step j + rep4 Y = z + rep4 Y + step j by abel]
      have hm (i : Fin 4) : (L i : ℤ) ∣ (z + rep4 Y) i ↔ (Y + modulo L z) i = 0 := by
        rw [← modulo_zero, modulo_add, modulo_rep, add_comm]
      rw [h2]
      simp only [hm]
      rw [hpl z] at e1
      rw [← e1]
      change sg (κ z) (seam n (holo s t) (wrap n z + y, i)) * eta Fe s (wrap n z + y) i (k - (κ z).1) *
        (sg (κ (z + step i)) (seam n (holo s t) (wrap n (z + step i) + y, j)) * eta Fe s (wrap n (z + step i) + y) j (k - (κ (z + step i)).1)) *
        (sg (κ (z + step j)) (seam n (holo s t) (wrap n (z + step j) + y, i)) * eta Fe s (wrap n (z + step j) + y) i (k - (κ (z + step j)).1)) *
        (sg (κ z) (seam n (holo s t) (wrap n z + y, j)) * eta Fe s (wrap n z + y) j (k - (κ z).1)) = _
      rw [hk, hk, hw, hw, hκ, hκ]
      change _ = (sg (seam n (holo s t) (wrap n z + y, i)) (seam n (holo s t) (wrap n z + y + step i, j)) *
        sg (seam n (holo s t) (wrap n z + y, j)) (seam n (holo s t) (wrap n z + y + step j, i))) * _
      rw [← e3]; ring
    obtain ⟨t',ht⟩ := champs_jauge ha' ha (fun z i j hij => (hfa z i j hij).symm) V
    refine ⟨t', ?_⟩
    have g1 : (fun e : Cover × Axis => el (sg (κ e.1) (seam n (holo s t) (wrap n e.1 + y, e.2))) *
        spread Fe s Z (wrap n e.1 + y, e.2) (k - (κ e.1).1)) = fun e => el (a e.1 e.2) * V e := by
      funext ⟨z,i⟩
      change el (sg (κ z) _) * (el (eta Fe s (wrap n z + y) i (k - (κ z).1)) * Z (linkE Fe ((wrap n z + y, i), k - (κ z).1))) = _
      rw [linkE_apply, hpl, ← mul_assoc, el_mul (sg_or _ _) (eta_or ..)]
    have g2 : translate (rep4 Y) (relief s L (compo Z c)) = fun e => el (a' e.1 e.2) * V e := by
      funext ⟨z,i⟩
      change el (signeZ s L (z + rep4 Y) i) * Z (c, (modulo L (z + rep4 Y), i)) = el (signeZ s L (z + rep4 Y) i) * Z (c, (Y + modulo L z, i))
      rw [modulo_add, modulo_rep, add_comm (modulo L z) Y]
    change (fun e : Cover × Axis => el (sg (κ e.1) (seam n (holo s t) (wrap n e.1 + y, e.2))) *
        spread Fe s Z (wrap n e.1 + y, e.2) (k - (κ e.1).1)) = Lattice.gauge t' (translate (rep4 Y) (relief s L (compo Z c)))
    rw [g1, g2, ht]

lemma card_Om : (Fintype.card Om : ℝ) = 81 := by
  have : Fintype.card Om = 81 := by rw [Fintype.card_prod, ZMod.card]
  rw [this]; norm_num

/-- **A row of the density on a field of a sector.** -/
theorem ligne_champ {row : PlaqAxes → ℕ → (ℝ × Slot)} (hr : Sommable row) (s : Bool) (Z : C × Lien (big n.val r) → S.El)
    (σ : Signed) (y : Site n) (q : PlaqAxes) :
    ‖ligneG row σ (expandAt y (champ Fe s Z)) q‖^2 =
      (81:ℝ)⁻¹ * ∑ k : Om, ‖ligne row σ (relief s (big n.val r) (compo Z (idx Fe (y,k)).1)) (rep4 (idx Fe (y,k)).2) q‖^2 := by
  obtain ⟨g,w,h1,h2⟩ := lift_form Fe s Z y
  rw [← ligneG_norm hr σ g, h1, ligneG_emb hr σ w q, card_Om]
  congr 1
  refine Finset.sum_congr rfl fun k _ => ?_
  obtain ⟨t',ht⟩ := h2 k
  rw [ht, ligneG_norm hr σ t']; rfl

/-- **The price of a plaquette of a field of a sector.** -/
theorem price_champ (s : Bool) (Z : C × Lien (big n.val r) → S.El) (y : Site n) (q : PlaqAxes) :
    (groupe Om).price (faceValue (champ Fe s Z) (y,q)) = (81:ℝ)⁻¹ * ∑ k : Om,
      S.price (coin s (idx Fe (y,k)).2 q.val.1 q.val.2 * plaq (compo Z (idx Fe (y,k)).1) (idx Fe (y,k)).2 q.val.1 q.val.2) := by
  obtain ⟨⟨i,j⟩,hij⟩ := q
  have h1 : (groupe Om).price (faceValue (champ Fe s Z) (y,⟨(i,j),hij⟩)) = (Fintype.card Om : ℝ)⁻¹ *
      ∑ k, priceZ (twist (seam n (holo s t)) (y,⟨(i,j),hij⟩)) (coverPlaq (seam n (holo s t)) (spread Fe s Z) (y,⟨(i,j),hij⟩) k) := by
    unfold faceValue
    rw [face_eq]
    exact price_lift _ _ _ _ _ _ _ _ (seam_flat (n := n) (holo s t) (y,⟨(i,j),hij⟩))
  rw [h1, card_Om]
  congr 1
  exact Finset.sum_congr rfl fun k _ => cover_plaq Fe s Z y i j hij k

/-- Sites of the small torus with a copy, and sites of the components. -/
lemma somme_composantes (f : C → PlanLean2.Site (big n.val r) → ℝ) :
    ∑ y : Site n, ∑ k : Om, f (idx Fe (y,k)).1 (idx Fe (y,k)).2 = ∑ c, ∑ Y, f c Y := by
  rw [← Fintype.sum_prod_type (fun p : Site n × Om => f (idx Fe p).1 (idx Fe p).2),
    ← Fintype.sum_prod_type (fun p : C × PlanLean2.Site (big n.val r) => f p.1 p.2)]
  exact (Equiv.ofBijective (idx (n := n) Fe) (idx_bij Fe)).sum_comp (fun p => f p.1 p.2)

/-- A signed permutation moves the sites of the torus. -/
def tourne (n : Side) (σ : Signed) : Equiv.Perm (Site n) := Equiv.ofBijective (affine σ 0)
  ((Finite.injective_iff_bijective).mp fun x y h => by
    unfold affine at h; exact σ.act_injective (add_right_cancel h))

/-- The quadratic part of the exponent of a density, for healthy fields. -/
def quad (c : ℝ) (R : PathData (groupe Om)) (U : Config (groupe Om) n) : ℝ :=
  c * energy U + (1/768) * ∑ σ : Signed, ∑ p : Face (Per n), ‖R.ell (pull σ 0 U) p‖^2

lemma ell_ligne {G : Gauge} (R : PathData G) (U : Config G n) (σ : Signed) (x : Site n) (q : PlaqAxes) :
    R.ell (pull σ 0 U) (x,q) = ligneG R.row σ (expandAt (affine σ 0 x) U) q := by
  unfold PathData.ell PathData.ellTerms Slot.atSite ligneG
  simp only [expandAt_pull]

/-- **The quadratic part is the mean of the forms of the components.** -/
theorem quad_champ (c : ℝ) {R : PathData (groupe Om)} (hr : Sommable R.row) (s : Bool) (Z : C × Lien (big n.val r) → S.El) :
    quad c R (champ Fe s Z) = (81:ℝ)⁻¹ * ∑ c', forme c R.row s (big n.val r) (compo Z c') := by
  let A : C → PlanLean2.Site (big n.val r) → PlaqAxes → ℝ := fun c' Y q =>
    S.price (coin s Y q.val.1 q.val.2 * plaq (compo Z c') Y q.val.1 q.val.2)
  let B : Signed → C → PlanLean2.Site (big n.val r) → PlaqAxes → ℝ := fun σ c' Y q =>
    ‖ligne R.row σ (relief s (big n.val r) (compo Z c')) (rep4 Y) q‖^2
  have h1 : energy (champ Fe s Z) = (81:ℝ)⁻¹ * ∑ c', ∑ Y, ∑ q, A c' Y q := by
    unfold energy
    rw [Fintype.sum_prod_type, ← somme_composantes Fe fun c' Y => ∑ q, A c' Y q, Finset.mul_sum]
    refine Finset.sum_congr rfl fun y _ => ?_
    rw [Finset.sum_comm, Finset.mul_sum]
    exact Finset.sum_congr rfl fun q _ => price_champ Fe s Z y q
  have h2 (σ : Signed) : ∑ p : Face (Per n), ‖R.ell (pull σ 0 (champ Fe s Z)) p‖^2 = (81:ℝ)⁻¹ * ∑ c', ∑ Y, ∑ q, B σ c' Y q := by
    rw [Fintype.sum_prod_type, ← somme_composantes Fe fun c' Y => ∑ q, B σ c' Y q, Finset.mul_sum]
    rw [← Equiv.sum_comp (tourne n σ) fun y => (81:ℝ)⁻¹ * ∑ k : Om, ∑ q, B σ (idx Fe (y,k)).1 (idx Fe (y,k)).2 q]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [Finset.sum_comm, Finset.mul_sum]
    refine Finset.sum_congr rfl fun q _ => ?_
    rw [ell_ligne]; exact ligne_champ Fe hr s Z σ (affine σ 0 x) q
  unfold quad
  rw [h1, Finset.sum_congr rfl fun σ _ => h2 σ]
  have h4 : ∑ c', forme c R.row s (big n.val r) (compo Z c') =
      c * ∑ c', ∑ Y, ∑ q, A c' Y q + (1/768) * ∑ σ, ∑ c', ∑ Y, ∑ q, B σ c' Y q := by
    have h5 : ∑ σ, ∑ c', ∑ Y, ∑ q, B σ c' Y q = ∑ c', ∑ Y, ∑ q, ∑ σ, B σ c' Y q := by
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun c' _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun Y _ => ?_
      exact Finset.sum_comm
    rw [h5]
    simp only [Finset.mul_sum, ← Finset.sum_add_distrib]
    unfold forme
    refine Finset.sum_congr rfl fun c' _ => Finset.sum_congr rfl fun Y _ => Finset.sum_congr rfl fun q _ => ?_
    rw [Finset.mul_sum]
  rw [h4, ← Finset.mul_sum]; ring
end YM.Copies
