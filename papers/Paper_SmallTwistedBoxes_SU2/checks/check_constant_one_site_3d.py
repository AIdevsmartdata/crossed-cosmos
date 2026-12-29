# Proposition 17 (Laplace limit Z/Z^lin -> 1, two orbits) and the constant Z^lin of Section 8, on a single site (1,1,1), twist (1,0,0):
# the exact 6-variable integral by Gauss-Hermite quadrature compared with (2 pi^2)^-2 (2 pi/beta)^3 det^-1/2.
# Run: python3 -I check_constant_one_site_3d.py   (needs numpy)
import numpy as np, itertools, math, time
t0=time.time()
def run(beta,m=9):
    x,w=np.polynomial.hermite.hermgauss(m); w=w*np.exp(x*x)
    # widths: S ~ quadratic; scales chosen from the diagonal Hessian
    # variables: a=pi/2+x1, b=pi/2+x2, c=pi/2+x3, U0=exp(u), u=(u1,u2,u3)
    g=np.array(list(itertools.product(range(m),repeat=3)))
    X=x[g]; W=w[g].prod(1)
    s=np.array([1/math.sqrt(4*.5*beta)]*3)
    A=X*s
    a=np.pi/2+A[:,0]; b=np.pi/2+A[:,1]; c=np.pi/2+A[:,2]
    n1=np.array([1.,0,0]); n2=np.stack([np.cos(c),np.sin(c),0*c],1)
    c12=np.cos(a)**2+np.sin(a)**2*(np.cos(2*b)+(1-np.cos(2*b))*np.cos(c)**2)
    jac=(2/np.pi)*np.sin(a)**2*(2/np.pi)*np.sin(b)**2*.5*np.sin(c)
    # U0: u = (ux,uy,uz), rotation of angle 2|u| about u; the Hessian fixes the scales
    su=np.array([1/math.sqrt(4*.5*beta),1/math.sqrt(4*.5*beta),1/math.sqrt(8*.5*beta)])
    U=X*su; r=np.linalg.norm(U,axis=1)+1e-300; e=U/r[:,None]
    jacu=(np.sin(r)/r)**2/(2*np.pi**2)
    tot=0.
    def nRn(n):  # n.R_{U0} n = cos2r+(1-cos2r)(n.e)^2 ; n: (N,3) e:(M,3)
        d=n@e.T; return np.cos(2*r)[None]+(1-np.cos(2*r))[None]*d*d
    c01=np.cos(a)[:,None]**2+np.sin(a)[:,None]**2*nRn(np.tile(n1,(len(a),1)))
    c02=np.cos(b)[:,None]**2+np.sin(b)[:,None]**2*nRn(n2)
    S=(1-c01)+(1-c02)+(1+c12)[:,None]
    tot=((W*jac)[:,None]*(W*jacu)[None]*np.exp(-beta*S)).sum()*s.prod()*su.prod()
    return 2*tot   # two orbits U0 ~ +1 and U0 ~ -1
D=128.
for beta in (10,20,40,80,160,320,1000):
    zl=(2*np.pi**2)**-2*(2*np.pi/beta)**3*D**-.5
    print(beta,"Z/Zlin =",[round(run(beta,m)/zl,6) for m in (7,9,11)])
print("time",round(time.time()-t0,1),"s")
