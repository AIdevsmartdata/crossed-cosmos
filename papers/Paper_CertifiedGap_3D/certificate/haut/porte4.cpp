// g++ -std=c++17 -O3 -fopenmp -fno-fast-math -ffp-contract=off porte4.cpp -o porte
// OMP_NUM_THREADS=3 ./porte 2 2 0 0 10 14 15 1e-14 dir 2.4
// ./porte X Y hx hy Ec Ef        # count states only
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <cmath>
#include <cstdlib>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
#include <stdexcept>
#include <unordered_map>
#include <filesystem>
#include <omp.h>
#include <memory>
#include <sys/resource.h>
using namespace std;
void check(bool ok, const char* message) {
    if (!ok) throw runtime_error(message);
}
constexpr int MAXV=8;
using State=array<uint8_t,3*MAXV>;
int X,Y,V,hx,hy,Ec,Ef;
int rightOf(int v) { return v%X==X-1 ? v+1-X : v+1; }
int upOf(int v) { return (v+X)%V; }
int leftOf(int v) { return v%X==0 ? v-1+X : v-1; }
int downOf(int v) { return (v+V-X)%V; }
int energy(const State& s) {
    int r=0;
    for (int l=0;l<2*V;l++) r+=s[l];
    return r;
}
vector<State> states;
int nc,nf;
// Parity of a gauge invariant network is a mod-two cycle. After choosing
// its homology class, the boundaries of all but one face give a basis.
// For each parity, add arbitrary pairs of strands, then all intertwiners.
void enumerateH(State& s, int v) {
    if (v==V) {
        states.push_back(s);
        return;
    }
    int a=s[v], b=s[V+v], c=s[leftOf(v)], d=s[V+downOf(v)];
    for(int h=max(abs(a-b),abs(c-d));h<=min(a+b,c+d);h+=2) {
        s[2*V+v]=h;
        enumerateH(s,v+1);
    }
}
void addPairs(State& s,int l,int pairs) {
    if (!pairs || l==2*V) {
        enumerateH(s,0);
        return;
    }
    int old=s[l];
    for(int i=0;i<=pairs;i++) {
        s[l]=old+2*i;
        addPairs(s,l+1,pairs-i);
    }
    s[l]=old;
}
void enumerate() {
    check(X>=2 && Y>=2 && V<=MAXV && (hx|hy)>=0 && (hx|hy)<=1 &&
          Ec>=0 && Ef>=Ec && Ef<=32,"invalid lattice/budget");
    for(int subset=0;subset<1<<(V-1);subset++) {
        State s{};
        for(int x=0;x<X;x++) s[x]=hx;
        for(int y=0;y<Y;y++) s[V+X*y]=hy;
        for(int v=0;v<V-1;v++) if((1<<v)&subset) {
            s[v]^=1; s[V+v]^=1; s[V+rightOf(v)]^=1; s[upOf(v)]^=1;
        }
        int e=energy(s);
        if(e<=Ef) addPairs(s,0,(Ef-e)/2);
    }
    sort(states.begin(),states.end(),[](const State& a,const State& b) {
        int ea=energy(a),eb=energy(b);
        return ea<eb || (ea==eb && a<b);
    });
    check(adjacent_find(states.begin(),states.end())==states.end(),"duplicate state");
    nf=states.size();
    nc=count_if(states.begin(),states.end(),[](const State& s){return energy(s)<=Ec;});
    cout<<"nc "<<nc<<" nf "<<nf<<" counts";
    vector<int> counts(Ef+1);
    for(auto& s:states) counts[energy(s)]++;
    for(int i=0;i<=Ef;i++) if(counts[i]) cout<<" E"<<i<<"="<<counts[i];
    cout<<endl;
}
#include <limits>
#include <cfenv>
#include <cstring>
#include <bitset>
#include <numeric>
#include <unordered_set>
#include <sys/mman.h>
#include <unistd.h>
#include <fcntl.h>
using Real=long double;
static_assert(numeric_limits<Real>::digits>=64 && numeric_limits<Real>::max_exponent>=16384);
static_assert(numeric_limits<double>::digits==53 && numeric_limits<double>::is_iec559);
constexpr double eta=0x1p-52, guard=1+0x1p-49, dust=1.e-280;
inline double up(double x) {return x*guard+dust;}
struct Ball {
    double c,r;
    inline double mag() const { return up(fabs(c)+r); }
    inline Ball operator*(Ball b) const {
        double x=c*b.c;
        return {x, up(fabs(c)*b.r+(fabs(b.c)+b.r)*r+eta*fabs(x))};
    }
    inline void add(Ball b) {
        c+=b.c;
        r=up(r+b.r+eta*fabs(c));
    }
};
// From now on use only nearest rounding and normal intermediates in Real.
// For each positive Bessel series we sum 64 terms at 0 <= beta <= 4
// (or 2 beta <= 8 for c0), tail < 1e-90 relative. Fewer than 1000
// operations along any path, inputs parsed on a rational decimal grid.
Real betaValue(const string& s) {
    long v=0,d=1;
    bool decimal=false;
    for(char ch:s) {
        if(ch=='.'&&!decimal) decimal=true;
        else {
            check(ch>='0'&&ch<='9'&&v<1000000000&&d<=100000000,"bad beta");
            v=v*10+ch-'0'; if(decimal) d*=10;
        }
    }
    check(v<=4*d,"beta outside [0,4]");
    return Real(v)/d;
}
Real bessel(Real b,int k) {
    Real x=b/2,t=1;
    for(int j=1;j<=k;j++) t*=x/(j+1);
    Real f=t;
    for(int l=1;l<64;l++) {
        t*=x*x/(l*(l+k+1));
        f+=t;
    }
    return f; // 2 I_{k+1}(b) / b, extended by continuity
}
constexpr int MAXK=24;
int K,nb;
double eps;
struct Weights {
    Ball g[MAXK+1]{};
    double q[MAXK+1]{}; // (k+1)^2 u_k
    double tail, norm[MAXV]{};
    Weights(Real beta) {
        Real c0=bessel(beta,0);
        for(int k=0;k<=K;k++) {
            double c=(k+1)*bessel(beta,k)/c0;
            g[k]={c,k==0 ? 0 : c*3.e-15};
            q[k]=up(g[k].mag()*(k+1));
        }
        // q_{k+1}/q_k <= beta*(k+2)/(2*(k+1)^2) decreases in k.
        int j=K+1;
        Real ratio=beta*(j+2)/(2*(j+1)*(j+1));
        check(ratio<0.7L,"small K");
        tail=(1+1.e-14L)*(j+1)*(j+1)*bessel(beta,j)/c0/(1-ratio);
        Real n=sqrt(bessel(2*beta,0))/c0, z=1;
        for(int m=0;m<V;m++) {
            norm[m]=(1+1.e-14L)*z;
            z*=n;
        }
    }
};
vector<Weights> wg;
double cutoff[MAXK+1];
// Trivalent SU(2) network with edges x,y,h oriented from source to sink.
// Each source uses a 3j in order (x,y,h), each sink (y,x,h). Plaquette
// path alternates forward/backward edges. At each vertex let a be the
// forward edge (even index), b the backward one and c the spectator.
// Their order is cyclic at both sources and sinks. The contraction of
// two 3j, two Clebsch-Gordan coefficients and (-1)^(k-r) is
// (-1)^((b+c+A+k)/2) sqrt((A+1)(B+1)) {a b c; B A k} (doubled labels).
// Collect the 6 dimension factors around the cycle together with
// sqrt((old+1)/(new+1)) on each edge. Assign sqrt((a+1)(A+1)) once
// per changed edge, here on the outgoing edge of every cycle vertex.
Real fact[170];
Real deltaSq(int a,int b,int c) {
    int t=(a+b+c)/2;
    return fact[t-a]*fact[t-b]*fact[t-c]/fact[t+1];
}
Ball vertex(int a,int b,int c,int A,int B,int k,bool forward) {
    int x=(a+b+c)/2,y=(a+A+k)/2,z=(b+B+k)/2,w=(A+B+c)/2;
    int p=(a+b+A+B)/2, q=(a+B+c+k)/2, r=(b+A+c+k)/2;
    Real sum=0,magnitude=0;
    for(int i=max({x,y,z,w});i<=min({p,q,r});i++) {
        Real t=fact[i+1]/(fact[i-x]*fact[i-y]*fact[i-z]*fact[i-w]*
                          fact[p-i]*fact[q-i]*fact[r-i]);
        sum+=((i+r)&1)?-t:t;
        magnitude+=t;
    }
    Real dim=forward ? (a+1)*(A+1) : (b+1)*(B+1);
    Real scale=sqrt(dim*deltaSq(a,b,c)*deltaSq(a,A,k)*deltaSq(b,B,k)*deltaSq(A,B,c));
    // Max label 80. The path of each Racah summand, its scale, all
    // factorials and the final reduction use fewer than 8192 Real
    // roundings, irrespective of cancellation. Account for conversion.
    return {double(sum*scale), double(scale*magnitude*5.e-15L)+dust};
}
struct Plane {
    int lo[25], hi[25], shift[25];
    vector<Ball> coeff;
    Plane(int left,int right,int c,int k,bool forward) {
        int base=abs(left-k);
        for(int j=base;j<=left+k;j+=2) {
            int m=(j-base)/2;
            lo[m]=max(abs(right-k),abs(j-c));
            hi[m]=min(right+k,j+c);
            shift[m]=int(coeff.size())-lo[m]/2;
            for(int i=lo[m];i<=hi[m];i+=2)
                coeff.push_back(forward?vertex(right,left,c,i,j,k,true)
                                        :vertex(left,right,c,j,i,k,false));
        }
    }
};
thread_local unordered_map<unsigned,Plane> tables;
const Plane& plane(int left,int right,int c,int k,bool forward) {
    unsigned code=left|(right<<8)|(c<<16)|(k<<24)|(unsigned(forward)<<31);
    thread_local const Plane* small[2][16][16][16][16]{};
    if((left|right|c|k)<16) {
        auto& q=small[forward][left][right][c][k];
        if(!q) q=&tables.try_emplace(code,left,right,c,k,forward).first->second;
        return *q;
    }
    return tables.try_emplace(code,left,right,c,k,forward).first->second;
}
struct Hash {
    size_t operator()(const State& s) const {
        uint64_t a,b,c;
        memcpy(&a,s.data(),8);memcpy(&b,s.data()+8,8);memcpy(&c,s.data()+16,8);
        constexpr uint64_t h=0x9e3779b97f4a7c15ull;
        uint64_t u=(((a*h)^(b*0xc2b2ae3d27d4eb4full)) + c*0x165667b19e3779f9ull);
        return (u^(u>>32))*h;
    }
};
unordered_map<State,int,Hash> indexOf;
struct Face {
    int edge[6], fixed[6];  // fixed[i] is spectator at edge[i-1] -> edge[i]
    int site;
    State mask{},oldMask{};
    // Prefix tree of admissible final labels. The initial node is
    // determined by already frozen edges. New edges are fixed as the
    // plaquette path is traversed. Node zero means no completion exists.
    unordered_map<State,int,Hash> initial;
    struct Node { int child[33]{},index=-1; };
    vector<Node> nodes;
    bool frozen[6]{},assigned[6]{};
    int advance(int node,int i,int label) const {
        return !assigned[i] ? node : label>Ef ? 0 : nodes[node].child[label];
    }
    void createTree() {
        nodes.emplace_back();
        for(int j=0;j<nf;j++) {
            const State& s=states[j];
            auto root=initial.try_emplace(project(s),int(nodes.size()));
            if(root.second) nodes.emplace_back();
            int node=root.first->second;
            for(int i=0;i<6;i++) if(assigned[i]) {
                int next=nodes[node].child[s[edge[i]]];
                if(!next) {
                    next=nodes.size();
                    nodes[node].child[s[edge[i]]]=next;
                    nodes.emplace_back();
                }
                node=next;
            }
            nodes[node].index=j;
        }
    }
    State project(const State& s) const {
        State t;
        for(int l=0;l<3*MAXV;l++) t[l]=s[l]&oldMask[l];
        return t;
    }
    explicit Face(int v):site(v) {
        int r=rightOf(v),u=upOf(v),w=upOf(r);
        int e[]={v,2*V+r,V+r,u,2*V+u,V+v};
        int f[]={2*V+v,V+downOf(r),r,2*V+w,V+u,leftOf(u)};
        copy_n(e,6,edge);
        copy_n(f,6,fixed);
    }
};
vector<Face> faces;
void prepare() {
    check(fegetround()==FE_TONEAREST,"requires nearest rounding");
    check(K>=3&&K<=MAXK&&eps>=0&&isfinite(eps)&&nb>=1,"bad K/eps/beta");
    check(nf>0&&nc>0,"empty space");
    fact[0]=1;
    for(int i=1;i<170;i++) fact[i]=fact[i-1]*i;
    for(int k=0;k<=K;k++) {
        double m=0;
        for(auto& w:wg) m=max(m,w.q[k]);
        cutoff[k]=m>0?eps/m:numeric_limits<double>::infinity();
    }
    // Omit an entire suffix or none. Even when q_1 > q_0 this test
    // does not miss any large term. Correctness is independent of eps.
    for(int k=K-1;k>=0;k--) cutoff[k]=min(cutoff[k],cutoff[k+1]);
    for(int f=0;f<nf;f++) indexOf.emplace(states[f],f);
    // The twist, if present, is on the first face. All later faces have
    // positive weights. At each step project to all labels no longer
    // touched by any remaining plaquette. If a partial state cannot equal
    // any requested final state there, removing it costs exactly zero.
    for(int p=0;p<V;p++) faces.emplace_back(p);
    State mask{};fill_n(mask.begin(),3*V,255);
    for(int p=V-1;p>=0;p--) {
        auto& f=faces[p];
        f.mask=mask;
        for(int j=0;j<6;j++) {
            int l=f.edge[j];
            f.assigned[j]=bool(mask[l]);
            f.frozen[j]=l<2*V&&mask[l];
            mask[l]=0;
        }
        f.oldMask=mask;
        f.createTree();
    }
}

// Rows and labels are stored in the same insertion order. Each hash
// probe compares the entire label array, even if the hash collides.
// Grouped allocation avoids reallocating a multi-beta vector.
struct Vector {
    static constexpr int lg=11;
    vector<int> lookup;
    vector<State> keys;
    vector<unique_ptr<Ball[]>> groups;
    int count() const { return int(keys.size()); }
    Ball* row(int j) const {
        return groups[j>>lg].get()+size_t(j&((1<<lg)-1))*2*nb;
    }
    int& search(const State& s) {
        size_t mask=lookup.size()-1;
        size_t h=Hash{}(s);
        h=(h^(h>>30))*0xbf58476d1ce4e5b9ull;
        h=(h^(h>>27))*0x94d049bb133111ebull;
        size_t p=(h^(h>>31))&mask;
        while(lookup[p]>=0 && keys[lookup[p]]!=s) p=(p+1)&mask;
        return lookup[p];
    }
    Ball* get(const State& s) {
        if(keys.size()*3>=lookup.size()*2) {
            lookup.assign(max(size_t(64),lookup.size()*2),-1);
            for(int j=0;j<count();j++) search(keys[j])=j;
        }
        int& idx=search(s);
        if(idx<0) {
            idx=count();
            keys.push_back(s);
            if((idx&((1<<lg)-1))==0)
                groups.push_back(make_unique<Ball[]>(size_t(2*nb)<<lg));
        }
        return row(idx);
    }
};
struct Step {
    const Face& f;
    const bool last;
    const Vector& src;
    Vector dest;
    vector<Ball> out;
    vector<double> loss;
    State t;
    int base[6];
    int minCost[7];
    const Plane* mat[6];
    const Ball* from;
    int order;
    Step(int p,const Vector& v):f(faces[p]),last(p+1==V),src(v),
        out(last?size_t(nf)*nb*2:0),loss((K+2)*2*nb) {}
    inline void emit(Ball val,int node) {
        Ball* to;
        if(last) {
            int idx=f.nodes[node].index;
            check(idx>=0 && states[idx]==t,"terminal tree");
            to=out.data()+size_t(idx)*nb*2;
        } else {
            to=dest.get(t);
        }
        for(int i=0;i<nb;i++) {
            Ball a=val*wg[i].g[order];
            to[2*i].add(from[2*i]*a);
            if(f.site==0 && (order&1)) a.c=-a.c;
            to[2*i+1].add(from[2*i+1]*a);
        }
    }
    template<int i> inline void path(int prev,int budget,Ball val,int node) {
        if constexpr(i==6) {
            int m=(prev-base[5])/2,j=t[f.edge[0]];
            auto& g=*mat[0];
            if(j>=g.lo[m] && j<=g.hi[m]) emit(val*g.coeff[g.shift[m]+j/2],node);
        } else {
            int m=(prev-base[i-1])/2;
            auto& g=*mat[i];
            int hi=g.hi[m];
            if(f.frozen[i]) hi=min(hi,budget-minCost[i+1]);
            for(int j=g.lo[m];j<=hi;j+=2) {
                int next=f.advance(node,i,j);
                if(!next) continue;
                t[f.edge[i]]=j;
                path<i+1>(j,budget-int(f.frozen[i])*j,val*g.coeff[g.shift[m]+j/2],next);
            }
        }
    }
    void apply(const State& s,int row) {
        from=src.row(row);
        double maxAmp=0;
        for(int i=0;i<2*nb;i++) maxAmp=max(maxAmp,from[i].mag());
        int budget=Ef;
        for(int l=0;l<2*V;l++) if(f.mask[l]) budget-=s[l];
        for(int j=0;j<6;j++) if(f.frozen[j]) budget+=s[f.edge[j]];
        if(budget<0) return;
        int root=f.initial.at(f.project(s));
        t=s;
        for(int k=0;k<=K+1;k++) {
            if(k==K+1 || maxAmp<cutoff[k]) {
                // For each omitted k separately, omitted inputs are
                // orthogonal. Their squared norms sum. Index K+1
                // denotes the unbounded tail of the character expansion.
                for(int i=0;i<2*nb;i++) {
                    double a=from[i].mag();
                    auto& r=loss[k*2*nb+i];r=up(r+a*a);
                }
                break;
            }
            order=k;
            if(k==0) {
                int node=root;
                for(int j=0;node && j<6;j++) node=f.advance(node,j,s[f.edge[j]]);
                if(node) emit(Ball{1,0},node);
                continue;
            }
            minCost[6]=0;
            for(int j=5;j>=0;j--) {
                base[j]=abs(s[f.edge[j]]-k);
                minCost[j]=minCost[j+1]+int(f.frozen[j])*base[j];
            }
            if(minCost[0]>budget) continue;
            for(int j=0;j<6;j++)
                mat[j]=&plane(s[f.edge[(j+5)%6]],s[f.edge[j]],s[f.fixed[j]],k,!(j&1));
            int hi=s[f.edge[0]]+k;
            if(f.frozen[0]) hi=min(hi,budget-minCost[1]);
            for(int j=base[0];j<=hi;j+=2) {
                int next=f.advance(root,0,j);
                if(!next) continue;
                t[f.edge[0]]=j;
                path<1>(j,budget-int(f.frozen[0])*j,Ball{1,0},next);
            }
        }
    }
    void accumulate(vector<double>& err,int m) const {
        for(int i=0;i<2*nb;i++) {
            auto& w=wg[i/2];double r=0,sq=0;
            for(int k=0;k<=K+1;k++) {
                double h=k==K+1?w.tail:w.q[k];
                // The input omitted at k consists of all states whose
                // first skipped index is <= k. Use a prefix sum of squares.
                sq=up(sq+loss[k*2*nb+i]);
                r=up(r+h*sqrt(sq));
            }
            err[i]=up(err[i]+w.norm[m]*r);
        }
    }
};
vector<Ball> column(int col,bool verbose) {
    double start=omp_get_wtime();
    Vector v;
    fill_n(v.get(states[col]),2*nb,Ball{1,0});
    vector<double> err(2*nb);
    vector<Ball> result;
    for(int p=0;p<V;p++) {
        Step a(p,v);
        for(int j=0;j<v.count();j++) a.apply(v.keys[j],j);
        a.accumulate(err,V-1-p);
        if(verbose) {
#pragma omp critical(logmsg)
            cerr<<"col="<<col<<" step="<<p<<" input="<<v.count()<<" output="<<a.dest.count()
                <<" err="<<err[0]<<" sec="<<omp_get_wtime()-start<<endl;
        }
        if(p+1<V) v=move(a.dest);
        else result=move(a.out);
    }
    // Only physical links enter the sup norm of an orthonormal spin
    // network. The internal indices implement normalized intertwiners.
    for(int j=0;j<nf;j++) {
        double d=1;
        for(int l=0;l<2*V;l++) d*=1+states[j][l];
        d=sqrt(d);
        for(int i=0;i<2*nb;i++) {
            Ball& a=result[size_t(j)*2*nb+i];
            a.r=up(a.r+err[i]*d);
            check(isfinite(a.r)&&isfinite(a.c)&&a.r>=0,"overflow");
        }
    }
    return result;
}
int translation(int v,int d) {
    return (v%X+d%X)%X+X*((v/X+d/X)%Y);
}
// The symmetries v -> (1,1)-v and (on a square, in a symmetric
// sector) (x,y) -> (y,x) preserve face 0 and relabel states with
// sign +1. Inversion reverses all edges. The edge signs cancel since
// every 3j has zero magnetic sum. At each vertex magnetic reversal and
// the odd permutation of the 3j slots contribute the same sign, twice.
// The axis swap alone contributes (-1)^sum_l n_l over ALL graph edges,
// including h. The exponent is even by summing the source triangles.
int symmetries() { return V*(X==Y && hx==hy ? 4 : 2); }
int translatedIndex(int j,int d) {
    State t{};
    for(int l=0;l<3*V;l++) {
        int kind=l/V,v=l%V;
        if((d/V)&2) {
            v=v%X*X+v/X;
            if(kind<2) kind=1-kind;
        }
        if((d/V)&1) {
            v=((1+X-v%X)%X)+X*((1+Y-v/X)%Y);
            if(kind==0) v=leftOf(v);
            if(kind==1) v=downOf(v);
        }
        t[V*kind+translation(v,d%V)]=states[j][l];
    }
    return indexOf.at(t);
}
// A heuristic for selecting the cheapest representative in an orbit.
// Delay action on high spins to keep the first intermediate lists short.
double priority(int i) {
    double r=0;
    for(int p=0;p<V;p++) {
        double a=1;
        for(int l:faces[p].edge) a*=states[i][l]+1;
        r+=ldexp(a,-2*p);
    }
    return r;
}
// Re-center the translated twist by flipping the center on links
// crossed by a dual-lattice path from face 0 to face d.
int parity(int j,int d) {
    d%=V;
    int p=0,sum=0;
    for(int i=0;i<d%X;i++) {
        p=rightOf(p);sum+=states[j][V+p];
    }
    for(int i=0;i<d/X;i++) {
        p=upOf(p);sum+=states[j][p];
    }
    check(p==d,"translation");
    return sum&1;
}
struct Map {
    Ball* data;
    size_t bytes;
    Map(const string& path,int nr):bytes(size_t(nr)*nf*2*sizeof(Ball)) {
        int fd=open(path.c_str(),O_RDWR|O_CREAT|O_TRUNC,0644);
        check(fd>=0&&ftruncate(fd,bytes)==0,"file allocation");
        data=(Ball*)mmap(nullptr,bytes,PROT_WRITE|PROT_READ,MAP_SHARED,fd,0);
        check(data!=MAP_FAILED&&close(fd)==0,"mmap");
    }
    void finish() {
        check(msync(data,bytes,MS_SYNC)==0&&munmap(data,bytes)==0,"flush");
    }
};
int main(int argc,char** argv) {
    check(argc==7 || argc>=11,"usage: porte X Y hx hy Ec Ef [K eps directory beta...]");
    X=stoi(argv[1]); Y=stoi(argv[2]); V=X*Y; hx=stoi(argv[3]); hy=stoi(argv[4]);
    Ec=stoi(argv[5]); Ef=stoi(argv[6]);
    enumerate();
    if(argc==7) return 0;
    double start=omp_get_wtime();
    K=stoi(argv[7]);eps=stod(argv[8]);nb=argc-10;
    check(K>=3&&K<=MAXK,"K outside 3..24");
    for(int i=0;i<nb;i++) wg.emplace_back(betaValue(argv[i+10]));
    prepare();
    string dir=argv[9];
    if(dir=="-") {  // A small pilot with no files
        for(int col:{0,nc/2,nc-1}) {
            auto a=column(col,true);
            cout.precision(17);
            for(int i=0;i<2*nb;i++) {
                Ball z=a[col*2*nb+i];
                cout<<"col="<<col<<" diagonal "<<i<<" "<<z.c<<" +- "<<z.r<<endl;
            }
        }
        return 0;
    }
    vector<vector<int>> orbit(nc);
    vector<int> reps;
    vector<int> seen(nc);
    for(int seed=0;seed<nc;seed++) if(!seen[seed]) {
        int i=seed;
        for(int d=0;d<symmetries();d++) {
            int k=translatedIndex(seed,d);
            if(priority(k)<priority(i)) i=k;
        }
        reps.push_back(i);
        for(int d=0;d<symmetries();d++) {
            int k=translatedIndex(i,d);
            if(!seen.at(k)) {
                seen[k]=1;
                orbit[i].push_back(d);
            }
        }
    }
    sort(reps.begin(),reps.end(),[](int a,int b){return priority(a)>priority(b);});
    cout<<"orbits "<<reps.size()<<" threads "<<omp_get_max_threads()<<endl;
    cout<<"compact bytes/beta "<<size_t(reps.size())*nf*2*sizeof(Ball)<<" rectangular bytes/beta "<<size_t(nc)*nf*2*sizeof(Ball)<<endl;
    if(dir=="--plan") return 0;
    if(dir=="--pilot") {
        for(int p: {0,int(reps.size()/3),int(reps.size()/2),int(2*reps.size()/3),int(reps.size()-1)}) {
            double begin=omp_get_wtime();
            auto a=column(reps[p],false);
            struct rusage ru;getrusage(RUSAGE_SELF,&ru);
            cout<<"pilot "<<p<<" col "<<reps[p]<<" sec "<<omp_get_wtime()-begin<<" rss "<<ru.ru_maxrss<<" KiB"<<endl;
        }
        return 0;
    }
    filesystem::create_directories(dir);
    vector<Map> files;
    for(int i=0;i<nb;i++) files.emplace_back(dir+"/B"+to_string(i)+".bin",reps.size());
    // Each group element acts by the same permutation on both indices.
    // Code the inverse permutation and the twist sign at each target
    // using signed ONE-BASED indices. Absent twist always has sign +1.
    ofstream map(dir+"/perm.bin",ios::binary);
    for(int d=0;d<symmetries();d++) {
        vector<int32_t> inv(nf);
        for(int j=0;j<nf;j++) {
            int l=translatedIndex(j,d);
            check(!inv[l]&&((j<nc)==(l<nc)),"non-bijective symmetry");
            inv[l]=(parity(l,d)? -1:1)*(j+1);
        }
        map.write((const char*)inv.data(),nf*sizeof(int32_t));
    }
    map.close();check(bool(map),"permutation file");
    ofstream rep(dir+"/orbits");
    rep<<reps.size()<<" "<<symmetries()<<endl;
    for(size_t u=0;u<reps.size();u++) {
        int i=reps[u];
        for(int d:orbit[i]) rep<<u<<" "<<i<<" "<<d<<" "<<translatedIndex(i,d)<<"\n";
    }
    rep.close();check(bool(rep),"orbit file");
    int nDone=0;
#pragma omp parallel for schedule(dynamic)
    for(size_t u=0;u<reps.size();u++) {
        int i=reps[u];
        auto a=column(i,false);
        for(int b=0;b<nb;b++) {
            Ball* out=files[b].data+size_t(2)*u*nf;
            for(int j=0;j<nf;j++) {
                out[2*j]=a[2*(size_t(j)*nb+b)];
                out[2*j+1]=a[2*(size_t(j)*nb+b)+1];
            }
        }
#pragma omp critical(logmsg)
        {
            nDone++;
            if(nDone==1 || nDone%10==0 || nDone==int(reps.size()))
                cout<<"done "<<nDone<<"/"<<reps.size()<<" sec="<<omp_get_wtime()-start<<endl;
        }
    }
    for(auto& file:files) file.finish();
    ofstream s(dir+"/etats.bin",ios::binary);
    for(auto& t:states) s.write((const char*)t.data(),3*V);
    s.close();check(bool(s),"writing states");
    ofstream info(dir+"/info");info<<nc<<" "<<nf<<endl;
    info.close();check(bool(info),"writing info");
}
