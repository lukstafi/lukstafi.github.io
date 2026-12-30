from huggingface_hub import hf_hub_download as d
from concurrent.futures import ThreadPoolExecutor
import os
R={'orig':('EleutherAI/pythia-160m','model.safetensors','50f5173d'),'ws1':('EleutherAI/pythia-160m-weight-seed1-corrected','pytorch_model.bin','2d7b162e'),'ws2':('EleutherAI/pythia-160m-weight-seed2-corrected','pytorch_model.bin','1e1df051'),'ds1':('EleutherAI/pythia-160m-data-seed1','pytorch_model.bin','dfa32dc6')}
def g(k):
    r,f,_=R[k]; o=[d(r,x,local_dir=f'dl/{k}') for x in(f,'config.json','tokenizer.json')]; return k,os.path.getsize(o[0])
with ThreadPoolExecutor(4) as e: print(list(e.map(g,R)))
print(d('NeelNanda/pile-10k','data/train-00000-of-00001-4746b8785c874cc7.parquet',repo_type='dataset',local_dir='dl/pile'))
