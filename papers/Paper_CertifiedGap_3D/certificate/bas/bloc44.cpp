// C4 par insertion sur une face puis modes de Fourier des translations.
// g++ -O3 -march=native -std=c++17 -ffp-contract=off bloc44.cpp -o bloc44
// ./bloc44 14 6 < essais44.txt > carres44.txt
// L'insertion T est définie par les coefficients T_k F_k, sans queue.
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
constexpr int V=16, L=4, M=4, kmax=8;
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
    assert(fabs(v)>=1e-8 && fabs(v)<2.);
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

vector<vector<double>> trials,insertions;
vector<double> amplitudes,ab;
uint64_t nodes=0,orbits=0,states=0;
int hits,maxhits=0;
void collect(double x){
    ++hits; ++nodes;
    const int parity=k[0]&1;
    for(int j=0;j<J;j++){
        double y=x;
        for(int p=0;p<V;p++)y*=trials[k[p]][j];
        ab[j]+=fabs(y);
        for(int nu=0;nu<2;nu++){
            double f=(parity && nu)?-y:y;
            double* a=&amplitudes[(nu*J+j)*(V+1)];
            a[0]+=f;
            for(int p=0;p<V;p++)a[p+1]+=f*insertions[k[p]][j];
        }
    }
}
void faces(int i,double weight){
    if(i==V){collect(weight);return;}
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
        if(x)faces(i+1,x);
    }
}

using Counts=array<int,2*kmax+1>;
struct CountsHash{
    size_t operator()(const Counts& p)const{
        size_t h=0; for(int a:p)h=h*29+a; return h;
    }
};
unordered_map<Counts,vector<double>,CountsHash> groups;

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
    assert(stab && 32%stab==0);
    int orb=32/stab;
    states+=orb;orbits++;
    double factor=orb;
    Counts mult{};
    for(int v=0;v<V;v++){
        factor*=(east[v]+1)*(north[v]+1)*(diag[v]+1);
        mult[east[v]]++; mult[north[v]]++;
        left6[v]=table(east[v],north[v],diag[v]);
        right6[v]=table(east[nw[v]],north[se[v]],diag[v]);
    }
    hits=0;
    amplitudes.assign(2*J*(V+1),0.);
    ab.assign(J,0.);
    faces(0,1.);
    maxhits=max(hits,maxhits);
    assert(hits<(1<<22));
    auto& h=groups[mult]; if(h.empty())h.assign(2*J*21,0.);
    for(int t=0;t<2*J;t++){
        const double* z=&amplitudes[t*(V+1)];
        double e=1e-8*ab[t%J]+1e-190;
        double p=max(0.,fabs(z[0])-e);
        h[t*21]+=factor*p*p;
        // Champ 16 = borne haute du produit. 17:18 = insertion uniforme.
        // 19:20 = somme des deux. Les bornes servent à la polarisation.
        double q=fabs(z[0])+e;
        h[t*21+16]+=factor*q*q;
        double y=0.;
        for(int p=0;p<V;p++)y+=z[1+p]*.25;
        for(int r=0;r<2;r++){
            double v=fabs(y+(r?z[0]:0.)), er=double(256+r)*e;
            double lo=max(0.,v-er), hi=v+er;
            h[t*21+17+2*r]+=factor*lo*lo;
            h[t*21+18+2*r]+=factor*hi*hi;
        }
        for(int m=1;m<V;m++){
            double r[4]={};
            for(int j=0;j<V;j++){
                int phase=((j/4)*(m/4)+(j%4)*(m%4))%4;
                r[phase]+=z[1+j];
            }
            double a=max(0.,fabs(r[0]-r[2])-1024.*e);
            double b=max(0.,fabs(r[1]-r[3])-1024.*e);
            h[t*21+m]+=factor*(a*a+b*b)/16.;
        }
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
    assert(0<=Emax && Emax<=20 && 1<=K && K<=kmax);
    setup();
    assert(scanf("%d",&J)==1 && J>0 && J<10000);
    trials.assign(Q,vector<double>(J));
    for(int j=0;j<J;j++)for(int n=0;n<Q;n++){
        double v;
        assert(scanf("%lf",&v)==1 && v>=0. && v<=16.);
        trials[n][j]=v;
    }
    insertions.assign(Q,vector<double>(J));
    for(int j=0;j<J;j++)for(int n=0;n<Q;n++){
        double v;
        assert(scanf("%lf",&v)==1 && v>=0. && v<=64.);
        insertions[n][j]=v;
    }
    links(0,0);
    assert(orbits<(1ULL<<26));
    printf("%d %d %d %zu\n",Emax,K,J,groups.size());
    for(const auto& [counts,h]:groups){
        for(int n=0;n<=2*K;n++)printf("%d ",counts[n]);
        for(size_t n=0;n<h.size();n++){
            double x=h[n]; int m=n%21;
            assert(x>=0.&&isfinite(x));
            if(m==16||m==18||m==20)printf("%.17g ",x>1e-250?x*(1.+2e-8):1e-248);
            else printf("%.17g ",x>1e-250?x*(1.-2e-8):0.);
        }
        printf("\n");
    }
    fprintf(stderr,"E<=%d K=%d trials=%d states=%llu orbits=%llu nodes=%llu maxhits=%d rows=%zu time=%.2fs\n",
            Emax,K,J,(unsigned long long)states,(unsigned long long)orbits,(unsigned long long)nodes,maxhits,groups.size(),double(clock())/CLOCKS_PER_SEC);
}
