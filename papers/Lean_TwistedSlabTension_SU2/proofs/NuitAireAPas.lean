import NuitAireA

/-! The two projected Wilson steps. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 800000
set_option maxRecDepth 4096

variable {N M t : ℕ}

def wall : Fin 3 → Fin 3 → Bool := fun i j => flux false i.succ j.succ
def twist : Fin 3 → Bool := ![true, false, false]
def T : Slice N M → Slice N M := torsion negOne twist

def arc (a : Short N) (u : ℕ) (X : Slice N M) :=
  line (fun i => X (point a i, 0)) u

def pole (a : Short N) (X : Slice N M) := half (arc a M X)

instance layout_ne [NeZero N] [NeZero M] (i : Fin 3) : NeZero (layout N M i) := by
  fin_cases i <;> dsimp [layout] <;> infer_instance

variable [NeZero N] [NeZero M]

def μ (N M : ℕ) [NeZero N] [NeZero M] : Measure (Slice N M) :=
  Measure.pi fun _ => haarP S.El

def ν (N M : ℕ) [NeZero N] [NeZero M] : Measure (Up N M) :=
  Measure.pi fun _ => haarP S.El

instance μ_prob : IsProbabilityMeasure (μ N M) := by unfold μ; infer_instance
instance ν_prob : IsProbabilityMeasure (ν N M) := by unfold ν; infer_instance

def step (β : ℝ) (X : Slice N M) (H : Up N M) (Y : Slice N M) :=
  pas (wt β) negOne wall X H Y

def p (β s : ℝ) (X : Slice N M) (H : Up N M) (Y : Slice N M) :=
  (step β X H Y + s * step β X H (T Y)) / 2

abbrev Pair (N M t : ℕ) := (Fin t → Slice N M) × (Fin t → Up N M)

def vol (N M t : ℕ) [NeZero N] [NeZero M] : Measure (Pair N M t) :=
  (Measure.pi (fun _ : Fin t => μ N M)).prod (Measure.pi (fun _ : Fin t => ν N M))

instance vol_prob : IsProbabilityMeasure (vol N M t) := by unfold vol; infer_instance

def cycle (β : ℝ) (s : Fin t → ℝ) (b : Pair N M t) :=
  ∏ i : Fin t, p β (s i) (b.1 i) (b.2 i) (b.1 (finRotate t i))

end Area.Wilson
