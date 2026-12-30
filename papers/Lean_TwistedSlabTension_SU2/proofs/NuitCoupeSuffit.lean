import NuitCoupeRangs

/-!
Run the spectral proof directly at index j. The cutoff used for the disk
estimate affects the constants, never the indexing of the Wilson family.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open Filter
open scoped Topology
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

def AllSeeds (a : Family) : Prop :=
  ∀ᶠ B : ℝ in atTop, ∀ r, a B r → ∀ j S,
    WilsonTraces (r.N j) (r.β j) S → ∃ H, Seed S (r.N j) H

def Refined (r : Run) : Prop :=
  1 ≤ r.b ∧ 4 ∣ r.b ∧ (∀ j, 1 ≤ r.D j ∧ 0 < r.β j) ∧
  Tendsto r.D atTop atTop ∧
  Tendsto (fun j => r.β j / Real.log (r.D j : ℝ)) atTop (𝓝 (11 / (3*Real.pi^2)))

def AllRanks (a : Family) : Prop :=
  ∀ᶠ B : ℝ in atTop, ∃ d : ℕ, IsLeast {n : ℕ | Tension.Stop (rate B) n} d ∧
    ∃ r, a B r ∧ Refined r ∧ ∃ c : ℝ, 0 < c ∧ ∀ j, Covered r B d j c

theorem all_ranks_of_contracts (transport : Tension.PropositionTwo) {a : Family}
    (A : ContractA a) (Bdisk : ContractB a) (C : ContractC a) (D : ContractD a)
    (center : CenterAll) (seeds : AllSeeds a) : AllRanks a := by
  obtain ⟨H,hH,hC⟩ := C
  have hf : 0 < factor H := by unfold factor; positivity
  obtain ⟨ε,hε,hB⟩ := Bdisk ((1/16:ℝ) / factor H) (by positivity)
  filter_upwards [eventually_ge_atTop (0:ℝ), A ε hε, hB, hC, D, seeds] with B hB0 gas disk hist cuts early
  obtain ⟨r,ha,hb,hb4,hj,href,hβ,hseed⟩ := hist
  have hp := rate_pos B
  obtain ⟨d,hleast⟩ := least_stop _ hp
  have hstop : Tension.Stop (rate B) d := hleast.1
  have hd : 0 < d := by
    obtain ⟨j,heq,-⟩ := hstop
    rw [heq]
    positivity
  have ALL (j : ℕ) (hj0 : r.J₀ ≤ j) :
      ∃ S, WilsonTraces (r.N j) (r.β j) S ∧ Tension.Result S (r.N j) d (rate B) := by
    have hn : 1 ≤ r.N j := Nat.mul_pos hb (hj j).1
    obtain ⟨f,cap,hf⟩ := disk r ha j hj0 (gas r ha j hj0)
    obtain ⟨S,hS,bands,he⟩ := cuts r ha j hj0 f cap
    obtain ⟨h1,h2,h3⟩ := hseed j hj0 S hS
    refine ⟨S,hS,transport S (r.N j) 81 d (price B) H (rate B) bands ?_ hstop⟩
    refine ⟨hn,dvd_mul_of_dvd_left hb4 _,by decide,?_,hH,h1,h2,h3,?_,hp,cost_rate B⟩
    · exact Real.one_le_exp (by positivity)
    · rw [he]
      exact square (S := S) hn H _ hf.2
  have hen (j : ℕ) : 1 ≤ r.N j := Nat.mul_pos hb (hj j).1
  let c := min (Real.log 2/3) (rate B/(2*(d:ℝ)^2))
  have hc : 0 < c := lt_min (div_pos (Real.log_pos (by norm_num)) (by norm_num)) (by positivity)
  refine ⟨d,hleast,r,ha,⟨hb,hb4,hj,href,hβ⟩,?_⟩
  apply finite_cover (cover_prefix center (fun j => ⟨hen j,(hj j).2⟩) (early r ha)) hc
  intro j hj0
  obtain ⟨S,hs,hr⟩ := ALL j hj0
  obtain ⟨σ,hσ,hl,hm⟩ := uniform (hen j) hd hp hr
  exact ⟨S,σ,hs,hσ,(min_le_right _ _).trans hl,fun _ => hl,
    fun M hM => ⟨(hm M hM).1,(hm M hM).2.1,fun _ => (hm M hM).2.2⟩⟩

#print axioms all_ranks_of_contracts
end TwistedSlab
