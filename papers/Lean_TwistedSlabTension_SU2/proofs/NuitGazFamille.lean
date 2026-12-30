import NuitGazContrat
import NuitHistoireChoix

/-!
A concrete family for the slab contracts.  One selected history supplies
every cutoff, the actual period and the observation level. Only the
disk trial is left as a parameter. Its gas error is set by the family.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

open Filter MeasureTheory YM YM.Lattice YM.Wilson YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
set_option maxRecDepth 8192
set_option maxHeartbeats 4800000

abbrev Reading := ∀ H : History G81, GasEngine H.levels H → ℕ → ℕ → Trial

def run81 (read : Reading) (x : ℝ) (b h : ℕ) (H : History G81)
    (E : GasEngine H.levels H) : Run where
  b := b
  D j := (H.S.denominator j).val
  β j := H.β j 0 j / 81
  J₀ := max h ⌈200*x / Real.log 3⌉₊
  trial j := { read H E h j with gasError := maxGas81 E.N h j }

variable {s : Sheet G81} {D : Rolls s}

/-- The data extracted in NuitHistoire.common at a given bar x. -/
def Profile81 (θ : Protection D) (M C : ℝ) (k m : ℕ) (x : ℝ) (b h : ℕ)
    (H : History G81) (E : GasEngine H.levels H) : Prop :=
  4 ∣ b ∧ (m+1) ∣ b ∧ 100*(Real.log x)^2 ≤ (b:ℝ) ∧
    (b:ℝ) ≤ (((m:ℝ)+1)*C)*(Real.log x)^k ∧ NuitHistoire.Window D x b h ∧
    GasWaitResult θ x b (h+1) H ∧ SmallNoise81 x H ∧ WilsonReturn81 E.A E.N M

def family81 (θ : Protection D) (M C : ℝ) (k m : ℕ) (read : Reading) : Family :=
  fun B r => ∃ (b h : ℕ) (H : History G81) (E : GasEngine H.levels H),
    Profile81 θ M C k m (81*B) b h H E ∧ r = run81 read (81*B) b h H E

def HasProfiles81 (θ : Protection D) (M C : ℝ) (k m : ℕ) : Prop :=
  ∀ᶠ x : ℝ in atTop, ∃ (b h : ℕ) (H : History G81) (E : GasEngine H.levels H),
    Profile81 θ M C k m x b h H E

/-- This is the separate even-trace input to C, on every cutoff. -/
def HasSeeds81 (θ : Protection D) (C : ℝ) (k : ℕ) : Prop :=
  ∃ K : ℝ, 0 ≤ K ∧ ∀ᶠ x : ℝ in atTop, ∀ b h : ℕ,
    100*(Real.log x)^2 ≤ (b:ℝ) → (b:ℝ) ≤ C*(Real.log x)^k →
      ∀ H : History G81, GasWaitResult θ x b (h+1) H → ∀ j (S : Tension.Sectors),
        WilsonTraces (b * (H.S.denominator j).val) (H.β j 0 j / 81) S →
          Seed S (b * (H.S.denominator j).val) K

variable {θ : Protection D} {M C : ℝ} {k m : ℕ}

lemma bar81 : Tendsto (fun B : ℝ => 81*B) atTop atTop :=
  tendsto_id.const_mul_atTop (by norm_num)

lemma family81_exists (hist : HasProfiles81 θ M C k m) (read : Reading) :
    ∀ᶠ B : ℝ in atTop, ∃ r, family81 θ M C k m read B r := by
  filter_upwards [bar81.eventually hist] with B hB
  obtain ⟨b,h,H,E,he⟩ := hB
  exact ⟨_,b,h,H,E,he,rfl⟩

private def limit81 (D : Rolls s) (C : ℝ) (m : ℕ) : ℝ :=
  max (((m:ℝ)+1)*C) (((D.L s.first).val:ℝ)^4)

private lemma limit81_pos (D : Rolls s) (m : ℕ) (hc : 0 < C) :
    0 < limit81 D C m := lt_of_lt_of_le (by positivity) (le_max_left _ _)

lemma profile81_bounds {x : ℝ} {b h : ℕ} {H : History G81} {E : GasEngine H.levels H}
    (hx : 1 ≤ x) (pf : Profile81 θ M C k m x b h H E) :
    (b:ℝ) ≤ limit81 D C m * (Real.log x)^k ∧
      ((b:ℝ)*((D.L s.first).val:ℝ)^h)^4 ≤
        limit81 D C m * x / Real.exp ((Real.log (Real.log x))^2) := by
  obtain ⟨_,_,_,hb,win,_⟩ := pf
  exact ⟨hb.trans (mul_le_mul_of_nonneg_right (le_max_left _ _)
      (pow_nonneg (Real.log_nonneg hx) _)),
    win.ceiling.trans (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right
      (le_max_right _ _) (zero_le_one.trans hx)) (Real.exp_pos _).le)⟩

theorem family81_admission (θ : Protection D) (hM : 0 < M) (hC : 0 < C)
    (k m : ℕ) (read : Reading) : GasAdmission (family81 θ M C k m read) := by
  refine ⟨s,D,θ,limit81 D C m,M,k,limit81_pos D m hC,hM,?_⟩
  filter_upwards [bar81.eventually (eventually_ge_atTop (1:ℝ))] with B hx
  intro r hr
  obtain ⟨b,h,H,E,pf,rfl⟩ := hr
  have bnd := profile81_bounds hx pf
  obtain ⟨_,_,_,_,_,hw,_,wr⟩ := pf
  refine ⟨h,H,E,le_max_left _ _,bnd.1,bnd.2,hw,wr,?_⟩
  intro j _
  simp only [run81, le_refl]

theorem family81_A (θ : Protection D) (hM : 0 < M) (hC : 0 < C)
    (k m : ℕ) (read : Reading) : ContractA (family81 θ M C k m read) :=
  contractA_of_gas (family81_admission θ hM hC k m read)

theorem profile81_positive (θ : Protection D) (hM : 0 < M) (hC : 0 < C)
    (k m : ℕ) : ∀ᶠ B : ℝ in atTop, ∀ (b h : ℕ) (H : History G81)
      (E : GasEngine H.levels H), Profile81 θ M C k m (81*B) b h H E →
        ∀ j : ℕ, h ≤ j → ∀ u v : Om, 0 < gasP81 H j u v := by
  filter_upwards [bar81.eventually (eventually_ge_atTop (1:ℝ)), bar81.eventually
    (postingGasSharp81 s D θ _ M k (limit81_pos D m hC) hM 1 one_pos)] with B hx hg
  intro b h H E pf j hj u v
  have bnd := profile81_bounds hx pf
  obtain ⟨_,_,_,_,_,hw,_,wr⟩ := pf
  have pos := (hg b h bnd.1 bnd.2 H E hw wr j hj u v).1
  rwa [E.history] at pos

theorem family81_C (hist : HasProfiles81 θ M C k m)
    (seed : HasSeeds81 θ (((m:ℝ)+1)*C) k) (read : Reading) :
    ContractC (family81 θ M C k m read) := by
  obtain ⟨K,hK,hs⟩ := seed
  refine ⟨K,hK,?_⟩
  filter_upwards [bar81.eventually hist, bar81.eventually hs,
    bar81.eventually (eventually_gt_atTop (1:ℝ))] with B hb hk hx
  obtain ⟨b,h,H,E,pf⟩ := hb
  have hrun : family81 θ M C k m read B (run81 read (81*B) b h H E) :=
    ⟨b,h,H,E,pf,rfl⟩
  obtain ⟨hd,_,lo,hi,_,hw,_,_⟩ := pf
  have hb1 : 1 ≤ b := by
    have hl := Real.log_pos hx
    have hpos : (0:ℝ) < b := lt_of_lt_of_le (by positivity) lo
    exact_mod_cast hpos
  obtain ⟨size,refineLimit,betaLimit⟩ := NuitHistoire.refinement hw.selected
  exact ⟨_,hrun,hb1,hd,size,refineLimit,betaLimit,fun j _ => hk b h lo hi H hw j⟩

/-- The selected families are inhabited at all large bars. Their A estimate
is unconditional. The spectral seed enters only the final implication for C. -/
theorem gasFamilies81 :
    ∃ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (M C : ℝ) (k : ℕ),
      s.kernel.penalty = 401 ∧ 0 < M ∧ 0 < C ∧ ∀ m : ℕ, ∀ read : Reading,
        (∀ᶠ B : ℝ in atTop, ∃ r, family81 θ M C k m read B r) ∧
        ContractA (family81 θ M C k m read) ∧
        (HasSeeds81 θ (((m:ℝ)+1)*C) k → ContractC (family81 θ M C k m read)) := by
  obtain ⟨s,D,θ,M,C,k,hp,hm,hc,common⟩ := NuitHistoire.common
  exact ⟨s,D,θ,M,C,k,hp,hm,hc,fun m read =>
    ⟨family81_exists (common m) read, family81_A θ hm hc k m read,
      fun seed => family81_C (common m) seed read⟩⟩

#print axioms family81_A
#print axioms family81_C
#print axioms profile81_positive
#check gasFamilies81
#print axioms gasFamilies81
end TwistedSlab
