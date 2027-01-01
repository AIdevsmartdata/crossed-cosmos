# Asymptotic freedom of a flux response in lattice gauge theory: one loop in every box

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.2, CC BY 4.0. DOI 10.5281/zenodo.25865694.

Zenodo: [10.5281/zenodo.25865694](https://doi.org/10.5281/zenodo.25865694)

In SU(2) Wilson lattice gauge theory in dimension two, three or four, take the cylinder [0,a]×[0,b]×T, T a torus, with a frozen flat lateral wall, and let K be the second derivative of its free energy with respect to the holonomy of the wall. Classically K = β|T|/(ab). The article proves:

1. K = β|T|/(ab) − C + O(1/β) as β tends to infinity, with an exact formula for C, and C > 0 for all a, b with ab > 1 and every torus. There is no restriction on the closed loops formed by the free links.
2. Cutting the rectangle by a frozen flat wall always raises the stiffness at this order: 1/K(a,b₁+b₂) > 1/K(a,b₁) + 1/K(a,b₂) for large β. In particular (ab/|T|)K decreases when a side is doubled at fixed torus, and the normalized coefficient C̃ = (ab/|T|)C increases by at least 1/(10ab) when b is doubled.
3. In four dimensions (ab/|T|)C ≥ (11/(3π²)) log min(a,b) − c, uniformly in the torus. The coefficient is the one of asymptotic freedom.
4. Doubling the whole box. For hypercubes of side R let C(R) be the normalized coefficient. Then C(2R) − C(R) > 0.019 for every R ≥ 1, and the difference tends to (11/(3π²)) log 2. For R ≤ 15 the proof uses a finite computation with integers.
5. Finite β. For large β the error is at most β^(−1/5), uniformly for boxes of at most β^(1/18) sites. For hypercubes the normalized response decreases by at least 0.018 at each doubling of the whole box, as long as the doubled box has at most β^(1/8) sites.

6. All of this holds for every compact connected semisimple gauge group, every faithful representation in the action and every direction of the flux. The coefficient becomes (11/(3π²))A with A = −Tr(ad X)²/8, which is the running of the coupling for that group. For SU(N) in the defining representation A = N²|X|²/4.

Nothing is proved for larger boxes at fixed β. There is no area law and no mass gap here, and no statement on the continuum limit.

## Files

* [Article](one-loop-flux-response.pdf). Section 1 gives the definitions and the results, Sections 2 to 5 the proofs of the first two theorems, Section 6 the logarithm, Section 7 the doubling of the whole box, Section 8 growing boxes, Section 9 the other gauge groups, Section 10 checks and limits.
* [Sources and programs](source-and-programs/). Compile oneloop.tex three times with pdflatex, shell escape disabled. The programs need Python 3.10; only one_loop.py, independent_check.py and sun_hessian.py need numpy. cubes_certificate.py encloses C(R) for the sizes needed in the proof, with integer arithmetic only, in about ten seconds. cubes_constants.py checks the numerical constants of Section 7. one_loop.py, independent_check.py and sun_hessian.py are floating point checks and not part of the proofs. sun_hessian.py compares the coefficient for SU(3) and SU(4) with the Hessian of the action on 9 cases.

* [Lean 4 sources](lean-proofs/), 32 files for Lean 4.32.0 with Mathlib, without `sorry` and with the three standard axioms. For all sizes a, b and every torus with at most two periods they prove the comparison of spin and orbit at each fixed proper time, the strict cut inequality at each fixed proper time, the convergence of the integral that defines C, C > 0 for ab > 1, the strict superadditivity of b²C, and the explicit bound C̃(a,2b) − C̃(a,b) ≥ 1/(20ab), where C̃ = (ab/|T|)C. The inequality for 1/K is proved with the expansion in 1/β as a hypothesis. The archive contains the replay by the official checker and the run of the independent checker `nanoda`. The reduction of the Wilson integral to determinants, the logarithm, the doubling of the whole box, the finite-β statements and the general gauge groups are not formalized.

Version 1.0 (DOI 10.5281/zenodo.25864632) treated SU(2) only. Version 1.1 (DOI 10.5281/zenodo.25865306) added the other gauge groups and a first Lean proof. Version 1.2 extends the Lean part, simplifies two steps of the proof of Theorem 2 and adds the explicit gain 1/(10ab). The constant proved in Lean is 1/(20ab).

## Earlier work

The sign and the size of the one-loop coefficient in infinite volume are classical (Gross and Wilczek, Politzer; Nielsen and Hughes for the interpretation by the spin of the gluon). Finite-volume couplings defined by the response to boundary fields are due to Lüscher, Narayanan, Weisz and Wolff. A stiffness of four-dimensional cells with fixed walls, with its expected decrease at each doubling, was discussed by A. Canli (github.com/arhancanli/yang-mills-mass-gap, 22 December 2026), who suggested the one-loop computation for flat walls as a first test. One-loop coefficients with a definite sign at every lattice size are known for the energy splitting in twisted tubes (Bo Chen and Jinchen He, Physics Commons, contributions 6909 and 15432). The article makes no claim of priority.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the programs were found and written by large language models of several companies, and checked by other runs of such models. The remark on massive fluctuations was prompted by a question of the author. No mathematician has reviewed the text and it is not peer reviewed.
