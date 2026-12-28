# rectangles.py : spatial Wilson loops of the isotropic SU(2) Wilson model with s >= 2 periodic time steps.
# Usage : python3 -I rectangles.py beta s N amax sweeps_thermal sweeps replicas seed
# Weight exp(beta sum_p (Re U_p - 1)) on (Z/N)^2 x (Z/s), one plaquette per pair of positive directions at every site, N even.
# One sweep = one heat bath (Kennedy-Pendleton) and three overrelaxation passes over all links. One measurement every second sweep.
# Independent replicas, half from a cold and half from a hot spatial start. The errors come from the spread of the replica means only.
# Output : for each rectangle a <= b, the mean W(a,b) over layers, translations and the two orientations, the scaled rate
#   -beta log W/(ab), the constant L_s(a,b), and the same one-loop constant on the N x N torus (zero mode removed).
import sys, time
import numpy as np
beta, s, N, amax, nth, nsw, R, seed = float(sys.argv[1]), *map(int, sys.argv[2:9])
assert s >= 2 and N % 2 == 0
rng = np.random.default_rng([seed, s, N, int(beta*1000)])
V = N*N*s
t, y, x = np.meshgrid(np.arange(s), np.arange(N), np.arange(N), indexing='ij'); t, y, x = t.ravel(), y.ravel(), x.ravel()
site = lambda x, y, t: (t % s)*N*N+(y % N)*N+(x % N)
up = [site(x+1, y, t), site(x, y+1, t), site(x, y, t+1)]
dn = [site(x-1, y, t), site(x, y-1, t), site(x, y, t-1)]
par = (x+y) % 2
classes = [(mu, np.flatnonzero((par == p) & (t == j))) for mu in (0, 1) for j in range(s) for p in (0, 1)]+[(2, np.flatnonzero(par == p)) for p in (0, 1)]

def mul(p, q):
    a, b, c, d = p; e, f, g, h = q
    return np.stack([a*e-b*f-c*g-d*h, a*f+b*e+c*h-d*g, a*g-b*h+c*e+d*f, a*h+b*g-c*f+d*e])
def cj(p): return np.stack([p[0], -p[1], -p[2], -p[3]])
def haar(shape):
    g = rng.normal(size=(4,)+shape); return g/np.sqrt((g*g).sum(0))
def heat(b):                                                   # density exp(b Re g) dg, b array
    w = np.empty_like(b); todo = np.ones(b.shape, bool)
    while todo.any():
        bb = b[todo]; u = rng.random((4, bb.size))
        d = -(np.log(1-u[0])+np.cos(2*np.pi*u[1])**2*np.log(1-u[2]))/bb
        ok = u[3]**2 <= 1-d/2; ww = w[todo]; ww[ok] = 1-d[ok]; w[todo] = ww
        m = todo.copy(); m[todo] = ~ok; todo = m
    c = 2*rng.random(b.shape)-1; ph = 2*np.pi*rng.random(b.shape); r = np.sqrt(np.clip(1-w*w, 0, 1)); q = np.sqrt(1-c*c)
    return np.stack([w, r*q*np.cos(ph), r*q*np.sin(ph), r*c])

U = np.zeros((3, 4, V, R)); U[:, 0] = 1
hot = np.arange(R) % 2 == 1                                    # hot start for the spatial links, temporal links from one (a single phase)
for mu in (0, 1): U[mu][:, :, hot] = haar((V, int(hot.sum())))

def staple(mu, i):
    K = 0
    for nu in range(3):
        if nu == mu: continue
        a, b, c = U[nu][:, up[mu][i]], U[mu][:, up[nu][i]], U[nu][:, i]
        K = K+mul(mul(a, cj(b)), cj(c))
        k = dn[nu][i]
        a, b, c = U[nu][:, up[mu][k]], U[mu][:, k], U[nu][:, k]
        K = K+mul(mul(cj(a), cj(b)), c)
    return K                                                   # sum over plaquettes containing U : Re(U K)
def sweep(over):
    for mu, i in classes:
        K = staple(mu, i); n = np.sqrt((K*K).sum(0)); Kh = cj(K/n)
        new = mul(mul(Kh, cj(U[mu][:, i])), Kh) if over else mul(heat(beta*n), Kh)
        U[mu][:, i] = new/np.sqrt((new*new).sum(0))

cl = [(a, b) for a in range(1, amax+1) for b in range(a, amax+1)]
def loops():
    one = np.zeros((4, V, R)); one[0] = 1; H = [one]; G = [one]
    for a in range(1, amax+1):
        H.append(mul(U[0], H[-1][:, up[0]])); G.append(mul(U[1], G[-1][:, up[1]]))
    sh = [np.arange(V)]; sv = [np.arange(V)]
    for a in range(1, amax+1): sh.append(up[0][sh[-1]]); sv.append(up[1][sv[-1]])
    out = np.zeros((len(cl), R))
    for k, (a, b) in enumerate(cl):
        for c, d in {(a, b), (b, a)}:
            p = mul(H[c], G[d][:, sh[c]]); q = mul(G[d], H[c][:, sv[d]]); out[k] += (p*q).sum(0).mean(0)/len({(a, b), (b, a)})
    return out
def mixed():
    r = 0
    for mu in (0, 1): r = r+(mul(U[2], U[mu][:, up[2]])*mul(U[mu], U[2][:, up[mu]])).sum(0).mean(0)/2
    return r

t0 = time.time()
for k in range(nth): sweep(False); sweep(True); sweep(True); sweep(True)
tot = np.zeros((len(cl), R)); mx = np.zeros(R); nm = 0
for k in range(nsw):
    sweep(False); sweep(True); sweep(True); sweep(True)
    if k % 2: tot += loops(); mx += mixed(); nm += 1
tot /= nm; mx /= nm

def Lconst(a, b, n, torus):
    u = 2*np.pi*np.arange(n)/n; F = lambda m: np.abs(np.exp(1j*np.arange(m)[:, None]*u).sum(0))**2/m
    eta = 4-2*np.cos(u)[:, None]-2*np.cos(u)[None, :]; ka = np.arcsinh(np.sqrt(eta)/2)
    with np.errstate(all='ignore'): q = np.where(eta > 1e-12, np.tanh(ka)/np.tanh(s*ka), 0 if torus else 1/s)
    return 1.5*(F(a)[:, None]*F(b)[None, :]*q).mean()
err = lambda z: z.std(ddof=1)/np.sqrt(z.size)
print("# beta %g s %d torus %dx%d replicas %d thermal %d sweeps %d seed %d time %.0f s" % (beta, s, N, N, R, nth, nsw, seed, time.time()-t0))
print("# equipartition s*beta*(1-W(1,1)) + 2*s*beta*(1-mixed) = %.4f(%.4f), one-loop value 3 s (1 - 1/(s N^2)) + O(1/beta) = %.4f" % (*(lambda z: (z.mean(), err(z)))(s*beta*(1-tot[0])+2*s*beta*(1-mx)), 3*s*(1-1/(s*N*N))))
print("# cold minus hot, W(1,1) : %.2e +- %.2e" % (tot[0, ~hot].mean()-tot[0, hot].mean(), np.hypot(err(tot[0, ~hot]), err(tot[0, hot]))))
print("#  a  b    W            error       rate       error     L_s      L_s on the torus   3/(2s) = %.4f" % (1.5/s))
for k, (a, b) in enumerate(cl):
    w = tot[k]; m, e = w.mean(), err(w)
    print("%4d %2d  %.7f  %.7f  %.5f  %.5f  %.5f  %.5f" % (a, b, m, e, -beta*np.log(m)/(a*b), beta*e/m/(a*b), Lconst(a, b, 512, False), Lconst(a, b, N, True)))
