"""Checks of the constants 13/32 and 5231/7200, of the remark on the 3x3 square, and of the bound B(beta)."""
import math
from fractions import Fraction as F
def I(n,x):
    t=(x/2)**n/math.factorial(n); s=t; k=0
    while True:
        k+=1; t*=(x/2)**2/(k*(n+k)); s+=t
        if t<1e-18*s: return s
def K(beta,a,N=80):  # chain of a S^3 bonds, |T|=1
    w=[n*n*(2*I(n,beta)/beta)**a for n in range(1,N)]
    return sum(wn*(n*n-1)/3 for n,wn in enumerate(w,1))/sum(w)
for b in (10,20,40):
    print("beta",b,"beta/4-K22(T=1)=",b/4-K(b,4),"13/32=",13/32)
g=lambda l:F(12,2+l)+F(12,4+l)+F(16,(2+l)**2)
print("sum T=1",g(0)/32,"T=2x2",(g(0)+2*g(4)+g(8))/32,float((g(0)+2*g(4)+g(8))/32))
# Gaussian determinant, numerical second difference
import cmath
def logdet(th,L):
    c,s=math.cos(th/4),math.sin(th/4); tot=0
    for p2 in range(L):
      for p3 in range(L):
        lam=4*math.sin(math.pi*p2/L)**2+4*math.sin(math.pi*p3/L)**2
        for k in (math.pi/2,math.pi,3*math.pi/2):
            A=lam+(2-2*math.cos(k))*c
            tot+=math.log(A)+math.log(A*A-4*s*s*math.sin(k)**2)
    return tot
h=1e-3
for L in (1,2):
    print("L",L,"-(1/2)d2logdet", -(logdet(h,L)-2*logdet(0,L)+logdet(-h,L))/h/h/2)
# a=b=3 remark
for b in (0.01,0.5,1,2,3,3.9,4,4.05,4.1):
    e2=math.sqrt(7*b/(7*b+6)); e3=math.sqrt(8*b/(8*b+9)); e=(e2+e3)/2
    print("3x3 beta",b,9/8*(e-e*e/(24*b+3)))
for b in (1,1.5,2,2.5,3,4,8):
    e=math.sqrt(7*b/(7*b+6)); print("B",b,b*e-b*e*e/(24*b+3))
print("Kt_a(T=1) a=1..6", {b:[round(a*K(b,a),5) for a in range(1,7)] for b in (0.5,2,6)})
