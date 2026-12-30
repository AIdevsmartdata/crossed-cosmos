import NuitDisqueReflexion

/-! Half-board events and their exact behaviour under doubling. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open MeasureTheory Disk.Chess
set_option maxHeartbeats 900000
variable {X α : Type*} [Fintype α] {edge : α → α → Bool}

def event (r : Mirror edge) (A : α → Set X) (S : Pattern α) (b : Bool) : Set X :=
  {u | ∀ c, r.half c = b → S c = true → u ∈ A c}

def test (r : Mirror edge) (A : α → Set X) (S : Pattern α) (b : Bool) (x : X) : ℂ :=
  (event r A S b).indicator (fun _ => 1) x

lemma measurable_event [MeasurableSpace X] (r : Mirror edge) {A : α → Set X}
    (h : ∀ c, MeasurableSet (A c)) (S : Pattern α) (b : Bool) :
    MeasurableSet (event r A S b) := by
  simp only [event,Set.setOf_forall]
  exact MeasurableSet.iInter fun c =>
    MeasurableSet.iInter fun _ => MeasurableSet.iInter fun _ => h c

lemma marked_meas [MeasurableSpace X] {A : α → Set X}
    (h : ∀ c, MeasurableSet (A c)) (S : Pattern α) : MeasurableSet (marked A S) := by
  simp only [marked,Set.setOf_forall]
  exact MeasurableSet.iInter fun c => MeasurableSet.iInter fun _ => h c

omit [Fintype α] in
lemma change_test (r : Mirror edge) (A : α → Set X) (S : Pattern α) (b : Bool) (x y : X)
    (h : ∀ c, r.half c = b → (x ∈ A c ↔ y ∈ A c)) :
    test r A S b x = test r A S b y := by
  have he : x ∈ event r A S b ↔ y ∈ event r A S b :=
    ⟨fun hx c hc hs => (h c hc).mp (hx c hc hs),
      fun hy c hc hs => (h c hc).mpr (hy c hc hs)⟩
  by_cases hx : x ∈ event r A S b
  · simp [test,hx,he.mp hx]
  · simp [test,hx,mt he.mpr hx]

omit [Fintype α] in
lemma copy_same (r : Mirror edge) (A : α → Set X) (S : Pattern α) (b : Bool) :
    test r A (r.double S b) b = test r A S b := by
  have he : event r A (r.double S b) b = event r A S b := by
    ext x
    simp only [event,Set.mem_setOf,Mirror.double]
    exact ⟨fun h c hc => by simpa only [hc,if_true] using h c hc,
      fun h c hc => by simpa only [hc,if_true] using h c hc⟩
  funext x
  rw [test,test,he]

omit [Fintype α] in
lemma copy_other (r : Mirror edge) (A : α → Set X) (S : Pattern α) (b : Bool)
    (ρ : X → X) (hρ : ∀ c x, ρ x ∈ A c ↔ x ∈ A (r.swap c)) :
    test r A (r.double S b) (!b) = test r A S b ∘ ρ := by
  funext x
  have opp (c) : r.half (r.swap c) = !r.half c := by
    have := r.opposite c
    cases h : r.half c <;> cases k : r.half (r.swap c) <;> simp_all
  have he : x ∈ event r A (r.double S b) (!b) ↔ ρ x ∈ event r A S b := by
    constructor
    · intro h c hc hs
      refine (hρ c x).mpr (h (r.swap c) (by rw [opp,hc]) ?_)
      rw [Mirror.double,opp,hc,if_neg (by cases b <;> decide),r.invol,hs]
    · intro h c hc hs
      have hh := h (r.swap c) (by rw [opp,hc,Bool.not_not])
      rw [hρ,r.invol] at hh
      refine hh ?_
      simpa [Mirror.double,hc] using hs
  by_cases hx : x ∈ event r A (r.double S b) (!b)
  · simp [test,hx,he.mp hx]
  · simp [test,hx,mt he.mpr hx]

omit [Fintype α] in
lemma test_product (r : Mirror edge) (A : α → Set X) (S : Pattern α) (x : X) :
    ∏ b : Bool, test r A S b x = (marked A S).indicator (fun _ => (1:ℂ)) x := by
  have he : x ∈ marked A S ↔ x ∈ event r A S true ∧ x ∈ event r A S false := by
    refine ⟨fun h => ⟨fun c _ => h c,fun c _ => h c⟩,fun h c => ?_⟩
    cases hc : r.half c
    · exact h.2 c hc
    · exact h.1 c hc
  by_cases hh : x ∈ event r A S true <;> by_cases ht : x ∈ event r A S false <;>
    simp [test,Set.indicator,he,hh,ht]

#print axioms copy_other
#print axioms test_product
end Disk.Engine.Planes
