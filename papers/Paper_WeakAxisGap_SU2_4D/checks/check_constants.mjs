// Exact checks of the rational inequalities of the four-dimensional part.
// Run node check_constants.mjs with a recent Node version. No dependencies.
// Numerical inputs for the 3D square are assumptions from [Cert], Section 7.
const say = s => console.log(s)
function gcd(a,b){while(b) [a,b]=[b,a%b];return a<0n?-a:a}
function q(a,b=1){
  const n=BigInt(a), d=BigInt(b)
  if(d<=0n)throw Error('denominator')
  const g=gcd(n,d)
  return [n/g,d/g]
}
const mul=([a,b],[c,d])=>q(a*c,b*d)
const div=([a,b],[c,d])=>q(a*d,b*c)
const add=([a,b],[c,d])=>q(a*d+c*b,b*d)
const sub=([a,b],[c,d])=>q(a*d-c*b,b*d)
const pow=([a,b],n)=>q(a**BigInt(n),b**BigInt(n))
const check=([a,b],[c,d],label)=>{if(a*d>=b*c)throw Error(label)}
function expBounds(x){
  if(x[0]<0n)throw Error('negative argument')
  check(x,q(15),'argument')
  let term=q(1),sum=term
  for(let i=1;i<=60;i++){term=div(mul(term,x),q(i));sum=add(sum,term)}
  const rem=div(div(mul(term,x),q(61)),sub(q(1),div(x,q(62))))
  return [sum,add(sum,rem)]
}
const ceil9=([a,b])=>String((a*1000000000n+b-1n)/b)+'/10^9'
const t=q(1,820), tMax=q(1,750), ratio=div(tMax,q(4))
function cycle(k){
  // sum (j+1)^2 s^j over j>=1
  const s=pow(ratio,k)
  return div(mul(s,add(sub(q(4),mul(q(3),s)),pow(s,2))),pow(sub(q(1),s),3))
}
check(mul(q(3),cycle(4)),mul(q(47,1000),pow(tMax,4)),'squares')
check(cycle(6),mul(q(5),pow(ratio,6)),'hexagons')
const tail=add(mul(q(14),pow(q(17),7)),div(pow(q(17),8),sub(q(1),mul(q(17),t))))
const cost=add(q(47,1000),add(mul(mul(q(5),pow(q(6,4),6)),pow(t,2)),mul(div(tail,q(6)),pow(t,4))))
check(cost,q(52,1000),'activity')
say('activity per site divided by t^4 <= '+ceil9(cost))
const limit=q(14,1000)
check(q(135,10000),sub(limit,div(pow(limit,2),q(2))),'log threshold')
const rows=[
 [224,1500,null,null,null],
 [164,940,q(51892176,10000000000),q(525,100000),q(311,100)],
 [144,820,q(348112,100000000),q(350,100000),q(352,100)]
]
for(const [n,d,R,a,G] of rows){
  if(n%4||d<820)throw Error('input')
  let x=q(14)
  if(a){
    check(R,sub(a,pow(a,2)),'seed')
    check(a,q(1,180),'admissible range')
    check(mul(a,expBounds(add(G,q(210*72,100*71)))[1]),q(1),'lower bound G')
    x=add(q(315,100),mul(G,q(n,48)))
  }
  const alpha=add(div(q(24*n),expBounds(x)[0]),mul(q(192*52,1000),pow(q(n,d),4)))
  check(alpha,a?q(135,10000):q(1,100),'one-box test')
  say('n='+n+'  t=1/'+d+'  alpha <= '+ceil9(alpha))
}
// Optimisation of the same majorant before rounding its coefficient.
const limitLo=sub(limit,div(pow(limit,2),q(2)))
const limitHi=add(limitLo,div(pow(limit,3),q(3)))
function axisCost(n,d){
  const t=q(1,d)
  const tail=add(mul(q(14),pow(q(17),7)),div(pow(q(17),8),sub(q(1),mul(q(17),t))))
  const coeff=add(q(47,1000),add(mul(mul(q(5),pow(q(6,4),6)),pow(t,2)),mul(div(tail,q(6)),pow(t,4))))
  return mul(mul(q(192),coeff),pow(q(n,d),4))
}
for(const [G,left,best,d] of [[q(352,100),140,144,809],[q(311,100),164,164,918]]){
 for (const n of [left,left+4]){
   const y=mul(G,q(n,48))
   const [eLo,eHi]=expBounds(add(q(315,100),y))
   const aLo=div(q(24*n),eHi), aHi=div(q(24*n),eLo)
   if(n==left)check(mul(q(4),limitHi),mul(add(q(3),y),aLo),'rising')
   else check(mul(add(q(3),y),aHi),mul(q(4),limitLo),'falling')
   const low=add(aLo,axisCost(n,d-1))
   check(limitHi,low,'upper exclusion')
   if(n==best){
     const top=add(aHi,axisCost(n,d))
     check(top,limitLo,'success')
     say('n='+n+'  t=1/'+d+'  alpha <= '+ceil9(top))
   }else check(limitHi,add(aLo,axisCost(n,d)),'neighbour exclusion')
 }
}

// Second route: directed rounding in the recurrence of [Cert], Section 7.
// An integer x encodes x/D. powBounds brackets (x/D)^((k+1)/k).
const scale=10n**12n
function lastTrue(hi,predicate){
  let lo=0n
  if(!predicate(lo)||predicate(hi))throw Error('bisection bracket')
  while(hi-lo>1n){
    const mid=(lo+hi)/2n
    if(predicate(mid))lo=mid;else hi=mid
  }
  return lo
}
const square=x=>x*x
function inverseCeil(A,B){
  const m=lastTrue(scale/4n,y=>B*square(scale+y)<A*(scale*scale+y*y))
  return m+1n
}
function powBounds(x,k){
  const K=BigInt(k), rhs=x**(K+1n)
  const lo=lastTrue(3n*scale,y=>scale*y**K<=rhs)
  return [lo,lo+1n]
}
function iterateSeed(R,n,report,start=16){
  const J=(x,k)=>inverseCeil(square(powBounds(scale+x,k)[1]),scale*scale+square(powBounds(x,k)[0]))
  let x=inverseCeil(square(scale+R),scale*scale)
  for(let k=start;k<n;k++){
    x=powBounds(J(J(x,k),k),k)[1]
    if(x>scale/4n)throw Error('inadmissible')
    if(report)report(k+1,x)
  }
  return x
}
const rho224=iterateSeed(52140000000n,224)
if(rho224>30000000n)throw Error('tail radius')
const alimit=q(88,100000)
const layerSquared=(n,rho)=>mul(q((24*n)**2),pow(q(rho,scale),3))
check(layerSquared(224,rho224),pow(alimit,2),'second route')
say('R16<=0.05214   rho224<='+rho224+'/10^12   alpha(0)<0.00088')

// Scan the two directed-rounding recurrences at multiples of four.
function compareSeed(seed,start,N,d,designated) {
  const values=[[start,inverseCeil(square(scale+seed),scale*scale)]]
  iterateSeed(seed,224,(k,v)=>{if(k%4===0)values.push([k,v])},start)
  for(const [k,v] of values){
    const l2=layerSquared(k,v)
    for (const den of [d,d-1]){
      const cost=axisCost(k,den)
      if ((k===N || (N===156 && k===160))&&designated&&den===d){
        const margin=sub(limitLo,cost)
        check(q(0),margin,'positive')
        check(l2,pow(margin,2),'winner')
        say('R'+start+'<='+seed+'/10^12   n='+k+'  rho<='+v+'/10^12  passes t=1/'+den)
      } else {
        const margin=sub(limitHi,cost)
        if(margin[0]>0n)check(pow(margin,2),l2,'exclusion')
      }
    }
  }
  check(limitHi,mul(q(192*47,1000),pow(q(224,d),4)),'all larger sizes')
}
for(const [r16,r72,n,d] of [
  [47785900000n,3481120000n,140,793],
  [50352650000n,5035660000n,156,886],
  [52138332100n,5189217600n,160,894]
]){
  compareSeed(r16,16,n,d,false)
  compareSeed(r72,72,n,d,true)
}
say('OK')
