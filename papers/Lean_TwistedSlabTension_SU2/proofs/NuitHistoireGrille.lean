import NuitHistoireModes

/-!
Comparison on a subset of the transverse rows. At aspect one the
centred gap only dominates one mesh. A factor seven in the derivative
bound suffices for the sixth difference over the whole stencil.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Slab
open Finset Filter _root_.L7 Compare
set_option maxHeartbeats 1500000
variable {b m : ℕ}

def row (a : Colour) (p : TransverseMode b m) (f : Mom → ℝ) (N : ℕ) :=
  ∑ i ∈ range N, grid (gridLine a p f) 0 (2 * Real.pi / N) i

def bill (a : Colour) (p : TransverseMode b m) (f : Mom → ℝ) :=
  3 * row a p f (m*b) - row a p f (3*m*b)

lemma bill_wilson (hb : 0 < b) (hm : 0 < m) (a : Colour) (p : TransverseMode b m) :
    bill a p (fun k => - Real.log (lam k)) = waveW (massW a p) := by
  unfold bill row
  rw [row_wilson hb hm a p _ (by positivity), row_wilson hb hm a p _ (by positivity)]
  unfold waveW massW
  push_cast
  ring_nf

lemma bill_relative (a : Colour) (p : TransverseMode b m) (Q : Symbol) :
    bill a p (relativeLog Q) = -2 * (bill a p (ell Q) - bill a p (fun k => - Real.log (lam k))) := by
  have he (N : ℕ) : row a p (relativeLog Q) N =
      -2 * (row a p (ell Q) N - row a p (fun k => - Real.log (lam k)) N) := by
    unfold row
    rw [← sum_sub_distrib,mul_sum]
    refine sum_congr rfl fun i _ => ?_
    unfold grid gridLine relativeLog ell
    ring
  unfold bill
  rw [he,he]
  ring

/- Row identity from YM.Copies.L7.Grille. -/
private lemma row_cycle (n : ℕ) (g : ℝ → ℝ) :
    3 * (∑ i ∈ range n, grid g 0 (2 * Real.pi / n) i) -
      (∑ i ∈ range (3*n), grid g 0 (mesh n) i) = cycle n (grid g 0 (mesh n)) := by
  let u := grid g 0 (mesh n)
  have he : grid g 0 (2 * Real.pi / n) = fun i => u (3*i) := by
    funext i
    dsimp [u, grid]
    rw [show 2 * Real.pi / n = 3 * mesh n by unfold mesh; push_cast; ring]
    push_cast
    ring_nf
  have hsum (r : ℕ) :
      ∑ i ∈ range (3*r), u i = ∑ j ∈ range r, (u (3*j) + u (3*j+1) + u (3*j+2)) := by
    induction r with
    | zero => simp
    | succ r ih =>
      rw [Nat.mul_succ,sum_range_succ,sum_range_succ,sum_range_succ,ih,sum_range_succ]
      ring
  rw [he,hsum n,mul_sum,← sum_sub_distrib]
  exact sum_congr rfl fun i _ => by dsimp [u]; ring

lemma relative_single {σ C c M : ℝ} {Q : Symbol} (hQ : Admissible Q σ C c)
    (hM : 0 < M) (H : ∀ (k : Mom) (t : ℝ), 0 < radius k t →
      (∀ j : ℕ, DifferentiableAt ℝ (iteratedDeriv j (line Q k)) t) ∧
        |iteratedDeriv 6 (line Q k) t| ≤ M / (radius k t)^5)
    (hb : 0 < b) (hm : 0 < m) (a : Colour) (p : TransverseMode b m) :
    27 * |bill a p (relativeLog Q)| ≤
      mesh (m*b)^6 * (2*(7^5*M) * ∑ i ∈ range (3*(m*b)), radii a p i) := by
  have hh : 0 < mesh (m*b) := by unfold mesh; positivity
  have hp : Function.Periodic (gridLine a p (relativeLog Q)) ((↑(3*(m*b)) : ℝ) * mesh (m*b)) := by
    rw [show (↑(3*(m*b)) : ℝ) * mesh (m*b) = 2 * Real.pi by unfold mesh; field_simp]
    exact ld_relative_periodic (Q := Q) hQ.periodic (transverse a p)
  let W := fun i => (7^5*M) * radii a p i
  have hw (i) : 0 ≤ W i := mul_nonneg (by positivity) (radii_nonneg a p i)
  have hpos (t : ℝ) : 0 < radius (transverse a p) t := hh.trans_le (mesh_le hb hm a p t)
  have hder (i : ℕ) (_ : i < 3*(m*b)) (t : ℝ)
      (ht : t ∈ Set.Icc (0 + i * mesh (m*b)) (0 + i * mesh (m*b) + 6 * mesh (m*b))) :
      |iteratedDeriv 6 (gridLine a p (relativeLog Q)) t| ≤ W i := by
    simp only [zero_add] at ht
    let s := (i:ℝ) * mesh (m*b)
    let k := transverse a p
    have hs := hpos s
    have ht' := hpos t
    have hle : radius k s ≤ 7 * radius k t := by
      have hh' := triangle k s t ht.1
      have hg := mesh_le hb hm a p t
      have hu : t ≤ s + 6*mesh (m*b) := ht.2
      change mesh (m*b) ≤ radius k t at hg
      linarith
    refine (H _ t ht').2.trans ?_
    unfold W radii
    rw [← mul_div_assoc,mul_one]
    apply (div_le_div_iff₀ (pow_pos ht' 5) (pow_pos hs 5)).mpr
    exact (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hs.le hle 5) hM.le).trans_eq
      (by dsimp only [s,k]; ring)
  have he : bill a p (relativeLog Q) =
      cycle (m*b) (grid (gridLine a p (relativeLog Q)) 0 (mesh (m*b))) := by
    unfold bill row
    rw [Nat.mul_assoc 3 m b]
    exact row_cycle _ _
  rw [he]
  refine (cycle_grid_bound _ 0 hh hp W (fun j _ t => (H _ _ (hpos t)).1 j) hder).trans
    (mul_le_mul_of_nonneg_left ?_ (by positivity))
  apply (triples_bound _ hw _).trans_eq
  unfold W
  rw [← mul_sum, ← mul_assoc]

def Rconstant (M : ℝ) := (2 * Real.pi / 3)^6 * (2*(7^5*M)) * 2592 * (3/Real.pi)^5

lemma relative_all {σ C c M : ℝ} {Q : Symbol} (hQ : Admissible Q σ C c)
    (hM : 0 < M) (H : ∀ (k : Mom) (t : ℝ), 0 < radius k t →
      (∀ j : ℕ, DifferentiableAt ℝ (iteratedDeriv j (line Q k)) t) ∧
        |iteratedDeriv 6 (line Q k) t| ≤ M / (radius k t)^5)
    (hb : 0 < b) (hm : 0 < m) (a : Colour) (F : Finset (TransverseMode b m)) :
    (∑ p ∈ F, bill a p (ell Q)) ≤ Wconstant + Rconstant M := by
  have hr : 27 * (∑ p ∈ F, |bill a p (relativeLog Q)|) ≤ Rconstant M := by
    rw [mul_sum]
    refine (sum_le_sum (s := F) fun p _ => relative_single hQ hM H hb hm a p).trans ?_
    rw [← mul_sum,← mul_sum]
    refine le_trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left (subsum hb hm a F) (by positivity)) (by positivity)) ?_
    have he : mesh (m*b)^6 * (2*(7^5*M) * (2592 * (K m)^5 * (b:ℝ)^5)) =
        Rconstant M / ((m*b:ℕ):ℝ) := by
      unfold Rconstant mesh K
      push_cast
      field_simp
    rw [he]
    exact div_le_self (by unfold Rconstant; positivity)
      (by exact_mod_cast (show 1 ≤ m*b from Nat.mul_pos hm hb))
  calc
    _ ≤ ∑ p ∈ F, (waveW (massW a p) + 27 * |bill a p (relativeLog Q)|) := by
      refine sum_le_sum fun p _ => ?_
      have he := bill_relative a p Q
      rw [bill_wilson hb hm] at he
      linarith only [he, neg_abs_le (bill a p (relativeLog Q)), abs_nonneg (bill a p (relativeLog Q))]
    _ ≤ _ := by
      rw [sum_add_distrib,← mul_sum]
      exact add_le_add (wave_sum hb hm a F) hr

theorem subgrid_bound (σ C c : ℝ) (hσ : 0 < σ) (hC : 0 < C) (hc : 0 < c) :
    ∃ B : ℝ, 0 < B ∧ ∀ {Q : Symbol}, Admissible Q σ C c →
      ∀ {b m : ℕ}, 0 < b → 0 < m → ∀ F : Finset (TransverseMode b m),
      (∑ a : Colour, ∑ p ∈ F, bill a p (ell Q)) ≤ B := by
  obtain ⟨M,hM,H⟩ := uniform_six hσ hC hc
  refine ⟨3*(Wconstant+Rconstant M),by unfold Wconstant Rconstant; positivity,?_⟩
  intro Q hQ b m hb hm F
  have hu := sum_le_sum (s := (univ : Finset Colour))
      (fun a _ => relative_all hQ hM (H hQ) hb hm a F)
  simpa only [sum_const,card_univ,nsmul_eq_mul,Fintype.card_fin,Nat.cast_ofNat] using hu

#print axioms subgrid_bound
end YM.Copies.L7.Slab
