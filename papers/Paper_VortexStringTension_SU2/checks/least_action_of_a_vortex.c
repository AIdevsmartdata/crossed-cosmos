/* Section 1, table: least action of a vortex, found numerically (not certified). Twisted SU(2) field on (N,N,n,n) with signs -1 in the plane 34.
   FIRE descent on the links W -> exp(v) W, gradient D*K (also exact if N=1).   gcc -O3 -o least_action least_action_of_a_vortex.c -lm
   Usage: ./least_action N n seed noise iterations.   Runs: 1 12, 2 10, 3 9, 4 12 with seed 1, noise 0.3, 20000 iterations;
   5 10 with 2000 iterations only (instead of 20000), to stay under ten seconds: the gradient is then larger. */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
typedef struct {double q[4];} Q;
static inline Q mul(Q a,Q b){Q r;r.q[0]=a.q[0]*b.q[0]-a.q[1]*b.q[1]-a.q[2]*b.q[2]-a.q[3]*b.q[3];
 r.q[1]=a.q[0]*b.q[1]+a.q[1]*b.q[0]+a.q[2]*b.q[3]-a.q[3]*b.q[2];r.q[2]=a.q[0]*b.q[2]-a.q[1]*b.q[3]+a.q[2]*b.q[0]+a.q[3]*b.q[1];
 r.q[3]=a.q[0]*b.q[3]+a.q[1]*b.q[2]-a.q[2]*b.q[1]+a.q[3]*b.q[0];return r;}
static inline Q inv(Q a){a.q[1]=-a.q[1];a.q[2]=-a.q[2];a.q[3]=-a.q[3];return a;}
static int L[4],V; static Q *W;
static inline int idx(const int*x){return ((x[0]*L[1]+x[1])*L[2]+x[2])*L[3]+x[3];}
/* twist: conjugation by i changes q2,q3; by j changes q1,q3 */
static inline Q tw(Q a,int c0,int c1){if(c0&1){a.q[2]=-a.q[2];a.q[3]=-a.q[3];}if(c1&1){a.q[1]=-a.q[1];a.q[3]=-a.q[3];}return a;}
static inline Q get(Q*F,const int*y,int mu){int x[4],c0=0,c1=0;for(int d=0;d<4;d++){x[d]=y[d];while(x[d]>=L[d]){x[d]-=L[d];if(d==0)c0++;if(d==1)c1++;}while(x[d]<0){x[d]+=L[d];if(d==0)c0++;if(d==1)c1++;}}
 return tw(F[4*idx(x)+mu],c0,c1);}
static inline double sg(const int*y,int m,int v){if(m+v!=5)return 1;int a=((y[2]%L[2])+L[2])%L[2],b=((y[3]%L[3])+L[3])%L[3];return (a==L[2]/2&&b==L[3]/2)?-1:1;}
static Q plaq(const int*x,int m,int v){int a[4],b[4];memcpy(a,x,16);memcpy(b,x,16);a[m]++;b[v]++;
 Q p=mul(mul(get(W,x,m),get(W,a,v)),mul(inv(get(W,b,m)),inv(get(W,x,v))));double s=sg(x,m,v);for(int k=0;k<4;k++)p.q[k]*=s;return p;}
static double grad(double*G){double S=0;int x[4];memset(G,0,sizeof(double)*12*V);
 for(x[0]=0;x[0]<L[0];x[0]++)for(x[1]=0;x[1]<L[1];x[1]++)for(x[2]=0;x[2]<L[2];x[2]++)for(x[3]=0;x[3]<L[3];x[3]++){int i=idx(x);
  for(int m=0;m<4;m++)for(int v=0;v<4;v++)if(v!=m){Q p=plaq(x,m,v);if(m<v)S+=1-p.q[0];
   int y[4];memcpy(y,x,16);y[v]--;Q r=plaq(y,m,v);Q w=get(W,y,v);Q t=mul(mul(inv(w),r),w);
   for(int k=0;k<3;k++)G[12*i+3*m+k]+=p.q[k+1]-t.q[k+1];}}
 return S;}
int main(int c,char**a){int N=atoi(a[1]),n=atoi(a[2]);srand48(atoi(a[3]));double br=atof(a[4]);int it=atoi(a[5]);
 L[0]=L[1]=N;L[2]=L[3]=n;V=N*N*n*n;W=malloc(sizeof(Q)*4*V);double*G=malloc(sizeof(double)*12*V),*U=calloc(12*V,sizeof(double));
 for(int i=0;i<4*V;i++){Q g={{1,0,0,0}};double s=1;for(int k=1;k<4;k++){g.q[k]=br*(drand48()-.5)*2;s+=g.q[k]*g.q[k];}s=1/sqrt(s);for(int k=0;k<4;k++)g.q[k]*=s;W[i]=g;}
 double dt=.08,al=.1;int np=0;double S=0,g2=0;
 for(int t=0;t<it;t++){S=grad(G);g2=0;double P=0,u2=0;for(int i=0;i<12*V;i++){g2+=G[i]*G[i];P-=G[i]*U[i];u2+=U[i]*U[i];}
  if(t%(it/4)==0)fprintf(stderr,"%d S=%.6f |g|=%.1e\n",t,S,sqrt(g2));if(g2<1e-20)break;
  if(P>0){double f=al*sqrt(u2/g2);for(int i=0;i<12*V;i++)U[i]=(1-al)*U[i]-f*G[i];if(++np>5){dt=fmin(dt*1.1,.35);al*=.99;}}else{memset(U,0,sizeof(double)*12*V);dt*=.5;al=.1;np=0;}
  for(int l=0;l<4*V;l++){double e[3],r=0;for(int k=0;k<3;k++){U[3*l+k]-=dt*G[3*l+k];e[k]=dt*U[3*l+k];r+=e[k]*e[k];}r=sqrt(r);Q g;g.q[0]=cos(r);double s=r>1e-12?sin(r)/r:1;for(int k=0;k<3;k++)g.q[k+1]=s*e[k];
   Q w=mul(g,W[l]);double z=0;for(int k=0;k<4;k++)z+=w.q[k]*w.q[k];z=1/sqrt(z);for(int k=0;k<4;k++)w.q[k]*=z;W[l]=w;}}
 printf("N=%d n=%d seed %s : S = %.6f  |gradient| = %.1e  S/pi^2 = %.5f\n",N,n,a[3],S,sqrt(g2),S/(M_PI*M_PI));return 0;}
