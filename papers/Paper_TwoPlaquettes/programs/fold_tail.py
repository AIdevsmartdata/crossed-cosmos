"""Tail of the loss 1 - rho^2 on sampled Wilson fields, and the same loss for free massless fields.

    cc -O2 -o fold_sampler fold_sampler.c -lm
    OPENBLAS_NUM_THREADS=1 python3 -I -B fold_tail.py > fold_tail.output.txt

For a sampled field on the periodic 4 x 4 x 4 lattice we choose a link e and two plaquettes on it, and compute rho for the
law of U_e given all other links, with polynomials of degree at most 10 in each trace. Small losses are rare, so half of the
draws replace the link opposite to e in the second plaquette by a draw close to the dangerous points c = +1 and c = -1,
with exact weights. These are Monte Carlo estimates with statistical errors. They prove nothing.
"""
import subprocess, sys, tempfile, os
import numpy as np
from numpy.polynomial.legendre import leggauss
from numpy.polynomial.hermite_e import hermegauss
from scipy.special import ive

HERE = os.path.dirname(os.path.abspath(__file__))
L, N = 4, 64
U_LEVELS = (1e-4, 1e-3, 1e-2, 1e-1)
rng = np.random.default_rng(20261227)
unit = lambda v: v/np.linalg.norm(v)
conj = lambda p: p*np.array([1., -1., -1., -1.])


def mul(p, q):
    a, b, c, d = p; e, f, g, h = q
    return np.array([a*e-b*f-c*g-d*h, a*f+b*e+c*h-d*g, a*g+c*e+d*f-b*h, a*h+d*e+b*g-c*f])


def orthonormal(x, w, d):
    """Values, times the root of the weights, of the orthonormal polynomials of degree 0..d for the weights w."""
    root = np.sqrt(w); out = np.zeros((d+1, len(x))); out[0] = root/np.linalg.norm(root)
    mean = w@x; x = (x-mean)/np.sqrt(w@(x-mean)**2)
    for j in range(d):
        z = x*out[j]
        for _ in range(2):
            z = z-out[:j+1].T@(out[:j+1]@z)
        out[j+1] = z/np.linalg.norm(z)
    return out


def top_correlation(x, y, w, d):
    w = w/w.sum()
    return np.linalg.svd((orthonormal(x, w, d)@orthonormal(y, w, d).T)[1:, 1:], compute_uv=False)[0]


def axial_rule(l, n):
    """Gauss rule with n nodes for the density e^{l T} sqrt(1-T^2) on (-1,1), by the Lanczos process on a fine rule."""
    m = min(4000, max(400, int(72*np.sqrt(l+1)))); th = np.arange(1, m+1)*np.pi/(m+1)
    T = np.cos(th); w = np.sin(th)**2*np.exp(l*(T-1)); keep = w > 1e-300; T, w = T[keep], w[keep]/w[keep].sum()
    Q = np.zeros((n, len(T))); diag, off = np.zeros(n), np.zeros(n); Q[0] = np.sqrt(w)
    for j in range(n):
        z = T*Q[j]; diag[j] = z@Q[j]
        for _ in range(2):
            z = z-Q[:j+1].T@(Q[:j+1]@z)
        off[j] = np.linalg.norm(z)
        if j+1 < n:
            Q[j+1] = z/off[j]
    ev, V = np.linalg.eigh(np.diag(diag)+np.diag(off[:n-1], 1)+np.diag(off[:n-1], -1))
    return ev, V[0]**2


def sphere_rule(d):
    """Two components of a uniform unit vector of R^3, exact for polynomials of degree 2d."""
    g, w = leggauss(d+2); ph = 2*np.pi*(np.arange(2*d+3)+.25)/(2*d+3); s = np.sqrt(1-g*g)
    return np.outer(s, np.cos(ph)).ravel(), np.outer(s, np.sin(ph)).ravel(), np.outer(w/2, np.ones(len(ph))/len(ph)).ravel()


SPHERE = sphere_rule(10)


def rho_link(a, b, h, d=10):
    """Maximal correlation, degrees at most d, of a.U and b.U for U with density exp(h.U) on the unit quaternions."""
    l = np.linalg.norm(h); e = h/l if l > 1e-12 else np.array([0., 0., 0., 1.])
    av, bv = a-(a@e)*e, b-(b@e)*e; na = np.linalg.norm(av)
    along = bv@av/na if na > 1e-14 else 0.
    across = np.linalg.norm(bv-along*av/na) if na > 1e-14 else np.linalg.norm(bv)
    T, wT = axial_rule(l, d+2); r = np.sqrt(1-T*T); s1, s2, ws = SPHERE
    x = (a@e)*T[:, None]+r[:, None]*(na*s1)[None]
    y = (b@e)*T[:, None]+r[:, None]*(along*s1+across*s2)[None]
    return top_correlation(x.ravel(), y.ravel(), np.outer(wT, ws).ravel(), d)


class Field:
    def __init__(self, raw):
        self.U = raw[:12*N].reshape(N, 3, 4)

    def link(self, x, i):
        return self.U[x[0] % L+L*(x[1] % L+L*(x[2] % L)), i]

    def parts(self, x, i, j, sign):
        """The staple of the link (x,i) in the plane (i,j) on the side sign is left * v * right, v the opposite link at y."""
        I = np.eye(3, dtype=int)
        if sign > 0:
            return self.link(x, j), conj(self.link(x+I[i], j)), x+I[j]
        y = x-I[j]
        return conj(self.link(y, j)), self.link(y+I[i], j), y

    def staple(self, x, i, j, sign):
        l, r, y = self.parts(x, i, j, sign)
        return mul(mul(l, self.link(y, i)), r)


def sampled(beta, nconf=6000, per=2):
    with tempfile.TemporaryDirectory() as tmp:
        f = os.path.join(tmp, 'fields')
        subprocess.run([os.path.join(HERE, 'fold_sampler'), '4', '4', '4', repr(float(beta)), '4000', str(nconf), '40', '31', '0', f],
                       check=True, capture_output=True)
        raw = np.fromfile(f).reshape(nconf, 15*N)
    near = 1e-7/max(beta, 1.); span = np.log(1/near); rows = []
    for number, conf in enumerate(raw):
        F = Field(conf)
        for turn in range(2*per):
            x = rng.integers(L, size=3); i = rng.integers(3); j = (i+1+rng.integers(2)) % 3; k = 3-i-j; s = rng.choice([-1, 1])
            first, second = (j, s), ((j, -s) if turn % 2 else (k, rng.choice([-1, 1])))
            rest = [p for p in ((j, 1), (j, -1), (k, 1), (k, -1)) if p not in (first, second)]
            a, a3, a4 = F.staple(x, i, *first), F.staple(x, i, *rest[0]), F.staple(x, i, *rest[1])
            left, right, y = F.parts(x, i, *second)
            u0 = mul(mul(conj(left), a), conj(right))          # c = u0.v
            field = beta*sum(F.staple(y, i, m, t) for m in range(3) if m != i for t in (1, -1)); l = np.linalg.norm(field)
            if rng.random() < .5:
                v = F.link(y, i)
            else:
                t = near*np.exp(span*rng.random()); w = rng.normal(size=4); w = unit(w-(w@u0)*u0)
                v = rng.choice([-1, 1])*((1-t)*u0+np.sqrt(t*(2-t))*w)
            t = np.linalg.norm(v-np.sign(u0@v)*u0)**2/2; s2 = t*(2-t)
            p = np.exp(field@v-l)/(2*ive(1, l)/l)               # density of v relative to Haar
            q = (.5/(t*span) if near <= t <= 1 else 0.)/(2/np.pi*np.sqrt(s2))
            b = mul(mul(left, v), right)
            rows.append((1-rho_link(a, b, beta*(a+b+a3+a4))**2, p/(.5*p+.5*q), number))
    return np.array(rows).T


def free(colours, copies=400, sweeps=250):
    """Free massless gauge field with this many components, action half the sum of the squared curvatures. The traces become
    the squared distances of the link variable, a Gaussian vector of variance 1/4 per component, to two staples."""
    A = np.zeros((copies, L, L, L, 3, colours)); parity = np.add.outer(np.add.outer(np.arange(L), np.arange(L)), np.arange(L)) % 2
    shift = lambda a, k, s: np.roll(a, -s, axis=1+k)

    def staples(i):
        out = []
        for j in range(3):
            if j != i:
                Aj, Ai = A[..., j, :], A[..., i, :]
                out += [Aj+shift(Ai, j, 1)-shift(Aj, i, 1), -shift(Aj, j, -1)+shift(Ai, j, -1)+shift(shift(Aj, j, -1), i, 1)]
        return out
    for _ in range(sweeps):
        for i in range(3):
            for par in (0, 1):
                m = sum(staples(i))/4; new = m+rng.normal(size=m.shape)/2
                A[..., i, :] = np.where((parity == par)[None, ..., None], new, A[..., i, :])
    d = 8 if colours == 3 else 14; g, w = hermegauss(2*d+1); w = w/w.sum()
    G = np.stack(np.meshgrid(*([g]*colours), indexing='ij'), -1).reshape(-1, colours)
    W = np.prod(np.stack(np.meshgrid(*([w]*colours), indexing='ij'), -1).reshape(-1, colours), 1); keep = W > 1e-22; G, W = G[keep], W[keep]
    every = [staples(i) for i in range(3)]; out = []
    for r in range(copies):
        for turn in range(4):
            i = rng.integers(3); x = tuple(rng.integers(L, size=3)); q = [every[i][m][(r,)+x] for m in range(4)]
            z = sum(q)/4+G/2; other = 1 if turn % 2 else 2
            out.append(1-top_correlation(((z-q[0])**2).sum(1), ((z-q[other])**2).sum(1), W, d)**2)
    return np.array(out)


def weighted_median(x, w):
    k = np.argsort(x); c = np.cumsum(w[k]); return x[k][np.searchsorted(c, c[-1]/2)]


if __name__ == '__main__':
    only = sys.argv[1:] or ['0.5', '1', '6', '50', '1000', 'free']
    print('field            median   ' + '  '.join('P(loss<=%g)/u^1.5' % u for u in U_LEVELS))
    for name in only:
        if name == 'free':
            for colours in (3, 1):
                x = free(colours); print('free, %d comp.     %.3f' % (colours, np.median(x)), flush=True)
            continue
        loss, w, conf = sampled(float(name)); cells = []
        for u in U_LEVELS:
            per = np.bincount(conf.astype(int), w*(loss <= u))/np.bincount(conf.astype(int)); g = per.reshape(30, -1).mean(1)
            cells.append('%9.3f(%3.0f%%)   ' % (g.mean()/u**1.5, 100*g.std()/np.sqrt(29)/max(g.mean(), 1e-300)))
        print('SU(2), beta %-6s %.3f  ' % (name, weighted_median(loss, w)), ' '.join(cells), ' total weight %.3f' % w.mean(), flush=True)
