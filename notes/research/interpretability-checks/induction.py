"""Static head scores and repeated-token controls for Attn_Only_2L512W_C4_Code.

Run with a local copy of model_final.pth as the only argument. See README.md.
The checkpoint stores row-vector maps, so products here run left to right.
"""
import argparse
import hashlib
from pathlib import Path

import torch
from torch.nn.functional import layer_norm

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("model", type=Path)
parser.add_argument("--start", type=int, default=None, help="token id to put in front of every string")
parser.add_argument("--reference", action="store_true", help="also compare with TransformerLens 3.9")
args = parser.parse_args()
path = args.model
assert hashlib.sha256(path.read_bytes()).hexdigest() == "abeea8cd21bd9d910808e81e869f403bee26d47153ca9aa43d95a332e557d257"
p = torch.load(path, weights_only=True, map_location="cpu")
torch.set_num_threads(4)
torch.set_printoptions(precision=4, linewidth=110, sci_mode=False)
E, P, U = (p[k].float() for k in ("embed.W_E", "pos_embed.W_pos", "unembed.W_U"))
D = E.shape[1]
N = 32
OFF = 0 if args.start is None else 1
T = 2*N + OFF
rng = torch.Generator().manual_seed(1234)
permutation = torch.randperm(len(E), generator=rng)
sample = permutation[:4096]


def attn(i, name):
    return p[f"blocks.{i}.attn.{name}"].float()


def norm(x, name):
    return layer_norm(x, (D,), p[name + ".w"].float(), p[name + ".b"].float(), eps=1e-5)


def gain(x, name):
    # Linear part of normalization if we omit the common positive denominator.
    return (x - x.mean(-1, keepdim=True)) * p[name + ".w"].float()


def centered(x):
    return x - x.mean(-2, keepdim=True)


def similarity(x, y):
    # Frobenius cosine, reducing over sample tokens and channel indices.
    return (x * y).sum((-2, -1)) / (x.norm(dim=(-2, -1)) * y.norm(dim=(-2, -1)))


def static():
    pos = gain(P[:2*N], "blocks.0.ln1")
    q, k = (pos @ attn(0, "W_" + a) for a in "QK")
    scores = q @ k.transpose(-1, -2)
    prev = scores.softmax(dim=-1).diagonal(offset=-1, dim1=-2, dim2=-1).mean(-1)
    e = centered(E[sample])
    write = gain(e, "blocks.0.ln1") @ attn(0, "W_V") @ attn(0, "W_O")
    # Compare content in the query with a key made from each head's write.
    q = gain(e, "blocks.1.ln1") @ attn(1, "W_Q")
    keys = gain(write, "blocks.1.ln1")[:, None] @ attn(1, "W_K")
    match = similarity(q, keys)
    v = gain(e, "blocks.1.ln1") @ attn(1, "W_V")
    copy = similarity(gain(v @ attn(1, "W_O"), "ln_final"), centered(U[:, sample].T))
    print("Position-only previous score (unmasked, no scale)", prev)
    print("Content match, rows first-layer heads, columns second-layer heads\n", match)
    print("Copy", copy)
    first = int(prev.argmax())
    second = int((match[first].clamp(min=0) * copy.clamp(min=0)).argmax())
    print("Selected pair", first, second)
    return first, second


def project(h, layer, a):
    return torch.einsum("btd,hdf->bhtf", h, attn(layer, "W_" + a)) + attn(layer, "b_" + a)[:, None]


def attention(q, k):
    scores = (q @ k.transpose(-1, -2)) / q.shape[-1]**0.5
    future = torch.ones(scores.shape[-2:], dtype=torch.bool).triu(1)
    return scores.masked_fill(future, -torch.inf).softmax(-1)


def writes(layer, pattern, v):
    return torch.einsum("bhtf,hfd->bhtd", pattern @ v, attn(layer, "W_O"))


def experiment(tokens, second, repeat):
    ids = tokens[:, :N].repeat(1, 2) if repeat else tokens
    if OFF:
        ids = torch.cat([torch.full((len(ids), 1), args.start), ids], 1)
    h = E[ids] + P[:T]
    q, k, v = (project(norm(h, "blocks.0.ln1"), 0, a) for a in "QKV")
    a0 = attention(q, k)
    first_writes = writes(0, a0, v)
    h = h + first_writes.sum(1) + attn(0, "b_O")
    z = norm(h, "blocks.1.ln1")
    q, k, v = (project(z, 1, a) for a in "QKV")
    a1 = attention(q, k)
    t = torch.arange(N - 1)
    print("Repeated" if repeat else "Distinct")
    print("Previous mass", a0[:, :, OFF+1+t, OFF+t].mean((0, 2)))
    print("Successor mass", a1[:, :, OFF+N+t, OFF+t+1].mean((0, 2)))
    # Always score the successor from the first half against another first-half token.
    direction = (U[:, ids[:, OFF+t+1]] - U[:, ids[:, OFF+(t+2) % N]]).permute(1, 2, 0)
    denom = (h.var(-1, unbiased=False, keepdim=True) + 1e-5).sqrt()
    for remove in [None, *range(len(attn(0, "W_O")))]:
        a = a1.clone()
        if remove is not None:
            # Remove one additive term in one head's keys. Hold the LN scale fixed.
            change = gain(first_writes[:, remove], "blocks.1.ln1") / denom
            k_alt = k[:, second] - change @ attn(1, "W_K")[second]
            a[:, second] = attention(q[:, second], k_alt)
        out = h + writes(1, a, v).sum(1) + attn(1, "b_O")
        if remove is None and args.reference and repeat:
            compare_reference(ids[:4], a0[:4], a1[:4], out[:4])
        margin = (norm(out[:, OFF+N+t], "ln_final") * direction).sum(-1).mean()
        print("remove", remove, "mass %.5f margin %.4f" %
              (a[:, second, OFF+N+t, OFF+t+1].mean(), margin))


@torch.no_grad()
def compare_reference(ids, a0, a1, out):
    import transformer_lens as tl
    cfg = tl.HookedTransformerConfig(n_layers=2, n_heads=8, d_model=512, d_head=64,
                                     attn_only=True, d_vocab=len(E), n_ctx=1024,
                                     normalization_type="LN", eps=1e-5, device="cpu")
    model = tl.HookedTransformer(cfg)
    model.load_state_dict({**p, "unembed.b_U": torch.zeros(len(E))})
    logits, cache = model.run_with_cache(ids)
    for i, pattern in enumerate([a0, a1]):
        torch.testing.assert_close(pattern, cache["pattern", i], atol=2e-5, rtol=1e-5)
    torch.testing.assert_close(norm(out, "ln_final") @ U, logits, atol=1e-4, rtol=1e-5)
    print("Reference check passed on four repeated sequences")


_, selected = static()
tokens = permutation[len(sample):len(sample)+64*2*N].reshape(64, 2*N)
for repeat in [True, False]:
    experiment(tokens, selected, repeat)
