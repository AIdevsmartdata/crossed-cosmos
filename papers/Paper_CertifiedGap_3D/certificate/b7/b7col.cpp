// B7 : colonnes EXACTES de la multiplication par W_nu = prod_p w(+-U_p) en base de reseaux de spins, avec erreurs majorees.
// Pour une source |s'> : amplitudes A_nu(s) = <s| W_nu |s'> pour tous les s d'energie electrique E(s) <= Ef, nu = 0,1.
// Principe : les V portes (hexagones) sont appliquees l'une apres l'autre. Un lien est "fini" quand ses deux plaquettes sont passees ;
// un etat intermediaire dont l'energie des liens finis depasse Ef ne peut plus arriver dans l'ensemble voulu : on l'ecarte SANS erreur.
// Les autres pertes (amplitude < tau, k petit saute) sont comptees en norme L2 par porte (tableau eta).
// Une aretes touchee deux fois est finale : une etiquette > 31 ne peut alors plus conduire a une arrivee d'energie <= Ef <= 31.
// Arrondis : IEEE 754 binary64, au plus pres. Chaque terme t (produit de 6 coins et de cf_k) a une erreur relative <= 1300*2^-53 < 2^-42.6 ;
// une somme de n <= 2^12 termes ajoute n 2^-53 <= 2^-41 : on majore par r += |t| (r_x + 2^-40 |x|), puis r *= 1+2^-40.
// g++ -O3 -march=native -std=c++17 -shared -fPIC b7col.cpp -o libb7col.so
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cmath>
#include <cstring>
#include <vector>
#include <algorithm>
using namespace std;
#ifndef NW_
#define NW_ 4
#endif
static const int NW=NW_, LB=5, PW=12;   // 12 etiquettes de 5 bits par mot : NW=3 pour V<=12, NW=4 pour V<=16
struct Key{ uint64_t w[NW]; };
static inline bool lt(const Key&a,const Key&b){ for(int i=NW-1;i>=0;i--) if(a.w[i]!=b.w[i]) return a.w[i]<b.w[i]; return false; }
static inline bool eq(const Key&a,const Key&b){ for(int i=0;i<NW;i++) if(a.w[i]!=b.w[i]) return false; return true; }
static inline int get(const Key&k,int e){ return (k.w[e/PW]>>(LB*(e%PW)))&31; }
static inline void add(Key&k,int e,int v){ k.w[e/PW]|=((uint64_t)v)<<(LB*(e%PW)); }
struct Etat{ Key k; double x0,x1; float r; };          // x0 : nu=0, x1 : nu=1 ; r : rayon d'erreur commun (arrondi vers le haut)
static double fac[171]; typedef __int128 I128;
static I128 binom[60][60];
static bool tri(int x,int y,int z){ return ((x+y+z)&1)==0 && x+y>=z && y+z>=x && x+z>=y; }
// 6j exact : somme entiere (Johansson-Forssen) fois racine d'un rationnel ; erreur relative <= 24 * 2^-53
static double sixj(int j1,int j2,int j3,int j4,int j5,int j6){
  if(!tri(j1,j2,j3)||!tri(j1,j5,j6)||!tri(j4,j2,j6)||!tri(j4,j5,j3)) return 0;
  int J=(j1+j2+j3)/2, A=(j3+j4+j5)/2,B=(j2+j4+j6)/2,C=(j1+j5+j6)/2, a=(j1+j2-j3)/2,b=(j1-j2+j3)/2,c=(-j1+j2+j3)/2;
  int k0=max(max(J,A),max(B,C)), k1=min(min(A+a,B+b),C+c); I128 s=0;
  for(int k=k0;k<=k1;k++){ if(k+1>=60){ fprintf(stderr,"6j trop grand\n"); exit(9);} I128 t=binom[k+1][k-J]*binom[a][k-A]*binom[b][k-B]*binom[c][k-C]; s+=(k&1)?-t:t; }
  if(s==0) return 0;
  auto d=[](int x,int y,int z){ return fac[(x+y-z)/2]*fac[(x-y+z)/2]*fac[(-x+y+z)/2]/fac[(x+y+z)/2+1]; };
  double q=d(j1,j5,j6)*d(j4,j2,j6)*d(j4,j5,j3)/d(j1,j2,j3); return (double)s*sqrt(q); }
// bloc de coin : pattes c ; aretes a->a', b->b' ; indices a'=a-k+2i, b'=b-k+2j ; valeur (-1)^{(c+a+b'+k)/2} sqrt((a+1)(a'+1)) {c a b ; k b' a'}
static vector<double*> bloc; // index c,a,b,k : 5+5+5+5 bits
static const double* coin(int c,int a,int b,int k){ size_t id=((size_t)c<<15)|(a<<10)|(b<<5)|k; if(bloc.empty()) bloc.assign((size_t)1<<20,nullptr); double*&p=bloc[id]; if(p) return p;
  p=(double*)malloc(sizeof(double)*(k+1)*(k+1)); for(int i=0;i<=k;i++) for(int j=0;j<=k;j++){ int a1=a-k+2*i,b1=b-k+2*j; double v=0; if(a1>=0&&b1>=0&&a1<=31&&b1<=31&&tri(c,a1,b1)&&tri(a,a1,k)&&tri(b,b1,k)){ v=sqrt((a+1.0)*(a1+1.0))*sixj(c,a,b,k,b1,a1); if(((c+a+b1+k)/2)&1) v=-v; } p[i*(k+1)+j]=v; } return p; }
static int L1,L2,V,Km; static double cf[32],tk[32]; static vector<Etat> S; static vector<Etat*> bl_; static size_t nT; static const size_t TB=1<<17;   // sorties d'une porte rangees par blocs, pour limiter la memoire
static void pousse(const Etat&e){ if(nT%TB==0){ Etat*p=(Etat*)malloc(TB*sizeof(Etat)); if(!p){ fprintf(stderr,"memoire insuffisante\n"); exit(4);} bl_.push_back(p);} bl_[nT/TB][nT%TB]=e; nT++; }
static void bascule(){ vector<Etat>().swap(S); S.reserve(nT); for(size_t b=0;b<bl_.size();b++){ size_t m=min(TB,nT-b*TB); S.insert(S.end(),bl_[b],bl_[b]+m); free(bl_[b]); } bl_.clear(); nT=0; }

static int site(int i,int j){ return ((i%L1+L1)%L1)*L2+((j%L2+L2)%L2); }
struct Porte{ int ed[6],ex[6]; bool fin[6]; int cib[6]; };
static double eta2[64],etal[64]; static long nmax_; static double Ypic;
// table de hachage locale (code des 6 etiquettes internes)
struct Loc{ vector<uint32_t> code; vector<int> tab; vector<double> y0,y1,r; vector<int> n; int mask;
  Loc(){ tab.assign(1<<12,-1); mask=(1<<12)-1; }
  void vide(){ for(uint32_t c:code){ size_t h=(c*2654435761u)>>7&mask; while(tab[h]!=-1){ tab[h]=-1; h=(h+1)&mask; } } fill(tab.begin(),tab.end(),-1); code.clear(); y0.clear(); y1.clear(); r.clear(); n.clear(); }
  int trouve(uint32_t c){ size_t h=((c*2654435761u)>>7)&mask; while(tab[h]!=-1){ if(code[tab[h]]==c) return tab[h]; h=(h+1)&mask; } if(code.size()*2>tab.size()){ vector<int> t2(tab.size()*4,-1); mask=t2.size()-1; for(size_t i=0;i<code.size();i++){ size_t g=((code[i]*2654435761u)>>7)&mask; while(t2[g]!=-1) g=(g+1)&mask; t2[g]=i; } tab.swap(t2); h=((c*2654435761u)>>7)&mask; while(tab[h]!=-1) h=(h+1)&mask; }
    tab[h]=code.size(); code.push_back(c); y0.push_back(0); y1.push_back(0); r.push_back(0); n.push_back(0); return code.size()-1; } };
static Loc loc;
extern "C" {
// cfk : (k+1) u_k, k=0..K, erreur relative <= 2^-52. tkk[k] : majorant de (k+1) cfk[k] (norme de l'operateur chi_k fois cf)
int col_init(int l1,int l2,int K,const double*cfk){ L1=l1;L2=l2;V=l1*l2;Km=K; if(3*V>NW*PW||K>17) return -1; for(int k=0;k<=K;k++){ cf[k]=cfk[k]; tk[k]=(k+1)*cfk[k]*(1+1e-12); }
  fac[0]=1; for(int i=1;i<=170;i++) fac[i]=fac[i-1]*i; // 0..22 exacts ; au-dela erreur relative <= (i-22) 2^-53
  for(int i=0;i<60;i++){ binom[i][0]=1; for(int j=1;j<60;j++) binom[i][j]=j>i?0:(i?binom[i-1][j-1]+(j<=i-1?binom[i-1][j]:0):0); } return 0; }
// src : 3V etiquettes (E,N,X par site) ; ordre : ordre des portes ; torsion nu=1 : signe sur la plaquette p0
// cible : si non nul, etiquettes finales imposees (3V) : ne calcule que <cible|W|src>
// tranche : ne garde que les arrivees dont l'energie finie apres la premiere rangee de portes (L1 portes) est dans [t0,t1] (decoupage exact, pour la memoire)
static int tr0=0,tr1=1000;
void col_tranche(int a,int b){ tr0=a; tr1=b; }
long col_run(const int*src,const int*ordre,int p0,int Ef,double tau,double tauk,const int*cible){
  for(int e=0;e<3*V;e++) if(src[e]+Km>31) return -1;   // apres une seule porte une etiquette vaut au plus source+K : pas de debordement
  S.clear(); Etat e0; memset(&e0,0,sizeof e0); for(int e=0;e<3*V;e++) add(e0.k,e,src[e]); e0.x0=e0.x1=1; e0.r=0; S.push_back(e0); nmax_=1;
  vector<int> cnt(3*V,0); vector<char> fini(3*V,0);
  for(int g=0;g<V;g++){ int v=ordre[g], i=v/L2,j=v%L2, vx=site(i+1,j),vy=site(i,j+1),vxy=site(i+1,j+1); Porte P; 
    int ed[6]={3*v,3*vx+2,3*vx+1,3*vy,3*vy+2,3*v+1}, ex[6]={3*site(i+1,j-1)+1,3*vx,3*vxy+2,3*vy+1,3*site(i-1,j+1),3*v+2}; memcpy(P.ed,ed,sizeof ed); memcpy(P.ex,ex,sizeof ex);
    for(int t=0;t<6;t++){ cnt[ed[t]]++; P.fin[t]=(cnt[ed[t]]==2)&&(ed[t]%3!=2); P.cib[t]=(cible&&cnt[ed[t]]==2)?cible[ed[t]]:-1; }
    Key mask; memset(&mask,0,sizeof mask); for(int t=0;t<6;t++) add(mask,ed[t],31); 
    // tri par cle masquee
    { struct C{ Key m; bool operator()(const Etat&a,const Etat&b) const { for(int q=NW-1;q>=0;q--){ uint64_t x=a.k.w[q]&~m.w[q],y=b.k.w[q]&~m.w[q]; if(x!=y) return x<y; } return false; } }; C c; c.m=mask; sort(S.begin(),S.end(),c); }
    eta2[g]=0; etal[g]=0; double saut[32]={0}; size_t N=S.size(); // saut[k] : norme^2 de la partie de l'etat sur laquelle chi_k n'est pas applique
    for(size_t a=0;a<N;){ size_t b=a+1; auto meme=[&](size_t q){ for(int z=0;z<NW;z++) if((S[q].k.w[z]&~mask.w[z])!=(S[a].k.w[z]&~mask.w[z])) return false; return true; }; while(b<N&&meme(b)) b++;
      Key base; for(int z=0;z<NW;z++) base.w[z]=S[a].k.w[z]&~mask.w[z]; int c[6]; for(int t=0;t<6;t++) c[t]=get(base,ex[t]); int er=0; for(int s=0;s<V;s++) for(int q=0;q<2;q++) if(fini[3*s+q]) er+=get(base,3*s+q); int libre=Ef-er;
      loc.vide();
      if(libre>=0) for(size_t q=a;q<b;q++){ int al[6]; for(int t=0;t<6;t++) al[t]=get(S[q].k,ed[t]); double x0=S[q].x0,x1=S[q].x1,ax=max(fabs(x0),fabs(x1)),rho=S[q].r+ax*ldexp(1.0,-40);
        for(int k=0;k<=Km;k++){ if((ax+S[q].r)*tk[k]<tauk){ saut[k]+=(ax+S[q].r)*(ax+S[q].r); continue; }
          const double*B[6]; for(int t=0;t<6;t++) B[t]=coin(c[t],al[t],al[(t+1)%6],k); double s1=(v==p0&&(k&1))?-1:1; int n=k+1; int lo[6]; for(int t=0;t<6;t++) lo[t]=al[t]-k;
          for(int i0=0;i0<n;i0++){ int a0=lo[0]+2*i0; if(a0<0||(P.cib[0]>=0&&a0!=P.cib[0])) continue; int e0=P.fin[0]?a0:0; if(e0>libre) break;
            for(int i1=0;i1<n;i1++){ double p1=B[0][i0*n+i1]; if(p1==0||(P.cib[1]>=0&&lo[1]+2*i1!=P.cib[1])) continue; p1*=cf[k];
              for(int i2=0;i2<n;i2++){ double p2=B[1][i1*n+i2]; if(p2==0) continue; p2*=p1; int a2=lo[2]+2*i2; if(P.cib[2]>=0&&a2!=P.cib[2]) continue; int e2=e0+(P.fin[2]?a2:0); if(e2>libre) break;
                for(int i3=0;i3<n;i3++){ double p3=B[2][i2*n+i3]; if(p3==0) continue; p3*=p2; int a3=lo[3]+2*i3; if(P.cib[3]>=0&&a3!=P.cib[3]) continue; int e3=e2+(P.fin[3]?a3:0); if(e3>libre) break;
                  for(int i4=0;i4<n;i4++){ double p4=B[3][i3*n+i4]; if(p4==0||(P.cib[4]>=0&&lo[4]+2*i4!=P.cib[4])) continue; p4*=p3;
                    for(int i5=0;i5<n;i5++){ double p5=B[4][i4*n+i5]; if(p5==0) continue; double p6=B[5][i5*n+i0]; if(p6==0) continue; int a5=lo[5]+2*i5; if(P.cib[5]>=0&&a5!=P.cib[5]) continue; if(e3+(P.fin[5]?a5:0)>libre) break;
                      double t=p4*p5*p6; uint32_t code=(uint32_t)a0|(lo[1]+2*i1)<<5|a2<<10|a3<<15|(lo[4]+2*i4)<<20|a5<<25; int h=loc.trouve(code); loc.y0[h]+=t*x0; loc.y1[h]+=s1*t*x1; loc.r[h]+=fabs(t)*rho; if(++loc.n[h]>4096){ fprintf(stderr,"trop de termes\n"); exit(9);} } } } } } } } }
      for(size_t h=0;h<loc.code.size();h++){ if(g==L1-1){ int ef=er; for(int t=0;t<6;t++) if(P.fin[t]) ef+=(loc.code[h]>>(5*t))&31; if(ef<tr0||ef>tr1) continue; } double r=loc.r[h]*(1+ldexp(1.0,-40)), m=max(fabs(loc.y0[h]),fabs(loc.y1[h])); if(m+r<tau){ eta2[g]+=(m+r)*(m+r); continue; } Etat e; e.k=base; uint32_t cd=loc.code[h]; for(int t=0;t<6;t++) add(e.k,ed[t],(cd>>(5*t))&31); e.x0=loc.y0[h]; e.x1=loc.y1[h]; e.r=(float)(r*(1+1e-6)); pousse(e); }
      a=b; }
    for(int k=0;k<=Km;k++) etal[g]+=tk[k]*sqrt(saut[k])*(1+1e-9);
    for(int t=0;t<6;t++) if(cnt[ed[t]]==2) fini[ed[t]]=1; bascule(); nmax_=max(nmax_,(long)S.size()); }
  sort(S.begin(),S.end(),[](const Etat&a,const Etat&b){ return lt(a.k,b.k); }); return S.size(); }
long col_pic(){ return nmax_; }
void col_get(uint64_t*k,double*x0,double*x1,double*r,double*e2,double*el){ for(size_t i=0;i<S.size();i++){ for(int z=0;z<NW;z++) k[i*NW+z]=S[i].k.w[z]; x0[i]=S[i].x0; x1[i]=S[i].x1; r[i]=S[i].r; } for(int g=0;g<V;g++){ e2[g]=eta2[g]; el[g]=etal[g]; } }
double col_sixj(int a,int b,int c,int d,int e,int f){ return sixj(a,b,c,d,e,f); }
}
