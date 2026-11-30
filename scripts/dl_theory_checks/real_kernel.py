"""Real-data check recorded in section 7a of notes/research/deep-learning-theory-essay-outline.md.

Needs numpy and the MNIST training images, which are not in the repository. Fetch them once:

    curl -L -o /tmp/train-images-idx3-ubyte.gz https://ossci-datasets.s3.amazonaws.com/mnist/train-images-idx3-ubyte.gz

(sha256 440fcabf73cc546fa21475e81ea370265605f56be210a4024d2ca8f203523609). Then, from the repository root:

    uv run --with numpy python scripts/dl_theory_checks/real_kernel.py /tmp/train-images-idx3-ubyte.gz 6000

The second argument is the size M of the image subset that stands for the population.
The ReLU tangent-kernel recursion below was written from memory and should be checked against a
source before it is cited; the matrix it gives is positive definite on these data.

Real-data check of the eigenlearning predictions and of the trace form of kappa.
Population = M MNIST images with the uniform measure. Kernel eigenpairs on the population:
K_M = U S U^T, lambda_i = S_i / M, phi_i = sqrt(M) U[:, i]  (mean square 1).
Train on n points drawn without replacement. Ridge delta in the convention (K_n + delta I)^{-1}.
Measured learnability of mode i: L_i = lambda_i * phi_i[idx]^T (K_n + delta)^{-1} phi_i[idx].
"""
import sys, gzip, numpy as np

def load_mnist(path, M, seed=0):
    with gzip.open(path, 'rb') as f:
        buf = f.read()
    magic, num, rows, cols = np.frombuffer(buf[:16], dtype='>i4')
    assert magic == 2051 and rows == 28 and cols == 28
    X = np.frombuffer(buf, dtype=np.uint8, offset=16).reshape(num, 784).astype(np.float64)
    idx = np.random.default_rng(seed).choice(num, size=M, replace=False)
    X = X[idx]
    X /= np.linalg.norm(X, axis=1, keepdims=True)
    return X

def relu_ntk(X, depth):
    """Infinite-width NTK of a fully connected ReLU network with `depth` hidden layers, unit-norm inputs."""
    G = np.clip(X @ X.T, -1.0, 1.0)
    sigma = G.copy(); theta = G.copy()
    for _ in range(depth):
        ang = np.arccos(np.clip(sigma, -1.0, 1.0))
        k0 = (np.pi - ang) / np.pi
        k1 = (np.sqrt(np.clip(1 - sigma**2, 0, None)) + sigma * (np.pi - ang)) / np.pi
        theta = k1 + theta * k0
        sigma = k1
    return theta / (depth + 1)            # diagonal equals 1

def rbf(X, width):
    G = X @ X.T
    d2 = np.clip(2 - 2 * G, 0, None)
    return np.exp(-d2 / (2 * width**2))

def solve_kappa(lam, n, delta):
    lo, hi = 1e-300, lam.sum() + delta + 1.0
    for _ in range(500):
        mid = np.sqrt(lo * hi)
        if (lam / (lam + mid)).sum() + delta / mid - n > 0: lo = mid
        else: hi = mid
    return np.sqrt(lo * hi)

def study(name, KM, ns=(100, 300, 1000), deltas=(0.0, 1e-3, 1e-1), trials=8):
    M = KM.shape[0]
    S, U = np.linalg.eigh(KM)
    S = S[::-1]; U = U[:, ::-1]
    lam = np.clip(S, 0, None) / M
    Phi = np.sqrt(M) * U
    print(f'=== {name}:  M={M}  top eigenvalues {np.round(lam[:5], 5)}  lambda_100={lam[99]:.2e} lambda_1000={lam[999]:.2e}  negatives clipped: {(S < 0).sum()}')
    modes = [0, 1, 4, 9, 19, 49, 99, 199, 499, 999]
    for n in ns:
        for delta in deltas:
            kappa = solve_kappa(lam, n, delta)
            rec = dict(khat=[], L=[], mu_top=[], mu_min=[], tau_med=[], tau_lo=[], tau_hi=[], err=[], sumres=[])
            for t in range(trials):
                idx = np.random.default_rng(1000 + t).choice(M, size=n, replace=False)
                Kn = KM[np.ix_(idx, idx)]
                mu = np.linalg.eigvalsh(Kn)
                A = np.linalg.inv(Kn + delta * np.eye(n))
                Z = Phi[idx, :]
                q = np.einsum('ai,ai->i', A @ Z, Z)
                L = lam * q
                rec['khat'].append(1 / np.trace(A))
                rec['L'].append(L[modes])
                rec['mu_top'].append(mu[-3:][::-1] / n)
                rec['mu_min'].append(mu[0])
                rec['sumres'].append(abs(L.sum() - (n - delta * np.trace(A))))
                pred = lam / (lam + kappa)
                band = (pred > 0.05) & (pred < 0.95)
                Lb = np.clip(L[band], 1e-12, 1 - 1e-12)
                tau = lam[band] * (1 - Lb) / Lb          # per-mode threshold implied by the measured learnability
                rec['tau_med'].append(np.median(tau) / kappa)
                rec['tau_lo'].append(np.quantile(tau, 0.1) / kappa); rec['tau_hi'].append(np.quantile(tau, 0.9) / kappa)
                rec['err'].append(np.mean(np.abs(L[band] - pred[band])))
            kh = np.array(rec['khat'])
            print(f'-- n={n} delta={delta:g}: kappa={kappa:.3e}  kappa_hat/kappa: mean {kh.mean()/kappa:.3f} (min {kh.min()/kappa:.3f}, max {kh.max()/kappa:.3f})'
                  f'  mu_PL/kappa_hat {np.mean(np.array(rec["mu_min"])/n/kh):.4f}  mu_min {np.mean(rec["mu_min"]):.2e}')
            print(f'   per-mode threshold / kappa over modes with 0.05<L<0.95: median {np.mean(rec["tau_med"]):.2f}, 10% {np.mean(rec["tau_lo"]):.2f}, 90% {np.mean(rec["tau_hi"]):.2f};'
                  f'  mean |L - prediction| in that band {np.mean(rec["err"]):.3f};  sum-rule residual {np.max(rec["sumres"]):.1e}')
            print('   L measured :', np.round(np.mean(rec['L'], axis=0), 3))
            print('   L predicted:', np.round(lam[modes] / (lam[modes] + kappa), 3))
            if delta == 0.0:
                print('   top Gram eigenvalues / n:', np.round(np.mean(rec['mu_top'], axis=0), 4), ' population:', np.round(lam[:3], 4))

if __name__ == '__main__':
    path, M = sys.argv[1], int(sys.argv[2])
    X = load_mnist(path, M)
    study('ReLU NTK, 3 hidden layers', relu_ntk(X, 3))
    study('Gaussian RBF, width 0.5', rbf(X, 0.5))
