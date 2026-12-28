// C3, section 3 x 4. Adaptation de b7etat.cpp (Claude, B7).
// g++ -O3 -march=native -std=c++17 -ffp-contract=off profils.cpp -o profils
// ./profils 20 7 < essais.tsv > carres.tsv
// On énumère les spins des faces une seule fois pour toutes les colonnes F.
// F est polynomial par définition de l'essai, aucune coupure de la somme des faces.
#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <ctime>
#include <limits>
#include <unordered_map>
#include <vector>
using namespace std;
static_assert(numeric_limits<double>::is_iec559 && numeric_limits<double>::digits==53);
#ifdef __FAST_MATH__
#error Pas de fast-math
#endif
constexpr int V=12, L=3, M=4, kmax=8;
int Emax,K,Q,J;
static uint64_t binom[40][40];
static double fac[40];

bool tri(int x,int y,int z){return ((x+y+z)&1)==0 && x+y>=z && y+z>=x && x+z>=y;}
double sixj(int x,int y,int z,int p,int q,int r){
    if(!tri(x,y,z)||!tri(x,q,r)||!tri(p,y,r)||!tri(p,q,z))return 0.;
    int j=(x+y+z)/2,a=j-z,b=j-y,c=j-x;
    int A=(z+p+q)/2,B=(y+p+r)/2,C=(x+q+r)/2;
    int lo=max({j,A,B,C}),hi=min({A+a,B+b,C+c});
    assert(hi<=32 && j<=24);
    __int128 s=0;
    for(int i=lo;i<=hi;i++){
        __int128 t=(__int128)binom[i+1][i-j]*binom[a][i-A]*binom[b][i-B]*binom[c][i-C];
        s+=i%2?-t:t;
    }
    if(!s)return 0.;
    auto d=[](int x,int y,int z){
        int j=(x+y+z)/2;
        return fac[j-z]*fac[j-y]*fac[j-x]/fac[j+1];
    };
    double v=double(s)*sqrt(d(x,q,r)*d(p,y,r)*d(p,q,z)/d(x,y,z));
    assert(fabs(v)>=1e-11 && fabs(v)<2.);
    return v;
}

int east[V],north[V],diag[V],k[V],nw[V],se[V],sw[V];
int pos(int i,int j){return ((i+L)%L)*M+(j+M)%M;}
unordered_map<int,vector<double>> tables;
const double* table(int a,int b,int x){
    auto [it,create]=tables.try_emplace((a*32+b)*32+x);
    auto& t=it->second;
    if(create){
        t.reserve(Q*Q*Q);
        for(int p=0;p<=K;p++)for(int q=0;q<=K;q++)for(int r=0;r<=K;r++)
            t.push_back(sixj(a,b,x,p,q,r));
    }
    return t.data();
}
const double *left6[V],*right6[V];
struct Stage{int p; vector<pair<int,int*>> edges; vector<int> vertices;};
Stage stage[V];
vector<array<int,3*V>> perm;
vector<int> done[2*V];
void setup(){
    fac[0]=1.;
    for(int i=0;i<40;i++){
        if(i)fac[i]=fac[i-1]*i;
        binom[i][0]=binom[i][i]=1;
        for(int j=1;j<i;j++)binom[i][j]=binom[i-1][j-1]+binom[i-1][j];
    }
    int rank[V];
    for(int i=0;i<L;i++)for(int j=0;j<M;j++){
        int v=pos(i,j);
        nw[v]=pos(i-1,j); se[v]=pos(i,j-1); sw[v]=pos(i-1,j-1);
        rank[v]=i+L*j;
        stage[rank[v]].p=v;
        done[max({2*v+1,2*nw[v],2*se[v]+1})].push_back(v);
    }
    for(int v=0;v<V;v++){
        auto add=[&](int w,int* n){
            bool later=rank[v]>rank[w];
            stage[later?rank[v]:rank[w]].edges.push_back({later?w:v,n});
        };
        add(nw[v],north+v); add(se[v],east+v);
        stage[max({rank[v],rank[nw[v]],rank[se[v]],rank[sw[v]]})].vertices.push_back(v);
    }
    for(int r=0;r<2;r++)for(int a=0;a<L;a++)for(int b=0;b<M;b++){
        array<int,3*V> P;
        for(int i=0;i<L;i++)for(int j=0;j<M;j++){
            int v=pos(i,j);
            if(!r)for(int c=0;c<3;c++)P[3*v+c]=3*pos(a+i,b+j)+c;
            else{
                P[3*v]=3*pos(a-i-1,b-j);
                P[3*v+1]=3*pos(a-i,b-j-1)+1;
                P[3*v+2]=3*pos(a-i,b-j)+2;
            }
        }
        perm.push_back(P);
    }
}

// Un profil retient les multiplicités des spins 1,...,K des douze faces.
struct Profile{
    vector<double> value;
    double plus[2]={},minus[2]={}; // parties positive et négative, selon k_0 mod 2
    int hits=0;
};
vector<vector<double>> trials;
unordered_map<uint32_t,Profile> profiles;
vector<Profile*> active;
uint64_t nodes=0,orbits=0,states=0,nprofiles=0;
int maxhits=0;
void collect(uint32_t key,double x){
    auto [it,created]=profiles.try_emplace(key);
    auto& f=it->second;
    if(created){
        f.value.assign(J,1.);
        int count=V;
        for(int l=1;l<=K;l++){
            int nl=key&15; key>>=4;
            count-=nl;
            for(int i=0;i<nl;i++)
                for(int j=0;j<J;j++)f.value[j]*=trials[l][j];
        }
        assert(count>=0);
        for(int i=0;i<count;i++)for(int j=0;j<J;j++)f.value[j]*=trials[0][j];
    }
    if(!f.hits)active.push_back(&f);
    f.hits++;
    if(x>0)f.plus[k[0]&1]+=x;
    else f.minus[k[0]&1]-=x;
    nodes++;
}
void faces(int i,double weight,uint32_t key){
    if(i==V){collect(key,weight);return;}
    const Stage& s=stage[i];
    int lo=0,hi=K,step=1;
    for(auto [w,e]:s.edges){
        int a=abs(k[w]-*e);
        if(step==2 && (a-lo)%2!=0)return;
        step=2;
        lo=max(lo,a); hi=min(hi,k[w]+*e);
    }
    for(int n=lo;n<=hi;n+=step){
        k[s.p]=n;
        double x=weight;
        for(int v:s.vertices){
            int a=k[nw[v]],b=k[se[v]];
            x*=left6[v][(a*Q+b)*Q+k[v]];
            if(!x)break;
            x*=right6[v][(b*Q+a)*Q+k[sw[v]]];
            if(!x)break;
        }
        if(x)faces(i+1,x,key+(n?(uint32_t(1)<<(4*(n-1))):0));
    }
}

using Counts=array<int,2*kmax+1>;
struct CountsHash{
    size_t operator()(const Counts& p)const{
        size_t h=0; for(int a:p)h=h*29+a; return h;
    }
};
unordered_map<Counts,vector<double>,CountsHash> groups;
vector<double> v0,v1,ab;
void state(){
    int lab[3*V];
    for(int v=0;v<V;v++){
        lab[3*v]=east[v];lab[3*v+1]=north[v];lab[3*v+2]=diag[v];
    }
    int stab=0;
    for(const auto& p:perm){
        int d=0;
        for(int e=0;e<3*V;e++)if((d=lab[p[e]]-lab[e]))break;
        if(d<0)return;
        stab+=(d==0);
    }
    assert(stab && 24%stab==0);
    int orb=24/stab;
    states+=orb;orbits++;
    double factor=orb;
    Counts mult{};
    for(int v=0;v<V;v++){
        factor*=(east[v]+1)*(north[v]+1)*(diag[v]+1);
        mult[east[v]]++; mult[north[v]]++;
        left6[v]=table(east[v],north[v],diag[v]);
        right6[v]=table(east[nw[v]],north[se[v]],diag[v]);
    }
    faces(0,1.,0);
    nprofiles+=active.size();
    assert(active.size()<200000);
    v0.assign(J,0.);v1.assign(J,0.);ab.assign(J,0.);
    for(Profile* f:active){
        maxhits=max(maxhits,f->hits);
        assert(f->hits<(1<<20));
        double x=f->plus[0]-f->minus[0],y=f->plus[1]-f->minus[1];
        double a=x+y,b=x-y,c=f->plus[0]+f->minus[0]+f->plus[1]+f->minus[1];
        const double* z=f->value.data();
        for(int j=0;j<J;j++){
            v0[j]+=a*z[j];v1[j]+=b*z[j];ab[j]+=c*z[j];
        }
        f->plus[0]=f->plus[1]=f->minus[0]=f->minus[1]=0.;f->hits=0;
    }
    active.clear();
    auto& h=groups[mult]; if(h.empty())h.assign(2*J,0.);
    for(int j=0;j<J;j++){
        double err=1e-8*ab[j]+1e-200;
        double p=max(0.,fabs(v0[j])-err),q=max(0.,fabs(v1[j])-err);
        h[j]+=factor*p*p;
        h[J+j]+=factor*q*q;
    }
}
void close_state(){
    int even=0;for(int j=0;j<M;j++)even+=east[pos(0,j)];
    if(even&1)return;
    even=0;for(int i=0;i<L;i++)even+=north[pos(i,0)];
    if(even&1)return;
    int lo[V],hi[V];
    for(int v=0;v<V;v++){
        int a=east[v],b=north[v],c=east[nw[v]],d=north[se[v]];
        lo[v]=max(abs(a-b),abs(c-d));hi[v]=min({a+b,c+d,2*K});
        if(lo[v]>hi[v])return;
        diag[v]=lo[v];
    }
    for(;;){
        state();
        int v=0;
        while(v<V){
            diag[v]+=2;
            if(diag[v]<=hi[v])break;
            diag[v]=lo[v];v++;
        }
        if(v==V)return;
    }
}
void links(int i,int energy){
    if(i==2*V){close_state();return;}
    int& current=(i&1)?north[i/2]:east[i/2];
    for(int x=0;x<=min(2*K,Emax-energy);x++){
        current=x;bool ok=true;
        for(int v:done[i]){
            int a=east[v],b=north[v],c=east[nw[v]],d=north[se[v]],sum=a+b+c+d;
            if((sum&1)||2*max({a,b,c,d})>sum){ok=false;break;}
        }
        if(ok)links(i+1,energy+x);
    }
}

int main(int argc,char** argv){
    assert(argc==3);
    Emax=atoi(argv[1]);K=atoi(argv[2]);Q=K+1;
    assert(0<=Emax && Emax<=26 && 1<=K && K<=kmax);
    setup();
    assert(scanf("%d",&J)==1 && J>0 && J<10000);
    trials.assign(Q,vector<double>(J));
    for(int j=0;j<J;j++)for(int n=0;n<Q;n++){
        double v;
        assert(scanf("%lf",&v)==1 && v>=0. && v<=16.);
        trials[n][j]=v;
    }
    links(0,0);
    assert(orbits<(1ULL<<26));
    printf("%d %d %d %zu\n",Emax,K,J,groups.size());
    for(const auto& [counts,h]:groups){
        for(int n=0;n<=2*K;n++)printf("%d ",counts[n]);
        // Réserve de 2e-8 contre l'accumulation sur les orbites et la conversion décimale.
        for(double x:h){
            assert(x>=0.&&isfinite(x));
            printf("%.17g ",x>1e-250?x*(1.-2e-8):0.);
        }
        printf("\n");
    }
    fprintf(stderr,"E<=%d K=%d trials=%d states=%llu orbits=%llu nodes=%llu allprofiles=%llu maxhits=%d grids=%zu rows=%zu time=%.2fs\n",
            Emax,K,J,(unsigned long long)states,(unsigned long long)orbits,(unsigned long long)nodes,(unsigned long long)nprofiles,maxhits,profiles.size(),groups.size(),double(clock())/CLOCKS_PER_SEC);
}
