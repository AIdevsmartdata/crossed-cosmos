/* Section 7 of the article: comparison (ii) at the first step, n = 1, m = 2. F_2(A) - F_2(0) against 16 [F_1(A/4) - F_1(0)] = 16 beta (1 - cos(A/4)).
   Box of side 2, one interior vertex, 8 rays in S^3, 24 plaquettes at the centre; flux t = A/4 per 12-plaquette. d/dt log Z by heat bath at fixed t, then Simpson.
   usage : cube2_flux beta sweeps seed.  Labels: libre = free, epingle = pinned, dJ = J_1 - J_2 */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
typedef struct{double w,x,y,z;} Q; static unsigned long long s[2];
static double U(void){unsigned long long a=s[0],b=s[1];s[0]=b;a^=a<<23;s[1]=a^b^(a>>17)^(b>>26);return ((s[1]+b)>>11)*(1.0/9007199254740992.0);}
static Q mul(Q a,Q b){Q r={a.w*b.w-a.x*b.x-a.y*b.y-a.z*b.z,a.w*b.x+a.x*b.w+a.y*b.z-a.z*b.y,a.w*b.y-a.x*b.z+a.y*b.w+a.z*b.x,a.w*b.z+a.x*b.y-a.y*b.x+a.z*b.w};return r;}
static double dot(Q a,Q b){return a.w*b.w+a.x*b.x+a.y*b.y+a.z*b.z;}
static Q heat(Q h){double g=sqrt(dot(h,h)),c;for(;;){double x=exp(-2*g);x=x+(1-x)*U();c=1+log(x)/g;if(U()<sqrt(1-c*c>0?1-c*c:0))break;}
  double ph=2*M_PI*U(),ct=2*U()-1,st=sqrt(1-ct*ct),q=sqrt(1-c*c>0?1-c*c:0);Q r={c,q*ct,q*st*cos(ph),q*st*sin(ph)};Q u={h.w/g,h.x/g,h.y/g,h.z/g};return mul(r,u);}
static Q x[4][2];
static double pente(double b,double t,long N,double*er){ /* -d/dt log Z of the interior */
  Q p={cos(t),sin(t),0,0},m={cos(t),-sin(t),0,0},dp={-sin(t),cos(t),0,0},dm={-sin(t),-cos(t),0,0}; double B[20]={0};long n=N/20;
  for(int a=0;a<4;a++)for(int e=0;e<2;e++){Q o={1,0,0,0};x[a][e]=o;}
  for(long k=-N/10;k<20*n;k++){ for(int a=0;a<4;a++)for(int e=0;e<2;e++){Q h={0,0,0,0};
      for(int c=0;c<4;c++)if(c!=a)for(int f=0;f<2;f++){Q y=x[c][f]; int sg=(e==f)?1:-1; if(a==0&&c==1)y=mul(y,sg>0?p:m); if(a==1&&c==0)y=mul(y,sg>0?m:p); h.w+=b*y.w;h.x+=b*y.x;h.y+=b*y.y;h.z+=b*y.z;} x[a][e]=heat(h);}
    if(k>=0){double d=0;for(int e=0;e<2;e++)for(int f=0;f<2;f++)d-=dot(x[0][e],mul(x[1][f],(e==f)?dp:dm)); B[k/n]+=b*d/n;}}
  double a=0,c=0;for(int i=0;i<20;i++){a+=B[i]/20;c+=B[i]*B[i]/20;}*er=sqrt((c-a*a)/19);return a;}
int main(int c,char**g){double b=atof(g[1]);long N=atol(g[2]);s[0]=atoi(g[3])*2654435761ULL+1;s[1]=88172645463325252ULL;for(int i=0;i<50;i++)U();
  int M=12;double T=1.0,h=T/M,f[13],e[13];for(int i=0;i<=M;i++){f[i]=i?pente(b,i*h,N,&e[i]):0;if(!i)e[i]=0;}
  double J0=f[1]/h; printf("beta=%.1f : ",b);
  for(int k=2;k<=M;k+=2){double I=0,E=0;for(int i=0;i<=k;i++){double w=(i==0||i==k)?1:(i%2?4:2);I+=w*f[i]*h/3;E+=w*w*e[i]*e[i]*h*h/9;} double t=k*h,A=4*t; double Fl=I+12*b*(1-cos(t)),Fe=16*b*(1-cos(t)); double g0=(4*b-J0)/16; /* J1-J2 */
    printf(" A=%.2f libre %.3f epingle %.3f g=%.3f g/(dJ A^2/2)=%.2f(%.2f);",A,Fl,Fe,Fe-Fl,(Fe-Fl)/(g0*A*A/2),sqrt(E)/(g0*A*A/2));} printf(" dJ=%.4f\n",(4*b-J0)/16);}
