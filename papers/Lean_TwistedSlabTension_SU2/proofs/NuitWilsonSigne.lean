import YM.Copies.Familles

/-! Spectral expansion of both parities for the Wilson boxes. The projection
adapts the earlier signed argument from Impair.lean and YM.Copies.Spectre.
The required signed statement is proved below in projected_signed. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns
open MeasureTheory ChaineHaar PlanLean2 Matrix
open scoped BigOperators Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 3000000

theorem projected_signed (s : ℝ) (hs : s * s = 1) {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X]
    [BorelSpace X] (μ : Measure X) [IsProbabilityMeasure μ] {K : X → X → ℝ} (hc : Continuous (Function.uncurry K))
    (hsym : ∀ x y, K x y = K y x) {J : X → X} (hJc : Continuous J) (hJ : MeasurePreserving J μ μ)
    (hJJ : ∀ x, J (J x) = x) (hKJ : ∀ x y, K (J x) (J y) = K x y) :
    ∃ (I : Type) (t : I → ℝ), (∀ a : ℕ, 2 ≤ a →
      HasSum (fun i => t i ^ a) ((traceTordue μ K id a + s * traceTordue μ K J a) / 2)) := by
  haveI : Nonempty X := nonempty_of_isProbabilityMeasure μ
  let R := Haar3.Aire.Flux.partie J K s
  have hR : Continuous (Function.uncurry R) := by
    have h1 : Continuous fun p : X × X => K (J p.1) p.2 := hc.comp ((hJc.comp continuous_fst).prodMk continuous_snd)
    exact (hc.add (continuous_const.mul h1)).div_const 2
  have hRs : ∀ x y, R x y = R y x := Haar3.Aire.Flux.partie_symm hJJ hsym hKJ s
  obtain ⟨C, hC0, hCb⟩ := OneBox.exists_bound hR
  obtain ⟨I, b, l, -, h⟩ := OneBox.exists_spectrum (μ := μ) hR hC0 hCb hRs
  obtain ⟨D, -, hDb⟩ := OneBox.exists_bound hc
  have hK : Noyau.Borne K := ⟨hc.measurable, D, hDb⟩
  refine ⟨I, l, fun a ha => ?_⟩
  obtain ⟨m, rfl⟩ : ∃ m, a = m + 1 := ⟨a - 1, by omega⟩
  have ht := h (m+1) ha
  have e1 : Noyau.cyc μ R (m+1) = (traceTordue μ K id (m+1) + s * traceTordue μ K J (m+1)) / 2 := by
    have h1 := Haar3.Aire.Flux.cyc_partie μ hK hJ hJJ hKJ hs m
    have h3 : traceTordue μ K J (m+1) = ∫ x, Noyau.iter μ K m (J x) x ∂μ := Haar3.Aire.Flux.cyc_tordu μ hK hJ.measurable m
    have h4 : traceTordue μ K id (m+1) = Noyau.cyc μ K (m+1) := traceTordue_id μ K (m+1)
    rw [h3, h4]; exact h1
  rw [e1] at ht
  exact ht

def fluxY (s β : ℝ) (N M t : ℕ) : ℝ :=
  (boxZ β N false M t + s * boxZ β N true M t) / 2

theorem spectral_signed (s : ℝ) (hs : s * s = 1) (β : ℝ) {N M : ℕ} (hN : 0 < N) (hM : 0 < M) :
    ∃ (I : Type) (x : I → ℝ), ∀ a : ℕ, 2 ≤ a → HasSum (fun i => x i ^ a) (fluxY s β N M a) := by
  let L : Fin 3 → ℕ := ![M, N, N]
  haveI hL : ∀ i, NeZero (L i) := by
    intro i; constructor; fin_cases i <;> simp [L] <;> omega
  let m : Fin 3 → Fin 3 → Bool := fun i j => flux false i.succ j.succ
  let s₁ : Fin 3 → Bool := ![true, false, false]
  let μ : Measure (Lien L → S.El) := Measure.pi fun _ => haarP S.El
  haveI : IsProbabilityMeasure μ := by unfold μ; infer_instance
  have hw := wt_poids β
  obtain ⟨I,x,h⟩ := projected_signed s hs μ (K := noyau (wt β) negOne m) (noyau_continu hw.cont negOne m) (noyau_sym hw negOne m)
    (J := torsion negOne s₁) (torsion_continue negOne s₁) (torsion_mesure negOne s₁) (torsion_involutive negOne_sq s₁)
    (noyau_torsion (wt β) negOne_comm s₁ m)
  refine ⟨I,x,fun a ha => ?_⟩
  have h0 : 0 < a := by omega
  haveI : NeZero a := ⟨h0.ne'⟩
  haveI hs := sides_pos hN hM h0
  haveI hs' : ∀ i, NeZero ((Fin.cons a L : Fin 4 → ℕ) i) := hs
  have e0 : boxZ β N false M a = traceTordue μ (noyau (wt β) negOne m) id a := by
    unfold boxZ; rw [dif_pos ⟨hN,hM,h0⟩]
    have h1 := Zt_trace (L := L) hw negOne_comm negOne_sq (a := a) (κ := flux false) (s := fun _ => false) (m := m)
      (by decide) (fun i j => rfl)
    have h2 : torsion (L := L) negOne (fun _ => false) = id := funext fun X => torsion_nulle negOne X
    rw [h2] at h1; exact h1
  have e1 : boxZ β N true M a = traceTordue μ (noyau (wt β) negOne m) (torsion negOne s₁) a := by
    unfold boxZ; rw [dif_pos ⟨hN,hM,h0⟩]
    exact Zt_trace (L := L) hw negOne_comm negOne_sq (a := a) (κ := flux true) (s := s₁) (m := m)
      (by decide) (by decide)
  unfold fluxY; rw [e0, e1]; exact h a ha



def oddY (β : ℝ) (N M t : ℕ) := fluxY (-1) β N M t

lemma odd_eq (β : ℝ) (N M t : ℕ) :
    oddY β N M t = (boxZ β N false M t - boxZ β N true M t)/2 := by
  unfold oddY fluxY
  ring

lemma odd_symm (β : ℝ) {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) :
    oddY β N M t = oddY β N t M := by
  rw [odd_eq, odd_eq, boxZ_symm β hN hM ht true, boxZ_symm β hN hM ht false]

theorem odd_even_powers (β : ℝ) {N M : ℕ} (hN : 0 < N) (hM : 0 < M) :
    ∃ (I : Type) (x : I → ℝ), (∀ i, 0 ≤ x i) ∧
      ∀ a : ℕ, 1 ≤ a → HasSum (fun i => x i ^ a) (oddY β N M (2*a)) := by
  obtain ⟨I,x,hx⟩ := spectral_signed (-1) (by norm_num) β hN hM
  exact ⟨I,fun i => x i ^ 2,fun i => sq_nonneg _,fun a ha => by
    simpa only [oddY, ← pow_mul] using hx (2*a) (by omega)⟩

lemma odd_nonneg (β : ℝ) {N M a : ℕ} (hN : 0 < N) (hM : 0 < M) (ha : 1 ≤ a) :
    0 ≤ oddY β N M (2*a) := by
  obtain ⟨I,x,hx,h⟩ := odd_even_powers β hN hM
  exact (h a ha).nonneg fun i => pow_nonneg (hx i) a

lemma odd_lt_even (β : ℝ) {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) :
    oddY β N M t < Yf β N M t := by
  rw [odd_eq, Yf]
  linarith [boxZ_pos β hN hM ht true]


lemma row_positive (β : ℝ) {N M a b : ℕ} (hN : 0 < N) (hM : 0 < M)
    (ha : 1 ≤ a) (hb : 1 ≤ b) (hp : 0 < oddY β N M (2*a)) :
    0 < oddY β N M (2*b) := by
  obtain ⟨I,x,hx,h⟩ := odd_even_powers β hN hM
  obtain ⟨i,hi⟩ : ∃ i, 0 < x i := by
    by_contra hn
    push Not at hn
    have hz : (fun i => x i ^ a) = fun _ => 0 :=
      funext fun i => by rw [le_antisymm (hn i) (hx i), zero_pow (by omega)]
    have hh := h a ha
    rw [hz] at hh
    exact hp.ne' (hh.unique hasSum_zero)
  exact (pow_pos hi b).trans_le (le_hasSum (h b hb) i (fun j _ => pow_nonneg (hx j) b))

/-- The nonvanishing problem on all even rectangles reduces to the single
smallest long square, independently of the size N of the twisted plane. -/
theorem odd_all_even_iff (β : ℝ) {N : ℕ} (hN : 0 < N) :
    (∀ M t : ℕ, 1 ≤ M → 1 ≤ t → 0 < oddY β N (2*M) (2*t)) ↔
      0 < oddY β N 2 2 := by
  constructor
  · intro h
    simpa using h 1 1 le_rfl le_rfl
  · intro h M t hM ht
    have e : 0 < oddY β N 2 (2*M) :=
      row_positive β (a := 1) hN (by decide) le_rfl hM (by simpa using h)
    rw [odd_symm β hN (by decide) (by omega)] at e
    exact row_positive β (a := 1) hN (by omega) le_rfl ht (by simpa using e)

#print axioms odd_even_powers
#print axioms odd_all_even_iff
end YM.Copies.TwoSigns
