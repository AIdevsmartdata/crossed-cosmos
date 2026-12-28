"""Wilson SU(2), n=2. Propagate certified inputs, without recomputing spin networks.

python3 -I propagation.py --left 2 --right 2.4 c2.json c3.json [c4.json ...]
Use equal endpoints for an isolated point. Without endpoints use the whole T24
range. Each file is a JSON object or a list of objects. Data at the same beta
may be split across files. All numbers are finite decimal strings or JSON numbers.
Each data object contains beta and at least one of
  T24 = [ [[lo2,hi2],[lo3,hi3],[lo4,hi4]], [...] ]   (neutral sector, nu=0,1)
  w224 = upper bound on w100(2,2,4)                 (optional)
  g224 = upper bound on w110(2,2,4)                 (optional)
  mu34 = [lower0, lower1]                              (ground states)
  mu44 = [[lower0, lower1, ...], [...]]               (including ground states)
These are normalized with c0(beta) per plaquette. A different object has
  a, b, mu34_raw_a = [lower0,lower1], mu34_raw_b = [lower0,lower1]
and asserts a log-affine lower bound throughout [a,b] for each RAW ground
state on 3x4 (36 plaquettes). In all cases raw means exp(beta tr(U)/2).
The output bounds are rounded upwards. Only entirely covered ranges pass.
"""
import argparse
import bisect
import decimal
import hashlib
import json
import math
import sys
from decimal import Decimal as D
from functools import lru_cache
from pathlib import Path

PREC = 48
down = decimal.Context(prec=PREC, rounding=decimal.ROUND_FLOOR)
up = decimal.Context(prec=PREC, rounding=decimal.ROUND_CEILING)
nearest = decimal.Context(prec=PREC, rounding=decimal.ROUND_HALF_EVEN)
decimal.getcontext().prec = PREC
ZERO, ONE = D(0), D(1)
PAIRS = [(D(a), D(b)) for a, b in [
    ('.040','.080'), ('.036','.100'), ('.034','.110'), ('.031','.120'),
    ('.0297','.125'), ('.028','.130'), ('.026','.135')]]  # 1bis v4, Table 3


def check(ok, *message):
    if not ok:
        raise ValueError(message)


def dec(v):
    check(isinstance(v, (D, str, int)) and not isinstance(v, bool), v)
    v = D(v)
    check(v.is_finite(), v)
    return v


class I:
    """Intervals over Decimal. All arithmetic on bounds uses explicit contexts."""
    __slots__ = ('l', 'h')

    def __init__(self, lo, hi=None):
        self.l = lo if isinstance(lo, D) else D(lo)
        self.h = self.l if hi is None else hi if isinstance(hi, D) else D(hi)
        check(self.l <= self.h, self.l, self.h)

    def __neg__(self):
        return I(self.h.copy_negate(), self.l.copy_negate())

    def __add__(self, other):
        y = interval(other)
        return I(down.add(self.l, y.l), up.add(self.h, y.h))

    __radd__ = __add__

    def __sub__(self, other):
        return self + (-interval(other))

    def __rsub__(self, other):
        return (-self) + other

    def __mul__(self, other):
        y = interval(other)
        if self.l >= 0 and y.l >= 0:
            return I(down.multiply(self.l, y.l), up.multiply(self.h, y.h))
        pairs = ((self.l,y.l), (self.l,y.h), (self.h,y.l), (self.h,y.h))
        return I(min(down.multiply(a,b) for a,b in pairs),
                 max(up.multiply(a,b) for a,b in pairs))

    __rmul__ = __mul__

    def __truediv__(self, other):
        y = interval(other)
        check(y.l > 0 or y.h < 0, 'division by zero')
        return self * I(down.divide(ONE, y.h), up.divide(ONE, y.l))

    def __pow__(self, n):
        check(isinstance(n, int) and n >= 0, n)
        v = I(1)
        for _ in range(n):
            v *= self
        return v

    def rounded(self, fn):
        # Decimal.ln, exp and sqrt are correctly rounded to nearest.
        return I(nearest.next_minus(fn(self.l)), nearest.next_plus(fn(self.h)))

    def log(self):
        check(self.l > 0, 'non-positive interval in log', self.l)
        v = self.rounded(nearest.ln)
        return I(ZERO if self.l==1 else v.l, ZERO if self.h==1 else v.h)

    def exp(self):
        v = self.rounded(nearest.exp)
        return I(ONE if self.l==0 else v.l, ONE if self.h==0 else v.h)

    def sqrt(self):
        check(self.l >= 0, 'negative interval in sqrt', self.l)
        v = self.rounded(nearest.sqrt)
        return I(max(ZERO, v.l), v.h if self.h else ZERO)

    def pow32(self):
        return self * self.sqrt()


def interval(v):
    return v if isinstance(v, I) else I(v)


@lru_cache(None)
def character(x,n):
    # c_n = sum (x/2)^(2j+n) / (j!(j+n+1)!). The ratio after j=48 is <= 1/2.
    check(0<=x<=4 and 0<=n<=3, 'range', x,n)
    z = I(x)**2 / 4
    s = t = (I(x)/2)**n / math.factorial(n+1)
    for j in range(1,49):
        t = t*z/(j*(j+n+1))
        s += t
    return I(s.l, (s+t).h)


@lru_cache(None)
def logc0(x):
    return character(x,0).log()


@lru_cache(None)
def plaquette_trial(l,r):
    """Normalized lower bound on 15 excited eigenvalues in both 4x4 sectors.

    Put Z_p = sign_p * chi_1(U_p). The products Z_S for |S|=k<=3 and the
    constant are orthonormal. Their link parities are distinct. Adjacent
    plaquettes give a double link, with electric index 0 or 2. Thus on each
    product's spin support D >= u1^(4*k) min(1,u2/u1^2)^(k-1), since the
    square grid of side 4 has no triangles. For sum c_p=0,
       <Z_S,W sum c_p Z_p> = A_k sum_{p in S} c_p
    by the one-character expansion of the 2D torus. The sum of squares of
    the latter sums is binomial(14,k-1) ||c||^2. The norm in W is A_1 ||c||^2.
    Include the constant trial vector. The cross terms vanish by symmetry.
    """
    if l<=0 or r>4:
        return ZERO
    def u(n):
        return I((character(l,n)/character(r,0)).l,
                 (character(r,n)/character(l,0)).h)
    u1,u2,u3 = u(1),u(2),u(3)
    m,q = 2*u1,1+3*u2
    v = q-m**2
    if v.l<=0 or u1.l<=0:
        return ZERO
    rat = min(ONE,(u2/(u1**2)).l)
    total = I(0)
    # A_k = sum_n (-1)^(nu*n) a_n^(k-1) u_n^(15-k) (b_n u_n - a_n^2)
    # a_n,b_n are the nth normalized coefficients of chi_1 w and chi_1^2 w.
    # a_0=m, b_0=q, a_1=q/2 and b_1=m+2u3. For n>=2, |a_n|<=2, |b_n|<=4,
    # u_n <= (r/2)^n/(n+1)! with successive majorant ratio <=1/2.
    z = I(r)**2/24
    for k in (1,2,3):
        n1 = (q/2)**(k-1) * u1**(15-k) * ((m+2*u3)*u1-(q/2)**2)
        err = max(n1.h,n1.l.copy_negate())
        err = I(err) + (2**(k+3))*z**(15-k)
        leading = m**(k-1)*v
        lower = max(ZERO,(leading-err).l)
        if k==1:
            norm = (leading+err).h
        total += math.comb(14,k-1)*I(u1.l)**(4*k)*I(rat)**(k-1)*I(lower)**2
    vacuum = (1-u1**16-2*z**16).l
    return max(ZERO,min(vacuum,(total/norm).l))


def coord(v):
    d = dec(v)
    check(0 <= d <= 4, 'beta', d)
    return d


def pair(obj):
    check(len(obj) == 2, obj)
    values = tuple(dec(x) for x in obj)
    check(min(values) >= 0, values)
    return values


def read(paths):
    traces, ground, excited, cells, charges = {}, {}, {}, [], {}
    for path in paths:
        data = Path(path).read_bytes()
        print('SHA256', hashlib.sha256(data).hexdigest(), path)
        entries = json.loads(data, parse_float=D, parse_int=D)
        for row in entries if isinstance(entries, list) else [entries]:
            if 'mu34_raw_a' in row:
                a, b = coord(row['a']), coord(row['b'])
                p, q = pair(row['mu34_raw_a']), pair(row['mu34_raw_b'])
                check(a < b and min(p+q)>0, row)
                cells.append((a,b,p,q))
                continue
            x = coord(row['beta'])
            check({'T24', 'mu34', 'mu44'}.intersection(row), 'unknown row', row.keys())
            if 'T24' in row:
                data = row['T24']
                check(len(data)==2 and all(len(r)==3 for r in data), x)
                t = tuple(I(*pair(v)) for r in data for v in r)
                check(all(z.l>0 for z in t), 'nonpositive T24', x)
                if x in traces:
                    t = tuple(I(max(u.l,v.l), min(u.h,v.h)) for u,v in zip(t,traces[x]))
                check(all(u.h >= v.l for u,v in zip(t[:3],t[3:])), 'nu labels', x)
                traces[x] = t
            if 'w224' in row:
                w, g = dec(row['w224']), dec(row.get('g224',row['w224']))
                check(w>=0 and g>=0, x)
                charges[x] = tuple(map(min, (w,g), charges.get(x,(w,g))))
            if 'mu34' in row:
                raw = pair(row['mu34'])
                check(min(raw)>0, x)
                ground[x] = tuple(map(max, raw, ground.get(x,raw)))
            if row.get('mu44'):
                data = row['mu44']
                check(len(data)==2, x)
                spectra = []
                for r in data:
                    z = sorted((dec(v) for v in r), reverse=True)
                    check(z and z[-1]>=0, x)
                    spectra.append(z[1:])
                excited.setdefault(x, []).append(spectra)
    check(traces and (ground or cells), 'missing inputs')
    return traces, ground, excited, cells, charges


def w2max(t):
    return (I(t[2].h) + t[5].h)/2


def flux(t, k):
    return max(ZERO, (I(t[k].h) - t[k+3].l).h)   # 2 w, for times k+2


def ratio2(t):
    # X_+(2) <= W2 + 2 w^2 by lengthening a transverse side.
    return I(1) + I(flux(t,0))**2 / (2*w2max(t))


def affine(a,b,va,vb,x):
    if a == b:
        check(x==a, a,b,x)
        return va
    return va + (vb-va)*((I(x)-a)/(I(b)-a))


def polynomial(nodes, values, shift, probe, upper):
    """Signed interpolant of exp(-affine)*positive Laplace transform.
    The remainder has the sign of prod(x-node) for an even number of nodes.
    Values are intervals. On a given cell the sign of each basis function is fixed.
    """
    check(len(nodes)%2==0 and len(nodes)==len(values), 'nodes')
    right = sum(v>probe for v in nodes)
    check(bool(right%2)==upper and probe not in nodes, 'wrong remainder sign')
    coeff = [I(0) for _ in nodes]
    for j, (x, y) in enumerate(zip(nodes,values)):
        p = [I(1)]
        negative = False
        for z in nodes:
            if z == x:
                continue
            negative ^= (probe<z) != (x<z)
            c = I(shift)-z
            p = [(v*c+w)/(I(x)-z) for v,w in zip(p+[I(0)],[I(0)]+p)]
        v = y.h if upper != negative else y.l
        coeff = [u+v*w for u,w in zip(coeff,p)]
    return coeff


def horner(coeff,t):
    v = I(0)
    for a in reversed(coeff):
        v = v*t + a
    return v


def bracket(nodes, x):
    if x < nodes[0] or x > nodes[-1]:
        return None
    j = bisect.bisect_left(nodes, x)
    if x==nodes[j]:
        return x,x
    return nodes[j-1], nodes[j]


def pieces(nodes, a, b, step):
    if a==b:
        return [(a,b)]
    out = []
    cuts = [a]+sorted({x for x in nodes if a<x<b})+[b]
    for u,v in zip(cuts,cuts[1:]):
        n = max(1,math.ceil((v-u)/step))
        p = [u]+[u+(v-u)*k/n for k in range(1,n)]+[v]
        check(all(x<y for x,y in zip(p,p[1:])), 'collapsed cell')
        out.extend(zip(p,p[1:]))
    return out


class Grid:
    def __init__(self,t,g,e,cells,charges):
        self.charges = charges
        self.t, self.g, self.e, self.cells = t,g,e,cells
        self.x, self.y = sorted(t), sorted(g)
        self.cuts = self.x + self.y + list(e) + [x for a,b,_,_ in cells for x in (a,b)]
        # Divide all raw partition functions by exp(V*affine(beta)), V plaquettes.
        self.logs = {x: 96*logc0(x)+w2max(t[x]).log() for x in self.x}

    @lru_cache(None)
    def upper3(self,x):
        a,b = bracket(self.x,x)
        # X_-(2) <= W2. Both X signs are raw positive Laplace transforms.
        plus = affine(a,b,self.logs[a]+ratio2(self.t[a]).log(),
                      self.logs[b]+ratio2(self.t[b]).log(),x)
        minus = affine(a,b,self.logs[a],self.logs[b],x)
        return ((plus*3/2).exp() + (minus*3/2).exp())/2

    @lru_cache(None)
    def raw3(self,x):
        l = (sum((I(u)**4 for u in self.g[x]), I(0))/2) * (144*logc0(x)).exp()
        return I(l.l, self.upper3(x).h)


class Section:
    """One T24 interval. A common affine shift in beta cancels all volume terms."""
    def __init__(self,G,a,b):
        self.G, self.a, self.b = G,a,b
        self.T = {}
        self.P = [[] for _ in range(6)]
        self.X = max((I(1)+self.point_h2(x)/w2max(G.t[x])).h for x in (a,b))
        self.w2 = []
        self.gpoly = {}
        if a==b:
            return
        i = G.x.index(a)
        probe = (a+b)/2
        # The lower bounds are from four nodes. Outer nodes cost only upper bounds.
        # The upper bounds are from six nodes, supplementing log-convex chords.
        for n in (4,6):
            for d in (1,2):
                k = n//2-1
                ids = sorted([u for j in range(k+1) for u in (i-j*d,i+1+j*d)])
                if min(ids)<0 or max(ids)>=len(G.x):
                    continue
                xx = [G.x[j] for j in ids]
                for h in range(6):
                    if h<3 and n==4:
                        continue
                    self.P[h].append((n==6, polynomial(xx,[self.traces(x)[h] for x in xx],
                                                         a,probe,n==6)))
                if n==6:
                    vv = [(self.traces(x)[2]+self.traces(x)[5])/2 for x in xx]
                    self.w2.append(polynomial(xx,vv,a,probe,True))

    def point_h2(self,x):
        w = (I(flux(self.G.t[x],0))/2).h
        c, g = self.G.charges.get(x,(w,w))
        return I(min(c,w))**2 + I(min(c,g,w))**2

    def shift(self,x):
        return affine(self.a,self.b,self.G.logs[self.a],self.G.logs[self.b],x)

    def traces(self,x):
        if x not in self.T:
            offset = 96*logc0(x)-self.shift(x)
            self.T[x] = tuple(z*((k%3+2)*offset/4).exp() for k,z in enumerate(self.G.t[x]))
        return self.T[x]

    def normalized_factor(self,l,r):
        # The second derivative of log(c0) is a variance, bounded by 1.
        # Lower bound on c0^96 exp(-shift), uniform on this subinterval.
        correction = 12*(I(r)-l)**2
        return min((96*logc0(x)-self.shift(x)-correction).exp().l for x in (l,r))

    def count24(self,l,r):
        a,b = self.a,self.b
        if a==b:
            return self.traces(a), ONE
        ta,tb = self.traces(a),self.traces(b)
        xx = self.G.x
        i = xx.index(a)
        bounds = []
        t = I(l,r)-a
        # The constant trial gives lambda_0 >= int W >= 1 - sum_{n>=1} u_n^8.
        # u_1 <= beta/4; from n=2 onward, use the same series bound as on 4x4.
        vacuum = (1-(I(r)/4)**8-2*(I(r)**2/24)**8).l
        vacuum = I(max(ZERO,vacuum))*I(self.normalized_factor(l,r)).sqrt().sqrt()
        for h in range(6):
            left,right = I(ta[h].h).log(),I(tb[h].h).log()
            hi = max(affine(a,b,left,right,x).exp().h for x in (l,r))
            lo = ZERO
            if h>=3:
                lo = (vacuum**(h%3+2)).l
                # A convex log lies above every extension of a secant.
                for j,k in ((i-1,a),(i+2,b)):
                    if 0<=j<len(xx):
                        f = I(self.traces(k)[h].l).log()
                        g = I(self.traces(xx[j])[h].h).log()
                        lo = max(lo,min(affine(k,xx[j],f,g,x).exp().l for x in (l,r)))
                # Universal fallback from 0 <= (log T_raw)'' <= V^2.
                f,g = I(ta[h].l).log(),I(tb[h].l).log()
                V = 24*(h%3+2)
                err = (V*(I(b)-a))**2/8
                lo = max(lo,min((affine(a,b,f,g,x)-err).exp().l for x in (l,r)))
            for upper,p in self.P[h]:
                y = horner(p,t)
                if upper:
                    hi = min(hi,y.h)
                else:
                    lo = max(lo,y.l)
            bounds.append(I(lo,hi))
        # W2 <= 1 by the shift. Both other estimates are optional.
        w = min(ONE,w2max(bounds).h,*(horner(p,t).h for p in self.w2))
        return bounds,w

    def value3(self,x):
        return self.G.raw3(x)*(-3*self.shift(x)/2).exp()

    def lower3(self,l,r):
        best = ZERO
        for a,b,p,q in self.G.cells:
            if a<=l and r<=b:
                v = I(0)
                for u,w in zip(p,q):
                    f,g = I(u).log(),I(w).log()
                    v += min((4*affine(a,b,f,g,x)-3*self.shift(x)/2).exp().l
                             for x in (l,r))
                best = max(best,(v/2).l)
        xx = self.G.y
        if not xx or l<xx[0] or r>xx[-1]:
            return best
        if l==r and l in self.G.g:
            return max(best,self.value3(l).l)
        a,b = bracket(xx, (l+r)/2)
        check(a<=l<=r<=b, 'C3 cuts', l,r,a,b)
        if a<self.G.x[0] or b>self.G.x[-1]:
            return best
        f,g = I(self.value3(a).l).log(),I(self.value3(b).l).log()
        err = (144*(I(b)-a))**2/8
        best = max(best,min((affine(a,b,f,g,x)-err).exp().l for x in (l,r)))
        if a==b:
            return best
        if a not in self.gpoly:
            pp = []
            j = xx.index(a)
            for d in sorted({1, max(1,round(D('.07')/(b-a))), max(1,round(D('.12')/(b-a)))}):
                u,v = max(j-d,0),min(j+1+d,len(xx)-1)
                if u>=j or v<=j+1:
                    continue
                nodes = [xx[u],a,b,xx[v]]
                if nodes[0]<self.G.x[0] or nodes[-1]>self.G.x[-1]:
                    continue
                pp.append(polynomial(nodes,[self.value3(x) for x in nodes],
                                     a,(a+b)/2,False))
            self.gpoly[a] = pp
        for p in self.gpoly[a]:
            best = max(best,horner(p,I(l,r)-a).l)
        return best

    def mu44(self,l,r,plaquettes):
        # For beta >= x, each unnormalized electric coefficient 2 I_{k+1}/beta
        # is nondecreasing. The unnormalized spatial weight loses at most
        # exp(-16*(beta-x)). Use min-max successively on the two isospectral
        # forms D^(1/2) W D^(1/2), W^(1/2) D W^(1/2).
        values = [[],[]]
        if plaquettes:
            v = (I(plaquette_trial(l,r))*I(self.normalized_factor(l,r)).sqrt()).l
            values = [[v]*15 for _ in range(2)]
        for x,spectra in self.G.e.items():
            if x>l:
                continue
            fac = min((48*logc0(x)-16*(I(z)-x)-self.shift(z)/2).exp().l
                      for z in (l,r))
            for spectrum in spectra:
                for j in (0,1):
                    for k,u in enumerate(spectrum[j]):
                        if k>=len(values[j]):
                            values[j].append(ZERO)
                        values[j][k] = max(values[j][k],down.multiply(fac,u))
        return values

    def verify(self,l,r,parts,plaquettes=False):
        t,w2 = self.count24(l,r)
        A,B,C = [(I(flux(t,k))/2).h for k in range(3)]
        # A >= w100(2,2,4), B >= w100(3,2,4), C >= w010(2,4,4).
        H2 = (2*I(A)**2).h
        if l==r and l in self.G.t:
            z = (96*logc0(l)-self.shift(l)).exp()
            H2 = min(H2, (self.point_h2(l)*z).h)
            if l in self.G.charges:
                A = min(A,(I(self.G.charges[l][0])*z.sqrt()).h)
        # w110(3,2,4) <= w010(3,2,4) <= K_{3/2}(w010(2,2,4)).
        G3 = min(B, ((2*I(A)).pow32()/2).h)
        H3 = (I(B)**2+I(G3)**2).h
        W3 = self.lower3(l,r)
        check(W3>0, 'no W3 lower bound', l,r)
        # The two-bit correction to the flux at (2,4,4) is at most H2.
        J = min(H2,C)
        ph = (((I(C)+J).pow32()+(I(C)-J).pow32())/(2*I(W3))).h
        U,L = min(self.X,(I(w2)+H2).h),(I(W3)-H3).l
        if L<=0:
            return D(99),ph,D(99)
        de = (3*I(U).log()/2 - I(L).log()).h
        check(de>=0,'inconsistent X2, X3',l,r)
        # The signs have opposite favorable shifts. Subdivide H2,H3 if requested.
        m0,m1 = self.mu44(l,r,plaquettes)
        alpha = ZERO
        for i in range(parts):
            u0 = min(U,(I(w2)+(i+1)*I(H2)/parts).h)
            u1 = (I(w2)-i*I(H2)/parts).h
            for j in range(parts):
                l0 = (I(W3)+j*I(H3)/parts).l
                l1 = (I(W3)-(j+1)*I(H3)/parts).l
                if u1<=0 or (I(u0).pow32().h<l0 or I(u1).pow32().h<l1):
                    continue  # this combination of fluxes is impossible
                r0 = excess(u0,l0,m0)
                r1 = excess(u1,l1,m1)
                # Hoelder on the two signs with powers 4 and 4/3.
                bound = (((1+I(r0))**4+(1+I(r1))**4)/2).log().h
                alpha = max(alpha,bound)
        check(alpha>0,'no compatible fluxes',l,r)
        return alpha,ph,de


def excess(U,L,mu):
    """B7, Lemmas 1 and 2. mu[0] is the first excited eigenvalue bound.
    c is rounded up. On [c/2,c], its h majorizes the true h and is increasing.
    """
    c = (I(U)-sum((I(x)**2 for x in mu[1:]),I(0))).h
    M = sum((I(x)**3 for x in mu[1:]),I(0)).h
    check(c>0, 'inconsistent moments')
    lo,hi = (I(c)/2).h,c
    if ((I(L)/U)**2).l <= lo:
        return D(99)
    def h(a):
        return (I(a).pow32()+(I(c)-a).pow32()+M).h
    if h(lo)>L:
        return D(99)
    for _ in range(45):
        x = (lo+hi)/2
        if h(x)<=L:
            lo=x
        else:
            hi=x
    rho = ((I(c)-lo).pow32()+M)/I(lo).pow32()
    return rho.h


def show(x):
    return x.quantize(D('0.00000001'),context=up)


def passes(al,ph):
    return next((str(a)+'/'+str(p) for a,p in PAIRS if al<=a and ph<=p), 'FAIL')


def run(G,left,right,step,details=False,parts=1,plaquettes=False):
    check(G.x[0]<=left<=right<=G.x[-1] and step>0 and parts>0, 'domain',left,right,step)
    print('left right pieces alpha<= phi<= delta<= thresholds gap>=',flush=True)
    total = [ZERO,ZERO,ZERO]
    success = True
    sections = {}
    for l,r in pieces(G.cuts,left,right,step):
        ab = bracket(G.x,(l+r)/2)
        check(ab and ab[0]<=l<=r<=ab[1], 'T24 cuts',l,r)
        if ab not in sections:
            sections[ab] = Section(G,*ab),[]
        S, rows = sections[ab]
        al,ph,de = S.verify(l,r,parts,plaquettes)
        rows.append((l,r,al,ph,de))
        if details:
            print('piece',l,r,show(al),show(ph),show(de),passes(al,ph))
    for _,rows in sections.values():
        u,v,w = (max(row[k] for row in rows) for k in range(2,5))
        total = list(map(max,total,[u,v,w]))
        a,b = rows[0][0],rows[-1][1]
        ok = all(passes(x,y)!='FAIL' for _,_,x,y,_ in rows)
        success &= ok
        marker = passes(u,v)
        if marker=='FAIL' and ok:
            marker='mixed'
        print(a,b,len(rows),show(u),show(v),show(w),marker,'1/24' if ok else '-',flush=True)
        if not ok:
            for l,r,x,y,z in rows:
                if passes(x,y)=='FAIL':
                    print('first failure',l,r,show(x),show(y),show(z))
                    break
    print('TOTAL',left,right,*map(show,total),'PASS 1/24' if success else 'FAIL',flush=True)
    return success


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('paths',nargs='+')
    parser.add_argument('--left',type=coord)
    parser.add_argument('--right',type=coord)
    parser.add_argument('--step',type=dec,default=D('.005'))
    parser.add_argument('--details',action='store_true')
    parser.add_argument('--flux-parts',type=int,default=1)
    parser.add_argument('--plaquettes',action='store_true')
    args = parser.parse_args()
    print('Command:',*sys.argv)
    print('SHA256',hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),__file__)
    G = Grid(*read(args.paths))
    left = args.left if args.left is not None else G.x[0]
    right = args.right if args.right is not None else G.x[-1]
    return 0 if run(G,left,right,args.step,args.details,args.flux_parts,args.plaquettes) else 1


if __name__=='__main__':
    sys.exit(main())
