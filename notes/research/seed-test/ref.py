# relatedness is measured in ws2, a network that is not being tested
from common import *
u=np.load('union.npy'); rng=np.random.default_rng(1); r=np.sort(rng.choice(NSEQ,4000,replace=False))*SEQ+rng.integers(SKIP,SEQ,4000)
allp=np.concatenate([u,r]); order=np.argsort(allp); sp=allp[order]; H=np.empty((len(sp),768),np.float32)
for s,a,h in run('ws2',256):
    lo,hi=np.searchsorted(sp,[s*SEQ,(s+256)*SEQ])
    if hi>lo:
        q=torch.tensor(sp[lo:hi]-s*SEQ,device=DEV); H[lo:hi]=h.reshape(-1,768)[q].cpu().numpy()
X=np.empty_like(H); X[order]=H; R=X[len(u):]; mu,sd=R.mean(0),R.std(0)+1e-6
f=lambda A:(lambda Z:Z/np.linalg.norm(Z,axis=1,keepdims=True))((A-mu)/sd)
np.savez('ref.npz',X=f(X[:len(u)]).astype(np.float32),R=f(R).astype(np.float32),rp=r); print('done',X.shape)
