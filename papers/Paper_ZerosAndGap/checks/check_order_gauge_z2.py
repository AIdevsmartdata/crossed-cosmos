# Exact check of Lemma 3 (order 4L) for Z_2 gauge theory in dimension 3 on the cubes L = 4, 5, 6.
# Run: python3 -I check_order_gauge_z2.py (standard library)
# Z = (cosh K)^(3 L^3) times the sum over the closed 2-chains mod 2 of tanh(K)^(number of faces).
# Closed chains = boundaries of families of cubes (up to the complement) + noncontractible sheets.
# All those with at most 16 faces are counted by connected components of cubes. Then the logarithm is taken.
import itertools, time
from fractions import Fraction as F
T0 = time.time()
KMAX = 16
def count(L):
    V = L**3
    idx = lambda x, y, z: (x % L)*L*L+(y % L)*L+(z % L)
    near = []
    for x, y, z in itertools.product(range(L), repeat=3):
        near.append([idx(x+1, y, z), idx(x-1, y, z), idx(x, y+1, z), idx(x, y-1, z), idx(x, y, z+1), idx(x, y, z-1)])
    def boundary(S): return sum(1 for a in S for b in near[a] if b not in S)
    # all connected families of at most 5 cubes
    conn = {1: {frozenset([a]) for a in range(V)}}
    for n in range(2, 6):
        new = set()
        for S in conn[n-1]:
            if 0 not in S and n == 5: continue
            for a in S:
                for b in near[a]:
                    if b not in S: new.add(S | {b})
        conn[n] = new
    by_boundary = {}
    for n in (1, 2, 3, 4):
        for S in conn[n]:
            k = boundary(S)
            if k <= KMAX: by_boundary.setdefault(k, []).append(S)
    m5 = min(boundary(S) for S in conn[5])
    N = [0]*(KMAX+1); N[0] = 1
    for k, l in by_boundary.items(): N[k] += len(l)
    # pairs of components that are not adjacent: 6+6 = 12 and 6+10 = 16
    cubes = by_boundary[6]; dominoes = by_boundary[10]
    dom0 = [S for S in dominoes if 0 in S]        # translations: V*3 dominoes, each seen twice through its two cubes
    n66 = sum(1 for b in range(1, V) if b not in near[0])*V//2
    n610 = 0
    for S in dom0:
        forbidden = set(S) | {c for a in S for c in near[a]}
        n610 += V-len(forbidden)
    n610 = n610*V//2
    N[12] += n66; N[16] += n610
    if L*L <= KMAX: N[L*L] += 3*L                 # noncontractible flat sheets
    return V, N, m5
for L in (4, 5, 6):
    V, N, m5 = count(L)
    a = [F(x) for x in N]; b = [F(0)]*(KMAX+1)
    for n in range(1, KMAX+1):
        b[n] = a[n]-sum(F(k, n)*b[k]*a[n-k] for k in range(1, n))
    print("L=%d  N_k (k=6,10,12,14,16) = %s   coefficients of log/V : %s   smallest boundary of 5 cubes : %d"
          % (L, [N[k] for k in (6, 10, 12, 14, 16)], {k: str(b[k]/V) for k in (6, 8, 10, 12, 14, 16)}, m5))
print("Known series on Z^3 (Ising model, d = 3, low temperature): 1, 0, 3, -7/2, 15, -33")
print("Expected at L=4: first difference at order 4L = 16, equal to (48 tubes + 12 sheets)/64 =", F(60, 64))
print("time", round(time.time()-T0, 1), "s")
