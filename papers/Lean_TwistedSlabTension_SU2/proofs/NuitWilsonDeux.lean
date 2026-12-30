import NuitWilsonRows
import NuitWilsonPos

/-! Exact numerical sectors for the Wilson traces in units of two, with
no hypotheses beyond β > 0 and a nonempty transverse section. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns
open Tension

def Matches (β : ℝ) (N step : ℕ) (s : Sectors) : Prop :=
  ∀ M t : ℕ, 1 ≤ M → 1 ≤ t →
    boxZ β N false (step*M) (step*t) = s.even.Y M t + s.odd.Y M t ∧
    boxZ β N true (step*M) (step*t) = s.even.Y M t - s.odd.Y M t

lemma make_sectors {β : ℝ} {N step : ℕ} (hN : 0 < N) (hs : 0 < step)
    (hy : ∀ M, 1 ≤ M → 0 < oddY β N (step*M) (step*1))
    (p : Powers fun M t => Yf β N (step*M) (step*t))
    (q : Powers fun M t => oddY β N (step*M) (step*t)) :
    ∃ s, Matches β N step s := by
  obtain ⟨e,he⟩ := sector_of_powers _ (fun M t hM ht =>
    Yf_symm β hN (Nat.mul_pos hs hM) (Nat.mul_pos hs ht))
    (fun M hM => Yf_pos β hN (Nat.mul_pos hs hM) (Nat.mul_pos hs Nat.one_pos)) p
  obtain ⟨o,ho⟩ := sector_of_powers _ (fun M t hM ht =>
    odd_symm β hN (Nat.mul_pos hs hM) (Nat.mul_pos hs ht)) hy q
  have hlt : ∀ M t, 1 ≤ M → 1 ≤ t → o.Y M t < e.Y M t := by
    intro M t hM ht
    rw [ho,he]
    exact odd_lt_even β hN (Nat.mul_pos hs hM) (Nat.mul_pos hs ht)
  refine ⟨⟨e,o,hlt⟩,?_⟩
  intro M t _ _
  dsimp only
  simp only [he,ho,odd_eq,Yf]
  constructor <;> ring

theorem sectors_two {β : ℝ} (hb : 0 < β) {N : ℕ} (hN : 0 < N) :
    ∃ s, Matches β N 2 s := by
  refine make_sectors hN (by decide : 0 < 2)
    (fun M hM => odd_all_even hb hN hM Nat.one_pos) ?_
    (fun M hM => odd_even_powers β hN (Nat.mul_pos (by decide) hM))
  intro M hM
  obtain ⟨I,x,hx,h⟩ := spectral β hN (show 0 < 2*M by omega)
  exact ⟨I,fun i => x i ^ 2,fun _ => sq_nonneg _,fun t ht => by
    simpa only [← pow_mul] using h (2*t) (even_two_mul t) (by omega)⟩

/-- Once positivity and the first power are available, a single winding
link also suffices for arbitrary odd long sides. -/
theorem sectors_one {β : ℝ} (hb : 0 < β) {N : ℕ} (hN : 0 < N)
    (p : Powers (Yf β N)) (q : Powers (oddY β N)) :
    ∃ s, Matches β N 1 s := by
  refine make_sectors hN Nat.one_pos ?_ (by simpa only [one_mul] using p)
    (by simpa only [one_mul] using q)
  intro M hM
  simp only [one_mul]
  rw [odd_symm β hN hM Nat.one_pos]
  obtain ⟨I,x,hx,h⟩ := q 1 le_rfl
  have hp := odd_one_two hb hN
  obtain ⟨i,hi⟩ : ∃ i, 0 < x i := by
    by_contra hn
    push Not at hn
    have hz : (fun i => x i ^ 2) = fun _ => 0 :=
      funext fun i => by rw [le_antisymm (hn i) (hx i), zero_pow (by decide)]
    have hh := h 2 (by decide)
    rw [hz] at hh
    exact hp.ne' (hh.unique hasSum_zero)
  exact (pow_pos hi M).trans_le (le_hasSum (h M hM) i (fun j _ => pow_nonneg (hx j) M))

#print axioms sectors_one
#print axioms sectors_two
end YM.Copies.TwoSigns
