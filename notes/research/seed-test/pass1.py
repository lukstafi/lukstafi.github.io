import sys; from common import *
net=sys.argv[1]; W,D=tokens(); top=None; cnt=0
for s,a,h in run(net,256):
    a=a[:,SKIP:].reshape(-1,a.shape[-1]).float()                       # positions x neurons
    idx=(torch.arange(a.shape[0],device=DEV)//(SEQ-SKIP)+s)*SEQ+torch.arange(a.shape[0],device=DEV)%(SEQ-SKIP)+SKIP
    v,i=a.topk(TOPQ if a.shape[0]>TOPQ else a.shape[0],dim=0); p=idx[i]; cnt+=a.shape[0]
    if top is None: top=(v,p)
    else:
        V=torch.cat([top[0],v]);P=torch.cat([top[1],p]); v,i=V.topk(TOPQ,dim=0); top=(v,P.gather(0,i))
np.savez(f'top_{net}.npz',v=top[0].cpu().numpy(),p=top[1].cpu().numpy()); print(net,cnt,'positions; band =',round(100*TOPQ/cnt,3),'%')
