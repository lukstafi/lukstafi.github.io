# Same three-layer task as representation-balance-check.py, trained on minibatches with L2-penalty SGD or with AdamW (decoupled decay).
# Question: does a layer's reading strength still match what the previous layer writes, and does it die away on inputs that carry nothing?
import numpy as np, sys
kind,opt,seed=sys.argv[1],sys.argv[2],int(sys.argv[3]); rng=np.random.default_rng(seed)
d,k1,k2,m,B=10,16,16,4,64
U=np.linalg.qr(rng.normal(size=(d,2)))[0]; scale=np.ones(d)
W=[rng.normal(size=s)*.35 for s in((k1,d),(k2,k1),(m,k2))]
lin=kind=='linear'; act=(lambda z:z) if lin else (lambda z:np.maximum(z,0)); der=(lambda z:np.ones_like(z)) if lin else (lambda z:(z>0)*1.)
lam=.01; M=[0*w for w in W]; V=[0*w for w in W]; T=60000; avg=[0*w for w in W]
for t in range(1,T+1):
    X=rng.normal(size=(d,B)); P=U.T@X; Y=np.stack([P[0]*1.5,P[1],np.maximum(P[0]+P[1],0),np.abs(P[1])])+.3*rng.normal(size=(m,B))
    z1=W[0]@X;a1=act(z1);z2=W[1]@a1;a2=act(z2);E=(W[2]@a2-Y)/B
    b2=(W[2].T@E)*der(z2);b1=(W[1].T@b2)*der(z1); G=[b1@X.T,b2@a1.T,E@a2.T]
    if opt=='sgd':
        lr=.03*min(1,2*(1-t/T)); W=[w-lr*(g+lam*w) for w,g in zip(W,G)]
    else:
        lr=1e-3*min(1,2*(1-t/T)); wd=float(sys.argv[4])
        M=[.9*a+.1*g for a,g in zip(M,G)]; V=[.999*a+.001*g*g for a,g in zip(V,G)]
        W=[w-lr*(a/(1-.9**t)/(np.sqrt(v/(1-.999**t))+1e-8)+wd*w) for w,a,v in zip(W,M,V)]
rel=lambda A,C:np.linalg.norm(A-C)/np.linalg.norm(A); o=[]
for l in(0,1):
    R,Q=W[l+1].T@W[l+1],W[l]@W[l].T; o.append(f'full {rel(R,Q):.2f} per-neuron {rel(np.diag(R),np.diag(Q)):.2f}')
N=W[0].T@W[0]; useful=np.trace(U.T@N@U)/2; useless=(np.trace(N)-2*useful)/(d-2)
print(f'{kind:6s} {opt:5s} {" ".join(sys.argv[4:]):4s} seed {seed} | '+' | '.join(o)+f' | reading strength, useless/useful input direction {useless/useful:.1e}')
