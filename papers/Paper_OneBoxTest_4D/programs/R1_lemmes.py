"""Controles par tirages (pas des preuves) des lemmes 1, 2 et 4 de l'article.
Lemmes 1 et 2 : sommes de puissances aleatoires. Lemme 4 : traces X_e^m aleatoires pour un axe de temps,
avec les sommes exactes sur les caracteres a la place des majorations par les flux a un plan
(on controle l'algebre : Parseval, moyennes de puissances, comptages)."""
import random, math, itertools, cmath
random.seed(20261228)
def d(s,b,x): return math.log1p(x**s)/s-math.log1p(x**b)/b
def spectre():
    k=random.choice([1,2,3,5,20]); g=random.choice([0.05,0.3,1,3])
    return [1.0]+[math.exp(-g*random.expovariate(1.0)-random.choice([0,0.2,1,3])) for _ in range(k)]
def f(y,t): return sum(v**t for v in y)
def D(y,s,b): return math.log(f(y,s))/s-math.log(f(y,b))/b
def R(y,t): return f(y,t)-1
def inv(s,b,Dv):
    lo,hi=0.0,1.0
    for _ in range(80):
        m=(lo+hi)/2
        if d(s,b,m)<Dv: lo=m
        else: hi=m
    return hi
nb=0; bad=0; tol=1e-10
from collections import Counter
cpt=Counter(); ex={}
def chk(nom,cond,info):
    global nb,bad
    nb+=1
    if cond:
        bad+=1; cpt[nom]+=1; ex.setdefault(nom,[]).append(info)
for _ in range(20000):
    y=spectre(); s=random.choice([0.75,1.0,1.25,1.5]); b=s*random.choice([4/3,1.5,2]); w=b*random.choice([1.2,1.5,2,4])
    Ds=D(y,s,b)
    if Ds>=d(s,b,1.0)*0.999: continue
    z=inv(s,b,Ds)
    # lemme 1(a)
    chk('1a',R(y,s)>z**s*(1+1e-9)+tol,(y,s,b,R(y,s),z**s))
    # lemme 1(b) avec x = R(s)^(1/s)
    x=min(0.999999,max(R(y,s),1e-300)**(1/s)*(1+1e-12))
    mu=d(b,w,x)/d(s,b,x)
    chk('1b',D(y,b,w)>mu*Ds*(1+1e-9)+tol,(y,s,b,w,D(y,b,w),mu*Ds))
    chk('1b-mu',mu>(1/b-1/w)/(1/s-1/b)*(1+1e-9),(s,b,w,x,mu))
    # transport
    t=random.uniform(s,b*1.5); u=max(b,t)*random.uniform(1.0001,3)
    chk('transport',D(y,t,u)>d(t,u,z)*(1+1e-7)+tol,(y,s,b,t,u,D(y,t,u),d(t,u,z)))
# lemme 2 : moyennes
for _ in range(5000):
    G=random.choice([2,8,27]); s=0.75; b=1.0; w=random.choice([1.5,2.0])
    ys=[spectre() for _ in range(G)]
    sc=[math.exp(random.uniform(-0.3,0.3)) for _ in range(G)]      # niveaux dominants differents
    def F(t): return sum(c**t*f(y,t) for c,y in zip(sc,ys))/G
    x=max(max(R(y,s),1e-300)**(1/s) for y in ys)
    if x>=0.99: continue
    x=x*(1+1e-12); mu=d(b,w,x)/d(s,b,x)
    lhs=math.log(F(w))/w; rhs=(1+mu)*math.log(F(b))/b-mu*math.log(F(s))/s
    chk('2a',lhs<rhs-1e-9,(G,w,x,lhs,rhs))
    if max(D(y,s,b) for y in ys)>=d(s,b,1.0)*0.999: continue      # hors de l'hypothese x<1
    xx=max(inv(s,b,D(y,s,b)) for y in ys)
    for (t,u) in ((1.5,2.0),(1.0,1.5),(0.75,2.0)):
        chk('2b',math.log(F(t))/t-math.log(F(u))/u>d(t,u,xx)*(1+1e-7)+1e-9,(G,t,u,xx,math.log(F(t))/t-math.log(F(u))/u,d(t,u,xx)))
print('lemmes 1 et 2 : comparaisons',nb,'violations',bad,dict(cpt))
for k,v in ex.items(): print(k,v[:3])
# lemme 4, un axe de temps, groupe cyclique d'ordre N
nb4=0; bad4=0; naif=0
for _ in range(1500):
    N=random.choice([2,2,3,4]); om=cmath.exp(2j*math.pi/N)
    A3=list(itertools.product(range(N),repeat=3))
    v=random.choice([4/3,1.5,2.0]); eps=random.choice([0.5,0.75])
    sp={}
    for e in A3:
        for m in A3:
            base=math.exp(-random.uniform(0,0.2)*(sum(m)>0)) if e==(0,0,0) else random.uniform(0,0.3)
            sp[(e,m)]=[base*t for t in (spectre() if (e==(0,0,0) or random.random()<0.5) else [1.0])]   # une fois sur deux un seul niveau
    def X(e,m,L): return f(sp[(e,m)],L)
    def w(e,mu,L): return sum(om**(-sum(a*b for a,b in zip(mu,m)))*X(e,m,L) for m in A3)/N**3
    e0=(0,0,0); W=w(e0,e0,1.0).real
    wm={mu:w(e0,mu,1.0) for mu in A3}
    Vt=sum(abs(wm[mu]) for mu in A3 if mu!=e0); St=sum(abs(wm[mu])**2 for mu in A3 if mu!=e0)
    # (a)
    for m in A3:
        nb4+=1; bad4+= abs(X(e0,m,1.0)-W)>Vt*(1+1e-9)+1e-12
    nb4+=1; bad4+= abs(sum((X(e0,m,1.0)-W)**2 for m in A3)/N**3-St)>1e-9*(1+St)
    # (b)
    Wv=w(e0,e0,v).real
    nb4+=1; bad4+= Wv>(W*W+St)**(v/2)*(1+1e-9)
    # (c) pour un caractere electrique chi sur un plan
    for chi in range(1,N):
        e=(chi,0,0); we=w(e,e0,1.0).real; tot=sum(abs(w(e,mu,1.0)) for mu in A3)
        nb4+=1; bad4+= w(e,e0,v).real>we*min(N**3*we,tot)**(v-1)*(1+1e-9)+1e-13
        naif+= w(e,e0,v).real>we**v*(1+1e-9)+1e-13      # la borne sans facteur serait fausse ici
    # (d) plan magnetique c = troisieme composante
    up=sum(X(e0,m,1.0) for m in A3 if m[2]==0)/N**2
    Y={}
    for ma in range(N):
        for mb in range(N):
            Y[(ma,mb)]=sum(wm[(ma,mb,mc)] for mc in range(N))
    tot=sum(abs(val)**2 for val in Y.values())
    upv=sum(X(e0,m,v) for m in A3 if m[2]==0)/N**2
    nb4+=1; bad4+= abs(sum(X(e0,m,1.0)**2 for m in A3 if m[2]==0)/N**2-tot)>1e-9*(1+tot)
    nb4+=1; bad4+= upv>tot**(v/2)*(1+1e-9)
    nb4+=1; bad4+= abs(Y[(0,0)].real-up)>1e-9
    # (e)
    if Vt<W:
        ce=eps*(1-eps)/2*(1-Vt/W)**(eps-2)
        nb4+=1; bad4+= w(e0,e0,eps).real<W**eps*(1-ce*St/W**2)*(1-1e-9)
print('lemme 4 : comparaisons',nb4,'violations',bad4)
print('lemme 4(c) : la borne sans le facteur min{N^3 u, u+V}^(v-1), soit u^v, est violee dans',naif,'tirages'+(' : le facteur est necessaire' if naif else ' (ces tirages ne montrent pas que le facteur est necessaire)'))
