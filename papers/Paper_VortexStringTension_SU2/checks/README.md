# Control programs

Only the upper bounds of `certificate_upper_bounds.py` are in exact integer arithmetic; all other programs use floating point numbers and prove nothing.

Run the Python programs with `python3 -I name.py`. They need numpy, except `certificate_upper_bounds.py` and `thresholds_of_the_proof.py` (standard library only); `check_one_site_proof_minimum.py`, `least_action_by_lbfgs.py` and `count_minimizers.py` also need scipy. The C programs need gcc and `-lm`. The exact commands are in the head of each program and in the output files. Each run takes under ten seconds. The file `name.output.txt` holds the runs. Numbers of the results refer to the draft `vortex.pdf`.

Three programs read fields that `least_action_by_cooling.c` writes; run it first (see their heads). `prefactor_gaussian.py` and `count_minimizers.py` run in several passes.

| Program | What it checks | What it does not prove |
|---|---|---|
| `certificate_upper_bounds.py` (data `cert_N2.json`, `cert_N3.json`, `cert_N4.json`) | Upper bounds on S*(2), S*(3), S*(4) quoted in Section 1, from explicit rational fields, in exact integer arithmetic. | No lower bound, and not that these are the minima. It verifies the given fields; it does not construct them. |
| `check_traces_and_chessboard_toy.py` | Finite model with exact sums: symmetry M <-> t, Lemma 3(a), (c), (d), chessboard step of Lemma 5 on a 2x2 torus, identity behind (20), exponent 2. | One toy model (N = 1, links in {1, i, -1, -i}); not the constant of Lemma 5. |
| `check_good_plaquettes_and_cut.py` | (10), sum of S_q, (24), constants of Lemmas 6, 7, 8, construction of Lemma 9, the values of the sum of k(x). | Random or cooled fields only. In the test of Lemma 9 here the ring is not made of good plaquettes (see `check_cut_on_good_rings.py` for that). The sum of k(x) for N = 4 is 8.36 here, on an n = 8 field; the value 8.33 of the n = 12 field of the table is given by `least_action_by_lbfgs.py 4 12 1 0.3`. |
| `check_cut_on_good_rings.py` | Construction of Lemma 9 under its hypothesis (ring of good plaquettes): the bound (17) on 360 random cuts, N = 1, 2, 3. | Nearly flat random fields with thin vortices only; the observed ratios are far below A_2. |
| `check_total_flux_and_identities.py` | Lemma 10 on random fields with defects, the 2x2 square and six-face identities, identity (31), (22) against the full product. | Random draws on small tori; identities only. |
| `check_charge_by_projection.py` | Projection of Lemma 18: charge of a cell for constant abelian and small random fields. | One cell; quadrature and finite differences. Not the inequality (33). |
| `check_charge_of_vortices.py` | Q close to 1/2 in absolute value on cooled vortices, N = 3 and 4. | Quadrature with K = 3 or 4; not that Q is in 1/2 + Z. |
| `check_one_site_proof_minimum.py` | Minimum 2 of the reduced action in the proof of Proposition 16(a). | A numerical search; it can miss minima. |
| `check_one_site_proof_terms.py` | The action is at least the reduced action, term by term, and the number of frustrated plaquettes is odd (N = 1). | Random fields only; time-limited, the counts vary between machines. |
| `check_laplace_limit.py` | Formula (22) of Lemma 15 against direct determinants. | N = 1, 2 and small n; not the Laplace limit itself. |
| `thresholds_of_the_proof.py` | The values of beta quoted in Section 9 from which Proposition 12 is not trivial. | Evaluates the constants of the proof; it does not check them. |
| `least_action_of_a_vortex.c` | The table of least actions in Section 1 (descent). | Upper values in floating point; a local minimum is possible. For N = 5 the run is shortened to 2000 iterations. |
| `least_action_by_cooling.c` | Second method for the same actions, and input fields for two checks. | As above. Run here for N <= 4 only, on the tori shown in its output (for N = 4, n = 8 and not 12). |
| `least_action_by_lbfgs.py` | Third method for the least actions (N <= 4), and the sum of k(x) on these fields. | Upper values in floating point; a local minimum is possible. The N = 4 run stops on a time limit. |
| `count_minimizers.py` | The 16 minimizers per position of the vortex for N = 2, n = 6 (Section 9). | Random search; it shows 16 classes found, not that there are no others. The number of draws varies between machines. |
| `prefactor_gaussian.py` | The Gaussian values of Section 9: e^12.40 for N = 2, n = 6, and the ratio 22.4 for N = 1. | First order around the minima, Hessian by finite differences; the number 16 is an input. |
| `measure_tension_N.c` | The measurement of Section 9 for N = 2, n = 6. | Monte Carlo on one small torus; time-limited, the numbers agree with the text only within the errors. |
| `measure_tension_one_site.c` | The measurement of Section 9 for N = 1, n = 6. | As above; the lines at beta <= 2.5 are dominated by noise. |
