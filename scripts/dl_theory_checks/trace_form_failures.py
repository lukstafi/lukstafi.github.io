"""Two cases where the trace form kappa = 1 / tr (K + delta)^{-1} fails at zero ridge.
For Appendix B.3 of notes/research/deep-learning-theory-dossier.md. Both cases were found by the
independent reviewer of that appendix and are reproduced here.

(a) Per-sample scale variation: rows of Gaussian features multiplied by random positive factors.
(b) Barely more parameters than samples: isotropic Gaussian features with p = n + 1.

Needs numpy only. Run from the repository root:

    uv run --with numpy python scripts/dl_theory_checks/trace_form_failures.py
"""
import numpy as np
def kappa_pop(lam,n,delta=0.0):
    lo,hi=1e-300,lam.sum()+delta+1
    for _ in range(400):
        mid=np.sqrt(lo*hi)
        if (lam/(lam+mid)).sum()+delta/mid-n>0: lo=mid
        else: hi=mid
    return np.sqrt(lo*hi)
rng=np.random.default_rng(0); n=300
# (a) per-sample scale variation, power-law spectrum, p >> n
p=3000; lam=np.arange(1,p+1.)**-1.5
for delta in (0.0,3.0):
    out=[]
    for seed in range(4):
        rng=np.random.default_rng(seed)
        s=np.exp(0.8*rng.standard_normal(n)); s/=np.sqrt(np.mean(s**2))
        Z=s[:,None]*rng.standard_normal((n,p)); K=(Z*lam)@Z.T
        A=np.linalg.inv(K+delta*np.eye(n)); khat=1/np.trace(A)
        i=99; Lhat=lam[i]*Z[:,i]@A@Z[:,i]
        out.append((khat, Lhat))
    k=kappa_pop(lam,n,delta); o=np.array(out)
    print(f'row-scaled delta={delta}: kappa_pop={k:.3e} kappa_hat/kappa={o[:,0].mean()/k:.3f}  L_100 measured={o[:,1].mean():.3f} predicted={lam[99]/(lam[99]+k):.3f}')
# (b) p close to n, isotropic
p=301; lam=np.ones(p); k=kappa_pop(lam,n)
vals=[]
for seed in range(10):
    rng=np.random.default_rng(seed); Z=rng.standard_normal((n,p)); K=Z@Z.T
    mu=np.linalg.eigvalsh(K); vals.append((1/np.sum(1/mu), mu[0]/n))
v=np.array(vals); print(f'p=301 isotropic: kappa_pop={k:.3e} kappa_hat range {v[:,0].min():.1e}..{v[:,0].max():.1e}  mu_PL/kappa_hat mean {np.mean(v[:,1]/v[:,0]):.4f} (1/n={1/n:.4f})')
