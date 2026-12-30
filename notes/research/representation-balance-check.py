# Three-layer net, L2 weight decay. After training compare what layer l writes (W W^T) with what layer l+1 reads (W'^T W').
# Also the first-layer neural feature ansatz: correlation of W1^T W1 with powers of the average gradient outer product.
import numpy as np, sys
kind=sys.argv[1]; seed=int(sys.argv[2]); rng=np.random.default_rng(seed)
d,k1,k2,m,n=10,16,16,4,600
X=rng.normal(size=(d,n))
U=np.linalg.qr(rng.normal(size=(d,2)))[0]
P=U.T@X; Y=np.stack([P[0]*1.5,P[1],np.maximum(P[0]+P[1],0),np.abs(P[1])])+.1*rng.normal(size=(m,n))
W=[rng.normal(size=s)*.35 for s in((k1,d),(k2,k1),(m,k2))]
act=(lambda z:z) if kind=='linear' else (lambda z:np.maximum(z,0))
der=(lambda z:np.ones_like(z)) if kind=='linear' else (lambda z:(z>0)*1.)
lam=.01
def grads(W):
    z1=W[0]@X;a1=act(z1);z2=W[1]@a1;a2=act(z2);E=(W[2]@a2-Y)/n
    b2=(W[2].T@E)*der(z2);b1=(W[1].T@b2)*der(z1)
    return [b1@X.T+lam*W[0],b2@a1.T+lam*W[1],E@a2.T+lam*W[2]],z1,z2
def rel(A,B): return np.linalg.norm(A-B)/np.linalg.norm(A)
def cos(A,B): return (A*B).sum()/np.linalg.norm(A)/np.linalg.norm(B)
def rep(t):
    g,z1,z2=grads(W); out=[]
    for l in(0,1):
        R,Q=W[l+1].T@W[l+1],W[l]@W[l].T; out+= [f'full {rel(R,Q):.1e} diag {rel(np.diag(R),np.diag(Q)):.1e} cos {cos(R,Q):.3f}']
    G=np.zeros((d,d))
    for i in range(n):
        J=W[2]@(der(z2[:,i])[:,None]*W[1])@(der(z1[:,i])[:,None]*W[0]); G+=J.T@J/n
    w,V=np.linalg.eigh(G); w=np.clip(w,0,None); N=W[0].T@W[0]
    print(kind,seed,t,'grad %.1e'%max(np.abs(x).max() for x in g),'|',' | '.join(out),'| NFA cos',' '.join(f'p={p:.2f}:{cos(N,(V*w**p)@V.T):.3f}' for p in(1/3,.5,1)))
rep(0); lr=.05
for t in range(1,50001):
    g=grads(W)[0]
    if t==35000: lr=.01
    W=[w-lr*x for w,x in zip(W,g)]
rep(t)
