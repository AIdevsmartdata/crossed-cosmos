/* a=b=2 cylinder, torus 2x2, Theta=0; heat bath; K=(beta*sum<ReV> - Var J)/16 */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
typedef struct{double a,b,c,d;}Q;
static unsigned long long S=88172645463325252ULL;
static double U(void){S^=S<<13;S^=S>>7;S^=S<<17;return ((S>>11)+0.5)/9007199254740992.0;}
static Q M(Q x,Q y){Q r={x.a*y.a-x.b*y.b-x.c*y.c-x.d*y.d,x.a*y.b+x.b*y.a+x.c*y.d-x.d*y.c,x.a*y.c-x.b*y.d+x.c*y.a+x.d*y.b,x.a*y.d+x.b*y.c-x.c*y.b+x.d*y.a};return r;}
static Q C(Q x){x.b=-x.b;x.c=-x.c;x.d=-x.d;return x;}
static void add(Q*s,Q v){s->a+=v.a;s->b+=v.b;s->c+=v.c;s->d+=v.d;}
/* sample x with weight exp(beta Re(x stap^dag)) i.e. exp(beta x.stap) */
static Q hb(Q st,double beta){double k=sqrt(st.a*st.a+st.b*st.b+st.c*st.c+st.d*st.d),al=beta*k,a0;
 if(al<2){do{double u=U();a0=log(exp(-al)+u*(exp(al)-exp(-al)))/al;}while(U()>sqrt(1-a0*a0));}
 else{double d;do{double r1=U(),r2=U(),r3=U(),c=cos(2*M_PI*r2);d=-(log(r1)+c*c*log(r3))/al;}while(({double q=U();q*q;})>1-d/2);a0=1-d;}
 double z=2*U()-1,ph=2*M_PI*U(),rr=sqrt(1-a0*a0),s=sqrt(1-z*z);Q y={a0,rr*s*cos(ph),rr*s*sin(ph),rr*z};
 Q n={st.a/k,st.b/k,st.c/k,st.d/k};return M(y,n);}
static Q x[4][4],W[2][4];
static int nb(int s,int mu){return s^(1<<mu);} /* period 2: forward=backward neighbour */
int main(void){double betas[]={1,2,4};
 for(int ib=0;ib<3;ib++){double beta=betas[ib];Q one={1,0,0,0};
  for(int i=0;i<4;i++)for(int s=0;s<4;s++)x[i][s]=one;for(int m=0;m<2;m++)for(int s=0;s<4;s++)W[m][s]=one;
  double sr=0,sj2[3]={0};long n=0,nbk=0;double blk[64],bs=0,bj=0;long bn=0,sw=0;clock_t t0=clock();
  while(1){
   for(int s=0;s<4;s++)for(int i=0;i<4;i++){Q st={0,0,0,0};
    add(&st,x[(i+1)%4][s]);add(&st,x[(i+3)%4][s]);
    for(int m=0;m<2;m++){int t=nb(s,m);
     /* Re(x_s x_t^-1 W_s^-1): staple W_s x_t */ add(&st,M(W[m][s],x[i][t]));
     /* Re(x_t x_s^-1 W_t^-1): staple W_t^-1 x_t */ add(&st,M(C(W[m][t]),x[i][t]));}
    x[i][s]=hb(st,beta);}
   for(int s=0;s<4;s++)for(int m=0;m<2;m++){Q st={0,0,0,0};int t=nb(s,m),o=1-m;
    for(int i=0;i<4;i++)add(&st,M(x[i][s],C(x[i][t])));
    /* 23 plaquettes: Re(W2(p) W3(p+2) W2(p+3)^-1 W3(p)^-1) over p containing W_m(s) */
    for(int p=0;p<4;p++){Q w2=W[0][p],w3=W[1][nb(p,0)],w2b=W[0][nb(p,1)],w3b=W[1][p];
     /* cyclic rotate to start at the link, orientation as link */
     if(m==0&&s==p) add(&st,C(M(M(w3,C(w2b)),C(w3b))));
     if(m==1&&s==nb(p,0)) add(&st,C(M(M(C(w2b),C(w3b)),w2)));
     if(m==0&&s==nb(p,1)) add(&st,M(M(C(w3b),w2),w3));
     if(m==1&&s==p) add(&st,M(M(w2,w3),C(w2b)));}
    (void)o; W[m][s]=hb(st,beta);}
   if(++sw<500)continue;
   double r=0,J[3]={0};
   for(int s=0;s<4;s++)for(int i=0;i<4;i++){Q V=M(C(x[(i+1)%4][s]),x[i][s]);r+=V.a;J[0]+=V.b;J[1]+=V.c;J[2]+=V.d;}
   double j2=(J[0]*J[0]+J[1]*J[1]+J[2]*J[2])/3*beta*beta;
   bs+=beta*r;bj+=j2;bn++;
   if(bn==2000){blk[nbk++]=(bs-bj)/bn/16;sr+=bs/bn;bs=bj=0;bn=0;
     if(nbk==64||(double)(clock()-t0)/CLOCKS_PER_SEC>2.4)break;}
  }
  double m=0,v=0;for(int k=0;k<nbk;k++)m+=blk[k];m/=nbk;for(int k=0;k<nbk;k++)v+=(blk[k]-m)*(blk[k]-m);
  double e=sqrt(7*beta/(7*beta+6)),B=beta*e-beta*e*e/(24*beta+3);
  printf("beta %g K=%.4f +- %.4f  B=%.4f  meanReV=%.4f e=%.4f blocks %ld\n",beta,m,sqrt(v/nbk/(nbk-1)),B,sr/nbk/16/beta,e,nbk);
 }return 0;}
