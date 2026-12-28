# Programs for "What a proof of the mass gap of SU(2) lattice gauge theory in three dimensions has to use"

These programs check formulas of the article on small cases and compute the numbers in Tables 1 and 2. The proofs do not depend on them, except for a few values of elementary functions in the proof of Proposition 4.5 (`u1_box.py`, part 2), which can also be checked by hand.

Python 3 with numpy, scipy and mpmath. Each program has a description and its command at the top. The output of `name.py` is `name.out`.

    PYTHON=python3 bash run_all.sh

runs everything in about forty minutes with four processes. The longest one is `layer_simulation.py`; without the size L = 64 everything takes about ten minutes. All outputs were produced twice and agree exactly, except for the column with the running time in `removed_characters.out`; the lines for L = 64 were produced once.

| Program | Statement of the article | What it does | Random numbers |
|---|---|---|---|
| `handles.py` | Proposition 3.1 | mean of one loop with 0, 1, 2, 3 handles, by quadrature | only to check one integral |
| `u1_limit.py` | Theorem 4.1 | SU(2) with added cells against U(1): one site with two loops, and one plaquette with the bound (4.3) | no |
| `subgroups.py` | Theorem 4.2 | relations, the 16 quaternions z, products of cyclic groups | no |
| `u1_box.py` | Proposition 4.5 | formula (4.4) against a direct sum, numbers of the proof, limit of alpha(n) | no |
| `removed_characters.py` | Theorem 5.1, Table 1 | correlation lengths on the set X in multiple precision | no |
| `removed_proof.py` | Section 5.3 and 5.4 | the estimates of the proof on a grid of angles | no |
| `removed_variants.py` | Remark 5.6 | pipe alone, X, X with the central plaquettes | no |
| `removed_simulation.py` | Section 5.2 | direct simulation of SU(2) on X against the reduction to one angle per height | yes, with standard errors |
| `periodic_set.py` | Corollary 5.4 | the periodic set Y and its symmetries | no |
| `modulated_z2.py` | Theorem 6.1 | columns of coarse cubes for finite b and R against the Z_2 gauge theory | no |
| `modulated_geometry.py` | Section 6, Corollary 6.2(a) | counts, disjoint pipes, symmetries, the map that changes four signs | no |
| `duality.py` | Corollary 6.2(b), relation (6.5) | enumeration on a box of 2 x 2 x 1 cubes | no |
| `layer_checks.py` | Theorem 7.1 | holonomies, reflections, counts and constants | no |
| `layer_simulation.py` | Theorem 7.1 | illustration at β = 2: the layer between two curved planes and between two flat planes | yes, with standard errors |

The results are in double precision or, for `handles.py`, `u1_limit.py` (second part) and `removed_characters.py`, in multiple precision. They are not certified by interval arithmetic.

The programs were written by large language models under the direction of the author.
