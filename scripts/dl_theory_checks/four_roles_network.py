"""Numerical check for Appendix B.6 of notes/research/deep-learning-theory-dossier.md (the two-layer network).

Two-layer tanh network, f(x) = (1/sqrt m) sum_k a_k tanh(w_k . x), squared loss L = |f - y|^2 / (2n).
Compares the top Hessian eigenvalue with the top Gram eigenvalue of the tangent kernel over n,
at initialization and after training, for widths 16 to 8192, and reports how much the kernel moved.
This smooth, easy task shows no progressive sharpening; see the appendix for what that means.

Needs numpy and scipy. Takes a few minutes. Run from the repository root:

    uv run --with numpy --with scipy python scripts/dl_theory_checks/four_roles_network.py
"""
import numpy as np
from scipy.sparse.linalg import LinearOperator, eigsh

def unpack(theta, m, d):
    return theta[:m], theta[m:].reshape(m, d)

def forward(theta, X, m, d):
    a, W = unpack(theta, m, d)
    return np.tanh(X @ W.T) @ a / np.sqrt(m)

def jac(theta, X, m, d):
    a, W = unpack(theta, m, d)
    T = np.tanh(X @ W.T)                         # n x m
    Ja = T / np.sqrt(m)
    Jw = ((1 - T**2) * a)[:, :, None] * X[:, None, :] / np.sqrt(m)   # n x m x d
    return np.concatenate([Ja, Jw.reshape(len(X), -1)], axis=1)

def grad(theta, X, y, m, d):
    r = forward(theta, X, m, d) - y
    return jac(theta, X, m, d).T @ r / len(y)

def top_hessian(theta, X, y, m, d, eps=1e-4):
    p = theta.size
    def hv(v):
        v = v.ravel(); s = eps / max(np.linalg.norm(v), 1e-30)
        return (grad(theta + s * v, X, y, m, d) - grad(theta - s * v, X, y, m, d)) / (2 * s)
    op = LinearOperator((p, p), matvec=hv, dtype=float)
    return eigsh(op, k=1, which='LA', tol=1e-6, return_eigenvectors=False)[0]

def experiment(m, seed=0, n=24, d=6, steps=30000, frac=0.5, tol=1e-5):
    rng = np.random.default_rng(seed)
    X = rng.standard_normal((n, d)) / np.sqrt(d)
    y = np.sin(2.0 * X[:, 0]) + 0.5 * X[:, 1] * X[:, 2]
    theta = rng.standard_normal(m + m * d)
    n_ = len(y)
    J0 = jac(theta, X, m, d); K0 = J0 @ J0.T
    mu0 = np.linalg.eigvalsh(K0)
    S0_gram = mu0[-1] / n_
    S0_hess = top_hessian(theta, X, y, m, d)
    eta = frac / S0_gram
    L0 = np.sum((forward(theta, X, m, d) - y) ** 2) / (2 * n_)
    max_gram = S0_gram
    for t in range(steps):
        theta -= eta * grad(theta, X, y, m, d)
        if t % 500 == 0:
            J = jac(theta, X, m, d)
            max_gram = max(max_gram, np.linalg.eigvalsh(J @ J.T)[-1] / n_)
            L = np.sum((forward(theta, X, m, d) - y) ** 2) / (2 * n_)
            if L < tol * L0 or not np.isfinite(L): break
    J1 = jac(theta, X, m, d); K1 = J1 @ J1.T
    mu1 = np.linalg.eigvalsh(K1)
    L1 = np.sum((forward(theta, X, m, d) - y) ** 2) / (2 * n_)
    return dict(m=m, steps=t + 1, L0=L0, L1=L1,
                S_gram_init=S0_gram, S_hess_init=S0_hess,
                S_gram_end=mu1[-1] / n_, S_hess_end=top_hessian(theta, X, y, m, d),
                S_gram_max_seen=max_gram,
                PL_init=mu0[0] / n_, PL_end=mu1[0] / n_,
                kernel_change=np.linalg.norm(K1 - K0) / np.linalg.norm(K0))

if __name__ == '__main__':
    for m in (16, 64, 1024, 8192):
        for seed in (0, 1):
            o = experiment(m, seed)
            print('  '.join(f'{k}={v:.4g}' if isinstance(v, float) else f'{k}={v}' for k, v in o.items()))
