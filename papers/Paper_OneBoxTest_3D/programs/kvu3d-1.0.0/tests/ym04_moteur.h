/* YM04. SU(2) engine on a torus and on glued lattices (raccords). C99, libm only.
   Self-test, as an independent translation unit, from the folder that contains this file:
   printf '#include "ym04_moteur.h"\nint main(void){return selftest();}\n' |
     cc -std=c99 -O3 -I. -x c - -lm -o test_ym04 &&
     ./test_ym04
   Link numbers start from 1. A negative number means the inverse.
   The state of the random generator is global, for a single thread of computation. */
#ifndef YM04_MOTEUR_H
#define YM04_MOTEUR_H
#include <stdlib.h>
#include <stdio.h>
#include <stdint.h>
#include <math.h>
#include <string.h>

typedef struct { double a,b,c,d; } YMQuat;
static const YMQuat ym_id = {1,0,0,0};
static inline YMQuat ym_mul(YMQuat x,YMQuat y) {
    return (YMQuat){
        x.a*y.a-x.b*y.b-x.c*y.c-x.d*y.d,
        x.a*y.b+x.b*y.a+x.c*y.d-x.d*y.c,
        x.a*y.c+x.c*y.a+x.d*y.b-x.b*y.d,
        x.a*y.d+x.d*y.a+x.b*y.c-x.c*y.b};
}
static inline YMQuat ym_conj(YMQuat x) {return (YMQuat){x.a,-x.b,-x.c,-x.d};}
static inline YMQuat ym_scale(YMQuat x,double k) {return (YMQuat){k*x.a,k*x.b,k*x.c,k*x.d};}
static inline YMQuat ym_add(YMQuat x,YMQuat y) {return (YMQuat){x.a+y.a,x.b+y.b,x.c+y.c,x.d+y.d};}
static inline double ym_dot(YMQuat x,YMQuat y) {return x.a*y.a+x.b*y.b+x.c*y.c+x.d*y.d;}
static inline YMQuat ym_unit(YMQuat x) {return ym_scale(x,1/sqrt(ym_dot(x,x)));}

/* xoroshiro128++, initialised by two outputs of SplitMix64. */
static uint64_t ym_rng[2]={1,2};
static inline uint64_t ym_rot(uint64_t x,int n) {return (x<<n)|(x>>(64-n));}
void seed_rng(uint64_t seed) {
    for(int i=0;i<2;++i) {
        uint64_t x=(seed+=UINT64_C(0x9e3779b97f4a7c15));
        x=(x^(x>>30))*UINT64_C(0xbf58476d1ce4e5b9);
        x=(x^(x>>27))*UINT64_C(0x94d049bb133111eb);
        ym_rng[i]=x^(x>>31);
    }
}
double uniform01(void) {
    uint64_t a=ym_rng[0], b=ym_rng[1], r=ym_rot(a+b,17)+a;
    b^=a;
    ym_rng[0]=ym_rot(a,49)^b^(b<<21); ym_rng[1]=ym_rot(b,28);
    return ((double)(r>>12)+0.5)*0x1p-52;
}
static inline double ym_disk(double *x,double *y) {
    double r;
    do {*x=2*uniform01()-1; *y=2*uniform01()-1; r=(*x)*(*x)+(*y)*(*y);} while(r>=1||r==0);
    return r;
}
/* Draw of q with density exp(z*q.a) with respect to Haar measure.
   For z>=1, t=1-q.a follows a Gamma(3/2,z) corrected by sqrt(1-t/2).
   The angle of a disc is uniform, hence the half-gamma = -log(U) cos²(angle). */
static YMQuat ym_bath(double z) {
    double t,x,y,r,v;
    if(z>=1) {
        do {
            r=ym_disk(&x,&y);
            t=(-log(uniform01())-log(r)*x*x/r)/z;
            v=uniform01();
        } while(t>2*(1-v*v));
    } else {
        do {t=2*uniform01(); v=uniform01();} while(v*v>t*(2-t)*exp(-2*z*t));
    }
    r=ym_disk(&x,&y);
    double b=sqrt(t*(2-t)), c=2*b*sqrt(1-r);
    return (YMQuat){1-t,c*x,c*y,b*(1-2*r)};
}
static inline YMQuat ym_heat(YMQuat h) {
    double z=sqrt(ym_dot(h,h));
    return z==0 ? ym_bath(0) : ym_mul(ym_scale(h,1/z),ym_bath(z));
}
/* J(z)=2 I1(z)/z. Positive power series, then asymptotic expansion at large argument. */
double logJ(double z) {
    z=fabs(z);
    if(z<100) {
        double x=z*z*0.25, v=1, sum=0;
        for(int k=1;k<300;++k) {
            v*=x/(k*(k+1.0)); sum+=v;
            if(v<=1e-16*sum) break;
        }
        return log1p(sum);
    }
    double v=1,sum=0;
    for(int k=1;k<=12;++k) {
        v*=((2*k-1)*(2*k-1)-4)/(8.0*k*z); sum+=v;
    }
    return z-1.5*log(z)-0.22579135264472743236+log1p(sum);
}

typedef struct {
    int e[4], kind, rank; /* 0 fixed, 1 stack, 2 old gluing B, 3 new gluing A */
    double sign, coeff;
} YMPlaq;
typedef struct {int p,a,b,c;} YMArm;
typedef struct {int n; YMArm a[6];} YMFan;
typedef struct {
    int L[3],plane,mode,twist,axis,offset,volume,nlink,np,nsel,nvar;
    double beta,s;
    YMQuat *q;
    YMPlaq *p;
    YMFan *fan;
    int *sel,*var;
} Model;

static inline int ym_site(const Model *m,int t,int y,int z) {
    return (t*m->L[1]+y)*m->L[2]+z;
}
static inline int ym_cut(int t) {
    switch(t) {
        case 5: return 0; case 7: return 1; case 11:return 2;
        case 15:return 3; case 17:return 4; case 23:return 5;
        default:return -1;
    }
}
static inline int ym_next(const Model *m,int t,int alt) {
    int n=m->mode ? (alt?6:8) : m->L[0];
    return t+1-((t+1)%n==0?n:0);
}
static inline int ym_shift(const Model *m,int x,int i,int alt) {
    int w=m->L[2], a=w*m->L[1], t=x/a;
    if(i==0) return x+(ym_next(m,t,alt)-t)*a;
    if(i==1) return x+w-(((x/w+1)%m->L[1])==0?a:0);
    return x+1-(((x+1)%w)==0?w:0);
}
static inline int ym_link(const Model *m,int x,int i,int alt) {
    if(!alt||i) return 3*x+i+1;
    int a=m->L[1]*m->L[2];
    return 3*m->volume+1+ym_cut(x/a)*a+x%a;
}
static inline double ym_coeff(const Model *m,const YMPlaq *p,double s) {
    double k=p->sign;
    if(p->kind) {
        int n=p->kind==1?m->L[m->axis]:(m->mode==2?m->L[1]:1);
        double w=s*n-p->rank;
        w=w<0?0:(w>1?1:w);
        k*=p->kind==1?1-2*w:(p->kind==2?1-w:w);
    }
    return m->beta*k;
}
/* A staple is oriented so that the half-trace is q·(a b c).
   If q appears without conjugation, invert the order and the three signs. */
static void ym_register(Model *m,int x,int i,int j,int alt,int kind,int rank,int sign) {
    int h=m->np++;
    YMPlaq *p=m->p+h;
    p->e[0]=ym_link(m,x,i,alt);
    p->e[1]=ym_link(m,ym_shift(m,x,i,alt),j,alt);
    p->e[2]=-ym_link(m,ym_shift(m,x,j,alt),i,alt);
    p->e[3]=-ym_link(m,x,j,alt);
    p->kind=kind; p->rank=rank; p->sign=sign; p->coeff=ym_coeff(m,p,m->s);
    if(kind) m->var[m->nvar++]=h;
    for(int l=0;l<4;++l) {
        int q=p->e[l], a=p->e[(l+1)&3], b=p->e[(l+2)&3], c=p->e[(l+3)&3];
        YMFan *f=&m->fan[abs(q)];
        if(f->n>=6) abort();
        f->a[f->n++]=q<0?(YMArm){h,a,b,c}:(YMArm){h,-c,-b,-a};
    }
}
static void ym_geometry(Model *m) {
    m->np=m->nvar=m->nsel=0;
    memset(m->fan,0,sizeof(*m->fan)*(m->nlink+1));
    for(int x=0;x<m->volume;++x) {
        int w=m->L[2],a=w*m->L[1],u[3]={x/a,(x%a)/w,x%w};
        int cut=m->mode&&ym_cut(u[0])>=0;
        if(cut && ((u[1]+u[2])%2==0) && m->plane!=0) {
            m->sel[m->nsel++]=ym_link(m,x,0,0);
            m->sel[m->nsel++]=ym_link(m,x,0,1);
        }
        for(int i=0;i<2;++i) for(int j=i+1;j<3;++j) {
            int k=3-i-j;
            if(m->plane>=0 && m->plane!=k) continue;
            if(cut && i==0) {
                int band=m->mode==2?u[1]:0;
                ym_register(m,x,i,j,0,2,band,1);
                ym_register(m,x,i,j,1,3,band,1);
                continue;
            }
            int on=!m->mode && u[i]==m->offset%m->L[i] && u[j]==m->offset%m->L[j];
            int sign=on && (m->twist&(1<<k)) ? -1:1;
            int moving=on && k==m->axis;
            int r=(u[k]+m->L[k]-m->offset%m->L[k])%m->L[k];
            ym_register(m,x,i,j,0,moving,r,sign);
            /* Alternate the two parallel edges. If the stack is odd,
               change direction at the last edge. Two chosen links are
               never incident to the same plaquette. */
            if(moving) {
                int oddlast=(m->L[k]&1) && r==m->L[k]-1;
                int q=oddlast?3:((r&1)?2:0);
                m->sel[m->nsel++]=abs(m->p[m->np-1].e[q]);
            }
        }
    }
}
void move_stack(Model *m,int d) {
    if(m->mode || d<0) abort();
    m->offset=d; ym_geometry(m);
}
void destroy(Model *m) {
    if(!m) return;
    free(m->q); free(m->p); free(m->sel); free(m->var); free(m->fan); free(m);
}
Model *build(int L0,int L1,int L2,int plane,int mode,int twist,int axis,double beta,double s,int hot) {
    if(L0<2 || L1<2 || L2<2 || (double)L0*L1*L2>10000000 ||
       plane< -1 || plane>2 || mode<0 || mode>2 || twist<0 || twist>7 || axis< -1 || axis>2 ||
       !(s>=0 && s<=1 && beta>=0 && isfinite(beta)) ||
       (mode && (L0!=24 || (L1&1) || (L2&1) || twist))) return NULL;
    Model *m=calloc(1,sizeof(*m));
    if(!m) return NULL;
    m->L[0]=L0; m->L[1]=L1; m->L[2]=L2; m->volume=L0*L1*L2;
    m->plane=plane; m->mode=mode; m->twist=twist; m->axis=mode?-1:axis;
    m->beta=beta; m->s=s;
    int extra=mode?6*L1*L2:0;
    m->nlink=3*m->volume+extra;
    int maxp=3*m->volume+2*extra;
    m->q=calloc(m->nlink+1,sizeof(*m->q)); m->p=calloc(maxp,sizeof(*m->p));
    m->fan=calloc(m->nlink+1,sizeof(*m->fan));
    m->sel=calloc(m->nlink,sizeof(int)); m->var=calloc(maxp,sizeof(int));
    if(!m->q||!m->p||!m->sel||!m->var||!m->fan) {destroy(m);return NULL;}
    ym_geometry(m);
    for(int i=1;i<=m->nlink;++i) m->q[i]=hot?ym_bath(0):ym_id;
    return m;
}
static inline YMQuat ym_at(const Model *m,int e) {
    return e>0 ? m->q[e] : ym_conj(m->q[-e]);
}
static inline YMQuat ym_arm(const Model *m,const YMArm *a) {
    return ym_mul(ym_mul(ym_at(m,a->a),ym_at(m,a->b)),ym_at(m,a->c));
}
static inline YMQuat ym_field(const Model *m,int e) {
    const YMFan *f=&m->fan[e];
    YMQuat h={0,0,0,0};
    for(int j=0;j<f->n;++j) {
        const YMArm *a=&f->a[j];
        h=ym_add(h,ym_scale(ym_arm(m,a),m->p[a->p].coeff));
    }
    return h;
}
void sweep(Model *m,int over) {
    for(int i=1;i<=m->nlink;++i) {
        YMQuat h=ym_field(m,i);
        if(!over) m->q[i]=ym_heat(h);
        else {
            double b=ym_dot(h,h);
            YMQuat q=m->q[i];
            if(b>0) m->q[i]=ym_unit(ym_add(ym_scale(h,2*ym_dot(h,q)/b),ym_scale(q,-1)));
        }
    }
}
static inline double ym_trace(const Model *m,const YMPlaq *p) {
    const int *e=p->e;
    return ym_dot(ym_mul(ym_at(m,e[0]),ym_at(m,e[1])),
                  ym_mul(ym_at(m,-e[3]),ym_at(m,-e[2])));
}
double action_log(Model *m) {
    double sum=0;
    for(int j=0;j<m->np;++j) sum+=m->p[j].coeff*ym_trace(m,m->p+j);
    return sum-m->beta*m->volume*(m->plane<0?3:1);
}
double raw_delta(Model *m,double u) {
    double d=0;
    for(int j=0;j<m->nvar;++j) {
        const YMPlaq *p=m->p+m->var[j];
        d+=(ym_coeff(m,p,u)-p->coeff)*ym_trace(m,p);
    }
    return d;
}
/* The selected links are independent conditionally on the rest.
   Each variable plaquette touches exactly one of them. */
double delta(Model *m,double u) {
    double d=0;
    for(int j=0;j<m->nsel;++j) {
        const YMFan *f=&m->fan[m->sel[j]];
        YMQuat h={0,0,0,0}, g=h;
        int changed=0;
        for(int l=0;l<f->n;++l) {
            const YMArm *a=f->a+l;
            const YMPlaq *p=m->p+a->p;
            double ku=ym_coeff(m,p,u);
            changed|=ku!=p->coeff;
            YMQuat v=ym_arm(m,a);
            h=ym_add(h,ym_scale(v,p->coeff)); g=ym_add(g,ym_scale(v,ku));
        }
        if(changed) d+=logJ(sqrt(ym_dot(g,g)))-logJ(sqrt(ym_dot(h,h)));
    }
    return d;
}
void swap_fields(Model *m,Model *n) {
    if(m->nlink!=n->nlink || m->mode!=n->mode || memcmp(m->L,n->L,sizeof m->L)) abort();
    YMQuat *tmp=m->q; m->q=n->q; n->q=tmp;
}
double polyakov(Model *m) {
    if(m->mode) return NAN;
    int a=m->L[1]*m->L[2];
    double s=0;
    for(int x=0;x<a;++x) {
        YMQuat q=ym_id;
        for(int i=x;i<m->volume;i+=a) q=ym_mul(q,m->q[3*i+1]);
        s+=q.a;
    }
    return s/a;
}

/* Cross-check by quadrature, and checks on graphs of small size.
   Messages on stderr. The seeds are fixed before the tests. */
#define YM_CHECK(c) do { if(!(c)) {fprintf(stderr,"YM04 ECHEC ligne %d : %s\n",__LINE__,#c);return 1;} } while(0)
static int ym_law_test(void) {
    const double zs[]={0,0.2,0.999,1,2.7,6.06,24.24,100,150};
    const int n=40000, panels=4096;
    for(unsigned k=0;k<sizeof zs/sizeof *zs;++k) {
        double z=zs[k], s=0,s1=0,s2=0;
        for(int i=0;i<panels;++i) {
            double a=3.14159265358979323846*(i+.5)/panels, x=cos(a);
            double w=(1-x*x)*exp(z*x);
            s+=w; s1+=w*x; s2+=w*x*x;
        }
        double mean=s1/s, var=s2/s-mean*mean, vt=(1-s2/s)/3;
        YM_CHECK(fabs(log(2*s/panels)-logJ(z))<2e-12);
        YMQuat h={.5,-.5,.5,.5}, sum={0,0,0,0};
        double sq=0;
        for(int i=0;i<n;++i) {
            YMQuat q=ym_mul(ym_conj(h),ym_heat(ym_scale(h,z)));
            YM_CHECK(fabs(ym_dot(q,q)-1)<5e-14);
            sum=ym_add(sum,q); sq+=q.a*q.a;
        }
        double a=sum.a/n, transverse=fmax(fabs(sum.b),fmax(fabs(sum.c),fabs(sum.d)))/n;
        fprintf(stderr,"J et bain z=%.5g  parallèle %.8f cible %.8f  max transverse %.8f\n",z,a,mean,transverse);
        YM_CHECK(fabs(a-mean)<=7*sqrt(var/n));
        YM_CHECK(transverse<=7*sqrt(vt/n));
        YM_CHECK(fabs(sq/n-a*a-var)<=10*var/sqrt(n));
    }
    return 0;
}
static void ym_gauge(Model *m) {
    YMQuat *g=malloc(sizeof(*g)*m->volume);
    if(!g) abort();
    for(int x=0;x<m->volume;++x) g[x]=ym_bath(0);
    for(int x=0;x<m->volume;++x) for(int i=0;i<3;++i) {
        int twice=m->mode && !i && ym_cut(x/(m->L[1]*m->L[2]))>=0;
        for(int alt=0;alt<=twice;++alt) {
            int e=ym_link(m,x,i,alt),y=ym_shift(m,x,i,alt);
            m->q[e]=ym_mul(ym_mul(g[x],m->q[e]),ym_conj(g[y]));
        }
    }
    free(g);
}
static int ym_test_graph(int mode,int plane,int axis,int d) {
    const double beta=6.06,s=.237,u=.82;
    int l0=mode?24:4,twist=mode?0:7^(1<<axis);
    Model *m=build(l0,4,2,plane,mode,twist,axis,beta,s,1);
    Model *n=build(l0,4,2,plane,mode,twist,axis,beta,u,0);
    YM_CHECK(m && n);
    if(!mode) {move_stack(m,d);move_stack(n,d);}
    int *sel=calloc(m->nlink+1,sizeof(int));
    YM_CHECK(sel!=NULL);
    for(int j=0;j<m->nsel;++j) sel[m->sel[j]]++;
    for(int j=0;j<m->np;++j) {
        const YMPlaq *p=m->p+j;
        int touched=0;
        for(int i=0;i<4;++i) touched+=sel[abs(p->e[i])];
        YM_CHECK(touched<=1 && (!p->kind || touched==1));
    }
    free(sel);
    if(mode && plane==-1) YM_CHECK(m->np==m->volume*3+12*4*2 && m->nvar==24*4*2);
    memcpy(n->q,m->q,(m->nlink+1)*sizeof(*m->q));
    double a=action_log(m), b=delta(m,u), diff=action_log(n)-a;
    YM_CHECK(fabs(diff-raw_delta(m,u))<1e-10);
    YM_CHECK(fabs(b+delta(n,s))<1e-10 && delta(m,s)==0);
    /* Marginal obtained by explicit subtraction of the terms q·h from the full action. */
    for(int l=0;l<m->nsel;++l) {
        int e=m->sel[l];
        YMQuat h=ym_field(m,e),g=ym_field(n,e);
        diff+=logJ(sqrt(ym_dot(g,g)))-ym_dot(g,m->q[e])
             -logJ(sqrt(ym_dot(h,h)))+ym_dot(h,m->q[e]);
        m->q[e]=ym_bath(0);
    }
    YM_CHECK(fabs(b-diff)<1e-10 && fabs(b-delta(m,u))<1e-10);
    a=action_log(m);
    double pol=polyakov(m);
    ym_gauge(m);
    YM_CHECK(fabs(action_log(m)-a)<1e-10 && fabs(b-delta(m,u))<1e-10);
    if(!mode) YM_CHECK(fabs(polyakov(m)-pol)<1e-11);
    for(int e=1;e<=m->nlink;++e) {
        YMQuat old=m->q[e],h=ym_field(m,e);
        m->q[e]=ym_bath(0);
        double expected=ym_dot(h,m->q[e])-ym_dot(h,old);
        YM_CHECK(fabs(action_log(m)-a-expected)<1e-10);
        m->q[e]=old;
    }
    sweep(m,1);
    YM_CHECK(fabs(action_log(m)-a)<1e-10);
    destroy(m); destroy(n);
    return 0;
}
int selftest(void) {
    seed_rng(UINT64_C(0x594d30345f544553));
    YM_CHECK(ym_law_test()==0);
    for(int alt=0;alt<=1;++alt) {
        Model z={0}; z.mode=1;
        int len=alt?6:8, mark[24]={0};
        for(int t=0;t<24;t+=len) {
            int x=t;
            for(int j=0;j<len;++j) {
                YM_CHECK(x==t+j && !mark[x]++);
                YM_CHECK((ym_next(&z,x,0)!=ym_next(&z,x,1))==(ym_cut(x)>=0));
                x=ym_next(&z,x,alt);
            }
            YM_CHECK(x==t);
        }
    }
    for(int mode=0;mode<=2;++mode) {
        Model *m=build(mode?24:6,8,8,-1,mode,0,0,0,.47,1);
        YM_CHECK(m && action_log(m)==0 && delta(m,1)==0 && raw_delta(m,1)==0);
        destroy(m);
        if(mode) {
            m=build(24,8,8,-1,mode,0,-1,6.06,.387,0);
            YM_CHECK(m && fabs(action_log(m))<1e-8 && m->np==5376 && m->nvar==1536);
            destroy(m);
        }
        for(int plane=-1;plane<=2;++plane)
            YM_CHECK(ym_test_graph(mode,plane,plane<0?2:plane,1)==0);
    }
    for(int k=0;k<3;++k) {
        Model *m=build(6,8,8,-1,0,1<<k,-1,6.06,0,0);
        YM_CHECK(m!=NULL);
        move_stack(m,1);
        YM_CHECK(fabs(action_log(m)+2*6.06*m->L[k])<1e-8);
        destroy(m);
        YM_CHECK(ym_test_graph(0,-1,k,0)==0);
        YM_CHECK(ym_test_graph(0,-1,k,3)==0);
    }
    fprintf(stderr,"YM04 OK : cycles 4x6 et 3x8, piles et translation, jauge, champs, marginales, surrelaxation, bain.\n");
    return 0;
}
#undef YM_CHECK
#endif
