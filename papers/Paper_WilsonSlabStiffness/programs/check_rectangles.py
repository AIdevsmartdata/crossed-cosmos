"""Finite algebraic checks. Run python3 -I -B check_rectangles.py."""
from itertools import product
from random import Random
from fractions import Fraction

rng = Random(20261227)
one = (1, 0, 0, 0)
units = list(product((-.5,.5), repeat=4))
units += [tuple(s*int(i==j) for j in range(4)) for i in range(4) for s in (-1,1)]


def mul(x,y):
    a,b,c,d = x
    e,f,g,h = y
    return (a*e-b*f-c*g-d*h, a*f+b*e+c*h-d*g,
            a*g-b*h+c*e+d*f, a*h+b*g-c*f+d*e)


def star(x):
    return x[0],-x[1],-x[2],-x[3]


def delta(x,y):
    return tuple(a-b for a,b in zip(x,y))


def dot(x,y):
    return sum(a*b for a,b in zip(x,y))


def norm(x):
    return dot(x,x)


def prod(array):
    v = one
    for u in array:
        v = mul(v,u)
    return v


def adj(x,y):
    return prod([x,y,star(x)])


def prefix(n):
    k = 0
    for j in reversed(range(n.bit_length())):
        if n & (1<<j):
            yield k,k+(1<<j)
            k += 1<<j
    assert k == n


def grid(n,r,w):
    p = sorted({0,n,*range(w,n,r)})
    return list(zip(p,p[1:]))


def test(S,s):
    T = [[rng.choice(units) for t in range(s)] for y in range(S+1)]
    P = [[prod(row[:t]) for t in range(s+1)] for row in T]
    def A(y,Y,t):
        return mul(P[Y][t],star(P[y][t]))
    def B(y,Y,t,u):
        return mul(A(y,Y,u),star(A(y,Y,t)))
    for y,t in product(range(S+1),range(s+1)):
        factors = []
        sizes = set()
        for u,w in reversed(list(prefix(y))):
            for l,k in reversed(list(prefix(t))):
                assert (w-u,k-l) not in sizes
                sizes.add((w-u,k-l))
                b = B(u,w,l,k)
                assert norm(delta(b,one)) == norm(delta(prod(T[w][l:k]),prod(T[u][l:k])))
                factors.append(b)
        assert prod(factors+[P[0][t]]) == P[y][t]
    nb = families = 0
    for r in (1,2,4,8):
        if r >= 2*min(S,s):
            continue
        for u,v in product(range(r),repeat=2):
            used = set()
            sums = [0,0]
            families += 1
            for (y,Y),(t,k) in product(grid(S,r,u),grid(s,r,v)):
                p = rng.choice(units)
                ref = dot(p,delta(prod(T[Y][t:k]),prod(T[y][t:k])))
                acc = 0
                nb += 1
                for l in range(t,k):
                    left = mul(star(P[Y][t]),P[Y][l])
                    right = mul(star(P[y][l+1]),P[y][k])
                    coeff = prod([star(left),p,star(right)])
                    for a in range(y,Y):
                        assert (a,l) not in used
                        used.add((a,l))
                        acc += dot(coeff,delta(T[a+1][l],T[a][l]))
                        sums[0] += norm(coeff)
                assert acc == ref
                sums[1] += r*r*norm(p)
            assert sums[0] == len(used) == S*s and sums[0] <= sums[1]
    print(f"{S} x {s}, {(S+1)*(s+1)} prefixes, {families} offsets and {nb} exact rectangles")


for sides in ((4,1),(8,3),(16,7),(16,11)):
    test(*sides)
# [D1,D2] a = (Ad_W - I) T2 T1 a et expansion de l'action à deux directions.
for _ in range(500):
    X,Y,U,V = [rng.choice(units) for i in range(4)]
    W = prod([X,Y,star(U),star(V)])
    a = (0,1,-1,2)
    assert delta(adj(mul(X,Y),a),adj(mul(V,U),a)) == delta(adj(W,adj(mul(V,U),a)),adj(mul(V,U),a))
    A,B,C,D = [(0,*[rng.randrange(-3,4) for j in range(3)]) for i in range(4)]
    vs = [A,adj(X,B),star(adj(mul(W,V),C)),star(adj(W,D))]
    # Développement direct par produit de jets (valeur, coefficient 1, coefficient 2).
    zero = (0,)*4
    def expjet(x):
        return one,x,(-norm(x)/2,0,0,0)
    def const(x):
        return x,zero,zero
    def times(f,g):
        return [tuple(map(sum,zip(*(mul(f[k],g[j-k]) for k in range(j+1))))) for j in range(3)]
    def jets(terms):
        p = const(one)
        for t in terms:
            p = times(p,t)
        return p
    direct = jets([expjet(A),const(X),expjet(B),const(Y),const(star(U)),expjet(star(C)),const(star(V)),expjet(star(D))])
    assert direct == jets([expjet(v) for v in vs]+[const(W)])
    mix = sum(dot((0,*W[1:]),delta(mul(x,y),mul(y,x))) for i,x in enumerate(vs) for y in vs[i+1:])
    assert -2*direct[2][0] == W[0]*norm(tuple(map(sum,zip(*vs))))+mix
print("500 noncommuting faces, exact transport identity and second derivative")
for s in range(1,34):
    c = [Fraction(s-h,s) for h in range(s+1)]
    a = [rng.randrange(-5,6) for i in c]
    lhs = sum((c[h]*a[h]-c[h-1]*a[h-1])**2 for h in range(1,s+1))
    rhs = Fraction(a[0]**2,s)+sum(c[h]*c[h-1]*(a[h]-a[h-1])**2 for h in range(1,s+1))
    assert lhs == rhs
print("33 heights, exact vertical identity")

