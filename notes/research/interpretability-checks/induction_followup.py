"""Two follow-ups to induction.py on Attn_Only_2L512W_C4_Code.

1. Head 1.7 scores second on the static match and copy scores and puts little
   attention on the successor. Where does its attention go, and why?
2. Freeze both attention patterns and all normalization denominators at their
   observed values. The margin is then a sum over linear paths. How much of it
   passes through head 0.3, whose removal from one head's keys nearly erased it?

Run with a local copy of model_final.pth as the only argument. See README.md.
Same strings, foil and row-vector conventions as induction.py.
"""
import argparse
import hashlib
from pathlib import Path

import torch
from torch.nn.functional import layer_norm

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("model", type=Path)
parser.add_argument("--start", type=int, default=None)
args = parser.parse_args()
path = args.model
assert hashlib.sha256(path.read_bytes()).hexdigest() == "abeea8cd21bd9d910808e81e869f403bee26d47153ca9aa43d95a332e557d257"
p = {k: v.float() for k, v in torch.load(path, weights_only=True, map_location="cpu").items()}
torch.set_num_threads(8)
torch.set_printoptions(precision=3, linewidth=130, sci_mode=False)
E, P, U = p["embed.W_E"], p["pos_embed.W_pos"], p["unembed.W_U"]
D, N, H = E.shape[1], 32, 8
FIRST, SECOND, RUNNER = 3, 6, 7
rng = torch.Generator().manual_seed(1234)
permutation = torch.randperm(len(E), generator=rng)
sample = permutation[:4096]
tokens = permutation[len(sample):len(sample)+64*2*N].reshape(64, 2*N)
OFF = 0 if args.start is None else 1
T = 2*N + OFF
ids = tokens[:, :N].repeat(1, 2)
if OFF:
    ids = torch.cat([torch.full((len(ids), 1), args.start), ids], 1)
t = torch.arange(N - 1)
qpos = OFF + N + t
s1, s0, fpos = OFF + t + 1, OFF + t, OFF + (t + 2) % N


def attn(i, name):
    return p[f"blocks.{i}.attn.{name}"]


def norm(x, name):
    return layer_norm(x, (D,), p[name + ".w"], p[name + ".b"], eps=1e-5)


def center(x):
    return x - x.mean(-1, keepdim=True)


def gain(x, name):
    return center(x) * p[name + ".w"]


def scale(x):
    return (x.var(-1, unbiased=False, keepdim=True) + 1e-5).sqrt()


def project(z, layer, a):
    return torch.einsum("btd,hdf->bhtf", z, attn(layer, "W_" + a)) + attn(layer, "b_" + a)[:, None]


def attention(q, k):
    scores = (q @ k.transpose(-1, -2)) / q.shape[-1]**0.5
    future = torch.ones(scores.shape[-2:], dtype=torch.bool).triu(1)
    return scores.masked_fill(future, -torch.inf).softmax(-1)


def writes(layer, pattern, v):
    return torch.einsum("bhtf,hfd->bhtd", pattern @ v, attn(layer, "W_O"))


def second_layer(h1):
    q, k, v = (project(norm(h1, "blocks.1.ln1"), 1, a) for a in "QKV")
    a1 = attention(q, k)
    return q, k, v, a1, h1 + writes(1, a1, v).sum(1) + attn(1, "b_O")


def margin_of(out):
    return (norm(out[:, qpos], "ln_final") * direction).sum(-1)


# Intact run.
h0 = E[ids] + P[:T]
q0, k0, v0 = (project(norm(h0, "blocks.0.ln1"), 0, a) for a in "QKV")
a0 = attention(q0, k0)
w0 = writes(0, a0, v0)
h1 = h0 + w0.sum(1) + attn(0, "b_O")
den0, den1 = scale(h0), scale(h1)
q1, k1, v1, a1, out = second_layer(h1)
denf = scale(out)
direction = (U[:, ids[:, s1]] - U[:, ids[:, fpos]]).permute(1, 2, 0)
margin = margin_of(out)
print("Intact: mass of 1.%d on successor %.5f, margin %.4f" % (SECOND, a1[:, SECOND, qpos, s1].mean(), margin.mean()))

# 1a. Where each second-layer head looks from the second copy.
print("\n1a. Attention of second-layer heads from the second copy, mean share by key")
succ, same = a1[:, :, qpos, s1], a1[:, :, qpos, s0]
own, prev = a1[:, :, qpos, qpos], a1[:, :, qpos, qpos-1]
start = a1[:, :, qpos, 0] * ((t > 0) | bool(OFF))
half1 = a1[:, :, qpos, :OFF+N].sum(-1) - succ - same - start
half2 = a1[:, :, qpos, OFF+N:].sum(-1) - own - prev
names = ["successor in copy 1", "same token in copy 1", "position 0", "rest of copy 1",
         "query itself", "one before query", "rest of copy 2"]
table = torch.stack([x.mean((0, 2)) for x in (succ, same, start, half1, own, prev, half2)])
for name, row in zip(names, table):
    print("%-22s" % name, row)

# 1b. Why: split the key of each candidate into the terms of the residual stream.
print("\n1b. Advantage of the successor key over the mean of the other allowed keys, in score units")
kterm = {"token": E[ids], "position": P[:T].expand(len(ids), -1, -1)}
kterm.update({"write of 0.%d" % i: w0[:, i] for i in range(H)})
kterm["output bias of layer 0"] = attn(0, "b_O").expand(len(ids), T, -1)
allowed = torch.arange(T) <= qpos[:, None]
others = allowed.clone()
others[t, s1] = False


def advantage(scores):
    # scores [batch, query, key]. Target minus the mean over the other allowed keys.
    rest = (scores * others).sum(-1) / others.sum(-1)
    return scores[:, t, s1] - rest


for j in (SECOND, RUNNER):
    total = (q1[:, j, qpos] @ k1[:, j].transpose(-1, -2)) / 8
    adv = advantage(total)
    competition = total.masked_fill(~others, -torch.inf).logsumexp(-1) - (total * others).sum(-1) / others.sum(-1)
    mass = a1[:, j, qpos, s1]
    torch.testing.assert_close(adv - competition, mass.logit(), atol=2e-3, rtol=1e-3)
    print("Head 1.%d: advantage %.3f, cost of competition %.3f, log odds of the successor %.3f (mean mass %.4f)"
          % (j, adv.mean(), competition.mean(), (adv - competition).mean(), mass.mean()))
    print("  spread of the other keys' scores (std) %.3f, best other key above their mean %.3f"
          % ((total.masked_fill(~others, torch.nan).nan_to_num(0)**2).sum(-1).div(others.sum(-1)).sub(
              ((total * others).sum(-1) / others.sum(-1))**2).sqrt().mean(),
             (total.masked_fill(~others, -torch.inf).amax(-1) - (total * others).sum(-1) / others.sum(-1)).mean()))
    parts = {}
    for name, x in kterm.items():
        key = (gain(x, "blocks.1.ln1") / den1) @ attn(1, "W_K")[j]
        parts[name] = advantage((q1[:, j, qpos] @ key.transpose(-1, -2)) / 8).mean()
    torch.testing.assert_close(sum(parts.values()), adv.mean(), atol=2e-3, rtol=1e-3)
    print("  by key term:", ", ".join("%s %.3f" % kv for kv in parts.items()))
    # The same advantage for one first-layer write alone, split by term of the query.
    for i in (FIRST, 0):
        key = (gain(w0[:, i], "blocks.1.ln1") / den1) @ attn(1, "W_K")[j]
        qparts, used = {}, 0
        for name, x in kterm.items():
            query = (gain(x[:, qpos], "blocks.1.ln1") / den1[:, qpos]) @ attn(1, "W_Q")[j]
            qparts[name] = advantage((query @ key.transpose(-1, -2)) / 8).mean()
            used = used + query
        qparts["constants"] = advantage(((q1[:, j, qpos] - used) @ key.transpose(-1, -2)) / 8).mean()
        print("  key from 0.%d, by query term:" % i, ", ".join("%s %.3f" % kv for kv in qparts.items()))

# 1c. The static scores of induction.py again, keeping their size.
print("\n1c. Static match and copy without dividing by the norms (no sequences enter)")
e = E[sample] - E[sample].mean(0)
write = torch.einsum("nd,idf,ifg->ing", gain(e, "blocks.0.ln1"), attn(0, "W_V"), attn(0, "W_O"))
query = torch.einsum("nd,jdf->jnf", gain(e, "blocks.1.ln1"), attn(1, "W_Q"))
keys = torch.einsum("ind,jdf->ijnf", gain(write, "blocks.1.ln1"), attn(1, "W_K"))
raw = (query[None] * keys).sum(-1).mean(-1) / 8
cosine = (query[None] * keys).sum((-2, -1)) / (query.norm(dim=(-2, -1)) * keys.norm(dim=(-2, -1)))
value = torch.einsum("nd,jdf,jfg->jng", gain(e, "blocks.1.ln1"), attn(1, "W_V"), attn(1, "W_O"))
logit = gain(value, "ln_final")
target = (U[:, sample].T - U[:, sample].T.mean(0))
print("Match with 0.%d, cosine   " % FIRST, cosine[FIRST])
print("Match with 0.%d, mean dot " % FIRST, raw[FIRST])
print("Match of 1.%d with each first-layer head, cosine  " % SECOND, cosine[:, SECOND])
print("Match of 1.%d with each first-layer head, mean dot" % SECOND, raw[:, SECOND])
print("Norm of the query array  ", query.norm(dim=(-2, -1)) / len(e)**0.5)
print("Norm of the key array    ", keys[FIRST].norm(dim=(-2, -1)) / len(e)**0.5)
print("Copy, cosine             ", (logit * target).sum((-2, -1)) / (logit.norm(dim=(-2, -1)) * target.norm()))
print("Copy, mean dot           ", (logit * target).sum(-1).mean(-1))

# 1d. Cut the write of 0.3 from the keys of one second-layer head at a time.
print("\n1d. Remove 0.%d from the keys of one head, normalization scale held fixed" % FIRST)
change = gain(w0[:, FIRST], "blocks.1.ln1") / den1
for j in (SECOND, RUNNER):
    a = a1.clone()
    a[:, j] = attention(q1[:, j], k1[:, j] - change @ attn(1, "W_K")[j])
    cut = h1 + writes(1, a, v1).sum(1) + attn(1, "b_O")
    print("Head 1.%d: its mass on the successor %.4f -> %.4f, margin %.4f -> %.4f"
          % (j, a1[:, j, qpos, s1].mean(), a[:, j, qpos, s1].mean(), margin.mean(), margin_of(cut).mean()))

# 2. Frozen attention patterns and normalization scales: the margin as a sum over paths.
print("\n2. Paths to the margin with attention and normalization scales frozen")
R = center(p["ln_final.w"] * direction) / denf[:, qpos]
lin0 = torch.einsum("bsd,idf->bisf", gain(h0, "blocks.0.ln1") / den0, attn(0, "W_V"))
w0lin = writes(0, a0, lin0)
A = (h0[:, qpos] * R).sum(-1)
B = torch.einsum("bitd,btd->bit", w0lin[:, :, qpos], R)
back = torch.einsum("bjtf,jdf->bjtd", torch.einsum("btd,jfd->bjtf", R, attn(1, "W_O")), attn(1, "W_V"))
back = center(p["blocks.1.ln1.w"] * back)
weight = a1[:, :, qpos] / den1[:, None, None, :, 0]
C = weight * torch.einsum("bjtd,bsd->bjts", back, h0)
Dpath = (torch.einsum("bjtd,bisd->bijts", back, w0lin) * weight[:, None]).sum(-1)
constant = margin - (A + B.sum(1) + C.sum((1, 3)) + Dpath.sum((1, 2)))

# Independent check of the constant: run the frozen model on a zero input.
z0 = p["blocks.0.ln1.b"] @ attn(0, "W_V") + attn(0, "b_V")
h1c = torch.einsum("if,ifd->d", z0, attn(0, "W_O")) + attn(0, "b_O")
z1c = gain(h1c, "blocks.1.ln1") / den1 + p["blocks.1.ln1.b"]
outc = h1c + writes(1, a1, project(z1c, 1, "V")).sum(1) + attn(1, "b_O")
check = ((gain(outc[:, qpos], "ln_final") / denf[:, qpos] + p["ln_final.b"]) * direction).sum(-1)
torch.testing.assert_close(constant, check, atol=2e-3, rtol=1e-3)
print("Check passed: the paths and the zero-input run sum to the margin on every query")

m = lambda x: float(x.mean())
print("Margin %.4f" % m(margin))
print("  embedding at the query, direct              %8.4f" % m(A))
print("  first-layer heads, direct                   %8.4f   by head" % m(B.sum(1)), B.mean((0, 2)))
print("  second-layer heads reading embeddings       %8.4f   by head" % m(C.sum((1, 3))), C.sum(3).mean((0, 2)))
print("  second-layer heads reading first-layer ones %8.4f   by head" % m(Dpath.sum((1, 2))), Dpath.sum(1).mean((0, 2)))
print("  biases (zero-input run)                     %8.4f" % m(constant))
six = C[:, SECOND]
print("Head 1.%d reading the embedding at the successor %.4f, at the foil %.4f, elsewhere %.4f"
      % (SECOND, m(six[:, t, s1]), m(six[:, t, fpos]),
         m(six.sum(-1) - six[:, t, s1] - six[:, t, fpos])))
print("Head 1.%d reading first-layer writes, by first-layer head" % SECOND, Dpath[:, :, SECOND].mean((0, 2)))
through = B[:, FIRST] + Dpath[:, FIRST].sum(1)
print("Everything passing through 0.%d: direct %.4f, through second-layer values %.4f, total %.4f"
      % (FIRST, m(B[:, FIRST]), m(Dpath[:, FIRST].sum(1)), m(through)))
print("By source position, all paths from an embedding through a second-layer value: successor %.4f, foil %.4f"
      % (m(C.sum(1)[:, t, s1]), m(C.sum(1)[:, t, fpos])))

print("\nThe same question asked by intervention")
a = a1.clone()
a[:, SECOND] = attention(q1[:, SECOND], k1[:, SECOND] - change @ attn(1, "W_K")[SECOND])
cut = margin_of(h1 + writes(1, a, v1).sum(1) + attn(1, "b_O"))
print("Remove 0.%d from the keys of 1.%d only: margin %.4f -> %.4f, change %.4f"
      % (FIRST, SECOND, m(margin), m(cut), m(cut - margin)))
*_, a_removed, out_removed = second_layer(h1 - w0[:, FIRST])
print("Remove the write of 0.%d everywhere and recompute the second layer: margin %.4f, change %.4f, mass of 1.%d %.4f"
      % (FIRST, m(margin_of(out_removed)), m(margin_of(out_removed) - margin), SECOND, a_removed[:, SECOND, qpos, s1].mean()))
print("Frozen graph's answer to removing 0.%d: change %.4f" % (FIRST, -m(through)))

# 1e. What do the first-layer writes carry? Split each write of 0.0 and 0.3 by how far back
# its source lies and by token against position, with the first attention pattern and scale frozen.
print("\n1e. The successor's advantage in 1.%d by source of the first-layer writes" % SECOND)
positions = P[:T].expand(len(ids), -1, -1)


def source_terms(i):
    out, total = {}, 0
    for label, x in (("token", E[ids]), ("position", positions)):
        val = (gain(x, "blocks.0.ln1") / den0) @ attn(0, "W_V")[i] @ attn(0, "W_O")[i]
        whole, explicit = a0[:, i] @ val, 0
        for d in range(4):
            shifted = torch.zeros_like(val)
            weight_d = a0[:, i].diagonal(offset=-d, dim1=-2, dim2=-1)
            shifted[:, d:] = weight_d[..., None] * val[:, :T-d]
            out["%s %d back" % (label, d)] = shifted
            explicit = explicit + shifted
        out["%s further back" % label] = whole - explicit
        total = total + whole
    out["bias"] = w0[:, i] - total
    return out


qterms = {"bare token": E[ids], "bare position": positions}
for i in (0, FIRST):
    qterms.update({"0.%d wrote %s" % (i, name): x for name, x in source_terms(i).items()})
qproj = {name: (gain(x[:, qpos], "blocks.1.ln1") / den1[:, qpos]) @ attn(1, "W_Q")[SECOND] for name, x in qterms.items()}
qproj["everything else"] = q1[:, SECOND, qpos] - sum(qproj.values())
for kh in (0, FIRST):
    cells = {}
    for kn, kx in source_terms(kh).items():
        key = (gain(kx, "blocks.1.ln1") / den1) @ attn(1, "W_K")[SECOND]
        for qn, qv in qproj.items():
            cells[qn, kn] = float(advantage((qv @ key.transpose(-1, -2)) / 8).mean())
    print("Key written by 0.%d: total %.3f. Largest pairs of a query term and a key term:" % (kh, sum(cells.values())))
    for (qn, kn), value in sorted(cells.items(), key=lambda kv: -abs(kv[1]))[:10]:
        print("  %7.3f  query: %-34s key: 0.%d wrote %s" % (value, qn, kh, kn))
print("Mean attention of first-layer heads by distance back (0 to 3), heads 0.0 and 0.%d" % FIRST)
for i in (0, FIRST):
    print("  0.%d" % i, torch.stack([a0[:, i].diagonal(offset=-d, dim1=-2, dim2=-1)[:, OFF+N:].mean() for d in range(4)]))

# 3. A prediction from 1e. If the route through 0.0 matches the tokens before the query against
# the tokens before a key, it should fail when a token recurs after different predecessors.
# Written before this part was first run: on strings whose second half is the first half in
# shuffled order, head 1.6 should put about 24% (between 20% and 27%) of its attention on the
# successor, near the 22.8% that cutting 0.0 from its keys leaves on exact repeats, and that
# cut should now cost a few points and not eighteen.
print("\n3. Second half shuffled: each token recurs, its predecessors do not")


def run(seq, qp, kp, foil, valid, cut=None):
    b = torch.arange(len(seq))[:, None]
    x = E[seq] + P[:seq.shape[1]]
    q, k, v = (project(norm(x, "blocks.0.ln1"), 0, a) for a in "QKV")
    first = writes(0, attention(q, k), v)
    x = x + first.sum(1) + attn(0, "b_O")
    q, k, v = (project(norm(x, "blocks.1.ln1"), 1, a) for a in "QKV")
    if cut is not None:
        k[:, SECOND] = k[:, SECOND] - (gain(first[:, cut], "blocks.1.ln1") / scale(x)) @ attn(1, "W_K")[SECOND]
    a = attention(q, k)
    final = norm((x + writes(1, a, v).sum(1) + attn(1, "b_O"))[b, qp], "ln_final")
    logits = (final * (U[:, seq[b, kp]] - U[:, foil]).permute(1, 2, 0)).sum(-1)
    return [float(z[valid].mean()) for z in (a[:, SECOND][b, qp, kp], a[:, RUNNER][b, qp, kp], logits)]


first_half = tokens[:, :N]
rows = torch.arange(len(ids))[:, None]
u = torch.arange(N)
rng2 = torch.Generator().manual_seed(4321)
perm = torch.stack([torch.randperm(N, generator=rng2) for _ in ids])
conditions = {"exact repeat": u.expand(len(ids), -1), "shuffled repeat": perm}
for name, order in conditions.items():
    seq = torch.cat([first_half, first_half[rows, order]], 1)
    before_query = seq[:, N-1:2*N-1]
    if OFF:
        seq = torch.cat([torch.full((len(seq), 1), args.start), seq], 1)
    before_first = first_half[rows, (order - 1).clamp(min=0)]
    same_context = (before_query == before_first) & (order > 0)
    valid = order < N - 1
    valid = valid & same_context if name == "exact repeat" else valid & ~same_context
    target, foil = OFF + (order + 1).clamp(max=N-1), first_half[rows, (order + 2) % N]
    print("%s, %d queries" % (name, valid.sum()))
    for cut in (None, 0, FIRST):
        print("  remove %s from the keys of 1.%d: its mass on the successor %.4f, mass of 1.%d %.4f, margin %.4f"
              % ("nothing" if cut is None else "0.%d" % cut, SECOND, *run(seq, OFF + N + u.expand(len(ids), -1), target, foil, valid, cut)[:1],
                 RUNNER, *run(seq, OFF + N + u.expand(len(ids), -1), target, foil, valid, cut)[1:]))
