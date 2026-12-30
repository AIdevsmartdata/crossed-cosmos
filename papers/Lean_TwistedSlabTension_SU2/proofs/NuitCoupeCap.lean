import NuitCoupe
import Sectors

/-! No assumption about which sector contains the maximal eigenvalue
on the product of k copies. An exponential growth comparison suffices. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip
open MeasureTheory ChaineHaar Filter
open scoped Topology InnerProductSpace
set_option maxHeartbeats 800000

lemma cap_of_trace {I : Type} {x : I → ℝ} (S : Sectors) {M : ℕ} (hm : 1 ≤ M)
    (k : ℕ) (hx : ∀ i, 0 ≤ x i) (h : ∀ v, 1 ≤ v →
      HasSum (fun i => (x i)^v) (S.Z M v ^ k)) (i : I) :
    x i ≤ S.even.top M ^ k := by
  by_contra! hlt
  have hp := S.even.top_pos M hm
  have hpos := pow_pos hp k
  have hx' := hpos.trans hlt
  let c := (2 * (1 + S.even.r M 1)) ^ k
  have h0 := S.even.r_nonneg hm (by decide : 1 ≤ 1)
  have hc : 0 < c := by unfold c; positivity
  have hlim := tendsto_pow_atTop_nhds_zero_of_lt_one
    (div_nonneg hpos.le hx'.le) ((div_lt_one hx').mpr hlt)
  obtain ⟨v,hv,hs⟩ := ((eventually_ge_atTop (1:ℕ)).and
    (hlim.eventually (gt_mem_nhds (show (0:ℝ) < 1 / c by positivity)))).exists
  have hz : S.Z M v ≤ (S.even.top M)^v * (2 * (1 + S.even.r M 1)) := by
    calc
      _ ≤ 2 * S.even.Y M v := by
        unfold Sectors.Z
        linarith [S.lt M v hm hv]
      _ = S.even.top M ^ v * (2 * (1 + S.even.r M v)) := by
        rw [S.even.form M v hm hv]; ring
      _ ≤ _ := by gcongr; exact S.even.anti hm le_rfl hv
  have hzz : 0 ≤ S.Z M v :=
    (add_pos (S.even.Y_pos hm hv) (S.odd.Y_pos hm hv)).le
  have H := (le_hasSum (h v hv) i fun j _ => pow_nonneg (hx j) v).trans
    (pow_le_pow_left₀ hzz hz k)
  rw [mul_pow,← pow_mul,Nat.mul_comm v k,pow_mul] at H
  have hs' : (S.even.top M ^ k / x i) ^ v < 1/c := hs
  rw [div_pow,div_lt_div_iff₀ (pow_pos hx' _) hc,one_mul] at hs'
  exact hs'.not_ge H

/-- All indices including zero modes are retained. The value 0^0 = 1 is
essential at v=N for the doubled insertion. -/
lemma reindex {I : Type} [Countable I] {u a b : I → ℝ} {cap : ℝ} {N : ℕ}
    (hn : 1 ≤ N) (hc : 0 ≤ cap) (hu : ∀ i, u i ∈ Set.Icc (0:ℝ) cap)
    (hab : ∀ i, a i ^ 2 ≤ b i) {Z A Q : ℕ → ℝ}
    (hz : ∀ v, N ≤ v → HasSum (fun i => u i ^ v) (Z v))
    (ha : ∀ v, N ≤ v → HasSum (fun i => a i * u i ^ (v-N/2)) (A v))
    (hb : ∀ v, N ≤ v → HasSum (fun i => b i * u i ^ (v-N)) (Q v)) :
    Nonempty (Cut N cap Z A Q) := by
  classical
  obtain ⟨e,he⟩ := Countable.exists_injective_nat I
  let pad (z : I → ℝ) := Function.extend e z (fun _ => 0)
  have hit (z : I → ℝ) (i) : pad z (e i) = z i := he.extend_apply _ _ _
  have miss (z : I → ℝ) (j) (hj : j ∉ Set.range e) : pad z j = 0 :=
    Function.extend_apply' _ _ _ hj
  refine ⟨pad u,pad a,pad b,?_,?_,?_,?_,?_⟩
  · intro j
    by_cases hj : j ∈ Set.range e
    · obtain ⟨i,rfl⟩ := hj
      rw [hit]
      exact hu i
    · rw [miss _ _ hj]
      exact ⟨le_rfl,hc⟩
  · intro j
    by_cases hj : j ∈ Set.range e
    · obtain ⟨i,rfl⟩ := hj
      rw [hit,hit]
      exact hab i
    · rw [miss _ _ hj,miss _ _ hj]; norm_num
  · intro v hv
    apply (he.hasSum_iff (f := fun j => pad u j ^ v)
      (fun j hj => by rw [miss _ _ hj,zero_pow (by omega)])).mp
    exact (hz v hv).congr_fun fun i => by simp only [Function.comp_apply,hit]
  · intro v hv
    apply (he.hasSum_iff (f := fun j => pad a j * pad u j ^ (v-N/2))
      (fun j hj => by rw [miss a _ hj,zero_mul])).mp
    exact (ha v hv).congr_fun fun i => by simp only [Function.comp_apply,hit]
  · intro v hv
    apply (he.hasSum_iff (f := fun j => pad b j * pad u j ^ (v-N))
      (fun j hj => by rw [miss b _ hj,zero_mul])).mp
    exact (hb v hv).congr_fun fun i => by simp only [Function.comp_apply,hit]

/-- Gluing input consists only of identities of integrals and regularity
of two kernels. No spectral decomposition enters this definition. -/
structure Glued (N : ℕ) (Z A Q : ℕ → ℝ) where
  X : Type
  [meas : MeasurableSpace X]
  [top : TopologicalSpace X]
  [compact : CompactSpace X]
  [borel : BorelSpace X]
  [countable : SecondCountableTopology X]
  μ : Measure X
  [prob : IsProbabilityMeasure μ]
  K : X → X → ℝ
  P : X → X → ℝ
  hc : Continuous (Function.uncurry K)
  hs : ∀ x y, K x y = K y x
  hp : YM.Analysis.NNKernel (fun x y => (K x y : ℂ))
  hb : Noyau.Borne P
  zero : ∀ v, 1 ≤ v → Noyau.cyc μ K v = Z v
  one : ∀ v, N ≤ v → single μ K P (v-N/2) = A v
  two : ∀ v, N ≤ v → pair μ K P (v-N) = Q v

attribute [local instance] Glued.meas Glued.top Glued.compact Glued.borel
  Glued.countable Glued.prob

theorem to_cut (S : Sectors) {M N : ℕ} (hm : 1 ≤ M) (hn : 1 ≤ N)
    (k : ℕ) {A Q : ℕ → ℝ} (g : Glued N (fun v => S.Z M v ^ k) A Q) :
    Nonempty (Cut N (S.even.top M ^ k) (fun v => S.Z M v ^ k) A Q) := by
  haveI : Nonempty g.X := nonempty_of_isProbabilityMeasure g.μ
  obtain ⟨I,b,l,hl,hf,h⟩ := Mercer.spectrum g.μ g.hc g.hs g.hp
  haveI : Fact ((2 : ENNReal) ≠ ⊤) := ⟨ENNReal.ofNat_ne_top⟩
  haveI : SecondCountableTopology (Lp ℝ 2 g.μ) := Lp.SecondCountableTopology
  haveI : Countable I := OneBox.countable_basis b
  have hz (v) (hv : 1 ≤ v) : HasSum (fun i => (l i)^v) (S.Z M v ^ k) := by
    rw [← g.zero v hv]
    exact h v hv
  obtain ⟨C,_,hb⟩ := OneBox.exists_bound g.hc
  have hK : Noyau.Borne g.K := ⟨g.hc.measurable,C,hb⟩
  exact reindex (u := l) (a := fun i => diag g.P (b i)) (b := fun i => row g.P (b i))
    hn (pow_nonneg (S.even.top_pos M hm).le k)
    (fun i => ⟨hl i,cap_of_trace S hm k hl hz i⟩) (fun i => diag_sq g.hb _ (b.orthonormal.1 i))
    (fun v hv => hz v (hn.trans hv)) (fun v hv => by
      rw [← g.one v hv]
      exact single_sum g.hb hK b l hf _ (by omega))
    (fun v hv => by rw [← g.two v hv]; exact pair_sum g.hb hK b l hf _)

#print axioms to_cut
end Tension.Strip
