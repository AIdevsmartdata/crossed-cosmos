/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
Part of SmallBoxSU2D4.lean (doi of the deposit in NOTICE), put in the namespace `D4` and cut into modules; the proofs are unchanged.
-/
import Mathlib

namespace D4

-- ==== Part Socle ====
section Module_Socle

noncomputable section
namespace NuitAxeEntier

/- NOTE (tables and profiles). `Table` is the type of functions F(a,b,c,d) of four lengths; in the application F = log Z.
`Profil F R` says that F(i) = i·a + log(1 + R i) for i ≥ 2, where the excess R is nonnegative, non-increasing, log-convex
at midpoints and satisfies R(2i) ≤ R(i)². `Boite F R` says that this holds in the last direction for every section, and that
F is symmetric under permutations of the four lengths. For SU(2) with Haar measure, `ChaineHaar.Haar.boite_entiere` proves
that such an R exists for every β ≥ 0. -/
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

end NuitAxeEntier
end
noncomputable section
namespace NuitAxeEntier
open Real

/- NOTE. `Bon f L n t` compares f with the one-level model i ↦ log(1 + t^i): the quantity L·f(n) − n·f(L) is at most its value
for the model. -/
def Bon (f : ℕ → ℝ) (L n : ℕ) (t : ℝ) : Prop :=
  (L:ℝ) * f n - (n:ℝ) * f L ≤ (L:ℝ) * log (1+t^n) - (n:ℝ) * log (1+t^L)

end NuitAxeEntier
end
end Module_Socle

-- ==== Part Multiples ====
section Module_Multiples

noncomputable section
namespace NuitAxeEntier

/-- Une seule table originale est restreinte sur les quatre axes. -/
def multTable (s : ℕ) (F : Table) : Table :=
  fun a b c n => F (s*a) (s*b) (s*c) (s*n)

/-- Le résidu lu au multiple est celui de la table initiale. La pente change. -/
theorem Profil.multiples {f r : ℕ → ℝ} (h : Profil f r) {s : ℕ} (hs : 1 ≤ s) :
    Profil (fun i => f (s*i)) (fun i => r (s*i)) := by
  have dom (i : ℕ) (hi : 2 ≤ i) : 2 ≤ s*i :=
    (show 2 ≤ 1*i from by simpa using hi).trans (Nat.mul_le_mul_right _ hs)
  refine ⟨fun i hi => h.nn _ (dom i hi),
          fun i j hi hij => h.mono _ _ (dom i hi) (Nat.mul_le_mul_left _ hij), ?_, ?_, ?_⟩
  · intro i hi
    rw [show s*(2*i) = 2*(s*i) by ring]
    exact h.carre _ (dom i hi)
  · intro i j k hi hj hk hij
    apply h.milieu _ _ _ (dom i hi) (dom j hj) (dom k hk)
    rw [← Nat.mul_add, hij]
    ring
  · obtain ⟨a,ha⟩ := h.forme
    refine ⟨s*a, fun i hi => ?_⟩
    rw [ha (s*i) (dom i hi), Nat.cast_mul]
    ring

theorem Boite.multiples {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s) :
    Boite (multTable s F) (multTable s R) := by
  exact ⟨fun a b c => (h.courbe (s*a) (s*b) (s*c)).multiples hs,
         fun a b c t => h.perm (s*a) (s*b) (s*c) (s*t),
         fun a b c t => h.derniere (s*a) (s*b) (s*c) (s*t)⟩

/-- À la date fine s*n on utilise v. À la date restreinte n on utilise v^s. -/
theorem bon_multiple_iff {s : ℕ} (hs : 1 ≤ s) (f : ℕ → ℝ) (L n : ℕ) (v : ℝ) :
    Bon (fun i => f (s*i)) L n (v^s) ↔ Bon f (s*L) (s*n) v := by
  have hp : (0:ℝ) < s := by exact_mod_cast (show 0 < s from hs)
  unfold Bon
  rw [← pow_mul, ← pow_mul, Nat.cast_mul, Nat.cast_mul]
  simp only [mul_assoc, ← mul_sub]
  exact (mul_le_mul_iff_right₀ hp).symm

theorem bon_transfert {s : ℕ} (hs : 1 ≤ s) {f : ℕ → ℝ} {L n : ℕ} {v u : ℝ}
    (h : Bon (fun i => f (s*i)) L n u) (hv : v^s = u) :
    Bon f (s*L) (s*n) v := by
  apply (bon_multiple_iff hs f L n v).mp
  rwa [hv]

end NuitAxeEntier

end
end Module_Multiples

-- ==== Part BaseLegere ====
section Module_BaseLegere

noncomputable section
namespace NuitAxeEntier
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

end NuitAxeEntier
end


namespace NuitAxeEntier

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

end NuitAxeEntier



namespace NuitAxeEntier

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

end NuitAxeEntier

noncomputable section
namespace NuitAxeEntier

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

end NuitAxeEntier
end


namespace NuitAxeEntier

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

end NuitAxeEntier


noncomputable section
namespace NuitAxeEntier
open Real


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

end NuitAxeEntier
end

noncomputable section
namespace NuitAxeEntier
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

end NuitAxeEntier
end
end Module_BaseLegere

-- ==== Part RectBaseLeger ====
section Module_RectBaseLeger



namespace NuitAxePair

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

end NuitAxePair




namespace NuitAxePair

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

end NuitAxePair


noncomputable section
namespace NuitAxePair

def long (L : ℕ) := L - L / 2
def facteur (L : ℕ) : ℝ := 1 + 27 / (10 * (L:ℝ) * ((L:ℝ)+1))

def Avance : Prop :=
  ∀ (L : ℕ), 10 ≤ L → ∀ t : ℝ, 0 ≤ t → t^L ≤ 1/8192 →
    let v := t * facteur L ^ 3
    v < 1 ∧ v ^ (L/2) ≤ 1/40 ∧
      (4096 * v^(L+1))^L ≤ (4096 * t^L)^(L+1)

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

end NuitAxePair
end


namespace NuitAxePair

/-- Bernoulli à droite puis à gauche de 1. -/
private theorem facteur_entier {k : ℕ} (hk : 1 ≤ k) :
    (1 + 27 / (10 * (k : ℝ))) ^ k ≤ 16 := by
  have hk1 : (1 : ℝ) ≤ k := by exact_mod_cast hk
  have hk0 : (0 : ℝ) < k := by linarith
  let z : ℝ := 27 / (1000 * (k : ℝ))
  have hz : 0 ≤ z := by unfold z; positivity
  have hmul : (k : ℝ) * z = 27 / 1000 := by unfold z; field_simp
  have hz1 : z ≤ 27 / 1000 := hmul ▸ le_mul_of_one_le_left hz hk1
  have hn : 0 ≤ 1 - z := by linarith
  have hu : 1 + 27 / (10 * (k : ℝ)) ≤ (1 + z)^100 := by
    calc
      _ = 1 + ((100 : ℕ) : ℝ) * z := by unfold z; push_cast; field_simp; ring
      _ ≤ _ := one_add_mul_le_pow (by linarith : -2 ≤ z) 100
  have hf : (973 : ℝ) / 1000 ≤ (1 - z)^k := by
    calc
      _ = 1 + (k : ℝ) * (-z) := by linarith
      _ ≤ (1 + -z)^k := one_add_mul_le_pow (by linarith : -2 ≤ -z) k
      _ = _ := by rw [sub_eq_add_neg]
  have hc : (1 + z)^k * (1 - z)^k ≤ 1 := by
    rw [← mul_pow]
    exact pow_le_one₀ (by positivity) (by nlinarith [sq_nonneg z])
  calc
    _ ≤ ((1 + z)^100)^k := pow_le_pow_left₀ (by positivity) hu k
    _ = ((1 + z)^k)^100 := by rw [← pow_mul, Nat.mul_comm 100, pow_mul]
    _ ≤ _ := by
      apply le_of_mul_le_mul_right _ (by norm_num : (0 : ℝ) < (973 / 1000 : ℝ)^100)
      calc
        _ ≤ ((1 + z)^k)^100 * ((1 - z)^k)^100 :=
          mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) hf 100) (by positivity)
        _ ≤ 1 := by rw [← mul_pow]; exact pow_le_one₀ (by positivity) hc
        _ ≤ _ := by norm_num

/-- Extraire le plafond commun aux trois étapes, y compris si L est impair. -/
private theorem plafond_entier {L : ℕ} (h10 : 10 ≤ L) {v : ℝ} (h0 : 0 ≤ v)
    (hh : (8192 * v ^ L) ^ (L + 1) ≤ 4096) :
    v < 1 ∧ v ^ (L/2) ≤ 1/40 := by
  have h11 : (8192 * v ^ L)^11 ≤ 4096 := by
    rcases le_total (8192 * v ^ L) 1 with h | h
    · exact (pow_le_one₀ (by positivity) h).trans (by norm_num)
    · exact (pow_le_pow_right₀ h (by omega : 11 ≤ L + 1)).trans hh
  have he : (v ^ L)^11 ≤ 4096 / 8192^11 := by
    apply (le_div_iff₀' (by norm_num : (0 : ℝ) < 8192^11)).mpr
    rwa [mul_pow] at h11
  have hv : v < 1 := by
    by_contra! h
    exact (by norm_num : ¬(1 : ℝ) ≤ 4096 / 8192^11)
      ((one_le_pow₀ (one_le_pow₀ h)).trans he)
  refine ⟨hv, enlever (by norm_num : (0 : ℝ) ≤ 1 / 40) (by norm_num : 1 ≤ 121) ?_⟩
  calc
    (v ^ (L/2))^121 = v ^ ((L/2) * 121) := (pow_mul _ _ _).symm
    _ ≤ v ^ (L * 11 * 5) := pow_le_pow_of_le_one h0 hv.le (by omega)
    _ = ((v ^ L)^11)^5 := by rw [pow_mul, pow_mul]
    _ ≤ ((4096 : ℝ) / 8192^11)^5 := pow_le_pow_left₀ (by positivity) he 5
    _ ≤ (1 / 40 : ℝ)^121 := by norm_num

/-- La progression après trois axes vérifie l'invariant de passage à la taille suivante. -/
theorem avance_entiere : Avance := by
  intro L h10 t ht htp
  let v := t * facteur L ^ 3
  have hk : 1 ≤ L * (L + 1) := Nat.mul_pos (by omega) (by omega)
  have hu : facteur L ^ (L * (L + 1)) ≤ 16 := by
    simpa [facteur, mul_assoc] using facteur_entier hk
  have hp : 0 ≤ facteur L := by unfold facteur; positivity
  have h0 : 0 ≤ v := by unfold v; positivity
  have hpow : (v ^ L)^(L + 1) ≤ 4096 * (t ^ L)^(L + 1) := by
    calc
      _ = (t * facteur L ^ 3) ^ (L * (L + 1)) := (pow_mul _ _ _).symm
      _ = (facteur L ^ (L * (L + 1)))^3 * (t ^ L)^(L + 1) := by
        rw [mul_pow, ← pow_mul (facteur L) 3, Nat.mul_comm 3, pow_mul _ _ 3, pow_mul t, mul_comm]
      _ ≤ (16 : ℝ)^3 * (t ^ L)^(L + 1) :=
        mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (by positivity) hu 3) (by positivity)
      _ = _ := by norm_num
  have hh : (8192 * v ^ L) ^ (L + 1) ≤ 4096 := by
    rw [mul_pow]
    calc
      _ ≤ (8192 : ℝ)^(L + 1) * (4096 * (t ^ L)^(L + 1)) :=
        mul_le_mul_of_nonneg_left hpow (by positivity)
      _ = 4096 * (8192 * t ^ L) ^ (L + 1) := by rw [mul_pow]; ring
      _ ≤ 4096 * 1 :=
        mul_le_mul_of_nonneg_left (pow_le_one₀ (by positivity) (by linarith)) (by norm_num)
      _ = _ := mul_one _
  obtain ⟨hv, hvj⟩ := plafond_entier h10 h0 hh
  refine ⟨hv, hvj, ?_⟩
  calc
    (4096 * v ^ (L + 1))^L = (4096 : ℝ)^L * (v ^ L)^(L + 1) := by
      rw [mul_pow, ← pow_mul v, Nat.mul_comm (L + 1) L, pow_mul v]
    _ ≤ (4096 : ℝ)^L * (4096 * (t ^ L)^(L + 1)) :=
      mul_le_mul_of_nonneg_left hpow (by positivity)
    _ = (4096 * t ^ L)^(L + 1) := by rw [mul_pow, pow_succ (4096 : ℝ) L]; ring

end NuitAxePair




noncomputable section
namespace NuitAxeEntier
open Real

/-- b est un temps de référence situé strictement après la durée T et au plus à min(2T,L). -/
def Initiale (d t c e j b T : ℕ) : Prop :=
  (d^b + t^b)^(2*T) * (e*j)^j ≤ (d^T + t^T)^(2*b) * (e*j - b*c)^j

theorem normaliser {d t c e j b T : ℕ} (hd : 0 < d) (he : 0 < e)
    (hj : 0 < j) (hce : b*c < e*j) (hi : Initiale d t c e j b T) :
    (b:ℝ)*(c/e:ℝ) ≤
      2*b*log (1+ratio d t^T) - 2*T*log (1+ratio d t^b) := by
  have hd0 : (0:ℝ) < d := by positivity
  have h0 : (0:ℝ) < (e:ℝ)*j := by positivity
  have h1 : (b:ℝ)*c < (e:ℝ)*j := by exact_mod_cast hce
  have ht : 0 ≤ ratio d t := by unfold ratio; positivity
  have hh : ((d:ℝ)^b+t^b)^(2*T) * ((e:ℝ)*j)^j ≤
            ((d:ℝ)^T+t^T)^(2*b) * ((e:ℝ)*j-b*c)^j := by
    unfold Initiale at hi
    have hu := Nat.cast_le (α := ℝ) |>.mpr hi
    push_cast [Nat.cast_sub hce.le] at hu
    exact hu
  have hx (n : ℕ) : 1 + ratio d t ^ n = ((d:ℝ)^n+t^n)/(d:ℝ)^n := by
    unfold ratio
    rw [div_pow,add_div,div_self (by positivity)]
  have heq : ((d:ℝ)^b)^(2*T) = ((d:ℝ)^T)^(2*b) := by
    simp only [← pow_mul]
    congr 1
    ring
  have h2 : (1+ratio d t^b)^(2*T) * ((e:ℝ)*j)^j ≤
        (1+ratio d t^T)^(2*b) * ((e:ℝ)*j-b*c)^j := by
    rw [hx,hx,div_pow,div_pow,div_mul_eq_mul_div,div_mul_eq_mul_div,heq]
    exact div_le_div_of_nonneg_right hh (by positivity)
  have h3 : (1+ratio d t^b)^(2*T) ≤
        (1+ratio d t^T)^(2*b) * exp (-((b:ℝ)*(c/e:ℝ))) := by
    have hz : ((e:ℝ)*j-b*c)/((e:ℝ)*j) ≤ exp (-((b:ℝ)*(c/e:ℝ))/(j:ℝ)) := by
      rw [show ((e:ℝ)*j-b*c)/((e:ℝ)*j) = -((b:ℝ)*(c/e:ℝ))/(j:ℝ) + 1 by field_simp; ring]
      exact add_one_le_exp _
    have hv := pow_le_pow_left₀ (div_nonneg (sub_nonneg.mpr h1.le) h0.le) hz j
    rw [← Real.exp_nat_mul, show (j:ℝ) * (-((b:ℝ)*(c/e:ℝ))/(j:ℝ)) = -((b:ℝ)*(c/e:ℝ)) by field_simp,
        div_pow] at hv
    refine le_trans ?_ (mul_le_mul_of_nonneg_left hv (by positivity))
    rw [← mul_div_assoc,le_div_iff₀ (by positivity)]
    exact h2
  have hr := Real.log_le_log (by positivity) h3
  rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_exp, Real.log_pow] at hr
  push_cast at hr
  linarith

theorem amorce {f r : ℕ → ℝ} (p : Profil f r)
    {d t c e j b T L n : ℕ} (hd : 0 < d) (he : 0 < e)
    (hj : 0 < j) (hce : b*c < e*j) (ht : t < d) (hT : 2 ≤ T)
    (hTb : T < b) (hb : b ≤ 2*T) (hbL : b ≤ L) (hn : T ≤ n) (hnb : n ≤ b)
    (hi : Initiale d t c e j b T)
    (hQ : 2*f T - f (2*T) ≤ (c:ℝ) / e) :
    Bon f L n (ratio d t) := by
  have ht0 : 0 ≤ ratio d t := by unfold ratio; positivity
  have ht1 : ratio d t < 1 := (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast ht)
  apply borne_croisee p hT hTb hn hnb hbL ht0 ht1
  have h0 := ordonne p (by omega : 2 ≤ b) hb
  push_cast at h0
  have hh := normaliser hd he hj hce hi
  unfold Bon
  linarith only [h0,hh,mul_le_mul_of_nonneg_left hQ (Nat.cast_nonneg (α:=ℝ) b)]

end NuitAxeEntier
end


noncomputable section
namespace NuitRectangles
open NuitAxeEntier Real

/-- Une seule longueur est augmentée si elle n'a pas encore atteint le côté voulu.
    La longueur temporelle de référence L reste la même pendant les trois passages. -/
theorem axe {F R : Table} (h : Boite F R) (a b c : ℕ)
    {n L : ℕ} (hn : 2 ≤ n) (hnL : n < L)
    {t v : ℝ} (ht : 0 ≤ t) (ht1 : t < 1) (hv : 0 ≤ v)
    (hx : Bon (F (min a L) b c) L n t)
    (htest : (1+t^n)^(L+1) * (1+v^L)^n ≤ (1+v^n)^L * (1+t^(L+1))^n) :
    Bon (F b c (min a (L+1))) L n v := by
  by_cases ha : L < a
  · rw [min_eq_right (by omega : L ≤ a)] at hx
    rw [min_eq_right (by omega : L+1 ≤ a)]
    exact un_axe h b c hn hnL (by omega) ht ht1 hv hx htest
  rw [min_eq_left (by omega : a ≤ L)] at hx
  rw [min_eq_left (by omega : a ≤ L+1)]
  have he : F b c a = F a b c := funext (fun i => (h.perm a b c i).symm)
  rw [he]
  have hlog := Real.log_le_log (show (0:ℝ) < (1+t^n)^(L+1) * (1+v^L)^n by positivity) htest
  rw [Real.log_mul (by positivity) (by positivity), Real.log_mul (by positivity) (by positivity),
    Real.log_pow, Real.log_pow, Real.log_pow, Real.log_pow] at hlog
  push_cast at hlog
  have h0 := Real.log_nonneg (show 1 ≤ 1+t^n by exact le_add_of_nonneg_right (by positivity))
  have h1 := Real.log_le_log (show 0 < 1+t^(L+1) by positivity)
    (add_le_add_right (pow_le_pow_of_le_one ht ht1.le (Nat.le_succ L)) 1)
  unfold Bon at hx ⊢
  linarith only [hx,hlog,h0,mul_le_mul_of_nonneg_left h1 (Nat.cast_nonneg (α:=ℝ) n)]

abbrev lire (F : Table) (U V W L : ℕ) := F (min U L) (min V L) (min W L)

theorem pas_libre (U V W : ℕ) {F R : Table} (h : Boite F R)
    {n L j : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hj : n ≤ j) (hjL : j ≤ L)
    {t u v w : ℝ} (ht : 0 ≤ t) (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w)
    (ht1 : t < 1) (hu1 : u < 1) (hv1 : v < 1) (hw1 : w < 1)
    (hx : Bon (lire F U V W L) L n t)
    (htu : (1+t^n)^(L+1) * (1+u^L)^n ≤ (1+u^n)^L * (1+t^(L+1))^n)
    (huv : (1+u^n)^(L+1) * (1+v^L)^n ≤ (1+v^n)^L * (1+u^(L+1))^n)
    (hvw : (1+v^n)^(L+1) * (1+w^L)^n ≤ (1+w^n)^L * (1+v^(L+1))^n) :
    Bon (lire F U V W (L+1)) (L+1) j w := by
  have h1 := axe h U (min V L) (min W L) hn hnL ht ht1 hu hx htu
  have h2 := axe h V (min W L) (min U (L+1)) hn hnL hu hu1 hv h1 huv
  have h3 := axe h W (min U (L+1)) (min V (L+1)) hn hnL hv hv1 hw h2 hvw
  exact borne_croisee (h.courbe _ _ _) hn hnL hj hjL (Nat.le_succ L) hw hw1 h3

end NuitRectangles
end


noncomputable section
namespace NuitRectangles
open NuitAxeEntier
open NuitAxePair (long facteur Avance avalB avalC invariant enlever)
variable (U V W : ℕ)

def ControleR (R : Table) (N M : ℕ) (σ : ℝ) : Prop :=
  ∃ t : ℝ, 0 ≤ t ∧ t^M ≤ σ ∧ lire R U V W N N ≤ t^N

theorem lectureR {σ : ℝ} {F R : Table} (h : Boite F R)
    {N n M : ℕ} (hn : 2 ≤ n) (hnN : n < N) {t : ℝ}
    (ht : 0 ≤ t) (ht1 : t < 1) (hm : t^M ≤ σ)
    (hc : Bon (lire F U V W N) N n t) : ControleR U V W R N M σ := by
  have p := h.courbe (min U N) (min V N) (min W N)
  exact ⟨t, ht, hm, croissance _ p.nn p.carre p.milieu hn hnN.le ht
      (inverse p hn hnN ht ht1 hc)⟩


theorem infiniR {F R : Table} (h : Boite F R) (hA : Avance)
    {t : ℝ} {L : ℕ} (h10 : 10 ≤ L) (ht : 0 ≤ t)
    (htp : t^L ≤ 1/8192) (hb : Bon (lire F U V W L) L (long L) t) :
    let v := t * facteur L ^ 3
    Bon (lire F U V W (L+1)) (L+1) (long (L+1)) v ∧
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
  exact pas_libre U V W h (show 2 ≤ long L by unfold long; omega) (by unfold long; omega)
    (show long L ≤ long (L+1) by unfold long; omega) (by unfold long; omega)
    ht (ht.trans h1) (ht.trans h12) (ht.trans h123)
    (h123.trans_lt hv) (h23.trans_lt hv) (h3.trans_lt hv) hv hb
    (etape t (t*u) ht h1 h23 rfl)
    (etape (t*u) (t*u^2) (ht.trans h1) h2 h3 (by ring))
    (etape (t*u^2) v (ht.trans h12) h3 le_rfl (by unfold v; ring))


theorem perpetuerR {F R : Table} (h : Boite F R) (hA : Avance)
    {M : ℕ} (hM : 10 ≤ M) {t σ : ℝ} (ht : 0 ≤ t) (hs : 0 ≤ σ) (hs1 : σ ≤ 1/2)
    (h0 : 4096*t^M ≤ σ) (hinit : Bon (lire F U V W M) M (long M) t)
    (L : ℕ) (hL : M ≤ L) : ControleR U V W R L M σ := by
  have e : ∃ v : ℝ, 0 ≤ v ∧ (4096*v^L)^M ≤ σ^L ∧ Bon (lire F U V W L) L (long L) v := by
    induction L, hL using Nat.le_induction with
    | base => exact ⟨t, ht, pow_le_pow_left₀ (by positivity) h0 M, hinit⟩
    | succ K hK ih =>
      obtain ⟨x, hx, hi, hb⟩ := ih
      have hh := invariant hM hK hs hs1 hx hi
      obtain ⟨hn, hy, hv⟩ := infiniR U V W h hA (by omega) hx hh.1 hb
      refine ⟨_, hy, ?_, hn⟩
      apply enlever (pow_nonneg hs (K+1)) (by omega : 1 ≤ K)
      rw [← pow_mul, Nat.mul_comm M K, pow_mul]
      apply le_trans (pow_le_pow_left₀ (by positivity) hv M)
      rw [← pow_mul, Nat.mul_comm (K+1) M, pow_mul, ← pow_mul σ, Nat.mul_comm (K+1) K, pow_mul σ]
      exact pow_le_pow_left₀ (by positivity) hi _
  obtain ⟨v,hv,hi,hb⟩ := e
  have hh := invariant hM hL hs hs1 hv hi
  exact lectureR U V W h (by unfold long; omega : 2 ≤ long L) (by unfold long; omega)
    hv hh.2.1 hh.2.2 hb



def HistoriqueR (S : ℕ) (F R : Table) (L n : ℕ) (t : ℝ) : Prop :=
  Bon (lire F U V W L) L n t ∧ ∀ N, S ≤ N → N < L → lire R U V W N N ≤ t^N


theorem prolongerR {S : ℕ} {F R : Table} (h : Boite F R) {L n j d t u v w : ℕ}
    (hn : 2 ≤ n) (hnL : n < L) (hj : n ≤ j) (hjL : j ≤ L)
    (ht : t < d) (hu : u < d) (hv : v < d) (hw : w < d) (htw : t ≤ w)
    (hx : HistoriqueR U V W S F R L n (ratio d t))
    (h1 : Ligne d L (L+1) n t u) (h2 : Ligne d L (L+1) n u v) (h3 : Ligne d L (L+1) n v w) :
    HistoriqueR U V W S F R (L+1) j (ratio d w) := by
  have hd : 0 < d := by omega
  have hp : 0 ≤ ratio d t := by unfold ratio; positivity
  have hl : ratio d t < 1 :=
    (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast ht)
  have he : ratio d t ≤ ratio d w :=
    div_le_div_of_nonneg_right (by exact_mod_cast htw) (Nat.cast_nonneg _)
  have hpos (x : ℕ) : 0 ≤ ratio d x := by unfold ratio; positivity
  have hlt (x : ℕ) (he : x < d) : ratio d x < 1 :=
    (div_lt_one (by positivity : 0 < (d:ℝ))).mpr (by exact_mod_cast he)
  refine ⟨pas_libre U V W h hn hnL hj hjL (hpos t) (hpos u) (hpos v) (hpos w)
    (hlt t ht) (hlt u hu) (hlt v hv) (hlt w hw) hx.1
    (norm_ligne hd h1) (norm_ligne hd h2) (norm_ligne hd h3), ?_⟩
  intro N h4 hN
  apply le_trans _ (pow_le_pow_left₀ hp he _)
  by_cases hn' : N < L
  · exact hx.2 N h4 hn'
  · have hNL : N = L := by omega
    subst N
    have p := h.courbe (min U L) (min V L) (min W L)
    exact croissance _ p.nn p.carre p.milieu hn hnL.le hp (inverse p hn hnL hp hl hx.1)


theorem initialR {S : ℕ} {F R : Table} (h : Boite F R)
    (hU : S ≤ U) (hV : S ≤ V) (hW : S ≤ W)
    {d t c e j b T n : ℕ} (hd : 0 < d) (he : 0 < e)
    (hj : 0 < j) (hce : b*c < e*j) (ht : t < d) (hT : 2 ≤ T)
    (hTb : T < b) (hb : b ≤ 2*T) (hbL : b ≤ S) (hn : T ≤ n) (hnb : n ≤ b)
    (hi : Initiale d t c e j b T)
    (hQ : 2*F S S S T - F S S S (2*T) ≤ (c:ℝ) / e) :
    HistoriqueR U V W S F R S n (ratio d t) := by
  unfold HistoriqueR lire
  simp only [min_eq_right hU, min_eq_right hV, min_eq_right hW]
  exact ⟨amorce (h.courbe S S S) hd he hj hce ht hT hTb hb hbL hn hnb hi hQ,
    fun N h1 h2 => by omega⟩


end NuitRectangles
end

noncomputable section
namespace NuitRectangles
open NuitAxeEntier Real

theorem etendre_ref {f r : ℕ → ℝ} (p : Profil f r)
    {n a m : ℕ} (hn : 2 ≤ n) (hna : n ≤ a) (ham : a ≤ m) :
    (a:ℝ) * f n - (n:ℝ) * f a ≤ (m:ℝ) * f n - (n:ℝ) * f m := by
  have hp : (0:ℝ) < m := by exact_mod_cast (show 0 < m by omega)
  have hc : (0:ℝ) ≤ (m:ℝ) - a := sub_nonneg.mpr (by exact_mod_cast ham)
  apply le_of_mul_le_mul_left _ hp
  linarith only [mul_le_mul_of_nonneg_left (ordonne p hn (hna.trans ham)) hc,
    mul_le_mul_of_nonneg_left (ordonne p (hn.trans hna) ham) (Nat.cast_nonneg (α:=ℝ) n)]

/-- Le côté réellement ajouté est a. La référence temporelle m peut être plus longue. -/
theorem axe_court {F R : Table} (h : Boite F R) (a b c : ℕ)
    {n L m : ℕ} (hn : 2 ≤ n) (hnL : n < L) (hLa : L ≤ a) (ham : a ≤ m)
    {t v : ℝ} (ht : 0 ≤ t) (hv : 0 ≤ v)
    (hh : Bon (F L b c) m n t)
    (htest : (1+t^n)^m * (1+v^L)^n ≤ (1+v^n)^L * (1+t^m)^n) :
    Bon (F b c a) L n v := by
  have htr := ordonne (h.courbe b c n) (by omega : 2 ≤ L) hLa
  rw [← h.derniere b c a n, ← h.derniere b c L n, ← h.perm L b c n] at htr
  have hlog := Real.log_le_log (show (0:ℝ) < (1+t^n)^m * (1+v^L)^n by positivity) htest
  rw [Real.log_mul (by positivity) (by positivity), Real.log_mul (by positivity) (by positivity),
    Real.log_pow, Real.log_pow, Real.log_pow, Real.log_pow] at hlog
  unfold Bon at hh ⊢
  rw [h.derniere b c a L, ← h.perm L b c a]
  have hb := etendre_ref (h.courbe L b c) hn (hnL.le.trans hLa) ham
  linarith

set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem six_libre {F R : Table} (h : Boite F R)
    (U V W : ℕ) (hU : 6 ≤ U) (hV : 6 ≤ V) (hW : 6 ≤ W)
    (hx : 2*F 6 6 6 4 - F 6 6 6 8 ≤ 2001/100000) :
    HistoriqueR U V W 8 F R 8 5 (ratio 1073741824 456072562) := by
  have hc := norme_depart (d:=1073741824) (j:=1024) (t:=340450829) (c:=2001) (e:=100000)
    (by decide) (by decide) (by decide) (by decide) (by unfold Depart; decide +kernel)
  have st : Bon (F 6 6 6) 8 4 (ratio 1073741824 340450829) := by
    unfold Bon
    push_cast at hc ⊢
    linarith
  have su := axe_court h (min U 8) 6 6 (n:=4) (L:=6) (m:=8)
    (by decide) (by decide) (by omega) (by omega) (show 0 ≤ ratio 1073741824 340450829 by unfold ratio; positivity) (show 0 ≤ ratio 1073741824 373393009 by unfold ratio; positivity) st
    (norm_ligne (d:=1073741824) (L:=6) (m:=8) (n:=4) (t:=340450829) (u:=373393009) (by decide) (by unfold Ligne; decide +kernel))
  have du := borne_croisee (h.courbe 6 6 (min U 8)) (n:=4) (L:=6) (j:=4) (m:=8)
    (by decide) (by decide) (by decide) (by decide) (by decide) (show 0 ≤ ratio 1073741824 373393009 by unfold ratio; positivity) (show ratio 1073741824 373393009 < 1 by unfold ratio; norm_num) su
  have sv := axe_court h (min V 8) 6 (min U 8) (n:=4) (L:=6) (m:=8)
    (by decide) (by decide) (by omega) (by omega) (show 0 ≤ ratio 1073741824 373393009 by unfold ratio; positivity) (show 0 ≤ ratio 1073741824 411394513 by unfold ratio; positivity) du
    (norm_ligne (d:=1073741824) (L:=6) (m:=8) (n:=4) (t:=373393009) (u:=411394513) (by decide) (by unfold Ligne; decide +kernel))
  have dv := borne_croisee (h.courbe 6 (min U 8) (min V 8)) (n:=4) (L:=6) (j:=4) (m:=8)
    (by decide) (by decide) (by decide) (by decide) (by decide) (show 0 ≤ ratio 1073741824 411394513 by unfold ratio; positivity) (show ratio 1073741824 411394513 < 1 by unfold ratio; norm_num) sv
  have sw := axe_court h (min W 8) (min U 8) (min V 8) (n:=4) (L:=6) (m:=8)
    (by decide) (by decide) (by omega) (by omega) (show 0 ≤ ratio 1073741824 411394513 by unfold ratio; positivity) (show 0 ≤ ratio 1073741824 456072562 by unfold ratio; positivity) dv
    (norm_ligne (d:=1073741824) (L:=6) (m:=8) (n:=4) (t:=411394513) (u:=456072562) (by decide) (by unfold Ligne; decide +kernel))
  exact ⟨borne_croisee (h.courbe (min U 8) (min V 8) (min W 8)) (n:=4) (L:=6) (j:=5) (m:=8)
    (by decide) (by decide) (by decide) (by decide) (by decide) (show 0 ≤ ratio 1073741824 456072562 by unfold ratio; positivity) (show ratio 1073741824 456072562 < 1 by unfold ratio; norm_num) sw,
    fun N ha hb => by omega⟩


end NuitRectangles
end
end Module_RectBaseLeger

-- ==== Part Entree ====
section Module_Entree

noncomputable section
namespace NuitRectangles
open NuitAxeEntier

/- NOTE (the test on one small box). F a b c d stands for log Z of the periodic box a × b × c × d, the last side being the
time. `CibleMultiple F s` says that ONE of these two inequalities holds:
  2 F(6s,6s,6s,4s) − F(6s,6s,6s,8s) ≤ 0.02001     or     2 F(8s,8s,8s,4s) − F(8s,8s,8s,8s) ≤ 0.063.
For s = 1 the boxes are 6³ × 4 and 6³ × 8, or 8³ × 4 and 8³ × 8. -/
/-- The test on one small box: two alternatives, with all lengths multiplied by `s`. -/
def CibleMultiple (F : Table) (s : ℕ) : Prop :=
  (2 * F (s*6) (s*6) (s*6) (s*4) - F (s*6) (s*6) (s*6) (s*8) ≤ 2001/100000) ∨
  (2 * F (s*8) (s*8) (s*8) (s*4) - F (s*8) (s*8) (s*8) (s*8) ≤ 63/1000)

/- Atteindre le même point de départ pour les deux géométries. -/
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem entree_huit {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) (L : ℕ) (hL : 8 ≤ L) :
    HistoriqueR L L L 8 (multTable s F) (multTable s R) 8 5
      (ratio 1073741824 456072562) := by
  have b := h.multiples hs
  rcases hx with h6 | h8
  · have hL6 : 6 ≤ L := by omega
    exact six_libre b L L L hL6 hL6 hL6 h6
  · have hi : 2 * multTable s F 8 8 8 4 - multTable s F 8 8 8 8 ≤
        ((63:ℕ):ℝ) / (1000:ℕ) := by
      push_cast
      exact h8
    exact initialR L L L b hL hL hL (S:=8) (b:=8) (T:=4) (n:=5) (d:=1073741824)
      (j:=8192) (c:=63) (e:=1000) (t:=456072562)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide) (by decide) (by decide)
      (by unfold Initiale; decide +kernel) hi

end NuitRectangles
end
end Module_Entree

-- ==== Part Quatre ====
section Module_Quatre
noncomputable section
namespace NuitRectangles
open NuitAxeEntier Real
theorem six_quatre {F R : Table} (h : Boite F R)
    (U V W : ℕ) (hU : 6 ≤ U) (hV : 6 ≤ V) (hW : 6 ≤ W)
    (hx : 2*F 6 6 6 4 - F 6 6 6 8 ≤ 2001/100000) :
    HistoriqueR U V W 8 F R 8 4 (ratio 1073741824 456072562) := by
  have hc := norme_depart (d:=1073741824) (j:=1024) (t:=340450829) (c:=2001) (e:=100000)
    (by decide) (by decide) (by decide) (by decide) (by unfold Depart; decide +kernel)
  have st : Bon (F 6 6 6) 8 4 (ratio 1073741824 340450829) := by
    unfold Bon
    push_cast at hc ⊢
    linarith
  have su := axe_court h (min U 8) 6 6 (n:=4) (L:=6) (m:=8)
    (by decide) (by decide) (by omega) (by omega) (show 0 ≤ ratio 1073741824 340450829 by unfold ratio; positivity) (show 0 ≤ ratio 1073741824 373393009 by unfold ratio; positivity) st
    (norm_ligne (d:=1073741824) (L:=6) (m:=8) (n:=4) (t:=340450829) (u:=373393009) (by decide) (by unfold Ligne; decide +kernel))
  have du := borne_croisee (h.courbe 6 6 (min U 8)) (n:=4) (L:=6) (j:=4) (m:=8)
    (by decide) (by decide) (by decide) (by decide) (by decide) (show 0 ≤ ratio 1073741824 373393009 by unfold ratio; positivity) (show ratio 1073741824 373393009 < 1 by unfold ratio; norm_num) su
  have sv := axe_court h (min V 8) 6 (min U 8) (n:=4) (L:=6) (m:=8)
    (by decide) (by decide) (by omega) (by omega) (show 0 ≤ ratio 1073741824 373393009 by unfold ratio; positivity) (show 0 ≤ ratio 1073741824 411394513 by unfold ratio; positivity) du
    (norm_ligne (d:=1073741824) (L:=6) (m:=8) (n:=4) (t:=373393009) (u:=411394513) (by decide) (by unfold Ligne; decide +kernel))
  have dv := borne_croisee (h.courbe 6 (min U 8) (min V 8)) (n:=4) (L:=6) (j:=4) (m:=8)
    (by decide) (by decide) (by decide) (by decide) (by decide) (show 0 ≤ ratio 1073741824 411394513 by unfold ratio; positivity) (show ratio 1073741824 411394513 < 1 by unfold ratio; norm_num) sv
  have sw := axe_court h (min W 8) (min U 8) (min V 8) (n:=4) (L:=6) (m:=8)
    (by decide) (by decide) (by omega) (by omega) (show 0 ≤ ratio 1073741824 411394513 by unfold ratio; positivity) (show 0 ≤ ratio 1073741824 456072562 by unfold ratio; positivity) dv
    (norm_ligne (d:=1073741824) (L:=6) (m:=8) (n:=4) (t:=411394513) (u:=456072562) (by decide) (by unfold Ligne; decide +kernel))
  exact ⟨borne_croisee (h.courbe (min U 8) (min V 8) (min W 8)) (n:=4) (L:=6) (j:=4) (m:=8)
    (by decide) (by decide) (by decide) (by decide) (by decide) (show 0 ≤ ratio 1073741824 456072562 by unfold ratio; positivity) (show ratio 1073741824 456072562 < 1 by unfold ratio; norm_num) sw,
    fun N ha hb => by omega⟩

set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem entree_quatre {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) (L : ℕ) (hL : 8 ≤ L) :
    HistoriqueR L L L 8 (multTable s F) (multTable s R) 8 4
      (ratio 1073741824 456072562) := by
  have b := h.multiples hs
  rcases hx with h6 | h8
  · have hL6 : 6 ≤ L := by omega
    exact six_quatre b L L L hL6 hL6 hL6 h6
  · have hi : 2 * multTable s F 8 8 8 4 - multTable s F 8 8 8 8 ≤
        ((63:ℕ):ℝ) / (1000:ℕ) := by
      push_cast
      exact h8
    exact initialR L L L b hL hL hL (S:=8) (b:=8) (T:=4) (n:=4) (d:=1073741824)
      (j:=8192) (c:=63) (e:=1000) (t:=456072562)
      (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide) (by decide) (by decide)
      (by unfold Initiale; decide +kernel) hi


theorem pivot_quatre {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) {v : ℝ} (hv : v^s = ratio 1073741824 456072562) :
    Bon (F (s*8) (s*8) (s*8)) (s*8) (s*4) v := by
  apply bon_transfert hs _ hv
  exact (entree_quatre h hs hx 8 le_rfl).1
end NuitRectangles
end
end Module_Quatre

-- ==== Part Bloc029 ====
section Module_Bloc029

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment29 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s8 : HistoriqueR U V W 8 F R 8 5 (ratio 1073741824 456072562)) :
    HistoriqueR U V W 8 F R 29 17 (ratio 1073741824 845997682) := by
  have s9 := prolongerR U V W h (n:=5) (L:=8) (j:=5)
    (d:=1073741824) (t:=456072562) (u:=470428226) (v:=485566715) (w:=501576915)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s8
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s10 := prolongerR U V W h (n:=5) (L:=9) (j:=6)
    (d:=1073741824) (t:=501576915) (u:=514331668) (v:=527623072) (w:=541502773)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s9
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s11 := prolongerR U V W h (n:=6) (L:=10) (j:=7)
    (d:=1073741824) (t:=541502773) (u:=552592911) (v:=564103228) (w:=576070634)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s10
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s12 := prolongerR U V W h (n:=7) (L:=11) (j:=7)
    (d:=1073741824) (t:=576070634) (u:=586022453) (v:=596325937) (w:=607009821)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s11
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s13 := prolongerR U V W h (n:=7) (L:=12) (j:=8)
    (d:=1073741824) (t:=607009821) (u:=615771923) (v:=624783136) (w:=634061498)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s12
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s14 := prolongerR U V W h (n:=8) (L:=13) (j:=8)
    (d:=1073741824) (t:=634061498) (u:=641930351) (v:=650010631) (w:=658316672)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s13
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s15 := prolongerR U V W h (n:=8) (L:=14) (j:=9)
    (d:=1073741824) (t:=658316672) (u:=665382920) (v:=672607593) (w:=680000507)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s14
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s16 := prolongerR U V W h (n:=9) (L:=15) (j:=9)
    (d:=1073741824) (t:=680000507) (u:=686374096) (v:=692884090) (w:=699538444)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s15
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s17 := prolongerR U V W h (n:=9) (L:=16) (j:=10)
    (d:=1073741824) (t:=699538444) (u:=705344182) (v:=711256293) (w:=717280564)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s16
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s18 := prolongerR U V W h (n:=10) (L:=17) (j:=11)
    (d:=1073741824) (t:=717280564) (u:=722545800) (v:=727903840) (w:=733359455)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s17
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s19 := prolongerR U V W h (n:=11) (L:=18) (j:=11)
    (d:=1073741824) (t:=733359455) (u:=738199110) (v:=743121635) (w:=748131082)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s18
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s20 := prolongerR U V W h (n:=11) (L:=19) (j:=12)
    (d:=1073741824) (t:=748131082) (u:=752552613) (v:=757039965) (w:=761596174)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s19
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s21 := prolongerR U V W h (n:=12) (L:=20) (j:=12)
    (d:=1073741824) (t:=761596174) (u:=765674184) (v:=769811410) (w:=774010456)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s20
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s22 := prolongerR U V W h (n:=12) (L:=21) (j:=13)
    (d:=1073741824) (t:=774010456) (u:=777774365) (v:=781586512) (w:=785448919)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s21
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s23 := prolongerR U V W h (n:=13) (L:=22) (j:=13)
    (d:=1073741824) (t:=785448919) (u:=788932978) (v:=792460738) (w:=796033949)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s22
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s24 := prolongerR U V W h (n:=13) (L:=23) (j:=14)
    (d:=1073741824) (t:=796033949) (u:=799275797) (v:=802553968) (w:=805869859)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s23
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s25 := prolongerR U V W h (n:=14) (L:=24) (j:=15)
    (d:=1073741824) (t:=805869859) (u:=808881435) (v:=811926128) (w:=815005158)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s24
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s26 := prolongerR U V W h (n:=15) (L:=25) (j:=15)
    (d:=1073741824) (t:=815005158) (u:=817823198) (v:=820671776) (w:=823551971)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s25
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s27 := prolongerR U V W h (n:=15) (L:=26) (j:=16)
    (d:=1073741824) (t:=823551971) (u:=826181331) (v:=828836351) (w:=831517907)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s26
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s28 := prolongerR U V W h (n:=16) (L:=27) (j:=16)
    (d:=1073741824) (t:=831517907) (u:=833984515) (v:=836474884) (w:=838989794)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s27
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s29 := prolongerR U V W h (n:=16) (L:=28) (j:=17)
    (d:=1073741824) (t:=838989794) (u:=841305287) (v:=843641035) (w:=845997682)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s28
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s29
end NuitRectangles
end
end Module_Bloc029

-- ==== Part Bloc050 ====
section Module_Bloc050

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment50 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s29 : HistoriqueR U V W 8 F R 29 17 (ratio 1073741824 845997682)) :
    HistoriqueR U V W 8 F R 50 29 (ratio 1073741824 932528638) := by
  have s30 := prolongerR U V W h (n:=17) (L:=29) (j:=17)
    (d:=1073741824) (t:=845997682) (u:=848175237) (v:=850371621) (w:=852587412)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s29
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s31 := prolongerR U V W h (n:=17) (L:=30) (j:=18)
    (d:=1073741824) (t:=852587412) (u:=854641995) (v:=856712824) (w:=858800383)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s30
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s32 := prolongerR U V W h (n:=18) (L:=31) (j:=19)
    (d:=1073741824) (t:=858800383) (u:=860737179) (v:=862689133) (w:=864656681)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s31
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s33 := prolongerR U V W h (n:=19) (L:=32) (j:=19)
    (d:=1073741824) (t:=864656681) (u:=866490704) (v:=868338963) (w:=870201853)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s32
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s34 := prolongerR U V W h (n:=19) (L:=33) (j:=20)
    (d:=1073741824) (t:=870201853) (u:=871935896) (v:=873682309) (w:=875441428)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s33
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s35 := prolongerR U V W h (n:=20) (L:=34) (j:=20)
    (d:=1073741824) (t:=875441428) (u:=877086432) (v:=878743084) (w:=880411690)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s34
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s36 := prolongerR U V W h (n:=20) (L:=35) (j:=21)
    (d:=1073741824) (t:=880411690) (u:=881973272) (v:=883545069) (w:=885127344)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s35
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s37 := prolongerR U V W h (n:=21) (L:=36) (j:=21)
    (d:=1073741824) (t:=885127344) (u:=886611334) (v:=888104967) (w:=889608483)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s36
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s38 := prolongerR U V W h (n:=21) (L:=37) (j:=22)
    (d:=1073741824) (t:=889608483) (u:=891022122) (v:=892444286) (w:=893875183)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s37
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s39 := prolongerR U V W h (n:=22) (L:=38) (j:=23)
    (d:=1073741824) (t:=893875183) (u:=895220832) (v:=896574548) (w:=897936521)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s38
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s40 := prolongerR U V W h (n:=23) (L:=39) (j:=23)
    (d:=1073741824) (t:=897936521) (u:=899221391) (v:=900513926) (w:=901814301)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s39
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s41 := prolongerR U V W h (n:=23) (L:=40) (j:=24)
    (d:=1073741824) (t:=901814301) (u:=903040172) (v:=904272853) (w:=905512497)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s40
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s42 := prolongerR U V W h (n:=24) (L:=41) (j:=24)
    (d:=1073741824) (t:=905512497) (u:=906684564) (v:=907863113) (w:=909048285)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s41
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s43 := prolongerR U V W h (n:=24) (L:=42) (j:=25)
    (d:=1073741824) (t:=909048285) (u:=910169714) (v:=911296940) (w:=912430087)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s42
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s44 := prolongerR U V W h (n:=25) (L:=43) (j:=25)
    (d:=1073741824) (t:=912430087) (u:=913503676) (v:=914582792) (w:=915667550)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s43
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s45 := prolongerR U V W h (n:=25) (L:=44) (j:=26)
    (d:=1073741824) (t:=915667550) (u:=916697348) (v:=917732117) (w:=918771958)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s44
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s46 := prolongerR U V W h (n:=26) (L:=45) (j:=27)
    (d:=1073741824) (t:=918771958) (u:=919759043) (v:=920750875) (w:=921747549)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s45
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s47 := prolongerR U V W h (n:=27) (L:=46) (j:=27)
    (d:=1073741824) (t:=921747549) (u:=922695797) (v:=923648592) (w:=924606021)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s46
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s48 := prolongerR U V W h (n:=27) (L:=47) (j:=28)
    (d:=1073741824) (t:=924606021) (u:=925516686) (v:=926431455) (w:=927350406)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s47
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s49 := prolongerR U V W h (n:=28) (L:=48) (j:=28)
    (d:=1073741824) (t:=927350406) (u:=928226132) (v:=929105794) (w:=929989465)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s48
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s50 := prolongerR U V W h (n:=28) (L:=49) (j:=29)
    (d:=1073741824) (t:=929989465) (u:=930832265) (v:=931678634) (w:=932528638)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s49
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s50
end NuitRectangles
end
end Module_Bloc050

-- ==== Part Bloc071 ====
section Module_Bloc071

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment71 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s50 : HistoriqueR U V W 8 F R 50 29 (ratio 1073741824 932528638)) :
    HistoriqueR U V W 8 F R 71 41 (ratio 1073741824 969890268) := by
  have s51 := prolongerR U V W h (n:=29) (L:=50) (j:=29)
    (d:=1073741824) (t:=932528638) (u:=933339900) (v:=934154589) (w:=934972766)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s50
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s52 := prolongerR U V W h (n:=29) (L:=51) (j:=30)
    (d:=1073741824) (t:=934972766) (u:=935755017) (v:=936540389) (w:=937328938)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s51
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s53 := prolongerR U V W h (n:=30) (L:=52) (j:=31)
    (d:=1073741824) (t:=937328938) (u:=938082629) (v:=938839320) (w:=939599064)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s52
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s54 := prolongerR U V W h (n:=31) (L:=53) (j:=31)
    (d:=1073741824) (t:=939599064) (u:=940326458) (v:=941056742) (w:=941789966)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s53
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s55 := prolongerR U V W h (n:=31) (L:=54) (j:=32)
    (d:=1073741824) (t:=941789966) (u:=942492016) (v:=943196707) (w:=943904082)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s54
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s56 := prolongerR U V W h (n:=32) (L:=55) (j:=32)
    (d:=1073741824) (t:=943904082) (u:=944582179) (v:=945262822) (w:=945946052)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s55
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s57 := prolongerR U V W h (n:=32) (L:=56) (j:=33)
    (d:=1073741824) (t:=945946052) (u:=946601596) (v:=947259474) (w:=947919724)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s56
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s58 := prolongerR U V W h (n:=33) (L:=57) (j:=34)
    (d:=1073741824) (t:=947919724) (u:=948553392) (v:=949189313) (w:=949827521)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s57
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s59 := prolongerR U V W h (n:=34) (L:=58) (j:=34)
    (d:=1073741824) (t:=949827521) (u:=950440898) (v:=951056452) (w:=951674217)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s58
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s60 := prolongerR U V W h (n:=34) (L:=59) (j:=35)
    (d:=1073741824) (t:=951674217) (u:=952267696) (v:=952863176) (w:=953460687)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s59
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s61 := prolongerR U V W h (n:=35) (L:=60) (j:=35)
    (d:=1073741824) (t:=953460687) (u:=954035543) (v:=954612335) (w:=955191092)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s60
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s62 := prolongerR U V W h (n:=35) (L:=61) (j:=36)
    (d:=1073741824) (t:=955191092) (u:=955748090) (v:=956306873) (w:=956867467)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s61
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s63 := prolongerR U V W h (n:=36) (L:=62) (j:=36)
    (d:=1073741824) (t:=956867467) (u:=957407334) (v:=957948929) (w:=958492277)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s62
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s64 := prolongerR U V W h (n:=36) (L:=63) (j:=37)
    (d:=1073741824) (t:=958492277) (u:=959016057) (v:=959541434) (w:=960068432)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s63
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s65 := prolongerR U V W h (n:=37) (L:=64) (j:=38)
    (d:=1073741824) (t:=960068432) (u:=960576419) (v:=961085954) (w:=961597059)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s64
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s66 := prolongerR U V W h (n:=38) (L:=65) (j:=38)
    (d:=1073741824) (t:=961597059) (u:=962090279) (v:=962585000) (w:=963081244)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s65
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s67 := prolongerR U V W h (n:=38) (L:=66) (j:=39)
    (d:=1073741824) (t:=963081244) (u:=963560098) (v:=964040343) (w:=964521997)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s66
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s68 := prolongerR U V W h (n:=39) (L:=67) (j:=39)
    (d:=1073741824) (t:=964521997) (u:=964987183) (v:=965453719) (w:=965921623)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s67
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s69 := prolongerR U V W h (n:=39) (L:=68) (j:=40)
    (d:=1073741824) (t:=965921623) (u:=966373779) (v:=966827188) (w:=967281868)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s68
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s70 := prolongerR U V W h (n:=40) (L:=69) (j:=41)
    (d:=1073741824) (t:=967281868) (u:=967721350) (v:=968162050) (w:=968603984)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s69
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s71 := prolongerR U V W h (n:=41) (L:=70) (j:=41)
    (d:=1073741824) (t:=968603984) (u:=969031556) (v:=969460312) (w:=969890268)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s70
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s71
end NuitRectangles
end
end Module_Bloc071

end D4
