# choose contexts per neuron: strongest first, 1 per window, 3 per document, no repeated final 4-gram
from common import *
W,D=tokens()
def ctx(net):
    z=np.load(f'top_{net}.npz'); P=z['p']; V=z['v']; out=[]
    for j in range(P.shape[1]):
        sw=set();sd={};sg=set();c=[]
        for q in P[:,j]:
            w,t=divmod(int(q),SEQ); g=tuple(W[w,t-3:t+1]); d=D[w]
            if w in sw or sd.get(d,0)>=3 or g in sg: continue
            sw.add(w);sd[d]=sd.get(d,0)+1;sg.add(g);c.append(int(q))
            if len(c)==KCTX: break
        out.append(c)
    return out
if __name__=='__main__':
    import pickle
    C={n:ctx(n) for n in('orig','ws1')}; pickle.dump(C,open('ctx.pkl','wb'))
    u=np.unique(np.concatenate([np.array(c,dtype=np.int64) for n in C for c in C[n]])); np.save('union.npy',u)
    print({n:(sum(len(c)==KCTX for c in C[n]),min(map(len,C[n]))) for n in C},'union',len(u))
