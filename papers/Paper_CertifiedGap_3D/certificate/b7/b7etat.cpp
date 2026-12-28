// B7 : deuxieme programme, independant de b7col : amplitudes A(s) = <s| prod_p F(U_p) |1> etat par etat, par la formule d'insertion
//   A(s) = +- prod_l sqrt(n_l+1) prod_v sqrt(x_v+1) somme_{k} prod_p F_{k_p} prod_v {nE nN x; kNW kSE kNE}{nW nS x; kSE kNW kSW}
// (le signe ne depend que de s). Etats du secteur neutre enumeres jusqu'a E <= Emax, un representant par orbite (translations et rotation de 180 degres).
// Espace d'essai : Y0 = prod f(U_p), Y1 = somme_p chi_1(p) Y0, Y2 = somme_p chi_2(p) Y0. Sortie : H_ij = somme D A_i A_j par niveau d'energie, nu = 0, 1.
// g++ -O3 -march=native -std=c++17 -shared -fPIC b7etat.cpp -o libb7etat.so
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cmath>
#include <cstring>
#include <vector>
#include <unordered_map>
#include <algorithm>
using namespace std;
typedef __int128 I128; static I128 binom[70][70]; static double fac[171];
static bool tri(int x,int y,int z){ return ((x+y+z)&1)==0 && x+y>=z && y+z>=x && x+z>=y; }
static double sixj(int j1,int j2,int j3,int j4,int j5,int j6){
  if(!tri(j1,j2,j3)||!tri(j1,j5,j6)||!tri(j4,j2,j6)||!tri(j4,j5,j3)) return 0;
  int J=(j1+j2+j3)/2, A=(j3+j4+j5)/2,B=(j2+j4+j6)/2,C=(j1+j5+j6)/2, a=(j1+j2-j3)/2,b=(j1-j2+j3)/2,c=(-j1+j2+j3)/2; int k0=max(max(J,A),max(B,C)), k1=min(min(A+a,B+b),C+c); I128 s=0;
  for(int k=k0;k<=k1;k++){ if(k+1>=70) exit(9); I128 t=binom[k+1][k-J]*binom[a][k-A]*binom[b][k-B]*binom[c][k-C]; s+=(k&1)?-t:t; } if(s==0) return 0;
  auto d=[](int x,int y,int z){ return fac[(x+y-z)/2]*fac[(x-y+z)/2]*fac[(-x+y+z)/2]/fac[(x+y+z)/2+1]; }; double q=d(j1,j5,j6)*d(j4,j2,j6)*d(j4,j5,j3)/d(j1,j2,j3); return (double)s*sqrt(q); }
static int L1,L2,V,K,K1; static double F[32],R1[32],R2[32],u[40]; static unordered_map<uint32_t,vector<double>> tabl;   // (a,b,x) -> {a b x; p q r} sur p,q,r
static const double* tab(int a,int b,int x){ uint32_t c=a|b<<8|x<<16; auto it=tabl.find(c); if(it!=tabl.end()) return it->second.data(); auto&v=tabl[c]; v.assign((size_t)K1*K1*K1,0); for(int p=0;p<K1;p++) for(int q=0;q<K1;q++) for(int r=0;r<K1;r++) v[(p*K1+q)*K1+r]=sixj(a,b,x,p,q,r); return v.data(); }
static int st(int i,int j){ return ((i%L1+L1)%L1)*L2+((j%L2+L2)%L2); }
// etat courant
static int nE[32],nN[32],nX[32]; static const double *TA[32],*TB[32]; static int k_[32]; static double res[6],ab[3]; static long noeuds;
struct Pas{ int p; vector<pair<int,int>> li; vector<int> vt; };   // liens (type*64+site) vers des voisins deja poses ; sommets completes
static vector<Pas> pas; static vector<int> NW_,SE_,SW_;
static void prepare(){ NW_.resize(V); SE_.resize(V); SW_.resize(V); for(int i=0;i<L1;i++) for(int j=0;j<L2;j++){ int v=st(i,j); NW_[v]=st(i-1,j); SE_[v]=st(i,j-1); SW_[v]=st(i-1,j-1); }
  pas.clear(); vector<int> rang(V); int r=0; vector<int> ordre; for(int j=0;j<L2;j++) for(int i=0;i<L1;i++){ ordre.push_back(st(i,j)); rang[st(i,j)]=r++; }
  for(int q=0;q<V;q++){ Pas P; P.p=ordre[q]; for(int v=0;v<V;v++){ // lien N(v) separe NW(v) et v ; lien E(v) separe SE(v) et v
      if(max(rang[v],rang[NW_[v]])==q) P.li.push_back({0*64+v,v==P.p?NW_[v]:v}); if(max(rang[v],rang[SE_[v]])==q) P.li.push_back({1*64+v,v==P.p?SE_[v]:v});
      if(max(max(rang[v],rang[NW_[v]]),max(rang[SE_[v]],rang[SW_[v]]))==q) P.vt.push_back(v); } pas.push_back(P); } }
static void rec(int q,double w,double s1,double s2){ if(q==V){ int par=k_[0]&1; double a=fabs(w); res[par]+=w; res[2+par]+=w*s1; res[4+par]+=w*s2; ab[0]+=a; ab[1]+=a*fabs(s1); ab[2]+=a*fabs(s2); noeuds++; return; }
  const Pas&P=pas[q]; int lo=0,hi=K,st_=1; for(auto&l:P.li){ int v=l.first&63,n=(l.first>>6)?nE[v]:nN[v]; if(l.second==P.p) continue; int k=k_[l.second]; int a=abs(k-n),b=k+n; if(st_==1){ st_=2; lo=a; hi=min(hi,b); } else { if((a^lo)&1) return; lo=max(lo,a); hi=min(hi,b); } }
  for(int k=lo;k<=hi;k+=st_){ k_[P.p]=k; double x=w*F[k]; for(int v:P.vt){ int a=k_[NW_[v]],b=k_[SE_[v]],c=k_[v],d=k_[SW_[v]]; x*=TA[v][(a*K1+b)*K1+c]; if(x==0) break; x*=TB[v][(b*K1+a)*K1+d]; if(x==0) break; } if(x==0) continue; rec(q+1,x,s1+R1[k],s2+R2[k]); } }
static double ampl(double*A,double*S){ double c=1; for(int v=0;v<V;v++){ c*=(nE[v]+1.0)*(nN[v]+1.0)*(nX[v]+1.0); TA[v]=tab(nE[v],nN[v],nX[v]); TB[v]=tab(nE[NW_[v]],nN[SE_[v]],nX[v]); } c=sqrt(c); memset(res,0,sizeof res); memset(ab,0,sizeof ab); rec(0,1.,0.,0.); for(int j=0;j<3;j++){ A[2*j]=c*(res[2*j]+res[2*j+1]); A[2*j+1]=c*(res[2*j]-res[2*j+1]); S[j]=c*ab[j]; } return c; }
static vector<vector<int>> perm; // action sur les 3V etiquettes
static double Hh[2][3][3][64],Er[2][64],Nb[64]; static double CK; static long norb,ntot;
static int lab[96];
static void traite(){ // etat courant dans nE,nN,nX : representant canonique ?
  for(int v=0;v<V;v++){ lab[3*v]=nE[v]; lab[3*v+1]=nN[v]; lab[3*v+2]=nX[v]; } int stab=0; for(auto&p:perm){ int c=0; for(int e=0;e<3*V;e++){ int d=lab[p[e]]-lab[e]; if(d){ c=d; break; } } if(c<0) return; if(c==0) stab++; }
  double orb=(double)perm.size()/stab; int E=0; double D=1,fl=1; for(int v=0;v<V;v++){ E+=nE[v]+nN[v]; D*=u[nE[v]]*u[nN[v]]; fl*=(nE[v]+1.0)*(nN[v]+1.0); } double A[6],S[3]; ampl(A,S); norb++; ntot+=(long)orb; Nb[E]+=orb;
  for(int nu=0;nu<2;nu++){ for(int a=0;a<3;a++) for(int b=0;b<3;b++) Hh[nu][a][b][E]+=orb*D*A[2*a+nu]*A[2*b+nu]; } for(int j=0;j<3;j++){ double e=S[j]*ldexp(1.0,-38)+sqrt(fl)*CK; Er[0][E]+=orb*D*e*e; } }
static int Emax; static int EminF;
static vector<vector<int>> fin; static int ndl[64];
static void ferme(){ int p=0; for(int j=0;j<L2;j++) p+=nE[st(0,j)]; if(p&1) return; p=0; for(int i=0;i<L1;i++) p+=nN[st(i,0)]; if(p&1) return; int lo[32],hi[32]; for(int v=0;v<V;v++){ int a=nE[v],b=nN[v],c=nE[NW_[v]],d=nN[SE_[v]]; lo[v]=max(abs(a-b),abs(c-d)); hi[v]=min(a+b,c+d); if(lo[v]>hi[v]) return; nX[v]=lo[v]; }
  for(;;){ traite(); int v=0; while(v<V){ nX[v]+=2; if(nX[v]<=hi[v]) break; nX[v]=lo[v]; v++; } if(v==V) break; } }
static void liens(int l,int e){ if(l==2*V){ if(e>=EminF) ferme(); return; } int v=l/2; int&n=(l&1)?nN[v]:nE[v]; for(int x=0;e+x<=Emax;x++){ n=x; bool ok=true; for(int w:fin[l]){ int a=nE[w],b=nN[w],c=nE[NW_[w]],d=nN[SE_[w]],s=a+b+c+d,m=max(max(a,b),max(c,d)); if((s&1)||2*m>s){ ok=false; break; } } if(ok) liens(l+1,e+x); } n=0; }
extern "C" {
int et_init(int l1,int l2,int K_,const double*f,const double*r1,const double*r2,const double*uu,double ck){ L1=l1;L2=l2;V=l1*l2;K=K_;K1=K+1; if(V>18||K>24) return -1; for(int k=0;k<=K;k++){ F[k]=f[k]; R1[k]=r1[k]; R2[k]=r2[k]; } for(int k=0;k<40;k++) u[k]=uu[k]; CK=ck; tabl.clear(); fac[0]=1; for(int i=1;i<=170;i++) fac[i]=fac[i-1]*i;
  for(int i=0;i<70;i++){ binom[i][0]=1; for(int j=1;j<70;j++) binom[i][j]=j>i?0:(i?binom[i-1][j-1]+(j<=i-1?binom[i-1][j]:0):0); } prepare();
  perm.clear(); for(int r=0;r<2;r++) for(int a=0;a<L1;a++) for(int b=0;b<L2;b++){ vector<int> p(3*V); for(int i=0;i<L1;i++) for(int j=0;j<L2;j++){ int v=st(i,j); if(!r){ int w=st(i+a,j+b); for(int c=0;c<3;c++) p[3*v+c]=3*w+c; } else { p[3*v]=3*st(a-i-1,b-j); p[3*v+1]=3*st(a-i,b-j-1)+1; p[3*v+2]=3*st(a-i,b-j)+2; } } perm.push_back(p); }
  fin.assign(2*V,{}); for(int w=0;w<V;w++){ int m=max(max(2*w,2*w+1),max(2*NW_[w],2*SE_[w]+1)); fin[m].push_back(w); } return 0; }
void et_un(const int*l,double*A,double*S){ for(int v=0;v<V;v++){ nE[v]=l[3*v]; nN[v]=l[3*v+1]; nX[v]=l[3*v+2]; } ampl(A,S); }
// somme sur les orbites d'energie Emin <= E <= Emax ; H[nu][a][b][E], erreur quadratique par niveau, nombres
long et_somme(int Emin,int Em,double*H,double*er,double*nb){ Emax=Em; EminF=Emin; memset(Hh,0,sizeof Hh); memset(Er,0,sizeof Er); memset(Nb,0,sizeof Nb); norb=ntot=0; noeuds=0; memset(nE,0,sizeof nE); memset(nN,0,sizeof nN); liens(0,0); memcpy(H,Hh,sizeof Hh); memcpy(er,Er[0],sizeof Er[0]); memcpy(nb,Nb,sizeof Nb); return norb; }
long et_noeuds(){ return noeuds; }
}
