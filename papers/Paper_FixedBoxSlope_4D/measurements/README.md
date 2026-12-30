# Finite-volume Wilson measurements

[Paper and measurements](https://doi.org/10.5281/zenodo.25796478) · [Lean sources](https://doi.org/10.5281/zenodo.25796476)

The tables are exploratory Monte Carlo estimates for the four-dimensional periodic SU(2) Wilson model. They do not establish the slope hypothesis or any spectral gap. Read `status.txt` for the data freeze. The Wilson CSV files and their table use only Wilson runs. The separate comparison at the end of the appendix uses the mixed fundamental–adjoint model described below.

## Rebuild and check

From this directory, the following commands use Python 3.10 or later and its standard library. The first command checks the archived files and recomputes the outputs in memory. The second regenerates the outputs from the bundled data. Neither command simulates a chain.

~~~sh
python3 -I rebuild.py --verify
python3 -I rebuild.py
~~~

For a complete set, `python3 -I rebuild.py --verify --require-complete --archive` also produces a deterministic ZIP of the files listed in `SHA256SUMS` and the manifest. The program refuses to archive an incomplete N = 12 series. The optional `--refresh` mode imports the collection files before analysis. Reproduction from this bundle needs no external files.

* `data/wilson4.txt`, `data/wilson8.txt` and `data/wilson12.txt` preserve the original chain summaries in their recorded order. No individual configurations, block means or time series are available here.
* `jobs.csv` lists the run settings and the possible line numbers for each scheduled job. The first numeric line is line 1. Each list of alternatives is separated by a vertical bar. Empty seed or time fields mean missing information.
* `summary.csv` reports all 33 Wilson points. `table.tex` is the tabular environment for the paper. It shows N = 4 from 1.80 onwards and all N = 8 and N = 12 points. All N = 4 points enter the integration, including those omitted from the printed table.
* `side4_first_four.csv` repeats the analysis at N = 4 without batch 5, whose launch record is unavailable. At the points where it contributes, this one long batch accounts for 75–82% of the inverse-variance weight per duration. Without it the estimates at 1.80 and 1.90 are 0.344 ± 0.084 and 1.247 ± 0.091. The seed uncertainty affects neither the N = 8 nor the N = 12 results.
* `su2_4d.c` is the preserved simulator source. `fixed_count.c` is an optional wrapper for a new run at a prescribed measurement count.

## Geometry and chain output

For each N and coupling beta, the two periodic time extents are T = 3N/4 and T = N. The Wilson weight is exp(beta A), with A the sum of half-traces over the 6 T N^3 unoriented plaquettes, counted once. The identity used for the slope is G' = 4 E_short A − 3 E_long A. Multiples of four permit this observable. Among these three sizes only N = 8 is divisible by eight.

Each numeric row has nine fields, in order.

~~~text
T N N N beta mean_A block_SE measured_sweeps mean_plaquette
~~~

The last entry is mean_A divided by 6 T N^3, rounded separately. The N = 8 file ends with the completion marker `FINI`. N = 4 includes 76 rows with T = 2 from a different diagnostic. These rows remain in the archive and are excluded from both slope estimates. The other N = 4 rows comprise four runs per geometry and coupling from 0.60 through 2.40 in steps of 0.10, plus one run per geometry from 1.00 through 1.90. Their durations differ substantially. At N = 8 there is one run per geometry and coupling. At N = 12 each complete batch contributes seven runs per geometry and coupling, with three batches scheduled.

The simulator starts every link at the identity. A sweep visits the sites with the time coordinate varying fastest and the link directions in order. It performs a heat-bath pass followed by one overrelaxation pass. The heat bath uses the Kennedy–Pendleton branch for beta times the staple norm greater than 1.7 and the Creutz branch otherwise. There are 2,000 warm-up sweeps and one measurement after every subsequent sweep. The random number generator is xoshiro256** seeded through four SplitMix64 steps, as specified by the source. The wall clock starts before warm-up. The stop check occurs every 16 complete blocks of 64 measurements, with a ceiling of four million blocks.

The source treats a staple norm below 1e-12 as zero in the heat bath, choosing a random unit quaternion. It skips overrelaxation for squared norm below 1e-20. The summaries give no counts of these exceptional branches.

## Seeds and reruns

The simulator does not print the seed. Where available, seeds below are reconstructed from the launch schedules. In the formulas k is 100 times beta, an integer.

| N | Recorded launch convention | Attribution |
|---|---|---|
| 4 | Batch s = 1 allowed 55 seconds per task, batches s = 2, 3, 4 allowed 230 seconds each. Seed 1000 s + 3 j + T − 1 for the zero-based coupling rank j. | Each batch of 57 used 20 workers. The input list ran from 0.60 through 2.40 in ascending steps of 0.10, so j = (k − 60)/10. The last 20 rows use a separate two-extent schedule whose parameters are unavailable. |
| 8 | 4,100 seconds per job, seed 1000 T + k | Each pair of T and beta has one row. |
| 12 | 4,080 seconds per job, seed 100000 b + 1000 g + 10 T + k | Batch b runs from 1 through 3 and replica g from 1 through 7. A batch finishes before the next one starts. Within a batch, the seven rows for a pair of T and beta are in asynchronous finish order. The seed set is available but the individual assignments are unknown. |

The surviving N = 4 three-extent launcher assigns 1000 s + i, where s is a launch argument and i starts at one in the input list, cycling over T = 2, 3, 4 for each beta. The launch arguments and order for the first four batches are known from the run log. Each triple of batch, coupling and duration uniquely locates one output row, independently of when the task finished.

The documented N = 4, N = 8 and N = 12 runs use the compiler flags below. To compile with GCC on a system supporting these options, use

~~~sh
gcc -O3 -march=native -ffast-math su2_4d.c -lm -o su2
gcc -O3 -march=native -ffast-math fixed_count.c -lm -o fixed_count
~~~

The original interface is `./su2 T N N N beta seconds seed`. For a known seed and count use `./fixed_count T N N N beta measured_sweeps seed`. The wrapper substitutes a clock advancing by 1,024 on each check. This leaves the original update and measurement routines intact. Use the actual recorded counts only where the row and seed can be matched. Repeating the nominal wall time changes the number of sweeps with machine and load. Even fixed counts and seeds do not guarantee identical runs across processors, compilers or math libraries, especially with fast floating-point optimizations. No claim is made that rerunning chains reproduces the archived data exactly.

## Analysis and limitations

The analysis reads the printed means and errors as decimal numbers and uses 50-digit decimal arithmetic before formatting the tables. This controls numerical cancellation between the two extensive means. The extra digits in the CSV serve reproducibility only.

For a single chain with m recorded blocks and block means a_i, the output reports the mean and the square root of the sum of squared deviations from that mean divided by m(m−1). The latter estimates the standard error when the blocks are effectively independent. The fixed block length and the warm-up choice cannot be checked for adequacy from the archived rows.

For each extent separately, the first analysis averages the chain means with inverse squared block errors as weights. Its internal standard error is the reciprocal square root of the sum of weights. The second analysis averages chain means with equal weights. Its between-chain standard error is the sample standard deviation of chain means divided by the square root of their number. A dash in the paper or a blank in the CSV denotes an unavailable between-chain estimate for a single chain. The CSV also gives the internal equal-weight error, the square root of the sum of squared chain errors divided by the number of chains. Reported slope errors combine independent extent errors by the square root of 16 times the short variance plus 9 times the long variance.

The calculations assume effectively equilibrated, independent chains. The summaries cannot diagnose a common initialization bias, slow mixing, rare transitions or residual correlation between blocks. Estimated weights may themselves fluctuate. The two analyses expose sensitivity to weighting and to the small number of chains. The errors do not give simultaneous confidence bounds.

The last column integrates the inverse-variance slope estimates by the trapezoidal rule on the observed grid. For N = 4, the initial value at beta = 0.60 is set to zero. At N = 8 and 12 the initial estimate is d0/r, where d0 and d1 are the first two slope estimates and r = log(d1/d0)/(beta1−beta0) if 0 < d0 < d1. Otherwise r = 10. This reproduces the exploratory anchor convention. The N = 8 initial estimate can therefore be negative even though the exact G is nonnegative. The offsets and the quadrature errors are uncontrolled. The table gives no error bars for these integrals and does not locate a crossing of the threshold. Only the slope columns come directly from differences of measured means.


## Separate comparison and cross-check

Run these commands from the measurements directory to reconstruct the two final grids.

    python3 -I read_grid.py data/wilson12.txt 12 | diff - grid12.txt
    python3 -I read_grid.py data/mixed8.txt 8 | diff - grid_mixed8.txt

Only the second file concerns the mixed model. It contains nine chain summaries per duration (6 and 8) and per coupling t, 126 lines altogether. The log weight per plaquette is t times [1.2229 w + 1.2460 (4w²−1)/3], with w half the fundamental trace. The columns give the four periods, t, the chain estimate and block standard error for the summed derivative with the additive constant dropped, sweep count after warm-up, mean w and mean w². The final two means include any residual blocks excluded when forming equal batches. The dropped constant cancels in the difference of durations. The mixed simulator is in mixed.c. Its chain seeds are not recorded in these summaries. The data support reanalysis of chain means, not bitwise replication.

The read_grid script uses inverse variance weighting. In the printed integration uncertainty, adjacent trapezoids share a slope, so the weights of that slope are added before squaring. The offset rate is held fixed and a heuristic half of the positive initial estimate is added in quadrature. This diagnostic omits uncertainty in the rate, discretization error and possible metastability. It is not a confidence bound. The last column is displayed only when the estimated integral exceeds twice this diagnostic uncertainty.

