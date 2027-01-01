import UB_KernelODE
import UB_Trace
import UB_Motion
import UB_Sign

/-!
Glue the analytic inputs of UB_Sign. The target only concerns the
finite-interval integrand. There is no claim here about the gauge
determinant, the infinite integral or a gap.
-/

noncomputable section
open scoped Matrix Interval

namespace OneLoop

def CEntries {m n : ℕ} (U : ℝ → Matrix (Fin m) (Fin n) ℝ) : Prop :=
  ∀ i j, Continuous (fun x => U x i j)

theorem CEntries.const {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ) :
    CEntries (fun _ => M) := fun _ _ => continuous_const

theorem CEntries.mul {m n k : ℕ}
    {U : ℝ → Matrix (Fin m) (Fin n) ℝ}
    {V : ℝ → Matrix (Fin n) (Fin k) ℝ}
    (hu : CEntries U) (hv : CEntries V) :
    CEntries (fun x => U x * V x) := by
  intro i j
  simp only [Matrix.mul_apply]
  exact continuous_finsetSum _ (fun a _ => (hu i a).mul (hv a j))

theorem CEntries.reverse {m n : ℕ}
    {U : ℝ → Matrix (Fin m) (Fin n) ℝ} (hu : CEntries U) (t : ℝ) :
    CEntries (fun x => U (t-x)) :=
  fun i j => (hu i j).comp (continuous_const.sub continuous_id)

theorem CEntries.tr {m : ℕ} {U : ℝ → Sq m} (hu : CEntries U) :
    Continuous (fun t => Matrix.trace (U t)) := by
  simp only [Matrix.trace, Matrix.diag_apply]
  exact continuous_finsetSum _ (fun i _ => hu i i)

theorem CEntries.corr_path {m : ℕ} {U : ℝ → Sq m} (hu : CEntries U) (t : ℝ) :
    Continuous (fun x => corr (U x) (U (t-x))) :=
  ((((CEntries.const (J m)ᵀ).mul hu).mul (CEntries.const (J m))).mul (hu.reverse t)).tr

theorem CEntries.motion_path {m : ℕ} {U : ℝ → Sq m} (hu : CEntries U) (t : ℝ) :
    Continuous (fun x => displacement (U x) (U (t-x))) := by
  unfold displacement
  refine continuous_finsetSum _ (fun i _ => continuous_finsetSum _ (fun j _ => ?_))
  exact (continuous_const.mul (hu i j)).mul (hu.reverse t j i)

theorem heat_cont {m : ℕ} {H : Sq m} (h : NonnegEntries (step H)) :
    CEntries (heat H) := by
  intro i j
  exact continuous_iff_continuousAt.mpr fun t => (HeatODE.left h t i j).continuousAt

theorem segmentData (n : ℕ) (hn : 1 ≤ n) (t : ℝ) (ht : 0 < t) : SideData n t := by
  let m := n - 1
  have h := kernelODE m
  have hd : CEntries (UD m) := heat_cont (step_D_nn m)
  have he : CEntries (UN m) := heat_cont (step_N_nn m)
  have hg : Continuous (gLine n t) :=
    (((he.mul (CEntries.const (P m))).mul (hd.reverse t)).mul (CEntries.const (P m)ᵀ)).tr
  have fd := FluxPath.flow_D m h
  have fe := FluxPath.flow_N m h
  exact ⟨h, loss_nonneg n hn ht.le, hg, hd.corr_path t, he.corr_path t, he.motion_path t,
    FluxPath.total fd ht.le (pos_D m) (hd.corr_path t),
    FluxPath.motion fd ht.le (pos_D m) (hd.corr_path t),
    FluxPath.motion fe ht.le (pos_N m) (he.corr_path t)⟩

theorem positive_integrand : QPositive := sign_of_side_data segmentData

#print axioms positive_integrand

/-! The second derivative of the current uses just the two endpoints.
Both derivatives are taken on the same pair of heat matrices. -/

private def tip {m : ℕ} (i : Fin m) : Sq m :=
  Matrix.diagonal (fun j => if j = i then (1 : ℝ) else 0)

private theorem tip_trace {m : ℕ} (i j : Fin m) (U V : Sq m) :
    Matrix.trace (tip i * U * tip j * V) = U i j * V j i := by
  have h (x : Fin m) : (tip i * U * tip j * V) x x =
      ∑ y, (tip i * U * tip j) x y * V y x := Matrix.mul_apply
  simp only [Matrix.trace, Matrix.diag_apply, h]
  simp only [tip, Matrix.mul_diagonal,
    Matrix.diagonal_mul, mul_ite, ite_mul, mul_one, mul_zero, one_mul, zero_mul]
  simp

def bracketD (m : ℕ) := J m * D m - D m * J m

private theorem bracketD_tips (m : ℕ) :
    bracketD (m+1) = (2 : ℝ) • (tip (Fin.last m) - tip 0) := by
  rw [bracketD, JD, StS, SSt]
  congr 1
  ext i j
  simp only [tip, Matrix.sub_apply, Matrix.diagonal_apply, Fin.ext_iff,
    Fin.val_last, Fin.val_zero]
  split_ifs <;> first | omega | ring

theorem current_acceleration (m : ℕ) (u v : ℝ) :
    Matrix.trace (bracketD (m+1) * UD (m+1) u * bracketD (m+1) * UD (m+1) v) =
      8 * e (m+1+1) 1 u v := by
  have hz : flip (m+1) (Fin.last m) = 0 := by apply Fin.ext; simp [flip_val]
  have he (w : ℝ) : UD (m+1) w 0 0 = UD (m+1) w (Fin.last m) (Fin.last m) := by
    simpa only [hz] using UD_flip w (Fin.last m) (Fin.last m)
  have hf (w : ℝ) : f (m+1+1) w (m+1+1-1) =
      UD (m+1) w (Fin.last m) (Fin.last m) := entry_at _ (Fin.last m) (Fin.last m)
  have hg (w : ℝ) : f (m+1+1) w 1 = UD (m+1) w 0 (Fin.last m) :=
    entry_at _ 0 (Fin.last m)
  rw [bracketD_tips]
  simp only [Matrix.smul_mul, Matrix.mul_smul, Matrix.trace_smul, smul_eq_mul,
    Matrix.sub_mul, Matrix.mul_sub, Matrix.trace_sub, tip_trace, e, hf, hg, he]
  rw [UD_sym _ u (Fin.last m) 0, UD_sym _ v (Fin.last m) 0]
  ring

theorem current_convex (m : ℕ) (t : ℝ) :
    ConvexOn ℝ (Set.Icc 0 t) (cD (m+1+1) t) := by
  let d₁ := FluxPath.pair (UD (m+1)) t (bracketD (m+1)) (J (m+1))
  let d₂ := FluxPath.pair (UD (m+1)) t (bracketD (m+1)) (bracketD (m+1))
  have flow := FluxPath.flow_D (m+1) (kernelODE (m+1))
  have hd (x : ℝ) (hx : x ∈ Set.Icc 0 t) :
      HasDerivAt (cD (m+1+1) t) (d₁ x) x := by
    have h := FluxPath.first flow hx (J (m+1))ᵀ (J (m+1))
    have hcomm : D (m+1) * (J (m+1))ᵀ - (J (m+1))ᵀ * D (m+1) = bracketD (m+1) := by
      rw [J_skew, Matrix.mul_neg, Matrix.neg_mul, bracketD]
      abel
    rw [hcomm] at h
    exact h
  have hd' (x : ℝ) (hx : x ∈ Set.Icc 0 t) : HasDerivAt d₁ (d₂ x) x :=
    FluxPath.second flow hx (bracketD (m+1)) (J (m+1))
  have hp (x : ℝ) (hx : x ∈ Set.Icc 0 t) : 0 ≤ d₂ x := by
    unfold d₂ FluxPath.pair
    rw [current_acceleration]
    apply mul_nonneg (by norm_num)
    by_cases hm : m = 0
    · subst m
      simp [e]
    · exact e_nonneg (by norm_num) (by omega) hx.1 (sub_nonneg.mpr hx.2)
  exact convexOn_of_hasDerivWithinAt2_nonneg (convex_Icc 0 t)
    (fun x hx => (hd x hx).continuousAt.continuousWithinAt)
    (fun x hx => (hd x (interior_subset hx)).hasDerivWithinAt)
    (fun x hx => (hd' x (interior_subset hx)).hasDerivWithinAt)
    (fun x hx => hp x (interior_subset hx))

theorem heat_identities : HeatIdentities := by
  refine ⟨?_, ?_, ?_⟩
  · intro n hn t ht
    exact ⟨delta_deriv n (kernelODE _) ht, loss_nonneg n hn ht,
      nu_eq_one_add_delta n hn ht⟩
  · intro n hn t ht
    obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hn
    rw [add_comm 2 m]
    have h := segmentData (m+1+1) (by omega) t ht
    exact ⟨h.oneB ht.le, one_d _ (by omega) ht.le (h.oneB ht.le) h.continuous_D
      (current_convex m t) h.mass, h.two_bound (by omega) ht.le⟩
  · intro n _ u v hu hv
    have hc : CEntries (UD (n-1)) := heat_cont (step_D_nn (n-1))
    have h : Continuous (fun x => c n x v) :=
      ((((CEntries.const (J (n-1))ᵀ).mul hc).mul (CEntries.const (J (n-1)))).mul
        (CEntries.const (UD (n-1) v))).tr
    exact one_c n (kernelODE _) hu hv (h.intervalIntegrable _ _)

#print axioms heat_identities

end OneLoop
