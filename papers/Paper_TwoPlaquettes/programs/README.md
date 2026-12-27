# Two plaquettes on a common link

Working preprint, 27 December 2026. Language models wrote the argument. Two further language models, working separately, redid the proofs and checked the sources. No human expert has reviewed it.

The estimate concerns the conditional maximal correlation of two real traces on a three-dimensional lattice. The environment is frozen before taking the supremum, and the bounds average over that environment. The loss is not a sign of a mass gap: a free massless field with three components shows a similar loss, and the note says so. No claim is made about a mass gap.

## Files

* two-plaquettes-common-link.pdf is the note, two-plaquettes-common-link.tex its self-contained source (latexmk -pdf two-plaquettes-common-link.tex).
* fold_check.py computes finite-degree correlations for fixed fields, first table of Section 7. fold_check.output.txt is a reference run.
* fold_sampler.c is a heat bath for the Wilson law on small tori. fold_tail.py uses it to sample the loss, second table of Section 7. fold_tail.output.txt is a reference run.

## Reproducing the numerical checks

With NumPy and SciPy, from this directory:

    OPENBLAS_NUM_THREADS=1 python3 -I -B fold_check.py
    cc -O2 -o fold_sampler fold_sampler.c -lm
    OPENBLAS_NUM_THREADS=1 python3 -I -B fold_tail.py

The first program takes a few seconds, the second about ten minutes on one core. Both are numerical checks. The proofs in Sections 3 to 6 do not depend on them.
