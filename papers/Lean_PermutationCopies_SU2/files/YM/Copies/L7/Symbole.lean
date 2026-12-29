import YM.Copies.L7.Repliement

/-!
Six différences sur une droite de fréquences. La dérivée est celle du relèvement
réel de la fonction périodique. Tous les intervalles sont dans ce relèvement.
-/
noncomputable section
namespace L7

open Finset

/-- Échantillonnage à partir de la fréquence `x`, avec pas `h`. -/
def grid (f : ℝ → ℝ) (x h : ℝ) (i : ℕ) : ℝ := f (x + (i : ℝ) * h)

private def forward (h : ℝ) : ℕ → (ℝ → ℝ) → ℝ → ℝ
  | 0, f => f
  | m + 1, f => fun t => forward h m f (t + h) - forward h m f t

private lemma diff_grid (m : ℕ) (f : ℝ → ℝ) (x h : ℝ) :
    diff^[m] (grid f x h) = grid (forward h m f) x h := by
  induction m with
  | zero => rfl
  | succ m ih =>
    rw [Function.iterate_succ_apply', ih]
    funext i
    simp only [diff, grid, forward, Nat.cast_add, Nat.cast_one, add_mul, one_mul, ← add_assoc]

/-- On dérive la différence entière avant d'appliquer les accroissements finis.
Cela conserve un seul point intermédiaire pour toutes les translations. -/
private lemma forward_deriv {h : ℝ} (hh : 0 ≤ h) {m : ℕ} {f : ℝ → ℝ} {x : ℝ}
    (hd : ∀ t ∈ Set.Icc x (x + (m : ℝ) * h), DifferentiableAt ℝ f t) :
    HasDerivAt (forward h m f) (forward h m (deriv f) x) x := by
  induction m generalizing x with
  | zero => exact (hd x (by simp)).hasDerivAt
  | succ m ih =>
    rw [Nat.cast_succ, add_mul, one_mul] at hd
    have h₀ : HasDerivAt (forward h m f) (forward h m (deriv f) x) x := by
      apply ih
      intro t ht
      exact hd t ⟨ht.1, by linarith [ht.2]⟩
    have h₁ : HasDerivAt (forward h m f) (forward h m (deriv f) (x + h)) (x + h) := by
      apply ih
      intro t ht
      exact hd t ⟨by linarith [ht.1], by linarith [ht.2]⟩
    have ht := h₁.comp_of_eq x ((hasDerivAt_id' x).add_const h) rfl
    rw [mul_one] at ht
    exact ht.sub h₀

private theorem forward_mvt (m : ℕ) (f : ℝ → ℝ) (x : ℝ) {h : ℝ} (hh : 0 < h)
    (hd : ∀ j < m, ∀ t ∈ Set.Icc x (x + (m : ℝ) * h),
      DifferentiableAt ℝ (iteratedDeriv j f) t) :
    ∃ t ∈ Set.Icc x (x + (m : ℝ) * h), forward h m f x = h^m * iteratedDeriv m f t := by
  induction m generalizing f x with
  | zero => exact ⟨x, by simp, by simp [forward]⟩
  | succ m ih =>
    have hseg : ∀ y ∈ Set.Icc x (x + h), ∀ z ∈ Set.Icc y (y + (m : ℝ) * h),
        z ∈ Set.Icc x (x + (↑(m+1) : ℝ) * h) := by
      intro y hy z hz
      refine ⟨hy.1.trans hz.1, ?_⟩
      rw [Nat.cast_succ, add_mul, one_mul]
      linarith [hy.2, hz.2]
    have hd₀ : ∀ y ∈ Set.Icc x (x + h),
        HasDerivAt (forward h m f) (forward h m (deriv f) y) y := by
      intro y hy
      apply forward_deriv hh.le
      intro z hz
      simpa only [iteratedDeriv_zero] using hd 0 (Nat.zero_lt_succ m) z (hseg y hy z hz)
    obtain ⟨y, hy, he⟩ := exists_hasDerivAt_eq_slope (forward h m f)
      (forward h m (deriv f)) (show x < x + h by linarith)
      (fun z hz => (hd₀ z hz).continuousAt.continuousWithinAt)
      (fun z hz => hd₀ z ⟨hz.1.le, hz.2.le⟩)
    have hyc : y ∈ Set.Icc x (x + h) := ⟨hy.1.le, hy.2.le⟩
    have hdy : ∀ j < m, ∀ z ∈ Set.Icc y (y + (m : ℝ) * h),
        DifferentiableAt ℝ (iteratedDeriv j (deriv f)) z := by
      intro j hj z hz
      rw [← iteratedDeriv_succ']
      exact hd (j+1) (Nat.succ_lt_succ hj) z (hseg y hyc z hz)
    obtain ⟨z, hz, hez⟩ := ih (f := deriv f) (x := y) hdy
    refine ⟨z, hseg y hyc z hz, ?_⟩
    rw [show x + h - x = h by ring] at he
    change forward h m f (x + h) - forward h m f x = _
    rw [← (eq_div_iff hh.ne').mp he, hez, iteratedDeriv_succ', pow_succ]
    ring

/-- Forme exacte des accroissements finis d'ordre `m` sur la grille. -/
theorem diff_grid_mvt (m : ℕ) (f : ℝ → ℝ) (x : ℝ) {h : ℝ} (hh : 0 < h) (i : ℕ)
    (hd : ∀ j < m, ∀ t ∈ Set.Icc (x + i*h) (x + i*h + (m : ℝ)*h),
      DifferentiableAt ℝ (iteratedDeriv j f) t) :
    ∃ t ∈ Set.Icc (x + i*h) (x + i*h + (m : ℝ)*h),
      (diff^[m] (grid f x h)) i = h^m * iteratedDeriv m f t := by
  rw [diff_grid]
  exact forward_mvt m f (x + i*h) hh hd

theorem sixth_grid_bound (f : ℝ → ℝ) (x : ℝ) {h M : ℝ} (hh : 0 < h) (i : ℕ)
    (hd : ∀ j < 6, ∀ t ∈ Set.Icc (x + i*h) (x + i*h + 6*h),
      DifferentiableAt ℝ (iteratedDeriv j f) t)
    (hM : ∀ t ∈ Set.Icc (x + i*h) (x + i*h + 6*h), |iteratedDeriv 6 f t| ≤ M) :
    |(diff^[6] (grid f x h)) i| ≤ h^6 * M := by
  obtain ⟨t, ht, he⟩ := diff_grid_mvt 6 f x hh i (by simpa only [Nat.cast_ofNat] using hd)
  rw [he, abs_mul, abs_of_nonneg (pow_nonneg hh.le 6)]
  exact mul_le_mul_of_nonneg_left (hM t (by simpa only [Nat.cast_ofNat] using ht))
    (pow_nonneg hh.le 6)

/-- La distance `ρ` au zéro sur le tore est minorée par la composante transverse.
Pour h = 2π/(3mb) et m ≥ 3, π/b ≥ 3h. On ne demande que cette minoration et
l'inégalité triangulaire par rapport à la fréquence de départ. -/
theorem sixth_grid_radius_bound (f ρ : ℝ → ℝ) (x : ℝ) {h C : ℝ} (hh : 0 < h)
    (hC : 0 ≤ C) (i : ℕ)
    (hd : ∀ j < 6, ∀ t ∈ Set.Icc (x + i*h) (x + i*h + 6*h),
      DifferentiableAt ℝ (iteratedDeriv j f) t)
    (hρ : ∀ t ∈ Set.Icc (x + i*h) (x + i*h + 6*h),
      3*h ≤ ρ t ∧ ρ (x + i*h) ≤ ρ t + (t - (x + i*h)))
    (hM : ∀ t ∈ Set.Icc (x + i*h) (x + i*h + 6*h), |iteratedDeriv 6 f t| ≤ C / (ρ t)^5) :
    |(diff^[6] (grid f x h)) i| ≤ 3^5 * C * h^6 / (ρ (x + i*h))^5 := by
  have hstart := (hρ (x + i*h) ⟨le_rfl, by linarith⟩).1
  have hr : 0 < ρ (x + i*h) := by linarith
  rw [show 3^5 * C * h^6 / (ρ (x + i*h))^5 = h^6 * (3^5*C / (ρ (x + i*h))^5) by ring]
  apply sixth_grid_bound f x hh i hd
  intro t ht
  obtain ⟨hlo, htri⟩ := hρ t ht
  have hpos : 0 < ρ t := by linarith
  have hle : ρ (x + i*h) ≤ 3 * ρ t := by linarith [ht.2]
  refine (hM t ht).trans ((div_le_div_iff₀ (pow_pos hpos 5) (pow_pos hr 5)).mpr ?_)
  calc
    C * ρ (x + i*h)^5 ≤ C * (3 * ρ t)^5 :=
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hr.le hle 5) hC
    _ = 3^5 * C * ρ t^5 := by ring

/-- Les trois poids proviennent exactement du repliement. La borne locale
`M i` peut dépendre de chaque fenêtre de six pas, y compris au raccord. -/
theorem cycle_grid_bound {n : ℕ} (f : ℝ → ℝ) (x : ℝ) {h : ℝ} (hh : 0 < h)
    (hp : Function.Periodic f ((↑(3*n) : ℝ)*h)) (M : ℕ → ℝ)
    (hd : ∀ j < 6, Differentiable ℝ (iteratedDeriv j f))
    (hM : ∀ i < 3*n, ∀ t ∈ Set.Icc (x + i*h) (x + i*h + 6*h), |iteratedDeriv 6 f t| ≤ M i) :
    27 * |cycle n (grid f x h)| ≤
      h^6 * ∑ a ∈ range n, (2*M (3*a) + M (3*a+1) + M (3*a+2)) := by
  have hper : ∀ i, grid f x h (i + 3*n) = grid f x h i := by
    intro i
    unfold grid
    rw [Nat.cast_add, add_mul, ← add_assoc, hp (x + i*h)]
  have hb : ∀ i < 3*n, |(diff^[6] (grid f x h)) i| ≤ h^6 * M i :=
    fun i hi => sixth_grid_bound f x hh i (fun j hj t _ => hd j hj t) (hM i hi)
  refine (cycle_bound _ hper).trans ?_
  rw [mul_sum]
  refine sum_le_sum fun a ha => ?_
  have ha' := mem_range.mp ha
  linarith only [hb (3*a) (by omega), hb (3*a+1) (by omega), hb (3*a+2) (by omega)]

/-- Décomposition en blocs de trois points consécutifs de la grande grille. -/
private lemma sum_range_triples (u : ℕ → ℝ) (n : ℕ) :
    ∑ i ∈ range (3*n), u i =
      ∑ a ∈ range n, (u (3*a) + u (3*a+1) + u (3*a+2)) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Nat.mul_succ, sum_range_succ, sum_range_succ, sum_range_succ, ih, sum_range_succ]
    ring

/-- Une seule somme sur la grande grille, sans poids résiduels. -/
theorem cycle_grid_radius_bound {n : ℕ} (f ρ : ℝ → ℝ) (x : ℝ)
    {h C : ℝ} (hh : 0 < h) (hC : 0 ≤ C)
    (hp : Function.Periodic f ((↑(3*n) : ℝ)*h))
    (hd : ∀ j < 6, Differentiable ℝ (iteratedDeriv j f))
    (hρ : ∀ t, 3*h ≤ ρ t)
    (htri : ∀ s t : ℝ, s ≤ t → ρ s ≤ ρ t + (t-s))
    (hM : ∀ t, |iteratedDeriv 6 f t| ≤ C / (ρ t)^5) :
    27 * |cycle n (grid f x h)| ≤
      (2*3^5*C*h^6) * ∑ i ∈ range (3*n), 1 / ρ (x + i*h)^5 := by
  have hper : ∀ i, grid f x h (i + 3*n) = grid f x h i := by
    intro i
    unfold grid
    rw [Nat.cast_add, add_mul, ← add_assoc, hp (x + i*h)]
  have hb (i : ℕ) := sixth_grid_radius_bound f ρ x hh hC i
    (fun j hj t _ => hd j hj t)
    (fun t ht => ⟨hρ t, htri _ _ ht.1⟩) (fun t _ => hM t)
  refine (cycle_bound _ hper).trans ?_
  rw [sum_range_triples, mul_sum]
  refine sum_le_sum fun a _ => ?_
  have h₀ := hb (3*a)
  have h₁ := hb (3*a+1)
  have h₂ := hb (3*a+2)
  simp only [div_eq_mul_inv] at h₀ h₁ h₂ ⊢
  linarith only [h₀, h₁, h₂, abs_nonneg ((diff^[6] (grid f x h)) (3*a+1)),
    abs_nonneg ((diff^[6] (grid f x h)) (3*a+2))]

/-- Le comptage des modes transverses est isolé dans `hsum`. Une majoration
de la somme des puissances inverses par K b⁵ donne une erreur en 1/b. -/
theorem box_grid_bound {ι : Type} (s : Finset ι) {n : ℕ}
    (f ρ : ι → ℝ → ℝ) (x : ℝ) {h b H C K : ℝ}
    (hh : 0 < h) (hb : 0 < b) (hscale : h = H/b) (hC : 0 ≤ C)
    (hp : ∀ p ∈ s, Function.Periodic (f p) ((↑(3*n) : ℝ)*h))
    (hd : ∀ p ∈ s, ∀ j < 6, Differentiable ℝ (iteratedDeriv j (f p)))
    (hρ : ∀ p ∈ s, ∀ t, 3*h ≤ ρ p t)
    (htri : ∀ p ∈ s, ∀ u t : ℝ, u ≤ t → ρ p u ≤ ρ p t + (t-u))
    (hM : ∀ p ∈ s, ∀ t, |iteratedDeriv 6 (f p) t| ≤ C / (ρ p t)^5)
    (hsum : (∑ p ∈ s, ∑ i ∈ range (3*n), 1 / ρ p (x + i*h)^5) ≤ K * b^5) :
    27 * |∑ p ∈ s, cycle n (grid (f p) x h)| ≤ 2*3^5*C*K*H^6/b := by
  refine (mul_le_mul_of_nonneg_left (abs_sum_le_sum_abs _ _) (by norm_num : (0:ℝ) ≤ 27)).trans ?_
  calc
    _ ≤ (2*3^5*C*h^6) * ∑ p ∈ s, ∑ i ∈ range (3*n), 1 / ρ p (x + i*h)^5 := by
      rw [mul_sum, mul_sum]
      exact sum_le_sum fun p ha => cycle_grid_radius_bound (f p) (ρ p) x hh hC
        (hp p ha) (hd p ha) (hρ p ha) (htri p ha) (hM p ha)
    _ ≤ (2*3^5*C*h^6) * (K * b^5) := mul_le_mul_of_nonneg_left hsum (by positivity)
    _ = _ := by rw [hscale]; field_simp

/-! Comptage en dimension quatre. Le codage entier est à fournir sur une
grille centrée, avec des dénominateurs communs aux quatre directions. -/

private lemma grid_count {ι : Type} (s : Finset ι) (p : ι → Fin 4 → ℤ)
    (hp : Set.InjOn p ↑s) {R : ℕ} (hR : 0 < R)
    (hc : ∀ i ∈ s, ∀ j, |p i j| ≤ (R : ℤ)) :
    (s.card : ℝ) ≤ (3 * (R : ℝ))^4 := by
  let t := Fintype.piFinset (fun _ : Fin 4 => Finset.Icc (-(R:ℤ)) R)
  have h : s.card ≤ t.card := by
    refine Finset.card_le_card_of_injOn p ?_ hp
    intro i hi
    exact Fintype.mem_piFinset.mpr (fun j => Finset.mem_Icc.mpr (abs_le.mp (hc i hi j)))
  have ht : t.card = (2 * R + 1)^4 := by
    unfold t
    rw [Fintype.card_piFinset]
    have hu : (Finset.Icc (-(R:ℤ)) R).card = 2*R+1 := by rw [Int.card_Icc]; omega
    simp [hu]
  rw [ht] at h
  have h' : s.card ≤ (3*R)^4 := h.trans (Nat.pow_le_pow_left (by omega) _)
  exact_mod_cast h'

private theorem grid_dyadic {ι : Type} (s : Finset ι) (p : ι → Fin 4 → ℤ)
    (hp : Set.InjOn p ↑s) (d : ι → ℝ) (hd : ∀ i ∈ s, 1 ≤ d i)
    (hc : ∀ i ∈ s, ∀ j, |(p i j : ℝ)| ≤ d i) (N : ℕ) :
    (∑ i ∈ s with d i < (2:ℝ)^N, 1/(d i)^5) ≤ 2592*(1 - 1/(2:ℝ)^N) := by
  induction N with
  | zero =>
    have he : s.filter (fun i => d i < (2:ℝ)^0) = ∅ := by
      ext i
      simp only [mem_filter, pow_zero, notMem_empty, iff_false]
      exact fun hi => (hd i hi.1).not_gt hi.2
    rw [he]
    norm_num
  | succ N ih =>
    let t := s.filter (fun i => d i < (2:ℝ)^(N+1))
    let u := t.filter (fun i => ¬ d i < (2:ℝ)^N)
    have hsub : (↑u : Set ι) ⊆ ↑s := by
      intro i hi
      exact (mem_filter.mp (mem_filter.mp hi).1).1
    have hu : (u.card : ℝ) ≤ (3*((2:ℝ)^(N+1)))^4 := by
      have hbb : ∀ i ∈ u, ∀ j, |p i j| ≤ ((2^(N+1) : ℕ) : ℤ) := by
        intro i hi j
        have hhi := (mem_filter.mp (mem_filter.mp hi).1).2
        have h := (hc i (hsub hi) j).trans hhi.le
        exact_mod_cast h
      simpa using grid_count u p (hp.mono hsub) (by positivity) hbb
    have hs : t.filter (fun i => d i < (2:ℝ)^N) = s.filter (fun i => d i < (2:ℝ)^N) := by
      have hp' : (2:ℝ)^N ≤ 2^(N+1) := by rw [pow_succ]; linarith [show 0 ≤ (2:ℝ)^N by positivity]
      ext i
      simp only [t, mem_filter]
      exact ⟨fun h => ⟨h.1.1, h.2⟩, fun h => ⟨⟨h.1, h.2.trans_le hp'⟩, h.2⟩⟩
    have hw : (∑ i ∈ u, 1/(d i)^5) ≤ (3*((2:ℝ)^(N+1)))^4 * (1/((2:ℝ)^N)^5) := by
      calc
        _ ≤ ∑ _ ∈ u, 1/((2:ℝ)^N)^5 := by
          refine sum_le_sum fun i hi => ?_
          exact one_div_le_one_div_of_le (by positivity)
            (pow_le_pow_left₀ (by positivity) (le_of_not_gt (mem_filter.mp hi).2) _)
        _ = (u.card : ℝ) * (1/((2:ℝ)^N)^5) := by rw [sum_const, nsmul_eq_mul]
        _ ≤ _ := mul_le_mul_of_nonneg_right hu (by positivity)
    have he := sum_filter_add_sum_filter_not t (fun i => d i < (2:ℝ)^N)
      (fun i => 1/(d i)^5)
    rw [hs] at he
    rw [← he]
    refine (add_le_add ih hw).trans (le_of_eq ?_)
    rw [pow_succ]
    field_simp
    ring

/-- Un codage injectif par quatre entiers de taille au plus K b r suffit
pour sommer les puissances inverses. La constante ne dépend pas du nombre
de points. On peut prendre une couleur par appel. -/
theorem grid_inverse_fifth_sum {ι : Type} (s : Finset ι) (p : ι → Fin 4 → ℤ)
    (hp : Set.InjOn p ↑s) (r : ι → ℝ) {K b : ℝ} (hK : 0 < K) (hb : 0 < b)
    (hr : ∀ i ∈ s, 1 ≤ K*b*r i)
    (hc : ∀ i ∈ s, ∀ j, |(p i j : ℝ)| ≤ K*b*r i) :
    (∑ i ∈ s, 1/(r i)^5) ≤ (2592*K^5)*b^5 := by
  by_cases hs : s.Nonempty
  · let d := fun i => K*b*r i
    obtain ⟨i, _, hi⟩ := s.exists_max_image d hs
    obtain ⟨N, hN⟩ := pow_unbounded_of_one_lt (d i) (by norm_num : (1:ℝ) < 2)
    have h := grid_dyadic s p hp d hr hc N
    rw [filter_true_of_mem (fun j hj => (hi j hj).trans_lt hN)] at h
    have h' : (∑ j ∈ s, 1/(d j)^5) ≤ 2592 := by
      linarith [show 0 ≤ 1/(2:ℝ)^N by positivity]
    calc
      _ = (K*b)^5 * (∑ j ∈ s, 1/(d j)^5) := by
        rw [mul_sum]
        refine sum_congr rfl fun j _ => ?_
        unfold d
        rw [mul_pow (K*b), ← mul_div_assoc, mul_div_mul_left _ _ (by positivity)]
      _ ≤ (K*b)^5 * 2592 := mul_le_mul_of_nonneg_left h' (by positivity)
      _ = _ := by ring
  · rw [not_nonempty_iff_eq_empty.mp hs, sum_empty]
    positivity

/-- Borne complète sur le repliement d'une couleur à partir de coordonnées
entières injectives, d'une minoration transverse et de la dérivée sixième. -/
theorem box_grid_coded {ι : Type} (s : Finset ι) {n : ℕ}
    (f ρ : ι → ℝ → ℝ) (x : ℝ) {h b H C K : ℝ}
    (hh : 0 < h) (hb : 0 < b) (hscale : h = H/b) (hC : 0 ≤ C)
    (hp : ∀ p ∈ s, Function.Periodic (f p) ((↑(3*n) : ℝ)*h))
    (hd : ∀ p ∈ s, ∀ j < 6, Differentiable ℝ (iteratedDeriv j (f p)))
    (hρ : ∀ p ∈ s, ∀ t, 3*h ≤ ρ p t)
    (htri : ∀ p ∈ s, ∀ u t : ℝ, u ≤ t → ρ p u ≤ ρ p t + (t-u))
    (hM : ∀ p ∈ s, ∀ t, |iteratedDeriv 6 (f p) t| ≤ C / (ρ p t)^5)
    (code : ι × ℕ → Fin 4 → ℤ) (hc : Set.InjOn code ↑(s ×ˢ range (3*n)))
    (hK : 0 < K) (hKH : 1 ≤ 3*K*H)
    (hcoord : ∀ p ∈ s, ∀ i < 3*n, ∀ j, |(code (p,i) j : ℝ)| ≤ K*b*ρ p (x+i*h)) :
    27 * |∑ p ∈ s, cycle n (grid (f p) x h)| ≤ 2*3^5*C*(2592*K^5)*H^6/b := by
  apply box_grid_bound s f ρ x hh hb hscale hC hp hd hρ htri hM
  refine le_trans (le_of_eq ?_) (grid_inverse_fifth_sum (s ×ˢ range (3*n)) code hc
    (fun pi => ρ pi.1 (x + pi.2*h)) hK hb ?_ ?_)
  · rw [sum_product]
  · intro pi hpi
    have hu := hρ pi.1 (mem_product.mp hpi).1 (x + pi.2*h)
    calc
      _ ≤ 3*K*H := hKH
      _ = K*b*(3*h) := by rw [hscale]; field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_left hu (by positivity)
  · intro pi hpi j
    obtain ⟨hp', hi⟩ := mem_product.mp hpi
    exact hcoord pi.1 hp' pi.2 (mem_range.mp hi) j

#print axioms L7.diff_grid_mvt
#print axioms L7.sixth_grid_radius_bound
#print axioms L7.cycle_grid_bound
#print axioms L7.cycle_grid_radius_bound
#print axioms L7.box_grid_bound
#print axioms L7.grid_inverse_fifth_sum
#print axioms L7.box_grid_coded

end L7
