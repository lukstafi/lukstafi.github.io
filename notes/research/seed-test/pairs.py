from common import *
import pickle,sys
from scipy.sparse import csr_matrix
src,dst=sys.argv[1:3]; rng=np.random.default_rng(7); W,D=tokens()
S=[s for n in pickle.load(open(f'senses_{src}.pkl','rb')) for s in n]; ns=len(S); nid=np.array([s['n'] for s in S]); cen=np.array([s['cen'] for s in S]); size=np.array([len(s['pos']) for s in S])
P=np.load(f'top_{dst}.npz')['p']; N=P.shape[1]
B=csr_matrix((np.ones(P.size,np.float32),(P.ravel(),np.tile(np.arange(N),P.shape[0]))),shape=(NSEQ*SEQ,N))
A=csr_matrix((np.concatenate([np.full(k,1/k,np.float32) for k in size]),(np.repeat(np.arange(ns),size),np.concatenate([s['pos'] for s in S]))),shape=(ns,NSEQ*SEQ))
c=np.asarray((A@B).todense())                       # share of sense s that lies in neuron j's strong band in dst
rel=cen@cen.T
ws=[{w for w,k in s['words'].most_common(5) if w} for s in S]
wd=[np.unique(s['pos']//SEQ) for s in S]
first={}; pr=[]
for i,n in enumerate(nid): first.setdefault(n,[]).append(i)
for n,l in first.items():
    if len(l)>=2: pr.append((l[0],l[1]))           # the two largest senses
pr=np.array(pr); r=rel[pr[:,0],pr[:,1]]; share=np.array([len(ws[a]&ws[b])>0 for a,b in pr])
def boot(x,k=2000): x=np.asarray(x,float); return np.percentile(x[rng.integers(0,len(x),(k,len(x)))].mean(1),[2.5,97.5]) if len(x) else [np.nan]*2
print(f'== {src} -> {dst}: {len(pr)} neurons with 2+ senses')
edges=[-1,.1,.25,1]; names=['unrelated <.10','middle .10-.25','related >.25']
for th in(.3,.2,.5):
    K=c>=th; one=K.any(1); print(f'threshold {th}: a sense is carried by some neuron {one.mean():.3f}; neurons per sense {K.sum(1).mean():.2f}')
    rec=(K[pr[:,0]]&K[pr[:,1]]).any(1)
    # matched control: keep A, replace B by a sense of another neuron with the same relatedness (nearest 200 -> draw 40), same shared-word status, carried or not alike
    ctl=np.zeros(len(pr)); ok=np.zeros(len(pr),bool)
    for q,(a,b) in enumerate(pr):
        cand=np.where((nid!=nid[a])&(one==one[b]))[0]; d=np.abs(rel[a,cand]-r[q]); cand=cand[np.argsort(d)[:200]]; d=np.abs(rel[a,cand]-r[q])
        cand=cand[d<.03]; cand=np.array([x for x in cand if (len(ws[a]&ws[x])>0)==share[q]],int)
        if len(cand)<5: continue
        ok[q]=True; ctl[q]=(K[a]&K[cand]).any(1).mean()
    for lo,hi,nm in zip(edges,edges[1:],names):
        for lab,sel in (('',True),(' no shared word',~share)) if th==.3 else (('',True),):
            m=ok&(r>=lo)&(r<hi)&sel; x=rec[m]; y=ctl[m]; ci=boot(x-y)
            print(f'  {nm+lab:32s} n={m.sum():4d} recur {x.mean():.3f}  matched control {y.mean():.3f}  difference {x.mean()-y.mean():+.3f} [{ci[0]:+.3f},{ci[1]:+.3f}]')
    both=one[pr[:,0]]&one[pr[:,1]]
    if th==.3:
        print('  given both senses exist in dst: ',' '.join(f'{nm}: {rec[both&(r>=lo)&(r<hi)].mean():.3f} (n={(both&(r>=lo)&(r<hi)).sum()})' for lo,hi,nm in zip(edges,edges[1:],names)))
        np.savez(f'res_{src}_{dst}.npz',pr=pr,r=r,rec=rec,ctl=ctl,ok=ok,share=share)
        from tokenizers import Tokenizer
        if dst=='ws1':
            for t,m in(('RECUR, unrelated',rec&(r<.1)&~share),('SCATTER, unrelated',both&~rec&(r<.1)&~share),('RECUR, related',rec&(r>.25)&~share)):
                w=np.where(m)[0]; print('  --',t,len(w))
                for q in rng.choice(w,min(9,len(w)),replace=False): a,b=pr[q]; print('    ',nid[a],round(float(r[q]),2),' '.join(list(dict(S[a]['words'].most_common(6)))),' || ',' '.join(list(dict(S[b]['words'].most_common(6)))))
