"""Check of the divergence formula in section 5 of notes/research/deep-learning-theory-essay-outline.md.

For Gaussian-process regression with ridge delta, the Kullback-Leibler divergence of the posterior from
the prior on the training points equals
    (1/2) [ sum_j log(1 + mu_j / delta) - tr K (K + delta)^{-1} + y^T (K + delta)^{-1} K (K + delta)^{-1} y ].
Prints the divergence computed directly and by the formula, for three ridges. numpy may warn about
slogdet on the way; the two columns should agree to about twelve digits.

Needs numpy only. Run from the repository root:

    uv run --with numpy python scripts/dl_theory_checks/gp_divergence.py
"""
import numpy as np
rng=np.random.default_rng(0); n,p=40,200
lam=np.arange(1,p+1.)**-1.5; Z=rng.standard_normal((n,p)); K=(Z*lam)@Z.T; y=rng.standard_normal(n)
for delta in (1e-3,1e-1,1.0):
    A=np.linalg.inv(K+delta*np.eye(n)); m=K@A@y; Sp=K-K@A@K
    Kinv=np.linalg.inv(K)
    kl=0.5*(np.trace(Kinv@Sp)-n+m@Kinv@m+np.linalg.slogdet(K)[1]-np.linalg.slogdet(Sp)[1])
    mu=np.linalg.eigvalsh(K)
    formula=0.5*(np.sum(np.log1p(mu/delta))-np.trace(K@A)+y@A@K@A@y)
    print(delta, kl, formula)
