/* Section 9 of the article (30 December 2026). Cylinder [0,R]x[0,R1]x(torus of side L) with a frozen flat lateral wall.
   K = -d^2/dTheta^2 log Z(exp(Theta X)) at 0 ; classical value b L^2/(R R1). Heat bath, tree gauge along axis 1 towards the nearer side.
   Uniform flux 1 per 01-plaquette, a_1=(x_0-R/2)/2, a_0=-(x_1-R1/2)/2, so Theta = R R1. Use sides R, R1 >= 2 only: for a side equal to 1 the
   plaquettes without interior vertex are not counted.
   usage : cylinder_mc R L b sweeps seed group(2=SU(2),1=U(1)) [R1, default R] */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
typedef struct{double a,x,y,z;}Q;
static unsigned long long s[4];
static inline unsigned long long rotl(unsigned long long x,int k){return (x<<k)|(x>>(64-k));}
static inline unsigned long long nx(){unsigned long long r=rotl(s[1]*5,7)*9,t=s[1]<<17;s[2]^=s[0];s[3]^=s[1];s[1]^=s[2];s[0]^=s[3];s[2]^=t;s[3]=rotl(s[3],45);return r;}
static inline double U01(){return ((nx()>>11)+0.5)*(1.0/9007199254740992.0);}
static inline Q mul(Q p,Q q){Q r={p.a*q.a-p.x*q.x-p.y*q.y-p.z*q.z,p.a*q.x+p.x*q.a+p.y*q.z-p.z*q.y,p.a*q.y-p.x*q.z+p.y*q.a+p.z*q.x,p.a*q.z+p.x*q.y-p.y*q.x+p.z*q.a};return r;}
static inline Q cj(Q p){Q r={p.a,-p.x,-p.y,-p.z};return r;}
static double vm(double k){ if(k<1e-8) return 2*M_PI*U01()-M_PI; double t=1+sqrt(1+4*k*k),r=(t-sqrt(2*t))/(2*k),q=(1+r*r)/(2*r);
  for(;;){double z=cos(M_PI*U01()),f=(1+q*z)/(q+z),c=k*(q-f),u=U01(); if(c*(2-c)-u>0||log(c/u)+1-c>=0) return (U01()<.5?-1:1)*acos(f);} }
static Q bain(double k){ double a; if(k<1e-8){ for(;;){a=2*U01()-1; double u=U01(); if(u*u<=1-a*a) break;} }
  else for(;;){ double r1=log(U01()),r2=log(U01()),c=cos(2*M_PI*U01()),l=-(r1+c*c*r2)/(2*k),u=U01(); if(u*u<=1-l){a=1-2*l;break;} }
  double z=2*U01()-1,p=2*M_PI*U01(),h=sqrt(fmax(0,1-a*a)),q=sqrt(1-z*z); Q r={a,h*q*cos(p),h*q*sin(p),h*z}; return r;}
static int R,R1,L,V,D[4],*up,*dn,*X;
int main(int c,char**v){ R=atoi(v[1]);L=atoi(v[2]);double b=atof(v[3]);long nb=atol(v[4]),g=atol(v[5]);int grp=atoi(v[6]); R1=c>7?atoi(v[7]):R;
  for(int i=0;i<4;i++){g=g*6364136223846793005ULL+1442695040888963407ULL;s[i]=g^(g>>31);} for(int i=0;i<50;i++)nx();
  D[0]=R+1;D[1]=R1+1;D[2]=D[3]=L;V=D[0]*D[1]*D[2]*D[3]; up=malloc(4*V*sizeof(int));dn=malloc(4*V*sizeof(int));X=malloc(4*V*sizeof(int)); char*in=malloc(V);
  int st[4]={1,D[0],D[0]*D[1],D[0]*D[1]*D[2]};
  for(int i=0;i<V;i++){int t=i;for(int m=0;m<4;m++){X[4*i+m]=t%D[m];t/=D[m];} in[i]=X[4*i]>0&&X[4*i]<R&&X[4*i+1]>0&&X[4*i+1]<R1;
    for(int m=0;m<4;m++){int x=X[4*i+m]; up[4*i+m]=m<2?(x<D[m]-1?i+st[m]:-1):i+((x+1)%L-x)*st[m]; dn[4*i+m]=m<2?(x>0?i-st[m]:-1):i+((x+L-1)%L-x)*st[m];}}
  Q*U=malloc(sizeof(Q)*4*V); for(int i=0;i<4*V;i++){Q e={1,0,0,0};U[i]=e;} int nl=0,*Ll=malloc(4*V*sizeof(int)),*Lm=malloc(4*V*sizeof(int));
  for(int i=0;i<V;i++)for(int m=0;m<4;m++){int j=up[4*i+m]; if(j<0||!(in[i]||in[j]))continue; if(m==1){int z=X[4*i+1]; if((z+1<=R1/2&&in[j])||(z>R1/2&&in[i]))continue;} Ll[nl]=i;Lm[nl]=m;nl++;}
  double QQ=(double)R*R1*L*L, conv=(double)L*L/ (double)(R*R) /QQ; /* K = F''(Theta), Theta = R R1 times the flux per plaquette */
  conv=1.0/((double)R*R1*R*R1); int nblk=20; double*bd=calloc(nblk,8),*bj=calloc(nblk,8);long*bn=calloc(nblk,sizeof(long)); double pl=0;long n=0; long th=nb/5;
  for(long t=0;t<nb;t++){
    for(int k=0;k<nl;k++){int i=Ll[k],m=Lm[k];Q A={0,0,0,0};int ip=up[4*i+m];
      for(int h=0;h<4;h++)if(h!=m){int ih=up[4*i+h]; if(ih>=0){Q q=mul(mul(U[4*ip+h],cj(U[4*ih+m])),cj(U[4*i+h]));A.a+=q.a;A.x+=q.x;A.y+=q.y;A.z+=q.z;}
        int w=dn[4*i+h]; if(w>=0){Q q=mul(mul(cj(U[4*dn[4*ip+h]+h]),cj(U[4*w+m])),U[4*w+h]);A.a+=q.a;A.x+=q.x;A.y+=q.y;A.z+=q.z;}}
      double nA=sqrt(A.a*A.a+A.x*A.x+A.y*A.y+A.z*A.z);Q r; if(grp==2)r=bain(b*nA);else{double t0=vm(b*nA);Q e={cos(t0),0,0,sin(t0)};r=e;}
      if(nA>1e-12){Q ai={A.a/nA,-A.x/nA,-A.y/nA,-A.z/nA};r=mul(r,ai);} double z=1/sqrt(r.a*r.a+r.x*r.x+r.y*r.y+r.z*r.z);r.a*=z;r.x*=z;r.y*=z;r.z*=z;U[4*i+m]=r;}
    if(t<th)continue; int B=(int)((t-th)*nblk/(nb-th)); double D2=0,D1[3]={0,0,0};
    for(int i=0;i<V;i++)for(int m=0;m<4;m++)for(int h=m+1;h<4;h++){int n1=up[4*i+m],n2=up[4*i+h]; if(n1<0||n2<0||(m>1))continue; int n3=up[4*n1+h]; if(!(in[i]||in[n1]||in[n2]||in[n3]))continue;
        Q Ua=U[4*i+m],Ub=U[4*n1+h],Uc=U[4*n2+m],Ud=U[4*i+h]; Q T2=mul(Ua,Ub),T3=mul(T2,cj(Uc)),P=mul(T3,cj(Ud)); if(m==0&&h==1)pl+=P.a;
        #define AL(k,q) ((q)==1?.5*(X[4*(k)]-R/2.):(q)==0?-.5*(X[4*(k)+1]-R1/2.):0.)
        double al[4]={AL(i,m),AL(n1,h),-AL(n2,m),-AL(i,h)}; Q Ts[4]={Ua,T2,T2,T3};
        for(int col=0;col<3;col++){ if(grp==1&&col!=2)continue; Q e={0,col==0,col==1,col==2}; double W[3]={0,0,0},C[3]={0,0,0};
          for(int k=0;k<4;k++)if(al[k]!=0){Q r=mul(mul(Ts[k],e),cj(Ts[k]));double w[3]={al[k]*r.x,al[k]*r.y,al[k]*r.z};
            C[0]+=W[1]*w[2]-W[2]*w[1];C[1]+=W[2]*w[0]-W[0]*w[2];C[2]+=W[0]*w[1]-W[1]*w[0];W[0]+=w[0];W[1]+=w[1];W[2]+=w[2];}
          D2+=b*(P.a*(W[0]*W[0]+W[1]*W[1]+W[2]*W[2])+2*(C[0]*P.x+C[1]*P.y+C[2]*P.z)); D1[col]+=b*(W[0]*P.x+W[1]*P.y+W[2]*P.z);}}
    int nc=grp==2?3:1; bd[B]+=D2/nc; for(int col=0;col<3;col++)bj[B]+=D1[col]*D1[col]/nc; bn[B]++;n++; }
  double m=0,m2=0,md=0; for(int B=0;B<nblk;B++){double x=(bd[B]-bj[B])/bn[B]*conv;m+=x;m2+=x*x;md+=bd[B]/bn[B]*conv;} m/=nblk;m2=sqrt(fmax(0,m2/nblk-m*m)/(nblk-1));
  double cl=(double)L*L/(R*R1); printf("R=%d L=%d b=%.3f grp=%d K=%.4f (%.4f) direct=%.4f K/cl=%.4f (%.4f) R1=%d plaq01=%.4f nlinks=%d\n",R,L,b,grp,m,m2,md/nblk,m/cl,m2/cl,R1,pl/(n*QQ),nl); }
