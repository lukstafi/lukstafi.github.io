# Fixed before any result was seen (30 Dec 2026).
LAYER=6; SEQ=128; NSEQ=16384; SKIP=8          # layer index 6 of 0..11; first 8 tokens of a window ignored
TOPQ=2048                                      # about the top 0.1% of ~2M tokens: a neuron's "strong" band
KCTX=100                                       # contexts per neuron, at most 1 per window, 3 per document, no repeated 4-gram
import os,torch,numpy as np
os.environ['HF_HUB_OFFLINE']='1'
HERE=os.path.dirname(os.path.abspath(__file__)); DEV='mps'
def tokens():
    f=f'{HERE}/tok.npz'
    if not os.path.exists(f):
        import pyarrow.parquet as pq
        from tokenizers import Tokenizer
        T=Tokenizer.from_file(f'{HERE}/dl/orig/tokenizer.json')
        txt=pq.read_table(f'{HERE}/dl/pile/data/train-00000-of-00001-4746b8785c874cc7.parquet')['text'].to_pylist()
        W=[];D=[]
        for i,e in enumerate(T.encode_batch([x[:20000] for x in txt])):
            ids=e.ids
            for k in range(min(4,len(ids)//SEQ)): W.append(ids[k*SEQ:(k+1)*SEQ]); D.append(i)
        W=np.array(W,dtype=np.int32);D=np.array(D); p=np.random.default_rng(0).permutation(len(W))[:NSEQ]
        np.savez(f,W=W[p],D=D[p])
    z=np.load(f); return z['W'],z['D']
def model(net):
    from transformers import AutoModelForCausalLM
    m=AutoModelForCausalLM.from_pretrained(f'{HERE}/dl/{net}',dtype=torch.float32).gpt_neox
    m.layers=m.layers[:LAYER+1]; return m.to(DEV).eval()
def run(net,bs=128,n=None):
    W,D=tokens(); m=model(net); box={}
    m.layers[LAYER].mlp.act.register_forward_hook(lambda a,b,o:box.__setitem__('a',o))
    m.layers[LAYER].register_forward_hook(lambda a,b,o:box.__setitem__('h',o[0] if isinstance(o,tuple) else o))
    with torch.inference_mode():
        for s in range(0,n or len(W),bs):
            x=torch.tensor(W[s:s+bs],dtype=torch.long,device=DEV); m(x,use_cache=False); yield s,box['a'],box['h']
