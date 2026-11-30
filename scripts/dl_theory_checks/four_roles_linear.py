"""Numerical check for Appendix B.6 of notes/research/deep-learning-theory-dossier.md (the linear model).

The four roles of one kernel, in a model linear in its parameters:
f(x) = psi(x).w, features psi = Lambda^{1/2} z, z ~ N(0, I_p), loss L = |J w - y|^2 / (2n), J = Z Lambda^{1/2}.
Checks: the Hessian's nonzero spectrum equals the Gram spectrum over n; the PL constant is mu_min / n;
gradient descent is stable exactly below step 2 / S; kappa from the population equation against
1 / tr (K + delta)^{-1}; the exact sum rule and cavity form for learnabilities.

Needs numpy only. Run from the repository root:

    uv run --with numpy python scripts/dl_theory_checks/four_roles_linear.py
"""
import numpy as np

def solve_kappa(lam, n, delta):
    lo, hi = 1e-300, lam.sum() + delta + 1.0
    f = lambda k: (lam / (lam + k)).sum() + delta / k - n
    for _ in range(400):
        mid = np.sqrt(lo * hi)
        if f(mid) > 0: lo = mid
        else: hi = mid
    return np.sqrt(lo * hi)

def run(n, p, alpha, delta, seed, verbose=False):
    rng = np.random.default_rng(seed)
    lam = np.arange(1, p + 1, dtype=float) ** (-alpha)
    Z = rng.standard_normal((n, p))
    J = Z * np.sqrt(lam)                    # n x p Jacobian (constant: lazy regime)
    K = J @ J.T                             # Gram matrix of the tangent kernel
    mu = np.linalg.eigvalsh(K)              # ascending
    out = {}
    # role 4: Hessian = J^T J / n shares the nonzero spectrum of K / n
    H = (J.T @ J) / n
    h = np.linalg.eigvalsh(H)
    out['hess_vs_gram_maxrel'] = np.max(np.abs(h[-n:] - mu / n) / (mu / n))
    out['hess_zero_block_max'] = np.max(np.abs(h[:p - n]))
    S = mu[-1] / n
    # role 1: PL constant = mu_min / n ; check inequality on random points and equality on the worst direction
    y = rng.standard_normal(n)
    ratios = []
    for _ in range(200):
        w = rng.standard_normal(p) * rng.uniform(0.1, 3)
        r = J @ w - y
        g = J.T @ r / n
        ratios.append(0.5 * g @ g / (r @ r / (2 * n)))
    u = np.linalg.eigh(K)[1][:, 0]
    g = J.T @ u / n
    out['pl_min_ratio_random'] = min(ratios)
    out['pl_ratio_worst_dir'] = 0.5 * g @ g / (u @ u / (2 * n))
    out['mu_PL'] = mu[0] / n
    # role 2/4: gradient descent is stable iff eta < 2 / S ; residual modes contract by (1 - eta mu_j / n)
    def gd(eta, steps=400):
        w = np.zeros(p)
        for _ in range(steps):
            w -= eta * (J.T @ (J @ w - y)) / n
        r = J @ w - y
        return r @ r / (2 * n)
    L0 = y @ y / (2 * n)
    out['loss_ratio_eta_1.98/S'] = gd(1.98 / S) / L0
    out['loss_ratio_eta_2.02/S'] = gd(2.02 / S) / L0
    # role 3: kappa from the population spectrum versus 1 / tr (K + delta)^{-1}
    kappa = solve_kappa(lam, n, delta)
    Kinv = np.linalg.inv(K + delta * np.eye(n))
    kappa_hat = 1.0 / np.trace(Kinv)
    out['kappa_population'] = kappa
    out['kappa_hat=1/tr(K+d)^-1'] = kappa_hat
    out['mu_min'] = mu[0]
    # learnabilities: L_i = lam_i z_i^T (K + delta)^{-1} z_i   (target = i-th eigenfunction, coefficient learned)
    q = np.einsum('ai,ab,bi->i', Z, Kinv, Z)
    Lhat = lam * q
    out['sum_rule_residual'] = abs(Lhat.sum() - (n - delta / kappa_hat))
    idx = [0, 1, 4, 9, 19, 49, 99, 199, 499]
    idx = [i for i in idx if i < p]
    out['L_hat'] = np.round(Lhat[idx], 4)
    out['L_theory'] = np.round(lam[idx] / (lam[idx] + kappa), 4)
    # exact cavity identity for one mode: L_i = lam_i q_i / (1 + lam_i q_i), q_i from the Gram matrix without mode i
    i = 4
    K_minus = K - lam[i] * np.outer(Z[:, i], Z[:, i])
    qi = Z[:, i] @ np.linalg.solve(K_minus + delta * np.eye(n), Z[:, i])
    out['cavity_exact_residual'] = abs(Lhat[i] - lam[i] * qi / (1 + lam[i] * qi))
    out['q_i*kappa_hat'] = qi * kappa_hat
    out['top_gram_over_n'] = np.round(mu[-3:][::-1] / n, 4)
    out['top_population'] = np.round(lam[:3], 4)
    return out

if __name__ == '__main__':
    np.set_printoptions(linewidth=200)
    for (n, p, alpha, delta) in [(100, 3000, 1.5, 0.0), (300, 3000, 1.5, 0.0), (300, 3000, 1.5, 3.0), (300, 3000, 2.5, 0.0), (300, 600, 0.0, 0.0)]:
        print(f'--- n={n} p={p} alpha={alpha} delta={delta}')
        acc = {}
        for seed in range(3):
            o = run(n, p, alpha, delta, seed)
            for k, v in o.items():
                acc.setdefault(k, []).append(v)
        for k, v in acc.items():
            v = np.array(v)
            if v.ndim == 1:
                print(f'  {k:28s} mean {v.mean():.6g}   min {v.min():.6g}   max {v.max():.6g}')
            else:
                print(f'  {k:28s} {v.mean(axis=0)}')
        print(f"  ratio mu_PL/kappa_hat        {np.mean(np.array(acc['mu_PL'])/np.array(acc['kappa_hat=1/tr(K+d)^-1'])):.4f}   (bounds: 1/n = {1/n:.4f} .. 1)")
