"""Floating point checks for "Asymptotic freedom of a flux response in SU(2) lattice gauge theory: one loop in every box".

Nothing here is a proof.  Usage: python3 one_loop.py  (numpy only, a few seconds).
Part 1  the formula of Theorem 1 against the second difference of (1/2) log det of the real Hessian
        of the Wilson action around the uniform flux, in the tree gauge, for d = 2, 3, 4;
Part 2  the inequalities of Sections 4 and 5, duration by duration;
Part 3  the table of Section 9.
Notation as in the article: D (Dirichlet, n-1 sites), N (Neumann, n links), P (sum), J (difference of shifts).
"""
import itertools
import time
import numpy as np

NODES, WEIGHTS = np.polynomial.legendre.leggauss(48)
S = (NODES + 1) / 2
U = S * S * (3 - 2 * S)                       # nodes on [0,1], denser near both ends
W = 6 * S * (1 - S) * WEIGHTS / 2


class Segment:
    """One-dimensional quantities for a side of length n."""

    def __init__(self, n):
        self.n = n
        d = np.zeros((n, n - 1))
        p = np.zeros((n, n - 1))
        for x in range(1, n):                 # site x joins the links x-1/2 and x+1/2
            d[x - 1, x - 1], d[x, x - 1] = 1, -1
            p[x - 1, x - 1] = p[x, x - 1] = 1
        self.ln, vn = np.linalg.eigh(d @ d.T)
        self.ln[0] = 0.0
        if n > 1:
            self.ld, vd = np.linalg.eigh(d.T @ d)
        else:
            self.ld, vd = np.zeros(0), np.zeros((0, 0))
        self.w = (vn.T @ p @ vd) ** 2
        self.j = (vd.T @ (p.T @ d) @ vd) ** 2
        self.xn = (vn.T @ np.diag(np.arange(n) + .5) @ vn) ** 2
        self.xd = (vd.T @ np.diag(np.arange(1., n)) @ vd) ** 2

    def delta(self, t):
        return np.exp(-np.multiply.outer(t, self.ld)).sum(-1)

    def ddelta(self, t):                      # the derivative delta'
        return -(self.ld * np.exp(-np.multiply.outer(t, self.ld))).sum(-1)

    def k(self, t):
        return 2 * self.delta(t) + self.ddelta(t)

    @staticmethod
    def _two(m, l1, l2, u, v):                # sum_kl m_kl exp(-u l1_k - v l2_l)
        return ((np.exp(-np.multiply.outer(u, l1)) @ m) * np.exp(-np.multiply.outer(v, l2))).sum(-1)

    def g(self, u, v):
        return self._two(self.w, self.ln, self.ld, u, v)

    def cd(self, u, v):
        return self._two(self.j, self.ld, self.ld, u, v)

    def _m(self, x, l, u, v):
        if len(l) == 0:
            return 0 * u
        e = np.exp(-(u + v)[0] * l)
        return (x * (e[:, None] + e[None, :])).sum() - 2 * self._two(x, l, l, u, v)

    def mn(self, u, v):
        return self._m(self.xn, self.ln, u, v)

    def md(self, u, v):
        return self._m(self.xd, self.ld, u, v)


def q_terms(a, b, t, d):
    """Q_{a,b}(t) and its parts q_S, q_T, q_N."""
    u, v, w = t * U, t * (1 - U), t * W
    qs = (w * a.g(u, v) * b.g(v, u)).sum()
    qt = (1 + a.delta(t)) * b.delta(t) + a.delta(t) * (1 + b.delta(t))
    qn = -((1 + a.delta(t)) * b.ddelta(t) + a.ddelta(t) * (1 + b.delta(t))) / 4
    orb = (w * (a.cd(u, v) * b.mn(u, v) + b.cd(u, v) * a.mn(u, v))).sum()
    ghost = (4 - d) * (w * a.cd(u, v) * b.md(u, v)).sum()
    return qs + qt + qn - orb + ghost, qs, qt, qn


def heat(periods, t):
    r = 1.0
    for l in periods:
        r *= np.exp(-4 * t * np.sin(np.pi * np.arange(l) / l) ** 2).sum()
    return r


def coefficient(na, nb, periods, points=300):
    """C_{a,b}(T) and the lower bound with q_T + q_N + q_S/2, by the formula of Theorem 1."""
    a, b, d = Segment(na), Segment(nb), 2 + len(periods)
    y = np.linspace(-19, np.log(45 / min(np.concatenate([a.ld, b.ld]))), points)
    c = low = 0.0
    for t in np.exp(y):
        q, qs, qt, qn = q_terms(a, b, t, d)
        f = 2 * (y[1] - y[0]) * t * heat(periods, t) / (na * nb) ** 2
        c, low = c + f * q, low + f * (qs / 2 + qt + qn)
    return c, low


# ----- direct computation -------------------------------------------------------------------------
CROSS = np.array([[0, 0, 0], [0, 0, 1], [0, -1, 0]])       # X.(w x w')


def rotation(phi):                                          # Ad(exp(phi X)), X the first axis
    c, s = np.cos(2 * phi), np.sin(2 * phi)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def half_log_det(a, b, periods, theta):
    size = (a + 1, b + 1) + tuple(periods)
    d, flux = len(size), theta / (a * b)
    sites = list(itertools.product(*map(range, size)))

    def up(x, k):
        y = list(x)
        y[k] += 1
        if k > 1:
            y[k] %= size[k]
        return tuple(y) if y[k] < size[k] else None

    def interior(x):
        return 0 < x[0] < a and 0 < x[1] < b

    free = {}
    for x in sites:
        for k in range(d):
            frozen = (not interior(x)) if k > 1 else (x[1 - k] in (0, (b, a)[k]))
            tree = k == 0 and interior(x)
            if up(x, k) and not frozen and not tree:
                free[x, k] = len(free)
    h = np.zeros((3 * len(free),) * 2)

    def phase(l):
        return flux * l[0][0] if l[1] == 1 else 0.0

    for x in sites:
        for m, n in itertools.combinations(range(d), 2):
            xm, xn = up(x, m), up(x, n)
            if xm is None or xn is None:
                continue
            f = flux if (m, n) == (0, 1) else 0.0
            links, acc, w = ((x, m), (xm, n), (xn, m), (x, n)), 0.0, []
            for i, l in enumerate(links):
                if i > 1:
                    acc -= phase(l)
                if l in free:
                    w.append((3 * free[l], rotation(acc) * (1 if i < 2 else -1)))
                if i < 2:
                    acc += phase(l)
            for i, (p, mp) in enumerate(w):
                for j, (q, mq) in enumerate(w):
                    h[p:p + 3, q:q + 3] += np.cos(f) * mp.T @ mq
                    if i < j:
                        z = np.sin(f) * mp.T @ CROSS @ mq
                        h[p:p + 3, q:q + 3] += z
                        h[q:q + 3, p:p + 3] += z.T
    return np.linalg.slogdet(h)[1] / 2


def direct(a, b, periods):
    s = 0.0125 * a * b
    g = [half_log_det(a, b, periods, k * s) for k in range(4)]
    return -(3 * (g[1] - g[0]) - 0.3 * (g[2] - g[0]) + (g[3] - g[0]) / 45) / s ** 2


# ----- inequalities -------------------------------------------------------------------------------
def inequalities(na=5, nb=8, durations=24):
    seg = [None] + [Segment(n) for n in range(1, max(na, nb, 12) + 1)]
    worst = {}

    def note(name, value):
        worst[name] = min(worst.get(name, np.inf), float(np.min(value)))

    for n in range(2, 13):
        s = seg[n]
        for t in np.geomspace(1e-3, 60, durations):
            u, v, w = t * U, t * (1 - U), t * W
            g, c, big = s.g(u, v), s.cd(u, v), (w * s.g(u, v)).sum()
            upper = (w * s.g(t / 2 + u / 2, v / 2)).sum() / 4
            note('g_n nondecreasing', np.diff(g) / g[-1])
            note('g_n(0) - 2 k_n', (s.g(np.zeros(1), np.array([t])) - 2 * s.k(t)) / g[-1])
            note('k_n/2 - u c_n(u), u <= t/2', (s.k(t) / 2 - (u * c)[u <= t / 2]) / g[-1])
            note('(1/2) int_{t/2}^t g_n - sup m_n^N', (upper - s.mn(u, v)) / big)
    cuts = [(b1, b - b1) for b in range(2, nb + 1) for b1 in range(1, b // 2 + 1)]
    for b1, b2 in cuts:                       # Delta f = f_b - f_{b1} - f_{b2}, b = b1 + b2
        big, one, two = seg[b1 + b2], seg[b1], seg[b2]
        for t in np.geomspace(1e-2, 3 * max(na, b1 + b2) ** 2, durations):
            u, v, w = t * U, t * (1 - U), t * W
            dd = big.delta(u) - one.delta(u) - two.delta(u)
            note('Delta delta - exp(-2t)', dd - np.exp(-2 * u))
            note('Delta c', big.cd(u, v) - one.cd(u, v) - two.cd(u, v))
            note('int Delta delta - Delta m^N', (w * dd).sum() - big.mn(u, v) + one.mn(u, v) + two.mn(u, v))
            for a in range(1, na + 1):
                q = q_terms(seg[a], big, t, 4)[0]
                dq = q - sum(q_terms(seg[a], s, t, 4)[0] if a * s.n > 1 else 0.0 for s in (one, two))
                note('Delta Q / Q_{a,b}', dq / q)
                if a > 1:
                    y, r = np.exp(-2 * t), -seg[a].ddelta(t) / seg[a].delta(t)
                    note('Delta Q - delta_a (1 - 3r(1-y)/4)', (dq - seg[a].delta(t) * (1 - .75 * r * (1 - y))) / q)
    return worst


if __name__ == '__main__':
    t0 = time.time()
    print('1. a b periods        formula       direct')
    for a, b, p in [(2, 1, ()), (2, 2, ()), (3, 2, ()), (4, 3, ()), (2, 1, (1,)), (2, 1, (3,)), (2, 2, (2,)), (3, 2, (2,)),
                    (3, 3, (2,)), (4, 3, (3,)), (3, 1, (2, 2)), (2, 2, (2, 2)), (3, 2, (2, 1)), (3, 2, (2, 2)), (3, 3, (2, 2))]:
        exact = '   d=2, characters: %.7f' % (1 / 3 + 1 / (2 * a * b) - 5 / (6 * (a * b) ** 2)) if not p else ''
        print('  ', a, b, '%-8s' % (p,), '%.7f    %.7f' % (coefficient(a, b, p)[0], direct(a, b, p)), exact)
    print('2. smallest values found (all should be >= 0 up to rounding)')
    for name, value in inequalities().items():
        print('   %-40s %.3e' % (name, value))
    print('3. R   (ab/|T|) C for a = b = R, T = Z_R^2    lower bound    minus (11/(3 pi^2)) log R')
    for r in (2, 3, 4, 8, 16, 24, 32, 48, 64):
        c, low = coefficient(r, r, (r, r))
        print('   %2d  %.4f   %.4f   %.4f' % (r, c, low, c - 11 / (3 * np.pi ** 2) * np.log(r)))
    print('%.0f seconds' % (time.time() - t0))
