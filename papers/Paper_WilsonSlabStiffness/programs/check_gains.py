"""Finite algebraic checks. Run python3 -I -B check_gains.py."""
import math
from itertools import product
import numpy as np

def check_lift():
    # One cell on the two-torus times three Gaussian coordinates. The wall
    # rotations commute. Their lifts do not. Periodic polynomials and a
    # 3-node Gaussian rule integrate these expressions up to rounding.
    axis = np.array([[0., -1., 0.], [1., 0., 0.], [0., 0., 0.]])
    T = np.stack((.9*axis, -.25*axis))
    g = np.array([[0., 0., .4], [0., 0., -.6]])
    f = np.array([[.4, .45, .2], [-.3, .7, -.1]])
    nodes = np.array(list(product([-1, 0, 1], repeat=3)))
    w = np.where(nodes == 0, 2/3, 1/6).prod(axis=1)
    n = math.sqrt(3)*nodes
    samples = 14
    def cell(x, y):
        M = np.array([[2+.2*np.sin(x), .2*np.cos(y), .22*np.cos(x-y)],
                      [.2*np.cos(y), 1.7+.3*np.sin(y), -.13*np.sin(x+y)],
                      [.22*np.cos(x-y), -.13*np.sin(x+y), 1.4+.12*np.sin(x-y)]])
        b = np.array([.6+.1*np.cos(x), -.3+.2*np.sin(y)])
        return M, b
    tot = np.zeros(7)
    for x, y in product(2*math.pi*np.arange(samples)/samples, repeat=2):
        M, b = cell(x, y)
        assert np.linalg.eigvalsh(M)[0] > .8
        # Derivatives of M and b by complex step.
        t = 1.e-20
        dM, db = (np.stack(pair).imag/t for pair in zip(
            cell(x+1j*t, y), cell(x, y+1j*t)))
        Gamma = dM-T@M+M@T
        Z = f@M
        Y = b+n@Z.T
        score = n@M@g.T
        dY = np.stack([db[i]+n@dM[i]@f.T+(n@T[i].T+g[i]@M)@Z.T for i in range(2)],axis=1)
        S = (score*Y).sum(axis=1)-np.trace(dY,axis1=1,axis2=2)
        crossed = np.einsum("nij,nji->n", dY, dY)
        Q = g@M@M@g.T
        hessian = ((Y@Q)*Y).sum(axis=1)
        rest = 2*np.einsum("ni,jd,jde,ie->n",Y,Z,Gamma,g)
        bracket = sum(Y[:,j]*(Z[i]@(Gamma[i]@g[j]-Gamma[j]@g[i]))
                      for i,j in product(range(2),repeat=2))
        hnoise = sum(Y[:,j]*Y[:,i]*(n@Gamma[j]@g[i])
                     for i,j in product(range(2),repeat=2))
        tot += np.stack([S,S*S,crossed,hessian,rest,bracket,hnoise])@w/samples**2
    mean, lhs, a, b, r, br, h = tot
    print("Lift. Mean %.4g, second moment %.12f, crossed %.12f, main Hessian %.12f"%(mean,lhs,a,b))
    print("Remainder %.12f = bracket %.12f + noise Hessian %.12f"%(r,br,h))
    print("Closure error %.3g. Error if bracket dropped %.8g"%(abs(lhs-a-b-r), abs(lhs-a-b-h)))
    assert max(abs(mean), abs(lhs-a-b-r), abs(r-br-h)) < 1.e-11
    assert min(abs(r),abs(br))>1.e-4

def check_profiles():
    x,y = np.meshgrid(*([2*math.pi*np.arange(32)/32]*2))
    w = (1-np.cos(x))*(1-np.cos(y))
    u = (2+np.sin(x))*w
    def derivative(f,axis):
        return np.fft.ifft(np.fft.fft(f,axis=axis)*(2j*math.pi*np.fft.fftfreq(32,1/32)).reshape(
            (1,32) if axis else (32,1)),axis=axis).real
    signal=np.array([(u*derivative(w,a)-w*derivative(u,a)).mean() for a in (1,0)])
    print("Short step. Oriented integral / pi = %.12f, %.12f"%tuple(signal/math.pi))
    assert np.linalg.norm(signal-[3*math.pi,0])<1.e-11
    for f,g,lam,p,q in ((u,w,9,1-np.sin(x),math.sqrt(3)*np.cos(x)),
                        (w,u,1,1+np.sin(x),np.cos(x))):
        sq=f*f+2*(p*w)**2+(q*w)**2
        assert np.max(abs(sq-lam*g*g)) < 1.e-12
        err=max(np.max(abs(sq*derivative(g,a)-lam/3*derivative(g**3,a))) for a in (0,1))
        print("Three squares, lambda = %d, gradient residual %.3g"%(lam,err))
        assert err<1.e-9

def check_crossing():
    rng=np.random.default_rng(411)
    m=7
    d=rng.standard_normal((2*m,2*m))
    unitary=np.kron(np.eye(m),np.array([[1,1j],[1,-1j]])/math.sqrt(2))
    z=unitary@d@unitary.T
    correct=np.vdot(z,z.T)
    incorrect=(z*z.T).sum()
    print("Crossed term. Real %.12f, unitary %.12f, without conjugation %.12f"%
          (np.trace(d@d),correct.real,incorrect.real))
    assert abs(correct-np.trace(d@d))<1.e-11 and abs(correct-incorrect)>1.e-3

if __name__=="__main__":
    check_lift()
    check_profiles()
    check_crossing()
