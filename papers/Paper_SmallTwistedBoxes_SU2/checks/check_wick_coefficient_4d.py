# Section 6, "The power 4": exact coefficient kappa of 1/beta in log Y - N(Lambda,beta), with Wick's formula and no sampling.
# kappa = (1/2)<S3^2> - <S4> + <second order part of the Jacobian>, for the Gaussian field with covariance (-Delta)^{-1} on ker d^*.
# Then the part that remains in y = 2 log Y(n,2n) - log Y(2n,2n): Delta(N,m) = 2 kappa(N,N,n,2n) - kappa(N,N,2n,2n), n = mN.
# Run: python3 -I check_wick_coefficient_4d.py   (needs numpy)
import os; os.environ["OMP_NUM_THREADS"] = "1"; os.environ["OPENBLAS_NUM_THREADS"] = "1"
import numpy as np, itertools, time
T0 = time.time()
ANTI = np.array([[0, 1, 0, 0], [1, 0, 0, 0], [1, 1, 0, 0]])                # colour i: direction 2; j: direction 1; k: both
PL = [(m, k) for m in range(4) for k in range(m+1, 4)]
def parity(t):
    s = 1
    for a in range(3):
        for b in range(a+1, 3):
            if t[a] > t[b]: s = -s
    return s
TR = [(t, parity(t)) for t in itertools.permutations(range(4), 3)]
class Prop:
    def __init__(s, n):
        s.n = n; s.V = V = int(np.prod(n)); s.G = []; s.Q = []; s.Qm = []; s.pi = np.zeros(4); s.th = 0.; s.logdet = 0.
        for c in range(3):
            k = [2*np.pi*(np.arange(n[m])+.5*ANTI[c, m])/n[m] for m in range(4)]
            ph = [np.exp(1j*k[m]).reshape([-1 if a == m else 1 for a in range(4)]) for m in range(4)]
            k2 = sum(abs(p-1)**2 for p in ph)+np.zeros(n); s.logdet += np.log(k2).sum(); s.th = max(s.th, (1/k2).mean())
            tw = np.ones(n, complex)
            for m in range(4): tw = tw*np.exp(2j*np.pi*.5*ANTI[c, m]*np.arange(n[m])/n[m]).reshape([-1 if a == m else 1 for a in range(4)])
            f = lambda A: np.fft.ifftn(A+np.zeros(n))*tw
            G = np.zeros((4, 4)+n); Q = np.zeros((4, 4)+n)
            for m in range(4):
                s.pi[m] += (abs(ph[m]-1)**2/k2).mean()
                for l in range(4):
                    g = f(((m == l)-(ph[m]-1)*np.conj(ph[l]-1)/k2)/k2); q = f((1+ph[m])*np.conj(ph[l]-1)/k2)
                    assert abs(g.imag).max() < 1e-10 and abs(q.imag).max() < 1e-10; G[m, l] = g.real; Q[m, l] = q.real
            s.G.append(G); s.Q.append(Q)
    def dec(s, A, c, d):                                                   # r -> A(r+d), twisted extension
        for m in range(4):
            for _ in range(abs(d[m])):
                sg = np.sign(d[m]); A = np.roll(A, -sg, axis=m)
                if ANTI[c, m]:
                    A = A.copy(); ix = [slice(None)]*4; ix[m] = -1 if sg > 0 else 0; A[tuple(ix)] *= -1
        return A
    def minus(s, A, c):                                                    # r -> A(-r)
        for m in range(4):
            A = np.roll(np.flip(A, m), 1, axis=m)                          # index (-r) mod n
            if ANTI[c, m]: A = A.copy(); ix = [slice(None)]*4; ix[m] = slice(1, None); A[tuple(ix)] *= -1
        return A
E4 = np.eye(4, dtype=int)
slots = lambda m, k: [(1, m, 0*E4[0]), (1, k, E4[m]), (-1, m, E4[k]), (-1, k, 0*E4[0])]
def kappa(n):
    P = Prop(n); V = P.V; s3 = 0.
    for p in PL:
        for q in PL:
            A = slots(*p); B = slots(*q)
            H = [[[a[0]*b[0]*P.dec(P.G[c][a[1], b[1]], c, a[2]-b[2]) for b in B] for a in A] for c in range(3)]
            H = [np.array([[x.reshape(-1) for x in r] for r in h]) for h in H]                     # (4,4,V) for each colour
            for (i, j, k), sg in TR:
                # sum over (l,m,n) of sg' H1[i,l] H2[j,m] H3[k,n]
                x = 0.
                for l in range(4):
                    y = 0.
                    for m in range(4):
                        if m == l: continue
                        r = [z for z in range(4) if z not in (l, m)]
                        y = y+H[1][j, m]*(parity((l, m, r[0]))*H[2][k, r[0]]+parity((l, m, r[1]))*H[2][k, r[1]])
                    x = x+(H[0][i, l]*y).sum()
                s3 += sg*x
    s3 *= V; s4 = 0.
    for p in PL:
        A = slots(*p); C = np.array([[[a[0]*b[0]*P.dec(P.G[c][a[1], b[1]], c, a[2]-b[2])[0, 0, 0, 0] for b in A] for a in A] for c in range(3)])
        tr = C.sum(0); w4 = lambda i, j, k, l: tr[i, j]*tr[k, l]+(C[:, i, k]*C[:, j, l]+C[:, i, l]*C[:, j, k]).sum()    # <(bi.bj)(bk.bl)>
        s4 += sum(w4(i, i, i, i) for i in range(4))/8-sum(w4(i, i, j, j) for i in range(4) for j in range(i+1, 4))/4
        s4 -= .5*sum(w4(i, j, k, k) for i in range(4) for j in range(i+1, 4) for k in range(4) if k not in (i, j))
        s4 -= w4(0, 1, 2, 3)-w4(0, 2, 1, 3)+w4(0, 3, 1, 2)
    s4 *= V
    a2 = [sum(P.G[c][m, m][0, 0, 0, 0] for c in range(3)) for m in range(4)]
    j2 = V*sum(.5*a2[m]*(1-P.pi[m]) for m in range(4))
    x1 = 0.
    for c, d, e in itertools.permutations(range(3)):
        for m in range(4):
            for l in range(4): x1 += (P.G[e][m, l]*P.Q[d][m, l]*P.minus(P.Q[c][l, m], c)).sum()
    j2 += .5*V*x1
    return .5*s3-s4+j2, .5*s3, -s4, j2, P
def line(n, note=''):
    k, a, b, c, P = kappa(n); print(f"{str(n):16s} kappa {k:12.6f} = {a:10.6f} (S3) + {b:10.6f} (S4) + {c:10.6f} (J) ; kappa/V {k/P.V:.6f} ; theta {P.th:.4f} ; |T|^2/V {a/3/P.V:.4f}  {note}"); return k
print("Small boxes (the value on one site is 5/4):")
for n, t in (((1, 1, 1, 1), ''), ((1, 1, 1, 2), ''), ((1, 1, 2, 2), ''), ((1, 1, 2, 4), ''), ((2, 2, 2, 2), ''), ((2, 2, 2, 3), '')): line(n, t)
print("Larger cubes:")
for n in ((3, 3, 3, 3), (4, 4, 4, 4), (6, 6, 6, 6)): line(n)
print("What remains in y at this order: Delta = 2 kappa(N,N,n,2n) - kappa(N,N,2n,2n)")
for N, m in ((1, 1), (1, 2), (1, 3), (1, 4), (2, 1), (2, 2), (3, 1), (3, 2), (4, 1), (5, 1), (6, 1)):
    n = m*N; k1 = kappa((N, N, n, 2*n))[0]; k2 = kappa((N, N, 2*n, 2*n))[0]; D = 2*k1-k2
    print(f"  N {N} m {m} : 2 kappa1 = {2*k1:12.6f}, kappa2 = {k2:12.6f}, Delta = {D:+.6f}, volume of the box (N,N,2n,2n) = {N*N*4*n*n}")
print(f"time {time.time()-T0:.1f} s")
