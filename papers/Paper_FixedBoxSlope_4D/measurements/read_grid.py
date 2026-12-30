"""Replay grid estimates with python3 -I read_grid.py FILE N."""
import sys, math, collections
f, N = sys.argv[1], int(sys.argv[2]); P = collections.defaultdict(lambda: [0., 0.])
for l in open(f):
    t = l.split()
    if len(t) < 9: continue
    w = 1/float(t[6])**2; k = (int(t[0]), round(float(t[4]), 4)); P[k][0] += w*float(t[5]); P[k][1] += w
v = []
for b in sorted({b for (L, b) in P if (3*N//4, b) in P and (N, b) in P}):
    a, c = P[(3*N//4, b)], P[(N, b)]; v.append((b, 4*a[0]/a[1]-3*c[0]/c[1], math.sqrt(16/a[1]+9/c[1])))
if len(v) < 2: print('pas assez de points :', len(v)); sys.exit()
print(f'N = {N}\n  bouton     G\'            G              G\'/min(G,1)')
# G = somme de poids fixes c_i fois G'_i : variance = somme des (c_i e_i)^2 (deux trapezes voisins partagent un point)
b0, d0, e0 = v[0]; d1 = v[1][1]; r = math.log(d1/d0)/(v[1][0]-b0) if d0 > 0 and d1 > d0 else 10.
for i, (b, d, e) in enumerate(v):
    c = [0.]*len(v); c[0] = 1/r
    for k in range(1, i+1): h = (v[k][0]-v[k-1][0])/2; c[k-1] += h; c[k] += h
    G = sum(x*y[1] for x, y in zip(c, v)); s0 = .5*max(d0, 0)/r  # moitie de la queue estimee, comptee comme incertitude systematique
    E = math.sqrt(sum((x*y[2])**2 for x, y in zip(c, v)) + s0**2)
    print(f'  {b:6.3f}  {d:8.2f} ({e:5.2f})  {G:7.3f} ({E:.3f})   ' + (f'{d/min(G,1):6.1f}' if G > 2*E else '     -'))
