# Program, data and checks for one article

These files belong to the article *Two inequalities on periodic boxes of one size, and a spectral gap in three dimensions* by Kévin Rémondière (ORCID 0009-0008-2443-7166).

Copyright 2026 Kévin Rémondière. Licence: Apache License 2.0 for the programs ([LICENSE](kvu3d-1.0.0/LICENSE)), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) for the documentation and the data.

| Folder or file | Content | What you need |
|---|---|---|
| `kvu3d-1.0.0/` | the program, the plans and the analysis of the Monte Carlo measurements. Start with [its README](kvu3d-1.0.0/README.md). | g++ and make, or an NVIDIA card with nvcc; Python 3.10 or later with NumPy; mpmath for the tests |
| `data/` | the data of the measurements, with a README of their own | Python 3.10 or later with NumPy, to recompute the results |
| `comparison/` | the two short runs compared with public values of another project (end of Section 5); `python3 compare.py` recomputes them | Python 3 with NumPy |
| `checks/check_theorem1.py`, `check_theorem5.py` | numerical check of the constants in the proofs of Theorems 1 and 5 of the article. | Python 3 with mpmath, half a minute |
| `checks/larger_constants.py`, `larger_constants_second.py` | the numerical part of the proof of Theorem 7 (Section 8): two programs written separately, interval arithmetic | Python 3 with mpmath, about five minutes each |
| `checks/independent_table1.py`, `independent_table3.py`, `independent_intervals.py` | a third check of Tables 1 and 3, written by the language model which refereed the article and without the other programs in view. It takes the numbers printed in Table 1 as exact inputs and has its own interval arithmetic | Python 3 only, a few minutes |
| `collect_data.py` | the script which writes the folder `data/`. `python3 collect_data.py --verify data` compares the files with their checksums and recomputes the reports. | Python 3.10 or later with NumPy |

The measurements estimate the two numbers α and φ of Theorem 1 for SU(2) lattice gauge theory. They prove neither of the two inequalities.

The programs for the constants in `checks/` do not use kvu3d and do not depend on the measurements.

To repeat the checks of the constants:

    cd checks
    python3 check_theorem1.py | diff - check_theorem1.output.txt
    python3 check_theorem5.py | diff - check_theorem5.output.txt
    python3 larger_constants.py --full | diff - larger_constants.output.txt
    python3 larger_constants_second.py | diff - larger_constants_second.output.txt
    python3 independent_table1.py | diff - independent_table1.output.txt
    python3 independent_table3.py | diff - independent_table3.output.txt

No output means that the results are equal to the archived ones. The docstrings say what is checked and what is not. Tested with Python 3.14 and mpmath 1.3.

The questions, ideas and intuitions of the author, given as prompts, guided the work. The programs and the documentation were written and checked by large language models, Claude (Anthropic) and Codex (OpenAI). The README of kvu3d gives details. No human referee has reviewed them.

## Additional checks in version 1.1

After extracting both archives in the same folder, run the following in checks/.
Use Python 3.10 or later with assertions enabled and a GCC or Clang compiler
with unsigned 128-bit integer support for the spin sums.

    python3 -I TEST3D_ising_v11.py | diff - TEST3D_ising_v11.sortie.txt
    python3 -I independent_table3.py 0.0300 0.1259 64 | diff - pair64.output.txt
    python3 -I path_audit.py ../data | diff - path_audit.csv
    python3 -I path_audit.py ../data --tex | diff - path_audit.sortie.txt

The first command encloses the finite spin sums in Section 5 with directed
rounding. The second checks the example after Table 3. In this version the
intermediate upper bounds for the pieces are rounded upwards for display.
The last two commands read the nine main reports, check the two cycle
residuals and the reconstructed observables, and reproduce the new panels
in Section 5. The CSV lists the path estimates, then both residuals and
the reconstructed log partition ratios with propagated standard errors.
No simulation is required for these checks.
