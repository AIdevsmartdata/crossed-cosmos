# Stiffness of a three-dimensional Wilson slab with two fixed faces

Version 1.0, 27 December 2026. The statements and proofs were found, written and checked by large language models of two companies, under the direction of the author. No mathematician has reviewed the text and it is not peer reviewed. No statement from an unrefereed source is used as an input to a proof.

Theorem 1.1 bounds the cost of a constant twist on a square slab with two identity faces and arbitrary side walls. Section 4 describes pointwise obstructions. Theorem 5.2 proves a vertical area law in three dimensions for sufficiently large β under the stated spacing and period conditions. The stiff planes have coupling at least s times the sixth power of the scale in (5.2). This requirement is exponential in β/s. Even at δ = 1, the spacing condition admits an integer s only from β about 2.41 × 10⁷ onwards. The proof gives no explicit upper bound on the sufficient threshold for β.

Section 5.6 also gives a bound for every positive integer spacing s. In that case the scale can be taken exponential in β, with the corresponding stronger assumptions on the stiff coupling and spatial periods. The large-coupling isotropic regime remains open.

The two variance gains are Theorem 5.1. Appendices A to E prove them for the joint cell law, including the interior gauge fields. The method adapts unrefereed preprints by OpenAI and Liu. The proof of Theorem 5.2 uses the slab argument of Durhuus and Fröhlich, rotations of the wall data and disagreement percolation. The modified edge model in Section 5.7 is separate. The abelian comparison in Section 5.8 specifies the hypothesis on the XY model needed for its consequence.

Section 6 proves an upper bound on the full periodic transfer gap for finite subgroups of SU(2) containing the negative identity. The proof uses winding observables with nontrivial electric character.

## Reproduction

The archive contains the PDF and a single LaTeX source with inline references. In the extracted directory run

    latexmk -pdf -interaction=nonstopmode -halt-on-error texte_4_v2.tex

The optional check_rectangles.py uses the Python standard library. The second check, check_gains.py, also requires NumPy. Run

    python3 -I -B check_rectangles.py
    python3 -I -B check_gains.py

The corresponding .out files give the expected outputs. The checks exercise finite algebraic identities and examples. They do not prove the uniform estimates.
