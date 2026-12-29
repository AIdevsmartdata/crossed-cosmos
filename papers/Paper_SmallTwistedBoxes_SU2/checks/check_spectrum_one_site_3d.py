# Theorem 15 on the smallest square n = 1: exact twisted transfer operator of one spatial site (all electric sectors), reduced to conjugation invariants,
# compared with the free levels as beta grows (omega(1,0) = omega(0,1) = 2 arsinh 1, omega(1,1) = 2 arsinh sqrt 2).
# Run: python3 -I check_spectrum_one_site_3d.py   (needs numpy, scipy)
import numpy as np, time
from scipy.special import i0e
t0=time.time()
def spectre(beta,m=7,nu=30):
    x,w=np.polynomial.hermite.hermgauss(m); w=w*np.exp(x*x)
    # width of the fluctuations ~ 1/sqrt(beta)
    s=np.array([0.594,0.594,0.639])/np.sqrt(beta)
    g=np.stack(np.meshgrid(x,x,x,indexing='ij'),-1).reshape(-1,3)
    W=np.stack(np.meshgrid(w,w,w,indexing='ij'),-1).reshape(-1,3).prod(1)*s.prod()
    a=np.pi/2+g[:,0]*s[0]; b=np.pi/2+g[:,1]*s[1]; c=np.pi/2+g[:,2]*s[2]
    ok=(abs(g[:,0]*s[0])<np.pi/2)&(abs(g[:,1]*s[1])<np.pi/2)&(abs(g[:,2]*s[2])<np.pi/2)
    a,b,c,W=a[ok],b[ok],c[ok],W[ok]
    mes=(2/np.pi)*np.sin(a)**2*(2/np.pi)*np.sin(b)**2*.5*np.sin(c)*W
    # Re(U1U2U1^-1U2^-1) = 1-2 sin^2a sin^2b sin^2c
    comm=1-2*(np.sin(a)*np.sin(b)*np.sin(c))**2
    M=np.exp(-.5*beta*(1+comm))                       # twist -1: cost 1+Re(comm)
    al=np.outer(np.sin(a),np.sin(a)); ga=np.outer(np.sin(b),np.sin(b))
    F2=al**2+ga**2+2*al*ga*np.outer(np.cos(c),np.cos(c)); p=al*ga*np.outer(np.sin(c),np.sin(c))
    sp=np.sqrt(F2+2*p); sm=np.sqrt(np.maximum(F2-2*p,0))   # s1+s2, s1-s2
    # eigenvalues of the quadratic form on quaternions: +sp, sm, -sm, -sp  (s3=0)
    # integral over S^3: \int_0^1 du exp(b u (l1+l2)/2) I0(b u (l1-l2)/2) exp(b(1-u)(l3+l4)/2) I0(b(1-u)(l3-l4)/2)
    l1,l2,l3,l4=sp,sm,-sm,-sp
    uu,wu=np.polynomial.legendre.leggauss(nu)
    # dominant exp(beta*sp) factored out; u near 1: change of scale
    cut=min(1.,40/beta/1.0); v=(uu+1)/2*cut; wv=wu/2*cut  # v=1-u
    I=np.zeros_like(sp)
    for vi,wi in zip(v,wv):
        u=1-vi
        I+=wi*i0e(beta*u*(l1-l2)/2)*np.exp(beta*u*l1-beta*sp)*i0e(beta*vi*(l3-l4)/2)*np.exp(beta*vi*l3)
    ex=-beta*(2-np.outer(np.cos(a),np.cos(a))-np.outer(np.cos(b),np.cos(b))-sp)
    T=np.outer(M,M)*np.exp(ex)*I
    r=np.sqrt(mes); T=r[:,None]*T*r[None]
    ev,vec=np.linalg.eigh(T); o=np.argsort(-ev); ev=ev[o]; vec=vec[:,o]
    # sectors: C1: (x,z)->(-x,-z) ; C2: (y,z)->(-y,-z)
    X=np.round(np.stack([a-np.pi/2,b-np.pi/2,c-np.pi/2],1),12); d={tuple(t):i for i,t in enumerate(X+0.)}
    P1=[d[tuple(t+0.)] for t in np.round(X*[-1,1,-1],12)]; P2=[d[tuple(t+0.)] for t in np.round(X*[1,-1,-1],12)]
    L=np.log(ev[0]/ev[:11])
    sec=[]
    for j in range(11):
        v=vec[:,j]; sec.append((round(float(v@v[P2]),2),round(float(v@v[P1]),2)))
    return L,sec
w1=2*np.arcsinh(1.); w2=2*np.arcsinh(np.sqrt(2.))
lib=sorted([i*w1+j*w1+k*w2 for i in range(5) for j in range(5) for k in range(4)])[:11]
print("free   :",np.round(lib,4))
for beta in (20,40,80,160,320,1000,4000):
    L,sec=spectre(beta)
    print("beta %5d :"%beta,np.round(L,4))
print("sectors (C2,C1) at beta=1000:",sec)
L1,_=spectre(320); L2,_=spectre(1000)
print("beta*(E1-free):",round(320*(L1[1]-lib[1]),3),round(1000*(L2[1]-lib[1]),3))
L3,_=spectre(1000,m=9); print("grid stability:",np.abs(L3-L2).max())
print("time",round(time.time()-t0,1))
