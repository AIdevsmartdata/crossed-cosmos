import NuitBandeDecoupe
import NuitBandeInverse

/-!
The endpoint of the final step is the initial section. A reversed
strip at the end of the cycle therefore reads vertices at -i but
temporal links at -(i+1). The case of two adjacent strips is included.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
variable {X U : Type} {r s n : ℕ}

lemma cat_wt (a : X → U → X → ℝ) (r s : ℕ) :
    cat (wt a : Read X U r) (wt a : Read X U s) = wt a := by
  funext x u
  unfold cat wt
  conv_rhs => rw [Fin.prod_univ_add]
  rfl

private def cycleX (z : Fin (n+1) → X × U) : Fin (n+1+1) → X :=
  Fin.snoc (fun i => (z i).1) (z 0).1

private lemma cycleX_succ (z : Fin (n+1) → X × U) (t : Fin (n+1)) :
    cycleX z t.succ = (z (finRotate (n+1) t)).1 := by
  refine Fin.lastCases ?_ (fun i => ?_) t
  · rw [finRotate_last,Fin.succ_last]
    exact Fin.snoc_last _ _
  · rw [finRotate_apply,Fin.coeSucc_eq_succ,← Fin.castSucc_succ]
    exact Fin.snoc_castSucc _ _ _

lemma close_wt (a : X → U → X → ℝ) (z : Fin (n+1) → X × U) :
    close (wt a) z = ring a z := by
  unfold ring close wt
  refine Finset.prod_congr rfl fun t _ => ?_
  change a (cycleX z t.castSucc) (z t).2 (cycleX z t.succ) = _
  rw [cycleX_succ]
  unfold cycleX
  rw [Fin.snoc_castSucc]

private lemma seal_front {w : ℕ} (h : w < n+1) (z : Fin (n+1) → X × U) (F : Read X U w) :
    F (fun i => cycleX z ⟨i.val,by omega⟩) (fun i => (z ⟨i.val,by omega⟩).2) =
      front h F z := by
  unfold front
  congr 1
  funext i
  let t : Fin (n+1) := ⟨i.val,by omega⟩
  change cycleX z t.castSucc = (z t).1
  unfold cycleX
  rw [Fin.snoc_castSucc]

private lemma neg_idx (i j : Fin (n+1)) (h : j.val + i.val = n+1) : j = -i := by
  apply Fin.ext
  change j.val = (n+1 - i.val) % (n+1)
  rw [show n+1-i.val = j.val by omega, Nat.mod_eq_of_lt j.isLt]

private lemma end_idx (z : Fin (n+1) → X × U) (i : Fin (n+1)) (j : Fin (n+1+1))
    (h : j.val + i.val = n+1) : cycleX z j = (z (-i)).1 := by
  by_cases hi : i.val = 0
  · rw [show j = Fin.last _ by ext; simp; omega,
      show i = 0 from Fin.ext hi, neg_zero]
    exact Fin.snoc_last _ _
  · let k : Fin (n+1) := ⟨j.val, by omega⟩
    rw [show j = k.castSucc by rfl, ← neg_idx i k h]
    exact Fin.snoc_castSucc _ _ _

private lemma seal_rear [Inv U] {w : ℕ} (h : w < n+1)
    (z : Fin (n+1) → X × U) (F : Read X U w)
    (p : Fin (w+1) → Fin (n+1+1)) (q : Fin w → Fin (n+1))
    (hp : ∀ i : Fin (w+1), (p i.rev).val + i.val = n+1)
    (hq : ∀ i : Fin w, (q i.rev).val + (i.val+1) = n+1) :
    back F (fun i => cycleX z (p i)) (fun i => (z (q i)).2) = rear h F z := by
  unfold back rear
  congr 1
  · funext i
    exact end_idx z _ _ (hp i)
  · funext i
    dsimp only
    rw [neg_idx ⟨i.val+1,by omega⟩ (q i.rev) (hq i)]

private lemma cat_prod (F G : Read X U r) (H J : Read X U s) :
    cat (F*G) (H*J) = cat F H * cat G J := by
  funext x u
  simp only [cat,Pi.mul_apply]
  ring

private lemma back_prod [Inv U] (F G : Read X U r) :
    back (F*G) = back F * back G := rfl

private lemma cat_left (F G : Read X U r) (H : Read X U s) :
    cat (F*G) H = cat F H * cat G 1 := by
  simpa only [mul_one] using cat_prod F G H 1

private lemma cat_right (F : Read X U r) (H J : Read X U s) :
    cat F (H*J) = cat F H * cat 1 J := by
  simpa only [mul_one] using cat_prod F 1 H J

private lemma close_mul (F G : Read X U (n+1)) (z : Fin (n+1) → X × U) :
    close (F*G) z = close F z * close G z := rfl

lemma close_one (a : X → U → X → ℝ) (n r : ℕ) (F : Read X U (n+1))
    (z : Fin (n+1+(r+1)) → X × U) :
    close (n := n+1+r)
      (cat (r := n+1) (s := r+1) ((wt a : Read X U (n+1)) * F) (wt a : Read X U (r+1))) z =
      ring a z * front (by omega) F z := by
  rw [cat_left,cat_wt,close_mul,close_wt]
  congr 1
  simp only [close,cat,Pi.one_apply,mul_one]
  exact seal_front (n := n+1+r) (by omega) z F

variable [Inv U] {a : X → U → X → ℝ}

lemma close_zero (ha : ∀ x u y, a x u y = a y u⁻¹ x) (n : ℕ) (F : Read X U (n+1))
    (z : Fin (n+1+(n+1)) → X × U) :
    close (n := n+1+n)
      (cat (r := n+1) (s := n+1) ((wt a : Read X U (n+1)) * F)
        (back ((wt a : Read X U (n+1)) * F))) z =
      ring a z * (front (by omega) F z * rear (by omega) F z) := by
  rw [back_prod,wt_back ha,cat_prod,cat_wt,close_mul,close_wt]
  congr 1
  apply congrArg₂ (· * ·)
  · exact seal_front (n := n+1+n) (by omega) z F
  · exact seal_rear (n := n+1+n) (by omega) z F (fun i => ⟨n+1+i.val,by omega⟩) (fun i => ⟨n+1+i.val,by omega⟩)
      (by intro i; simp only [Fin.val_rev]; omega) (by intro i; simp only [Fin.val_rev]; omega)

lemma close_two (ha : ∀ x u y, a x u y = a y u⁻¹ x) (n r : ℕ) (F : Read X U (n+1))
    (z : Fin (n+1+(r+1+(n+1))) → X × U) :
    close (n := n+1+(r+1+n))
      (cat (r := n+1) (s := r+1+(n+1)) ((wt a : Read X U (n+1)) * F)
        (cat (wt a : Read X U (r+1))
        (back ((wt a : Read X U (n+1)) * F)))) z =
      ring a z * (front (by omega) F z * rear (by omega) F z) := by
  rw [back_prod,wt_back ha,cat_right,cat_prod,cat_wt,cat_wt,close_mul,close_wt]
  congr 1
  simp only [close,cat,Pi.one_apply,one_mul]
  apply congrArg₂ (· * ·)
  · exact seal_front (n := n+1+(r+1+n)) (by omega) z F
  · exact seal_rear (n := n+1+(r+1+n)) (by omega) z F (fun i => ⟨n+1+(r+1+i.val),by omega⟩)
      (fun i => ⟨n+1+(r+1+i.val),by omega⟩)
      (by intro i; simp only [Fin.val_rev]; omega) (by intro i; simp only [Fin.val_rev]; omega)

#print axioms close_one
#print axioms close_zero
#print axioms close_two
end Tension.Strip.Path
