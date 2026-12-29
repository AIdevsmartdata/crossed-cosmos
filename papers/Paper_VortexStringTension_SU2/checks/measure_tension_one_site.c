/* Section 9, "A measurement", N=1: Monte Carlo estimate (not a proof), SU(2), Wilson. r(M,t) = E_Q[prod_q tanh(beta c_q)] (signs integrated exactly),
   sigma_eff = -log r/(M t) on a torus M=t=n, compared with 2 e^{-2 beta}. If S_*(1)=2 the ratio must stay bounded as beta grows.
   gcc -O3 -o measure_1 measure_tension_one_site.c -lm ; ./measure_1 n seconds_per_beta seed   (here: 6 1.5 1; stops on CPU time, results vary) */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>
#include <stdint.h>
typedef struct{double a,b,c,d;}Q;
static inline Q mul(Q x,Q y){Q r;r.a=x.a*y.a-x.b*y.b-x.c*y.c-x.d*y.d;r.b=x.a*y.b+x.b*y.a+x.c*y.d-x.d*y.c;r.c=x.a*y.c-x.b*y.d+x.c*y.a+x.d*y.b;r.d=x.a*y.d+x.b*y.c-x.c*y.b+x.d*y.a;return r;}
static inline Q cj(Q x){Q r={x.a,-x.b,-x.c,-x.d};return r;}
static uint64_t s[2];static inline uint64_t nx(){uint64_t a=s[0],b=s[1];s[0]=b;a^=a<<23;s[1]=a^b^(a>>17)^(b>>26);return s[1]+b;}
static inline double u(){return (nx()>>11)*(1./9007199254740992.);}
int n;Q*A,*B,*C3,*C4;double be;
#define I(i,j) ((((i)+n)%n)*n+((j)+n)%n)
static inline double re(Q x){return x.a;}
/* site: 1 - Re(-a b a^-1 b^-1); link: 1-Re(a c a'^-1 c^-1), same for b; plaquette: weight cosh(beta c_q) */
static double hol(int i,int j){return re(mul(mul(C3[I(i,j)],C4[I(i+1,j)]),cj(mul(C4[I(i,j)],C3[I(i,j+1)]))));}
static inline double lc(double x){x=fabs(x);return x+log1p(exp(-2*x));}
static double esite(int k){return 1+re(mul(mul(A[k],B[k]),cj(mul(B[k],A[k]))));}
static double elien(int k,int k2,Q c){return 2-re(mul(mul(A[k],c),cj(mul(c,A[k2]))))-re(mul(mul(B[k],c),cj(mul(c,B[k2]))));}
static double ab(int i,int j){int k=I(i,j);return esite(k)+elien(k,I(i+1,j),C3[k])+elien(I(i-1,j),k,C3[I(i-1,j)])+elien(k,I(i,j+1),C4[k])+elien(I(i,j-1),k,C4[I(i,j-1)]);}
static Q pet(double e){Q r={1,e*(2*u()-1),e*(2*u()-1),e*(2*u()-1)};double t=1/sqrt(1+r.b*r.b+r.c*r.c+r.d*r.d);r.a=t;r.b*=t;r.c*=t;r.d*=t;return r;}
int main(int ac,char**av){n=atoi(av[1]);double sec=atof(av[2]);s[0]=12345+atoi(av[3]);s[1]=678910111;int V=n*n;A=malloc(V*sizeof(Q));B=malloc(V*sizeof(Q));C3=malloc(V*sizeof(Q));C4=malloc(V*sizeof(Q));
 double bs[]={1.5,2,2.5,3,3.5,4};
 for(int ib=0;ib<6;ib++){be=bs[ib];for(int k=0;k<V;k++){Q i={0,1,0,0},j={0,0,1,0},o={1,0,0,0};A[k]=i;B[k]=j;C3[k]=C4[k]=o;}
  double e=1.2/sqrt(be);clock_t t0=clock();double s1=0,s2=0,sb=0;long m=0,nb=0,sw=0,acc=0,tr=0;double bl=0;int nbl=0;
  while((double)(clock()-t0)/CLOCKS_PER_SEC<sec){sw++;
   for(int i=0;i<n;i++)for(int j=0;j<n;j++){int k=I(i,j);
     for(int h=0;h<2;h++){Q*X=h?B:A;double E0=ab(i,j);Q o=X[k];X[k]=mul(pet(e),o);double E1=ab(i,j);tr++;if(u()<exp(-be*(E1-E0)))acc++;else X[k]=o;}
     {Q o=C3[k];int k2=I(i+1,j);double E0=be*elien(k,k2,o)-lc(be*hol(i,j))-lc(be*hol(i,j-1));C3[k]=mul(pet(e),o);double E1=be*elien(k,k2,C3[k])-lc(be*hol(i,j))-lc(be*hol(i,j-1));tr++;if(u()<exp(E0-E1))acc++;else C3[k]=o;}
     {Q o=C4[k];int k2=I(i,j+1);double E0=be*elien(k,k2,o)-lc(be*hol(i,j))-lc(be*hol(i-1,j));C4[k]=mul(pet(e),o);double E1=be*elien(k,k2,C4[k])-lc(be*hol(i,j))-lc(be*hol(i-1,j));tr++;if(u()<exp(E0-E1))acc++;else C4[k]=o;}}
   if(sw>300&&sw%4==0){double p=1;for(int i=0;i<n;i++)for(int j=0;j<n;j++)p*=tanh(be*hol(i,j));/* hol can be negative: the sign is part of the product */
     bl+=p;if(++nbl==100){bl/=100;s1+=bl;s2+=bl*bl;m++;bl=0;nbl=0;}}}
  double mo=s1/m,er=sqrt((s2/m-mo*mo)/(m-1));double sg=-log(mo)/V;
  printf("beta=%.1f  n=%d  sweeps=%ld  accept=%.2f  r=%.5f(%.5f)  sigma_eff=%.4e  sigma_eff/(2e^-2beta)=%.3f(%.3f)  -log(sigma_eff)/beta=%.3f\n",be,n,sw,(double)acc/tr,mo,er,sg,sg/(2*exp(-2*be)),er/mo/V/(2*exp(-2*be)),-log(sg)/be);}
 return 0;}
