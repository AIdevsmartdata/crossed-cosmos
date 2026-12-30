import NuitSignATVWilson
import NuitSignADates

/-! Total variation on every finite Wilson word law. This bound applies to
both clocks. Rounding absolute dates also supports exact marginalization. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph.TV
open MeasureTheory Markov Area.Wilson TwistedSlab Detect
open scoped InnerProductSpace
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  {P U : E →L[ℝ] E} {ψ : E} {d : ℝ}

lemma original_schedule (hd : 0 < d) :
    Schedule P U ψ d (fun _ => pathVec P U ψ d) := by
  refine ⟨fun _ _ => rfl,?_⟩
  intro a t ha ht
  exact ⟨tick d t,a,ha,tick_price hd ht,fun ts p => by rw [pathVec]⟩

lemma absolute_schedule (hd : 0 < d) :
    Schedule P U ψ d (Dates.vec P U ψ d) := by
  refine ⟨fun _ _ => rfl,?_⟩
  intro a t ha ht
  exact ⟨Dates.steps d a (a+t),a+t,add_nonneg ha ht,Dates.price hd ha ht,
    fun ts p => by rw [Dates.vec]⟩

def variation {k : ℕ} (p q : Path k → ℝ) : ℝ :=
  (∑ x, |p x - q x|) / 2

def Controlled (N : ℕ) (d : ℝ) (ts : List ℝ) (p : Path ts.length → ℝ) : Prop :=
  (∑ x, p x) = 1 ∧ (∀ x, 0 ≤ p x) ∧
  variation p (law ts) ≤ ((ts.length - 1 : ℕ):ℝ) * radius N d / 2

lemma radius_le (N : ℕ) (hd : 0 ≤ d) : radius N d ≤ loss N d + d := by
  unfold radius loss
  refine (Real.sqrt_le_iff.mpr ⟨by positivity,?_⟩)
  have he := Real.sq_sqrt (show (0:ℝ) ≤ 4*N*d by positivity)
  have hn : (0:ℝ) ≤ N*d := by positivity
  have hp : (0:ℝ) ≤ Real.sqrt (4*N*d)*d := by positivity
  nlinarith only [he,hn,hp]

section Wilson
variable {N M : ℕ} [NeZero N] [NeZero M] {β : ℝ} {S : Sectors}
  {v w : Lp ℝ 2 (μ N M)} {u : Observable (Slice N M)}

/-- Both comparisons hold for the same witness, before choosing dates. -/
theorem both (hb : 0 < β) (hw : WilsonTraces N β S) (hg : 0 < S.gap M)
    (h : Detected β S N M v w u) :
    let d := S.gap M
    let P := transfer β S N M
    let U := u.act (μ N M)
    (∀ ts : List ℝ, (∀ t ∈ ts, 0 ≤ t) → Controlled N d ts (pathWeight P U v d ts)) ∧
    (∀ a : ℝ, 0 ≤ a → ∀ bs : List ℝ, (a::bs).Pairwise (· ≤ ·) →
      let ts := Dates.delays a bs
      Controlled N d ts (Dates.weight P U v d a ts)) := by
  have H := budget hb hw h
  have hs : System (transfer β S N M) (u.act (μ N M)) v w (S.gap M) (loss N (S.gap M)) :=
    from_overlap h.even.1 h.odd.1 h.orthogonal hg.le (transfer_norm hb hw)
      h.transfer_even h.transfer_odd (fun z => u.norm_act z) (u.flip w v) h.nonneg h.overlap
  constructor
  · intro ts ht
    refine ⟨path_norm hs ts,fun x => h.path_nonneg ts x,?_⟩
    exact div_le_div_of_nonneg_right
      (words H (original_schedule hg) (le_refl 0) ts ht) (by norm_num)
  · intro a ha bs hb
    let ts := Dates.delays a bs
    refine ⟨Dates.normalized hs a ts,Dates.nonneg hg (fun l p => h.path_nonneg l p) a ts,?_⟩
    exact div_le_div_of_nonneg_right
      (words H (absolute_schedule hg) ha ts (Dates.delays_nonneg a bs hb)) (by norm_num)

omit [NeZero N] in
/-- A form convenient for using the small-loss witness at width 9N. -/
theorem small {ε : ℝ} {ts : List ℝ} {p : Path ts.length → ℝ}
    (hh : Controlled N d ts p) (hd : 0 ≤ d) (he : loss N d + d ≤ ε) :
    variation p (law ts) ≤ ((ts.length - 1 : ℕ):ℝ) * ε / 2 :=
  hh.2.2.trans (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left
    ((radius_le N hd).trans he) (Nat.cast_nonneg _)) (by norm_num))

end Wilson

#print axioms both
#print axioms small
end Tension.Telegraph.TV
