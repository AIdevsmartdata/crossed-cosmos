"""Run with python3 light.py in a Python environment containing mpmath.
Maxwell libre, modes non constants, 2 polarisations, espace (a n)^3 et periode n.
Chaque composante de Fourier reelle correspond a un oscillateur sur un cercle.
Les cas m*n > 0 explorent une dispersion de deux champs gaussiens libres,
sans prediction sur la masse d'une theorie de jauge.
"""
from collections import Counter
import itertools
from mpmath import iv as q
q.dps=34
nmax=12
shell=Counter(x*x+y*y+z*z for x,y,z in itertools.product(range(-nmax,nmax+1),repeat=3))
del shell[0]
def compute(ratio,mn=0):
    c=2*q.pi/ratio
    total=q.mpf(0)
    for k,j in sorted(shell.items()):
        r=q.exp(-q.sqrt(c*c*k+mn*mn))
        total+=2*j*(q.log(1+r)-q.log(1-r))
    j=nmax+1
    r=q.exp(-c*j)
    geom=q.exp(-c)*(1+q.mpf(1)/j)**2
    assert geom<1
    bound=4*(24*j*j+2)*r/((1-r*r)*(1-geom))
    val=total+q.mpf([0,bound.b])
    print("spatial/time",ratio,"m*n",mn,"nats",val,"bits",val/q.log(2),"tail_nat<=",bound.b)
    return val
I=compute(2)
assert q.mpf("1.9425") < I < q.mpf("1.9435")
assert q.mpf("2.795") < I/q.log(2) < q.mpf("2.805")
for a in [1,3]:
    compute(a)
for m in [2,4,6,8]:
    compute(2,m)
print('threshold .034 nat in bits',q.mpf('0.034')/q.log(2))
