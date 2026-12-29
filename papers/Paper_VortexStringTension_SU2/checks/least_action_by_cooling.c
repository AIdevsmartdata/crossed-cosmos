/* Section 1, second method for the least action of a vortex (over-relaxed cooling), box (N,N,n3,n4), SU(2), Wilson; one unit of flux in the
   plane 12, one column of signs -1 in the plane 34. Illustration, not a proof. Also writes the fields read by the Python checks.
   gcc -O3 -o cooling least_action_by_cooling.c -lm ; usage: ./cooling N n3 n4 seconds seed [binary output: U, doubles, order s,mu,quaternion] */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>
typedef struct {double a,b,c,d;} Q;
static inline Q mul(Q x,Q y){Q r;r.a=x.a*y.a-x.b*y.b-x.c*y.c-x.d*y.d;r.b=x.a*y.b+x.b*y.a+x.c*y.d-x.d*y.c;
 r.c=x.a*y.c-x.b*y.d+x.c*y.a+x.d*y.b;r.d=x.a*y.d+x.b*y.c-x.c*y.b+x.d*y.a;return r;}
static inline Q cj(Q x){Q r={x.a,-x.b,-x.c,-x.d};return r;}
int L[4],V;Q*U;int*up,*dn;
static int idx(int*x){return x[0]+L[0]*(x[1]+L[1]*(x[2]+L[2]*x[3]));}
static void co(int s,int*x){x[0]=s%L[0];s/=L[0];x[1]=s%L[1];s/=L[1];x[2]=s%L[2];x[3]=s/L[2];}
static inline double zeta(int s,int m,int n){int x[4];if(m>n){int t=m;m=n;n=t;}
 if(m==0&&n==1){co(s,x);return (x[0]==L[0]-1&&x[1]==L[1]-1)?-1:1;}
 if(m==2&&n==3){co(s,x);return (x[2]==L[2]/2&&x[3]==L[3]/2)?-1:1;}return 1;}
double*Z;
static inline double z(int s,int m,int n){return Z[(s*4+m)*4+n];}
double action(double*part){double S=0;for(int i=0;i<6;i++)part[i]=0;int k;for(int s=0;s<V;s++){k=0;for(int m=0;m<4;m++)for(int n=m+1;n<4;n++,k++){
 Q p=mul(mul(U[4*s+m],U[4*up[4*s+m]+n]),cj(mul(U[4*s+n],U[4*up[4*s+n]+m])));double e=1-z(s,m,n)*p.a;S+=e;part[k]+=e;}}return S;}
int main(int ac,char**av){int N=atoi(av[1]);L[0]=L[1]=N;L[2]=atoi(av[2]);L[3]=atoi(av[3]);double sec=atof(av[4]);srand48(atoi(av[5]));
 V=N*N*L[2]*L[3];U=malloc(4*V*sizeof(Q));up=malloc(4*V*sizeof(int));dn=malloc(4*V*sizeof(int));Z=malloc(16*V*sizeof(double));
 for(int s=0;s<V;s++){int x[4],y[4];co(s,x);for(int m=0;m<4;m++){for(int i=0;i<4;i++)y[i]=x[i];y[m]=(x[m]+1)%L[m];up[4*s+m]=idx(y);y[m]=(x[m]+L[m]-1)%L[m];dn[4*s+m]=idx(y);
  for(int n=0;n<4;n++)Z[(s*4+m)*4+n]=zeta(s,m,n);}}
 /* start: W=1, that is U=Gamma on the seam, plus noise */
 for(int s=0;s<V;s++){int x[4];co(s,x);for(int m=0;m<4;m++){Q g={1,0,0,0};if(m==0&&x[0]==L[0]-1){g.a=0;g.b=1;}if(m==1&&x[1]==L[1]-1){g.a=0;g.c=1;}
   double e=0.3;Q r={1,e*(drand48()-.5),e*(drand48()-.5),e*(drand48()-.5)};double t=1/sqrt(r.a*r.a+r.b*r.b+r.c*r.c+r.d*r.d);r.a*=t;r.b*=t;r.c*=t;r.d*=t;U[4*s+m]=mul(r,g);}}
 clock_t t0=clock();double S=0,old=1e9,part[6];int it;for(it=1;it<100000000;it++){double w=1.7;
  for(int m=0;m<4;m++)for(int s=0;s<V;s++){Q a={0,0,0,0};int selfl=0;
    for(int n=0;n<4;n++)if(n!=m){int sm=up[4*s+m],sn=up[4*s+n],d=dn[4*s+n],dm=up[4*d+m];
      if(sn==s||sm==s)selfl=1;
      Q st=mul(mul(U[4*sm+n],cj(U[4*sn+m])),cj(U[4*s+n]));double zz=z(s,m,n);a.a+=zz*st.a;a.b+=zz*st.b;a.c+=zz*st.c;a.d+=zz*st.d;
      Q s2=mul(mul(cj(U[4*dm+n]),cj(U[4*d+m])),U[4*d+n]);zz=z(d,m,n);a.a+=zz*s2.a;a.b+=zz*s2.b;a.c+=zz*s2.c;a.d+=zz*s2.d;}
    double no=sqrt(a.a*a.a+a.b*a.b+a.c*a.c+a.d*a.d);if(no<1e-14)continue;Q g={a.a/no,-a.b/no,-a.c/no,-a.d/no};
    /* g = local minimiser (if the link does not enter twice); step (1-w)U + w g, normalised */
    double ww=selfl?0.35:w;Q u=U[4*s+m];Q v={(1-ww)*u.a+ww*g.a,(1-ww)*u.b+ww*g.b,(1-ww)*u.c+ww*g.c,(1-ww)*u.d+ww*g.d};
    double nn=sqrt(v.a*v.a+v.b*v.b+v.c*v.c+v.d*v.d);if(nn<1e-9)continue;v.a/=nn;v.b/=nn;v.c/=nn;v.d/=nn;U[4*s+m]=v;}
  if(it%50==0){S=action(part);double el=(double)(clock()-t0)/CLOCKS_PER_SEC;if(fabs(old-S)<1e-10||el>sec)break;old=S;}}
 S=action(part);printf("N=%d n=(%d,%d) it=%d S=%.6f  dS=%.1e  planes 12:%.3f 13:%.3f 14:%.3f 23:%.3f 24:%.3f 34:%.3f\n",N,L[2],L[3],it,S,old-S,part[0],part[1],part[2],part[3],part[4],part[5]);
 double mx=0;for(int s=0;s<V;s++)for(int m=0;m<4;m++)for(int n=m+1;n<4;n++){Q p=mul(mul(U[4*s+m],U[4*up[4*s+m]+n]),cj(mul(U[4*s+n],U[4*up[4*s+n]+m])));double e=1-z(s,m,n)*p.a;if(e>mx)mx=e;}printf("   largest plaquette 1-Re = %.4f\n",mx);
 if(ac>6){FILE*f=fopen(av[6],"wb");fwrite(U,sizeof(Q),4*V,f);fclose(f);}return 0;}
