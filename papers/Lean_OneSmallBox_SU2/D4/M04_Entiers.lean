/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
Part of SmallBoxSU2D4.lean (doi of the deposit in NOTICE), put in the namespace `D4` and cut into modules; the proofs are unchanged.
-/
import D4.M03_Commun

namespace D4

-- ==== Part Entiers ====
section Module_Entiers
noncomputable section
namespace AxePair
open Real

/-- Une comparaison entre entiers remplace l'évaluation de logarithmes arrondis. -/
def Ligne (d L m n t u : ℕ) : Prop :=
  (d^n+t^n)^m * (d^L+u^L)^n ≤ (d^n+u^n)^L * (d^m+t^m)^n

def ratio (d t : ℕ) : ℝ := (t:ℝ) / d

theorem norm_ligne {d L m n t u : ℕ} (hd : 0 < d) (h : Ligne d L m n t u) :
    (1+ratio d t^n)^m * (1+ratio d u^L)^n ≤
    (1+ratio d u^n)^L * (1+ratio d t^m)^n := by
  have he (k x : ℕ) : 1+ratio d x^k = ((d^k+x^k : ℕ):ℝ) / (d:ℝ)^k := by
    unfold ratio
    push_cast
    rw [div_pow, add_div, div_self (by positivity)]
  have heq : (((d:ℝ)^n)^m) * (((d:ℝ)^L)^n) =
      (((d:ℝ)^n)^L) * (((d:ℝ)^m)^n) := by
    simp only [← pow_mul, Nat.mul_comm n m, Nat.mul_comm n L, mul_comm]
  rw [he, he, he, he, div_pow, div_pow, div_pow, div_pow, div_mul_div_comm,
      div_mul_div_comm, heq]
  apply div_le_div_of_nonneg_right _ (by positivity)
  unfold Ligne at h
  exact_mod_cast h

/-- Critère de départ pour la pureté, avec q = c/e. -/
def Depart (d t c e j : ℕ) : Prop :=
  (d^4+t^4) * (e*j)^j ≤ (d^2+t^2)^2 * (e*j-c)^j

theorem norme_depart {d t c e j : ℕ} (hd : 0 < d) (he : 0 < e) (hj : 0 < j) (hce : c < e*j)
    (h : Depart d t c e j) :
    ((c:ℝ)/e) ≤ 2*log (1+ratio d t ^ 2) - log (1+ratio d t ^ 4) := by
  have hp : (0:ℝ) < 1+ratio d t ^ 4 := by unfold ratio; positivity
  have hq : (0:ℝ) < 1+ratio d t ^ 2 := by unfold ratio; positivity
  have h0 : (0:ℝ) < (e:ℝ)*j := by positivity
  have h1 : (c:ℝ) < (e:ℝ)*j := by exact_mod_cast hce
  have h2 : (1+ratio d t ^ 4) * ((e:ℝ)*j)^j ≤
      (1+ratio d t ^ 2)^2 * ((e:ℝ)*j-c)^j := by
    unfold Depart at h
    have hu : ((d:ℝ)^4 + (t:ℝ)^4) * ((e:ℝ)*j)^j ≤
        ((d:ℝ)^2 + (t:ℝ)^2)^2 * ((e:ℝ)*j-c)^j := by
      have hh := Nat.cast_le (α := ℝ) |>.mpr h
      push_cast [Nat.cast_sub hce.le] at hh
      exact hh
    unfold ratio
    field_simp
    linarith
  have h3 : 1+ratio d t ^ 4 ≤ (1+ratio d t ^ 2)^2 * exp (-((c:ℝ)/e)) := by
    have hz : ((e:ℝ)*j-c)/((e:ℝ)*j) ≤ exp (-((c:ℝ)/e)/(j:ℝ)) := by
      rw [show ((e:ℝ)*j-c)/((e:ℝ)*j) = -((c:ℝ)/e)/(j:ℝ) + 1 by field_simp; ring]
      exact add_one_le_exp _
    have hv := pow_le_pow_left₀ (div_nonneg (sub_nonneg.mpr h1.le) h0.le) hz j
    rw [← Real.exp_nat_mul, show (j:ℝ) * (-((c:ℝ)/e)/(j:ℝ)) = -((c:ℝ)/e) by field_simp,
        div_pow] at hv
    refine le_trans ?_ (mul_le_mul_of_nonneg_left hv (sq_nonneg _))
    rw [← mul_div_assoc, le_div_iff₀ (by positivity)]
    exact h2
  have hr := Real.log_le_log hp h3
  rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_exp] at hr
  norm_num at hr
  linarith

end AxePair
end
end Module_Entiers

-- ==== Part Calcul ====
section Module_Calcul


namespace AxePair

/-- Le contrôle au temps n s'étend à tout temps ultérieur.
Une violation au successeur se propagerait au double, même si t est nul. -/
theorem croissance (R : ℕ → ℝ) (h0 : ∀ i, 1 ≤ i → 0 ≤ R i)
    (h2 : ∀ i, 1 ≤ i → R (2*i) ≤ (R i)^2)
    (hm : ∀ i j k, 1 ≤ i → 1 ≤ j → 1 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    {n m : ℕ} (hn : 1 ≤ n) (hnm : n ≤ m) {t : ℝ} (ht : 0 ≤ t)
    (hx : R n ≤ t^n) : R m ≤ t^m := by
  induction m, hnm using Nat.le_induction with
  | base => exact hx
  | succ m hnm ih =>
    have hm1 : 1 ≤ m := hn.trans hnm
    by_contra! hbad
    have suite (j : ℕ) (hj : m ≤ j) :
        t^(j+1) < R (j+1) ∧ R j * t < R (j+1) := by
      induction j, hj using Nat.le_induction with
      | base =>
        refine ⟨hbad, (mul_le_mul_of_nonneg_right ih ht).trans_lt ?_⟩
        rwa [← pow_succ]
      | succ j hj hprev =>
        have hj1 : 1 ≤ j := hm1.trans hj
        have hp : 0 < R (j+1) := (pow_nonneg ht _).trans_lt hprev.1
        have hnext : R (j+1) * t < R (j+1+1) := by
          apply lt_of_mul_lt_mul_left _ (h0 j hj1)
          calc
            R j * (R (j+1) * t) = (R j * t) * R (j+1) := by ring
            _ < R (j+1)^2 := by rw [pow_two]; exact mul_lt_mul_of_pos_right hprev.2 hp
            _ ≤ R j * R (j+1+1) := hm j (j+1+1) (j+1) hj1 (by omega) (by omega) (by omega)
        refine ⟨?_, hnext⟩
        rw [pow_succ]
        exact (mul_le_mul_of_nonneg_right hprev.1.le ht).trans_lt hnext
    have hfin := (suite (2*m-1) (by omega)).1
    rw [Nat.sub_add_cancel (by omega : 1 ≤ 2*m)] at hfin
    apply hfin.not_ge
    refine (h2 m hm1).trans ?_
    rw [Nat.mul_comm 2 m, pow_mul]
    exact pow_le_pow_left₀ (h0 m hm1) ih 2

end AxePair



namespace AxePair

theorem variation {n L : ℕ} (hn : 0 < n) (hnL : n < L) {x y : ℝ} (hx : 0 ≤ x) (hxy : x < y) (hy : y ≤ 1) : (L : ℝ) * Real.log (1 + x^n) - (n : ℝ) * Real.log (1 + x^L) < (L : ℝ) * Real.log (1 + y^n) - (n : ℝ) * Real.log (1 + y^L) := by
  let f (z : ℝ) := (L : ℝ) * Real.log (1 + z^n) - (n : ℝ) * Real.log (1 + z^L)
  have d (k : ℕ) {z : ℝ} (hz : 0 ≤ z) :
      HasDerivAt (fun w : ℝ => Real.log (1+w^k))
        ((k : ℝ)*z^(k-1)/(1+z^k)) z :=
    ((hasDerivAt_pow k z).const_add (1:ℝ)).log (by dsimp; positivity)
  have df (z : ℝ) (hz : 0 ≤ z) :
      HasDerivAt f ((L : ℝ)*((n : ℝ)*z^(n-1)/(1+z^n)) -
        (n : ℝ)*((L : ℝ)*z^(L-1)/(1+z^L))) z :=
    ((d n hz).const_mul (L : ℝ)).sub ((d L hz).const_mul (n : ℝ))
  have mono : StrictMonoOn f (Set.Icc (0 : ℝ) 1) := by
    refine strictMonoOn_of_deriv_pos (convex_Icc 0 1)
      (fun z hz => (df z hz.1).continuousAt.continuousWithinAt) ?_
    intro z hz
    rw [interior_Icc] at hz
    obtain ⟨hz0,hz1⟩ := hz
    have dlt : z^(L-1) < z^(n-1) := by
      have h := pow_lt_one₀ hz0.le hz1 (show L-n ≠ 0 by omega)
      rw [show L-1 = (n-1)+(L-n) by omega,pow_add]
      exact mul_lt_of_lt_one_right (pow_pos hz0 _) h
    have same : z^(L-1)*z^n = z^(n-1)*z^L := by
      rw [← pow_add, ← pow_add,show L-1+n = n-1+L by omega]
    have cmp : z^(L-1)/(1+z^L) < z^(n-1)/(1+z^n) := by
      apply (div_lt_div_iff₀ (by positivity) (by positivity)).mpr
      linarith only [dlt,same]
    have co : 0 < (L : ℝ)*(n : ℝ) := by
      have hL : 0 < L := hn.trans hnL
      positivity
    rw [(df z hz0.le).deriv]
    apply sub_pos.mpr
    simpa only [← mul_div_assoc, mul_assoc, mul_comm, mul_left_comm] using mul_lt_mul_of_pos_left cmp co
  exact mono ⟨hx,hxy.le.trans hy⟩ ⟨hx.trans hxy.le,hy⟩ hxy

end AxePair

noncomputable section
namespace AxePair

open Real

/-- Une seule longueur contrôlée suffit pour majorer un moment résiduel.
    Le terme à la longue durée reste au dénominateur. -/
theorem inverse {f r : ℕ → ℝ} (h : Profil f r)
    {n L : ℕ} (hn : 1 ≤ n) (hnL : n < L)
    {v : ℝ} (hv : 0 ≤ v) (hv1 : v < 1)
    (hc : (L:ℝ) * f n - (n:ℝ) * f L ≤
          (L:ℝ) * log (1+v^n) - (n:ℝ) * log (1+v^L)) :
    r n ≤ v^n := by
  obtain ⟨a, ha⟩ := h.forme
  rw [ha n hn, ha L (by omega)] at hc
  have hb : (L:ℝ) * log (1+r n) - (n:ℝ) * log (1+r L) ≤
          (L:ℝ) * log (1+v^n) - (n:ℝ) * log (1+v^L) := by linarith
  have hrL := h.nn L (by omega : 1 ≤ L)
  have hrn := h.nn n hn
  have h1 : r n ≤ 1 := by
    by_contra! hbig
    have hvr := variation hn hnL hv hv1 le_rfl
    simp only [one_pow] at hvr
    have hlo := Real.log_le_log (show (0:ℝ) < 1+1 by norm_num)
      (show (1:ℝ)+1 ≤ 1+r n by linarith)
    have hhi := Real.log_le_log (show (0:ℝ) < 1 + r L by positivity)
      (add_le_add_right (h.mono n L hn hnL.le) 1)
    have hLn : (0:ℝ) ≤ L - (n:ℝ) := sub_nonneg.mpr (by exact_mod_cast hnL.le)
    linarith [mul_le_mul_of_nonneg_left hlo hLn,
              mul_le_mul_of_nonneg_left hhi (Nat.cast_nonneg (α:=ℝ) n)]
  have he : r n ∈ Set.Icc ((0:ℝ)^n) ((1:ℝ)^n) := by
    simpa [Set.mem_Icc, Nat.ne_of_gt hn] using And.intro hrn h1
  obtain ⟨w, hw, hw'⟩ := intermediate_value_Icc (show (0:ℝ) ≤ 1 by norm_num)
    (show ContinuousOn (fun z : ℝ => z^n) (Set.Icc 0 1) by fun_prop) he
  change w^n = r n at hw'
  have hu := croissance r h.nn h.carre h.milieu hn hnL.le hw.1 hw'.ge
  have hu' := Real.log_le_log (show 0 < 1 + r L by positivity)
    (show 1 + r L ≤ 1 + w^L by linarith)
  by_contra! hbad
  have hvw : v < w := by
    by_contra! hcontra
    exact hbad.not_ge (hw' ▸ pow_le_pow_left₀ hw.1 hcontra n)
  have hvr := variation hn hnL hv hvw hw.2
  rw [hw'] at hvr
  linarith [mul_le_mul_of_nonneg_left hu' (Nat.cast_nonneg (α:=ℝ) n)]

/-- Le prix par unité de longueur décroît. -/
theorem ordonne {f r : ℕ → ℝ} (h : Profil f r)
    {L m : ℕ} (hL : 1 ≤ L) (hLm : L ≤ m) :
    (L:ℝ) * f m ≤ (m:ℝ) * f L := by
  obtain ⟨a, ha⟩ := h.forme
  rw [ha L hL, ha m (le_trans hL hLm)]
  have h0 := h.nn m (le_trans hL hLm)
  have hlog := Real.log_le_log (show (0:ℝ) < 1+r m by positivity)
    (show 1+r m ≤ 1+r L by linarith [h.mono L m hL hLm])
  have ha0 := Real.log_nonneg (show (1:ℝ) ≤ 1 + r m by linarith)
  linarith [mul_le_mul_of_nonneg_left hlog (Nat.cast_nonneg (α:=ℝ) m),
            mul_le_mul_of_nonneg_right (show (L:ℝ) ≤ m by exact_mod_cast hLm) ha0]

/-- Noter les trois axes spatiaux dans un ordre cyclique.
La dernière position physique désigne la direction du temps. -/
theorem changer {F R : Table} (h : Boite F R) (b c : ℕ)
    {n L m : ℕ} (hn : 1 ≤ n) (hnL : n < L) (hLm : L ≤ m)
    {t v : ℝ} (ht : 0 ≤ t) (hv : 0 ≤ v) (hv1 : v < 1)
    (hx : R L b c n ≤ t^n)
    (htest : (1+t^n)^m * (1+v^L)^n ≤ (1+v^n)^L) :
    R b c m n ≤ v^n := by
  have hL : 1 ≤ L := by omega
  have htr := ordonne (h.courbe b c n) hL hLm
  rw [← h.derniere b c m n, ← h.derniere b c L n, ← h.perm L b c n] at htr
  apply inverse (h.courbe b c m) hn hnL hv hv1
  rw [h.derniere b c m L, ← h.perm L b c m]
  have hlog := Real.log_le_log (show (0:ℝ) < (1+t^n)^m * (1+v^L)^n by positivity) htest
  rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_pow, Real.log_pow] at hlog
  obtain ⟨a,ha⟩ := (h.courbe L b c).forme
  have hm : 1 ≤ m := by omega
  rw [ha n hn] at htr
  rw [ha m hm]
  have hp := (h.courbe L b c).nn n hn
  have he := Real.log_le_log (show 0 < 1+R L b c n by positivity)
    (show 1 + R L b c n ≤ 1 + t^n by linarith)
  have hq := Real.log_nonneg (show 1 ≤ 1 + R L b c m by linarith [(h.courbe L b c).nn m hm])
  linarith [mul_le_mul_of_nonneg_left he (Nat.cast_nonneg (α:=ℝ) m),
            mul_nonneg (Nat.cast_nonneg (α:=ℝ) n) hq]

theorem trois_axes {F R : Table} (h : Boite F R)
    {n L m j : ℕ} (hn : 1 ≤ n) (hnL : n < L) (hLm : L ≤ m) (hj : n ≤ j)
    {t u v w : ℝ} (ht : 0 ≤ t) (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w)
    (hu1 : u < 1) (hv1 : v < 1) (hw1 : w < 1)
    (hx : R L L L n ≤ t^n)
    (htu : (1+t^n)^m * (1+u^L)^n ≤ (1+u^n)^L)
    (huv : (1+u^n)^m * (1+v^L)^n ≤ (1+v^n)^L)
    (hvw : (1+v^n)^m * (1+w^L)^n ≤ (1+w^n)^L) :
    R m m m j ≤ w^j := by
  have ha := changer h L L hn hnL hLm ht hu hu1 hx htu
  have hb := changer h L m hn hnL hLm hu hv hv1 ha huv
  have hc := changer h m m hn hnL hLm hv hw hw1 hb hvw
  have p := h.courbe m m m
  exact croissance _ p.nn p.carre p.milieu hn hj hw hc

end AxePair
end


namespace AxePair

private theorem wdec {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a ≤ 1) :
    Antitone (fun i : ℕ => a^i + b^i - 1) := by
  intro i j hij
  exact sub_le_sub (add_le_add
    (pow_le_pow_of_le_one (hb.trans hba) ha hij)
    (pow_le_pow_of_le_one hb (hba.trans ha) hij)) le_rfl

private theorem wconc {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a ≤ 1)
    (i : ℕ) :
    (a^i + b^i - 1) * (a^(i+2) + b^(i+2) - 1) ≤ (a^(i+1) + b^(i+1) - 1)^2 := by
  have ha0 := hb.trans hba
  have hs : (a*b)^i * (a-b)^2 ≤ b^i * (1-b)^2 := by
    exact mul_le_mul
      (pow_le_pow_left₀ (mul_nonneg ha0 hb) (mul_le_of_le_one_left hb ha) i)
      (pow_le_pow_left₀ (sub_nonneg.mpr hba) (sub_le_sub ha le_rfl) 2)
      (sq_nonneg _) (pow_nonneg hb i)
  apply sub_nonneg.mp
  calc
    _ = a^i * (1-a)^2 + (b^i * (1-b)^2 - (a*b)^i * (a-b)^2) := by
      rw [mul_pow, pow_add, pow_add, pow_add, pow_add]
      ring
    _ ≥ 0 := add_nonneg (mul_nonneg (pow_nonneg ha0 i) (sq_nonneg _)) (sub_nonneg.mpr hs)

/-- Comparaison de trois valeurs successives de deux suites. -/
private theorem propage {x y z u v w : ℝ}
    (hy : 0 < y) (hz : 0 ≤ z) (hv : 0 < v) (hw : 0 ≤ w)
    (hc : y^2 ≤ x*z) (hd : u*w ≤ v^2) (hp : x*v ≤ y*u) :
    y*w ≤ z*v := by
  have h : y*v ≤ u*z := by
    apply le_of_mul_le_mul_left _ hy
    calc
      y*(y*v) = y^2*v := by ring
      _ ≤ (x*z)*v := mul_le_mul_of_nonneg_right hc hv.le
      _ = (x*v)*z := by ring
      _ ≤ (y*u)*z := mul_le_mul_of_nonneg_right hp hz
      _ = y*(u*z) := by ring
  apply le_of_mul_le_mul_left _ hv
  calc
    v*(y*w) = (y*v)*w := by ring
    _ ≤ (u*z)*w := mul_le_mul_of_nonneg_right h hw
    _ = (u*w)*z := by ring
    _ ≤ v^2*z := mul_le_mul_of_nonneg_right hd hz
    _ = v*(z*v) := by ring

/-- Une violation stricte se propage même si la suite de comparaison s'annule. -/
private theorem depasse {x y z u v w : ℝ}
    (hx : 0 ≤ x) (hz : 0 ≤ z) (hw : 0 ≤ w) (hwv : w ≤ v)
    (hc : y^2 ≤ x*z) (hd : u*w ≤ v^2) (hp : x*v ≤ y*u) (hstrict : v < y) :
    y*w ≤ z*v ∧ w < z := by
  have hv := hw.trans hwv
  have hy := hv.trans_lt hstrict
  rcases hw.eq_or_lt with he | hw'
  · have hz' : 0 < z := by
      apply lt_of_mul_lt_mul_left _ hx
      rw [mul_zero]
      exact (sq_pos_of_pos hy).trans_le hc
    rw [← he, mul_zero]
    exact ⟨mul_nonneg hz hv, hz'⟩
  · have hv' := hw'.trans_le hwv
    have h := propage hy hz hv' hw hc hd hp
    refine ⟨h, lt_of_mul_lt_mul_right ?_ hv⟩
    rw [mul_comm w]
    exact (mul_lt_mul_of_pos_right hstrict hw').trans_le h

private theorem interieur (R W : ℕ → ℝ) (h0 : ∀ i, 1 ≤ i → 0 ≤ R i)
    (hm : ∀ i j k, 1 ≤ i → 1 ≤ j → 1 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    (hd : Antitone W) (hc : ∀ i, W i * W (i+2) ≤ (W (i+1))^2)
    {n L : ℕ} (hn : 1 ≤ n) (hnL : n < L) (hx : R n ≤ W n) (he : R L = W L)
    {r : ℕ} (hnr : n ≤ r) (hrL : r ≤ L) : R r ≤ W r := by
  have hw (i : ℕ) (hi : i ≤ L) : 0 ≤ W i :=
    (h0 L (hn.trans hnL.le)).trans (he.le.trans (hd hi))
  revert hrL
  induction r, hnr using Nat.le_induction with
  | base => exact fun _ => hx
  | succ r hnr ih =>
    intro hrL
    by_contra! hbad
    have suite (j : ℕ) (hj : r ≤ j) :
        j+1 ≤ L → R j * W (j+1) ≤ R (j+1) * W j ∧ W (j+1) < R (j+1) := by
      induction j, hj using Nat.le_induction with
      | base =>
        intro h
        refine ⟨?_, hbad⟩
        calc
          R r * W (r+1) ≤ W r * R (r+1) :=
            mul_le_mul (ih (by omega)) hbad.le (hw _ h) (hw _ (by omega))
          _ = R (r+1) * W r := mul_comm _ _
      | succ j hj prev =>
        intro h
        have hp := prev (by omega)
        exact depasse (h0 j (by omega)) (h0 (j+2) (by omega)) (hw (j+2) h)
          (hd (by omega)) (hm j (j+2) (j+1) (by omega) (by omega) (by omega) (by omega))
          (hc j) hp.1 hp.2
    have hf := (suite (L-1) (by omega) (by omega)).2
    rw [Nat.sub_add_cancel (by omega : 1 ≤ L), he] at hf
    exact (lt_irrefl _) hf

private theorem exterieur (R W : ℕ → ℝ) (h0 : ∀ i, 1 ≤ i → 0 ≤ R i)
    (hm : ∀ i j k, 1 ≤ i → 1 ≤ j → 1 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    (hd : Antitone W) (hc : ∀ i, W i * W (i+2) ≤ (W (i+1))^2)
    {n L : ℕ} (hn : 1 ≤ n) (hnL : n < L) (hx : R n ≤ W n) (he : R L = W L)
    {r : ℕ} (hLr : L ≤ r) : W r ≤ R r := by
  rcases le_or_gt (W r) 0 with h | h
  · exact h.trans (h0 r (by omega))
  have hw (i : ℕ) (hi : i ≤ r) : 0 < W i := h.trans_le (hd hi)
  have suite (j : ℕ) (hj : L - 1 ≤ j) :
      j+1 ≤ r → R j * W (j+1) ≤ R (j+1) * W j ∧ W (j+1) ≤ R (j+1) := by
    induction j, hj using Nat.le_induction with
    | base =>
      intro _
      have hp := interieur R W h0 hm hd hc hn hnL hx he (r := L-1) (by omega) (by omega)
      rw [Nat.sub_add_cancel (by omega : 1 ≤ L), he, mul_comm (W L)]
      exact ⟨mul_le_mul_of_nonneg_right hp (hw _ hLr).le, le_rfl⟩
    | succ j hj prev =>
      intro hjr
      have hp := prev (by omega)
      have hv := hw (j+1) (by omega)
      have hw' := hw (j+2) hjr
      have hz := propage (hv.trans_le hp.2) (h0 (j+2) (by omega)) hv hw'.le
        (hm j (j+2) (j+1) (by omega) (by omega) (by omega) (by omega)) (hc j) hp.1
      refine ⟨hz, le_of_mul_le_mul_right ?_ hv⟩
      rw [mul_comm (W (j+1+1))]
      exact (mul_le_mul_of_nonneg_right hp.2 hw'.le).trans hz
  have hf := (suite (r-1) (by omega) (by omega)).2
  rwa [Nat.sub_add_cancel (by omega : 1 ≤ r)] at hf

/-- Entre les deux indices, le résidu reste sous le profil à deux puissances. -/
theorem secante_interieure (R : ℕ → ℝ) (h0 : ∀ i, 1 ≤ i → 0 ≤ R i)
    (hm : ∀ i j k, 1 ≤ i → 1 ≤ j → 1 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a ≤ 1)
    {n L : ℕ} (hn : 1 ≤ n) (hnL : n < L) (hx : R n ≤ a^n + b^n - 1)
    (he : R L = a^L + b^L - 1) {r : ℕ} (hnr : n ≤ r) (hrL : r ≤ L) :
    R r ≤ a^r + b^r - 1 :=
  interieur R _ h0 hm (wdec hb hba ha) (wconc hb hba ha) hn hnL hx he hnr hrL

/-- Une fois l'indice de contact franchi, le sens de comparaison s'inverse. -/
theorem secante_exterieure (R : ℕ → ℝ) (h0 : ∀ i, 1 ≤ i → 0 ≤ R i)
    (hm : ∀ i j k, 1 ≤ i → 1 ≤ j → 1 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a ≤ 1)
    {n L : ℕ} (hn : 1 ≤ n) (hnL : n < L) (hx : R n ≤ a^n + b^n - 1)
    (he : R L = a^L + b^L - 1) {r : ℕ} (hLr : L ≤ r) :
    a^r + b^r - 1 ≤ R r :=
  exterieur R _ h0 hm (wdec hb hba ha) (wconc hb hba ha) hn hnL hx he hLr

end AxePair


noncomputable section
namespace AxePair
open Real

def Bon (f : ℕ → ℝ) (L n : ℕ) (t : ℝ) : Prop :=
  (L:ℝ) * f n - (n:ℝ) * f L ≤ (L:ℝ) * log (1+t^n) - (n:ℝ) * log (1+t^L)

/-- On recale une suite à deux états sur la durée L avec la même valeur de la partition.
    Il suffit d'une inégalité de moments aux milieux. -/
theorem borne_croisee {f r : ℕ → ℝ} (p : Profil f r)
    {n L j m : ℕ} (hn : 1 ≤ n) (hnL : n < L) (hnj : n ≤ j)
    (hjL : j ≤ L) (hLm : L ≤ m) {t : ℝ} (ht : 0 ≤ t) (ht1 : t < 1)
    (h : Bon f L n t) : Bon f m j t := by
  have hL : 1 ≤ L := by omega
  have hLp : (0:ℝ) < L := by positivity
  have hX := inverse p hn hnL ht ht1 h
  have hY := croissance r p.nn p.carre p.milieu hn hnL.le ht hX
  have h0 := p.nn L hL
  let d := (log (1+r L) - log (1+t^L)) / L
  let a := exp d
  have hd : d ≤ 0 := div_nonpos_of_nonpos_of_nonneg
    (sub_nonpos.mpr (Real.log_le_log (by positivity) (by linarith))) hLp.le
  have ha : a ≤ 1 := Real.exp_le_one_iff.mpr hd
  have ha0 : 0 < a := Real.exp_pos _
  have hb : 0 ≤ a * t := mul_nonneg ha0.le ht
  have hba : a * t ≤ a := by simpa using mul_le_mul_of_nonneg_left ht1.le ha0.le
  have hdef (k : ℕ) : log (a^k + (a*t)^k) = k*d + log (1+t^k) := by
    rw [mul_pow]
    rw [show a^k + a^k * t^k = a^k * (1+t^k) by ring,
        Real.log_mul (by positivity) (by positivity), Real.log_pow, show log a = d from Real.log_exp d]
  have hden : (L:ℝ)*d = log (1+r L) - log (1+t^L) := by
    unfold d
    field_simp
  have he : r L = a^L + (a*t)^L - 1 := by
    have e : log (1+r L) = log (a^L+(a*t)^L) := by rw [hdef L, hden]; ring
    have e' := Real.log_injOn_pos (show (0:ℝ) < 1+r L by positivity)
      (show (0:ℝ) < a^L+(a*t)^L by positivity) e
    linarith
  obtain ⟨c,hf⟩ := p.forme
  unfold Bon at h ⊢
  rw [hf n hn, hf L hL] at h
  have hx : r n ≤ a^n + (a*t)^n - 1 := by
    have hp := p.nn n hn
    have hv : log (1+r n) ≤ log (a^n+(a*t)^n) := by
      rw [hdef]
      apply le_of_mul_le_mul_left _ hLp
      linarith [congrArg (fun z : ℝ => n*z) hden]
    have hraw := (Real.log_le_log_iff (by positivity) (by positivity)).mp hv
    linarith
  have hu := secante_interieure r p.nn p.milieu hb hba ha hn hnL hx he hnj hjL
  have hv := secante_exterieure r p.nn p.milieu hb hba ha hn hnL hx he hLm
  have hj : 1 ≤ j := by omega
  have hm : 1 ≤ m := by omega
  have hrj := p.nn j hj
  have hrm := p.nn m hm
  have hju := Real.log_le_log (show (0:ℝ) < 1+r j by positivity)
    (show 1+r j ≤ a^j+(a*t)^j by linarith)
  have hmv := Real.log_le_log (show (0:ℝ) < a^m+(a*t)^m by positivity)
    (show a^m+(a*t)^m ≤ 1+r m by linarith)
  rw [hdef] at hju hmv
  rw [hf j hj, hf m hm]
  linarith [mul_le_mul_of_nonneg_left hju (Nat.cast_nonneg (α:=ℝ) m),
            mul_le_mul_of_nonneg_left hmv (Nat.cast_nonneg (α:=ℝ) j)]

theorem un_axe {F R : Table} (h : Boite F R) (b c : ℕ)
    {n L m : ℕ} (hn : 1 ≤ n) (hnL : n < L) (hLm : L ≤ m)
    {t v : ℝ} (ht : 0 ≤ t) (ht1 : t < 1) (hv : 0 ≤ v)
    (hx : Bon (F L b c) L n t)
    (htest : (1+t^n)^m * (1+v^L)^n ≤ (1+v^n)^L * (1+t^m)^n) :
    Bon (F b c m) L n v := by
  have htr := ordonne (h.courbe b c n) (by omega : 1 ≤ L) hLm
  rw [← h.derniere b c m n, ← h.derniere b c L n, ← h.perm L b c n] at htr
  have hlog := Real.log_le_log (show (0:ℝ) < (1+t^n)^m * (1+v^L)^n by positivity) htest
  rw [Real.log_mul (by positivity) (by positivity), Real.log_mul (by positivity) (by positivity),
    Real.log_pow, Real.log_pow, Real.log_pow, Real.log_pow] at hlog
  have hh := borne_croisee (h.courbe L b c) hn hnL le_rfl hnL.le hLm ht ht1 hx
  unfold Bon at hh ⊢
  rw [h.derniere b c m L, ← h.perm L b c m]
  linarith

theorem quatre_axes {F R : Table} (h : Boite F R)
    {n L m j : ℕ} (hn : 1 ≤ n) (hnL : n < L) (hLm : L ≤ m) (hj : n ≤ j) (hjL : j ≤ L)
    {t u v w : ℝ} (ht : 0 ≤ t) (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w)
    (ht1 : t < 1) (hu1 : u < 1) (hv1 : v < 1) (hw1 : w < 1)
    (hx : Bon (F L L L) L n t)
    (htu : (1+t^n)^m * (1+u^L)^n ≤ (1+u^n)^L * (1+t^m)^n)
    (huv : (1+u^n)^m * (1+v^L)^n ≤ (1+v^n)^L * (1+u^m)^n)
    (hvw : (1+v^n)^m * (1+w^L)^n ≤ (1+w^n)^L * (1+v^m)^n) :
    Bon (F m m m) m j w := by
  have h1 := un_axe h L L hn hnL hLm ht ht1 hu hx htu
  have h2 := un_axe h L m hn hnL hLm hu hu1 hv h1 huv
  have h3 := un_axe h m m hn hnL hLm hv hv1 hw h2 hvw
  exact borne_croisee (h.courbe m m m) hn hnL hj hjL hLm hw hw1 h3

end AxePair
end

end Module_Calcul

-- ==== Part Certifier ====
section Module_Certifier
noncomputable section
namespace AxePair
open Real

theorem start {F R : Table} (h : Boite F R)
    {d t c e j n : ℕ} (hd : 0 < d) (he : 0 < e) (hj : 0 < j) (hce : c < e*j)
    (ht : t < d) (hn : 2 ≤ n) (hn4 : n ≤ 4) (hi : Depart d t c e j)
    (hQ : 2*F 4 4 4 2 - F 4 4 4 4 ≤ (c:ℝ) / e) :
    Bon (F 4 4 4) 4 n (ratio d t) := by
  have ht0 : 0 ≤ ratio d t := by unfold ratio; positivity
  have ht1 : ratio d t < 1 := (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast ht)
  apply borne_croisee (h.courbe 4 4 4) (by decide : 1 ≤ 2) (by decide : 2 < 4)
    hn hn4 le_rfl ht0 ht1
  unfold Bon
  have hz := norme_depart hd he hj hce hi
  norm_num
  linarith

theorem pas {F R : Table} (h : Boite F R) {L n m j d t u v w : ℕ}
    (hn : 1 ≤ n) (hnL : n < L) (hLm : L ≤ m) (hj : n ≤ j) (hjL : j ≤ L)
    (ht : t < d) (hu : u < d) (hv : v < d) (hw : w < d)
    (hx : Bon (F L L L) L n (ratio d t))
    (h1 : Ligne d L m n t u) (h2 : Ligne d L m n u v) (h3 : Ligne d L m n v w) :
    Bon (F m m m) m j (ratio d w) := by
  have hd : 0 < d := by omega
  have hp (x : ℕ) : 0 ≤ ratio d x := by unfold ratio; positivity
  have hl (x : ℕ) (he : x < d) : ratio d x < 1 :=
    (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast he)
  exact quatre_axes h hn hnL hLm hj hjL (hp t) (hp u) (hp v) (hp w)
    (hl t ht) (hl u hu) (hl v hv) (hl w hw) hx
    (norm_ligne hd h1) (norm_ligne hd h2) (norm_ligne hd h3)

def FinBonne (d t n : ℕ) : Prop := 92 * t^n * d^n ≤ d^(2*n) + t^(2*n)

theorem fin {f : ℕ → ℝ} {d t n : ℕ} (hd : 0 < d) (hn : 1 ≤ n)
    (hf : FinBonne d t n) (h : Bon f (2*n) n (ratio d t)) :
    2*f n - f (2*n) ≤ 1 / 46 := by
  have hp : (0:ℝ) < (n:ℝ) := by positivity
  let x := ratio d t ^ n
  have hx : 0 ≤ x := by unfold x ratio; positivity
  have hi : 92*x ≤ 1+x^2 := by
    unfold FinBonne at hf
    have hu : (92:ℝ)*t^n*d^n ≤ (d:ℝ)^(2*n) + (t:ℝ)^(2*n) := by exact_mod_cast hf
    rw [Nat.mul_comm 2 n, pow_mul, pow_mul] at hu
    unfold x ratio
    rw [div_pow]
    field_simp
    linarith
  have he : 2 * log (1+x) - log (1+x^2) ≤ 1/46 := by
    have hh := Real.log_le_sub_one_of_pos
      (show 0 < (1+x)^2/(1+x^2) by positivity)
    rw [Real.log_div (by positivity) (by positivity), Real.log_pow] at hh
    push_cast at hh
    apply le_trans hh
    rw [sub_le_iff_le_add, div_le_iff₀ (by positivity)]
    linarith
  unfold Bon at h
  rw [Nat.cast_mul, Nat.cast_ofNat, Nat.mul_comm 2 n, pow_mul] at h
  rw [Nat.mul_comm 2 n]
  apply le_of_mul_le_mul_left _ hp
  unfold x at he
  linarith [mul_le_mul_of_nonneg_left he hp.le]

end AxePair
end
end Module_Certifier

-- ==== Part Spectre ====
section Module_Spectre
noncomputable section
namespace AxePair
open MeasureTheory Real ChaineHaar SeuilOptimal

/-- Les deux choix du vecteur dominant produisent le même taux.
Nous n'utilisons que le sens qui majore l'excès de la trace. -/
theorem compatibilite {f R s : ℕ → ℝ} (p : Profil f R) (b : ℝ)
    (hs : ∀ i, 3 ≤ i → 0 ≤ s i)
    (hm : ∀ i j, 3 ≤ i → i ≤ j → s j ≤ s i)
    (hb : ∀ j, 3 ≤ j → f j = (j:ℝ)*b + Real.log (1+s j))
    (N : ℕ) (hN : 3 ≤ N) : s N ≤ R N := by
  obtain ⟨a, ha⟩ := p.forme
  have hp := hs 3 le_rfl
  have hab : a ≤ b := by
    by_contra! h
    obtain ⟨j,hj⟩ := exists_nat_gt (max (3:ℝ) (log (1+s 3)/(a-b)))
    have hj3 : 3 ≤ j := by
      exact_mod_cast (le_trans (le_max_left (3:ℝ) _) hj.le)
    have hhi := (div_lt_iff₀ (by linarith : 0 < a-b)).mp (lt_of_le_of_lt (le_max_right _ _) hj)
    have hlow := log_nonneg (show 1 ≤ 1+R j by linarith [p.nn j (by omega)])
    have hu := hs j hj3
    have hu' := log_le_log (show (0:ℝ) < 1+s j by positivity)
      (show 1+s j ≤ 1+s 3 by linarith [hm 3 j le_rfl hj3])
    linarith [hb j hj3, ha j (by omega)]
  have hs0 := hs N hN
  have hr0 := p.nn N (by omega)
  have he : log (1+s N) ≤ log (1+R N) := by
    linarith [ha N (by omega), hb N hN, mul_le_mul_of_nonneg_left hab (Nat.cast_nonneg (α:=ℝ) N)]
  have hi := (log_le_log_iff (by positivity) (by positivity)).mp he
  linarith

def Controle (R : Table) (N M : ℕ) (σ : ℝ) : Prop :=
  ∃ t : ℝ, 0 ≤ t ∧ t^M ≤ σ ∧ R N N N N ≤ t^N

theorem lecture {σ : ℝ} {F R : Table} (h : Boite F R)
    {N n M : ℕ} (hn : 1 ≤ n) (hnN : n < N) {t : ℝ}
    (ht : 0 ≤ t) (ht1 : t < 1) (hm : t^M ≤ σ)
    (hc : Bon (F N N N) N n t) : Controle R N M σ := by
  have p := h.courbe N N N
  exact ⟨t, ht, hm, croissance _ p.nn p.carre p.milieu hn hnN.le ht
      (inverse p hn hnN ht ht1 hc)⟩

theorem puissance {σ : ℝ} (hσ : 0 ≤ σ) {x y t : ℝ} {M N : ℕ} (hx : 0 ≤ x) (hy : 0 ≤ y) (ht : 0 ≤ t)
    (hN : 1 ≤ N) (hm : t^M ≤ σ) (hb : x^(2*N) ≤ t^N * y^(2*N)) :
    x^(2*M) ≤ σ * y^(2*M) := by
  have h := pow_le_pow_left₀ (by positivity) hb M
  rw [mul_pow, ← pow_mul, ← pow_mul, ← pow_mul, Nat.mul_comm N M,
      Nat.mul_assoc 2 N M, Nat.mul_comm N M, ← Nat.mul_assoc 2 M N,
      pow_mul x, pow_mul t, pow_mul y] at h
  have hh := le_trans h (mul_le_mul_of_nonneg_right
    (pow_le_pow_left₀ (by positivity) hm N) (by positivity))
  rw [← mul_pow] at hh
  have hr : x^(2*M) ≤ σ * y^(2*M) := by
    by_contra! hbad
    exact (pow_lt_pow_left₀ hbad (by positivity) (by omega : N ≠ 0)).not_ge hh
  exact hr

theorem spectre (σ : ℝ) (hσ : 0 ≤ σ) (β : ℝ) (R : Table)
    (h : Boite (Pair.doubleTailles (Haar.FHaar β)) R)
    (N M : ℕ) (hN : 4 ≤ N) (hc : Controle R N M σ) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β (2*N) (2*N) (2*N) x y| ≤ C)
      (φ : (BoiteWilson.Lien3 (2*N) (2*N) (2*N) → unitary (Quaternion ℝ)) → ℝ)
      (c t : ℝ),
      Noyau.EstPropre (Haar.mesTranche (2*N) (2*N) (2*N))
        (Haar.noyauT β (2*N) (2*N) (2*N)) φ c ∧
      |c| = ‖transfertL2 β N C hC0 hkb‖ ∧
      0 ≤ t ∧ t^M ≤ σ ∧
      ∀ f : Lp ℝ 2 (Haar.mesTranche (2*N) (2*N) (2*N)),
        ∫ y, φ y * (f : (BoiteWilson.Lien3 (2*N) (2*N) (2*N) → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche (2*N) (2*N) (2*N)) = 0 →
          ‖((transfertL2 β N C hC0 hkb)^N) f‖^2 ≤
            t^N * ‖transfertL2 β N C hC0 hkb‖^(2*N) * ‖f‖^2 ∧
          (∀ lam : ℝ, f ≠ 0 → transfertL2 β N C hC0 hkb f = lam • f →
             |lam|^(2*M) ≤ σ * ‖transfertL2 β N C hC0 hkb‖^(2*M)) := by
  obtain ⟨t, ht, htM, htN⟩ := hc
  have hk := Haar.noyauT_borne β (2*N) (2*N) (2*N)
  have hsym := Haar.noyauT_symm β (2*N) (2*N) (2*N)
  obtain ⟨C, hC0, hkb, φ, c, hφ, hnorm⟩ :=
    existe_estPropre_norme (Haar.mesTranche (2*N) (2*N) (2*N))
      (Haar.noyauT_continu β (2*N) (2*N) (2*N)) hsym
      (Haar.noyauT_pos β (2*N) (2*N) (2*N))
  let A := Noyau.cyc (Haar.mesTranche (2*N) (2*N) (2*N))
      (Haar.noyauT β (2*N) (2*N) (2*N))
  have hfa := faitsPairs_cyc_of_estPropre (Haar.mesTranche (2*N) (2*N) (2*N)) hk hsym hφ
  have hA : ∀ i : ℕ, 3 ≤ i → Haar.FHaar β (2*N) (2*N) (2*N) (2*i) = log (A (2*i)) :=
    fun i _ => congrArg log (Haar.ZHaar_cyc β (2*N) (2*N) (2*N) (2*i))
  have hr := Pair.repSeq3_of_faitsPairs (F:=Haar.FHaar β) (a:=N) (b:=N) (c:=N) hfa hA
  have hexc : A (2*N) / |c|^(2*N) - 1 ≤ t^N :=
    le_trans (compatibilite (h.courbe N N N) _ hr.1 hr.2.1 hr.2.2.2 N (by omega)) htN
  have hnorm' : |c| = ‖transfertL2 β N C hC0 hkb‖ := hnorm
  refine ⟨C, hC0, hkb, φ, c, t, hφ, hnorm', ht, htM, fun f hf => ?_⟩
  have hb : ‖((transfertL2 β N C hC0 hkb)^N) f‖^2 ≤
            t^N * ‖transfertL2 β N C hC0 hkb‖^(2*N) * ‖f‖^2 := by
    rw [← hnorm']
    exact borne_operateur_orthogonal (Haar.mesTranche (2*N) (2*N) (2*N)) hk hsym
      (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β (2*N) (2*N) (2*N))) hC0 hkb hφ
      (show 1 ≤ N by omega) hexc f hf
  refine ⟨hb, fun lam hf0 hfl => ?_⟩
  exact puissance hσ (abs_nonneg _) (norm_nonneg _) ht (by omega : 1 ≤ N) htM
    (valeur_propre_le_of_borne (transfertL2 β N C hC0 hkb) hf0 hfl hb)

end AxePair
end
end Module_Spectre

-- ==== Part Aval ====
section Module_Aval


namespace AxePair

/-- La progression géométrique et son ordre inverse ont la même somme.
    La moyenne de leurs moyennes géométriques terme à terme vaut √(t^j). -/
private theorem somme_paire {t : ℝ} (ht : 0 ≤ t) (j : ℕ) :
    ((j : ℝ) + 1) * Real.sqrt (t ^ j) ≤ ∑ i ∈ Finset.range (j + 1), t ^ i := by
  have hrev : (∑ i ∈ Finset.range (j + 1), t ^ (j - i)) =
      ∑ i ∈ Finset.range (j + 1), t ^ i := by
    simpa using Finset.sum_range_reflect (fun i => t ^ i) (j + 1)
  have hpos : 0 ≤ ∑ i ∈ Finset.range (j + 1), t ^ i :=
    Finset.sum_nonneg fun i _ => pow_nonneg ht i
  calc
    _ = ∑ _i ∈ Finset.range (j + 1), Real.sqrt (t ^ j) := by simp
    _ = ∑ i ∈ Finset.range (j + 1), Real.sqrt (t ^ i) * Real.sqrt (t ^ (j - i)) := by
      refine Finset.sum_congr rfl ?_
      intro i hi
      have hi' : i ≤ j := Nat.le_of_lt_succ (Finset.mem_range.mp hi)
      rw [← Real.sqrt_mul (pow_nonneg ht i), ← pow_add, Nat.add_sub_of_le hi']
    _ ≤ Real.sqrt (∑ i ∈ Finset.range (j + 1), t ^ i) *
        Real.sqrt (∑ i ∈ Finset.range (j + 1), t ^ (j - i)) :=
      Real.sum_sqrt_mul_sqrt_le (f := fun i => t ^ i) (g := fun i => t ^ (j - i))
        _ (fun i => pow_nonneg ht i) (fun i => pow_nonneg ht (j - i))
    _ = _ := by rw [hrev, Real.mul_self_sqrt hpos]

/-- Les deux erreurs du pas spatial. La preuve vaut aussi pour les petits indices. -/
theorem avalB {t v : ℝ} {j n L : ℕ} (ht : 0 ≤ t) (htv : t ≤ v) (hv : v ≤ 1)
    (hj : v ^ j ≤ 1 / 40) (hL : L = n + j) (hjn : j ≤ n) (hnj : n ≤ j + 1)
    (_h10 : 10 ≤ L) :
    (n : ℝ) * (1 - t) * t ^ j ≤ 4 / 25 ∧
    v ^ L - t ^ L ≤ (2 / 40) * (v ^ n - t ^ n) := by
  have htj := pow_le_pow_left₀ ht htv j
  have htn := pow_le_pow_left₀ ht htv n
  constructor
  · have hs : Real.sqrt (t ^ j) ≤ 4 / 25 := by
      rw [Real.sqrt_le_iff]
      exact ⟨by norm_num, (htj.trans hj).trans (by norm_num)⟩
    have hn : (n : ℝ) ≤ (j : ℝ) + 1 := by exact_mod_cast hnj
    have hsum : (n : ℝ) * Real.sqrt (t ^ j) ≤ ∑ i ∈ Finset.range (j + 1), t ^ i :=
      (mul_le_mul_of_nonneg_right hn (Real.sqrt_nonneg _)).trans (somme_paire ht j)
    have hsmall : (n : ℝ) * Real.sqrt (t ^ j) * (1 - t) ≤ 1 := by
      refine (mul_le_mul_of_nonneg_right hsum (sub_nonneg.mpr (htv.trans hv))).trans ?_
      rw [geom_sum_mul_neg]
      exact sub_le_self _ (pow_nonneg ht _)
    calc
      _ = ((n : ℝ) * Real.sqrt (t ^ j) * (1 - t)) * Real.sqrt (t ^ j) := by
        conv_lhs => rw [← Real.sq_sqrt (pow_nonneg ht j)]
        ring
      _ ≤ 1 * (4 / 25) := mul_le_mul hsmall hs (Real.sqrt_nonneg _) zero_le_one
      _ = _ := one_mul _
  · have hcross : t ^ n * v ^ j ≤ t ^ j * v ^ n := by
      obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le hjn
      calc
        _ = (t ^ j * v ^ j) * t ^ k := by rw [hk, pow_add]; ring
        _ ≤ (t ^ j * v ^ j) * v ^ k := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ ht htv k)
          (mul_nonneg (pow_nonneg ht j) (pow_nonneg (ht.trans htv) j))
        _ = _ := by rw [hk, pow_add]; ring
    calc
      _ ≤ (v ^ j + t ^ j) * (v ^ n - t ^ n) := by
        rw [hL, pow_add, pow_add]
        linarith only [hcross]
      _ ≤ _ := mul_le_mul_of_nonneg_right (by linarith only [htj, hj]) (sub_nonneg.mpr htn)

end AxePair




namespace AxePair

open Real

/-- Une extension d'un axe par deux pas physiques.
Le couple d'erreurs hb résulte du lemme avalB. -/
theorem avalC {t v : ℝ} {j n L : ℕ} (ht : 0 ≤ t) (htv : t ≤ v) (hv : v ≤ 1)
    (hj : v ^ j ≤ 1 / 40) (hL : L = n + j) (hjn : j ≤ n) (hnj : n ≤ j + 1)
    (h10 : 10 ≤ L) (hu : v = t * (1 + 27 / (10 * (L : ℝ) * ((L : ℝ) + 1))))
    (hb : (n : ℝ) * (1 - t) * t ^ j ≤ 4 / 25 ∧
          v ^ L - t ^ L ≤ (2 / 40) * (v ^ n - t ^ n)) :
    (1 + t ^ n) ^ (L+1) * (1 + v ^ L) ^ n ≤
      (1 + v ^ n) ^ L * (1 + t ^ (L+1)) ^ n := by
  have hv0 := ht.trans htv
  have hn0 := Nat.cast_nonneg (α := ℝ) n
  have hL0 : 0 < (L : ℝ) := by exact_mod_cast (show 0 < L by omega)
  have hx := pow_nonneg ht n
  have hd := sub_nonneg.mpr (pow_le_pow_left₀ ht htv n)
  have hy := (pow_le_pow_of_le_one hv0 hv hjn).trans hj
  -- Bernoulli convertit le multiplicateur en une borne sur l'incrément.
  have hd1 : (27/22 : ℝ) * t^n ≤ L * (v^n - t^n) := by
    let δ : ℝ := 27 / (10 * (L : ℝ) * ((L : ℝ) + 1))
    have hδ : 0 ≤ δ := by unfold δ; positivity
    have hc : (27/22 : ℝ) ≤ L * ((n : ℝ) * δ) := by
      have ha : 5 * ((L : ℝ) + 1) ≤ 11 * (n : ℝ) := by
        exact_mod_cast (show 5 * (L + 1) ≤ 11 * n by omega)
      unfold δ
      field_simp
      linarith only [ha]
    have hber := one_add_mul_le_pow (show (-2 : ℝ) ≤ δ by linarith only [hδ]) n
    calc
      (27/22 : ℝ) * t^n ≤ (L * ((n : ℝ) * δ)) * t^n := mul_le_mul_of_nonneg_right hc hx
      _ = L * (t^n * (1 + n * δ) - t^n) := by ring
      _ ≤ L * (t^n * (1 + δ)^n - t^n) :=
        mul_le_mul_of_nonneg_left (sub_le_sub (mul_le_mul_of_nonneg_left hber hx) le_rfl) hL0.le
      _ = L * (v^n - t^n) := by rw [hu, mul_pow]
  have hd2 : (n : ℝ) * (v^n - t^n) ≤ (11/20) * L * (v^n - t^n) := by
    have ha : 20 * (n : ℝ) ≤ 11 * (L : ℝ) := by
      exact_mod_cast (show 20 * n ≤ 11 * L by omega)
    exact mul_le_mul_of_nonneg_right (by linarith only [ha]) hd
  -- Les deux termes logarithmiques ont des signes opposés dans le test.
  have hlogx : log (1 + t^n) ≤ t^n := by
    simpa using log_le_sub_one_of_pos (show 0 < 1 + t^n by positivity)
  have hlogd : (40/41 : ℝ) * (v^n - t^n) ≤ log (1 + v^n) - log (1 + t^n) := by
    have h := log_le_sub_one_of_pos (show 0 < (1 + t^n) / (1 + v^n) by positivity)
    rw [log_div (by positivity) (by positivity)] at h
    have hr : (1 + t^n) / (1 + v^n) ≤ 1 - (40/41 : ℝ) * (v^n - t^n) := by
      rw [div_le_iff₀ (by positivity : 0 < 1 + v^n)]
      linarith only [mul_le_mul_of_nonneg_right hy hd]
    linarith only [h, hr]
  have hlogL : log (1 + v^L) - log (1 + t^(L+1)) ≤ v^L - t^(L+1) := by
    have hm : t^(L+1) ≤ v^L :=
      (pow_le_pow_of_le_one ht (htv.trans hv) (show L ≤ L+1 by omega)).trans
        (pow_le_pow_left₀ ht htv L)
    rw [← log_div (by positivity) (by positivity)]
    refine (log_le_sub_one_of_pos (by positivity)).trans ?_
    rw [sub_le_iff_le_add, div_le_iff₀ (by positivity : 0 < 1 + t^(L+1))]
    linarith only [mul_nonneg (sub_nonneg.mpr hm) (pow_nonneg ht (L+1))]
  have herr : (n : ℝ) * (t^L - t^(L+1)) ≤ 4 / 25 * t^n := by
    calc
      _ = n * (1-t) * t^j * t^n := by rw [pow_succ, hL, pow_add]; ring
      _ ≤ 4 / 25 * t^n := mul_le_mul_of_nonneg_right hb.1 hx
  apply (log_le_log_iff (by positivity) (by positivity)).mp
  rw [log_mul (by positivity) (by positivity), log_mul (by positivity) (by positivity),
    log_pow, log_pow, log_pow, log_pow, Nat.cast_add, Nat.cast_one]
  linarith only [hx, hd1, hd2, hlogx, herr, mul_le_mul_of_nonneg_left hlogL hn0,
    mul_le_mul_of_nonneg_left hb.2 hn0, mul_le_mul_of_nonneg_left hlogd hL0.le]

end AxePair


noncomputable section
namespace AxePair

def long (L : ℕ) := L - L / 2
def facteur (L : ℕ) : ℝ := 1 + 27 / (10 * (L:ℝ) * ((L:ℝ)+1))

def Avance : Prop :=
  ∀ (L : ℕ), 10 ≤ L → ∀ t : ℝ, 0 ≤ t → t^L ≤ 1/8192 →
    let v := t * facteur L ^ 3
    v < 1 ∧ v ^ (L/2) ≤ 1/40 ∧
      (4096 * v^(L+1))^L ≤ (4096 * t^L)^(L+1)

theorem pas_infini {F R : Table} (h : Boite F R) (hA : Avance)
    {t : ℝ} {L : ℕ} (h10 : 10 ≤ L) (ht : 0 ≤ t)
    (htp : t^L ≤ 1/8192) (hb : Bon (F L L L) L (long L) t) :
    let v := t * facteur L ^ 3
    Bon (F (L+1) (L+1) (L+1)) (L+1) (long (L+1)) v ∧
      0 ≤ v ∧ (4096 * v^(L+1))^L ≤ (4096 * t^L)^(L+1) := by
  let u := facteur L
  let v := t*u^3
  have hu : 1 ≤ u := by unfold u facteur; exact le_add_of_nonneg_right (by positivity)
  have hu0 : 0 ≤ u := by linarith
  have h1 : t ≤ t*u := le_mul_of_one_le_right ht hu
  have h2 : t*u ≤ t*u^2 := by rw [pow_two, ← mul_assoc]; exact le_mul_of_one_le_right (by positivity) hu
  have h3 : t*u^2 ≤ v := by
    unfold v
    rw [show u^3 = u^2 * u by ring, ← mul_assoc]
    exact le_mul_of_one_le_right (by positivity) hu
  obtain ⟨hv, hvj, hvp⟩ := hA L h10 t ht htp
  change v < 1 at hv
  change v ^ (L/2) ≤ 1/40 at hvj
  have he : L = long L + L/2 := by unfold long; omega
  have hj : L/2 ≤ long L := by unfold long; omega
  have hn : long L ≤ L/2 + 1 := by unfold long; omega
  have etape (x y : ℝ) (hx : 0 ≤ x) (hxy : x ≤ y) (hy : y ≤ v) (e : y=x*u) :
      (1+x^(long L))^(L+1)*(1+y^L)^(long L) ≤ (1+y^(long L))^L*(1+x^(L+1))^(long L) := by
    have hy1 := hy.trans hv.le
    have hyj := (pow_le_pow_left₀ (hx.trans hxy) hy (L/2)).trans hvj
    exact avalC hx hxy hy1 hyj he hj hn h10 e (avalB hx hxy hy1 hyj he hj hn h10)
  have h12 := h1.trans h2
  have h23 := h2.trans h3
  have h123 := h1.trans h23
  refine ⟨?_, ht.trans h123, hvp⟩
  exact quatre_axes h (show 1 ≤ long L by unfold long; omega) (by unfold long; omega)
    (Nat.le_succ L) (show long L ≤ long (L+1) by unfold long; omega) (by unfold long; omega)
    ht (ht.trans h1) (ht.trans h12) (ht.trans h123)
    (h123.trans_lt hv) (h23.trans_lt hv) (h3.trans_lt hv) hv hb
    (etape t (t*u) ht h1 h23 rfl)
    (etape (t*u) (t*u^2) (ht.trans h1) h2 h3 (by ring))
    (etape (t*u^2) v (ht.trans h12) h3 le_rfl (by unfold v; ring))

theorem enlever {a b : ℝ} (hb : 0 ≤ b) {L : ℕ} (hL : 1 ≤ L) (h : a^L ≤ b^L) : a ≤ b := by
  by_contra! hbad
  exact (pow_lt_pow_left₀ hbad hb (by omega : L ≠ 0)).not_ge h

theorem invariant {L M : ℕ} (hM : 10 ≤ M) (hL : M ≤ L) {σ t : ℝ} (hs : 0 ≤ σ)
    (hs1 : σ ≤ 1/2) (ht : 0 ≤ t) (hx : (4096*t^L)^M ≤ σ^L) :
    t^L ≤ 1/8192 ∧ t < 1 ∧ t^M ≤ σ := by
  have hLe : σ^L ≤ (1/2:ℝ)^M := (pow_le_pow_left₀ hs hs1 _).trans
    (pow_le_pow_of_le_one (by norm_num) (by norm_num) hL)
  have h1 := enlever (by norm_num : (0:ℝ) ≤ 1/2) (by omega : 1 ≤ M) (hx.trans hLe)
  have he : t^L ≤ 1/8192 := by linarith
  have he' : t < 1 := by
    by_contra! hb
    linarith [one_le_pow₀ (n:=L) hb]
  refine ⟨he, he', enlever hs (by omega : 1 ≤ L) ?_⟩
  rw [← pow_mul, Nat.mul_comm, pow_mul]
  exact (pow_le_pow_left₀ (by positivity)
    (le_mul_of_one_le_left (pow_nonneg ht L) (show (1:ℝ) ≤ 4096 by norm_num)) M).trans hx

theorem perpetuer {F R : Table} (h : Boite F R) (hA : Avance)
    {M : ℕ} (hM : 10 ≤ M) {t σ : ℝ} (ht : 0 ≤ t) (hs : 0 ≤ σ) (hs1 : σ ≤ 1/2)
    (h0 : 4096*t^M ≤ σ) (hinit : Bon (F M M M) M (long M) t)
    (L : ℕ) (hL : M ≤ L) : Controle R L M σ := by
  have e : ∃ v : ℝ, 0 ≤ v ∧ (4096*v^L)^M ≤ σ^L ∧ Bon (F L L L) L (long L) v := by
    induction L, hL using Nat.le_induction with
    | base => exact ⟨t, ht, pow_le_pow_left₀ (by positivity) h0 M, hinit⟩
    | succ K hK ih =>
      obtain ⟨x, hx, hi, hb⟩ := ih
      have hh := invariant hM hK hs hs1 hx hi
      obtain ⟨hn, hy, hv⟩ := pas_infini h hA (by omega) hx hh.1 hb
      refine ⟨_, hy, ?_, hn⟩
      apply enlever (pow_nonneg hs (K+1)) (by omega : 1 ≤ K)
      rw [← pow_mul, Nat.mul_comm M K, pow_mul]
      apply le_trans (pow_le_pow_left₀ (by positivity) hv M)
      rw [← pow_mul, Nat.mul_comm (K+1) M, pow_mul, ← pow_mul σ, Nat.mul_comm (K+1) K, pow_mul σ]
      exact pow_le_pow_left₀ (by positivity) hi _
  obtain ⟨v,hv,hi,hb⟩ := e
  have hh := invariant hM hL hs hs1 hv hi
  exact lecture h (by unfold long; omega : 1 ≤ long L) (by unfold long; omega)
    hv hh.2.1 hh.2.2 hb

end AxePair
end

end Module_Aval

-- ==== Part Etape ====
section Module_Etape
noncomputable section
namespace AxePair

/-- La borne transporte aussi les petites sections déjà traversées. -/
def Jalons (F R : Table) (L n : ℕ) (t : ℝ) : Prop :=
  Bon (F L L L) L n t ∧ ∀ N, 4 ≤ N → N < L → R N N N N ≤ t^N

theorem court {F R : Table} (h : Boite F R)
    {d t c e j n : ℕ} (hd : 0 < d) (he : 0 < e) (hj : 0 < j) (hce : c < e*j)
    (ht : t < d) (hn : 2 ≤ n) (hn4 : n ≤ 4) (hi : Depart d t c e j)
    (hQ : 2*F 4 4 4 2 - F 4 4 4 4 ≤ (c:ℝ) / e) :
    Jalons F R 4 n (ratio d t) := by
  exact ⟨start h hd he hj hce ht hn hn4 hi hQ, fun N h1 h2 => by omega⟩

theorem extension {F R : Table} (h : Boite F R) {L n j d t u v w : ℕ}
    (hn : 1 ≤ n) (hnL : n < L) (hj : n ≤ j) (hjL : j ≤ L)
    (ht : t < d) (hu : u < d) (hv : v < d) (hw : w < d) (htw : t ≤ w)
    (hx : Jalons F R L n (ratio d t))
    (h1 : Ligne d L (L+1) n t u) (h2 : Ligne d L (L+1) n u v) (h3 : Ligne d L (L+1) n v w) :
    Jalons F R (L+1) j (ratio d w) := by
  have hd : 0 < d := by omega
  have hp : 0 ≤ ratio d t := by unfold ratio; positivity
  have hl : ratio d t < 1 :=
    (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast ht)
  have he : ratio d t ≤ ratio d w :=
    div_le_div_of_nonneg_right (by exact_mod_cast htw) (Nat.cast_nonneg _)
  refine ⟨pas h hn hnL (Nat.le_succ L) hj hjL ht hu hv hw hx.1 h1 h2 h3, ?_⟩
  intro N h4 hN
  apply le_trans _ (pow_le_pow_left₀ hp he _)
  by_cases hn' : N < L
  · exact hx.2 N h4 hn'
  · have hNL : N = L := by omega
    subst N
    have p := h.courbe L L L
    exact croissance _ p.nn p.carre p.milieu hn hnL.le hp (inverse p hn hnL hp hl hx.1)

theorem constant_fin {d t B M : ℕ} (hd : 0 < d) (hB : 2 ≤ B)
    (hc : 4096 * B * t^M ≤ d^M) :
    4096*(ratio d t)^M ≤ 1/(B:ℝ) := by
  have hBp : 0 < B := by omega
  have he : (4096:ℝ)*B*t^M ≤ (d:ℝ)^M := by exact_mod_cast hc
  unfold ratio
  rw [div_pow]
  field_simp
  linarith

theorem total {F R : Table} (h : Boite F R) (hA : Avance)
    {M d t B : ℕ} (hd : 0 < d) (hM : 10 ≤ M) (hB : 2 ≤ B)
    (hi : 4096 * B * t^M ≤ d^M) (hx : Jalons F R M (long M) (ratio d t))
    (N : ℕ) (hN : 4 ≤ N) : Controle R N M (1/(B:ℝ)) := by
  have ht : 0 ≤ ratio d t := by unfold ratio; positivity
  have hc := constant_fin hd hB hi
  by_cases hMN : M ≤ N
  · exact perpetuer h hA hM ht (by positivity)
      (one_div_le_one_div_of_le (by norm_num) (by exact_mod_cast hB)) hc hx.1 N hMN
  · exact ⟨_, ht, (le_mul_of_one_le_left (pow_nonneg ht M) (by norm_num : (1:ℝ) ≤ 4096)).trans hc,
      hx.2 N hN (by omega)⟩

end AxePair
end
end Module_Etape

-- ==== Part Lecture ====
section Module_Lecture
noncomputable section
namespace AxePair
open MeasureTheory Real ChaineHaar SeuilOptimal

/-- La longueur P de la section et le nombre N de pas sont maintenant indépendants. -/
noncomputable def transfertP (β : ℝ) (P : ℕ) (C : ℝ) (hC0 : 0 ≤ C)
    (hkb : ∀ x y, |Haar.noyauT β P P P x y| ≤ C) :
    Lp ℝ 2 (Haar.mesTranche P P P) →L[ℝ]
      Lp ℝ 2 (Haar.mesTranche P P P) :=
  MassGap.SlabKernelOperator.kernelCLM (Haar.noyauT β P P P) C
    (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β P P P)) hC0 hkb
    (Haar.mesTranche P P P) (Haar.mesTranche P P P)


def Section (β : ℝ) (P N : ℕ) (t : ℝ) : Prop :=
  ∃ n : ℕ, 1 ≤ n ∧ n < N ∧ Bon (fun j => Haar.FHaar β P P P (2*j)) N n t

def Retenu (β : ℝ) (P N M : ℕ) (σ : ℝ) : Prop :=
  ∃ t : ℝ, 0 ≤ t ∧ t < 1 ∧ t^M ≤ σ ∧ Section β P N t

theorem spectreP (σ : ℝ) (hσ : 0 ≤ σ) (β : ℝ)
    (P N M : ℕ) (hN : 4 ≤ N) (hc : Retenu β P N M σ) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β P P P x y| ≤ C)
      (φ : (BoiteWilson.Lien3 P P P → unitary (Quaternion ℝ)) → ℝ)
      (c t : ℝ),
      Noyau.EstPropre (Haar.mesTranche P P P)
        (Haar.noyauT β P P P) φ c ∧
      |c| = ‖transfertP β P C hC0 hkb‖ ∧
      0 ≤ t ∧ t^M ≤ σ ∧
      ∀ f : Lp ℝ 2 (Haar.mesTranche P P P),
        ∫ y, φ y * (f : (BoiteWilson.Lien3 P P P → unitary (Quaternion ℝ)) → ℝ) y
            ∂(Haar.mesTranche P P P) = 0 →
          ‖((transfertP β P C hC0 hkb)^N) f‖^2 ≤
            t^N * ‖transfertP β P C hC0 hkb‖^(2*N) * ‖f‖^2 ∧
          (∀ lam : ℝ, f ≠ 0 → transfertP β P C hC0 hkb f = lam • f →
             |lam|^(2*M) ≤ σ * ‖transfertP β P C hC0 hkb‖^(2*M)) := by
  obtain ⟨t, ht, ht1, htM, n, hn, hnN, hbon⟩ := hc
  obtain ⟨R, p⟩ := Haar.profil_pair β P P P
  have htN : R N ≤ t^N := croissance _ p.nn p.carre p.milieu hn hnN.le ht
      (inverse p hn hnN ht ht1 hbon)
  have hk := Haar.noyauT_borne β P P P
  have hsym := Haar.noyauT_symm β P P P
  obtain ⟨C, hC0, hkb, φ, c, hφ, hnorm⟩ :=
    existe_estPropre_norme (Haar.mesTranche P P P)
      (Haar.noyauT_continu β P P P) hsym
      (Haar.noyauT_pos β P P P)
  let A := Noyau.cyc (Haar.mesTranche P P P)
      (Haar.noyauT β P P P)
  have hfa := faitsPairs_cyc_of_estPropre (Haar.mesTranche P P P) hk hsym hφ
  have hA : ∀ i : ℕ, 3 ≤ i → Haar.FHaar β P P P (2*i) = log (A (2*i)) :=
    fun i _ => congrArg log (Haar.ZHaar_cyc β P P P (2*i))
  have hr := Pair.repSeq3_of_faitsPairs (F:=fun _ _ _ d => Haar.FHaar β P P P d) (a:=N) (b:=N) (c:=N) hfa hA
  have hexc : A (2*N) / |c|^(2*N) - 1 ≤ t^N :=
    le_trans (compatibilite p _ hr.1 hr.2.1 hr.2.2.2 N (by omega)) htN
  have hnorm' : |c| = ‖transfertP β P C hC0 hkb‖ := hnorm
  refine ⟨C, hC0, hkb, φ, c, t, hφ, hnorm', ht, htM, fun f hf => ?_⟩
  have hb : ‖((transfertP β P C hC0 hkb)^N) f‖^2 ≤
            t^N * ‖transfertP β P C hC0 hkb‖^(2*N) * ‖f‖^2 := by
    rw [← hnorm']
    exact borne_operateur_orthogonal (Haar.mesTranche P P P) hk hsym
      (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β P P P)) hC0 hkb hφ
      (show 1 ≤ N by omega) hexc f hf
  refine ⟨hb, fun lam hf0 hfl => ?_⟩
  exact puissance hσ (abs_nonneg _) (norm_nonneg _) ht (by omega : 1 ≤ N) htM
    (valeur_propre_le_of_borne (transfertP β P C hC0 hkb) hf0 hfl hb)


end AxePair
end
end Module_Lecture

-- ==== Part Base ====
section Module_Base

noncomputable section
namespace AxeEntier
open Real

/-- Une comparaison entre entiers remplace l'évaluation de logarithmes arrondis. -/
def Ligne (d L m n t u : ℕ) : Prop :=
  (d^n+t^n)^m * (d^L+u^L)^n ≤ (d^n+u^n)^L * (d^m+t^m)^n

def ratio (d t : ℕ) : ℝ := (t:ℝ) / d

theorem norm_ligne {d L m n t u : ℕ} (hd : 0 < d) (h : Ligne d L m n t u) :
    (1+ratio d t^n)^m * (1+ratio d u^L)^n ≤
    (1+ratio d u^n)^L * (1+ratio d t^m)^n := by
  have he (k x : ℕ) : 1+ratio d x^k = ((d^k+x^k : ℕ):ℝ) / (d:ℝ)^k := by
    unfold ratio
    push_cast
    rw [div_pow, add_div, div_self (by positivity)]
  have heq : (((d:ℝ)^n)^m) * (((d:ℝ)^L)^n) =
      (((d:ℝ)^n)^L) * (((d:ℝ)^m)^n) := by
    simp only [← pow_mul, Nat.mul_comm n m, Nat.mul_comm n L, mul_comm]
  rw [he, he, he, he, div_pow, div_pow, div_pow, div_pow, div_mul_div_comm,
      div_mul_div_comm, heq]
  apply div_le_div_of_nonneg_right _ (by positivity)
  unfold Ligne at h
  exact_mod_cast h

/-- Critère de départ pour la pureté, avec q = c/e. -/
def Depart (d t c e j : ℕ) : Prop :=
  (d^8+t^8) * (e*j)^j ≤ (d^4+t^4)^2 * (e*j-c)^j

theorem norme_depart {d t c e j : ℕ} (hd : 0 < d) (he : 0 < e) (hj : 0 < j) (hce : c < e*j)
    (h : Depart d t c e j) :
    ((c:ℝ)/e) ≤ 2*log (1+ratio d t ^ 4) - log (1+ratio d t ^ 8) := by
  have hp : (0:ℝ) < 1+ratio d t ^ 8 := by unfold ratio; positivity
  have hq : (0:ℝ) < 1+ratio d t ^ 4 := by unfold ratio; positivity
  have h0 : (0:ℝ) < (e:ℝ)*j := by positivity
  have h1 : (c:ℝ) < (e:ℝ)*j := by exact_mod_cast hce
  have h2 : (1+ratio d t ^ 8) * ((e:ℝ)*j)^j ≤
      (1+ratio d t ^ 4)^2 * ((e:ℝ)*j-c)^j := by
    unfold Depart at h
    have hu : ((d:ℝ)^8 + (t:ℝ)^8) * ((e:ℝ)*j)^j ≤
        ((d:ℝ)^4 + (t:ℝ)^4)^2 * ((e:ℝ)*j-c)^j := by
      have hh := Nat.cast_le (α := ℝ) |>.mpr h
      push_cast [Nat.cast_sub hce.le] at hh
      exact hh
    unfold ratio
    field_simp
    linarith
  have h3 : 1+ratio d t ^ 8 ≤ (1+ratio d t ^ 4)^2 * exp (-((c:ℝ)/e)) := by
    have hz : ((e:ℝ)*j-c)/((e:ℝ)*j) ≤ exp (-((c:ℝ)/e)/(j:ℝ)) := by
      rw [show ((e:ℝ)*j-c)/((e:ℝ)*j) = -((c:ℝ)/e)/(j:ℝ) + 1 by field_simp; ring]
      exact add_one_le_exp _
    have hv := pow_le_pow_left₀ (div_nonneg (sub_nonneg.mpr h1.le) h0.le) hz j
    rw [← Real.exp_nat_mul, show (j:ℝ) * (-((c:ℝ)/e)/(j:ℝ)) = -((c:ℝ)/e) by field_simp,
        div_pow] at hv
    refine le_trans ?_ (mul_le_mul_of_nonneg_left hv (sq_nonneg _))
    rw [← mul_div_assoc, le_div_iff₀ (by positivity)]
    exact h2
  have hr := Real.log_le_log hp h3
  rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_exp] at hr
  norm_num at hr
  linarith

end AxeEntier
end
noncomputable section
namespace AxeEntier

abbrev Table := ℕ → ℕ → ℕ → ℕ → ℝ
structure Profil (F : ℕ → ℝ) (R : ℕ → ℝ) : Prop where
  nn : ∀ i, 2 ≤ i → 0 ≤ R i
  mono : ∀ i j, 2 ≤ i → i ≤ j → R j ≤ R i
  carre : ∀ i, 2 ≤ i → R (2*i) ≤ (R i)^2
  milieu : ∀ i j k, 2 ≤ i → 2 ≤ j → 2 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j
  forme : ∃ a : ℝ, ∀ i, 2 ≤ i → F i = (i:ℝ) * a + Real.log (1 + R i)

structure Boite (F : Table) (R : Table) : Prop where
  courbe : ∀ a b c, Profil (F a b c) (R a b c)
  perm : ∀ a b c d, F a b c d = F b c a d
  derniere : ∀ a b c d, F a b c d = F a b d c

end AxeEntier
end


namespace AxeEntier

/-- Le contrôle au temps n s'étend à tout temps ultérieur.
Une violation au successeur se propagerait au double, même si t est nul. -/
theorem croissance (R : ℕ → ℝ) (h0 : ∀ i, 2 ≤ i → 0 ≤ R i)
    (h2 : ∀ i, 2 ≤ i → R (2*i) ≤ (R i)^2)
    (hm : ∀ i j k, 2 ≤ i → 2 ≤ j → 2 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    {n m : ℕ} (hn : 2 ≤ n) (hnm : n ≤ m) {t : ℝ} (ht : 0 ≤ t)
    (hx : R n ≤ t^n) : R m ≤ t^m := by
  induction m, hnm using Nat.le_induction with
  | base => exact hx
  | succ m hnm ih =>
    have hm1 : 2 ≤ m := hn.trans hnm
    by_contra! hbad
    have suite (j : ℕ) (hj : m ≤ j) :
        t^(j+1) < R (j+1) ∧ R j * t < R (j+1) := by
      induction j, hj using Nat.le_induction with
      | base =>
        refine ⟨hbad, (mul_le_mul_of_nonneg_right ih ht).trans_lt ?_⟩
        rwa [← pow_succ]
      | succ j hj hprev =>
        have hj1 : 2 ≤ j := hm1.trans hj
        have hp : 0 < R (j+1) := (pow_nonneg ht _).trans_lt hprev.1
        have hnext : R (j+1) * t < R (j+1+1) := by
          apply lt_of_mul_lt_mul_left _ (h0 j hj1)
          calc
            R j * (R (j+1) * t) = (R j * t) * R (j+1) := by ring
            _ < R (j+1)^2 := by rw [pow_two]; exact mul_lt_mul_of_pos_right hprev.2 hp
            _ ≤ R j * R (j+1+1) := hm j (j+1+1) (j+1) hj1 (by omega) (by omega) (by omega)
        refine ⟨?_, hnext⟩
        rw [pow_succ]
        exact (mul_le_mul_of_nonneg_right hprev.1.le ht).trans_lt hnext
    have hfin := (suite (2*m-1) (by omega)).1
    rw [Nat.sub_add_cancel (by omega : 1 ≤ 2*m)] at hfin
    apply hfin.not_ge
    refine (h2 m hm1).trans ?_
    rw [Nat.mul_comm 2 m, pow_mul]
    exact pow_le_pow_left₀ (h0 m hm1) ih 2

end AxeEntier



namespace AxeEntier

theorem variation {n L : ℕ} (hn : 0 < n) (hnL : n < L) {x y : ℝ} (hx : 0 ≤ x) (hxy : x < y) (hy : y ≤ 1) : (L : ℝ) * Real.log (1 + x^n) - (n : ℝ) * Real.log (1 + x^L) < (L : ℝ) * Real.log (1 + y^n) - (n : ℝ) * Real.log (1 + y^L) := by
  let f (z : ℝ) := (L : ℝ) * Real.log (1 + z^n) - (n : ℝ) * Real.log (1 + z^L)
  have d (k : ℕ) {z : ℝ} (hz : 0 ≤ z) :
      HasDerivAt (fun w : ℝ => Real.log (1+w^k))
        ((k : ℝ)*z^(k-1)/(1+z^k)) z :=
    ((hasDerivAt_pow k z).const_add (1:ℝ)).log (by dsimp; positivity)
  have df (z : ℝ) (hz : 0 ≤ z) :
      HasDerivAt f ((L : ℝ)*((n : ℝ)*z^(n-1)/(1+z^n)) -
        (n : ℝ)*((L : ℝ)*z^(L-1)/(1+z^L))) z :=
    ((d n hz).const_mul (L : ℝ)).sub ((d L hz).const_mul (n : ℝ))
  have mono : StrictMonoOn f (Set.Icc (0 : ℝ) 1) := by
    refine strictMonoOn_of_deriv_pos (convex_Icc 0 1)
      (fun z hz => (df z hz.1).continuousAt.continuousWithinAt) ?_
    intro z hz
    rw [interior_Icc] at hz
    obtain ⟨hz0,hz1⟩ := hz
    have dlt : z^(L-1) < z^(n-1) := by
      have h := pow_lt_one₀ hz0.le hz1 (show L-n ≠ 0 by omega)
      rw [show L-1 = (n-1)+(L-n) by omega,pow_add]
      exact mul_lt_of_lt_one_right (pow_pos hz0 _) h
    have same : z^(L-1)*z^n = z^(n-1)*z^L := by
      rw [← pow_add, ← pow_add,show L-1+n = n-1+L by omega]
    have cmp : z^(L-1)/(1+z^L) < z^(n-1)/(1+z^n) := by
      apply (div_lt_div_iff₀ (by positivity) (by positivity)).mpr
      linarith only [dlt,same]
    have co : 0 < (L : ℝ)*(n : ℝ) := by
      have hL : 0 < L := hn.trans hnL
      positivity
    rw [(df z hz0.le).deriv]
    apply sub_pos.mpr
    simpa only [← mul_div_assoc, mul_assoc, mul_comm, mul_left_comm] using mul_lt_mul_of_pos_left cmp co
  exact mono ⟨hx,hxy.le.trans hy⟩ ⟨hx.trans hxy.le,hy⟩ hxy

end AxeEntier

noncomputable section
namespace AxeEntier

open Real

/-- Une seule longueur contrôlée suffit pour majorer un moment résiduel.
    Le terme à la longue durée reste au dénominateur. -/
theorem inverse {f r : ℕ → ℝ} (h : Profil f r)
    {n L : ℕ} (hn : 2 ≤ n) (hnL : n < L)
    {v : ℝ} (hv : 0 ≤ v) (hv1 : v < 1)
    (hc : (L:ℝ) * f n - (n:ℝ) * f L ≤
          (L:ℝ) * log (1+v^n) - (n:ℝ) * log (1+v^L)) :
    r n ≤ v^n := by
  obtain ⟨a, ha⟩ := h.forme
  rw [ha n hn, ha L (by omega)] at hc
  have hb : (L:ℝ) * log (1+r n) - (n:ℝ) * log (1+r L) ≤
          (L:ℝ) * log (1+v^n) - (n:ℝ) * log (1+v^L) := by linarith
  have hrL := h.nn L (by omega : 2 ≤ L)
  have hrn := h.nn n hn
  have h1 : r n ≤ 1 := by
    by_contra! hbig
    have hvr := variation (by omega) hnL hv hv1 le_rfl
    simp only [one_pow] at hvr
    have hlo := Real.log_le_log (show (0:ℝ) < 1+1 by norm_num)
      (show (1:ℝ)+1 ≤ 1+r n by linarith)
    have hhi := Real.log_le_log (show (0:ℝ) < 1 + r L by positivity)
      (add_le_add_right (h.mono n L hn hnL.le) 1)
    have hLn : (0:ℝ) ≤ L - (n:ℝ) := sub_nonneg.mpr (by exact_mod_cast hnL.le)
    linarith [mul_le_mul_of_nonneg_left hlo hLn,
              mul_le_mul_of_nonneg_left hhi (Nat.cast_nonneg (α:=ℝ) n)]
  have he : r n ∈ Set.Icc ((0:ℝ)^n) ((1:ℝ)^n) := by
    simpa [Set.mem_Icc, show n ≠ 0 by omega] using And.intro hrn h1
  obtain ⟨w, hw, hw'⟩ := intermediate_value_Icc (show (0:ℝ) ≤ 1 by norm_num)
    (show ContinuousOn (fun z : ℝ => z^n) (Set.Icc 0 1) by fun_prop) he
  change w^n = r n at hw'
  have hu := croissance r h.nn h.carre h.milieu hn hnL.le hw.1 hw'.ge
  have hu' := Real.log_le_log (show 0 < 1 + r L by positivity)
    (show 1 + r L ≤ 1 + w^L by linarith)
  by_contra! hbad
  have hvw : v < w := by
    by_contra! hcontra
    exact hbad.not_ge (hw' ▸ pow_le_pow_left₀ hw.1 hcontra n)
  have hvr := variation (by omega) hnL hv hvw hw.2
  rw [hw'] at hvr
  linarith [mul_le_mul_of_nonneg_left hu' (Nat.cast_nonneg (α:=ℝ) n)]

/-- Le prix par unité de longueur décroît. -/
theorem ordonne {f r : ℕ → ℝ} (h : Profil f r)
    {L m : ℕ} (hL : 2 ≤ L) (hLm : L ≤ m) :
    (L:ℝ) * f m ≤ (m:ℝ) * f L := by
  obtain ⟨a, ha⟩ := h.forme
  rw [ha L hL, ha m (le_trans hL hLm)]
  have h0 := h.nn m (le_trans hL hLm)
  have hlog := Real.log_le_log (show (0:ℝ) < 1+r m by positivity)
    (show 1+r m ≤ 1+r L by linarith [h.mono L m hL hLm])
  have ha0 := Real.log_nonneg (show (1:ℝ) ≤ 1 + r m by linarith)
  linarith [mul_le_mul_of_nonneg_left hlog (Nat.cast_nonneg (α:=ℝ) m),
            mul_le_mul_of_nonneg_right (show (L:ℝ) ≤ m by exact_mod_cast hLm) ha0]

/-- Noter les trois axes spatiaux dans un ordre cyclique.
La dernière position physique désigne la direction du temps. -/
theorem changer {F R : Table} (h : Boite F R) (b c : ℕ)
    {n L m : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hLm : L ≤ m)
    {t v : ℝ} (ht : 0 ≤ t) (hv : 0 ≤ v) (hv1 : v < 1)
    (hx : R L b c n ≤ t^n)
    (htest : (1+t^n)^m * (1+v^L)^n ≤ (1+v^n)^L) :
    R b c m n ≤ v^n := by
  have hL : 2 ≤ L := by omega
  have htr := ordonne (h.courbe b c n) hL hLm
  rw [← h.derniere b c m n, ← h.derniere b c L n, ← h.perm L b c n] at htr
  apply inverse (h.courbe b c m) hn hnL hv hv1
  rw [h.derniere b c m L, ← h.perm L b c m]
  have hlog := Real.log_le_log (show (0:ℝ) < (1+t^n)^m * (1+v^L)^n by positivity) htest
  rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_pow, Real.log_pow] at hlog
  obtain ⟨a,ha⟩ := (h.courbe L b c).forme
  have hm : 2 ≤ m := by omega
  rw [ha n hn] at htr
  rw [ha m hm]
  have hp := (h.courbe L b c).nn n hn
  have he := Real.log_le_log (show 0 < 1+R L b c n by positivity)
    (show 1 + R L b c n ≤ 1 + t^n by linarith)
  have hq := Real.log_nonneg (show 1 ≤ 1 + R L b c m by linarith [(h.courbe L b c).nn m hm])
  linarith [mul_le_mul_of_nonneg_left he (Nat.cast_nonneg (α:=ℝ) m),
            mul_nonneg (Nat.cast_nonneg (α:=ℝ) n) hq]

theorem trois_axes {F R : Table} (h : Boite F R)
    {n L m j : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hLm : L ≤ m) (hj : n ≤ j)
    {t u v w : ℝ} (ht : 0 ≤ t) (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w)
    (hu1 : u < 1) (hv1 : v < 1) (hw1 : w < 1)
    (hx : R L L L n ≤ t^n)
    (htu : (1+t^n)^m * (1+u^L)^n ≤ (1+u^n)^L)
    (huv : (1+u^n)^m * (1+v^L)^n ≤ (1+v^n)^L)
    (hvw : (1+v^n)^m * (1+w^L)^n ≤ (1+w^n)^L) :
    R m m m j ≤ w^j := by
  have ha := changer h L L hn hnL hLm ht hu hu1 hx htu
  have hb := changer h L m hn hnL hLm hu hv hv1 ha huv
  have hc := changer h m m hn hnL hLm hv hw hw1 hb hvw
  have p := h.courbe m m m
  exact croissance _ p.nn p.carre p.milieu hn hj hw hc

end AxeEntier
end


namespace AxeEntier

private theorem wdec {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a ≤ 1) :
    Antitone (fun i : ℕ => a^i + b^i - 1) := by
  intro i j hij
  exact sub_le_sub (add_le_add
    (pow_le_pow_of_le_one (hb.trans hba) ha hij)
    (pow_le_pow_of_le_one hb (hba.trans ha) hij)) le_rfl

private theorem wconc {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a ≤ 1)
    (i : ℕ) :
    (a^i + b^i - 1) * (a^(i+2) + b^(i+2) - 1) ≤ (a^(i+1) + b^(i+1) - 1)^2 := by
  have ha0 := hb.trans hba
  have hs : (a*b)^i * (a-b)^2 ≤ b^i * (1-b)^2 := by
    exact mul_le_mul
      (pow_le_pow_left₀ (mul_nonneg ha0 hb) (mul_le_of_le_one_left hb ha) i)
      (pow_le_pow_left₀ (sub_nonneg.mpr hba) (sub_le_sub ha le_rfl) 2)
      (sq_nonneg _) (pow_nonneg hb i)
  apply sub_nonneg.mp
  calc
    _ = a^i * (1-a)^2 + (b^i * (1-b)^2 - (a*b)^i * (a-b)^2) := by
      rw [mul_pow, pow_add, pow_add, pow_add, pow_add]
      ring
    _ ≥ 0 := add_nonneg (mul_nonneg (pow_nonneg ha0 i) (sq_nonneg _)) (sub_nonneg.mpr hs)

/-- Comparaison de trois valeurs successives de deux suites. -/
private theorem propage {x y z u v w : ℝ}
    (hy : 0 < y) (hz : 0 ≤ z) (hv : 0 < v) (hw : 0 ≤ w)
    (hc : y^2 ≤ x*z) (hd : u*w ≤ v^2) (hp : x*v ≤ y*u) :
    y*w ≤ z*v := by
  have h : y*v ≤ u*z := by
    apply le_of_mul_le_mul_left _ hy
    calc
      y*(y*v) = y^2*v := by ring
      _ ≤ (x*z)*v := mul_le_mul_of_nonneg_right hc hv.le
      _ = (x*v)*z := by ring
      _ ≤ (y*u)*z := mul_le_mul_of_nonneg_right hp hz
      _ = y*(u*z) := by ring
  apply le_of_mul_le_mul_left _ hv
  calc
    v*(y*w) = (y*v)*w := by ring
    _ ≤ (u*z)*w := mul_le_mul_of_nonneg_right h hw
    _ = (u*w)*z := by ring
    _ ≤ v^2*z := mul_le_mul_of_nonneg_right hd hz
    _ = v*(z*v) := by ring

/-- Une violation stricte se propage même si la suite de comparaison s'annule. -/
private theorem depasse {x y z u v w : ℝ}
    (hx : 0 ≤ x) (hz : 0 ≤ z) (hw : 0 ≤ w) (hwv : w ≤ v)
    (hc : y^2 ≤ x*z) (hd : u*w ≤ v^2) (hp : x*v ≤ y*u) (hstrict : v < y) :
    y*w ≤ z*v ∧ w < z := by
  have hv := hw.trans hwv
  have hy := hv.trans_lt hstrict
  rcases hw.eq_or_lt with he | hw'
  · have hz' : 0 < z := by
      apply lt_of_mul_lt_mul_left _ hx
      rw [mul_zero]
      exact (sq_pos_of_pos hy).trans_le hc
    rw [← he, mul_zero]
    exact ⟨mul_nonneg hz hv, hz'⟩
  · have hv' := hw'.trans_le hwv
    have h := propage hy hz hv' hw hc hd hp
    refine ⟨h, lt_of_mul_lt_mul_right ?_ hv⟩
    rw [mul_comm w]
    exact (mul_lt_mul_of_pos_right hstrict hw').trans_le h

private theorem interieur (R W : ℕ → ℝ) (h0 : ∀ i, 2 ≤ i → 0 ≤ R i)
    (hm : ∀ i j k, 2 ≤ i → 2 ≤ j → 2 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    (hd : Antitone W) (hc : ∀ i, W i * W (i+2) ≤ (W (i+1))^2)
    {n L : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hx : R n ≤ W n) (he : R L = W L)
    {r : ℕ} (hnr : n ≤ r) (hrL : r ≤ L) : R r ≤ W r := by
  have hw (i : ℕ) (hi : i ≤ L) : 0 ≤ W i :=
    (h0 L (hn.trans hnL.le)).trans (he.le.trans (hd hi))
  revert hrL
  induction r, hnr using Nat.le_induction with
  | base => exact fun _ => hx
  | succ r hnr ih =>
    intro hrL
    by_contra! hbad
    have suite (j : ℕ) (hj : r ≤ j) :
        j+1 ≤ L → R j * W (j+1) ≤ R (j+1) * W j ∧ W (j+1) < R (j+1) := by
      induction j, hj using Nat.le_induction with
      | base =>
        intro h
        refine ⟨?_, hbad⟩
        calc
          R r * W (r+1) ≤ W r * R (r+1) :=
            mul_le_mul (ih (by omega)) hbad.le (hw _ h) (hw _ (by omega))
          _ = R (r+1) * W r := mul_comm _ _
      | succ j hj prev =>
        intro h
        have hp := prev (by omega)
        exact depasse (h0 j (by omega)) (h0 (j+2) (by omega)) (hw (j+2) h)
          (hd (by omega)) (hm j (j+2) (j+1) (by omega) (by omega) (by omega) (by omega))
          (hc j) hp.1 hp.2
    have hf := (suite (L-1) (by omega) (by omega)).2
    rw [Nat.sub_add_cancel (by omega : 1 ≤ L), he] at hf
    exact (lt_irrefl _) hf

private theorem exterieur (R W : ℕ → ℝ) (h0 : ∀ i, 2 ≤ i → 0 ≤ R i)
    (hm : ∀ i j k, 2 ≤ i → 2 ≤ j → 2 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    (hd : Antitone W) (hc : ∀ i, W i * W (i+2) ≤ (W (i+1))^2)
    {n L : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hx : R n ≤ W n) (he : R L = W L)
    {r : ℕ} (hLr : L ≤ r) : W r ≤ R r := by
  rcases le_or_gt (W r) 0 with h | h
  · exact h.trans (h0 r (by omega))
  have hw (i : ℕ) (hi : i ≤ r) : 0 < W i := h.trans_le (hd hi)
  have suite (j : ℕ) (hj : L - 1 ≤ j) :
      j+1 ≤ r → R j * W (j+1) ≤ R (j+1) * W j ∧ W (j+1) ≤ R (j+1) := by
    induction j, hj using Nat.le_induction with
    | base =>
      intro _
      have hp := interieur R W h0 hm hd hc hn hnL hx he (r := L-1) (by omega) (by omega)
      rw [Nat.sub_add_cancel (by omega : 1 ≤ L), he, mul_comm (W L)]
      exact ⟨mul_le_mul_of_nonneg_right hp (hw _ hLr).le, le_rfl⟩
    | succ j hj prev =>
      intro hjr
      have hp := prev (by omega)
      have hv := hw (j+1) (by omega)
      have hw' := hw (j+2) hjr
      have hz := propage (hv.trans_le hp.2) (h0 (j+2) (by omega)) hv hw'.le
        (hm j (j+2) (j+1) (by omega) (by omega) (by omega) (by omega)) (hc j) hp.1
      refine ⟨hz, le_of_mul_le_mul_right ?_ hv⟩
      rw [mul_comm (W (j+1+1))]
      exact (mul_le_mul_of_nonneg_right hp.2 hw'.le).trans hz
  have hf := (suite (r-1) (by omega) (by omega)).2
  rwa [Nat.sub_add_cancel (by omega : 1 ≤ r)] at hf

/-- Entre les deux indices, le résidu reste sous le profil à deux puissances. -/
theorem secante_interieure (R : ℕ → ℝ) (h0 : ∀ i, 2 ≤ i → 0 ≤ R i)
    (hm : ∀ i j k, 2 ≤ i → 2 ≤ j → 2 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a ≤ 1)
    {n L : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hx : R n ≤ a^n + b^n - 1)
    (he : R L = a^L + b^L - 1) {r : ℕ} (hnr : n ≤ r) (hrL : r ≤ L) :
    R r ≤ a^r + b^r - 1 :=
  interieur R _ h0 hm (wdec hb hba ha) (wconc hb hba ha) hn hnL hx he hnr hrL

/-- Une fois l'indice de contact franchi, le sens de comparaison s'inverse. -/
theorem secante_exterieure (R : ℕ → ℝ) (h0 : ∀ i, 2 ≤ i → 0 ≤ R i)
    (hm : ∀ i j k, 2 ≤ i → 2 ≤ j → 2 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a ≤ 1)
    {n L : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hx : R n ≤ a^n + b^n - 1)
    (he : R L = a^L + b^L - 1) {r : ℕ} (hLr : L ≤ r) :
    a^r + b^r - 1 ≤ R r :=
  exterieur R _ h0 hm (wdec hb hba ha) (wconc hb hba ha) hn hnL hx he hLr

end AxeEntier


noncomputable section
namespace AxeEntier
open Real

def Bon (f : ℕ → ℝ) (L n : ℕ) (t : ℝ) : Prop :=
  (L:ℝ) * f n - (n:ℝ) * f L ≤ (L:ℝ) * log (1+t^n) - (n:ℝ) * log (1+t^L)

/-- On recale une suite à deux états sur la durée L avec la même valeur de la partition.
    Il suffit d'une inégalité de moments aux milieux. -/
theorem borne_croisee {f r : ℕ → ℝ} (p : Profil f r)
    {n L j m : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hnj : n ≤ j)
    (hjL : j ≤ L) (hLm : L ≤ m) {t : ℝ} (ht : 0 ≤ t) (ht1 : t < 1)
    (h : Bon f L n t) : Bon f m j t := by
  have hL : 2 ≤ L := by omega
  have hLp : (0:ℝ) < L := by positivity
  have hX := inverse p hn hnL ht ht1 h
  have hY := croissance r p.nn p.carre p.milieu hn hnL.le ht hX
  have h0 := p.nn L hL
  let d := (log (1+r L) - log (1+t^L)) / L
  let a := exp d
  have hd : d ≤ 0 := div_nonpos_of_nonpos_of_nonneg
    (sub_nonpos.mpr (Real.log_le_log (by positivity) (by linarith))) hLp.le
  have ha : a ≤ 1 := Real.exp_le_one_iff.mpr hd
  have ha0 : 0 < a := Real.exp_pos _
  have hb : 0 ≤ a * t := mul_nonneg ha0.le ht
  have hba : a * t ≤ a := by simpa using mul_le_mul_of_nonneg_left ht1.le ha0.le
  have hdef (k : ℕ) : log (a^k + (a*t)^k) = k*d + log (1+t^k) := by
    rw [mul_pow]
    rw [show a^k + a^k * t^k = a^k * (1+t^k) by ring,
        Real.log_mul (by positivity) (by positivity), Real.log_pow, show log a = d from Real.log_exp d]
  have hden : (L:ℝ)*d = log (1+r L) - log (1+t^L) := by
    unfold d
    field_simp
  have he : r L = a^L + (a*t)^L - 1 := by
    have e : log (1+r L) = log (a^L+(a*t)^L) := by rw [hdef L, hden]; ring
    have e' := Real.log_injOn_pos (show (0:ℝ) < 1+r L by positivity)
      (show (0:ℝ) < a^L+(a*t)^L by positivity) e
    linarith
  obtain ⟨c,hf⟩ := p.forme
  unfold Bon at h ⊢
  rw [hf n hn, hf L hL] at h
  have hx : r n ≤ a^n + (a*t)^n - 1 := by
    have hp := p.nn n hn
    have hv : log (1+r n) ≤ log (a^n+(a*t)^n) := by
      rw [hdef]
      apply le_of_mul_le_mul_left _ hLp
      linarith [congrArg (fun z : ℝ => n*z) hden]
    have hraw := (Real.log_le_log_iff (by positivity) (by positivity)).mp hv
    linarith
  have hu := secante_interieure r p.nn p.milieu hb hba ha hn hnL hx he hnj hjL
  have hv := secante_exterieure r p.nn p.milieu hb hba ha hn hnL hx he hLm
  have hj : 2 ≤ j := by omega
  have hm : 2 ≤ m := by omega
  have hrj := p.nn j hj
  have hrm := p.nn m hm
  have hju := Real.log_le_log (show (0:ℝ) < 1+r j by positivity)
    (show 1+r j ≤ a^j+(a*t)^j by linarith)
  have hmv := Real.log_le_log (show (0:ℝ) < a^m+(a*t)^m by positivity)
    (show a^m+(a*t)^m ≤ 1+r m by linarith)
  rw [hdef] at hju hmv
  rw [hf j hj, hf m hm]
  linarith [mul_le_mul_of_nonneg_left hju (Nat.cast_nonneg (α:=ℝ) m),
            mul_le_mul_of_nonneg_left hmv (Nat.cast_nonneg (α:=ℝ) j)]

theorem un_axe {F R : Table} (h : Boite F R) (b c : ℕ)
    {n L m : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hLm : L ≤ m)
    {t v : ℝ} (ht : 0 ≤ t) (ht1 : t < 1) (hv : 0 ≤ v)
    (hx : Bon (F L b c) L n t)
    (htest : (1+t^n)^m * (1+v^L)^n ≤ (1+v^n)^L * (1+t^m)^n) :
    Bon (F b c m) L n v := by
  have htr := ordonne (h.courbe b c n) (by omega : 2 ≤ L) hLm
  rw [← h.derniere b c m n, ← h.derniere b c L n, ← h.perm L b c n] at htr
  have hlog := Real.log_le_log (show (0:ℝ) < (1+t^n)^m * (1+v^L)^n by positivity) htest
  rw [Real.log_mul (by positivity) (by positivity), Real.log_mul (by positivity) (by positivity),
    Real.log_pow, Real.log_pow, Real.log_pow, Real.log_pow] at hlog
  have hh := borne_croisee (h.courbe L b c) hn hnL le_rfl hnL.le hLm ht ht1 hx
  unfold Bon at hh ⊢
  rw [h.derniere b c m L, ← h.perm L b c m]
  linarith

theorem quatre_axes {F R : Table} (h : Boite F R)
    {n L m j : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hLm : L ≤ m) (hj : n ≤ j) (hjL : j ≤ L)
    {t u v w : ℝ} (ht : 0 ≤ t) (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w)
    (ht1 : t < 1) (hu1 : u < 1) (hv1 : v < 1) (hw1 : w < 1)
    (hx : Bon (F L L L) L n t)
    (htu : (1+t^n)^m * (1+u^L)^n ≤ (1+u^n)^L * (1+t^m)^n)
    (huv : (1+u^n)^m * (1+v^L)^n ≤ (1+v^n)^L * (1+u^m)^n)
    (hvw : (1+v^n)^m * (1+w^L)^n ≤ (1+w^n)^L * (1+v^m)^n) :
    Bon (F m m m) m j w := by
  have h1 := un_axe h L L hn hnL hLm ht ht1 hu hx htu
  have h2 := un_axe h L m hn hnL hLm hu hu1 hv h1 huv
  have h3 := un_axe h m m hn hnL hLm hv hv1 hw h2 hvw
  exact borne_croisee (h.courbe m m m) hn hnL hj hjL hLm hw hw1 h3

end AxeEntier
end

noncomputable section
namespace AxeEntier
open Real

theorem start {F R : Table} (h : Boite F R)
    {d t c e j n : ℕ} (hd : 0 < d) (he : 0 < e) (hj : 0 < j) (hce : c < e*j)
    (ht : t < d) (hn : 4 ≤ n) (hn4 : n ≤ 8) (hi : Depart d t c e j)
    (hQ : 2*F 8 8 8 4 - F 8 8 8 8 ≤ (c:ℝ) / e) :
    Bon (F 8 8 8) 8 n (ratio d t) := by
  have ht0 : 0 ≤ ratio d t := by unfold ratio; positivity
  have ht1 : ratio d t < 1 := (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast ht)
  apply borne_croisee (h.courbe 8 8 8) (by decide : 2 ≤ 4) (by decide : 4 < 8)
    hn hn4 le_rfl ht0 ht1
  unfold Bon
  have hz := norme_depart hd he hj hce hi
  norm_num
  linarith

theorem pas {F R : Table} (h : Boite F R) {L n m j d t u v w : ℕ}
    (hn : 2 ≤ n) (hnL : n < L) (hLm : L ≤ m) (hj : n ≤ j) (hjL : j ≤ L)
    (ht : t < d) (hu : u < d) (hv : v < d) (hw : w < d)
    (hx : Bon (F L L L) L n (ratio d t))
    (h1 : Ligne d L m n t u) (h2 : Ligne d L m n u v) (h3 : Ligne d L m n v w) :
    Bon (F m m m) m j (ratio d w) := by
  have hd : 0 < d := by omega
  have hp (x : ℕ) : 0 ≤ ratio d x := by unfold ratio; positivity
  have hl (x : ℕ) (he : x < d) : ratio d x < 1 :=
    (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast he)
  exact quatre_axes h hn hnL hLm hj hjL (hp t) (hp u) (hp v) (hp w)
    (hl t ht) (hl u hu) (hl v hv) (hl w hw) hx
    (norm_ligne hd h1) (norm_ligne hd h2) (norm_ligne hd h3)

end AxeEntier
end
end Module_Base

-- ==== Part Paires ====
section Module_Paires

noncomputable section
namespace AxeEntier

/-- Trois milieux suffisent pour étendre les contrôles pairs à tout le profil. -/
theorem intercaler {R F : ℕ → ℝ} (hn : ∀ i, 2 ≤ i → 0 ≤ R i)
    (hm : ∀ i j k, 2 ≤ i → 2 ≤ j → 2 ≤ k → i + j = 2*k → R k ^ 2 ≤ R i * R j)
    (hdec : ∀ i, 1 ≤ i → R (2*(i+1)) ≤ R (2*i))
    (hcarre : ∀ i, 1 ≤ i → R (2*(2*i)) ≤ R (2*i)^2)
    (hf : ∃ a : ℝ, ∀ i, 2 ≤ i → F i = (i:ℝ) * a + Real.log (1 + R i)) :
    Profil F R := by
  have hp (i : ℕ) (hi : 1 ≤ i) : R (2*i+1) ≤ R (2*i) := by
    have hc := (hm (2*i) (2*(i+1)) (2*i+1) (by omega) (by omega) (by omega) (by omega)).trans
      (mul_le_mul_of_nonneg_left (hdec i hi) (hn _ (by omega)))
    have hh := hn (2*i) (by omega)
    rw [← sq] at hc
    exact le_of_sq_le_sq hc hh
  have hs (i : ℕ) (hi : 2 ≤ i) : R (i+1) ≤ R i := by
    by_cases he : i=2*(i/2)
    · have h := hp (i/2) (by omega)
      rw [← he] at h
      exact h
    · have h := hp (i/2+1) (by omega)
      rw [show 2*(i/2+1) = i+1 by omega] at h
      have hh := (hm i (i+1+1) (i+1) hi (by omega) (by omega) (by omega)).trans
        (mul_le_mul_of_nonneg_left h (hn _ hi))
      by_contra! hbad
      rw [sq] at hh
      exact (mul_lt_mul_of_pos_right hbad ((hn _ hi).trans_lt hbad)).not_ge hh
  refine ⟨hn, ?_, ?_, hm, hf⟩
  · intro i j hi hij
    induction j, hij using Nat.le_induction with
    | base => exact le_rfl
    | succ j hj ih => exact (hs j (by omega)).trans ih
  · intro i hi
    have h1 := hm i (3*i) (2*i) hi (by omega) (by omega) (by omega)
    have h2 := hm (2*i) (2*(2*i)) (3*i) (by omega) (by omega) (by omega) (by omega)
    have hi0 := hn i hi
    have h2i := hn (2*i) (by omega)
    have h3 := h2.trans (mul_le_mul_of_nonneg_left (hcarre i (by omega)) h2i)
    by_contra! hbad
    have h4 : 0 < R (2*i) := (sq_nonneg _).trans_lt hbad
    have hu := (pow_le_pow_left₀ (sq_nonneg _) h1 2)
    rw [mul_pow] at hu
    have hc := hu.trans (mul_le_mul_of_nonneg_left h3 (sq_nonneg _))
    exact ((mul_lt_mul_of_pos_right hbad (show 0 < R (2*i) * R (2*i)^2 by positivity)).not_ge
      (by convert hc using 1; ring))

end AxeEntier
end
end Module_Paires

end D4
