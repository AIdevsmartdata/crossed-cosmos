/* SU(2) Wilson, dimension 4, boite periodique quelconque. Bain de chaleur (Kennedy-Pendleton ou Creutz) + surrelaxation.
   Mesure <A>, A = somme des (1/2)Tr U_p. usage : su2_4d L0 L1 L2 L3 beta secondes graine
   Sortie : L0 L1 L2 L3 beta moyenne erreur(blocs) balayages plaquette_moyenne */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <stdint.h>
#include <time.h>
typedef struct { double a,b,c,d; } Q;
static uint64_t s[4]; static inline uint64_t rl(uint64_t x,int k){return (x<<k)|(x>>(64-k));}
static inline uint64_t nx(void){uint64_t r=rl(s[1]*5,7)*9,t=s[1]<<17;s[2]^=s[0];s[3]^=s[1];s[1]^=s[2];s[0]^=s[3];s[2]^=t;s[3]=rl(s[3],45);return r;}
static inline double U(void){return ((nx()>>11)+0.5)*(1.0/9007199254740992.0);}
static inline Q mul(Q x,Q y){Q r={x.a*y.a-x.b*y.b-x.c*y.c-x.d*y.d,x.a*y.b+x.b*y.a+x.c*y.d-x.d*y.c,x.a*y.c-x.b*y.d+x.c*y.a+x.d*y.b,x.a*y.d+x.b*y.c-x.c*y.b+x.d*y.a};return r;}
static inline Q cj(Q x){Q r={x.a,-x.b,-x.c,-x.d};return r;} static inline Q add(Q x,Q y){Q r={x.a+y.a,x.b+y.b,x.c+y.c,x.d+y.d};return r;}
static int L[4],V; static int *up,*dn; static Q *u;
#define LK(x,m) u[4*(x)+(m)]
static Q staple(int x,int m){Q S={0,0,0,0};int xm=up[4*x+m];for(int n=0;n<4;n++)if(n!=m){int xn=up[4*x+n],y=dn[4*x+n],ym=up[4*y+m];
 S=add(S,mul(mul(LK(xm,n),cj(LK(xn,m))),cj(LK(x,n)))); S=add(S,mul(mul(cj(LK(ym,n)),cj(LK(y,m))),LK(y,n)));}return S;}
static void bain(int x,int m,double be){Q S=staple(x,m);double k=sqrt(S.a*S.a+S.b*S.b+S.c*S.c+S.d*S.d),a0;
 if(k<1e-12){double g[4],n=0;do{n=0;for(int i=0;i<4;i++){g[i]=2*U()-1;n+=g[i]*g[i];}}while(n>1||n<1e-9);n=1/sqrt(n);Q r={g[0]*n,g[1]*n,g[2]*n,g[3]*n};LK(x,m)=r;return;}
 double bk=be*k; a0=0;
 for(;;){ if(bk>1.7){double c=cos(2*M_PI*U()),d=-(log(U())+log(U())*c*c)/bk,r=U(); if(r*r>1-0.5*d) continue; a0=1-d; break;}
          else {double e=exp(-2*bk),z=e+U()*(1-e); a0=1+log(z)/bk; double r=U(); if(r*r>1-a0*a0) continue; break;} }
 double r=sqrt(fmax(0,1-a0*a0)),ct=2*U()-1,st=sqrt(1-ct*ct),ph=2*M_PI*U();Q w={a0,r*st*cos(ph),r*st*sin(ph),r*ct};Q sg={S.a/k,-S.b/k,-S.c/k,-S.d/k};LK(x,m)=mul(w,sg);}
static void relax(int x,int m){Q S=staple(x,m);double k=S.a*S.a+S.b*S.b+S.c*S.c+S.d*S.d;if(k<1e-20)return;Q c=cj(S);Q t=mul(mul(c,cj(LK(x,m))),c);t.a/=k;t.b/=k;t.c/=k;t.d/=k;double n=1/sqrt(t.a*t.a+t.b*t.b+t.c*t.c+t.d*t.d);t.a*=n;t.b*=n;t.c*=n;t.d*=n;LK(x,m)=t;}
static double action(void){double A=0;for(int x=0;x<V;x++)for(int m=0;m<4;m++)for(int n=m+1;n<4;n++){Q p=mul(LK(x,m),LK(up[4*x+m],n)),q=mul(LK(x,n),LK(up[4*x+n],m));A+=p.a*q.a+p.b*q.b+p.c*q.c+p.d*q.d;}return A;}
int main(int c,char**v){for(int i=0;i<4;i++)L[i]=atoi(v[1+i]);double be=atof(v[5]),T=atof(v[6]);uint64_t g=strtoull(v[7],0,10);for(int i=0;i<4;i++){g+=0x9e3779b97f4a7c15ULL;uint64_t z=g;z=(z^(z>>30))*0xbf58476d1ce4e5b9ULL;z=(z^(z>>27))*0x94d049bb133111ebULL;s[i]=z^(z>>31);}
 V=L[0]*L[1]*L[2]*L[3];up=malloc(16*V);dn=malloc(16*V);u=malloc(4*V*sizeof(Q));int X[4];for(int x=0;x<V;x++){int t=x;for(int i=0;i<4;i++){X[i]=t%L[i];t/=L[i];}int st=1;for(int i=0;i<4;i++){up[4*x+i]=x+((X[i]+1)%L[i]-X[i])*st;dn[4*x+i]=x+((X[i]+L[i]-1)%L[i]-X[i])*st;st*=L[i];}}
 for(int i=0;i<4*V;i++){Q o={1,0,0,0};u[i]=o;} time_t t0=time(0);long n=0;int NB=64;double *bl=calloc(4000000,sizeof(double));long nb=0;double acc=0;
 for(long k=0;k<2000;k++){for(int x=0;x<V;x++)for(int m=0;m<4;m++)bain(x,m,be);for(int x=0;x<V;x++)for(int m=0;m<4;m++)relax(x,m);}
 while(nb<4000000){for(int x=0;x<V;x++)for(int m=0;m<4;m++)bain(x,m,be);for(int x=0;x<V;x++)for(int m=0;m<4;m++)relax(x,m);acc+=action();n++;if(n%NB==0){bl[nb++]=acc/NB;acc=0;if(nb%16==0&&difftime(time(0),t0)>=T)break;}}
 double M=0,W=0;for(long i=0;i<nb;i++)M+=bl[i];M/=nb;for(long i=0;i<nb;i++)W+=(bl[i]-M)*(bl[i]-M);W=sqrt(W/nb/(nb-1));printf("%d %d %d %d %.4f %.6f %.6f %ld %.7f\n",L[0],L[1],L[2],L[3],be,M,W,n,M/(6.0*V));return 0;}
