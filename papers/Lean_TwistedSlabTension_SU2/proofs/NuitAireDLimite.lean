import NuitAireDErreur

/-!
Limit in time, then in the other long direction. The comparison of
consecutive square tori avoids a restriction on the sequence of widths.
-/
set_option autoImplicit false
noncomputable section
namespace Area
open Filter
open scoped Topology
set_option maxHeartbeats 650000
variable {T : Tension.Sector} {w : Readout} {L M u v : ℕ} {g : ℝ}

def Iterated (w : Readout) (u v : ℕ) (a : ℝ) : Prop :=
  ∃ b : ℕ → ℝ, Tendsto b atTop (𝓝 a) ∧
    ∀ᶠ M : ℕ in atTop, Tendsto (w u v M) atTop (𝓝 (b M))

lemma decay_limit (hg : 0 < g) :
    Tendsto (fun n : ℕ => 3 * decay g ^ n) atTop (𝓝 0) := by
  simpa only [mul_zero] using
    (tendsto_pow_atTop_nhds_zero_of_lt_one (decay_pos g).le (decay_lt hg)).const_mul 3

lemma Compare.time (h : Compare T w) (ht : T.LightTail L g) (hg : 0 < g)
    (hu : 0 < u) (hv : 0 < v) (hm : L ≤ M)
    (h1 : 2*u < M) (h2 : 4*v+12 ≤ M) :
    ∃ b : ℝ, Tendsto (w u v M) atTop (𝓝 b) ∧
      |b - w u v M M| ≤ 3 * decay g ^ M := by
  have hc : CauchySeq (w u v M) := by
    refine Metric.cauchySeq_iff'.mpr ?_
    intro ε hε
    obtain ⟨k,hk,hδ⟩ := ((eventually_ge_atTop M).and
      ((decay_limit hg).eventually (gt_mem_nhds hε))).exists
    refine ⟨k,fun n hn => ?_⟩
    rw [Real.dist_eq]
    exact lt_of_le_of_lt (h.bound ht hg hu hv hm h1 h2 hk (by omega) (by omega)) hδ
  obtain ⟨b,hb⟩ := cauchySeq_tendsto_of_complete hc
  refine ⟨b,hb,le_of_tendsto (hb.sub tendsto_const_nhds |>.abs) ?_⟩
  filter_upwards [eventually_ge_atTop M] with t ht'
  exact h.bound ht hg hu hv hm h1 h2 le_rfl (by omega) (by omega)

lemma Compare.squares (h : Compare T w) (he : Exchange w) (ht : T.LightTail L g) (hg : 0 < g)
    (hu : 0 < u) (hv : 0 < v) :
    ∃ a : ℝ, Tendsto (fun n => w u v n n) atTop (𝓝 a) := by
  let k := L + 4*(u+v) + 12
  let y := fun n : ℕ => w u v (n+k) (n+k)
  have hc : CauchySeq y := by
    apply cauchySeq_of_le_geometric (decay g) 6 (decay_lt hg)
    intro n
    let m := n+k
    have hm : L + 4*(u+v) + 12 ≤ m := Nat.le_add_left _ _
    have a := h.bound ht hg hu hv (by omega : L ≤ m) (by omega) (by omega) le_rfl
      (by omega : m ≤ 2*m) (by omega : m ≤ 2*(m+1))
    have b := h.bound ht hg hv hu (by omega : L ≤ m+1) (by omega) (by omega) le_rfl
      (by omega : m+1 ≤ 2*m) (by omega : m+1 ≤ 2*(m+1))
    rw [← he u v m (m+1) hu hv (by omega) (by omega),
        ← he u v (m+1) (m+1) hu hv (by omega) (by omega)] at b
    have heq : y (n+1) = w u v (m+1) (m+1) := by
      unfold y m
      rw [show n+1+k=n+k+1 by omega]
    have hlo : n ≤ m := Nat.le_add_right _ _
    have ha := pow_le_pow_of_le_one (decay_pos g).le (decay_lt hg).le hlo
    have hb := pow_le_pow_of_le_one (decay_pos g).le (decay_lt hg).le (Nat.le_succ m)
    change decay g ^ (m+1) ≤ decay g ^ m at hb
    rw [Real.dist_eq,heq]
    apply (abs_sub_le (w u v m m) (w u v m (m+1)) (w u v (m+1) (m+1))).trans
    linarith only [a,b,ha,hb]
  obtain ⟨a,ha⟩ := cauchySeq_tendsto_of_complete hc
  refine ⟨a,Metric.tendsto_atTop.mpr ?_⟩
  intro ε hε
  obtain ⟨n,hn⟩ := Metric.tendsto_atTop.mp ha ε hε
  refine ⟨n+k,fun m hm => ?_⟩
  have hb := hn (m-k) (by omega)
  unfold y at hb
  rwa [Nat.sub_add_cancel (by omega : k ≤ m)] at hb

theorem Compare.iterated (h : Compare T w) (he : Exchange w) (ht : T.LightTail L g) (hg : 0 < g)
    (hu : 0 < u) (hv : 0 < v) : ∃ a : ℝ, Iterated w u v a := by
  obtain ⟨a,ha⟩ := h.squares he ht hg hu hv
  have hb : ∀ M : ℕ, ∃ b : ℝ, L + 4*(u+v) + 12 ≤ M →
      Tendsto (w u v M) atTop (𝓝 b) ∧ |b - w u v M M| ≤ 3 * decay g ^ M := by
    intro M
    by_cases hM : L + 4*(u+v) + 12 ≤ M
    · obtain ⟨b,hs⟩ := h.time ht hg hu hv (by omega : L ≤ M) (by omega) (by omega)
      exact ⟨b,fun _ => hs⟩
    exact ⟨0,fun h => (hM h).elim⟩
  choose b hs using hb
  refine ⟨a,b,?_,?_⟩
  · have hh : Tendsto (fun n => b n - w u v n n) atTop (𝓝 0) := by
      rw [tendsto_iff_dist_tendsto_zero]
      apply squeeze_zero' (Eventually.of_forall fun _ => dist_nonneg) _ (decay_limit hg)
      filter_upwards [eventually_ge_atTop (L + 4*(u+v) + 12)] with n hn
      simpa only [Real.dist_eq, sub_zero] using (hs n hn).2
    simpa only [sub_add_cancel,zero_add] using hh.add ha
  filter_upwards [eventually_ge_atTop (L + 4*(u+v) + 12)] with n hn
  exact (hs n hn).1

#print axioms Compare.iterated
end Area
