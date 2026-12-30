import Contrats
import Sectors

/-! Composition on a single tail of the history. -/
set_option autoImplicit false
noncomputable section

namespace TwistedSlab
open MeasureTheory Filter
open scoped Topology

def rate (B : ℝ) := (1/2:ℝ) * Real.exp (-46 * B)

lemma rate_pos (B : ℝ) : 0 < rate B := by unfold rate; positivity

lemma cost_rate (B : ℝ) : price B * rate B ^ 81 ≤ (1/2:ℝ) := by
  unfold rate price
  rw [mul_pow, mul_left_comm, ← Real.exp_nat_mul, ← Real.exp_add]
  norm_num
  rw [show (3726:ℝ) * B + -(81 * (46 * B)) = 0 by ring, Real.exp_zero]
  norm_num

lemma least_stop (ρ : ℝ) (hp : 0 < ρ) :
    ∃ d : ℕ, IsLeast {n : ℕ | Tension.Stop ρ n} d := by
  classical
  have hex : ∃ n, Tension.Stop ρ n := by
    obtain ⟨j,hj⟩ := exists_pow_lt_of_lt_one (show 0 < ρ/4 by positivity)
      (show (1/2:ℝ) < 1 by norm_num)
    have hl : j ≤ 3 * 3^j := by
      clear hj
      induction j with
      | zero => norm_num
      | succ j ih =>
        have hv : 0 < (3:ℕ)^j := by positivity
        rw [pow_succ]; omega
    exact ⟨_, j, rfl, (pow_le_pow_of_le_one (by norm_num : (0:ℝ) ≤ 1/2)
      (by norm_num) hl).trans hj.le⟩
  exact ⟨Nat.find hex,Nat.find_spec hex,fun _ hm => Nat.find_min' hex hm⟩

def factor (H : ℝ) := (2 : ℝ)^81 * Real.exp ((81:ℝ) * (3*H + 6))

lemma square {S : Tension.Sectors} {N : ℕ} (hN : 1 ≤ N) (H q : ℝ)
    (hq : q ≤ (1/16:ℝ) / factor H) :
    factor H * (q * S.Z N N ^ 81) ≤ 1/16 * S.Z N N ^ 81 := by
  rw [← mul_assoc, mul_comm (factor H)]
  have hp : 0 < factor H := by unfold factor; positivity
  have hz : 0 ≤ S.Z N N :=
    (add_pos (S.even.Y_pos hN hN) (S.odd.Y_pos hN hN)).le
  exact mul_le_mul_of_nonneg_right ((le_div_iff₀ hp).mp hq) (pow_nonneg hz _)

lemma uniform {S : Tension.Sectors} {N d : ℕ} {ρ : ℝ} (hn : 1 ≤ N) (hd : 0 < d)
    (hp : 0 < ρ) (hr : Tension.Result S N d ρ) :
    ∃ σ, HasTension S σ ∧ ρ / (2 * (d:ℝ)^2) ≤ (N:ℝ)^2 * σ ∧
       ∀ M, 9*N ≤ M →
         EvenGap S M (Real.log 2 / (3*(N:ℝ))) ∧
         FullGap S M (min (Real.log 2/3) (ρ/(2*(d:ℝ)^2)) / (N:ℝ)) ∧
         ρ * (M:ℝ) / (2 * (d:ℝ)^2 * (N:ℝ)^2) ≤ S.gap M := by
  obtain ⟨he,ho,σ,ht,hs⟩ := hr
  have hn' : 0 < (N:ℝ) := by exact_mod_cast hn
  have hd' : 0 < (d:ℝ) := by exact_mod_cast hd
  refine ⟨σ,ht,?_,?_⟩
  · rw [mul_comm ((N:ℝ)^2) σ, ← div_le_iff₀ (by positivity : 0 < (N:ℝ)^2)]
    rw [div_div]
    exact hs
  intro M hm
  have hm' : (N:ℝ) ≤ (M:ℝ) := by exact_mod_cast (show N ≤ M by omega)
  have e : EvenGap S M (Real.log 2 / (3*(N:ℝ))) := by
    intro i
    rw [← neg_div]
    exact he M i hm
  refine ⟨e, ⟨?_,?_⟩, ho M hm⟩
  · intro i
    apply (e i).trans
    apply Real.exp_le_exp.mpr
    apply neg_le_neg
    rw [← div_div (Real.log 2) 3 (N:ℝ)]
    exact div_le_div_of_nonneg_right (min_le_left _ _) hn'.le
  · apply le_trans _ (ho M hm)
    apply le_trans (div_le_div_of_nonneg_right (min_le_right _ _) hn'.le)
    field_simp
    exact hm'

theorem slab_of_contracts (transport : Tension.PropositionTwo)
    {a : Family} (A : ContractA a) (Bdisk : ContractB a)
    (C : ContractC a) (D : ContractD a) : SlabTension := by
  obtain ⟨H,hH,hC⟩ := C
  have hf : 0 < factor H := by unfold factor; positivity
  obtain ⟨ε,hε,hB⟩ := Bdisk ((1/16:ℝ) / factor H) (by positivity)
  apply eventually_atTop.1
  filter_upwards [eventually_ge_atTop (0:ℝ), A ε hε, hB, hC, D] with B hB0 gas disk hist cuts
  obtain ⟨r,ha,hb,hb4,hj,href,hβ,hseed⟩ := hist
  have hp := rate_pos B
  obtain ⟨d,hleast⟩ := least_stop _ hp
  have hstop : Tension.Stop (rate B) d := hleast.1
  have hd : 0 < d := by
    obtain ⟨j,heq,-⟩ := hstop
    rw [heq]
    positivity
  have ALL (i : ℕ) : ∃ S, WilsonTraces (r.N (i+r.J₀)) (r.β (i+r.J₀)) S ∧
        Tension.Result S (r.N (i+r.J₀)) d (rate B) := by
    let j := i + r.J₀
    have hj0 : r.J₀ ≤ j := Nat.le_add_left _ _
    have hn : 1 ≤ r.N j := Nat.mul_pos hb (hj j).1
    obtain ⟨f,cap,hf⟩ := disk r ha j hj0 (gas r ha j hj0)
    obtain ⟨S,hS,bands,he⟩ := cuts r ha j hj0 f cap
    obtain ⟨h1,h2,h3⟩ := hseed j hj0 S hS
    refine ⟨S,hS,transport S (r.N j) 81 d (price B) H (rate B) bands ?_ hstop⟩
    refine ⟨hn,dvd_mul_of_dvd_left hb4 _,by decide,?_,hH,h1,h2,h3,?_,hp,cost_rate B⟩
    · exact Real.one_le_exp (by positivity)
    · rw [he]
      exact square (S := S) hn H _ hf.2
  choose S hs hresult using ALL
  have hen (i : ℕ) : 1 ≤ r.N (i+r.J₀) := Nat.mul_pos hb (hj _).1
  choose σ hσ hl hm using fun i => uniform (hen i) hd hp (hresult i)
  let c := min (Real.log 2/3) (rate B/(2*(d:ℝ)^2))
  have hc : 0 < c := lt_min (div_pos (Real.log_pos (by norm_num)) (by norm_num)) (by positivity)
  have ht := tendsto_add_atTop_nat r.J₀
  refine ⟨d,hleast,r.b,fun i => r.D (i+r.J₀),fun i => r.β (i+r.J₀),hb,hb4,
    fun i => hj _,href.comp ht,hβ.comp ht,0,c,S,σ,hc,?_⟩
  intro i
  exact ⟨hs i, hσ i, (min_le_right _ _).trans (hl i), fun _ => hl i,
    fun M hM => ⟨(hm i M hM).1,(hm i M hM).2.1,fun _ => (hm i M hM).2.2⟩⟩

end TwistedSlab
