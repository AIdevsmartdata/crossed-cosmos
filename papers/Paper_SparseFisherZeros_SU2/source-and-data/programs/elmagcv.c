/* Variante de su2_4d.c : separe les plaquettes temporelles (axe 0) et spatiales, pour G' = G'_elec + G'_mag. SU(2) Wilson, dimension 4, boite periodique quelconque. Bain de chaleur (Kennedy-Pendleton ou Creutz) + surrelaxation.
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
/* Six sommes par configuration. Pour un lien l : w = (1/2)Tr(U_l K_l), k = |K_l|. Deux temoins de moyenne EXACTEMENT nulle dans toute boite :
   c = -3w + b(k^2 - w^2)  (integration par parties sur S^3)   et   e = w - k I_2(bk)/I_1(bk)  (moyenne conditionnelle). */
static double rapI(double z){ /* I_2(z)/I_1(z), fraction continue */ double f=0;int n0=(int)(20+1.2*z);for(int n=n0;n>=2;n--)f=1/(2.0*n/z+f);return f;}
#define NT 262144
static double TB[NT+2],PAS; static void table(double be){PAS=6.0000001/NT;for(int i=1;i<NT+2;i++)TB[i]=rapI(be*i*PAS);TB[0]=0;} /* interpolation lineaire en k, erreur < 1e-9 */
static inline double rapT(double k){double t=k/PAS;int i=(int)t;return TB[i]+(t-i)*(TB[i+1]-TB[i]);}
static double M6[6];
static void mesure(double be){double wt=0,ws=0,ct=0,cs=0,et=0,es=0;for(int x=0;x<V;x++)for(int m=0;m<4;m++){Q S=staple(x,m),q=LK(x,m);double k2=S.a*S.a+S.b*S.b+S.c*S.c+S.d*S.d,w=q.a*S.a-q.b*S.b-q.c*S.c-q.d*S.d,k=sqrt(k2),c=-3*w+be*(k2-w*w),e=w-k*rapT(k);
 if(m==0){wt+=w;ct+=c;et+=e;}else{ws+=w;cs+=c;es+=e;}} M6[0]=wt/2;M6[1]=(ws-wt)/4;M6[2]=ct;M6[3]=cs;M6[4]=et;M6[5]=es;}
int main(int c,char**v){for(int i=0;i<4;i++)L[i]=atoi(v[1+i]);double be=atof(v[5]),T=atof(v[6]);uint64_t g=strtoull(v[7],0,10);for(int i=0;i<4;i++){g+=0x9e3779b97f4a7c15ULL;uint64_t z=g;z=(z^(z>>30))*0xbf58476d1ce4e5b9ULL;z=(z^(z>>27))*0x94d049bb133111ebULL;s[i]=z^(z>>31);}
 V=L[0]*L[1]*L[2]*L[3];up=malloc(16*V);dn=malloc(16*V);u=malloc(4*V*sizeof(Q));int X[4];for(int x=0;x<V;x++){int t=x;for(int i=0;i<4;i++){X[i]=t%L[i];t/=L[i];}int st=1;for(int i=0;i<4;i++){up[4*x+i]=x+((X[i]+1)%L[i]-X[i])*st;dn[4*x+i]=x+((X[i]+L[i]-1)%L[i]-X[i])*st;st*=L[i];}}
 table(be); for(int i=0;i<4*V;i++){Q o={1,0,0,0};u[i]=o;} time_t t0=time(0);int NB=64;long nb=0,n=0;double (*bl)[6]=calloc(2000000,sizeof *bl),a6[6]={0};int CH=c>8?atoi(v[8]):2000;
 for(long k=0;k<CH;k++){for(int x=0;x<V;x++)for(int m=0;m<4;m++)bain(x,m,be);for(int x=0;x<V;x++)for(int m=0;m<4;m++)relax(x,m);}
 while(nb<2000000){for(int x=0;x<V;x++)for(int m=0;m<4;m++)bain(x,m,be);for(int x=0;x<V;x++)for(int m=0;m<4;m++)relax(x,m);mesure(be);for(int i=0;i<6;i++)a6[i]+=M6[i];n++;
  if(n%NB==0){for(int i=0;i<6;i++){bl[nb][i]=a6[i]/NB;a6[i]=0;}nb++;if(nb%8==0&&difftime(time(0),t0)>=T)break;}}
 double mo[6]={0},cv[6][6]={{0}};for(long q=0;q<nb;q++)for(int i=0;i<6;i++)mo[i]+=bl[q][i]/nb;for(long q=0;q<nb;q++)for(int i=0;i<6;i++)for(int j=0;j<6;j++)cv[i][j]+=(bl[q][i]-mo[i])*(bl[q][j]-mo[j])/(nb-1.0);
 printf("%d %d %d %d %.4f %ld",L[0],L[1],L[2],L[3],be,nb);for(int i=0;i<6;i++)printf(" %.8g",mo[i]);for(int i=0;i<6;i++)for(int j=i;j<6;j++)printf(" %.8g",cv[i][j]);printf("\n");return 0;}
