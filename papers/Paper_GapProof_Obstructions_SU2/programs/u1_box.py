"""Proposition 4.5: the one-box numbers of U(1) with the Villain weight.

Part 1. The formula (4.4) for W, the mean of the eight twisted partition functions, is compared with the direct sum over the integer
currents k = d psi + h, h even (box 2 x 2 x 2, monopole charges included).
Part 2. Numbers of the proof: 4 eta(pi), D(pi/4), D(6/5), D(pi^2/19.2), the lower bounds 0.17 and (1/2) log K, and the remainder for beta >= 10, n <= e^{beta/3}.
Part 3. The leading term alpha^(0)(n, K), K = n/beta, for finite n and for n -> infinity, and its minimum over K.
Theta(s) = sum_j e^{-s j^2}; D(s) = 4 log Theta(3s) - 3 log Theta(4s); eta(E) = -4 log(1-e^{-3E/2}) + 3 log(1-e^{-2E}).
Run: python -I u1_box.py
"""
import itertools
import math
import numpy as np
from scipy.optimize import minimize_scalar


def theta(s):
    return 1+2*math.fsum(math.exp(-s*j*j) for j in range(1, 2+int(math.sqrt(745/s))) if s*j*j < 745)


D = lambda s: 4*math.log(theta(3*s))-3*math.log(theta(4*s))
eta = lambda E: -4*np.log1p(-np.exp(-1.5*E))+3*np.log1p(-np.exp(-2*E))

# ---- part 1
L = (2, 2, 2); N = 8; sites = list(itertools.product(*map(range, L))); idx = {x: a for a, x in enumerate(sites)}
links = [(idx[x], idx[tuple((x[c]+(c == i)) % L[c] for c in range(3))], i, x[i] == L[i]-1) for x in sites for i in range(3)]
lap = np.zeros((N, N))
for a, b, _, _ in links: lap[a, a] += 1; lap[b, b] += 1; lap[a, b] -= 1; lap[b, a] -= 1
ev = np.linalg.eigvalsh(lap); G = np.linalg.pinv(lap); detp = float(np.prod(ev[1:]))


def direct(beta, M, H):
    """sum over psi (psi(0) = 0, |psi| <= M) and h in (2Z)^3, |h| <= H, of exp(-|d psi + h|^2/2 beta), times (2 pi beta)^(-3N/2)."""
    r = np.arange(-M, M+1); hs = [h for h in range(-H, H+1) if h % 2 == 0]; tot = 0.
    first = np.array(np.meshgrid(*[r]*4, indexing='ij')).reshape(4, -1).astype(np.int16)
    for rest in itertools.product(r, repeat=3):
        psi = np.vstack([np.zeros(first.shape[1], np.int16), first, np.tile(np.array(rest, np.int16)[:, None], (1, first.shape[1]))])
        e = np.zeros((3, len(hs), first.shape[1]))
        for a, b, i, seam in links:
            d = psi[b]-psi[a]
            for q, h in enumerate(hs): e[i, q] += (d+(h if seam else 0))**2
        tot += np.prod(np.exp(-e/(2*beta)).sum(1), axis=0).sum()
    return tot*(2*math.pi*beta)**(-1.5*N)


def formula(beta, Q=2):
    s = 0.; vol = [N/l**2 for l in L]; pos = np.array(sites)
    q = np.array([c for c in itertools.product(range(-Q, Q+1), repeat=N) if sum(c) == 0]); e = np.exp(-2*math.pi**2*beta*np.einsum('ai,ij,aj->a', q, G, q)); P = q@pos
    f = np.ones(len(q))
    for i in range(3): f *= sum(math.exp(-h*h*vol[i]/(2*beta))*np.cos(2*math.pi*h*P[:, i]/L[i]) for h in range(-40, 41, 2))
    pre = (2*math.pi*beta)**(-N-.5)*(detp/N)**-.5
    return pre*float((e*f).sum()), pre*float((e*f)[(q == 0).all(1)].sum())


print('1. box 2 x 2 x 2, W by direct summation, by the formula with charges |q| <= 2, and the ratio of the term q = 0 to the sum')
for beta, M, H in ((.25, 3, 4), (.5, 4, 6), (.8, 5, 6)):
    f, f0 = formula(beta); d = direct(beta, M, H); print(f'   beta = {beta}: {d:.10e}  {f:.10e}   relative difference {abs(d/f-1):.1e}   q = 0 part {f0/f:.4f}')

# ---- part 2
print(f'2. 4 eta(pi) = {4*eta(math.pi):.6f};  D(pi/4) = {D(math.pi/4):.6f};  D(6/5) = {D(1.2):.6f};  D(pi^2/19.2) = {D(math.pi**2/19.2):.6f};  log 2 = {math.log(2):.6f}')
A = lambda K: -math.log(2)+D(math.pi**2/(16*K))+2*D(K)
b1, b2, b3 = 2*D(math.pi/4)-math.log(2), D(math.pi/4)+2*D(1.2)-math.log(2), D(math.pi**2/19.2)-math.log(2)
x = 2*sum(math.exp(-math.pi**2*10*m*m/6) for m in range(1, 5)); Nx = 8*math.exp(10)*x; rem = 1.5*Nx**2*math.exp(Nx)
print(f'   lower bounds for A(K): K <= pi/4: {b1:.6f};  pi/4 <= K <= 6/5: {b2:.6f};  K >= 6/5: {b3:.6f};  smallest value of A on a grid {min(A(math.exp(t)) for t in np.linspace(-5, 7, 4001)):.6f}')
print(f'   beta = 10, n = e^(beta/3): N x = {Nx:.6f}, 3 rho <= {rem:.6f};  total lower bound {4*eta(math.pi)+min(b1, b2, b3)-rem:.6f} > 0.17')
c = lambda K: -math.log(2)+.5*math.log(16*K/math.pi)+math.log(8/9)-3*math.log(theta(4*K))+4*eta(math.pi)-rem-.5*math.log(K)
print(f'   second bound: lower bound for alpha - (1/2) log K at K = 1, 2, 10, 1000: ' + ', '.join(f'{c(K):.4f}' for K in (1, 2, 10, 1000)))

# ---- part 3
jj = np.arange(-60, 61); J = np.hypot(jj[:, None], jj[None]).ravel(); J = J[J > 0]; S0 = float(eta(math.pi*J).sum())


def photon(n):
    k = 2*math.pi*np.arange(2*n)/(2*n); s = np.hypot(2*np.sin(k[:, None]/2), 2*np.sin(k[None]/2)).ravel()[1:]; return float(eta(n*2*np.arcsinh(s/2)).sum())


print('3. alpha^(0) = A(K) + photon part;  photon part for n = 2, 4, 6, 8, 16, 64, infinity:', '  '.join(f'{photon(n):.5f}' for n in (2, 4, 6, 8, 16, 64)), f'  {S0:.5f}')
r = minimize_scalar(lambda u: A(math.exp(u)), bounds=(0, 1), method='bounded', options=dict(xatol=1e-10)); K = math.exp(r.x)
print(f'   minimum over K at n -> infinity: {r.fun+S0:.5f} at K = {K:.4f}, that is 2n = {2*K:.4f} beta')
print('   n -> infinity, K: alpha^(0):  ' + '  '.join(f'{K:g}: {A(K)+S0:.4f}' for K in (.1, .25, .5, 1, 1.5, 2, 3, 5, 10, 100)))
