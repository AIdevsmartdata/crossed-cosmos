# Numerical checks for the note zeros.tex, second part (floating point).
# Run: python3 -I check_test_and_domain.py (needs numpy and scipy)
import itertools
import time
import numpy as np
from scipy.sparse import csr_matrix
from scipy.sparse.linalg import spsolve

T0 = time.time()
pi = np.pi
ok = lambda b: "ok" if b else "FAIL"

# ---------------------------------------------------------------- exact spectra
def transfer(b, sites, links, q=2):
    """spectrum of T_A for Ising (q=2) or 3-state Potts with mean-zero x, uniform measure"""
    n = len(sites)
    S = np.array(list(itertools.product(range(q), repeat=n)))
    x = (lambda s: 2.0 * s - 1.0) if q == 2 else (lambda s: (s - 1.0 / q) * q / (q - 1.0))
    same = (S[:, None, :] == S[None, :, :]).astype(float)
    et = b * x(same).sum(-1)
    es = np.zeros(len(S))
    for i, j in links:
        es += b * x((S[:, i] == S[:, j]).astype(float))
    T = np.exp(0.5 * es[:, None] + et + 0.5 * es[None, :]) / float(q) ** n
    return np.sort(np.linalg.eigvalsh(T))[::-1]
def ring(M):
    return list(range(M)), [(i, (i + 1) % M) for i in range(M)]
def grid(a, c):
    s = [(i, j) for i in range(a) for j in range(c)]
    ix = {p: k for k, p in enumerate(s)}
    return s, [(ix[i, j], ix[(i + 1) % a, j]) for i, j in s] + [(ix[i, j], ix[i, (j + 1) % c]) for i, j in s]
tail = lambda w, t: float(np.sum((np.abs(w[1:]) / w[0]) ** t))
gap = lambda w: np.log(w[0] / abs(w[1]))

print("(E1) Lemma 1 and Proposition 1, d=2, K^2=4.41 (Ising rings to 9, Potts rings to 6)")
K = 2.1
cnt = 0
worst = {"lemma1": 0.0, "gap": 9e9, "tail": 0.0}
for q, couplings, Mmax in ((2, (0.02, 0.05, 0.1, 0.15, 0.2, 0.25), 9), (3, (0.02, 0.05, 0.1, 0.2), 6)):
    for b in couplings:
        sp = {M: transfer(b, *ring(M), q=q) for M in range(2, Mmax + 1)}
        assert all(w[-1] > -1e-12 for w in sp.values())
        for n in range(1, Mmax // 2 + 1):
            q0 = tail(sp[2 * n], n)
            if q0 <= 1 / 100:
                for M in range(2 * n, min(4 * n, Mmax) + 1):
                    worst["lemma1"] = max(worst["lemma1"], tail(sp[M], n) / q0)
            eps = K * K * q0
            if eps > 1 / 100:
                continue
            for M in range(2 * n, Mmax + 1):
                cnt += 1
                worst["gap"] = min(worst["gap"], gap(sp[M]) / (np.log(1 / eps) / n))
                for L in range(max(2 * n, 1), M + 1):
                    if M in (L, 2 * L):
                        worst["tail"] = max(worst["tail"], tail(sp[M], L) / (eps ** (L / n) / K))
print("  comparisons %d ; largest q_B/q_A in Lemma 1: %.3f (<= 2.1) ; smallest gap/bound: %.3f (>= 1) ; largest tail/bound: %.3f (<= 1)  %s"
      % (cnt, worst["lemma1"], worst["gap"], worst["tail"], ok(worst["lemma1"] <= 2.1 and worst["gap"] >= 1 and worst["tail"] <= 1)))
print("(E2) Proposition 1, d=3, K^2=19.448 (Ising, sections with at most 9 sites, n=1)")
K = 2.1 ** 2
cnt, wg = 0, 9e9
for b in (0.00002, 0.00005, 0.0001):
    eps = K * K * tail(transfer(b, *grid(2, 2)), 1)
    if eps > 1 / 100:
        print("  b=%.5f does not pass at n=1" % b)
        continue
    for a, c in ((2, 2), (2, 3), (3, 3), (2, 4)):
        cnt += 1
        wg = min(wg, gap(transfer(b, *grid(a, c))) / np.log(1 / eps))
print("  comparisons %d ; smallest gap/bound: %.3f  %s" % (cnt, wg, ok(wg >= 1)))
print("  time %.1f s" % (time.time() - T0))

# ---------------------------------------------------------------- Laplace on a grid
def quarter(x0, y0, X, Y, h):
    """Green function with pole 0 of the rectangle |Re|<X, |Im|<Y cut along the rays +-(x0+t) +- i y0, t>=0,
    five-point scheme on the quarter Re>=0, Im>=0 with reflection at both axes; returns values on the real axis"""
    nx, ny = int(round(X / h)) + 1, int(round(Y / h)) + 1
    free = np.ones((nx, ny), bool)
    free[-1, :] = False
    free[:, -1] = False
    free[int(round(x0 / h)):, int(round(y0 / h))] = False
    idx = -np.ones((nx, ny), int)
    N = free.sum()
    idx[free] = np.arange(N)
    I, J = np.nonzero(free)
    k = idx[I, J]
    r, c, v = [k], [k], [np.full(N, 4.0)]
    for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        II, JJ = np.abs(I + di), np.abs(J + dj)
        good = free[II, JJ]
        r.append(k[good]); c.append(idx[II[good], JJ[good]]); v.append(-np.ones(good.sum()))
    A = csr_matrix((np.concatenate(v), (np.concatenate(r), np.concatenate(c))), shape=(N, N)).tocsc()
    f = np.zeros(N)
    f[idx[0, 0]] = 2 * pi
    u = spsolve(A, f)
    return h * np.arange(nx), np.array([u[idx[i, 0]] if free[i, 0] else 0.0 for i in range(nx)])
def size_needed(G, b, a, d=4, nu=6, kappa=4):
    """smallest n with right side of (5) <= 1/(101 K^2)"""
    K2 = 2.1 ** (2 * (d - 1))
    n = 4
    while d * np.log(2 * n) + np.log(nu * (b + 4 * a) ** 2 / (2 * a)) - kappa * n * G > -np.log(101 * K2):
        n += 1
        if n > 10 ** 6:
            return None
    return n
print("(F) SU(2), d=4: hypothetical domain |Re|<5, |Im|<4 cut along the rays +-(2.20+t) +- 0.14 i")
val = {}
for h in (0.02, 0.01):
    t = time.time()
    xs, u = quarter(2.20, 0.14, 5.0, 4.0, h)
    print("  mesh %.2f (%.1f s)" % (h, time.time() - t))
    for b in (2.2, 2.26, 2.4):
        G = np.interp(b, xs, u)
        val[h, b] = G
        print("    beta=%.2f  4G=%.3f   n needed %s" % (b, 4 * G, size_needed(G, b, 5.0)))
for b in (2.2, 2.26, 2.4):
    G = 2 * val[0.01, b] - val[0.02, b]
    print("  extrapolated to mesh 0: beta=%.2f  4G=%.3f   n needed %s" % (b, 4 * G, size_needed(G, b, 5.0)))
print("time %.1f s" % (time.time() - T0))
