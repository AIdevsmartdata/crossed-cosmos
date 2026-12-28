/* Integer transfer for TEST3D_ising_v11.py. Run with:
   python3 -I TEST3D_ising_v11.py
   The Python driver compiles this file and checks the final ratios. */
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

typedef __uint128_t wide;
enum { F = 50, SIZE = 1 << 16 };
static const uint64_t Q = UINT64_C(1) << F;
static uint64_t v[SIZE], power[65];
static unsigned char energy[SIZE], seen[SIZE];

static void decimal(wide x) {
    if (x >= 10) decimal(x / 10);
    putchar((int)(x % 10) + '0');
}

static unsigned bit(unsigned z, int x, int y, int a) {
    return (z >> (a*y+x)) & 1;
}

/* Translations, reflections, exchange of axes on squares, global flip.
   This entire group preserves the planar energy and the Hamming distance. */
static int orbit(unsigned x, int a, int b, unsigned mask) {
    int count = 0;
    for (int swap = 0; swap <= (a == b); swap++)
    for (int sx = -1; sx <= 1; sx += 2)
    for (int sy = -1; sy <= 1; sy += 2)
    for (int dx = 0; dx < a; dx++)
    for (int dy = 0; dy < b; dy++) {
        unsigned z = 0;
        for (int j = 0; j < b; j++)
        for (int i = 0; i < a; i++) {
            int u = (dx + sx*(swap ? j : i) + a) % a;
            int w = (dy + sy*(swap ? i : j) + b) % b;
            z |= bit(x,i,j,a) << (a*w+u);
        }
        if (!seen[z]) {
            assert(!seen[z ^ mask]);
            seen[z] = seen[z ^ mask] = 1;
            count += 2;
        }
    }
    return count;
}

/* All real values are stored in units of 1/Q. The two passes round
   every product down or every product up. All terms are nonnegative.
   Before each butterfly max(v) <= Q*1.6^j after j completed bits:
   the factor is at most 1.53 plus an additive rounding unit / Q.
   Thus max(v) < 2^61 throughout. Before shifting the two products
   in the final sum are < 2^122 and <= 2^122+Q, respectively.
   The complete sum has at most 2^32 terms, each < 2^73 in Q units. */
static void volume(int a, int b, uint64_t t, int upper) {
    const uint64_t rnd = upper ? Q-1 : 0;
    const unsigned size = 1u << (a*b), mask = size-1;
    assert(size <= SIZE && t <= Q*53/100);
    power[0] = Q;
    for (int i = 1; i <= 4*a*b; i++)
        power[i] = ((wide)power[i-1]*t + rnd) >> F;
    for (unsigned x = 0; x < size; x++) {
        unsigned e = 0;
        for (int j = 0; j < b; j++)
        for (int i = 0; i < a; i++) {
            e += bit(x,i,j,a) ^ bit(x,(i+1)%a,j,a);
            e += bit(x,i,j,a) ^ bit(x,i,(j+1)%b,a);
        }
        energy[x] = e;
        seen[x] = 0;
    }
    wide periodic = 0, flipped = 0;
    unsigned count = 0, reps = 0;
    for (unsigned x = 0; x < size; x++) if (!seen[x]) {
        unsigned mult = orbit(x,a,b,mask);
        count += mult;
        reps++;
        for (unsigned y = 0; y < size; y++)
            v[y] = power[energy[y]+__builtin_popcount(x^y)];
        /* Tensor product of [1,t;t,1]. At the end v[z]/Q bounds
           sum_y t^(energy[y]+distance(x,y)+distance(y,z)). */
        for (unsigned h = 1; h < size; h *= 2)
        for (unsigned k = 0; k < size; k += 2*h)
        for (unsigned i = k; i < k+h; i++) {
            uint64_t p = v[i], q = v[i+h];
            v[i]   = p + (((wide)q*t + rnd) >> F);
            v[i+h] = q + (((wide)p*t + rnd) >> F);
        }
        for (unsigned z = 0; z < size; z++) {
            assert(v[z] < (UINT64_C(1) << 61));
            uint64_t weight = power[energy[x]+energy[z]];
            wide square = ((wide)v[z]*v[z] + rnd) >> F;
            wide cross = ((wide)v[z]*v[z^mask] + rnd) >> F;
            periodic += mult * ((square*weight + rnd) >> F);
            flipped  += mult * ((cross*weight + rnd) >> F);
        }
    }
    assert(count == size);
    printf("%d %d %d %u ",a,b,upper,reps);
    decimal(periodic); putchar(' '); decimal(flipped); putchar('\n');
}

int main(int argc, char **argv) {
    assert(argc == 3);
    for (int u = 0; u <= 1; u++) {
        uint64_t t = strtoull(argv[u+1],NULL,10);
        volume(2,2,t,u);
        volume(3,4,t,u);
        volume(4,4,t,u);
    }
    return 0;
}
