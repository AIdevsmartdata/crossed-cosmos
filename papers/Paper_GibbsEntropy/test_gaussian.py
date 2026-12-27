"""Numerical test of the inequalities (3) and (5) of the note
"Entropy contraction of the Gibbs sampler from a logarithmic Sobolev inequality" on random Gaussian measures.

mu = N(0, Q^-1), nu = N(m, S), nu' = N(m', S'), scalar coordinates. All terms are explicit: the relative entropies, the decreases
D_i(nu) = KL(nu|mu) - KL(nu_{-i}|mu_{-i}), and the Wasserstein distance between Gaussian measures. Here kappa = -lambda_min(Q - diag Q)
and rho = lambda_min(Q). Negative control: with 0.9 kappa in the place of kappa, (3) must fail for the translates of Remark 5.

Usage: python test_gaussian.py        (requires numpy and scipy; exit code 1 if a test fails)
"""
import numpy as np
from scipy.linalg import sqrtm

rng = np.random.default_rng(20261227)


def kl(m, S, Q):
    """KL(N(m,S) | N(0,Q^-1))"""
    return 0.5 * (np.trace(Q @ S) + m @ Q @ m - len(m) - np.linalg.slogdet(Q)[1] - np.linalg.slogdet(S)[1])


def sum_D(m, S, Q):
    C = np.linalg.inv(Q)
    total, n, out = kl(m, S, Q), len(m), 0.0
    for i in range(n):
        J = [j for j in range(n) if j != i]
        out += total - kl(m[J], S[np.ix_(J, J)], np.linalg.inv(C[np.ix_(J, J)]))
    return out


def W2_squared(m, S, m2, S2):
    r = np.real(sqrtm(S))
    return float((m - m2) @ (m - m2) + np.trace(S + S2 - 2 * np.real(sqrtm(r @ S2 @ r))))


def spd(n, s):
    A = rng.normal(size=(n, n + 2)) * s
    return A @ A.T / n + 0.05 * np.eye(n)


worst3 = worst5 = np.inf
negative = trials = 0
for _ in range(4000):
    n = int(rng.integers(2, 6))
    Q = spd(n, 1.0)
    kappa = max(0.0, -np.linalg.eigvalsh(Q - np.diag(np.diag(Q)))[0])
    rho = np.linalg.eigvalsh(Q)[0]
    m, S = rng.normal(size=n), spd(n, rng.uniform(0.2, 2))
    d, f = sum_D(m, S, Q), kl(m, S, Q)
    for k in range(3):
        if k == 0:
            m2, S2 = rng.normal(size=n), spd(n, rng.uniform(0.2, 2))
        elif k == 1:  # close to nu
            m2, S2 = m + 0.1 * rng.normal(size=n), S + 0.01 * spd(n, 1.0)
        else:  # a translate
            m2, S2 = 0.5 * m, S
        worst3 = min(worst3, (d - (f - kl(m2, S2, Q) - 0.5 * kappa * W2_squared(m, S, m2, S2))) / max(1.0, f))
    worst5 = min(worst5, ((1 + kappa / rho) * d - f) / max(1.0, f))
    # negative control: diag Q = 1, nu the translate of mu by an eigenvector v, nu' the translate by (1 - lambda) v
    s = np.sqrt(np.diag(Q))
    P = Q / np.outer(s, s)
    lam, V = np.linalg.eigh(P)
    v, C = V[:, 0], np.linalg.inv(P)
    trials += 1
    right = kl(v, C, P) - kl((1 - lam[0]) * v, C, P) - 0.5 * 0.9 * (1 - lam[0]) * lam[0] ** 2
    negative += sum_D(v, C, P) < right - 1e-12
print(f"(3): smallest relative margin in 12000 cases = {worst3:.3e}")
print(f"(5): smallest relative margin in 4000 cases  = {worst5:.3e}")
print(f"negative control (0.9 kappa): (3) fails {negative} times out of {trials}")
raise SystemExit(0 if worst3 > -1e-9 and worst5 > -1e-9 and negative == trials else 1)
