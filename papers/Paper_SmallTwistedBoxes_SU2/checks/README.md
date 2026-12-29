# Control programs

These programs use floating point numbers. They test identities and constants on small boxes. They prove nothing.

Run each one with `python3 -I name.py`. All need numpy; `check_spectrum_one_site_3d.py` also needs scipy. Each takes under ten seconds. The file `name.output.txt` holds one run. Numbers of the results refer to the draft `small_boxes.pdf`.

| Program | What it checks | What it does not prove |
|---|---|---|
| `check_test_and_gaussian_value.py` | Doubling recursion behind Theorem 2 and the numbers in its proof; Gaussian value of y (Lemma 14, formula (33)). | Not Theorem 2 nor the bound of Lemma 14; its numerical threshold is not the 0.1165 of the theorem. |
| `check_small_action_theorem_4d.py` | Lemma 4(a), (b), identities (9) and (12), bounds (11), (13), (14), (15), sample constants of Lemma 5. | Not Theorem 8 nor Proposition 6; random fields and lowest modes only. |
| `check_landau_gauge_identity.py` | Identity and constant 33 in the proof of Lemma 9. | Random draws only; the observed ratios are far below 33. |
| `check_lemmas_4d.py` | Lifting of Section 4, identity (20), derivative (17) and trace in Lemma 10, a second moment (Proposition 13), formulas (23) and (33). | No inequality in general; random fields on tiny boxes only. |
| `check_laplace_step_4d.py` | Lemma 7(a), (c), the cubic tensor bound, Step 1 of Proposition 13, the 1/beta coefficient by sampling. | Not Proposition 13 nor uniformity in N. |
| `check_wick_coefficient_4d.py` | The coefficients of 1/beta quoted in Section 6 (Wick's formula, no sampling), and their near cancellation in y. | First order in 1/beta only, N <= 6. |
| `check_minima_4d.py` | Final actions under gradient descent (Proposition 6), identities (29), variance (31) on one site, Lemma 12 on a disc. | Descent finds only some critical points; one box for (31); two dimensions for Lemma 12. |
| `check_two_gauges_4d.py` | (1/2) Z_0 exp(-N) at finite beta in two gauges: constant in (22), boxes of 1, 3 and 4 sites. | Statistical agreement only, nothing at larger sizes. Time-limited sampling: results vary between machines. |
| `check_gaussian_3d.py` | Twisted flat field, determinant identities, mode formula (38), free levels (Sections 8, 9, 11). | Gaussian order only; nothing on the inputs (I1)-(I5). |
| `check_constant_one_site_3d.py` | Z / Z^lin tends to 1 on a single site (Proposition 17, constant of Section 8). | One site and one twist only. |
| `check_blocking_gaussian_3d.py` | Decay of the twist dependence after one and two Gaussian blocking steps. | Not the input (I2) beyond Gaussian order. |
| `check_order_one_3d.py` | Coefficient of 1/beta on cubes n <= 9 and its common leading term (Section 11). | The limit w1 is a fit. The n = 9 values are hard-coded, not recomputed. |
| `check_spectrum_one_site_3d.py` | Low levels of one spatial site against the free levels as beta grows. | One site, numerical quadrature; not Theorem 15 or Theorem 16. |
