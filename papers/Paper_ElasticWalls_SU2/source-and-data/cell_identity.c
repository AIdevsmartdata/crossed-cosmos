/* Test of the exact balance for complete cells (Section 5 of the article, 30 December 2026). Lattice of dimension 4.
   Mobile links: all edges of the unit k-cell {0,1}^k. Every other link is fixedd at the background of uniform flux t in the plane 12.
   J_fixedd - E[S''] is compared with beta 2^{k-2} [ 4 d + 1 - u + 2 C2 + (8-2k) C1 ]; adding Var(S') gives J_fixedd - J.
   usage : cell_identity k beta lambda sweeps seed */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
typedef struct{double w,x,y,z;} Q;
static unsigned long long s[2];
static double U(void){unsigned long long a=s[0],b=s[1];s[0]=b;a^=a<<23;s[1]=a^b^(a>>17)^(b>>26);return ((s[1]+b)>>11)*(1.0/9007199254740992.0);}
static Q mul(Q a,Q b){Q r={a.w*b.w-a.x*b.x-a.y*b.y-a.z*b.z,a.w*b.x+a.x*b.w+a.y*b.z-a.z*b.y,a.w*b.y-a.x*b.z+a.y*b.w+a.z*b.x,a.w*b.z+a.x*b.y-a.y*b.x+a.z*b.w};return r;}
static Q inv(Q a){Q r={a.w,-a.x,-a.y,-a.z};return r;}
static Q ex(double t){Q r={cos(t),sin(t),0,0};return r;}
static int k,n; static Q Y[16][4]; /* Y[site][mu], sites as bits */
static double be,la;
static double a(int v,int m){double c1=(v&1)-0.5,c2=((v>>1)&1)-0.5; return m==0?-c2/2:(m==1?c1/2:0);}
static Q heat(Q h){ /* density exp(h.y) on S^3 */
  double g=sqrt(h.w*h.w+h.x*h.x+h.y*h.y+h.z*h.z),c; Q r;
  if(g<1e-9){c=2*U()-1;while(U()>sqrt(1-c*c))c=2*U()-1;}
  else for(;;){double d; double e=exp(-2*g);double x=e+(1-e)*U();d=1+log(x)/g;if(U()<sqrt(1-d*d>0?1-d*d:0)){c=d;break;}}
  double ph=2*M_PI*U(),ct=2*U()-1,st=sqrt(1-ct*ct),q=sqrt(1-c*c>0?1-c*c:0); r.w=c;r.x=q*ct;r.y=q*st*cos(ph);r.z=q*st*sin(ph);
  if(g<1e-9)return r; Q u={h.w/g,h.x/g,h.y/g,h.z/g}; return mul(r,u);}
static Q stap(int v,int m,int nu){ /* the other path from v to v+m through direction nu, inside the cell */
  int w=v^(1<<nu); Q up; /* v -> v^nu -> (v^nu)+m -> v+m */
  Q A=((v>>nu)&1)?inv(Y[w][nu]):Y[v][nu]; Q B=Y[w][m]; int e=w|(1<<m); int f=v|(1<<m);
  Q C=((e>>nu)&1)?inv(Y[f][nu]):Y[e][nu]; up=mul(mul(A,B),C); return up;}
static double S(double t){ double x=0; Q W[16][4];
  for(int v=0;v<n;v++)for(int m=0;m<k;m++)if(!((v>>m)&1)){ int rev=(m==0&&((v>>1)&1))||(m==1&&!(v&1)); /* edge run backwards in the cyclic orientation : B on the left, as in the text */ W[v][m]=rev?mul(ex(t*a(v,m)),Y[v][m]):mul(Y[v][m],ex(t*a(v,m))); }
  for(int v=0;v<n;v++)for(int m=0;m<k;m++)if(!((v>>m)&1)){ int ext=6-(k-1); Q y=Y[v][m];
    x-=la*y.w; if(m<2){ int sg=(m==0)?(((v>>1)&1)?1:-1):((v&1)?-1:1); /* external 12-plaquette, holonomy +-t */ x-=be*mul(y,ex(-sg*t*1.0)).w; x-=be*(ext-1)*y.w; } else x-=be*ext*y.w; }
  for(int v=0;v<n;v++)for(int m=0;m<k;m++)for(int p=m+1;p<k;p++)if(!((v>>m)&1)&&!((v>>p)&1))
    x-=be*mul(mul(W[v][m],W[v|(1<<m)][p]),inv(mul(W[v][p],W[v|(1<<p)][m]))).w;
  return x;}
int main(int c,char**g){k=atoi(g[1]);be=atof(g[2]);la=atof(g[3]);long N=atol(g[4]);s[0]=atoi(g[5])*2654435761ULL+1;s[1]=88172645463325252ULL;n=1<<k;
  for(int i=0;i<50;i++)U(); Q un={1,0,0,0};for(int v=0;v<16;v++)for(int m=0;m<4;m++)Y[v][m]=un;
  double E2=0,E1=0,E11=0,D=0,C1=0,C2=0,u=0; long M=0; double B[20]={0},Bd[20]={0};long Bn=N/20;
  for(long it=-N/10;it<N;it++){
    for(int v=0;v<n;v++)for(int m=0;m<k;m++)if(!((v>>m)&1)){ Q h={be*(6-(k-1))+la,0,0,0};
      for(int p=0;p<k;p++)if(p!=m){Q q=stap(v,m,p);h.w+=be*q.w;h.x+=be*q.x;h.y+=be*q.y;h.z+=be*q.z;} Y[v][m]=heat(h);}
    if(it<0)continue; M++;
    double H=1e-3,sp=S(H),sm=S(-H),s0=S(0),d2=(sp+sm-2*s0)/(H*H),d1=(sp-sm)/(2*H); E2+=d2;E1+=d1;E11+=d1*d1;
    double dd=0,c1=0,c2=0,uu=0;int nl=0,nf=0;
    for(int v=0;v<n;v++)for(int m=0;m<k;m++)if(!((v>>m)&1)){dd+=1-Y[v][m].w;nl++;}
    for(int v=0;v<n;v++)for(int m=0;m<k;m++)for(int p=m+1;p<k;p++)if(!((v>>m)&1)&&!((v>>p)&1)){ nf++;
      Q a1=Y[v][m],a2=Y[v|(1<<m)][p],a3=inv(Y[v|(1<<p)][m]),a4=inv(Y[v][p]); Q l=mul(mul(a1,a2),mul(a3,a4)); uu+=l.w;
      Q b=mul(a2,mul(a3,a4)); c1-=(a1.x*b.x+a1.y*b.y+a1.z*b.z)/6; Q A=mul(a1,a2),BB=mul(a3,a4); c2-=(A.x*BB.x+A.y*BB.y+A.z*BB.z)/6; }
    D+=dd/nl;C1+=c1/nf;C2+=c2/nf;u+=uu/nf; int b=it/Bn; if(b<20){B[b]+=d2;double X=pow(2,k-2)*be*(4*dd/nl+1-uu/nf+2*c2/nf+(8-2*k)*c1/nf);Bd[b]+=X;}
  }
  E2/=M;E1/=M;E11/=M;D/=M;C1/=M;C2/=M;u/=M; double nf12=pow(2,k)+pow(2,k-2),fixed=be*nf12; double rhs=be*pow(2,k-2)*(4*D+1-u+2*C2+(8-2*k)*C1);
  double m=0,v=0;for(int b=0;b<20;b++){double e=(fixed*Bn-B[b]-Bd[b])/Bn;m+=e/20;v+=e*e/20;} double err=sqrt((v-m*m)/19);
  /* rho(6b+la) */ double x=6*be+la,I1=0,I2=0;for(int i=0;i<20000;i++){double th=M_PI*(i+.5)/20000,w=sin(th)*sin(th)*exp(x*(cos(th)-1));I1+=w;I2+=w*cos(th);} double cc=1-I2/I1;
  printf("k=%d b=%.2f lam=%.1f | direct %.5f  balance %.5f  difference %.5f(%.5f) | total gain %.5f  >= bound 5.2^(k-2).b.c = %.5f | d=%.4f c=%.4f 1-u=%.4f C1=%.5f C2=%.5f\n",k,be,la,fixed-E2,rhs,m,err,fixed-E2+E11-E1*E1,5*pow(2,k-2)*be*cc,D,cc,1-u,C1,C2);}
