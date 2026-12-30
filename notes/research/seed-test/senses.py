from common import *
import pickle,sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from scipy.cluster.hierarchy import linkage,fcluster
from tokenizers import Tokenizer
TH=0.15; MINC=12      # fixed on the original network
def one(a):
    x,=a; s=1-x@x.T; iu=np.triu_indices(len(x),1); l=fcluster(linkage(np.clip(s[iu],0,2),'average'),1-TH,'distance')
    return [np.where(l==k)[0] for k,n in Counter(l).most_common() if n>=MINC]
if __name__=='__main__':
    T=Tokenizer.from_file('dl/orig/tokenizer.json'); W,D=tokens(); F=W.reshape(-1)
    u=np.load('union.npy');X=np.load('ref.npz')['X'];C=pickle.load(open('ctx.pkl','rb'))
    for net in('orig','ws1'):
        idx=[np.searchsorted(u,c) for c in C[net]]
        with ProcessPoolExecutor(6) as e: L=list(e.map(one,((X[i],) for i in idx),chunksize=32))
        out=[]
        for j,(c,ls) in enumerate(zip(C[net],L)):
            c=np.array(c); S=[]
            for m in ls:
                x=X[idx[j][m]].mean(0); w=Counter(T.decode([int(t)]).strip().lower() for t in F[c[m]])
                S.append(dict(n=j,pos=c[m],cen=x/np.linalg.norm(x),words=w))
            out.append(S)
        pickle.dump(out,open(f'senses_{net}.pkl','wb')); k=Counter(min(len(s),5) for s in out); print(net,'neurons by number of senses (5=5+):',sorted(k.items()))
        if net=='orig':
            rng=np.random.default_rng(3); two=[s for s in out if len(s)>=2]
            for s in [two[i] for i in rng.choice(len(two),22,replace=False)]:
                print(s[0]['n'],round(float(s[0]['cen']@s[1]['cen']),2),' || '.join(f"{len(q['pos'])}: "+' '.join(repr(w)[1:-1] for w,_ in q['words'].most_common(6)) for q in s[:3]))
