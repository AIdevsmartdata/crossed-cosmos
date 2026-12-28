/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Proofs that the definitions mean what the text says; the proposition restated in Mathlib terms.
Part 17 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Checks
/-! # Ce que disent les définitions, pour un lecteur extérieur

Lean garantit les preuves, pas le sens des définitions de `Model.lean`. Ce fichier relie ces définitions aux objets usuels de Mathlib et aux formules du texte publié
(doi 10.5281/zenodo.25694870). Rien ici ne sert à démontrer `Ecran.proposition_2_1` ; tout sert à la lire. Le § 7 la récrit sans `moyV`, `margeU` ni `distance`. -/
open MeasureTheory Filter Topology
open scoped BigOperators Matrix
noncomputable section
namespace Ecran.Fidelite
variable {d : ℕ} {N : Fin d → ℕ}

/-! ## 1. Le groupe : quaternions unitaires et matrices de SU(2) -/

/-- Les éléments de `SU2` sont les points de la sphère `S³`. -/
theorem mem_SU2 (q : HH) : q ∈ unitary HH ↔ q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 = 1 := by
  rw [Unitary.mem_iff, Quaternion.star_mul_self, Quaternion.self_mul_star, and_self, ← Quaternion.normSq_def', ← Quaternion.coe_one, Quaternion.coe_inj]

/-- L'identification usuelle : `a + bi + cj + dk` devient la matrice `[[a + bi, c + di], [-c + di, a - bi]]`. -/
def mat (q : HH) : Matrix (Fin 2) (Fin 2) ℂ := !![⟨q.re, q.imI⟩, ⟨q.imJ, q.imK⟩; ⟨-q.imJ, q.imK⟩, ⟨q.re, -q.imI⟩]

theorem mat_mul (p q : HH) : mat (p * q) = mat p * mat q := by
  ext i j; fin_cases i <;> fin_cases j <;> (apply Complex.ext <;> simp [mat, Matrix.mul_apply, Fin.sum_univ_two] <;> ring)
theorem mat_star (q : HH) : mat (star q) = (mat q)ᴴ := by
  ext i j; fin_cases i <;> fin_cases j <;> (apply Complex.ext <;> simp [mat])
theorem mat_one : mat 1 = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> (apply Complex.ext <;> simp [mat])
theorem mat_det (q : HH) : (mat q).det = (q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 : ℝ) := by
  rw [Matrix.det_fin_two]
  apply Complex.ext <;> simp [mat, -Complex.ofReal_add, -Complex.ofReal_pow] <;> ring

/-- La trace est réelle, et vaut deux fois la partie réelle du quaternion : « `Re g = ½ tr g` », page 1 du texte. -/
theorem mat_trace (q : HH) : (mat q).trace = 2 * q.re := by
  simp [mat, Matrix.trace_fin_two, Complex.ext_iff, two_mul]

theorem mat_mem (u : SU2) : mat u ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := Matrix.mem_specialUnitaryGroup_iff.2
  ⟨Matrix.mem_unitaryGroup_iff.2 (by rw [Matrix.star_eq_conjTranspose, ← mat_star, ← mat_mul, (Unitary.mem_iff.1 u.2).2, mat_one]),
    by rw [mat_det, (mem_SU2 _).1 u.2, Complex.ofReal_one]⟩

/-- `u ↦ mat u` est un isomorphisme de groupes de `SU2` sur le groupe SU(2) des matrices, au sens de Mathlib. -/
def versMatrices : SU2 ≃* Matrix.specialUnitaryGroup (Fin 2) ℂ :=
  MulEquiv.ofBijective (MonoidHom.mk' (fun u : SU2 => (⟨mat u, mat_mem u⟩ : Matrix.specialUnitaryGroup (Fin 2) ℂ)) fun u v => Subtype.ext (mat_mul u v)) (by
    constructor
    · intro u v h
      have h1 : mat u = mat v := congrArg Subtype.val h
      have h2 := congrFun (congrFun h1 0) 0; have h3 := congrFun (congrFun h1 0) 1
      simp [mat, Complex.ext_iff] at h2 h3
      exact Subtype.ext (Quaternion.ext _ _ h2.1 h2.2 h3.1 h3.2)
    · rintro ⟨A, hA⟩
      have h2 := Matrix.mem_specialUnitaryGroup_iff.1 hA
      -- l'adjointe est l'inverse, donc la comatrice transposée : la seconde ligne se déduit de la première
      have h1 : star A = A.adjugate := left_inv_eq_right_inv (Matrix.mem_unitaryGroup_iff'.1 h2.1) (by rw [Matrix.mul_adjugate, h2.2, one_smul])
      have h4 := congrFun (congrFun h1 0) 0; have h5 := congrFun (congrFun h1 1) 0
      simp [Matrix.adjugate_fin_two, Complex.ext_iff] at h4 h5
      let q : HH := ⟨(A 0 0).re, (A 0 0).im, (A 0 1).re, (A 0 1).im⟩
      have hq : mat q = A := by
        ext i j; fin_cases i <;> fin_cases j <;> (apply Complex.ext <;> simp [mat, q] <;> linarith [h4.1, h4.2, h5.1, h5.2])
      have h6 := mat_det q
      rw [hq, h2.2] at h6
      exact ⟨⟨q, (mem_SU2 q).2 (by exact_mod_cast h6.symm)⟩, Subtype.ext hq⟩)

/-- `haar`, transportée sur les matrices, est la probabilité invariante de SU(2). -/
theorem haar_matrices : IsProbabilityMeasure (haar.map versMatrices) ∧ (haar.map versMatrices).IsMulLeftInvariant := by
  have hh : haar.IsHaarMeasure := by unfold haar; infer_instance
  have hc : ∀ {f g : SU2 → ℝ}, Continuous f → Continuous g → Continuous fun u => (⟨f u, g u⟩ : ℂ) := fun hf hg =>
    Complex.equivRealProdCLM.symm.continuous.comp (hf.prodMk hg)
  have h := g0_coord_continue
  have hm : Measurable versMatrices := by
    refine (Continuous.subtype_mk (continuous_matrix fun i j => ?_) _).measurable
    fin_cases i <;> fin_cases j
    exacts [hc (h 0) (h 1), hc (h 2) (h 3), hc (h 2).neg (h 3), hc (h 0) (h 1).neg]
  exact ⟨(Measure.isProbabilityMeasure_map_iff hm.aemeasurable).2 inferInstance, isMulLeftInvariant_map versMatrices.toMonoidHom.toMulHom hm versMatrices.surjective⟩

/-! ## 2. Le tore : liens, plaquettes, distance -/

/-- Sur un cercle d'au moins trois sites, ni un pas ni deux pas de même sens ne ramènent au départ. -/
theorem petit_pas {n : ℕ} (hn : 3 ≤ n) (a b : ZMod n) : a + 1 ≠ a ∧ ¬(a = b + 1 ∧ b = a + 1) := by
  have h : ∀ k : ℕ, 0 < k → k < 3 → (k : ZMod n) ≠ 0 := fun k h0 h3 h => by
    have := Nat.le_of_dvd h0 ((ZMod.natCast_eq_zero_iff k n).1 h); omega
  refine ⟨fun e => h 1 (by norm_num) (by norm_num) ?_, fun e => h 2 (by norm_num) (by norm_num) ?_⟩ <;> push_cast
  · linear_combination e
  · linear_combination -e.1 - e.2

/-- Les sommets `x + ∑_{μ ∈ T} e_μ`, `T ⊆ S`. Pour `S = {μ}` : les deux bouts du lien `(x, μ)`. Pour `S = {μ, ν}` : les quatre coins de la plaquette `(x, μ, ν)`. -/
def cube (x : Site N) (S : Finset (Fin d)) : Set (Site N) := {y | ∃ T ⊆ S, y = x + ∑ μ ∈ T, unite N μ}

theorem cubes_distincts (hN : ∀ i, 3 ≤ N i) {x y : Site N} {S T : Finset (Fin d)} (h : cube x S = cube y T) : x = y ∧ S = T := by
  have un : ∀ (z : Site N) (S : Finset (Fin d)) i, (z + ∑ μ ∈ S, unite N μ) i = z i + if i ∈ S then 1 else 0 := fun z S i => by
    rw [Pi.add_apply, Finset.sum_apply]; exact congrArg _ (Finset.sum_pi_single i (fun _ => 1) S)
  have ici : ∀ (z : Site N) S, z ∈ cube z S := fun z S => ⟨∅, Finset.empty_subset S, by rw [Finset.sum_empty, add_zero]⟩
  obtain ⟨S', -, hx⟩ : x ∈ cube y T := h ▸ ici x S
  obtain ⟨T', -, hy⟩ : y ∈ cube x S := h ▸ ici y T
  have hxy : x = y := funext fun i => by
    have h1 := congrFun hx i; have h2 := congrFun hy i
    rw [un] at h1 h2
    split_ifs at h1 h2
    exacts [absurd ⟨h1, h2⟩ (petit_pas (hN i) _ _).2, (h2.trans (add_zero _)).symm, h1.trans (add_zero _), h1.trans (add_zero _)]
  subst hxy
  have sous : ∀ {S T : Finset (Fin d)}, cube x S = cube x T → S ⊆ T := fun {S T} h i hi => by
    obtain ⟨T', hT, h1⟩ : x + ∑ μ ∈ {i}, unite N μ ∈ cube x T := h ▸ ⟨{i}, Finset.singleton_subset_iff.2 hi, rfl⟩
    have h2 := congrFun h1 i
    rw [un, un, ite_eq_left (Finset.mem_singleton_self i)] at h2
    by_contra h3
    rw [ite_eq_right fun h4 => h3 (hT h4), add_zero] at h2
    exact (petit_pas (hN i) (x i) 0).1 h2
  exact ⟨rfl, (sous h).antisymm (sous h.symm)⟩

/-- **Chaque lien une fois, chaque plaquette une fois**, dès que les côtés valent au moins 3 : deux liens différents ont des bouts différents, deux termes
différents de `actionU` ont des coins différents. (Avec un côté 2, deux liens joignent les mêmes sites ; avec un côté 1, un lien est une boucle.) -/
theorem une_fois (hN : ∀ i, 3 ≤ N i) : Function.Injective (fun l : Lien N => cube l.1 {l.2}) ∧
    Set.InjOn (fun p : Site N × Fin d × Fin d => cube p.1 {p.2.1, p.2.2}) {p | p.2.1 < p.2.2} := by
  refine ⟨fun l m h => ?_, ?_⟩
  · have h1 := cubes_distincts hN h
    exact Prod.ext h1.1 (Finset.singleton_injective h1.2)
  · rintro ⟨x, μ, ν⟩ (h : μ < ν) ⟨y, μ', ν'⟩ (h' : μ' < ν') e
    obtain ⟨rfl, h2⟩ := cubes_distincts hN e
    rw [← Finset.coe_inj, Finset.coe_pair, Finset.coe_pair, Set.pair_eq_pair_iff] at h2
    rcases h2 with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    exacts [rfl, absurd h (lt_asymm h')]

variable (N) in
/-- Le graphe du tore : deux sites distincts sont voisins si l'un est l'autre plus `e_μ`, pour un axe `μ`. -/
def tore : SimpleGraph (Site N) := SimpleGraph.fromRel fun x y => ∃ μ, y = x + unite N μ

theorem tore_voisins (x y : Site N) : (tore N).Adj x y ↔ x ≠ y ∧ ((∃ μ, y = x + unite N μ) ∨ ∃ μ, x = y + unite N μ) := SimpleGraph.fromRel_adj _ x y

variable [∀ i, NeZero (N i)]

/-- La distance, axe par axe : sur un cercle de `N i` sites, le plus court des deux arcs. -/
theorem distance_axes (x y : Site N) : distance x y = ∑ i, min (x i - y i).val (N i - (x i - y i).val) :=
  Finset.sum_congr rfl fun _ _ => ZMod.valMinAbs_natAbs_eq_min _

/-- Un pas sur l'axe `μ` change la distance d'au plus 1 ; si `x μ ≠ y μ`, un pas dans l'un des deux sens rapproche. -/
theorem un_pas (x y : Site N) (μ : Fin d) : distance (x + unite N μ) y ≤ distance x y + 1 ∧ distance x y ≤ distance (x + unite N μ) y + 1 ∧
    (x μ ≠ y μ → distance (x + unite N μ) y < distance x y ∨ distance (x - unite N μ) y < distance x y) := by
  have arc : ∀ (b : ZMod (N μ)) (s : ℤ), (b + (s : ZMod (N μ))).valMinAbs.natAbs ≤ (b.valMinAbs + s).natAbs := fun b s =>
    ZMod.natAbs_min_of_le_div_two (N μ) _ _ (by push_cast; ring) (ZMod.natAbs_valMinAbs_le _)
  have somme : ∀ (a : ZMod (N μ)) (z : Site N), z = x + Pi.single μ a →
      distance z y = (x μ - y μ + a).valMinAbs.natAbs + ∑ j ∈ Finset.univ.erase μ, (x j - y j).valMinAbs.natAbs := fun a z hz => by
    rw [hz, distance, ← Finset.add_sum_erase _ _ (Finset.mem_univ μ), Pi.add_apply, Pi.single_eq_same, add_sub_right_comm]
    exact congrArg _ (Finset.sum_congr rfl fun j hj => by rw [Pi.add_apply, Pi.single_eq_of_ne (Finset.ne_of_mem_erase hj), add_zero])
  rw [somme 1 (x + unite N μ) rfl, somme 0 x (by simp), somme (-1) (x - unite N μ) (by rw [Pi.single_neg]; exact sub_eq_add_neg _ _), add_zero]
  have h1 := arc (x μ - y μ) 1; have h2 := arc (x μ - y μ + 1) (-1); have h3 := arc (x μ - y μ) (-1)
  push_cast at h1 h2 h3
  rw [add_neg_cancel_right] at h2
  refine ⟨by omega, by omega, fun h => ?_⟩
  have h0 : (x μ - y μ).valMinAbs ≠ 0 := by rwa [Ne, ZMod.valMinAbs_eq_zero, sub_eq_zero]
  omega

/-- **`distance` est la distance de graphe du tore** : le plus petit nombre de pas entre voisins, au sens de Mathlib. -/
theorem distance_graphe (x y : Site N) : distance x y = (tore N).dist x y := by
  -- toute marche de `x` à `y` a au moins `distance x y` pas
  have bas : ∀ {x y : Site N} (p : (tore N).Walk x y), distance x y ≤ p.length := fun p => by
    induction p with
    | nil => simp [distance]
    | @cons u v w a p ih =>
      refine le_trans ?_ (Nat.add_le_add_right ih 1)
      rcases ((tore_voisins _ _).1 a).2 with ⟨μ, rfl⟩ | ⟨μ, rfl⟩
      exacts [(un_pas _ _ μ).2.1, (un_pas _ _ μ).1]
  -- et l'une d'elles n'en a pas plus : à chaque pas on se rapproche
  have haut : ∀ (n : ℕ) (x : Site N), distance x y = n → ∃ p : (tore N).Walk x y, p.length ≤ n := fun n => by
    induction n using Nat.strong_induction_on with
    | _ n ih =>
      intro x hx
      by_cases h : x = y
      · subst h; exact ⟨.nil, Nat.zero_le _⟩
      · obtain ⟨μ, hμ⟩ := Function.ne_iff.1 h
        obtain ⟨z, hz, hlt⟩ : ∃ z, (z = x + unite N μ ∨ x = z + unite N μ) ∧ distance z y < distance x y :=
          ((un_pas x y μ).2.2 hμ).elim (fun h => ⟨_, Or.inl rfl, h⟩) fun h => ⟨_, Or.inr (sub_add_cancel x _).symm, h⟩
        obtain ⟨p, hp⟩ := ih _ (hx ▸ hlt) z rfl
        refine ⟨.cons ((tore_voisins _ _).2 ⟨fun e => (e ▸ hlt).ne rfl, hz.imp (fun h => ⟨μ, h⟩) fun h => ⟨μ, h⟩⟩) p, ?_⟩
        rw [SimpleGraph.Walk.length_cons]; omega
  obtain ⟨p, hp⟩ := haut _ x rfl
  obtain ⟨q, hq⟩ := p.reachable.exists_walk_length_eq_dist
  exact le_antisymm (hq ▸ bas q) ((SimpleGraph.dist_le p).trans hp)

/-! ## 3. L'action -/

/-- `S(U) = ∑ ½ tr (U_{x,μ} U_{x+μ,ν} U_{x+ν,μ}⁻¹ U_{x,ν}⁻¹)`, sur les `x` et les couples `μ < ν` ; l'inverse d'une matrice unitaire est son adjointe `ᴴ`. -/
theorem actionU_matrices (U : ChampU N) : (actionU U : ℂ) = ∑ x : Site N, ∑ μ : Fin d, ∑ ν : Fin d, if μ < ν then
    1 / 2 * (mat (U (x, μ)) * mat (U (x + unite N μ, ν)) * (mat (U (x + unite N ν, μ)))ᴴ * (mat (U (x, ν)))ᴴ).trace else 0 := by
  simp only [← mat_star, ← mat_mul, mat_trace, actionU, Complex.ofReal_sum, apply_ite Complex.ofReal, Complex.ofReal_zero]
  refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun μ _ => Finset.sum_congr rfl fun ν _ => if_congr Iff.rfl ?_ rfl
  rw [one_div, inv_mul_cancel_left₀ two_ne_zero]; rfl

/-- `E(U, V) = ∑ ½ tr (V_x U_e V_y⁻¹ U_e⁻¹)`, sur les liens `e` de `x` vers `y = x + e_μ`. -/
theorem actionV_matrices (U : ChampU N) (V : ChampV N) : (actionV U V : ℂ) = ∑ x : Site N, ∑ μ : Fin d,
    1 / 2 * (mat (V x) * mat (U (x, μ)) * (mat (V (x + unite N μ)))ᴴ * (mat (U (x, μ)))ᴴ).trace := by
  simp only [← mat_star, ← mat_mul, mat_trace, actionV, Complex.ofReal_sum, Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun μ _ => ?_
  rw [one_div, inv_mul_cancel_left₀ two_ne_zero]; rfl

/-- La même plaquette mixte, écrite comme page 1 du texte : `v₀(x) v₀(y) + v_x · R(U_e) v_y`, avec `R(u) b = u b u⁻¹` et le signe `+` devant les vecteurs. -/
theorem plaquette_mixte (a u b : SU2) : ((a * u * b⁻¹ * u⁻¹ : SU2) : HH).re
    = coord a 0 * coord b 0 + ∑ j : Fin 3, coord a j.succ * coord (u * b * u⁻¹ : SU2) j.succ := by
  rw [show ((a * u * b⁻¹ * u⁻¹ : SU2) : HH) = (a : HH) * (u : HH) * star (b : HH) * star (u : HH) from rfl,
    show ((u * b * u⁻¹ : SU2) : HH) = (u : HH) * (b : HH) * star (u : HH) from rfl, Fin.sum_univ_three]
  simp [coord]
  linear_combination ((a : HH).re * (b : HH).re) * (mem_SU2 _).1 u.2

/-- La partie réelle ne change pas par conjugaison. -/
theorem re_conjugue (g w : SU2) : ((g * w * g⁻¹ : SU2) : HH).re = (w : HH).re := by
  have h : ∀ p q : HH, (p * q).re = (q * p).re := fun p q => by simp only [Quaternion.re_mul]; ring
  rw [Submonoid.coe_mul, h, ← Submonoid.coe_mul, inv_mul_cancel_left]

/-- **Invariance de jauge.** Un lien d'espace pris à l'envers dans `actionU` ou dans `actionV` ferait échouer cet énoncé. -/
theorem invariance_de_jauge (g : Site N → SU2) (U : ChampU N) (V : ChampV N) :
    actionU (fun l => g l.1 * U l * (g (l.1 + unite N l.2))⁻¹) = actionU U ∧
      actionV (fun l => g l.1 * U l * (g (l.1 + unite N l.2))⁻¹) (fun x => g x * V x * (g x)⁻¹) = actionV U V := by
  constructor
  · refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun μ _ => Finset.sum_congr rfl fun ν _ => ?_
    rw [← re_conjugue (g x) (plaquette U x μ ν)]
    simp only [plaquette, add_right_comm x (unite N ν) (unite N μ)]
    congr 3; group
  · refine Finset.sum_congr rfl fun l _ => ?_
    rw [← re_conjugue (g l.1) (V l.1 * U l * (V (l.1 + unite N l.2))⁻¹ * (U l)⁻¹)]
    congr 2; group

/-! ## 4. La loi (1.1), sa marginale, sa moyenne conditionnelle -/

variable (N) in
/-- **La loi (1.1) du texte** : densité `Z⁻¹ exp(β ∑_p Re U_p + β ∑_e Re(V_x U_e V_y⁻¹ U_e⁻¹))` par rapport au produit des mesures de Haar. -/
def loi (β : ℝ) : Measure (ChampU N × ChampV N) :=
  ((mesU N).prod (mesV N)).withDensity fun p => ENNReal.ofReal ((Z N β)⁻¹ * Real.exp (β * actionU p.1 + β * actionV p.1 p.2))

theorem loi_poids (β : ℝ) (U : ChampU N) (V : ChampV N) : Real.exp (β * actionU U + β * actionV U V) = poids β U V := by rw [poids, mul_add]
theorem densite_positive (β : ℝ) (U : ChampU N) (V : ChampV N) : 0 ≤ (Z N β)⁻¹ * poids β U V :=
  mul_nonneg (inv_nonneg.2 (Z_pos β).le) (g0_poids_pos β U V).le
theorem densite_continue (β : ℝ) : Continuous fun p : ChampU N × ChampV N => (Z N β)⁻¹ * poids β p.1 p.2 := continuous_const.mul (g0_poids_continue β)

/-- Intégrer contre la loi (1.1), au-dessus d'un ensemble `t` de champs `U`. -/
theorem loi_integrale (β : ℝ) {G : ChampU N × ChampV N → ℝ} (hG : Continuous G) {t : Set (ChampU N)} (ht : MeasurableSet t) :
    ∫ p in Prod.fst ⁻¹' t, G p ∂loi N β = ∫ U in t, (Z N β)⁻¹ * ∫ V, G (U, V) * poids β U V ∂mesV N ∂mesU N := by
  have := g8b_sfiniV (N := N); have := g0_probaU (N := N); have := g0_probaV (N := N)
  simp only [loi, loi_poids]
  rw [setIntegral_withDensity_eq_setIntegral_toReal_smul (densite_continue β).measurable.ennreal_ofReal (ae_of_all _ fun _ => ENNReal.ofReal_lt_top) _ (measurable_fst ht)]
  simp only [ENNReal.toReal_ofReal (densite_positive β _ _), smul_eq_mul]
  have hi : Integrable (fun p : ChampU N × ChampV N => (Z N β)⁻¹ * poids β p.1 p.2 * G p) ((mesU N).prod (mesV N)) := g0_integrable _ ((densite_continue β).mul hG)
  rw [← Set.prod_univ, setIntegral_prod _ hi.integrableOn]
  refine setIntegral_congr_fun ht fun U _ => ?_
  simp only [Measure.restrict_univ, ← integral_const_mul]
  exact integral_congr_ae (ae_of_all _ fun V => by ring)

/-- **`margeU` est la loi de `U`** quand `(U, V)` suit la loi (1.1). -/
theorem margeU_marginale (β : ℝ) : (loi N β).map Prod.fst = margeU N β := by
  have := g8b_sfiniV (N := N); have := g0_probaU (N := N)
  ext t ht
  rw [Measure.map_apply measurable_fst ht, margeU, withDensity_apply _ ht, loi, withDensity_apply _ (measurable_fst ht), ← Set.prod_univ]
  simp only [loi_poids]
  rw [setLIntegral_prod _ (densite_continue β).measurable.ennreal_ofReal.aemeasurable]
  refine setLIntegral_congr_fun ht fun U _ => ?_
  simp only [Measure.restrict_univ]
  rw [← ofReal_integral_eq_lintegral_ofReal ((g8b_poids_integrable β U).const_mul _) (ae_of_all _ (densite_positive β U)), integral_const_mul, div_eq_inv_mul]

/-- `Z` normalise : la loi (1.1) est de masse 1. -/
theorem loi_proba (β : ℝ) : IsProbabilityMeasure (loi N β) :=
  (Measure.isProbabilityMeasure_map_iff measurable_fst.aemeasurable).1 (by rw [margeU_marginale]; exact margeU_proba β)

/-- **Rien ne vaut 0 par convention** : dénominateurs strictement positifs, et toutes les fonctions intégrées dans l'énoncé sont intégrables. -/
theorem sans_convention (β : ℝ) (U : ChampU N) {F : ChampV N → ℝ} (hF : Continuous F) :
    moyV β U F = (∫ V, F V * poids β U V ∂mesV N) / ∫ V, poids β U V ∂mesV N ∧ 0 < ∫ V, poids β U V ∂mesV N ∧ 0 < Z N β ∧
      Integrable (fun V => F V * poids β U V) (mesV N) ∧ Integrable (fun V => poids β U V) (mesV N) ∧ Integrable (fun U => |moyV β U F|) (margeU N β) := by
  have := g0_probaV (N := N); have := margeU_proba (N := N) β
  exact ⟨rfl, g0_poidsV_pos β U, Z_pos β, g0_integrable _ (hF.mul (g0_poidsV_continue β U)), g8b_poids_integrable β U, g0_integrable _ (g0_moyV_continue β hF).abs⟩

/-- **`moyV` est l'espérance conditionnelle de `F(V)` sachant `U`** sous la loi (1.1), au sens de Mathlib. -/
theorem moyV_esperance (β : ℝ) {F : ChampV N → ℝ} (hF : Continuous F) :
    (fun p => moyV β p.1 F) =ᵐ[loi N β] (loi N β)[fun p => F p.2 | MeasurableSpace.comap Prod.fst inferInstance] := by
  have := loi_proba (N := N) β
  have h1 : Continuous fun p : ChampU N × ChampV N => moyV β p.1 F := (g0_moyV_continue β hF).comp continuous_fst
  have h2 : Continuous fun p : ChampU N × ChampV N => F p.2 := hF.comp continuous_snd
  refine ae_eq_condExp_of_forall_setIntegral_eq measurable_fst.comap_le (g0_integrable _ h2) (fun _ _ _ => (g0_integrable _ h1).integrableOn) ?_ ?_
  · rintro _ ⟨t, ht, rfl⟩ -
    rw [loi_integrale β h1 ht, loi_integrale β h2 ht]
    refine setIntegral_congr_fun ht fun U _ => ?_
    simp only [integral_const_mul, moyV, div_mul_cancel₀ _ (g0_poidsV_pos β U).ne']
  · exact ((g0_moyV_continue β hF).measurable.comp (comap_measurable _)).aestronglyMeasurable

/-! ## 5. La constante -/

/-- `cPublie` est la formule (3.1) du texte, recopiée ici avec sa racine : `L_*`, `a_*`, `ρ`, `p_*`, puis `c_d = p_* a_*² / 78`. -/
theorem cPublie_texte (d : ℕ) : let L : ℝ := 8 * d + 8; let a : ℝ := 2 ^ (-14 : ℤ) * √(3 / (d + 1)); let ρ : ℝ := (2 * (L + 9 / 4)) ^ (-8 : ℤ)
    let p : ℝ := ρ / (1 + 3 * ρ); cPublie d = p * a ^ 2 / 78 := by
  intro L a ρ p
  have h1 : a ^ 2 = 3 / ((d + 1) * 2 ^ 28) := by
    simp only [a, mul_pow]; rw [Real.sq_sqrt (by positivity)]; norm_num; field_simp
  have h2 : ρ = ((2 * (8 * (d : ℝ) + 8 + 9 / 4))⁻¹) ^ 8 := by simp only [ρ, L, zpow_neg, inv_pow]; rfl
  simp only [cPublie, p, h1, h2]

/-- `c₂ ≃ 8,28·10⁻²⁵` et `c₃ ≃ 7,39·10⁻²⁶`, comme le texte l'annonce. -/
theorem cPublie_valeurs : (8.275e-25 < cPublie 2 ∧ cPublie 2 < 8.276e-25) ∧ 7.389e-26 < cPublie 3 ∧ cPublie 3 < 7.390e-26 := by
  norm_num [cPublie]

/-! ## 6. L'énoncé n'est ni vide, ni trivial -/

/-- À `U = 1`, multiplier tous les spins à gauche par `-i` met `v₁` à la place de `v₀` sans changer le poids. -/
theorem tourner (β : ℝ) (x y : Site N) :
    ∫ V, coord (V x) 1 * coord (V y) 1 * poids β 1 V ∂mesV N = ∫ V, coord (V x) 0 * coord (V y) 0 * poids β (1 : ChampU N) V ∂mesV N := by
  have hh : haar.IsHaarMeasure := by unfold haar; infer_instance
  have hg : MeasurePreserving (fun (V : ChampV N) z => g0_qI⁻¹ * V z) (mesV N) (mesV N) :=
    measurePreserving_pi (fun _ => haar) (fun _ => haar) fun _ => measurePreserving_mul_left haar _
  have hF : Continuous fun V : ChampV N => coord (V x) 0 * coord (V y) 0 * poids β (1 : ChampU N) V :=
    (((g0_coord_continue 0).comp (continuous_apply x)).mul ((g0_coord_continue 0).comp (continuous_apply y))).mul (g0_poidsV_continue β 1)
  have h1 : ∀ u : SU2, coord ((g0_qI⁻¹ * u : SU2) : HH) 0 = coord (u : HH) 1 := fun u => by
    rw [show ((g0_qI⁻¹ * u : SU2) : HH) = star (g0_qI : HH) * (u : HH) from rfl]; simp [coord, g0_qI]
  have h2 : ∀ u v : SU2, ((g0_qI⁻¹ * u * 1 * (g0_qI⁻¹ * v)⁻¹ * 1⁻¹ : SU2) : HH).re = ((u * 1 * v⁻¹ * 1⁻¹ : SU2) : HH).re := fun u v => by
    rw [← re_conjugue g0_qI⁻¹ (u * 1 * v⁻¹ * 1⁻¹)]
    congr 2; group
  conv_rhs => rw [← hg.map_eq, integral_map hg.measurable.aemeasurable hF.aestronglyMeasurable]
  simp only [h1, poids, actionV, Pi.one_apply, h2]

omit [∀ i, NeZero (N i)] in
/-- `Ecran.temoin` porte sur `v₁(x) v₁(x)` : `q = 2`, deux fois le même site. Ce monôme ne remplit jamais les hypothèses de parité de `proposition_2_1`,
il faut donc un témoin à deux sites. -/
theorem temoin_hors_champ (A : Set (Site N)) (x : Site N) : ¬Odd {_α : Fin 2 | x ∈ A ∧ (1 : Fin 4) ≠ 0}.ncard := by
  by_cases h : x ∈ A <;> simp [h, Set.ncard_univ]

/-- **Pour `v₁(x) v₁(y)`, le membre de gauche n'est jamais nul**, quels que soient `x` et `y`. -/
theorem temoin_partout {β : ℝ} (hβ : 0 < β) (x y : Site N) : 0 < ∫ U, |moyV β U (fun V => coord (V x) 1 * coord (V y) 1)| ∂margeU N β := by
  have := g0_probaU (N := N); have := g0_ouvertU (N := N)
  have hc : Continuous fun p : ChampU N × ChampV N => coord (p.2 x : HH) 1 * coord (p.2 y : HH) 1 * poids β p.1 p.2 :=
    ((((g0_coord_continue 1).comp (continuous_apply x)).mul ((g0_coord_continue 1).comp (continuous_apply y))).comp continuous_snd).mul (g0_poids_continue β)
  have h := scalaires_positifs hβ (1 : ChampU N) x y
  rw [moyV, div_pos_iff_of_pos_right (g0_poidsV_pos β 1), ← tourner] at h
  rw [g8b_marge (Z_pos β)]
  exact mul_pos (inv_pos.2 (Z_pos β)) (g0_integrale_pos (mesU N) (g0_partielle_continue hc).abs (fun _ => abs_nonneg _) 1 (abs_ne_zero.2 h.ne'))

/-- **Les hypothèses sont compatibles** : `A = {x}`, `B = {y}`, `D = distance x y`, `q = 2` les réunissent toutes, pour deux sites distincts quelconques. -/
theorem deux_sites (hd : 2 ≤ d) (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) {x y : Site N} (hxy : x ≠ y) :
    0 < ∫ U, |moyV β U (fun V => coord (V x) 1 * coord (V y) 1)| ∂margeU N β ∧
      ∫ U, |moyV β U (fun V => coord (V x) 1 * coord (V y) 1)| ∂margeU N β ≤ 6 * Real.exp 1 * Real.exp (-(cPublie d * distance x y / β)) := by
  refine ⟨temoin_partout (by linarith) x y, ?_⟩
  have h1 : {α : Fin 2 | (![x, y] α) ∈ ({x} : Set (Site N)) ∧ (![1, 1] α : Fin 4) ≠ 0} = {0} := by ext α; fin_cases α <;> simp [hxy.symm]
  have h2 : {α : Fin 2 | (![x, y] α) ∈ ({y} : Set (Site N)) ∧ (![1, 1] α : Fin 4) ≠ 0} = {1} := by ext α; fin_cases α <;> simp [hxy]
  have h := proposition_2_1 hd hN hβ (A := {x}) (B := {y}) (by simpa using hxy) (D := distance x y) (by simp) ![x, y] ![1, 1]
    (by intro α; fin_cases α <;> simp) (by rw [h1, Set.ncard_singleton]; exact odd_one) (by rw [h2, Set.ncard_singleton]; exact odd_one)
  simp only [Fin.prod_univ_two] at h
  norm_num at h ⊢
  exact h

/-- **Où la borne dit quelque chose**, pour `d = 2` et deux sites. Le membre de gauche est au plus 1 : jusqu'à `D = 10²⁴ β` la borne n'apprend rien ; dès `D = 10²⁵ β` elle est sous 1/100. -/
theorem portee {β D : ℝ} (hβ : 0 < β) : (D ≤ 10 ^ 24 * β → 1 ≤ 6 * Real.exp 1 * Real.exp (-(cPublie 2 * D / β))) ∧
    (10 ^ 25 * β ≤ D → 6 * Real.exp 1 * Real.exp (-(cPublie 2 * D / β)) ≤ 1 / 100) := by
  obtain ⟨⟨h1, h2⟩, -⟩ := cPublie_valeurs
  rw [mul_assoc, ← Real.exp_add]
  constructor <;> intro h
  · have h3 : cPublie 2 * D / β ≤ 1 := by rw [div_le_iff₀ hβ]; nlinarith
    linarith [Real.add_one_le_exp (1 + -(cPublie 2 * D / β))]
  · have h3 : 8 ≤ cPublie 2 * D / β := by rw [le_div_iff₀ hβ]; nlinarith
    have h4 : (2.7 : ℝ) ^ 7 ≤ Real.exp 7 := by
      rw [show (7 : ℝ) = (7 : ℕ) * 1 by norm_num, Real.exp_nat_mul]
      exact pow_le_pow_left₀ (by norm_num) (by linarith [Real.exp_one_gt_d9]) 7
    have h5 : Real.exp (1 + -(cPublie 2 * D / β)) ≤ (Real.exp 7)⁻¹ := by rw [← Real.exp_neg]; exact Real.exp_le_exp.2 (by linarith)
    have h6 : (Real.exp 7)⁻¹ ≤ ((2.7 : ℝ) ^ 7)⁻¹ := inv_anti₀ (by norm_num) h4
    norm_num at h6 ⊢
    linarith

/-! ## 7. La proposition 2.1, relue -/

/-- **Proposition 2.1 du texte**, sans `moyV`, `margeU` ni `distance` : la loi (1.1), l'espérance conditionnelle et la distance de graphe de Mathlib.
Dans le texte `D` est la distance de `A` à `B` ; ici tout minorant convient. La preuve ne se sert pas de `hAB`. -/
theorem proposition_2_1_relue (hd : 2 ≤ d) (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β)
    {A B : Set (Site N)} (hAB : Disjoint A B) {D : ℕ} (hD : ∀ x ∈ A, ∀ y ∈ B, D ≤ (tore N).dist x y)
    {q : ℕ} (x : Fin q → Site N) (i : Fin q → Fin 4) (hx : ∀ α, x α ∈ A ∪ B)
    (hA : Odd {α | x α ∈ A ∧ i α ≠ 0}.ncard) (hB : Odd {α | x α ∈ B ∧ i α ≠ 0}.ncard) :
    ∫ p, |((loi N β)[fun p => ∏ α, coord (p.2 (x α)) (i α) | MeasurableSpace.comap Prod.fst inferInstance]) p| ∂loi N β
      ≤ 2 * (1 + q) * Real.exp (q / 2) * Real.exp (-(cPublie d * D / β)) := by
  have hF : Continuous fun V : ChampV N => ∏ α, coord (V (x α) : HH) (i α) := continuous_finsetProd _ fun α _ => (g0_coord_continue (i α)).comp (continuous_apply _)
  have h := proposition_2_1 hd hN hβ hAB (fun a ha b hb => (hD a ha b hb).trans_eq (distance_graphe a b).symm) x i hx hA hB
  rw [← margeU_marginale, integral_map measurable_fst.aemeasurable (g0_moyV_continue β hF).abs.aestronglyMeasurable] at h
  exact (integral_congr_ae ((moyV_esperance β hF).mono fun p hp => (congrArg abs hp).symm)).trans_le h

end Ecran.Fidelite
