import YM.Copies.Piece
import YM.Copies.Operateur

/-!
# NEW FILE. A gap uniform in the lattice spacing for SU(2) in four dimensions, on a twisted piece

**The model.** SU(2) lattice gauge theory in dimension four with the Wilson action, weight `exp (-β ∑ (1 - Re tr U / 2))` over
the plaquettes `U`, on a periodic section `N × N × M` and with one time direction. One unit of 't Hooft flux goes through the
short plane `N × N` : in each plane of this kind the plaquette at the corner has the sign `-1`. `transfert β` is the kernel of
one time step on the square integrable functions of the fields of a section (`Operateur.lean`).

**The statement `TwistedGap g`.** For every large number `βb` there are a side `b` (between `100 (log βb)²` and a power of
`log βb`), odd integers `1 = D 0 < D 1 < …` and couplings `β J` with `β 0 = βb` and `β J / log (D J) → 11/(3π²)` (asymptotic
freedom), such that, for every `J` and every even `M ≥ 9N` with `N = b * D J`, the transfer operator has a continuous, strictly
positive eigenfunction, with the eigenvalue `lam`, and on the functions which are orthogonal to it and have no electric flux
along `M` its norm is at most `lam * exp (-g/N)`.
In the unit where the lattice spacing is `1 / D J`, the short sides have the length `b` and the gap is at least `g/b`, for all
the lattice spacings and all the lengths `M`.

**What this is not.** The two short sides stay finite, and they are short: the coupling at the scale of the side is weak. The
law of `β J` fixes its leading term only, so the statement does not fix the length of the short sides in the unit of the
dynamical scale of the theory. `β₁` is not explicit, and the sequences `D` and `β` are those of the construction. The states
with electric flux along `M` are not covered. Nothing is said about a theory without lattice.

**The hypothesis.** `Arrival K` (in `Arrivee.lean`) compares three finite-dimensional integrals at one scale.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open Filter
open scoped Topology

/-- **The statement.** See the comment at the top of the file. -/
def TwistedGap (g : ℝ) : Prop :=
  ∃ (C β₁ : ℝ) (A : ℕ), 0 < C ∧ ∀ βb : ℝ, β₁ ≤ βb → ∃ (b : ℕ) (D : ℕ → ℕ) (β : ℕ → ℝ),
    4 ∣ b ∧ 100 * (Real.log βb)^2 ≤ (b:ℝ) ∧ (b:ℝ) ≤ C * (Real.log βb)^A ∧
    D 0 = 1 ∧ StrictMono D ∧ (∀ J, Odd (D J)) ∧ β 0 = βb ∧
    Tendsto (fun J => β J / Real.log (D J)) atTop (𝓝 (11 / (3 * Real.pi^2))) ∧
    ∀ J M : ℕ, Even M → 9 * (b * D J) ≤ M →
      ∃ _ : ∀ i, NeZero (cotes (b * D J) M i), GapOp (β J) (b * D J) M (g / (b * D J : ℕ))

lemma cotes_pos {N M : ℕ} (hN : 0 < N) (hM : 0 < M) (i : Fin 3) : NeZero (cotes N M i) := by
  constructor
  fin_cases i <;> simp [cotes] <;> omega

/-- The twisted piece, for the operator. -/
theorem piece_operateur {K x g : ℝ} (hK0 : 0 ≤ K) (hK5 : K ≤ 5) (hxK : K + 1/5000 ≤ 4 * (1 + 3*x)) (hx : x ≤ 1/20)
    (hg : Real.sqrt 27 * (1+x)^12 * x ≤ Real.exp (-(3*g))) (hg0 : 0 < g) (h7 : Arrival K) : TwistedGap g := by
  obtain ⟨C,β₁,A,hC,h⟩ := piece_tordue hK0 hK5 hxK hx hg h7
  refine ⟨C,β₁,A,hC,fun βb hβ => ?_⟩
  obtain ⟨b,D,β,h1,h2,h3,h4,h5,h6,h7,h8,h9⟩ := h βb hβ
  refine ⟨b,D,β,h1,h2,h3,h4,h5,h6,h7,h8,fun J M hM hM9 => ?_⟩
  have hgap := h9 J M hM hM9
  obtain ⟨hN,hM0⟩ := gapAt_pos hgap
  haveI hi := cotes_pos hN hM0
  exact ⟨hi, gapOp_of_gapAt (β J) (div_pos hg0 (by exact_mod_cast hN)) hgap⟩

/-- The arithmetic for `K = 4.59`. -/
lemma nombre_459 : Real.sqrt 27 * (1+(0.0492:ℝ))^12 * 0.0492 ≤ Real.exp (-(3*0.26)) := by
  have hs : Real.sqrt 27 ≤ 5.2 := Real.sqrt_le_iff.mpr ⟨by norm_num, by norm_num⟩
  have ht := Real.add_one_le_exp (-(3*0.26)/128)
  have he := pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ -(3*0.26)/128 + 1) ht 128
  rw [← Real.exp_nat_mul, show ((128:ℕ):ℝ)*(-(3*0.26)/128) = -(3*0.26) by norm_num] at he
  refine le_trans ?_ he
  linarith only [hs]

/-- **`Arrival 4.59` gives the gap `0.26/N` on the twisted piece, uniformly in the lattice spacing and in `M`.** -/
theorem piece_459 (h : Arrival 4.59) : TwistedGap 0.26 :=
  piece_operateur (K := 4.59) (x := 0.0492) (by norm_num) (by norm_num) (by norm_num) (by norm_num) nombre_459 (by norm_num) h
end YM.Copies

#print axioms YM.Copies.piece_459
