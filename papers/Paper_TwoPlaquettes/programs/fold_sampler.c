// SU(2) heat bath in d=3, action beta*sum(1-eps_p*Re U_p); optional sum over the 8 centre twists (sign sheets)
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <stdint.h>
typedef struct{double a,b,c,d;} Q;
static uint64_t s[4];
static inline uint64_t rotl(uint64_t x,int k){return (x<<k)|(x>>(64-k));}
static inline uint64_t nx(void){uint64_t r=rotl(s[1]*5,7)*9,t=s[1]<<17;s[2]^=s[0];s[3]^=s[1];s[1]^=s[2];s[0]^=s[3];s[2]^=t;s[3]=rotl(s[3],45);return r;}
static inline double rn(void){return ((nx()>>11)+0.5)*(1.0/9007199254740992.0);}
static inline Q mul(Q p,Q q){Q r;r.a=p.a*q.a-p.b*q.b-p.c*q.c-p.d*q.d;r.b=p.a*q.b+p.b*q.a+p.c*q.d-p.d*q.c;r.c=p.a*q.c+p.c*q.a+p.d*q.b-p.b*q.d;r.d=p.a*q.d+p.d*q.a+p.b*q.c-p.c*q.b;return r;}
static inline Q cj(Q p){Q r={p.a,-p.b,-p.c,-p.d};return r;}
static int L[3],N; static Q *U; static double *eps; // eps[3*x+k] : sign of the plaquette at x orthogonal to direction k
static int *up,*dn;
static int idx(int x,int y,int z){return x+L[0]*(y+L[1]*z);}
static Q staple(int x,int i,int j,int back){ // q with Re P = U_i(x).q (sign included)
  int k=3-i-j; Q q; double e;
  if(!back){ q=mul(mul(U[3*x+j],U[3*up[3*x+j]+i]),cj(U[3*up[3*x+i]+j])); e=eps[3*x+k]; }
  else { int y=dn[3*x+j]; q=mul(mul(cj(U[3*y+j]),U[3*y+i]),U[3*up[3*y+i]+j]); e=eps[3*y+k]; }
  q.a*=e;q.b*=e;q.c*=e;q.d*=e; return q; }
static double plaq(int x,int k){int i=(k+1)%3,j=(k+2)%3; Q p=mul(mul(U[3*x+i],U[3*up[3*x+i]+j]),mul(cj(U[3*up[3*x+j]+i]),cj(U[3*x+j]))); return p.a;}
static double action(void){double S=0;for(int x=0;x<N;x++)for(int k=0;k<3;k++)S+=1-eps[3*x+k]*plaq(x,k);return S;}
static double drawT(double l){
  if(l<1.6){ for(;;){ double r=rn(),t; if(l<1e-8) t=2*r-1; else t=1+log(r+(1-r)*exp(-2*l))/l; if(rn()<sqrt(fmax(0,1-t*t))) return t; } }
  for(;;){ double c=cos(2*M_PI*rn()); double lam=-(log(rn())+c*c*log(rn()))/(2*l); double r=rn(); if(r*r<=1-lam) return 1-2*lam; } }
static void hb(int x,int i,double beta){
  Q k={0,0,0,0}; for(int j=0;j<3;j++) if(j!=i) for(int b=0;b<2;b++){Q q=staple(x,i,j,b);k.a+=q.a;k.b+=q.b;k.c+=q.c;k.d+=q.d;}
  double n=sqrt(k.a*k.a+k.b*k.b+k.c*k.c+k.d*k.d); Q h={1,0,0,0}; if(n>1e-300){h.a=k.a/n;h.b=k.b/n;h.c=k.c/n;h.d=k.d/n;}
  double t=drawT(beta*n),r=sqrt(fmax(0,1-t*t)),z=2*rn()-1,f=2*M_PI*rn(),w=sqrt(1-z*z); Q q={t,r*w*cos(f),r*w*sin(f),r*z};
  U[3*x+i]=mul(q,h); }
int main(int c,char**v){
  if(c<11){fprintf(stderr,"L1 L2 L3 beta ntherm nconf nskip seed mix out\n");return 1;}
  for(int i=0;i<3;i++)L[i]=atoi(v[1+i]); N=L[0]*L[1]*L[2]; double beta=atof(v[4]); long nt=atol(v[5]),nc=atol(v[6]),ns=atol(v[7]); uint64_t sd=atoll(v[8]); int mix=atoi(v[9]);
  for(int i=0;i<4;i++){sd+=0x9E3779B97F4A7C15ULL;uint64_t z=sd;z=(z^(z>>30))*0xBF58476D1CE4E5B9ULL;z=(z^(z>>27))*0x94D049BB133111EBULL;s[i]=z^(z>>31);}
  U=malloc(3*N*sizeof(Q));eps=malloc(3*N*sizeof(double));up=malloc(3*N*sizeof(int));dn=malloc(3*N*sizeof(int));
  for(int z=0;z<L[2];z++)for(int y=0;y<L[1];y++)for(int x=0;x<L[0];x++){int p=idx(x,y,z);up[3*p]=idx((x+1)%L[0],y,z);up[3*p+1]=idx(x,(y+1)%L[1],z);up[3*p+2]=idx(x,y,(z+1)%L[2]);dn[3*p]=idx((x+L[0]-1)%L[0],y,z);dn[3*p+1]=idx(x,(y+L[1]-1)%L[1],z);dn[3*p+2]=idx(x,y,(z+L[2]-1)%L[2]);}
  for(int i=0;i<3*N;i++){Q o={1,0,0,0};U[i]=o;eps[i]=1;}
  int st[3]={L[0],L[1],L[2]}; int tw[3]={0,0,0}; long cnt[8]={0};
  FILE*f=(v[10][0]=='-')?NULL:fopen(v[10],"wb"); double m=0,m2=0; long nb=0; double blk=0; long bl=nc>=20?nc/20:1; double bs=0,bs2=0; int nbk=0;
  for(long t=0;t<nt+nc*ns;t++){
    for(int r=0;r<3*N;r++){int l=(int)(rn()*3*N);hb(l/3,l%3,beta);}
    if(mix)for(int k=0;k<3;k++){ double dS=0; int x=0; for(int q=0;q<st[k];q++){dS+=2*eps[3*x+k]*plaq(x,k);x=up[3*x+k];}
        if(rn()<exp(-beta*dS)){x=0;for(int q=0;q<st[k];q++){eps[3*x+k]*=-1;x=up[3*x+k];}tw[k]^=1;} }
    if(t>=nt&&(t-nt)%ns==ns-1){double S=action();m+=S;m2+=S*S;nb++;blk+=S;cnt[tw[0]+2*tw[1]+4*tw[2]]++; if(nb%bl==0){double b=blk/bl;bs+=b;bs2+=b*b;nbk++;blk=0;}
      if(f){ if(c>11){ static float*df=NULL; if(!df)df=malloc(3*N*sizeof(float)); for(int x=0;x<N;x++)for(int k=0;k<3;k++)df[3*x+k]=(float)(1-eps[3*x+k]*plaq(x,k)); fwrite(df,sizeof(float),3*N,f);} else {fwrite(U,sizeof(Q),3*N,f);fwrite(eps,sizeof(double),3*N,f);} } }
  }
  if(f)fclose(f); m/=nb; double be=nbk>1?sqrt(fmax(0,bs2/nbk-(bs/nbk)*(bs/nbk))/(nbk-1)):0;
  printf("%g %.8f %.8f",beta,m,be); if(mix){for(int i=0;i<8;i++)printf(" %ld",cnt[i]);} printf("\n"); return 0; }
