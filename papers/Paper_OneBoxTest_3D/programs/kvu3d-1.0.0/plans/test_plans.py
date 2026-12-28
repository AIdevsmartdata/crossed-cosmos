"""Run from the kvu3d folder with python3 plans/test_plans.py"""
import json
import math
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch
import numpy as np
HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE))
import plan,commands,budget,analyse,scale,sectors,fixed

def mock(run,out,info,ratios):
    for j in info['jobs']:
        i,key,q = j['j'],j['id'],j['Q']
        cfg = run['jobs'][key]
        r,m = cfg['R'],cfg['S']//cfg['m']
        count = cfg['T'] + cfg['S']
        full = math.ceil(count/(cfg['local']+1))
        meta = dict(Q=q,R=r,M=m,C=3,sha256_plan=j['sha256'],graine=cfg['seed'],
                    locaux=cfg['local'],pas_complets=full,pas_locaux=count-full,
                    maj_liens=cfg['updates'],liens_locaux=j.get('local_links',0),
                    arguments='--therm {T} --pas {S} --mesure {m} --nor {k} --depart mixte'.format(**cfg))
        legacy = cfg.get('spec')=='1.1'
        if legacy or cfg.get('spec')=='1.2':
            for label in ('locaux','liens_locaux','pas_complets','pas_locaux','maj_liens'):
                del meta[label]
        if 'b_sha256' in cfg and not legacy:
            meta['sha256_pont'] = cfg['b_sha256']
            meta['arguments']+=f' --pont {key}.b'
        if cfg.get('series'):
            meta['arguments']+=' --series'
        x = np.zeros((q,r,2,2,3),'<f8')
        if j['dk'][2]:
            x[...,2] = ratios[i]/j['dk'][2]
        x.tofile(out/(key+'.out.repl.f64'))
        if cfg.get('series'):
            np.repeat(x[:,:,0,0,None,:],m,axis=2).astype('<f4').tofile(out/(key+'.out.series.f32'))
        rows = [f'# {k} = {v}' for k,v in meta.items()]
        for idx,t in enumerate(j['t']):
            krow = np.asarray(j['k0'])+t*np.asarray(j['dk'])
            rows.extend([f'point {idx}','couplages '+' '.join(map(str,krow))])
            # Here each replica has exactly the same observations.
            raw = ' '.join(map(str,x[idx,0,0,0]))
            for prefix in ('','moitie0_','moitie1_','froid_','chaud_'):
                rows.extend([prefix+'brut '+raw,prefix+'integre '+raw,
                             prefix+'err_brut 0 0 0',prefix+'err_integre 0 0 0'])
                if not prefix:
                    rows.extend(['covariance']+['0 0 0 0 0 0']*6)
        (out/(key+'.out')).write_text('\n'.join(rows)+'\n')
        if info['method']=='gauss':
            continue
        if run['phase']=='main' and not legacy:
            v = np.ones((q,r,2,2),'<f8')/2
            v[0,:,:,0]=0
            v[-1,:,:,1]=0
            v.tofile(out/(key+'.out.pont.f64'))
        else:
            d = np.diff(j['t'])*ratios[i]
            v = np.zeros((q,r,m,2),'<f4')
            v[:-1,:,:,1] = d[:,None,None]
            v[1:,:,:,0] = -d[:,None,None]
            v.tofile(out/(key+'.out.voisins.f32'))

class Plans(unittest.TestCase):
    def setUp(self):
        t = tempfile.TemporaryDirectory(dir=HERE)
        self.addCleanup(t.cleanup)
        base = Path(t.name)
        self.p,self.a,self.m = (base/name for name in ('p','pilot','main'))

    def test_table(self):
        for n in (4,6,8):
            b = scale.beta(n,1.93)
            self.assertAlmostEqual(scale.size_at(n,b),1.93)
            info = plan.generate(self.p/str(n),n,b)
            for job in info['jobs']:
                t = np.array(job['t'])
                self.assertEqual(job['N'],budget.links(n)[job['j']])
                self.assertTrue((np.diff(t)>0).all())
                self.assertEqual((t[0],t[-1]),(0,1))
                self.assertAlmostEqual(sum(job['weights']),1.)
                lines = (self.p/str(n)/(job['id']+'.plan')).read_text().splitlines()
                self.assertEqual(lines[0],'kvu3d-plan 1')
                self.assertEqual(lines.index('points'),6+sum(job['meta']['counts']))
                K = np.array([line.split() for line in lines[-len(t):]],float)
                np.testing.assert_array_equal(K,np.array(job['k0'])+t[:,None]*job['dk'])
        seeds = [plan.seed(n,b,p,h,i) for n in (4,6) for b in (6.06,6.1)
                 for p in plan.PHASES for h in (0,1) for i in range(11)]
        self.assertEqual(len(seeds),len(set(seeds)))
        self.assertLess(max(seeds),2**64)

    def test_temporal(self):
        info = plan.generate(self.p,4,6.06,only=['s0','F'],temporal=True)
        a,b = info['jobs']
        self.assertEqual(b['local_links'],768)
        self.assertEqual(len(set((self.p/'F.plan').read_text().split('locaux 768')[1].split())),768)
        run = commands.prepare(self.p,self.a,'kvu3d',steps=16384,locals3=(2,0,4))
        for item,local,small in [(a,2,32),(b,4,768)]:
            full = math.ceil(17408/(local+1))
            cost = 32*item['Q']*2*(item['N']*full+(17408-full)*small)
            self.assertEqual(run['jobs'][item['id']]['updates'],cost)

    def test_native_header(self):
        info = plan.generate(self.p,4,6.06,only=['F'],temporal=True)
        run = commands.prepare(self.p,self.a,'kvu3d',steps=16,locals3=(0,0,8))
        mock(run,self.a,info,np.zeros(11))
        f = self.a/'F.out'
        original = f.read_text()
        self.assertTrue(analyse.analyse(self.p,self.a)['ok'])
        for token in ('# Q = ', '# pas_locaux = ', '# maj_liens = ', '# locaux = ',
                      '# liens_locaux = ', '--therm ', '--depart ', '--nor '):
            f.write_text(original.replace(token,token+'9'))
            with self.assertRaises(ValueError,msg=token):
                analyse.analyse(self.p,self.a)

    def test_two_plaquettes(self):
        # q,u independent and Haar before weighting, action a q·e + K q·u.
        # Integrating u first gives Z=J(a)J(K). Integrating q first gives
        # the density of u proportional to J(|ae+Ku|). Quadrature on S³.
        theta = np.pi*np.arange(1,129)/129
        w = 2*np.sin(theta)**2/129
        x = np.cos(theta)
        def J(z):
            return np.exp(np.asarray(z)[...,None]*x)@w
        K = np.linspace(6.06,-6.06,17)
        a = 3.17
        density = J(np.sqrt(a*a+K[:,None]**2+2*a*K[:,None]*x))
        Z = density@w
        truth = np.log(J(a)*J(K))
        np.testing.assert_allclose(np.log(Z),truth,atol=2e-14)
        delta = np.diff(np.log(density),axis=0)
        offsets = np.diff(truth)+1
        g = 1/(1+np.exp(offsets[:,None]-delta))
        u = np.zeros((len(K),4,2,2))
        u[:-1,:,:,1] = (((density[:-1]*g)@w)/Z[:-1])[:,None,None]
        u[1:,:,:,0] = (((density[1:]*(1-g))@w)/Z[1:])[:,None,None]
        d = fixed.estimate(u,offsets)
        np.testing.assert_allclose(d['edge_values'],np.diff(truth),atol=5e-14,rtol=0.)
        self.assertAlmostEqual(d['value'],0.,places=13)
        self.assertTrue(d['ok'])

    def test_gauss(self):
        for B in (0.,.6,4.,42.):
            t,w,k = plan.mesh(4,1,False,B,'gauss')
            self.assertLess(k['quadrature_bound'],1e-7)
            self.assertAlmostEqual(w.sum(),1.)
            # Z(t)=2 cosh(B(t−0.2)).
            ans = w@(B*np.tanh(B*(t-.2)))
            self.assertLess(abs(ans-math.log(math.cosh(.8*B)/math.cosh(.2*B))),1e-7)
        info = plan.generate(self.p,4,0.,'gauss')
        run = commands.prepare(self.p,self.a,'kvu3d')
        mock(run,self.a,info,np.zeros(11))
        d = analyse.analyse(self.p,self.a)
        self.assertTrue(d['ok'])
        self.assertEqual(d['tests']['phi']['value'],0.)
        self.assertEqual(d['tests']['alpha']['value'],0.)

    def test_budget(self):
        v = np.array([3.,4.])
        for g,targets,u in [(np.eye(2),(1,1),[3,4]),(np.eye(2),(2,.5),[.75,16]),
                            (np.array([[2,1],[0,0]]),(1,1),np.array([2*math.sqrt(3),2])*(2*math.sqrt(3)+2))]:
            np.testing.assert_allclose(budget.optimal(v,g,targets),u,rtol=1e-11)
        a = budget.allocation(np.arange(1.,12.),np.zeros(11),np.ones(11),.0015)
        self.assertTrue(np.all(np.array(a['se'])<=a['targets']))
        self.assertTrue(np.all(np.array(a['R'])%4==0))

    def test_chain(self, spec='1.4'):
        # Independent of the table. Each ratio is exactly constant here.
        y = np.array([-.11,-.11,-.11,-.11,-.24,-.24,-.24,-.14,-.14,-.14,.27])
        info = plan.generate(self.p,4,5.)
        with patch.dict(budget.PILOT,R=6,S=4):
            run = commands.prepare(self.p,self.a,'kvu3d',spec=spec,series=spec=='1.1')
        mock(run,self.a,info,y)
        d = analyse.analyse(self.p,self.a)
        self.assertEqual(d['alarms'],['eq8_001','eq8_010'])
        y[7:] = [-.03,-.03,-.03,.95]
        mock(run,self.a,info,y)
        d = analyse.analyse(self.p,self.a)
        self.assertTrue(d['ok'],d['alarms'])
        ref = sectors.evaluate(y,np.zeros(11))
        np.testing.assert_allclose(d['sectors']['values'],ref['values'],atol=2e-7)
        report = self.a/'pilot.json'
        report.write_text(json.dumps(d,allow_nan=False))
        a = budget.reprice(d,.0015,.001)
        a.update(manifest=d['manifest'],pilot_sha256=commands.digest(report))
        alloc = self.a/'alloc.json'
        alloc.write_text(json.dumps(a))
        with self.assertRaises(ValueError):
            commands.prepare(self.p,self.m,'kvu3d','main',0,alloc,report,cap=1)
        self.assertFalse(self.m.exists())
        main = commands.prepare(self.p,self.m,'kvu3d','main',0,alloc,report,cap=1e15,spec=spec)
        self.assertEqual(main['total'],a['total'])
        mock(main,self.m,info,y)
        b = analyse.analyse(self.p,self.m)
        self.assertTrue(b['ok'],b['alarms'])
        np.testing.assert_allclose(b['sectors']['values'],d['sectors']['values'],atol=2e-13)
        if spec=='1.1':
            for folder,rec in [(self.a,run),(self.m,main)]:
                shell = (folder/'run.sh').read_text()
                self.assertNotIn('--pont',shell)
                self.assertEqual(shell.count('--voisins'),11)
                self.assertEqual(commands.binary_bytes(info,rec),sum(f.stat().st_size for f in folder.glob('*.out.*')))
            self.assertIn('series_max_abs_error',d['paths']['F']['verified'])
            self.assertFalse((self.m/'F.out.pont.f64').exists())
            return
        f = self.m/'s0.out'
        original = f.read_text()
        f.write_text(original.replace(main['jobs']['s0']['b_sha256'],'0'*64))
        with self.assertRaisesRegex(ValueError,'décalages'):
            analyse.analyse(self.p,self.m)
        f.write_text(original)
        for file in (self.m/'F.b',self.m/'s0.out.pont.f64',self.m/'c0.out',self.p/'s1.plan'):
            old = file.read_bytes()
            file.write_bytes(b'wrong file')
            with self.assertRaises(ValueError):
                analyse.analyse(self.p,self.m)
            file.write_bytes(old)
        file = self.a/'s0.out'
        file.write_text(file.read_text().replace(str(run['jobs']['s0']['seed']),'17'))
        with self.assertRaises(ValueError):
            analyse.analyse(self.p,self.a)

    def test_legacy_chain(self):
        self.test_chain(spec='1.1')

    def test_native_12_chain(self):
        self.test_chain(spec='1.2')
        f=self.m/'s0.out'
        s=''.join(row for row in f.read_text().splitlines(keepends=True)
                  if not row.startswith('# sha256_pont'))
        f.write_text(s)
        self.assertTrue(analyse.analyse(self.p,self.m)['ok'])
        f.write_text(s.replace('--pont s0.b','--pont s1.b'))
        with self.assertRaisesRegex(ValueError,'décalages'):
            analyse.analyse(self.p,self.m)

    def test_bad_series_and_cross_covariance(self):
        info=plan.generate(self.p,4,6.06,only=['s0'])
        run=commands.prepare(self.p,self.a,'kvu3d',spec='1.1',steps=4,series=True)
        mock(run,self.a,info,np.zeros(11))
        f=self.a/'s0.out'
        text=f.read_text()
        for old,new in (('point 1\n','point 2\n'),('couplages 6.06','couplages 6.07'),
                        ('covariance\n0 0 0 0','covariance\n0 0 0 1')):
            f.write_text(text.replace(old,new,1))
            with self.assertRaises(ValueError,msg=old):
                analyse.analyse(self.p,self.a)
        f.write_text(text)
        series=self.a/'s0.out.series.f32'
        with series.open('r+b') as g:
            g.write(np.array([1.],dtype='<f4').tobytes())
        with self.assertRaisesRegex(ValueError,'série incompatible'):
            analyse.analyse(self.p,self.a)

    def test_local_rejections(self):
        plan.generate(self.p,4,0.,only=['s0'])
        for spec in ['1.1','1.4']:
            with self.assertRaisesRegex(ValueError,'loca'):
                commands.prepare(self.p,self.a,'kvu3d',spec=spec,locals3=(1,0,0))
        plan.generate(self.m,4,6.06,only=['F'],temporal=True)
        with self.assertRaisesRegex(ValueError,'locaux'):
            commands.prepare(self.m,self.a,'kvu3d',spec='1.1')

if __name__=='__main__':
    unittest.main()
