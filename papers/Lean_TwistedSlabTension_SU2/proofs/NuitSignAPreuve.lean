import NuitSignATetes
import NuitSignAPrix
import NuitSignB

/-! A bounded odd gauge-invariant detector at one time, on one copy.
The spectral head vectors and the observable all live on the same slice. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory Area.Wilson TwistedSlab Haar3.Aire.Flux
open scoped InnerProductSpace
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

structure Detected (β : ℝ) (S : Sectors) (N M : ℕ) [NeZero N] [NeZero M]
    (ψ φ : Lp ℝ 2 (μ N M)) (u : Observable (Slice N M)) : Prop where
  even : Head (partie T (plain β) 1) (μ N M) (S.even.top M) (factor N) ψ
  odd : Head (partie T (plain β) (-1)) (μ N M) (S.odd.top M) (factor N) φ
  parity : ∀ X, u.val (T X) = -u.val X
  invariant : ∀ g X, u.val (gauge g X) = u.val X
  nonneg : 0 ≤ inner ℝ φ (u.act (μ N M) ψ)
  overlap : 1 - 2 * (N:ℝ) * S.gap M ≤ (inner ℝ φ (u.act (μ N M) ψ))^2

variable {N M : ℕ} [NeZero N] [NeZero M] {β σ : ℝ} {S : Sectors}

theorem detect (hb : 0 < β) (hw : WilsonTraces N β S)
    (hd : S.Doublet N σ) (hm : 9*N ≤ M) :
    ∃ (ψ φ : Lp ℝ 2 (μ N M)) (u : Observable (Slice N M)), Detected β S N M ψ φ u := by
  obtain ⟨⟨ψ,he⟩,⟨φ,ho⟩⟩ := heads hb hw hd hm
  have hm' := NeZero.pos M
  obtain ⟨u,f,ht,hg,hn,hu,hk⟩ := sign_test (φ := φ) (ψ := ψ) β (S.odd.top_pos M hm')
    (S.even.top_pos M hm') ho.1 ho.2.1 he.2.1
  refine ⟨ψ,φ,u,he,ho,ht,hg,(abs_nonneg _).trans hu,sign_price hm' (NeZero.pos N) hu ?_⟩
  have hc : Continuous (Function.uncurry (partie T (plain (N:=N) (M:=M) β) 1)) :=
    YM.Copies.TwoSigns.even_kernel_cont β
  obtain ⟨C,hC,hK⟩ := OneBox.exists_bound hc
  exact (hk C hc.measurable hC hK).trans (he.2.2 _ _ _ _ f hn)

omit [NeZero M] in
theorem single (hb : 0 < β) (hw : WilsonTraces N β S) (hd : S.Doublet N σ) :
    ∃ (ψ φ : Lp ℝ 2 (μ N (9*N))) (u : Observable (Slice N (9*N))),
      Detected β S N (9*N) ψ φ u := detect hb hw hd le_rfl

omit [NeZero M] in
theorem Detected.lower {ψ φ : Lp ℝ 2 (μ N (9*N))} {u : Observable (Slice N (9*N))}
    (h : Detected β S N (9*N) ψ φ u) (hd : S.Doublet N σ) :
    0.99999999 ≤ inner ℝ φ (u.act (μ N (9*N)) ψ) := by
  have hs := hd.2.2.2.1
  by_contra! hlt
  have hu := mul_pos (sub_pos.mpr hlt) (add_pos_of_pos_of_nonneg
    (show (0:ℝ) < 0.99999999 by norm_num) h.nonneg)
  nlinarith only [hu, hs, h.overlap]

#print axioms single
#print axioms Detected.lower
end Tension.Detect
