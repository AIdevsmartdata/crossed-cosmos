/* Mixed SU(2) in four dimensions. Usage ./mixed T N N N t 1.2229 1.2460 seconds seed */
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
static double *cp; static int pl[4][4];
static inline void ajoute(Q*S,Q t,double k){S->a+=k*t.a;S->b+=k*t.b;S->c+=k*t.c;S->d+=k*t.d;}
static Q staple(int x,int m){Q S={0,0,0,0};int xm=up[4*x+m];for(int n=0;n<4;n++)if(n!=m){int xn=up[4*x+n],y=dn[4*x+n],ym=up[4*y+m];
 ajoute(&S,mul(mul(LK(xm,n),cj(LK(xn,m))),cj(LK(x,n))),cp[6*x+pl[m][n]]); ajoute(&S,mul(mul(cj(LK(ym,n)),cj(LK(y,m))),LK(y,n)),cp[6*y+pl[m][n]]);}return S;}
static double gauss(void){return sqrt(-2*log(U()))*cos(2*M_PI*U());}
static double S1,S2; static void bruit(double bF,double c){S1=S2=0;double r=sqrt(2*c);for(int x=0;x<V;x++)for(int m=0;m<4;m++)for(int n=m+1;n<4;n++){Q p=mul(LK(x,m),LK(up[4*x+m],n)),q=mul(LK(x,n),LK(up[4*x+n],m));
 double w=p.a*q.a+p.b*q.b+p.c*q.c+p.d*q.d;S1+=w;S2+=w*w;cp[6*x+pl[m][n]]=bF+(c>0?2*c*w+r*gauss():0);}}
static void bain(int x,int m,double be){Q S=staple(x,m);double k=sqrt(S.a*S.a+S.b*S.b+S.c*S.c+S.d*S.d),a0;
 if(k<1e-12){double g[4],n=0;do{n=0;for(int i=0;i<4;i++){g[i]=2*U()-1;n+=g[i]*g[i];}}while(n>1||n<1e-9);n=1/sqrt(n);Q r={g[0]*n,g[1]*n,g[2]*n,g[3]*n};LK(x,m)=r;return;}
 double bk=be*k; a0=0;
 for(;;){ if(bk>1.7){double c=cos(2*M_PI*U()),d=-(log(U())+log(U())*c*c)/bk,r=U(); if(r*r>1-0.5*d) continue; a0=1-d; break;}
          else {double e=exp(-2*bk),z=e+U()*(1-e); a0=1+log(z)/bk; double r=U(); if(r*r>1-a0*a0) continue; break;} }
 double r=sqrt(fmax(0,1-a0*a0)),ct=2*U()-1,st=sqrt(1-ct*ct),ph=2*M_PI*U();Q w={a0,r*st*cos(ph),r*st*sin(ph),r*ct};Q sg={S.a/k,-S.b/k,-S.c/k,-S.d/k};LK(x,m)=mul(w,sg);}
static void relax(int x,int m){Q S=staple(x,m);double k=S.a*S.a+S.b*S.b+S.c*S.c+S.d*S.d;if(k<1e-20)return;Q c=cj(S);Q t=mul(mul(c,cj(LK(x,m))),c);t.a/=k;t.b/=k;t.c/=k;t.d/=k;double n=1/sqrt(t.a*t.a+t.b*t.b+t.c*t.c+t.d*t.d);t.a*=n;t.b*=n;t.c*=n;t.d*=n;LK(x,m)=t;}
static double action(void){double A=0;for(int x=0;x<V;x++)for(int m=0;m<4;m++)for(int n=m+1;n<4;n++){Q p=mul(LK(x,m),LK(up[4*x+m],n)),q=mul(LK(x,n),LK(up[4*x+n],m));A+=p.a*q.a+p.b*q.b+p.c*q.c+p.d*q.d;}return A;}
int main(int argc,char**v){for(int i=0;i<4;i++)L[i]=atoi(v[1+i]);double t=atof(v[5]),bF0=atof(v[6]),bA0=atof(v[7]),T=atof(v[8]);uint64_t g=strtoull(v[9],0,10);double bF=t*bF0,c=4./3*t*bA0;
 for(int i=0;i<4;i++){g+=0x9e3779b97f4a7c15ULL;uint64_t z=g;z=(z^(z>>30))*0xbf58476d1ce4e5b9ULL;z=(z^(z>>27))*0x94d049bb133111ebULL;s[i]=z^(z>>31);}
 {int k=0;for(int m=0;m<4;m++)for(int n=m+1;n<4;n++)pl[m][n]=pl[n][m]=k++;}
 V=L[0]*L[1]*L[2]*L[3];up=malloc(16*V);dn=malloc(16*V);u=malloc(4*V*sizeof(Q));cp=malloc(6*V*sizeof(double));int X[4];for(int x=0;x<V;x++){int t=x;for(int i=0;i<4;i++){X[i]=t%L[i];t/=L[i];}int st=1;for(int i=0;i<4;i++){up[4*x+i]=x+((X[i]+1)%L[i]-X[i])*st;dn[4*x+i]=x+((X[i]+L[i]-1)%L[i]-X[i])*st;st*=L[i];}}
 for(int i=0;i<4*V;i++){Q o={1,0,0,0};u[i]=o;} time_t t0=time(0);long n=0;int NB=64;double *bl=calloc(4000000,sizeof(double));long nb=0;double acc=0;
 double a1=0,a2=0,A1=0,A2=0; double *b1=calloc(4000000,8),*b2=calloc(4000000,8);
#define BAL {bruit(bF,c);for(int x=0;x<V;x++)for(int m=0;m<4;m++)bain(x,m,1.0);for(int h=0;h<2;h++)for(int x=0;x<V;x++)for(int m=0;m<4;m++)relax(x,m);}
 for(long k=0;k<3000;k++)BAL
 while(nb<4000000){BAL a1+=S1;a2+=S2;n++;if(n%NB==0){b1[nb]=a1/NB;b2[nb]=a2/NB;bl[nb]=bF0*b1[nb]+4./3*bA0*b2[nb];nb++;a1=a2=0;if(nb%8==0&&difftime(time(0),t0)>=T)break;}}
 long G=nb/32,m0=0;double M=0,W=0;if(G<1)G=1;long K=nb/G;for(long i=0;i<K;i++){double q=0;for(long h=0;h<G;h++)q+=bl[i*G+h];M+=q/G;}M/=K;for(long i=0;i<K;i++){double q=0;for(long h=0;h<G;h++)q+=bl[i*G+h];W+=(q/G-M)*(q/G-M);}W=sqrt(W/K/(K-1));
 for(long i=0;i<nb;i++){A1+=b1[i];A2+=b2[i];}(void)acc;(void)m0;printf("%d %d %d %d %.4f %.6f %.6f %ld %.7f %.7f\n",L[0],L[1],L[2],L[3],t,M,W,n,A1/nb/(6.0*V),A2/nb/(6.0*V));return 0;}
