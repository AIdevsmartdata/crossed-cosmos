"""Check of the section on general groups: SU(N), Wilson action in the defining representation.

Part 1  the one-loop coefficient from the real Hessian of the action around the uniform flux, in the tree gauge,
        against A*C + (B-A)*N with A = N|x|^2/4, B/A = 2-4/N^2 (x: eigenvalues of X, sum zero), C and N from the formula for SU(2);
Part 2  the ratio B/A >= 1 from explicit matrices for 14 representations, reducible ones included.
Floating point, not proofs. Needs numpy and one_loop.py in the same directory."""
import importlib.util as iu, itertools, pathlib
import numpy as np
sp = iu.spec_from_file_location('one_loop', pathlib.Path(__file__).resolve().parent/'one_loop.py'); ol = iu.module_from_spec(sp); sp.loader.exec_module(ol)

def basis(N):                                   # anti-Hermitian, -Tr(T_a T_b) = delta_ab
    G = []
    for i in range(N):
        for j in range(i+1, N):
            a = np.zeros((N, N), complex); a[i, j], a[j, i] = 1, -1; G.append(a/2**.5)
            b = np.zeros((N, N), complex); b[i, j] = b[j, i] = 1j; G.append(b/2**.5)
    for k in range(1, N):
        v = np.zeros(N); v[:k] = 1; v[k] = -k; G.append(1j*np.diag(v)/np.sqrt(k*(k+1)))
    return np.array(G)

def half_log_det(a, b, per, x, th):             # uniform flux F = th/(ab) in direction x, A_1 = F x_0
    N = len(x); G = basis(N); m = len(G); size = (a+1, b+1)+tuple(per); d = len(size); F = th/(a*b); sites = list(itertools.product(*map(range, size)))
    def up(z, k):
        y = list(z); y[k] += 1
        if k > 1: y[k] %= size[k]
        return tuple(y) if y[k] < size[k] else None
    inner = lambda z: 0 < z[0] < a and 0 < z[1] < b
    free = {}
    for z in sites:
        for k in range(d):
            frozen = (not inner(z)) if k > 1 else (z[1-k] in (0, (b, a)[k]))
            if up(z, k) and not frozen and not (k == 0 and inner(z)): free[z, k] = len(free)
    H = np.zeros((m*len(free),)*2); x = np.array(x, float); phase = lambda l: F*l[0][0] if l[1] == 1 else 0.
    for z in sites:
        for p, q in itertools.combinations(range(d), 2):
            zp, zq = up(z, p), up(z, q)
            if zp is None or zq is None: continue
            acc, W = 0., []
            for i, l in enumerate(((z, p), (zp, q), (zq, p), (z, q))):
                if i > 1: acc -= phase(l)
                if l in free:
                    u = np.exp(1j*acc*x); W.append((m*free[l], (1 if i < 2 else -1)*u[None, :, None]*G*u.conj()[None, None, :]))
                if i < 2: acc += phase(l)
            E = np.exp(1j*(F if (p, q) == (0, 1) else 0.)*x)
            for i, (r, M) in enumerate(W):
                for j, (t, Q) in enumerate(W[i:], i):
                    K = -np.einsum('aij,bji,i->ab', M, Q, E).real
                    if i == j: H[r:r+m, t:t+m] += (K+K.T)/2
                    else: H[r:r+m, t:t+m] += K; H[t:t+m, r:r+m] += K.T
    s, v = np.linalg.slogdet(H); assert s > 0; return v/2

def direct(a, b, per, x, s0=.0125):
    s = s0*a*b; g = [half_log_det(a, b, per, x, k*s) for k in range(4)]; return -(3*(g[1]-g[0])-.3*(g[2]-g[0])+(g[3]-g[0])/45)/s**2

def su2_parts(na, nb, per, pts=300):            # integral of Q-q_N and of q_N
    A, B, d = ol.Segment(na), ol.Segment(nb), 2+len(per); y = np.linspace(-19, np.log(45/min(np.concatenate([A.ld, B.ld]))), pts); ch = n = 0.
    for t in np.exp(y):
        q, qs, qt, qn = ol.q_terms(A, B, t, d); f = 2*(y[1]-y[0])*t*ol.heat(per, t)/(na*nb)**2; ch += f*(q-qn); n += f*qn
    return ch, n

def su(N): return [1j*g*2**.5 for g in basis(N)]
def spin(j):
    m = np.arange(j, -j-1, -1); p = np.diag(np.sqrt(j*(j+1)-m[1:]*(m[1:]+1)), 1).astype(complex); return [p+p.conj().T, -1j*(p-p.conj().T), np.diag(2*m).astype(complex)]
def adjoint(G): n = np.trace(G[0]@G[0]).real; return [np.array([[np.trace((a@b-b@a)@c)/n for b in G] for c in G]) for a in G]
def square(G): I = np.eye(len(G[0])); return [np.kron(g, I)+np.kron(I, g) for g in G]
def plus(*R):
    out = []
    for gs in zip(*R):
        M = np.zeros((sum(map(len, gs)),)*2, complex); k = 0
        for g in gs: M[k:k+len(g), k:k+len(g)] = g; k += len(g)
        out.append(M)
    return out
def sp2():
    J = np.block([[np.zeros((2, 2)), np.eye(2)], [-np.eye(2), np.zeros((2, 2))]]); out = []
    for g in su(4):
        h = (g+J@g.T@J)/2
        for q in out: h = h-np.trace(q.conj().T@h)*q
        n = np.sqrt(np.trace(h.conj().T@h).real)
        if n > 1e-9: out.append(h/n)
    return out
def ratio(G, x):                                # B = Tr(X^2 sum Y_j^2)/m - 2A, A = Tr(ad X)^2/8 for Hermitian generators
    m = len(G[0]); L = np.linalg.inv(np.linalg.cholesky(np.array([[np.trace(a@b).real/m for b in G] for a in G]))); T = [sum(c*g for c, g in zip(r, G)) for r in L]
    X = sum(c*t for c, t in zip(x, T)); ad = np.array([[np.trace((X@b-b@X)@c)/m for b in T] for c in T]); A = np.trace(ad@ad).real/8; return np.trace(X@X@sum(t@t for t in T)).real/m/A-2

if __name__ == '__main__':
    for a, b, per, x in [(2, 2, (), (1, -1)), (2, 2, (), (1, -1, 0)), (2, 2, (), (1, 1, -2)), (3, 2, (), (2, -.5, -1.5)), (2, 2, (2,), (1, -1, 0)), (3, 2, (2,), (1, 1, -2)), (2, 2, (2, 2), (1, -1, 0)), (2, 2, (), (1, 2, -4, 1)), (3, 2, (), (1, -1, 0, 0))]:
        N = len(x); ch, n = su2_parts(a, b, per); th = N/4*np.dot(x, x)*(ch+(2-4/N**2)*n); dr = direct(a, b, per, x)
        print('SU(%d) %dx%d periods %-7s x=%-16s Hessian %.7f  formula %.7f  difference %.0e' % (N, a, b, per, x, dr, th, dr-th))
    rng = np.random.default_rng(3); S2, S3, S4 = su(2), su(3), su(4); one = [np.zeros((5, 5), complex)]*3
    for name, G in {'SU(2) 1/2': S2, 'SU(2) 1': spin(1), 'SU(2) 3/2': spin(1.5), 'SU(2) 1/2+1': plus(spin(.5), spin(1)), 'SU(2) 1/2+5*0': plus(spin(.5), one), 'SU(2) 1/2+3': plus(spin(.5), spin(3)), 'SU(3) defining': S3, 'SU(3) adjoint': adjoint(S3),
                    'SU(3) 3+8': plus(S3, adjoint(S3)), 'SU(3) 3x3': square(S3), 'SU(4) defining': S4, 'SU(4) 4x4': square(S4), 'Sp(2) defining': sp2(), 'Sp(2) adjoint': adjoint(sp2())}.items():
        r = [ratio(G, rng.normal(size=len(G))) for _ in range(4)]; print('%-16s dimension %2d  B/A between %.4f and %.4f' % (name, len(G[0]), min(r), max(r)))
