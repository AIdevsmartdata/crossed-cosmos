# Section 1: certified upper bounds on S_*(2), S_*(3), S_*(4) from explicit fields with finite support and rational coordinates,
# q = (M^2-|s|^2, 2 M s)/(M^2+|s|^2), s integer (stereographic, M=2^20). The action is bounded from above in exact integer arithmetic.
# Run: python3 -I certificate_upper_bounds.py cert_N2.json      (also cert_N3.json, cert_N4.json; standard library only)
import sys,json,time
def verify(path):
    d=json.load(open(path)); N,n,M=d['N'],d['n'],d['M']; tau={tuple(k):-1 for k in d['minus']}; assert len(tau)%2==1
    c=d['links']   # "mu,x1,x2,y3,y4" -> [s1,s2,s3,sign]; absent = 1. d['minus']: plaquettes of sign -1.
    k=d['k']; lo=d['lo']                    # D = [lo,lo+k)^2 in Z^2; the verification uses no periodicity in y: it is a field on Z^2 x Z^2
    def Q(mu,x1,x2,y3,y4):
        """integers (P,den) of the link, any x' in Z^2 (twist i, j)"""
        a,b=x1//N,x2//N; s=c.get(f'{mu},{x1%N},{x2%N},{y3},{y4}')
        if s is None: return (1,0,0,0),1
        # the link must belong to D
        if mu<2: ok=lo<=y3<=lo+k and lo<=y4<=lo+k
        elif mu==2: ok=lo<=y3<lo+k and lo<=y4<=lo+k
        else: ok=lo<=y3<=lo+k and lo<=y4<lo+k
        assert ok
        s1,s2,s3,sg=s; assert sg in (1,-1); r=s1*s1+s2*s2+s3*s3; P=[sg*(M*M-r),sg*2*M*s1,sg*2*M*s2,sg*2*M*s3]
        if a%2: P[2],P[3]=-P[2],-P[3]
        if b%2: P[1],P[3]=-P[1],-P[3]
        return tuple(P),M*M+r
    def mul(x,y): a,b,c_,d_=x; e,f,g,h=y; return (a*e-b*f-c_*g-d_*h,a*f+b*e+c_*h-d_*g,a*g-b*h+c_*e+d_*f,a*h+b*g-c_*f+d_*e)
    cj=lambda x:(x[0],-x[1],-x[2],-x[3]); E=[(1,0,0,0),(0,1,0,0),(0,0,1,0),(0,0,0,1)]; SC=1<<80; tot=0; cnt=0
    for q in tau: assert lo<=q[0]<lo+k and lo<=q[1]<lo+k
    for y3 in range(lo-1,lo+k+1):
        for y4 in range(lo-1,lo+k+1):
            for x1 in range(N):
                for x2 in range(N):
                    for m in range(4):
                        for v in range(m+1,4):
                            X=(x1,x2,y3,y4); A=Q(m,*X); B=Q(v,*[p+q for p,q in zip(X,E[m])]); C=Q(m,*[p+q for p,q in zip(X,E[v])]); D_=Q(v,*X)
                            re=mul(mul(A[0],B[0]),mul(cj(C[0]),cj(D_[0])))[0]; den=A[1]*B[1]*C[1]*D_[1]
                            t=tau.get((y3,y4),1) if (m,v)==(2,3) else 1
                            num=den-t*re; assert num>=0; tot+=-((-num*SC)//den); cnt+=1      # rounded up
    return N,k,cnt,tot,SC
if __name__=='__main__':
    t0=time.time()
    path=sys.argv[1]
    N,k,cnt,tot,SC=verify(path); up=-((-tot*10**8)//SC)
    print(f'CERTIFICATE N={N}: field with finite support (D={k}x{k}), {cnt} plaquettes, S_*({N}) <= {up//10**8}.{up%10**8:08d}   {time.time()-t0:.1f}s')
