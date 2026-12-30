/* Elastic walls in a Wilson box (30 December 2026). Box R^d with fixed faces. On the median hyperplanes x_mu = R/2 the term
   lam*(1 - Re(g_x^+ U_l g_{x+mu} w_l(t)^{-1})) is added, with a unitary Higgs field g integrated at the interior wall sites, g = 1 on the
   exterior faces and w_l(t) = exp(t a_l X).  lam = 0 : unpinned box ; lam -> infinity : boxes of side R/2 separated by flat walls.
   Output J(lam) = F_lam''/Q at zero flux, after subtraction of the fixed outer faces (see Section 7 of the article).
   Wilson weight exp(b sum Re U_p). Boundary links = 1. Tree gauge along axis d-1. Background a_nu=(x_mu-R/2)/2, a_mu=-(x_nu-R/2)/2.
   F'' = E[A''] - Var(A') for the full action A in the sampled coordinates, averaged over three colours and over all planes.
   usage : murs_mc R d b sweeps seed group(2=SU(2),1=U(1)) lam */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
typedef struct{double a,x,y,z;}Q;
static unsigned long long s[4];
static inline unsigned long long rotl(unsigned long long x,int k){return (x<<k)|(x>>(64-k));}
static inline unsigned long long nx(){unsigned long long r=rotl(s[1]*5,7)*9,t=s[1]<<17;s[2]^=s[0];s[3]^=s[1];s[1]^=s[2];s[0]^=s[3];s[2]^=t;s[3]=rotl(s[3],45);return r;}
static inline double U01(){return ((nx()>>11)+0.5)*(1.0/9007199254740992.0);}
static inline Q mul(Q p,Q q){Q r={p.a*q.a-p.x*q.x-p.y*q.y-p.z*q.z,p.a*q.x+p.x*q.a+p.y*q.z-p.z*q.y,p.a*q.y-p.x*q.z+p.y*q.a+p.z*q.x,p.a*q.z+p.x*q.y-p.y*q.x+p.z*q.a};return r;}
static inline Q cj(Q p){Q r={p.a,-p.x,-p.y,-p.z};return r;}
static int R,d,V,st[6]; static Q*U,*gg; static double lam; static char*mur,*wl; static int *inter; static double b; static int grp;
static double vm(double k){ /* von Mises angle, density exp(k cos t) */
  if(k<1e-8) return 2*M_PI*U01()-M_PI; double t=1+sqrt(1+4*k*k),r=(t-sqrt(2*t))/(2*k),q=(1+r*r)/(2*r);
  for(;;){double z=cos(M_PI*U01()),f=(1+q*z)/(q+z),c=k*(q-f),u=U01(); if(c*(2-c)-u>0||log(c/u)+1-c>=0) return (U01()<.5?-1:1)*acos(f);} }
static Q bain(double k){ /* density exp(k a) with respect to Haar */ double a;
  if(k<1e-8){ for(;;){a=2*U01()-1; double u=U01(); if(u*u<=1-a*a&&U01()<=exp(k*(a-1))) {break;}} }
  else for(;;){ double r1=log(U01()),r2=log(U01()),c=cos(2*M_PI*U01()),l=-(r1+c*c*r2)/(2*k); double u=U01(); if(u*u<=1-l){a=1-2*l;break;} }
  double z=2*U01()-1,p=2*M_PI*U01(),h=sqrt(fmax(0,1-a*a)),q=sqrt(1-z*z); Q r={a,h*q*cos(p),h*q*sin(p),h*z}; return r;}
int main(int c,char**v){ R=atoi(v[1]);d=atoi(v[2]);b=atof(v[3]);long nb=atol(v[4]);long g=atol(v[5]);grp=atoi(v[6]);lam=atof(v[7]);
  for(int i=0;i<4;i++){g=g*6364136223846793005ULL+1442695040888963407ULL;s[i]=g^(g>>31);} for(int i=0;i<50;i++)nx();
  V=1;for(int m=0;m<d;m++){st[m]=V;V*=R+1;} U=malloc(sizeof(Q)*V*d); int*X=malloc(sizeof(int)*V*d); int nl=0,*Ll=malloc(sizeof(int)*V*d),*Lm=malloc(sizeof(int)*V*d);
  char*in=malloc(V); for(int i=0;i<V;i++){int t=i,o=1;for(int m=0;m<d;m++){X[i*d+m]=t%(R+1);t/=R+1;if(X[i*d+m]==0||X[i*d+m]==R)o=0;}in[i]=o;}
  for(int i=0;i<V*d;i++){Q e={1,0,0,0};U[i]=e;} gg=malloc(sizeof(Q)*V);mur=calloc(V,1);wl=calloc(V*d,1); for(int i=0;i<V;i++){Q e={1,0,0,0};gg[i]=e;for(int m=0;m<d;m++)if(X[i*d+m]==R/2&&in[i])mur[i]=1;}
  if(lam>0)for(int i=0;i<V;i++)for(int m=0;m<d;m++)if(X[i*d+m]<R&&(in[i]||in[i+st[m]]))for(int h=0;h<d;h++)if(h!=m&&X[i*d+h]==R/2)wl[i*d+m]=1;
  for(int i=0;i<V;i++)for(int m=0;m<d;m++)if(X[i*d+m]<R&&(in[i]||in[i+st[m]])){ if(m==d-1){int z=X[i*d+m]; if((z+1<=R/2&&in[i+st[m]])||(z>R/2&&in[i])||(z+1<=R/2&&0))continue;} /* tree gauge : columns along axis d-1 attached to the nearer face */ Ll[nl]=i;Lm[nl]=m;nl++;}
  int np=d*(d-1)/2; double f=1.0; /* flux f through each plaquette of the plane mu nu ; normalized by the number Q of plaquettes that touch an interior vertex */
  double QQ=0; for(int i=0;i<V;i++)if(X[i*d]<R&&X[i*d+1]<R){int j=0;int e=i,n1=i+st[0],n2=i+st[1]; if(in[e]||in[n1]||in[n2]||in[n1+st[1]])j=1; QQ+=j;}
  /* a plaquette with an interior corner has at least one interior link */
  double sd=0,s1[30]={0},s2[30]={0};long n=0; int nblk=20; double *bd=calloc(nblk,8),*bj=calloc(nblk*30,8),*bj2=calloc(nblk*30,8); long *bn=calloc(nblk,sizeof(long)); double pl=0;
  long th=nb/5; for(long t=0;t<nb;t++){
    for(int k=0;k<nl;k++){int i=Ll[k],m=Lm[k];Q A={0,0,0,0};int ip=i+st[m];
      for(int h=0;h<d;h++)if(h!=m){ if(X[i*d+h]<R){Q q=mul(mul(U[ip*d+h],cj(U[(i+st[h])*d+m])),cj(U[i*d+h]));A.a+=q.a;A.x+=q.x;A.y+=q.y;A.z+=q.z;}
        if(X[i*d+h]>0){int w=i-st[h];Q q=mul(mul(cj(U[(w+st[m])*d+h]),cj(U[w*d+m])),U[w*d+h]);A.a+=q.a;A.x+=q.x;A.y+=q.y;A.z+=q.z;} }
      A.a*=b;A.x*=b;A.y*=b;A.z*=b; if(wl[i*d+m]){Q q=mul(gg[ip],cj(gg[i]));A.a+=lam*q.a;A.x+=lam*q.x;A.y+=lam*q.y;A.z+=lam*q.z;}
      double nA=sqrt(A.a*A.a+A.x*A.x+A.y*A.y+A.z*A.z); Q r;
      if(grp==2)r=bain(nA); else {double t0=vm(nA);Q e={cos(t0),0,0,sin(t0)};r=e;}
      if(nA>1e-12){Q ai={A.a/nA,-A.x/nA,-A.y/nA,-A.z/nA};r=mul(r,ai);} double z=1/sqrt(r.a*r.a+r.x*r.x+r.y*r.y+r.z*r.z);r.a*=z;r.x*=z;r.y*=z;r.z*=z;U[i*d+m]=r;}
    if(lam>0)for(int i=0;i<V;i++)if(mur[i]){Q A={0,0,0,0}; for(int m=0;m<d;m++){ if(wl[i*d+m]){Q q=mul(U[i*d+m],gg[i+st[m]]);A.a+=q.a;A.x+=q.x;A.y+=q.y;A.z+=q.z;} if(X[i*d+m]>0&&wl[(i-st[m])*d+m]){Q q=mul(cj(U[(i-st[m])*d+m]),gg[i-st[m]]);A.a+=q.a;A.x+=q.x;A.y+=q.y;A.z+=q.z;} }
      double nA=sqrt(A.a*A.a+A.x*A.x+A.y*A.y+A.z*A.z); Q r; if(grp==2)r=bain(lam*nA); else {double t0=vm(lam*nA);Q e={cos(t0),0,0,sin(t0)};r=e;} if(nA>1e-12){Q ai={A.a/nA,A.x/nA,A.y/nA,A.z/nA};r=mul(ai,r);} double z=1/sqrt(r.a*r.a+r.x*r.x+r.y*r.y+r.z*r.z);r.a*=z;r.x*=z;r.y*=z;r.z*=z;gg[i]=r;}
    if(t<th)continue; if(c>8&&(t-th)%atoi(v[9])==0){static FILE*fo=0;if(!fo)fo=fopen(v[8],"wb");fwrite(U,sizeof(Q),V*d,fo);if(t+atoi(v[9])>=nb)fclose(fo);} int B=(int)((t-th)*nblk/(nb-th)); int q=0; double D2=0;
    for(int mu=0;mu<d;mu++)for(int nu=mu+1;nu<d;nu++){ double D1[3]={0,0,0};
      /* a_nu(x)=f x_mu */
      for(int i=0;i<V;i++)for(int m=0;m<d;m++)if(X[i*d+m]<R)for(int h=m+1;h<d;h++)if(X[i*d+h]<R){ if(m!=nu&&h!=nu&&m!=mu&&h!=mu)continue;
        int n1=i+st[m],n2=i+st[h]; if(!(in[i]||in[n1]||in[n2]||in[n1+st[h]]))continue;
        Q Ua=U[i*d+m],Ub=U[n1*d+h],Uc=U[n2*d+m],Ud=U[i*d+h]; Q T2=mul(Ua,Ub),T3=mul(T2,cj(Uc)),P=mul(T3,cj(Ud)); if(m==mu&&h==nu&&mu==0&&nu==1)pl+=P.a;
        /* U_l -> U_l exp(t a_l X) : w1=Ad(Ua)a_a X, w2=Ad(Ua Ub) a_b X, w3=-Ad(T2) a_c X, w4=-Ad(T3) a_d X */
        double z0=R/2.; /* a_nu=(x_mu-R/2)/2, a_mu=-(x_nu-R/2)/2 */
#define AL(site,dir) ((dir)==nu?.5*(X[(site)*d+mu]-z0):(dir)==mu?-.5*(X[(site)*d+nu]-z0):0.)
        double aa=AL(i,m),ab=AL(n1,h),ac=-AL(n2,m),ad=-AL(i,h);
        for(int col=0;col<3;col++){ if(grp==1&&col!=2)continue; Q e={0,col==0,col==1,col==2}; double W[3]={0,0,0},C[3]={0,0,0};
          Q Ts[4]={Ua,T2,T2,T3};double al[4]={aa,ab,ac,ad}; for(int k=0;k<4;k++)if(al[k]!=0){Q r=mul(mul(Ts[k],e),cj(Ts[k]));double w[3]={al[k]*r.x,al[k]*r.y,al[k]*r.z};
            C[0]+=W[1]*w[2]-W[2]*w[1];C[1]+=W[2]*w[0]-W[0]*w[2];C[2]+=W[0]*w[1]-W[1]*w[0];W[0]+=w[0];W[1]+=w[1];W[2]+=w[2];}
          D2+=b*(P.a*(W[0]*W[0]+W[1]*W[1]+W[2]*W[2])+2*(C[0]*P.x+C[1]*P.y+C[2]*P.z)); D1[col]+=b*(W[0]*P.x+W[1]*P.y+W[2]*P.z);} }
      if(lam>0)for(int i=0;i<V;i++)for(int m=0;m<d;m++)if(wl[i*d+m]){ double z0=R/2.; double al=(m==nu?.5*(X[i*d+mu]-z0):m==mu?-.5*(X[i*d+nu]-z0):0.); if(al==0)continue; Q h=gg[i+st[m]],M=mul(cj(gg[i]),U[i*d+m]);
        for(int col=0;col<3;col++){ if(grp==1&&col!=2)continue; Q e={0,col==0,col==1,col==2}; Q p=mul(e,h),q1=mul(h,e); Q c1={p.a-q1.a,p.x-q1.x,p.y-q1.y,p.z-q1.z}; Q p2=mul(e,c1),q2=mul(c1,e); Q c2={p2.a-q2.a,p2.x-q2.x,p2.y-q2.y,p2.z-q2.z};
          D1[col]-=lam*al*mul(M,c1).a; D2-=lam*al*al*mul(M,c2).a; } }
      for(int col=0;col<3;col++){if(grp==1&&col!=2)continue; bj[B*30+q]+=D1[col];bj2[B*30+q]+=D1[col]*D1[col];q++;} }
    bd[B]+=D2/q; bn[B]++; n++; }
  int nq=np*(grp==2?3:1); double m=0,m2=0,md=0,mv=0; for(int B=0;B<nblk;B++){double va=0;for(int q=0;q<nq;q++)va+=bj2[B*30+q]/bn[B]; /* E J = 0 by the symmetry X -> -X */ va/=nq; double x=(bd[B]/bn[B]-va)/QQ; m+=x;m2+=x*x;md+=bd[B]/bn[B]/QQ;mv+=va/QQ;}
  m/=nblk;m2=sqrt(fmax(0,m2/nblk-m*m)/(nblk-1)); printf("lam=%.3f R=%d d=%d b=%.3f grp=%d J_R=%.4f (%.4f) direct=%.4f var=%.4f perte b-J=%.4f plaq01=%.4f Q=%g nliens=%d\n",lam,R,d,b,grp,m,m2,md/nblk,mv/nblk,b-m,pl/(n*QQ*(grp==1?1:1)),QQ,nl); }
