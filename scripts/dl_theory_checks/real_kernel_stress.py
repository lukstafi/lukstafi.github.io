"""Stress cases for the real-data check: a larger population, a very smooth kernel, a narrow kernel.
Recorded in section 7a of notes/research/deep-learning-theory-essay-outline.md.

Needs numpy and the MNIST file described in real_kernel.py. From the repository root:

    uv run --with numpy python scripts/dl_theory_checks/real_kernel_stress.py /tmp/train-images-idx3-ubyte.gz smooth
    uv run --with numpy python scripts/dl_theory_checks/real_kernel_stress.py /tmp/train-images-idx3-ubyte.gz bigpop

"smooth" runs the Gaussian kernels of width 2 and 0.15 on 6,000 images. "bigpop" runs the ReLU tangent
kernel on 12,000 images, which takes a few minutes.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from real_kernel import load_mnist, relu_ntk, rbf, study

path, which = sys.argv[1], sys.argv[2]
if which == 'bigpop':
    X = load_mnist(path, 12000)
    study('ReLU NTK, 3 hidden layers, larger population', relu_ntk(X, 3), ns=(1000, 3000), deltas=(0.0, 0.1), trials=4)
else:
    X = load_mnist(path, 6000)
    study('Gaussian RBF, width 2 (very smooth)', rbf(X, 2.0), ns=(100, 300, 1000), deltas=(0.0, 1e-6, 1e-3), trials=6)
    study('Gaussian RBF, width 0.15 (narrow)', rbf(X, 0.15), ns=(300, 1000), deltas=(0.0, 1e-1), trials=6)
