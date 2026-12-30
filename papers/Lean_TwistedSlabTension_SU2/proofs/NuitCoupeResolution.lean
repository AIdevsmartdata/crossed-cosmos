import NuitCoupeIntervalles
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}

open scoped Topology
open Filter

variable {N K F η ρ x : ℝ} {T : Stage}

structure Resolution (n : ℕ) (u : ℝ) (K F η : ℝ) (m : ℕ) : Prop where
  range : 100000*(m+6) < n
  core : 10^12*(n:ℝ)^2 * u ≤ 1
  small : 126000009*u ≤ η/(8*(n:ℝ)^2)
  quad : 16*K^2 ≤ η*(n:ℝ)^2
  step : 16*F ≤ n*η
  room : 2*m*F ≤ n*η

def epsilon (η : ℝ) := min (1/10^12) (η/(8*126000009))

lemma epsilon_pos (hη : 0 < η) : 0 < epsilon η := by unfold epsilon; positivity

lemma resolve (T : Stage) (_hK : 1 ≤ K) (hF : 1 ≤ F) (hη : 0 < η) (hρ : 0 < ρ)
    (N : ℝ) :
    ∀ᶠ x : ℝ in atTop, ∀ (n : ℕ) (u : ℝ), 0 < n → 100*(Real.log x)^2 ≤ (n:ℝ) →
      (n:ℝ)^2 * u ≤ epsilon η → N ≤ (n:ℝ) ∧ (length T x:ℝ) ≤ ρ*n ∧
        Resolution n u K F η (length T x) := by
  have hf : 0 < F := zero_lt_one.trans_le hF
  let a := min ρ (min (1/100000) (η/(2*F)))
  have ha : 0 < a := by unfold a; positivity
  filter_upwards [scale_range T (max N (max (16*F/η) (16*K^2/η))) ha] with x hx
  intro n u hn hn' hu
  have hn0 : (0:ℝ) < n := by exact_mod_cast hn
  obtain ⟨hl,hh⟩ := hx n hn'
  rw [max_le_iff,max_le_iff] at hl
  have hs : (length T x:ℝ)+6 < (1/100000)*n :=
    hh.trans_le (mul_le_mul_of_nonneg_right ((min_le_right _ _).trans (min_le_left _ _)) hn0.le)
  have he : (length T x:ℝ) ≤ a*n := by linarith only [hh]
  refine ⟨hl.1,he.trans (mul_le_mul_of_nonneg_right (min_le_left _ _) hn0.le),
    ?_,?_,?_,?_,?_,?_⟩
  · have hh' : 100000*((length T x:ℝ)+6) < (n:ℝ) := by linarith only [hs]
    exact_mod_cast hh'
  · have hh' := hu.trans (min_le_left _ _)
    linarith only [hh']
  · apply (le_div_iff₀ (by positivity)).mpr
    have hh' := hu.trans (min_le_right _ _)
    linarith only [hh']
  · have hn1 : 1 ≤ (n:ℝ) := by exact_mod_cast hn
    rw [mul_comm η]
    apply (div_le_iff₀ hη).mp
    exact hl.2.2.trans (by nlinarith only [hn1])
  · exact (div_le_iff₀ hη).mp hl.2.1
  · have hi : (length T x:ℝ) ≤ (η/(2*F))*n :=
      he.trans (mul_le_mul_of_nonneg_right ((min_le_right _ _).trans (min_le_right _ _)) hn0.le)
    rw [div_mul_eq_mul_div] at hi
    linarith only [(le_div_iff₀ (by positivity)).mp hi]
end Disk.Cut
