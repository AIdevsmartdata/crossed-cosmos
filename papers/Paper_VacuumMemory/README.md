# How much does a gauge vacuum remember? Information shared by two opposite sections of a periodic box and the spectral gap

- Version 1.3, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25716011](https://doi.org/10.5281/zenodo.25716011) (previous version: [10.5281/zenodo.25713213](https://doi.org/10.5281/zenodo.25713213))
- Licence: CC BY 4.0

Changes in version 1.3. Section 1 now credits A. Canli for the order-1/2 Rényi formulation of the lower information bound and a sufficient condition for a gap in terms of total variation. The theorems, proofs and numbering are unchanged.

Changes in version 1.2. Earlier work on the same quantity is now credited: the test of SYLforge (public since 12 December 2026) in the abstract and in Sections 1 and 8, and the bounds of N. Abdul-Hadi (15 December 2026) and A. Ursachi (27 December 2026) in Section 1; versions 1.0 and 1.1 had missed them. A Lean 4 check of the implication for SU(2) is cited. The theorems, the proofs and the numbers are unchanged.

Changes in version 1.1. Earlier work on the partition function of a fixed box is now credited in Section 7 (D. Titov, contribution 6454, and H. Sun, contribution 7281, to the OpenRSI Physics Commons). The theorems, the proofs and the numbers are unchanged.

We study the Shannon mutual information of the complete spatial link records half a period apart on a Euclidean lattice. In four-dimensional Wilson theory a bound of 0.034 nat on one periodic box of sides n, 2n, 2n, 2n, with n divisible by four, implies a transfer gap of at least 1/(5n) on all even rectangular sections with sides at least 2n. SYLforge proposed a test on the same quantity before us, with 0.029 nat for even n ≥ 256; we raise the threshold and allow every positive multiple of four. The paper includes a three-dimensional variant, an orientation lost by incomplete measurements, examples involving free radiation, flat connections and coexisting phases, and a restriction on any rule that links a box to the box twice as large.

It remains open whether cold four-dimensional SU(2) satisfies the sufficient bound at weak coupling on the required growing boxes. There is no continuum construction or solution of the Yang–Mills mass gap problem here.

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.

## Files

- `gauge-vacuum-memory.pdf` is the article. Its second page compares the geometries and the different limits. Section 5.1 explains how a single binary prediction can exclude the sufficient bound on a specified box.
- `latex-source.zip` contains the sources. `gauge-vacuum-memory.tex` reads `bits_proof.tex`, `three.tex`, `signs.tex`, `light.tex`, `other_examples.tex`, `fixed_box.tex` and `refs.tex`.
- `gauge-vacuum-memory-single-file.tex` contains the same text in a single source file. To build either version, run pdfLaTeX three times on the selected file. For example, each pass on the master file uses

      pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode gauge-vacuum-memory.tex

- `programs.zip` contains `light.py`, which reproduces the free-field sums in Section 7 using interval arithmetic with Python 3 and mpmath. Run `python3 light.py`. The output is recorded in `light.out.txt`. The analytic bound on omitted terms is given in the paper. These calculations concern free Gaussian modes with the constant spatial modes excluded.

All spectral thresholds in the paper are in natural logarithm units unless explicitly given in bits. The free light example reports shared information between two field configurations. No value per photon is assigned.
