import NuitGazCopies
import NuitWilsonMarques

/-!
All temporal links remain present in a marked experiment. Reindexing
the whole field first, before integrating the step variables, permits
arbitrary common readings whose supports are handled separately.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns.Bare
open PlanLean2 MeasureTheory ChaineHaar Disk Disk.Wilson
open scoped BigOperators Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 850000
set_option maxRecDepth 4096

abbrev Pile (k N M v : ℕ) := Fin v → X k (layout N M) × U k (layout N M)
def pileLaw (k : ℕ) (L : Fin 3 → ℕ) [∀ i, NeZero (L i)] (v : ℕ) :=
  Measure.pi fun _ : Fin v => (μ k L).prod (ν k L)
def pileWeight (k : ℕ) (L : Fin 3 → ℕ) [∀ i, NeZero (L i)]
    (β : ℝ) {v : ℕ} (z : Fin v → X k L × U k L) :=
  ∏ t, step k L β (z t).1 (z t).2 (z (finRotate v t)).1

def tick : (v : ℕ) → [NeZero v] → Fin v ≃ ZMod v
  | 0, h => (h.out rfl).elim
  | _+1, _ => Equiv.refl _

variable {N M v k : ℕ}

section Index
variable [NeZero v]

def pack (q : Field (sides N M v) k) : Pile k N M v :=
  fun t => (fun a => tranche (q a) (tick v t), fun a => montant (q a) (tick v t))

def unpack (z : Pile k N M v) : Field (sides N M v) k :=
  fun a l =>
    let p := (liensTemps (sides N M v)).symm l
    let t := (tick v).symm p.1
    Sum.elim ((z t).1 a) ((z t).2 a) p.2

theorem unpack_space (z : Pile k N M v) (a : Fin k) (t : Fin v)
    (l : Lien (layout N M)) :
    tranche (unpack z a) (tick v t) l = (z t).1 a l := by
  change unpack z a (liensTemps (sides N M v) (tick v t, Sum.inl l)) = _
  simp only [unpack, Equiv.symm_apply_apply]
  rfl

theorem unpack_time (z : Pile k N M v) (a : Fin k) (t : Fin v)
    (y : Site (layout N M)) :
    montant (unpack z a) (tick v t) y = (z t).2 a y := by
  change unpack z a (liensTemps (sides N M v) (tick v t, Sum.inr y)) = _
  simp only [unpack, Equiv.symm_apply_apply]
  rfl

theorem pack_unpack (z : Pile k N M v) : pack (unpack z) = z := by
  funext t
  exact Prod.ext (funext fun a => funext (unpack_space z a t))
    (funext fun a => funext (unpack_time z a t))

theorem unpack_pack (q : Field (sides N M v) k) : unpack (pack q) = q := by
  funext a l
  obtain ⟨⟨t,e⟩,rfl⟩ := (liensTemps (sides N M v)).surjective l
  obtain ⟨t,rfl⟩ := (tick v).surjective t
  cases e with
  | inl l => exact unpack_space (pack q) a t l
  | inr y => exact unpack_time (pack q) a t y

theorem unpack_measurable : Measurable (unpack (k := k) (N := N) (M := M) (v := v)) := by
  refine measurable_pi_lambda _ fun a => measurable_pi_lambda _ fun l => ?_
  obtain ⟨⟨t,e⟩,rfl⟩ := (liensTemps (sides N M v)).surjective l
  obtain ⟨t,rfl⟩ := (tick v).surjective t
  cases e with
  | inl l =>
    change Measurable fun z : Pile k N M v => tranche (unpack z a) (tick v t) l
    simp only [unpack_space]
    exact (measurable_pi_apply l).comp
      ((measurable_pi_apply a).comp (measurable_fst.comp (measurable_pi_apply t)))
  | inr y =>
    change Measurable fun z : Pile k N M v => montant (unpack z a) (tick v t) y
    simp only [unpack_time]
    exact (measurable_pi_apply y).comp
      ((measurable_pi_apply a).comp (measurable_snd.comp (measurable_pi_apply t)))

end Index

section Volume
variable [NeZero v] [∀ i, NeZero (layout N M i)] [∀ i, NeZero (sides N M v i)]

theorem pack_preserving (k : ℕ) :
    MeasurePreserving pack (du (sides N M v) k) (pileLaw k (layout N M) v) := by
  obtain ⟨n,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (NeZero.ne v)
  let A := Lien (layout N M) → S.El
  let B := Site (layout N M) → S.El
  let ρ := Measure.pi fun _ : Lien (layout N M) => haarP S.El
  let τ := Measure.pi fun _ : Site (layout N M) => haarP S.El
  haveI : IsProbabilityMeasure ρ := by unfold ρ; infer_instance
  haveI : IsProbabilityMeasure τ := by unfold τ; infer_instance
  have one := (measurePreserving_arrowProdEquivProdArrow A B (Fin (n+1))
    (fun _ => ρ) (fun _ => τ)).symm.comp
    (mesure_tranches (haarP S.El) (sides N M (n+1)))
  have two := measurePreserving_pi (fun _ : Fin k =>
    Measure.pi fun _ : Lien (sides N M (n+1)) => haarP S.El)
    (fun _ => Measure.pi fun _ : Fin (n+1) => ρ.prod τ) (fun _ => one)
  have three := transpose_preserving (Fin k) (Fin (n+1)) (ρ.prod τ)
  have four := measurePreserving_pi
    (fun _ : Fin (n+1) => Measure.pi fun _ : Fin k => ρ.prod τ)
    (fun _ => (μ k (layout N M)).prod (ν k (layout N M)))
    (fun _ => measurePreserving_arrowProdEquivProdArrow A B (Fin k)
      (fun _ => ρ) (fun _ => τ))
  exact four.comp (three.comp two)

theorem unpack_preserving (k : ℕ) :
    MeasurePreserving unpack (pileLaw k (layout N M) v) (du (sides N M v) k) := by
  let e : Field (sides N M v) k ≃ᵐ Pile k N M v :=
    ⟨⟨pack,unpack,unpack_pack,pack_unpack⟩,(pack_preserving k).measurable,unpack_measurable⟩
  exact MeasurePreserving.symm e (pack_preserving k)

omit [∀ i, NeZero (layout N M i)] [∀ i, NeZero (sides N M v i)] in
theorem tick_rotate (t : Fin v) : tick v (finRotate v t) = tick v t + 1 := by
  obtain ⟨n,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (NeZero.ne v)
  exact finRotate_apply (n := n+1) t

theorem density_pack (β : ℝ) (q : Field (sides N M v) k) :
    density β false q = pileWeight k (layout N M) β (pack q) := by
  unfold density pileWeight step
  rw [Finset.prod_comm (s := (Finset.univ : Finset (Fin v)))]
  refine Finset.prod_congr rfl fun a _ => ?_
  have h := dens_cycle (N := sides N M v) (wt_poids β).pos negOne_comm
    (κ := flux false) (s := fun _ => false) (m := wall)
    (by decide) (fun i j => rfl) (q a)
  refine Eq.trans h (Eq.symm ?_)
  refine Fintype.prod_equiv (tick v) _ _ fun t => ?_
  simp only [pack,tick_rotate]
  unfold bord
  split_ifs
  · rw [torsion_nulle]
    rfl
  · rfl

theorem raw_pile (β : ℝ) (F : Field (sides N M v) k → ℝ) :
    (∫ q, density β false q * F q ∂du (sides N M v) k) =
      ∫ z, pileWeight k (layout N M) β z * F (unpack z) ∂pileLaw k (layout N M) v := by
  let e : Field (sides N M v) k ≃ᵐ Pile k N M v :=
    ⟨⟨pack,unpack,unpack_pack,pack_unpack⟩,(pack_preserving k).measurable,unpack_measurable⟩
  have he : MeasurePreserving e (du (sides N M v) k) (pileLaw k (layout N M) v) :=
    pack_preserving k
  rw [← he.integral_comp']
  exact integral_congr_ae (Filter.Eventually.of_forall fun q => by
    change density β false q * F q =
      pileWeight k (layout N M) β (pack q) * F (unpack (pack q))
    rw [unpack_pack, density_pack])

theorem marked_pile (hN : 0 < N) (hM : 0 < M) (hv : 0 < v) (β : ℝ)
    (f : View N k → ℝ) (E : Mark) :
    marked β f E M v = ∫ z, pileWeight k (layout N M) β z *
      prodOn (insertion β f) E (unpack z) ∂pileLaw k (layout N M) v := by
  rw [raw hN hM hv]
  exact raw_pile β _

end Volume
#print axioms marked_pile
end YM.Copies.TwoSigns.Bare
