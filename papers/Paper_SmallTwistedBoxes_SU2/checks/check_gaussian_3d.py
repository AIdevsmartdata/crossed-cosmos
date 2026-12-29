# Gaussian part of Sections 8, 9 and 11: Hessian at the twisted flat field, determinant identities, mode formula (formula (38)), free levels of Theorem 15,
# the cases without twist and U(1) (Section 11), and a noisy one-site sampling of the constant Z^lin of Section 8.
# Run: python3 -I check_gaussian_3d.py   (needs numpy)
import numpy as np, itertools, math, time
t0=time.time()
np.set_printoptions(precision=6,suppress=True)
# quaternions (w,x,y,z)
def qmul(a,b):
    aw,ax,ay,az=np.moveaxis(a,-1,0); bw,bx,by,bz=np.moveaxis(b,-1,0)
    return np.stack([aw*bw-ax*bx-ay*by-az*bz, aw*bx+ax*bw+ay*bz-az*by,
                     aw*by-ax*bz+ay*bw+az*bx, aw*bz+ax*by-ay*bx+az*bw],-1)
def qinv(a): return a*np.array([1,-1,-1,-1.])
ONE=np.array([1.,0,0,0]); I=np.array([0,1.,0,0]); JJ=np.array([0,0,1.,0]); KK=np.array([0,0,0,1.])
def Ad(q):
    M=np.zeros((3,3))
    for a,e in enumerate([I,JJ,KK]): M[:,a]=qmul(qmul(q,e),qinv(q))[1:]
    return M
def pw(q,n): return q if n else ONE
def hol(kappa,s=1):
    # kappa=(k0,k1,k2) with k0=1: theta01=k2, theta02=k1, theta12=k0
    P0=s*qmul(pw(I,kappa[1]),pw(JJ,kappa[2]))
    return [P0,I,JJ]
def hessian(L,P):
    """matrices d0 (0-forms->1-forms) and d1 (1->2) for links = 1 except on the seams (P_i)."""
    sites=list(itertools.product(*[range(l) for l in L])); idx={x:i for i,x in enumerate(sites)}
    V=len(sites); A=[Ad(p) for p in P]; Id=np.eye(3)
    def step(x,i):
        y=list(x); y[i]+=1; R=Id
        if y[i]==L[i]: y[i]=0; R=A[i]
        return tuple(y),R
    d0=np.zeros((9*V,3*V)); d1=np.zeros((9*V,9*V))
    for x in sites:
        s=idx[x]
        for i in range(3):
            y,R=step(x,i); r=9*s+3*i
            d0[r:r+3,3*idx[y]:3*idx[y]+3]+=R; d0[r:r+3,3*s:3*s+3]-=Id
        for f,(i,j) in enumerate([(0,1),(0,2),(1,2)]):
            r=9*s+3*f; yi,Ri=step(x,i); yj,Rj=step(x,j)
            d1[r:r+3,9*s+3*i:9*s+3*i+3]+=Id; d1[r:r+3,9*idx[yi]+3*j:9*idx[yi]+3*j+3]+=Ri
            d1[r:r+3,9*idx[yj]+3*i:9*idx[yj]+3*i+3]-=Rj; d1[r:r+3,9*s+3*j:9*s+3*j+3]-=Id
    return d0,d1
def logdet_modes(L,kappa):
    """log det of Delta_kappa by the mode formula, time = axis 0"""
    t,n1,n2=L
    P=hol(kappa); sg=[np.diag(Ad(p)) for p in P]
    tot=0; w=[]
    for a in range(3):
        for l1 in range(n1):
            for l2 in range(n2):
                k1=2*np.pi*(l1+(0 if sg[1][a]>0 else .5))/n1; k2=2*np.pi*(l2+(0 if sg[2][a]>0 else .5))/n2
                om=2*np.arcsinh(np.sqrt(np.sin(k1/2)**2+np.sin(k2/2)**2)); w.append(om)
                tot+=t*om+2*np.log(1-sg[0][a]*np.exp(-t*om))
    return tot,np.sort(w)
print("== 1. Hessian at the twisted flat field; d1 d0 = 0; identity det'(d1* d1) = det(Delta0)^2 ==")
for L in [(3,2,2),(3,3,3),(2,3,4),(4,4,4)]:
    for kappa in [(1,0,0),(1,1,0),(1,0,1),(1,1,1)]:
        if L==(4,4,4) and kappa!=(1,0,0): continue
        d0,d1=hessian(L,hol(kappa)); V=np.prod(L)
        assert abs(d1@d0).max()<1e-12
        ev0=np.linalg.eigvalsh(d0.T@d0); ev1=np.linalg.eigvalsh(d1.T@d1)
        nz=(ev1<1e-9).sum(); lm,w=logdet_modes(L,kappa)
        ld0=np.log(ev0).sum(); ld1=np.log(ev1[ev1>1e-9]).sum()
        print(L,kappa,"zero modes",nz,"= 3V",3*V,"| min Delta0 %.4f bound 4/maxL^2 %.4f"%(ev0[0],4/max(L)**2),
              "| ld1-2 ld0 %.1e"%(ld1-2*ld0),"| ld0 - modes %.1e"%(ld0-lm))
print("== 2. counter-checks: no twist, and U(1) (a single neutral colour) ==")
d0,d1=hessian((3,3,3),[ONE,ONE,ONE]); V=27
print("no twist: zero modes",(np.linalg.eigvalsh(d1.T@d1)<1e-9).sum(),"versus 3V =",3*V," kernel of Delta0:",(np.linalg.eigvalsh(d0.T@d0)<1e-9).sum())
# U(1): block of one colour, without sign
print("U(1) (1 colour, the flux -1 does not act on it): zero modes",(np.linalg.eigvalsh(d1.T@d1)<1e-9).sum()//3,"versus V =",V)
print("== 3. free levels: n*omega_m -> pi|m| ==")
for n in [4,5,8,16,33,64]:
    _,w=logdet_modes((2,n,n),(1,0,0)); print(n,(n*w[:10]/np.pi))
print("== 4. constant Zlin on a single site, direct sampling (noisy; see check_constant_one_site_3d.py for the exact integral) ==")
rng=np.random.default_rng(1)
def haar(m):
    x=rng.normal(size=(m,4)); return x/np.linalg.norm(x,axis=1,keepdims=True)
def S1(U0,U1,U2):
    c=lambda a,b: qmul(qmul(a,b),qmul(qinv(a),qinv(b)))[...,0]
    return (1-c(U0,U1))+(1-c(U0,U2))+(1+c(U1,U2))
d0,_=hessian((1,1,1),hol((1,0,0))); D=np.linalg.det(d0.T@d0); print("det Delta =",D)
acc=(10,20,40,80)
# direct Haar sampling, simple and safe
tot={b:0. for b in acc}; tot2={b:0. for b in acc}; N=0
for rep in range(10):
    m=300000; s=S1(haar(m),haar(m),haar(m)); N+=m
    for b in acc:
        e=np.exp(-b*s); tot[b]+=e.sum(); tot2[b]+=(e**2).sum()
for b in acc:
    z=tot[b]/N; er=math.sqrt((tot2[b]/N-z*z)/N); zl=(2*np.pi**2)**-2*(2*np.pi/b)**3*D**-.5
    print("beta",b,"Z/Zlin = %.4f +- %.4f"%(z/zl,er/zl))
print("time",round(time.time()-t0,1),"s")
