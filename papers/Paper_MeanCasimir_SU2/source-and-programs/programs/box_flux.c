/* Section 7 of the article (30 December 2026). Box [0,L]^4 with all faces frozen to the uniform abelian field t (plane 01, axis X), Wilson weight.
   Prints F'(t) = E_t[D_v S], v = a_l X, a_1=(x_0-L/2)/2, a_0=-(x_1-L/2)/2, in a tree gauge. Total flux A = t L^2. Frozen faces are not included.
   b > 0 : heat bath.  b < 0 : cooling, starting from the abelian field with noise; E_min is the least classical cost found.
   usage : box_flux L b sweeps seed group(2=SU(2),1=U(1)) t1,t2,... */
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
static double vm(double k){ if(k<1e-8) return 2*M_PI*U01()-M_PI; double t=1+sqrt(1+4*k*k),r=(t-sqrt(2*t))/(2*k),q=(1+r*r)/(2*r);
  for(;;){double z=cos(M_PI*U01()),f=(1+q*z)/(q+z),c=k*(q-f),u=U01(); if(c*(2-c)-u>0||log(c/u)+1-c>=0) return (U01()<.5?-1:1)*acos(f);} }
static Q bain(double k){ double a; if(k<1e-8){ for(;;){a=2*U01()-1; double u=U01(); if(u*u<=1-a*a) break;} }
  else for(;;){ double r1=log(U01()),r2=log(U01()),c=cos(2*M_PI*U01()),l=-(r1+c*c*r2)/(2*k),u=U01(); if(u*u<=1-l){a=1-2*l;break;} }
  double z=2*U01()-1,p=2*M_PI*U01(),h=sqrt(fmax(0,1-a*a)),q=sqrt(1-z*z); Q r={a,h*q*cos(p),h*q*sin(p),h*z}; return r;}
#define D 4
int main(int c,char**v){ int R=atoi(v[1]);double b=atof(v[2]);long nb=atol(v[3]),g=atol(v[4]);int grp=atoi(v[5]); int froid=b<0;
  for(int i=0;i<4;i++){g=g*6364136223846793005ULL+1442695040888963407ULL;s[i]=g^(g>>31);} for(int i=0;i<50;i++)nx();
  int st[4],V=1;for(int m=0;m<D;m++){st[m]=V;V*=R+1;} Q*U=malloc(sizeof(Q)*V*D);int*X=malloc(sizeof(int)*V*D);int nl=0,*Ll=malloc(sizeof(int)*V*D),*Lm=malloc(sizeof(int)*V*D);char*in=malloc(V);
  for(int i=0;i<V;i++){int t=i,o=1;for(int m=0;m<D;m++){X[i*D+m]=t%(R+1);t/=R+1;if(X[i*D+m]==0||X[i*D+m]==R)o=0;}in[i]=o;}
  for(int i=0;i<V;i++)for(int m=0;m<D;m++)if(X[i*D+m]<R&&(in[i]||in[i+st[m]])){ if(m==D-1){int z=X[i*D+m]; if((z+1<=R/2&&in[i+st[m]])||(z>R/2&&in[i]))continue;} Ll[nl]=i;Lm[nl]=m;nl++;}
  double Qn=(double)R*R*(R-1)*(R-1),z0=R/2.;
#define AL(k,q) ((q)==1?.5*(X[(k)*D]-z0):(q)==0?-.5*(X[(k)*D+1]-z0):0.)
  for(char*w=strtok(v[6],",");w;w=strtok(0,",")){ double t=atof(w);
    for(int i=0;i<V;i++)for(int m=0;m<D;m++){double a=t*AL(i,m);Q e={cos(a),sin(a),0,0};U[i*D+m]=e;}
    if(froid)for(int k=0;k<nl;k++){Q e={1,.05*(U01()-.5),.05*(U01()-.5),.05*(U01()-.5)};double z=1/sqrt(1+e.x*e.x+e.y*e.y+e.z*e.z);e.a*=z;e.x*=z;e.y*=z;e.z*=z;U[Ll[k]*D+Lm[k]]=mul(U[Ll[k]*D+Lm[k]],e);}
    double bd[20]={0};long bn[20]={0};long th=nb/5;
    for(long T=0;T<nb;T++){
      for(int k=0;k<nl;k++){int i=Ll[k],m=Lm[k];Q A={0,0,0,0};int ip=i+st[m];
        for(int h=0;h<D;h++)if(h!=m){ if(X[i*D+h]<R){Q q=mul(mul(U[ip*D+h],cj(U[(i+st[h])*D+m])),cj(U[i*D+h]));A.a+=q.a;A.x+=q.x;A.y+=q.y;A.z+=q.z;}
          if(X[i*D+h]>0){int w=i-st[h];Q q=mul(mul(cj(U[(w+st[m])*D+h]),cj(U[w*D+m])),U[w*D+h]);A.a+=q.a;A.x+=q.x;A.y+=q.y;A.z+=q.z;} }
        double nA=sqrt(A.a*A.a+A.x*A.x+A.y*A.y+A.z*A.z);Q r;
        if(froid){Q e={1,0,0,0};r=e;} else if(grp==2)r=bain(b*nA);else{double t0=vm(b*nA);Q e={cos(t0),sin(t0),0,0};r=e;}
        if(nA>1e-12){Q ai={A.a/nA,-A.x/nA,-A.y/nA,-A.z/nA};
          if(froid){ /* partial over-relaxation */ Q o=U[i*D+m],y=mul(mul(ai,cj(o)),ai); double w=T<nb-60?.92:0; Q n={ai.a*(1-w)+y.a*w,ai.x*(1-w)+y.x*w,ai.y*(1-w)+y.y*w,ai.z*(1-w)+y.z*w}; r=n; }
          else r=mul(r,ai);}
        double z=1/sqrt(r.a*r.a+r.x*r.x+r.y*r.y+r.z*r.z);r.a*=z;r.x*=z;r.y*=z;r.z*=z;U[i*D+m]=r;}
      if(T<th||(froid&&T<nb-1))continue; int B=froid?0:(int)((T-th)*20/(nb-th)); double D1=0,E=0;
      for(int i=0;i<V;i++)for(int m=0;m<D;m++)if(X[i*D+m]<R)for(int h=m+1;h<D;h++)if(X[i*D+h]<R){ if(!froid&&m>1)continue; int n1=i+st[m],n2=i+st[h]; if(!(in[i]||in[n1]||in[n2]||in[n1+st[h]]))continue;
          Q Ua=U[i*D+m],Ub=U[n1*D+h],Uc=U[n2*D+m],Ud=U[i*D+h];Q T2=mul(Ua,Ub),T3=mul(T2,cj(Uc)),P=mul(T3,cj(Ud)); E+=1-P.a; if(froid)continue;
          double al[4]={AL(i,m),AL(n1,h),-AL(n2,m),-AL(i,h)};Q Ts[4]={Ua,T2,T2,T3},e={0,1,0,0};double W[3]={0,0,0};
          for(int k=0;k<4;k++)if(al[k]!=0){Q r=mul(mul(Ts[k],e),cj(Ts[k]));W[0]+=al[k]*r.x;W[1]+=al[k]*r.y;W[2]+=al[k]*r.z;}
          D1+=b*(W[0]*P.x+W[1]*P.y+W[2]*P.z);}
      bd[B]+=froid?E:D1;bn[B]++; }
    if(froid){printf("L=%d t=%.4f A=%.3f E_min=%.5f  E_abel=%.5f  rapport=%.4f  E_min/A^1.5=%.4f\n",R,t,t*R*R,bd[0],Qn*(1-cos(t)),bd[0]/(Qn*(1-cos(t))),bd[0]/pow(t*R*R,1.5));fflush(stdout);continue;}
    double m=0,m2=0;for(int B=0;B<20;B++){double x=bd[B]/bn[B];m+=x;m2+=x*x;} m/=20;m2=sqrt(fmax(0,m2/20-m*m)/19);
    printf("L=%d b=%.3f grp=%d t=%.5f A=%.3f dF/dt=%.5f (%.5f)  /(b Q sin t)=%.5f (%.5f)\n",R,b,grp,t,t*R*R,m,m2,m/(b*Qn*sin(t)),m2/(b*Qn*sin(t)));fflush(stdout); } }
