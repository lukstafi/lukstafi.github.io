from common import *
import pickle
from sklearn.linear_model import LogisticRegression
W,D=tokens(); F=W.reshape(-1); S=[s for n in pickle.load(open('senses_orig.pkl','rb')) for s in n]
V=int(W.max())+1; inwin=np.zeros((V,NSEQ),bool); inwin[W.ravel(),np.repeat(np.arange(NSEQ),SEQ)]=True
def wins(s):   # windows that contain one of the sense's five commonest tokens
    t,k=np.unique(F[s['pos']],return_counts=True); return inwin[t[np.argsort(-k)[:5]]].any(0)
z={d:np.load(f'res_orig_{d}.npz') for d in('ws1','ds1')}; pr=z['ws1']['pr']; r=z['ws1']['r']
lift=[]
for a,b in pr:
    A,B=wins(S[a]),wins(S[b]); lift.append(np.log((( A&B).mean()+1e-4)/(A.mean()*B.mean()+1e-4)))
lift=np.array(lift); print('correlation of relatedness and co-occurrence',np.corrcoef(r,lift)[0,1].round(3))
rng=np.random.default_rng(0); zs=lambda x:(x-x.mean())/x.std(); X=np.c_[zs(r),zs(lift)]
for d in z:
    y=z[d]['rec']; f=lambda i:LogisticRegression(C=1e4).fit(X[i],y[i]).coef_[0]
    B=np.array([f(rng.integers(0,len(y),len(y))) for _ in range(400)]); c=f(np.arange(len(y))); q=np.percentile(B,[2.5,97.5],axis=0)
    print(d,'log-odds per s.d.: relatedness %.2f [%.2f,%.2f]  co-occurrence %.2f [%.2f,%.2f]'%(c[0],q[0,0],q[1,0],c[1],q[0,1],q[1,1]),'recurring',int(y.sum()),'of',len(y))
    for nm,m in(('low co-occurrence',lift<np.median(lift)),('high co-occurrence',lift>=np.median(lift))):
        print('   ',nm,' '.join(f'{n}: {y[m&(r>=lo)&(r<hi)].mean():.3f} (n={(m&(r>=lo)&(r<hi)).sum()})' for lo,hi,n in((-1,.1,'unrelated'),(.1,.25,'middle'),(.25,1,'related'))))
a,b=z['ws1']['rec'].astype(float),z['ds1']['rec'].astype(float)
for nm,m in(('all',r>-1),('related',r>.25)):
    x=(b-a)[m]; ci=np.percentile(x[rng.integers(0,len(x),(4000,len(x)))].mean(1),[2.5,97.5]); print(nm,'new order minus new start: %.3f [%.3f,%.3f]'%(x.mean(),*ci),'rates',a[m].mean().round(3),b[m].mean().round(3))
m=(r<.1)
for d in z:
    print('unrelated recurring in',d)
    for q in np.where(m&z[d]['rec'])[0]: print('  ',S[pr[q][0]]['n'],round(float(r[q]),2),' '.join(list(dict(S[pr[q][0]]['words'].most_common(6)))),' || ',' '.join(list(dict(S[pr[q][1]]['words'].most_common(6)))))
