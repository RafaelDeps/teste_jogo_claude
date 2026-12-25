"""O rosto pintado a mao vai para a cabeca 3D: primeiro a forma se ajusta ao desenho, ponto a ponto, depois a pintura e projetada
de frente e de lado. Medidas em pixels de um desenho de 1024 x 1024, com a mesma camera reta nos dois."""
import bpy, numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
def sv(a,b,v): t=np.clip((v-a)/(b-a),0,1); return t*t*(3-2*t)
def pontos(o): p=np.empty(len(o.data.vertices)*3,'f'); o.data.vertices.foreach_get("co",p); return p.reshape(-1,3).astype('f8')
def poe(o,P): o.data.vertices.foreach_set("co",P.astype('f').ravel()); o.data.update()
def normais(o): p=np.empty(len(o.data.vertices)*3,'f'); o.data.vertices.foreach_get("normal",p); return p.reshape(-1,3).astype('f8')
class Quadro:
    """Camera reta: escala em metros por pixel, altura do meio do desenho."""
    def __init__(s,k,z): s.k,s.z=k,z
    def frente(s,P): return np.stack([P[:,0]/s.k+512,512-(P[:,2]-s.z)/s.k],1)
    def lado(s,P): return np.stack([P[:,1]/s.k+512,512-(P[:,2]-s.z)/s.k],1)
    def mundo(s,uv): uv=np.asarray(uv,float); return (uv[:,0]-512)*s.k, s.z-(uv[:,1]-512)*s.k
def imagem(cam):
    """Imagem em cor linear, linha 0 em cima."""
    i=bpy.data.images.load(cam,check_existing=True); w,h=i.size; a=np.empty(w*h*4,'f'); i.pixels.foreach_get(a); a=a.reshape(h,w,4)[::-1,:,:3].astype('f8'); return np.where(a<=.04045,a/12.92,((a+.055)/1.055)**2.4)
def le(img,uv):
    h,w=img.shape[:2]; u=np.clip(uv[:,0]*w/1024-.5,0,w-1.001); v=np.clip(uv[:,1]*h/1024-.5,0,h-1.001); a,b=u.astype(int),v.astype(int); f,g=(u-a)[:,None],(v-b)[:,None]
    return (img[b,a]*(1-f)+img[b,a+1]*f)*(1-g)+(img[b+1,a]*(1-f)+img[b+1,a+1]*f)*g
def molda(D,V,X,passo=20000,nucleo=lambda r:r):
    """Superficie lisa que leva os pontos D aos deslocamentos V; devolve o deslocamento de X."""
    n,d=D.shape; r=np.linalg.norm(D[:,None]-D[None],axis=2); A=np.zeros((n+d+1,)*2); A[:n,:n]=nucleo(r)+np.eye(n)*1e-6; A[:n,n]=1; A[:n,n+1:]=D; A[n,:n]=1; A[n+1:,:n]=D.T
    B=np.zeros((n+d+1,V.shape[1])); B[:n]=V; W=np.linalg.solve(A,B); S=np.empty((len(X),V.shape[1]))
    for i in range(0,len(X),passo): x=X[i:i+passo]; S[i:i+passo]=nucleo(np.linalg.norm(x[:,None]-D[None],axis=2))@W[:n]+W[n]+x@W[n+1:]
    return S
def apaga(img,areas,voltas=600):
    """Some com um risco do desenho: a area e preenchida pela cor em volta. areas: (u, v, raio u, raio v)."""
    H,W=img.shape[:2]; v,u=np.mgrid[0:H,0:W]; m=np.zeros((H,W),bool); u=u*1024/W; v=v*1024/H
    for a,b,p,q in areas: m|=((u-a)/p)**2+((v-b)/q)**2<1
    y,x=np.where(m); y0,y1,x0,x1=y.min()-2,y.max()+3,x.min()-2,x.max()+3; c=img[y0:y1,x0:x1].copy(); k=m[y0:y1,x0:x1]; c[k]=c[~k].mean(0)
    for _ in range(voltas): c[1:-1,1:-1]=np.where(k[1:-1,1:-1,None],(c[:-2,1:-1]+c[2:,1:-1]+c[1:-1,:-2]+c[1:-1,2:])/4,c[1:-1,1:-1])
    r=img.copy(); r[y0:y1,x0:x1]=c; return r
