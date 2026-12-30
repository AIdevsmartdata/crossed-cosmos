import NuitBandeBrut
import NuitBandeDecoupe
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
set_option maxHeartbeats 850000
set_option maxRecDepth 3000
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U] {n l : ℕ}

def atEnds (F : Read X U (n+1)) (x y : X) (p : Raw X U n) :=
  F (ends x y p.1) p.2

omit [MeasurableSpace X] in
lemma ends_cast (x y : X) (z : Fin n → X) (i : Fin (n+1)) :
    ends x y z i.castSucc = (Fin.cons x z : Fin (n+1) → X) i := by
  refine Fin.cases ?_ (fun j => ?_) i <;> simp [ends,Fin.castSucc_succ]

omit [MeasurableSpace X] in
lemma ends_last (x y : X) (z : Fin n → X) :
    ends x y z (Fin.last (n+1)) = y := by
  simp [ends,← Fin.succ_last]

omit [MeasurableSpace X] [MeasurableSpace U] in
lemma both_eval (F : Read X U (n+1)) (G : Read X U (l+1)) (x y : X)
    (p : Raw X U n) (q : Raw X U l) :
    close (cat (r := n+1) (s := l+1) F G) (both ((x,y),p,q)) =
      atEnds F x y p * atEnds G y x q := by
  let a := first (x,p)
  let b := first (y,q)
  let z := Fin.append a b
  have hz : (z 0).1 = x := by
    change (Fin.append a b (Fin.castAdd (l+1) 0)).1 = x
    rw [Fin.append_left]
    simp [a,first]
  let Xs : Fin (n+1+(l+1)+1) → X := Fin.snoc (fun i => (z i).1) (z 0).1
  unfold close cat atEnds
  refine congrArg₂ (· * ·) (congrArg₂ F ?_ ?_) (congrArg₂ G ?_ ?_)
  · funext i
    refine Fin.lastCases ?_ (fun j => ?_) i
    · change Xs (Fin.natAdd (n+1) (0 : Fin (l+1))).castSucc = _
      rw [ends_last]
      dsimp only [Xs]
      rw [Fin.snoc_castSucc]
      dsimp only [z]
      rw [Fin.append_right]
      simp [b,first]
    · change Xs (j.castAdd (l+1)).castSucc = _
      dsimp only [Xs]
      rw [Fin.snoc_castSucc,ends_cast]
      exact congrArg Prod.fst (Fin.append_left a b j)
  · funext j
    exact congrArg Prod.snd (Fin.append_left a b j)
  · funext i
    refine Fin.lastCases ?_ (fun j => ?_) i
    · change Xs (Fin.last (n+1+(l+1))) = _
      dsimp only [Xs]
      rw [Fin.snoc_last,ends_last,hz]
    · change Xs (Fin.natAdd (n+1) j).castSucc = _
      dsimp only [Xs]
      rw [Fin.snoc_castSucc,ends_cast]
      exact congrArg Prod.fst (Fin.append_right a b j)
  · funext j
    exact congrArg Prod.snd (Fin.append_right a b j)

omit [MeasurableSpace X] [MeasurableSpace U] in
lemma inside_eval (F : Read X U (n+1)) (G : Read X U (l+1)) (x y t : X)
    (p : Raw X U n) (q : Raw X U l) :
    atEnds (n := n+1+l) (cat (r := n+1) (s := l+1) F G) x y (inside (t,p,q)) =
      atEnds F x t p * atEnds G t y q := by
  let a : Fin (n+1) → X := Fin.snoc p.1 t
  let z := Fin.append a q.1
  unfold atEnds cat
  refine congrArg₂ (· * ·) (congrArg₂ F ?_ ?_) (congrArg₂ G ?_ ?_)
  · funext i
    refine Fin.cases ?_ (fun j => ?_) i
    · simp [ends]
    · change ends x y z (j.castAdd l).castSucc.succ = ends x t p.1 j.succ
      simp only [ends,Fin.cons_succ,Fin.snoc_castSucc]
      exact Fin.append_left a q.1 j
  · funext j
    exact Fin.append_left p.2 q.2 j
  · funext i
    refine Fin.lastCases ?_ (fun j => ?_) i
    · change ends x y z (Fin.last (n+1+l+1)) = _
      rw [ends_last, ends_last]
    · change ends x y z (Fin.natAdd (n+1) j).castSucc = _
      rw [ends_cast, ends_cast]
      refine Fin.cases ?_ (fun k => ?_) j
      · change (Fin.cons x z : Fin (n+1+l+1) → X) ((Fin.last n).castAdd l).succ = _
        rw [Fin.cons_succ,Fin.cons_zero]
        exact (Fin.append_left a q.1 _).trans (Fin.snoc_last _ _)
      · change (Fin.cons x z : Fin (n+1+l+1) → X) (Fin.natAdd (n+1) k).succ = _
        rw [Fin.cons_succ,Fin.cons_succ]
        exact Fin.append_right a q.1 _
  · funext j
    exact Fin.append_right p.2 q.2 j
end Tension.Strip.Path
