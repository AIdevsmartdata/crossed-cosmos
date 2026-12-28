/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
Part of SmallBoxSU2D4.lean (doi of the deposit in NOTICE), put in the namespace `D4` and cut into modules; the proofs are unchanged.
-/
import D4.M06_PositifSeul

namespace D4

-- ==== Part Parcours ====
section Module_Parcours

noncomputable section
namespace Rectangles
open AxeEntier
open AxePair (long facteur Avance avalB avalC invariant enlever)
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


theorem toutesR {S : ℕ} {F R : Table} (h : Boite F R) (hA : Avance)
    {M d t B : ℕ} (hd : 0 < d) (hM : 10 ≤ M) (hB : 2 ≤ B)
    (hi : 4096 * B * t^M ≤ d^M) (hx : HistoriqueR U V W S F R M (long M) (ratio d t))
    (N : ℕ) (hN : S ≤ N) : ControleR U V W R N M (1/(B:ℝ)) := by
  have ht : 0 ≤ ratio d t := by unfold ratio; positivity
  have hc := constant_fin hd hB hi
  by_cases hMN : M ≤ N
  · exact perpetuerR U V W h hA hM ht (by positivity)
      (one_div_le_one_div_of_le (by norm_num) (by exact_mod_cast hB)) hc hx.1 N hMN
  · exact ⟨_, ht, (le_mul_of_one_le_left (pow_nonneg ht M) (by norm_num : (1:ℝ) ≤ 4096)).trans hc,
      hx.2 N hN (by omega)⟩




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


end Rectangles
end
end Module_Parcours

-- ==== Part SpectreR ====
section Module_SpectreR
noncomputable section
namespace Rectangles
open MeasureTheory Real ChaineHaar SeuilOptimal AxeEntier
abbrev TrancheR (U V W : ℕ) := BoiteWilson.Lien3 U V W → unitary (Quaternion ℝ)

/- NOTE (transfer operator). `transfertR β U V W C ..` is the bounded operator on L² of the slice U × V × W (product Haar measure) whose kernel is
`noyauT β U V W`: one step of the lattice in time. The number C is only a bound of the kernel. -/
noncomputable def transfertR (β : ℝ) (U V W : ℕ) (C : ℝ) (hC0 : 0 ≤ C)
    (hkb : ∀ x y, |Haar.noyauT β U V W x y| ≤ C) :
    Lp ℝ 2 (Haar.mesTranche U V W) →L[ℝ]
      Lp ℝ 2 (Haar.mesTranche U V W) :=
  MassGap.SlabKernelOperator.kernelCLM (Haar.noyauT β U V W) C
    (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β U V W)) hC0 hkb
    (Haar.mesTranche U V W) (Haar.mesTranche U V W)



/- NOTE (form of the gap statement). `SortieR β U V W M σ` says that there are a function φ, a number c = ‖K‖ > 0 and a number t ≥ 0 with t^M ≤ σ, such that
φ is a normalised eigenfunction, with eigenvalue c, of the transfer operator K of the slice U × V × W, and every f in L² that is orthogonal to φ satisfies:
  ‖K^j f‖² ≤ t^(2j) ‖K‖^(2j) ‖f‖² for every j ≥ 0;  and |λ|^M ≤ σ ‖K‖^M for every eigenvalue λ of K with eigenvector f ≠ 0.
With M = 1 and σ = exp(−m) this is a gap of at least m per lattice step for this slice. -/
def SortieR (β : ℝ) (U V W M : ℕ) (σ : ℝ) : Prop :=
  ∃ (C : ℝ) (hC0 : 0 ≤ C) (hkb : ∀ x y, |Haar.noyauT β U V W x y| ≤ C)
      (φ : TrancheR U V W → ℝ) (c t : ℝ),
    let K := transfertR β U V W C hC0 hkb
    Noyau.EstPropre (Haar.mesTranche U V W) (Haar.noyauT β U V W) φ c ∧
    0 < c ∧ c = ‖K‖ ∧ 0 ≤ t ∧ t^M ≤ σ ∧
    ∀ f : Lp ℝ 2 (Haar.mesTranche U V W),
      (∫ y, φ y * (f : TrancheR U V W → ℝ) y ∂(Haar.mesTranche U V W)) = 0 →
      (∀ j : ℕ, ‖(K^j) f‖^2 ≤ t^(2*j) * ‖K‖^(2*j) * ‖f‖^2) ∧
      (∀ lam : ℝ, f ≠ 0 → K f = lam • f → |lam|^M ≤ σ * ‖K‖^M)


theorem spectreR (U V W : ℕ) (σ : ℝ) (hσ : 0 ≤ σ) (β : ℝ) (R : Table)
    (h : Boite (Haar.FHaar β) R)
    (P M : ℕ) (hP : 4 ≤ P) (hU : U ≤ P) (hV : V ≤ P) (hW : W ≤ P)
    (hc : ControleR U V W R P M σ) : SortieR β U V W M σ := by
  obtain ⟨t, ht, htM, htP⟩ := hc
  unfold lire at htP
  rw [min_eq_left hU, min_eq_left hV, min_eq_left hW] at htP
  have p := h.courbe U V W
  have hk := Haar.noyauT_borne β U V W
  have hsym := Haar.noyauT_symm β U V W
  obtain ⟨C, hC0, hkb, φ, c, hφ, hnorm⟩ :=
    existe_estPropre_norme (Haar.mesTranche U V W)
      (Haar.noyauT_continu β U V W) hsym (Haar.noyauT_pos β U V W)
  let A := Noyau.cyc (Haar.mesTranche U V W) (Haar.noyauT β U V W)
  have hfa := faitsPairs_cyc_of_estPropre (Haar.mesTranche U V W) hk hsym hφ
  have hA : ∀ i : ℕ, 3 ≤ i → Haar.FHaar β U V W (2*i) = log (A (2*i)) :=
    fun i _ => congrArg log (Haar.ZHaar_cyc β U V W (2*i))
  have hr := Pair.repSeq3_of_faitsPairs (F:=fun _ _ _ d => Haar.FHaar β U V W d)
      (a:=P) (b:=P) (c:=P) hfa hA
  have hexc : A (2*P) / |c|^(2*P) - 1 ≤ (t^2)^P := by
    refine le_trans (AxePair.compatibilite (paires p) _ hr.1 hr.2.1 hr.2.2.2 P (by omega)) ?_
    apply le_trans (p.carre P (by omega))
    rw [← pow_mul, Nat.mul_comm, pow_mul]
    exact pow_le_pow_left₀ (p.nn _ (by omega)) htP 2
  let K := transfertR β U V W C hC0 hkb
  have he : |c| = ‖K‖ := hnorm
  have hp := (signe_estPropre_SU2Haar β U V W hφ).1
  have hb (f : Lp ℝ 2 (Haar.mesTranche U V W))
      (hf : (∫ y, φ y * (f : TrancheR U V W → ℝ) y ∂(Haar.mesTranche U V W)) = 0) :
      ‖((K^P) f)‖^2 ≤ (t^2)^P * ‖K‖^(2*P) * ‖f‖^2 := by
    rw [← he]
    exact borne_operateur_orthogonal (Haar.mesTranche U V W) hk hsym
      (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β U V W)) hC0 hkb hφ
      (show 1 ≤ P by omega) hexc f hf
  refine ⟨C,hC0,hkb,φ,c,t,hφ,hp,(abs_of_pos hp).symm.trans he,ht,htM,?_⟩
  intro f hf
  have hn := AxePair.tous_pas_noyau (Haar.mesTranche U V W) hsym
      (MassGap.KernelEigen.kmeas (Haar.noyauT_continu β U V W)) hC0 hkb hφ (show 1 ≤ P by omega) (sq_nonneg t) hb f hf
  refine ⟨fun j => ?_, fun lam hf0 hfl => ?_⟩
  · rw [pow_mul t]
    exact hn.2 j
  · have hs : (t^2)^M ≤ σ^2 := by
      rw [← pow_mul, Nat.mul_comm, pow_mul]
      exact pow_le_pow_left₀ (by positivity) htM 2
    have hu := AxePair.puissance (sq_nonneg σ) (abs_nonneg _) (norm_nonneg _) (sq_nonneg t)
      (by omega : 1 ≤ P) hs (valeur_propre_le_of_borne K hf0 hfl (hb f hf))
    rw [Nat.mul_comm 2 M, pow_mul, pow_mul, ← mul_pow] at hu
    exact le_of_sq_le_sq hu (mul_nonneg hσ (pow_nonneg (norm_nonneg _) _))


end Rectangles
end
end Module_SpectreR

-- ==== Part HaarMulti ====
section Module_HaarMulti

noncomputable section
namespace RaccordHaar
open ChaineHaar Real
set_option autoImplicit false

theorem transfert_table {F R : AxeEntier.Table} (h : AxeEntier.Boite F R) :
    NuitAxeEntier.Boite F R := by
  refine ⟨?_, h.perm, h.derniere⟩
  intro a b c
  have P := h.courbe a b c
  exact ⟨P.nn, P.mono, P.carre, P.milieu, P.forme⟩

/-- CONDITIONAL STATEMENT, PART (a): gap on each slice. Let β ≥ 0 and s ≥ 1. If one small box passes the test `CibleMultiple (FHaar β) s`, then on every
periodic slice U × V × W with sides ≥ 260 s the transfer operator satisfies `SortieR` with M = 1 and σ = exp(−0.005526/s − 8.1/L), where L is the largest of
U, V, W. The test and the conclusion have the same β; all lengths are in lattice steps. The rate 0.005526/s does not depend on the slice. -/
theorem vers_transfert (β : ℝ) (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : NuitRectangles.CibleMultiple (Haar.FHaar β) s)
    (U V W : ℕ) (hu : s*260 ≤ U) (hv : s*260 ≤ V) (hw : s*260 ≤ W) :
    Rectangles.SortieR β U V W 1
      (exp (-(5526/1000000)/(s:ℝ) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  obtain ⟨R,h⟩ := Haar.boite_entiere β hβ
  let L := max U (max V W)
  have he : s*260 ≤ L := hu.trans (le_max_left _ _)
  have hj : 4 ≤ L := by omega
  have hU : U ≤ L := le_max_left _ _
  have hV : V ≤ L := (le_max_left _ _).trans (le_max_right _ _)
  have hW : W ≤ L := (le_max_right _ _).trans (le_max_right _ _)
  refine Rectangles.spectreR U V W _ (Real.exp_pos _).le β R h L 1 hj hU hV hW ?_
  let t := -(5526/1000000)/(s:ℝ) - (81/10)/(L:ℝ)
  refine ⟨exp t, (exp_pos _).le, (pow_one _).le, ?_⟩
  have hh : NuitAxePair.long L ≤ L := Nat.sub_le _ _
  have htr := NuitRectangles.borne_trace (transfert_table h) hs hx U V W L L hu hv hw he hh
  rw [Real.exp_nat_mul] at htr
  exact htr.le

end RaccordHaar
end
end Module_HaarMulti

-- ==== Part Seuils ====
section Module_Seuils

/-!
The parameter t is a number used for comparison, not an estimate of the spectrum. The cross inequality applies directly to n, 2n, m, 2m.
-/
noncomputable section
namespace Durees
open NuitAxeEntier Real
set_option autoImplicit false

def prix (f : ℕ → ℝ) (n : ℕ) := 2 * f n - f (2*n)
def deux (t : ℝ) (n : ℕ) := 2 * log (1+t^n) - log (1+t^(2*n))

theorem equiv (f : ℕ → ℝ) {n : ℕ} (hn : 0 < n) (t : ℝ) :
    Bon f (2*n) n t ↔ prix f n ≤ deux t n := by
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  unfold Bon prix deux
  push_cast
  constructor
  · intro h
    apply le_of_mul_le_mul_left _ hn'
    linarith
  · intro h
    linarith [mul_le_mul_of_nonneg_left h hn'.le]

theorem passage {f r : ℕ → ℝ} (p : Profil f r) {n m : ℕ}
    (hn : 2 ≤ n) (ha : n ≤ m) (hb : m ≤ 2*n)
    {t : ℝ} (ht : 0 ≤ t) (ht1 : t < 1)
    (h : prix f n ≤ deux t n) : prix f m ≤ deux t m :=
  (equiv f (by omega : 0 < m) t).mp
    (borne_croisee p hn (by omega : n < 2*n) ha hb
      (by omega : 2*n ≤ 2*m) ht ht1
      ((equiv f (by omega : 0 < n) t).mpr h))

theorem passage_multiple {f r : ℕ → ℝ} (p : Profil f r) {s n m : ℕ}
    (hs : 1 ≤ s) (hn : 2 ≤ n) (ha : n ≤ m) (hb : m ≤ 2*n)
    {t a b : ℝ} (ht : 0 ≤ t) (ht1 : t < 1)
    (hi : a ≤ deux t n) (ho : deux t m ≤ b)
    (h : prix f (s*n) ≤ a) : prix f (s*m) ≤ b := by
  have hscale (k : ℕ) : prix (fun i => f (s*i)) k = prix f (s*k) := by
    simp only [prix]
    rw [show s * (2*k) = 2*(s*k) by ring]
  rw [← hscale] at h ⊢
  exact (passage (p.multiples hs) hn ha hb ht ht1 (h.trans hi)).trans ho

theorem exp_deux {t : ℝ} (ht : 0 ≤ t) (n : ℕ) :
    exp (deux t n) = (1 + t^n)^2 / (1 + t^(2*n)) := by
  unfold deux
  rw [exp_sub, ← show (↑(2:ℕ) : ℝ) = 2 by norm_num, exp_nat_mul,
    exp_log (by positivity), exp_log (by positivity)]

def u : ℝ := 317068 / 1000000
def v : ℝ := 424747 / 1000000

set_option maxHeartbeats 2400000
theorem a6 : 6174/100000 ≤ deux u 3 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold u; norm_num : 0 ≤ u)]
  refine (Real.exp_bound' (by norm_num : (0:ℝ) ≤ 6174/100000) (by norm_num) (n:=8) (by decide)).trans ?_
  norm_num [u, Finset.sum_range_succ, Nat.factorial]

theorem b6 : deux u 4 ≤ 2001/100000 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold u; norm_num : 0 ≤ u)]
  have he := (abs_le.mp (Real.exp_bound (by norm_num : |(2001/100000:ℝ)| ≤ 1) (n:=8) (by decide))).1
  norm_num [u, Finset.sum_range_succ, Nat.factorial] at he ⊢
  linarith only [he]

theorem a8 : 141814/1000000 ≤ deux v 3 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold v; norm_num : 0 ≤ v)]
  refine (Real.exp_bound' (by norm_num : (0:ℝ) ≤ 141814/1000000) (by norm_num) (n:=8) (by decide)).trans ?_
  norm_num [v, Finset.sum_range_succ, Nat.factorial]

theorem b8 : deux v 4 ≤ 63/1000 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold v; norm_num : 0 ≤ v)]
  have he := (abs_le.mp (Real.exp_bound (by norm_num : |(63/1000:ℝ)| ≤ 1) (n:=8) (by decide))).1
  norm_num [v, Finset.sum_range_succ, Nat.factorial] at he ⊢
  linarith only [he]

end Durees
end

end Module_Seuils

-- ==== Part Court ====
section Module_Court

noncomputable section
namespace Durees
open NuitAxeEntier Real NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 2400000

theorem a26 : 181531/1000000 ≤ deux u 2 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold u; norm_num : 0 ≤ u)]
  refine (Real.exp_bound' (by norm_num : (0:ℝ) ≤ 181531/1000000) (by norm_num) (n:=8) (by decide)).trans ?_
  norm_num [u, Finset.sum_range_succ, Nat.factorial]

theorem a28 : 299694/1000000 ≤ deux v 2 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold v; norm_num : 0 ≤ v)]
  refine (Real.exp_bound' (by norm_num : (0:ℝ) ≤ 299694/1000000) (by norm_num) (n:=8) (by decide)).trans ?_
  norm_num [v, Finset.sum_range_succ, Nat.factorial]

def Qc (F : Table) (L n : ℕ) := prix (F L L L) n

def Hyp (F : Table) (s : ℕ) : Prop :=
  Qc F (s*6) (s*3) ≤ 6174/100000 ∨ Qc F (s*8) (s*3) ≤ 141814/1000000 ∨
  Qc F (s*6) (s*2) ≤ 181531/1000000 ∨ Qc F (s*8) (s*2) ≤ 299694/1000000

theorem vers_cible {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s)
    (hc : Hyp F s) : CibleMultiple F s := by
  have p6 := h.courbe (s*6) (s*6) (s*6)
  have p8 := h.courbe (s*8) (s*8) (s*8)
  have but : (Qc F (s*6) (s*4) ≤ 2001/100000 ∨ Qc F (s*8) (s*4) ≤ 63/1000) := by
    rcases hc with h6|h8|h26|h28
    · exact .inl (passage_multiple p6 hs (by decide) (by decide) (by decide)
        (by unfold u; norm_num) (by unfold u; norm_num) a6 b6 h6)
    · exact .inr (passage_multiple p8 hs (by decide) (by decide) (by decide)
        (by unfold v; norm_num) (by unfold v; norm_num) a8 b8 h8)
    · exact .inl (passage_multiple p6 hs (by decide) (by decide) (by decide)
        (by unfold u; norm_num) (by unfold u; norm_num) a26 b6 h26)
    · exact .inr (passage_multiple p8 hs (by decide) (by decide) (by decide)
        (by unfold v; norm_num) (by unfold v; norm_num) a28 b8 h28)
  simpa only [CibleMultiple, Qc, prix, show 2*(s*4)=s*8 by ring] using but

theorem douze {F R : Table} (h : Boite F R)
    (hc : 2 * F 12 12 12 6 - F 12 12 12 12 ≤ 6174/100000) : CibleMultiple F 2 :=
  vers_cible h (by decide : 1 ≤ 2) (.inl hc)

theorem seize {F R : Table} (h : Boite F R)
    (hc : 2 * F 16 16 16 6 - F 16 16 16 12 ≤ 141814/1000000) : CibleMultiple F 2 :=
  vers_cible h (by decide : 1 ≤ 2) (.inr (.inl hc))

end Durees
end
end Module_Court

-- ==== Part Sept ====
section Module_Sept
noncomputable section
namespace Durees
open NuitAxeEntier Real NuitRectangles
set_option autoImplicit false
def u7 : ℝ := 5630885 / 10000000
def v7 : ℝ := 6517262 / 10000000

set_option maxHeartbeats 2400000
theorem a76 : 35257/1000000 ≤ deux u7 7 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold u7; norm_num : 0 ≤ u7)]
  refine (Real.exp_bound' (by norm_num : (0:ℝ) ≤ 35257/1000000) (by norm_num) (n:=8) (by decide)).trans ?_
  norm_num [u7, Finset.sum_range_succ, Nat.factorial]

theorem b76 : deux u7 8 ≤ 2001/100000 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold u7; norm_num : 0 ≤ u7)]
  have he := (abs_le.mp (Real.exp_bound (by norm_num : |(2001/100000:ℝ)| ≤ 1) (n:=8) (by decide))).1
  norm_num [u7, Finset.sum_range_succ, Nat.factorial] at he ⊢
  linarith only [he]

theorem a78 : 94976/1000000 ≤ deux v7 7 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold v7; norm_num : 0 ≤ v7)]
  refine (Real.exp_bound' (by norm_num : (0:ℝ) ≤ 94976/1000000) (by norm_num) (n:=8) (by decide)).trans ?_
  norm_num [v7, Finset.sum_range_succ, Nat.factorial]

theorem b78 : deux v7 8 ≤ 63/1000 := by
  apply exp_le_exp.mp
  rw [exp_deux (by unfold v7; norm_num : 0 ≤ v7)]
  have he := (abs_le.mp (Real.exp_bound (by norm_num : |(63/1000:ℝ)| ≤ 1) (n:=8) (by decide))).1
  norm_num [v7, Finset.sum_range_succ, Nat.factorial] at he ⊢
  linarith only [he]


def HypSept (F : Table) (k : ℕ) : Prop :=
  Qc F ((2*k)*6) (k*7) ≤ 35257/1000000 ∨ Qc F ((2*k)*8) (k*7) ≤ 94976/1000000

theorem sept {F R : Table} (h : Boite F R) {k : ℕ} (hk : 1 ≤ k)
    (hc : HypSept F k) : CibleMultiple F (2*k) := by
  have p6 := h.courbe ((2*k)*6) ((2*k)*6) ((2*k)*6)
  have p8 := h.courbe ((2*k)*8) ((2*k)*8) ((2*k)*8)
  have but : (Qc F ((2*k)*6) (k*8) ≤ 2001/100000 ∨ Qc F ((2*k)*8) (k*8) ≤ 63/1000) := by
    rcases hc with h6|h8
    · exact .inl (passage_multiple p6 hk (by decide) (by decide) (by decide)
        (by unfold u7; norm_num) (by unfold u7; norm_num) a76 b76 h6)
    · exact .inr (passage_multiple p8 hk (by decide) (by decide) (by decide)
        (by unfold v7; norm_num) (by unfold v7; norm_num) a78 b78 h8)
  simpa only [CibleMultiple, Qc, prix, show (2*k)*4=k*8 by ring,
    show (2*k)*8=2*(k*8) by ring] using but

theorem sept_fixe {F R : Table} (h : Boite F R)
    (hc : 2 * F 12 12 12 7 - F 12 12 12 14 ≤ 35257/1000000 ∨
          2 * F 16 16 16 7 - F 16 16 16 14 ≤ 94976/1000000) : CibleMultiple F 2 :=
  sept h (by decide : 1 ≤ 1) hc
end Durees
end
end Module_Sept

end D4
