/* temoin_ym04.c (witness): a torus of dimension 3 measured by the independent engine ym04_moteur.h, for test T4.
     temoin_ym04 L0 L1 L2 axe beta Kpile R T S graine
   axe: direction 0, 1 or 2 of a stack of plaquettes of coupling Kpile placed at the origin, or -1 (none). One step = one
   heat bath and one overrelaxation. Prints R lines: sums of the P_p of the ordinary plaquettes and of the stack, averaged
   over S steps. The first R/2 replicas start cold, the others hot. graine = seed. */
#include "ym04_moteur.h"

int main(int argc, char **argv) {
  if (argc != 11) return fprintf(stderr, "onze mots attendus, voir le source\n"), 2;
  const int axe = atoi(argv[4]), R = atoi(argv[7]), T = atoi(argv[8]), S = atoi(argv[9]);
  const double beta = atof(argv[5]), pile = atof(argv[6]);
  for (int r = 0; r < R; ++r) {
    seed_rng(strtoull(argv[10], NULL, 10) + (uint64_t)r);
    Model *m = build(atoi(argv[1]), atoi(argv[2]), atoi(argv[3]), -1, 0, 0, axe, beta, 0, r >= R / 2);
    if (!m) return fprintf(stderr, "tore refusé\n"), 3;
    for (int j = 0; j < m->nvar; ++j) m->p[m->var[j]].coeff = pile;
    double somme[2] = {0, 0};
    for (int t = 0; t < T + S; ++t) {
      sweep(m, 0);
      sweep(m, 1);
      for (int j = 0; t >= T && j < m->np; ++j) somme[m->p[j].kind] += ym_trace(m, m->p + j);
    }
    printf("%.17g %.17g\n", somme[0] / S, somme[1] / S);
    destroy(m);
  }
  return 0;
}
