import NuitGazOrdonne

/-!
The four ordered transports have uniformly controlled gradients.
This yields period defects along any translated axis.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.FrameGrid
set_option maxHeartbeats 600000
variable {M : Type} {v R : Pt} {i j : Dir}

@[simp] lemma go_zero (v : Pt) (i : Dir) : go v i 0 = v := by ext d; simp [go]

lemma go_add (v : Pt) (i : Dir) (m k : ℕ) : go v i (m+k) = go (go v i m) i k := by
  ext d
  by_cases hd : d = i <;> simp [go,hd,add_assoc]

lemma go_up (v : Pt) (i j : Dir) (m : ℕ) : go (up v i) j m = up (go v j m) i := by
  ext d
  simp only [go,up]
  omega

lemma go_comm (v : Pt) (i j : Dir) (m k : ℕ) : go (go v i m) j k = go (go v j k) i m := by
  ext d
  simp only [go]
  omega

lemma go_le (v : Pt) (i : Dir) (m : ℕ) : v ≤ go v i m := fun _ => Nat.le_add_right _ _

def pass (A : Action M) (i : Dir) (v : Pt) : ℕ → M → M
  | 0, x => x
  | m+1, x => A (go v i m) i (pass A i v m x)

def ordered (A : Action M) (x : M) :=
  grow A 3 (grow A 2 (grow A 1 (grow A 0 (fun _ => x))))

@[simp] lemma ordered_zero (A : Action M) (x : M) : ordered A x 0 = x := rfl

variable [PseudoMetricSpace M] {δ C : ℝ} {A : Action M}

lemma Good.weaken {D : ℝ} {f : Pt → M} (h : Good A R i f C) (hcd : C ≤ D) :
    Good A R i f D := fun _ hv => (h _ hv).trans hcd

lemma Smooth.ordered_good {N : ℕ} (h : Smooth A R δ) (hδ : 0 ≤ δ)
    (hr : ∀ i, R i ≤ 2*N) (x : M) (i : Dir) :
    Good A R i (ordered A x) (6*N*δ) := by
  have hh (i : Dir) : (R i : ℝ)*δ ≤ 2*N*δ :=
    mul_le_mul_of_nonneg_right (by exact_mod_cast hr i) hδ
  have hn : 0 ≤ (N:ℝ)*δ := by positivity
  unfold ordered
  fin_cases i
  · apply Good.weaken (((grow_good _ R 0 _).grow_more h (show (0:Dir)<1 by decide) hδ).grow_more h
      (show (0:Dir)<2 by decide) hδ |>.grow_more h (show (0:Dir)<3 by decide) hδ)
    linarith only [hh 1,hh 2,hh 3]
  · apply Good.weaken (((grow_good _ R 1 _).grow_more h (show (1:Dir)<2 by decide) hδ).grow_more h
      (show (1:Dir)<3 by decide) hδ)
    linarith only [hh 2,hh 3,hn]
  · apply Good.weaken ((grow_good _ R 2 _).grow_more h (show (2:Dir)<3 by decide) hδ)
    linarith only [hh 3,hn]
  · apply Good.weaken (grow_good _ R 3 _)
    positivity

lemma Smooth.pass_iso (h : Smooth A R δ) (i : Dir) (v : Pt) (m : ℕ) (x y : M) :
    dist (pass A i v m x) (pass A i v m y) = dist x y := by
  induction m with
  | zero => rfl
  | succ m ih => rw [pass,pass,h.iso,ih]

lemma Good.pass_err {f : Pt → M} (h : Good A R i f C) (ha : Smooth A R δ)
    (m : ℕ) (hv : go v i m ≤ R) : dist (pass A i v m (f v)) (f (go v i m)) ≤ m*C := by
  induction m with
  | zero => simp [pass]
  | succ m ih =>
    rw [go_add] at hv
    have hm := ih ((up_le _ _).trans hv)
    rw [pass,go_add]
    refine (dist_triangle _ (A (go v i m) i (f (go v i m))) _).trans ?_
    rw [ha.iso,Nat.cast_succ,add_mul,one_mul]
    exact add_le_add hm (h _ hv)

def Periodic (A : Action M) (i : Dir) (N : ℕ) :=
  ∀ v j, A (go v i N) j = A v j

omit [PseudoMetricSpace M] in
lemma Periodic.pass_eq {N : ℕ} (h : Periodic A i N) (v : Pt) (j : Dir) (m : ℕ) (x : M) :
    pass A j (go v i N) m x = pass A j v m x := by
  induction m with
  | zero => rfl
  | succ m ih => rw [pass,pass,go_comm,h _ _,ih]

#print axioms Smooth.ordered_good
#print axioms Good.pass_err
end Disk.FrameGrid
