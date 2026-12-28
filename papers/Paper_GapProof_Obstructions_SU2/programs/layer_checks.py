"""Theorem 7.1: the algebra and the constants of the proof for the layer between two equal faces.

Quaternions are vectors (x0, x1, x2, x3). The face A on (Z/L)^2: the link from (x,y) to (x+1,y) is exp(+-pi i/m), sign (-1)^{floor(x/m)},
the link from (x,y) to (x,y+1) is exp(+-pi j/m), sign (-1)^{floor(y/m)}.
1. cost of every plaquette = 2 sin^4(pi/m), and the holonomies of the two rectangular contours from every site of a block are +-j and +-i;
2. a reflection in a block line maps the interaction to itself;
3. every link of a block is used at most 8 l times, l = 3m/2, by all contours of the block;
4. the inequality sum |v_r|^2 <= 9 m^2 E_B: smallest E_B for given sum |v_r|^2, an eigenvalue problem (the best constant);
5. the numerical constants: log p, the sum over contours, the final 0.98.
Run: python -I layer_checks.py
"""
import math
import numpy as np


def mul(a, b):
    return np.stack([a[..., 0]*b[..., 0]-a[..., 1]*b[..., 1]-a[..., 2]*b[..., 2]-a[..., 3]*b[..., 3], a[..., 0]*b[..., 1]+a[..., 1]*b[..., 0]+a[..., 2]*b[..., 3]-a[..., 3]*b[..., 2],
                     a[..., 0]*b[..., 2]-a[..., 1]*b[..., 3]+a[..., 2]*b[..., 0]+a[..., 3]*b[..., 1], a[..., 0]*b[..., 3]+a[..., 1]*b[..., 2]-a[..., 2]*b[..., 1]+a[..., 3]*b[..., 0]], -1)


inv = lambda a: a*np.array([1, -1, -1, -1])


def link(d, s, m):
    t = math.pi/m*s; q = np.zeros(4); q[0] = math.cos(t); q[1+d] = math.sin(t); return q


def face(m, L):
    A = np.zeros((2, L, L, 4))
    for x in range(L):
        for y in range(L): A[0, x, y] = link(0, (-1)**(x//m), m); A[1, x, y] = link(1, (-1)**(y//m), m)
    return A


def step(A, x, y, d, o):
    """link variable read along one step from (x,y) in the direction d with orientation o, and the end point."""
    L = A.shape[1]; e = [0, 0]; e[d] = o; x2, y2 = (x+e[0]) % L, (y+e[1]) % L
    return (A[d, x, y] if o > 0 else inv(A[d, x2, y2])), x2, y2


def contour(A, x, y, ox, oy, a, b):
    h = np.array([1., 0, 0, 0]); used = []; p = (x, y)
    for d, o, n in ((0, ox, a), (1, oy, b), (0, -ox, a), (1, -oy, b)):
        for _ in range(n):
            u, x2, y2 = step(A, *p, d, o); used.append((d, *(p if o > 0 else (x2, y2)))); h = mul(h, u); p = (x2, y2)
    assert p == (x, y); return h, used


for m in (4, 8, 16):
    L = 4*m; A = face(m, L); P = mul(mul(A[0], np.roll(A[1], -1, 0)), mul(inv(np.roll(A[0], -1, 1)), inv(A[1])))
    cost = 1-P[..., 0]; ok = True; count = {}
    for bx in range(0, L, m):
        for by in range(0, L, m):
            c = {}
            for x in range(bx, bx+m+1):
                for y in range(by, by+m+1):
                    ox, oy = (1 if x-bx <= m//2 else -1), (1 if y-by <= m//2 else -1)
                    for a, b, axis in ((m//2, m//4, 2), (m//4, m//2, 1)):
                        h, used = contour(A, x % L, y % L, ox, oy, a, b); ok &= abs(abs(h[axis])-1) < 1e-12
                        for e in used: c[e] = c.get(e, 0)+1
            count[(bx, by)] = max(c.values())
    # reflection x -> -x (block line x = 0): the link (x -> x+1) goes to the inverse of the link (-x-1 -> -x)
    X = (-np.arange(L)-1) % L; Y = (-np.arange(L)) % L
    r1 = np.abs(inv(A[0][X])-A[0]).max()+np.abs(A[1][Y]-A[1]).max(); r2 = np.abs(inv(A[1][:, X])-A[1]).max()+np.abs(A[0][:, Y]-A[0]).max()
    # best constant in sum_{r in B} |v_r|^2 <= C m^2 E_B: covariant Laplacian on the closed block, vector part
    n = m+1; M = np.zeros((3*n*n, 3*n*n)); at = lambda x, y: 3*(x*n+y)
    def rot(q): return np.stack([mul(mul(q, np.eye(4)[c+1]), inv(q))[1:] for c in range(3)], 1)
    for x in range(n):
        for y in range(n):
            for d, (x2, y2) in ((0, (x+1, y)), (1, (x, y+1))):
                if x2 > m or y2 > m: continue
                R = rot(link(d, 1, m)); a, b = at(x, y), at(x2, y2); I = np.eye(3)
                M[a:a+3, a:a+3] += I; M[b:b+3, b:b+3] += I; M[a:a+3, b:b+3] -= R; M[b:b+3, a:a+3] -= R.T
    lam = np.linalg.eigvalsh(M)[0]
    print(f'm = {m:2d}: plaquette cost {cost.min():.8f} to {cost.max():.8f}, 2 sin^4(pi/m) = {2*math.sin(math.pi/m)**4:.8f};  contours +-j, +-i: {bool(ok)};  largest use of a link {max(count.values())} <= 8 l = {12*m};'
          f'  reflections {r1:.0e}, {r2:.0e};  best constant {2/lam/m**2:.4f} <= 9')
print('constants: with m^2 <= beta/10^5 and (3 m^2/2 L^2) log(beta) <= 1.5 m^2:')
rate = -25+math.log(64)+4+1.5; p4 = math.exp(rate*16/4)
print(f'   log p <= m^2 (-25 + log 64 + 4 + 1.5) = {rate:.4f} m^2 <= {rate*16:.2f} for m >= 4;  6 p^(1/4) <= {6*p4:.2e};  sum over contours <= {sum(32*n*n*(6*p4)**n for n in range(4, 60)):.1e}')
print(f'   good block: |mean a| >= sqrt(1-9.5/1000) = {math.sqrt(1-.0095):.6f};  2 sqrt(2/1000) = {2*math.sqrt(.002):.4f};  2 x 0.995 - 1 - 0.009 = {2*.995-1-.009:.3f}')
print(f'   counting: (2 (2n+3)^2 + n^2) 4 3^(n-1) <= 32 n^2 3^n for n >= 4: {all((2*(2*n+3)**2+n*n)*4/3 <= 32*n*n for n in range(4, 2000))}')
q = np.linspace(0, math.pi, 200001); w = 2/math.pi*np.sin(q)**2
def cap(r): u = 2*math.asin(r/2); s = np.linspace(0, u, 20001); f = 2/math.pi*np.sin(s)**2; return float(((f[1:]+f[:-1])/2).sum()*(s[1]-s[0]))
print('   cap |q-1| <= r has Haar measure >= r^3/16:', all(cap(r) >= r**3/16 for r in np.linspace(.01, 1, 100)))
for b in (10, 1000, 1e5):
    f = w*np.exp(-b*np.sin(q/2)**2); J = float(((f[1:]+f[:-1])/2).sum()*(q[1]-q[0])); print(f'   beta = {b:g}: J beta^(3/2) = {J*b**1.5:.5f} <= 4/sqrt(pi) = {4/math.sqrt(math.pi):.5f}')
