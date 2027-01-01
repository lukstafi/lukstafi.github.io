# /// script
# requires-python = ">=3.11,<3.14"
# dependencies = ["numpy==2.6.0", "scipy==1.18.1", "torch==2.16.0"]
# ///
"""Checks for How Noise Finds Its Way to the Data.
Run with uv run --python 3.13 notes/research/noise-to-data-check.py.

Only CPU operations. No downloads beyond the Python packages. The 'exact' rows
use the analytic velocity, still integrated by Euler. The Euler tests compare
midpoint quantiles, so their W1 calculation is a quadrature approximation.
"""
import math
import numpy as np
from scipy.special import ndtr, ndtri
import torch
from torch import nn

WIDTH = 0.25
K = math.pi / 2
U = (np.arange(2048) + 0.5) / 2048
Z = ndtri(U)


def quantile(u, m, d):
    """Invert the equal mixture of N(+-m,d) by bisection (d is variance)."""
    lo, hi = np.full_like(u, -12.), np.full_like(u, 12.)
    for _ in range(60):
        x = (lo + hi) / 2
        cdf = (ndtr((x-m)/np.sqrt(d)) + ndtr((x+m)/np.sqrt(d))) / 2
        lo, hi = np.where(cdf < u, x, lo), np.where(cdf < u, hi, x)
    return (lo + hi) / 2


TARGET = quantile(U, 2, WIDTH**2)


def schedule(t, path):
    if path == "line":
        return t, 1-t, 1., -1.
    assert path == "arc"
    a, b = np.sin(K*t), np.cos(K*t)
    return a, b, K*b, -K*a


def oracle(t, x, path):
    a, b, da, db = schedule(t, path)
    m, d = 2*a, a*a*WIDTH**2 + b*b
    r = np.tanh(m*x/d)  # posterior mean of the sign
    beta = (a*da*WIDTH**2 + b*db)/d
    return 2*da*r + beta*(x-m*r)


def exact_checks():
    for t in (0., .25, .5, .75, 1.):
        q = quantile(np.array([.75]), 2*t, t*t*WIDTH**2 + (1-t)**2)[0]
        print("75th percentile: time, position, velocity", t, q, oracle(t, q, "line"))
    # A particle transported by the exact 1D flow keeps its rank at every t.
    for path in ("line", "arc"):
        for t in (.2, .5, .8):
            def at(s):
                a, b, _, _ = schedule(s, path)
                return quantile(U, 2*a, a*a*WIDTH**2+b*b)
            h = 1e-5
            speed = (at(t+h)-at(t-h))/(2*h)
            np.testing.assert_allclose(speed, oracle(t, at(t), path), atol=1e-6)

    # Forward OU coupling Y -> X_3, read backward, versus the rank coupling.
    # Condition on X_3, draw the component, then draw Y by Gaussian regression.
    rng = np.random.default_rng(1729)
    a = np.exp(-3.)
    d = a*a*WIDTH**2 + 1-a*a
    u = (np.arange(100000)+.5)/100000
    start = quantile(u, 2*a, d)
    end_ode = quantile(u, 2, WIDTH**2)
    sign = np.where(rng.random(len(u)) < (1+np.tanh(2*a*start/d))/2, 1, -1)
    end_sde = (2*sign + a*WIDTH**2/d*(start-2*a*sign)
               + WIDTH*np.sqrt((1-a*a)/d)*rng.normal(size=len(u)))
    print("OU endpoint sign changes (ODE, SDE), reverse SDE W1")
    print(np.mean(start*end_ode < 0), np.mean(start*end_sde < 0),
          np.mean(abs(np.sort(end_sde)-end_ode)))
    assert np.mean(abs(np.sort(end_sde)-end_ode)) < .03
    assert .44 < np.mean(start*end_sde < 0) < .48

    # Classifier-free guidance for a Gaussian family. Exact guided velocity,
    # but the powered densities need not follow it. See the outline.
    def guided_endpoint(scale, n=20000):
        x = np.array([0., 1.])
        for i in range(n):
            t = i/n
            a, b = t, 1-t
            def field(mu, variance):
                return mu + (a*variance-b)/(a*a*variance+b*b)*(x-a*mu)
            x += ((1-scale)*field(0., 2.) + scale*field(1., 1.))/n
        return x[0], (x[1]-x[0])**2
    for scale in (0, 1, 2):
        result = guided_endpoint(scale)
        print("guidance scale, Euler mean and variance", scale, *result)
        assert abs(result[1]-2**(1-scale)) < .001


def fit(path, loss, seed):
    # Paired trials: identical initialization, times, signs and Gaussian draws.
    torch.manual_seed(seed)
    net = nn.Sequential(nn.Linear(2, 32), nn.SiLU(), nn.Linear(32, 32),
                        nn.SiLU(), nn.Linear(32, 1))
    opt = torch.optim.Adam(net.parameters(), lr=.003)
    rng = np.random.default_rng(seed)
    for step in range(3000):
        t = rng.random(512)
        y = 2*rng.choice([-1, 1], len(t)) + WIDTH*rng.normal(size=len(t))
        z = rng.normal(size=len(t))
        a, b, da, db = schedule(t, path)
        x, target = a*y+b*z, da*y+db*z
        # With velocity output, noise MSE = (a/(da*b-a*db))^2 * velocity MSE.
        # Normalize weights to have mean 1 under uniform times.
        w = np.ones_like(t) if loss == "velocity" else (3 if path == "line" else 2)*a*a
        pred = net(torch.tensor(np.column_stack((x, t)), dtype=torch.float32))[:, 0]
        err = pred - torch.tensor(target, dtype=torch.float32)
        obj = (torch.tensor(w, dtype=torch.float32)*err.square()).mean()
        opt.zero_grad()
        obj.backward()
        opt.step()

    @torch.no_grad()
    def field(t, x):
        xt = np.column_stack((x, np.full_like(x, t)))
        return net(torch.tensor(xt, dtype=torch.float32))[:, 0].numpy()
    return field


def midpoint(field, n, start):
    x = start.copy()
    for i in range(n):
        half = x + field(i/n, x)/(2*n)
        x += field((i+.5)/n, half)/n
    return np.sort(x)


def test(field, diagnostic=False, start=Z, target=TARGET):
    results = []
    if diagnostic:
        ref = midpoint(field, 1024, start)
        gaps = []
    for n in (1, 4, 16, 128):
        x = start.copy()
        for i in range(n):
            x += field(i/n, x)/n
        results.append(np.mean(abs(np.sort(x)-target)))
        if diagnostic and n in (16, 128):
            gaps.append(np.mean(abs(np.sort(x)-ref)))
    if diagnostic:
        gap = np.mean(abs(ref-midpoint(field, 512, start)))
        print("midpoint W1, gap to 512, Euler gaps to midpoint (16,128):",
              np.mean(abs(ref-target)), gap, *gaps)
    return np.array(results)


if __name__ == "__main__":
    torch.set_num_threads(1)
    exact_checks()
    print("W1 midpoint estimates. Columns: 1, 4, 16, 128 Euler steps")
    for path in ("line", "arc"):
        print(path, "exact", test(lambda t, x: oracle(t, x, path)))
        for loss in ("velocity", "noise"):
            rows = []
            for seed in (0, 1, 2):
                model = fit(path, loss, seed)
                rows.append(test(model, True))
                if (path, loss, seed) == ("line", "noise", 1):
                    u = (np.arange(4096)+.5)/4096
                    print("double grid check for line/noise seed 1")
                    print(test(model, True, ndtri(u), quantile(u, 2, WIDTH**2)))
            print(path, loss, np.array(rows), "median", np.median(rows, axis=0), flush=True)
