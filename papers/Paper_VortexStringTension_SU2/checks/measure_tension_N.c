/* Section 9, "A measurement": Monte Carlo estimate (not a proof) of the tension on the torus (N,N,n,n), SU(2), Wilson, one flux in the plane 12.
   Measure Q: one independent sign per plaquette of the plane 34, drawn given W; heat bath (Kennedy-Pendleton) and over-relaxation for W.
   r = E_Q[prod_q tanh(beta c_q)], sigma_eff = -log r / n^2. Not valid for N=1. The run stops on CPU time: results vary between machines.
   gcc -O3 -o measure_N measure_tension_N.c -lm ; ./measure_N N n beta seconds seed     (here: 2 6, beta = 2.4 2.6 2.8 3.0, seeds 7 and 21, 9 s each) */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>
#include <stdint.h>
typedef struct{double a,b,c,d;}Q;
static inline Q mul(Q x,Q y){Q r;r.a=x.a*y.a-x.b*y.b-x.c*y.c-x.d*y.d;r.b=x.a*y.b+x.b*y.a+x.c*y.d-x.d*y.c;r.c=x.a*y.c-x.b*y.d+x.c*y.a+x.d*y.b;r.d=x.a*y.d+x.b*y.c-x.c*y.b+x.d*y.a;return r;}
static inline Q cj(Q x){Q r={x.a,-x.b,-x.c,-x.d};return r;}
static uint64_t s[2];static inline uint64_t nx(){uint64_t a=s[0],b=s[1];s[0]=b;a^=a<<23;s[1]=a^b^(a>>17)^(b>>26);return s[1]+b;}
static inline double u(){return ((nx()>>11)+.5)*(1./9007199254740992.);}
int L[4],V,*up,*dn;Q*U;double be;signed char*tau;
static int idx(int*x){return x[0]+L[0]*(x[1]+L[1]*(x[2]+L[2]*x[3]));}
static void co(int k,int*x){x[0]=k%L[0];k/=L[0];x[1]=k%L[1];k/=L[1];x[2]=k%L[2];x[3]=k/L[2];}
static inline double z(int k,int m,int n){if(m>n){int t=m;m=n;n=t;}if(m==0&&n==1)return (k%L[0]==L[0]-1&&(k/L[0])%L[1]==L[1]-1)?-1:1;if(m==2)return tau[k/(L[0]*L[1])];return 1;}
int main(int ac,char**av){int N=atoi(av[1]),n=atoi(av[2]);be=atof(av[3]);double sec=atof(av[4]);s[0]=99991+atoi(av[5]);s[1]=678910111;L[0]=L[1]=N;L[2]=L[3]=n;V=N*N*n*n;int P=n*n,F=N*N;
 U=malloc(4*V*sizeof(Q));up=malloc(4*V*sizeof(int));dn=malloc(4*V*sizeof(int));tau=malloc(P);for(int q=0;q<P;q++)tau[q]=1;
 for(int k=0;k<V;k++){int x[4],y[4];co(k,x);for(int m=0;m<4;m++){for(int i=0;i<4;i++)y[i]=x[i];y[m]=(x[m]+1)%L[m];up[4*k+m]=idx(y);y[m]=(x[m]+L[m]-1)%L[m];dn[4*k+m]=idx(y);
   Q g={1,0,0,0};if(m==0&&x[0]==N-1){g.a=0;g.b=1;}if(m==1&&x[1]==N-1){g.a=0;g.c=1;}U[4*k+m]=g;}}
 clock_t t0=clock();double s1=0,s2=0,bl=0;long m0=0,sw=0;int nbl=0;double ng=0,nm=0;
 while((double)(clock()-t0)/CLOCKS_PER_SEC<sec){sw++;
  for(int pass=0;pass<3;pass++)for(int m=0;m<4;m++)for(int k=0;k<V;k++){Q a={0,0,0,0};
    for(int nu=0;nu<4;nu++)if(nu!=m){int sm=up[4*k+m],sn=up[4*k+nu],d=dn[4*k+nu],dm=up[4*d+m];double zz=z(k,m,nu);
      Q st=mul(U[4*sm+nu],cj(mul(U[4*k+nu],U[4*sn+m])));a.a+=zz*st.a;a.b+=zz*st.b;a.c+=zz*st.c;a.d+=zz*st.d;
      Q s3=mul(cj(mul(U[4*d+m],U[4*dm+nu])),U[4*d+nu]);zz=z(d,m,nu);a.a+=zz*s3.a;a.b+=zz*s3.b;a.c+=zz*s3.c;a.d+=zz*s3.d;}
    double no=sqrt(a.a*a.a+a.b*a.b+a.c*a.c+a.d*a.d);if(no<1e-12)continue;Q w={a.a/no,a.b/no,a.c/no,a.d/no};/* weight exp(beta no Re(U w)) */
    if(pass){Q x=mul(cj(w),mul(cj(U[4*k+m]),cj(w)));U[4*k+m]=x;}/* over-relaxation: U -> w^-1 U^-1 w^-1 */
    else{double al=be*no,x0;for(;;){double r1=-log(u())/al,r2=cos(2*M_PI*u());double A=r1*r2*r2-log(u())/al;double r3=u();if(r3*r3<=1-0.5*A){x0=1-A;break;}}
      double ph=2*M_PI*u(),ct=2*u()-1,st=sqrt(1-ct*ct),rr=sqrt(fabs(1-x0*x0));Q x={x0,rr*st*cos(ph),rr*st*sin(ph),rr*ct};U[4*k+m]=mul(x,cj(w));}}
  double p=1;int neg=0;for(int q=0;q<P;q++){double c=0;for(int f=0;f<F;f++){int k=q*F+f;c+=mul(mul(U[4*k+2],U[4*up[4*k+2]+3]),cj(mul(U[4*k+3],U[4*up[4*k+3]+2]))).a;}
    double th=tanh(be*c);p*=th;if(c<0)neg++;tau[q]=u()<0.5*(1+th)?1:-1;}
  if(sw>200){bl+=p;ng+=neg;nm++;if(++nbl==200){bl/=200;s1+=bl;s2+=bl*bl;m0++;bl=0;nbl=0;}}}
 double mo=s1/m0,er=sqrt((s2/m0-mo*mo)/(m0-1)),sg=-log(mo)/P;
 printf("N=%d n=%d beta=%.2f sweeps=%ld r=%.6f(%.6f) sigma_eff=%.4e(%.1e) -log sigma=%.3f(%.3f) ; density of plaquettes c_q<0: %.2e ; tanh bound %.2e\n",N,n,be,sw,mo,er,sg,er/mo/P,-log(sg),er/mo/P/sg,ng/nm/P,-log(tanh(be*F)));return 0;}
