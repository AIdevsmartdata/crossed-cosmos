"""Symmetry-reduced storage for porte4.cpp. See compact.patch for trace.py."""
import numpy as np


def require(condition, label):
    if not condition:
        raise ValueError(label)


class Orbits:
    def __init__(self, path, nc, nf, labels, X, Y):
        self.nc, self.nf = nc, nf
        V = X*Y
        with (path.parent/'orbits').open() as f:
            nr, nd = map(int, f.readline().split())
            table = np.loadtxt(f, dtype=np.int64, ndmin=2)
        require(0 < nr <= nc and nd in (2*V,4*V), 'invalid orbit counts')
        require(table.shape==(nc,4), 'invalid orbit table')
        u, rep, d, row = table.T
        require(np.array_equal(np.sort(row),np.arange(nc)), 'missing row')
        require(u.min()==0 and u.max()==nr-1 and d.min()==0 and d.max()<nd, 'invalid group element')
        self.rows = np.empty(nr, np.int64)
        self.rows[u] = rep
        require(np.array_equal(self.rows[u],rep) and len(np.unique(rep))==nr, 'wrong representative')
        self.groups = [(row[d==g],u[d==g],g) for g in np.unique(d)]
        self.inv = np.fromfile(path.parent/'perm.bin',np.int32).reshape(nd,nf)
        require(np.array_equal(np.abs(self.inv[d,row]), rep+1), 'row action')
        require(np.array_equal(self.inv[0],np.arange(1,nf+1)), 'identity action')
        # Independent check of the induced label permutation and center path.
        site = np.arange(V)
        for g, perm in enumerate(self.inv):
            j = np.abs(perm)-1
            require(np.array_equal(np.sort(j),np.arange(nf)), 'non-bijective action')
            require(np.all(j[:nc]<nc), 'energy cutoff not invariant')
            cols = []
            for axis in range(3):
                x,y = site%X,site//X
                t = axis
                if g//V & 2:
                    require(X==Y, 'axis swap on a rectangle')
                    x,y = y,x
                    t = [1,0,2][axis]
                if g//V & 1:
                    x,y = 1-x-(t==0),1-y-(t==1)
                cols.extend(t*V + (x+g%X)%X + X*((y+g//X)%Y))
            require(np.array_equal(labels[:,cols],labels[j]), 'geometric action')
            tx, ty = g%X, (g//X)%Y
            pathcols = [V+i for i in range(1,tx+1)] + [tx+X*i for i in range(1,ty+1)]
            sign = labels[:,pathcols].sum(axis=1)%2
            require(np.array_equal(perm<0,sign!=0), 'center parity')
        require(path.stat().st_size==nr*nf*32,'compact size')
        self.data = np.memmap(path,mode='r',dtype=np.float64,shape=(nr,nf,2,2))
        self.nr = nr

    def __len__(self):
        return self.nc

    def expand(self, pair, nu, low, high):
        # The same action applies to W, W D W^t and its energy slices.
        c,r = pair
        a = np.empty((self.nc,high-low),dtype=np.float64)
        b = np.empty_like(a)
        for rows, reps, g in self.groups:
            perm = self.inv[g,low:high]
            idx = np.ix_(reps,np.abs(perm)-1)
            vals = c[idx]
            if nu:
                neg = (self.inv[g,rows,None]<0) ^ (perm[None,:]<0)
                np.negative(vals,out=vals,where=neg)
            a[rows,:] = vals
            b[rows,:] = r[idx]
        return a,b

    def moments(self, nu, d, lo, ops):
        # lo=0 for C2, lo=nc for C1. No group action is assumed to
        # preserve a panel. Only the entire energy range is invariant.
        safe, ok, dot, mul, plus, tr = (ops[k] for k in ('safe','ok','dot','mul','plus','tr'))
        n = self.nc
        pair = (self.data[:,:,nu,0],self.data[:,:,nu,1])
        direct = self.expand(pair,nu,0,n)
        a,b = direct
        for z in direct: safe(z)
        ok(np.all(b>=0) and np.all(np.abs(a-a.T)<=1.00000001*(b+b.T)+ops['pad']),'gate symmetry')
        gram = (np.zeros((self.nr,n)),np.zeros((self.nr,n)))
        width = max(512,min(8192,2200000//n))
        for l in range(lo,self.nf,width):
            h = min(self.nf,l+width)
            panel = self.expand(pair,nu,l,h)
            center, radius = pair[0][:,l:h],pair[1][:,l:h]
            ok(np.all(radius>=0),'negative radius')
            weighted = mul((center,radius),(d[0][None,l:h],d[1][None,l:h]))
            gram = plus(gram,dot(weighted,tr(panel)))
        full = self.expand(gram,nu,0,n)
        a,b = full
        ok(np.all(np.abs(a-a.T)<=1.00000001*(b+b.T)+ops['pad']),'Gram symmetry')
        return direct,full
