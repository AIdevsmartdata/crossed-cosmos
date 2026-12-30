/* Optional replay with the observed number of measured sweeps.
   Usage: ./fixed_count T N N N beta multiple_of_1024 seed
   The recorded simulator checks its clock once at initialization and
   once per 16 completed blocks of 64 measurements. Override that clock
   only. The original source, counter, updates and reductions stay intact. */
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <errno.h>

static time_t simulated_time(time_t *store)
{
    static time_t ticks = 0;
    time_t value = ticks;
    ticks += 1024;
    if (store != NULL) *store = value;
    return value;
}

#define time simulated_time
#define main original_main
#include "su2_4d.c"
#undef main
#undef time

int main(int argc, char **argv)
{
    if (argc != 8) {
        fprintf(stderr, "Usage: %s T N N N beta multiple_of_1024 seed\n", argv[0]);
        return 2;
    }
    char *end = NULL;
    errno = 0;
    long count = strtol(argv[6], &end, 10);
    if (errno || *end != '\0' || count <= 0 || count > 256000000 || count % 1024)
        return 2;
    for (int i = 1; i <= 4; ++i)
        if (atoi(argv[i]) < 2 || atoi(argv[i]) > 12) return 2;
    if (!(atof(argv[5]) > 0.0 && atof(argv[5]) <= 4.0)) return 2;
    errno = 0;
    (void) strtoull(argv[7], &end, 10);
    if (errno || *end != '\0' || end == argv[7] || argv[7][0] == '-') return 2;
    return original_main(argc, argv);
}
