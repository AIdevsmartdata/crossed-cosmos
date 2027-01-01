import UB_N_Cuts

/-!
The transform from plaquette twist weights to the labelled sectors of
the original cut. The three incident bits are summed independently.
-/

noncomputable section
namespace Neutral.Walsh

theorem W_injective : Function.Injective W := by
  intro f g h
  funext u
  obtain ⟨e, m⟩ := u
  have hp := congrFun h (m, false)
  have hm := congrFun h (m, true)
  simp [W, sgn] at hp hm
  cases e <;> linarith only [hp, hm]

theorem sectors_injective : Function.Injective sectors := by
  intro f g h
  have h₁ (i y z : K) :
      W (fun j => W (f i j) z) y = W (fun j => W (g i j) z) y := by
    have H : (fun u => W (fun j => W (f u j) z) y) =
        (fun u => W (fun j => W (g u j) z) y) :=
      W_injective (funext fun x => congrFun (congrFun (congrFun h x) y) z)
    exact congrFun H i
  have h₂ (i j z : K) : W (f i j) z = W (g i j) z := by
    have H : (fun v => W (f i v) z) = (fun v => W (g i v) z) :=
      W_injective (funext fun y => h₁ i y z)
    exact congrFun H j
  funext i j
  exact W_injective (funext (h₂ i j))

theorem sectors_prod (f g h : K → ℝ) :
    sectors (fun x y z => f x * g y * h z) = fun x y z => W f x * W g y * W h z := by
  funext x y z
  simp only [sectors, W]
  ring

theorem sectors_sum (d : Table) (x y z : K) :
    sectors d x y z =
      ∑ i : Bool, ∑ j : Bool, ∑ k : Bool,
        d (i,x.1) (j,y.1) (k,z.1) *
          sgn (i && x.2) * sgn (j && y.2) * sgn (k && z.2) := by
  simp only [sectors, W, Fintype.sum_bool, Bool.false_and, Bool.true_and,
    show sgn false = 1 by rfl]
  ring

#print axioms sectors_injective
#print axioms sectors_prod
#print axioms sectors_sum
end Neutral.Walsh
