"""How often is the model's top guess right on the repeated strings of induction.py?

induction.py scores the successor against one foil. This asks the plain question: is the
successor the top guess among all 48,262 tokens, with and without a start token in front of
the string? Arguments: model_final.pth and the id of the start token (1 is <|BOS|>, 0 is
<|EOS|>, 2 is <|PAD|> in NeelNanda/gpt-neox-tokenizer-digits). See README.md.
"""
import hashlib, sys
from pathlib import Path
import torch
from torch.nn.functional import layer_norm

path = Path(sys.argv[1])
assert hashlib.sha256(path.read_bytes()).hexdigest() == "abeea8cd21bd9d910808e81e869f403bee26d47153ca9aa43d95a332e557d257"
p = torch.load(path, weights_only=True, map_location="cpu")
torch.set_num_threads(4)
torch.set_printoptions(precision=3, linewidth=150, sci_mode=False)
E, P, U = (p[k].float() for k in ("embed.W_E", "pos_embed.W_pos", "unembed.W_U"))
D = E.shape[1]; N = 32
rng = torch.Generator().manual_seed(1234)
permutation = torch.randperm(len(E), generator=rng)
sample = permutation[:4096]
tokens = permutation[len(sample):len(sample)+64*2*N].reshape(64, 2*N)

def attn(i, name): return p[f"blocks.{i}.attn.{name}"].float()
def norm(x, name): return layer_norm(x, (D,), p[name + ".w"].float(), p[name + ".b"].float(), eps=1e-5)
def project(h, layer, a):
    return torch.einsum("btd,hdf->bhtf", h, attn(layer, "W_" + a)) + attn(layer, "b_" + a)[:, None]
def attention(q, k):
    scores = (q @ k.transpose(-1, -2)) / q.shape[-1]**0.5
    future = torch.ones(scores.shape[-2:], dtype=torch.bool).triu(1)
    return scores.masked_fill(future, -torch.inf).softmax(-1)
def writes(layer, pattern, v):
    return torch.einsum("bhtf,hfd->bhtd", pattern @ v, attn(layer, "W_O"))

@torch.no_grad()
def run(ids):
    h = E[ids] + P[:ids.shape[1]]
    pats = []
    for layer in (0, 1):
        q, k, v = (project(norm(h, f"blocks.{layer}.ln1"), layer, a) for a in "QKV")
        a = attention(q, k); pats.append(a)
        h = h + writes(layer, a, v).sum(1) + attn(layer, "b_O")
    return norm(h, "ln_final"), pats

def report(name, ids, off, n, reps=2):
    """ids: [B, T]; the string of n tokens starts at position off and is repeated reps times."""
    z, pats = run(ids)
    B = len(ids)
    t = torch.arange(n - 1)
    q = off + (reps - 1) * n + t                  # queries in the last copy, predicting token t+1
    target = ids[:, off + t + 1]
    string = ids[:, off:off + n]
    right = torch.zeros(B, n - 1); prob = torch.zeros(B, n - 1); rank = torch.zeros(B, n - 1)
    instr = torch.zeros(B, n - 1); margin = torch.zeros(B, n - 1); guess_in_string = torch.zeros(B, n - 1)
    guess_is_self = torch.zeros(B, n - 1)
    for b in range(B):
        logits = z[b, q] @ U
        tl = logits.gather(-1, target[b][:, None])[:, 0]
        right[b] = (logits.argmax(-1) == target[b]).float()
        prob[b] = logits.softmax(-1).gather(-1, target[b][:, None])[:, 0]
        rank[b] = (logits > tl[:, None]).sum(-1).float()
        ls = logits[:, string[b]]                 # scores of the n tokens of the string
        instr[b] = (ls.argmax(-1) == t + 1).float()
        foil = ids[b, off + (t + 2) % n]
        margin[b] = tl - logits.gather(-1, foil[:, None])[:, 0]
        top = logits.argmax(-1)
        guess_in_string[b] = (top[:, None] == string[b][None]).any(-1).float()
        guess_is_self[b] = (top == ids[b, q]).float()
    a1 = pats[1]
    succ = a1[:, 6][:, q, off + t + 1].mean()
    print("%-34s top guess right %.3f | right token: mean prob %.3f, median rank %5d, top five %.3f | best of the string's own %d tokens %.3f"
          % (name, right.mean(), prob.mean(), rank.median(), (rank < 5).float().mean(), n, instr.mean()))
    print("%-34s margin %.3f, attention of 1.6 on the successor %.3f, top guess is a token of the string %.3f, is the query token %.3f"
          % ("", margin.mean(), succ, guess_in_string.mean(), guess_is_self.mean()))
    return right

bos = torch.full((64, 1), int(sys.argv[2]), dtype=torch.long)
base = tokens[:, :N]
report("no start token, 32 x 2", base.repeat(1, 2), 0, N)
report("start token, 32 x 2", torch.cat([bos, base.repeat(1, 2)], 1), 1, N)
report("start token, 32 x 3", torch.cat([bos, base.repeat(1, 3)], 1), 1, N, reps=3)
report("no start token, 32 x 4", base.repeat(1, 4), 0, N, reps=4)
report("no start token, distinct halves", tokens, 0, N)
# Strings of ordinary text tokens? Not available without the tokenizer. Try frequent-looking low ids instead.
g = torch.Generator().manual_seed(7)
for lo, hi in [(2, 2000), (2, 10000)]:
    ids = torch.stack([lo + torch.randperm(hi - lo, generator=g)[:N] for _ in range(64)])
    report("no start, ids in [%d,%d), 32 x 2" % (lo, hi), ids.repeat(1, 2), 0, N)
    report("start, ids in [%d,%d), 32 x 2" % (lo, hi), torch.cat([bos, ids.repeat(1, 2)], 1), 1, N)
r = report("start token, 32 x 2 (by query)", torch.cat([bos, base.repeat(1, 2)], 1), 1, N)
print(r.mean(0))
