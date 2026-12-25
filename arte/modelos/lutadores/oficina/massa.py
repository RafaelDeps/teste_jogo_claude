"""Escultura por volume: formas simples fundidas umas nas outras, para osso, pedra e bicho. As contas sao distancias (negativo dentro)."""
from comum import *
import numpy as np
def capsula(p,a,b,r0,r1=None):
    """Bastao de ponta redonda, que pode afinar."""
    r1=r0 if r1 is None else r1; X,Y,Z=p; ax,ay,az=a; d=np.array(b,float)-np.array(a,float); q=max(1e-9,float(d@d)); t=np.clip(((X-ax)*d[0]+(Y-ay)*d[1]+(Z-az)*d[2])/q,0,1)
    return np.sqrt((X-ax-d[0]*t)**2+(Y-ay-d[1]*t)**2+(Z-az-d[2]*t)**2)-(r0+(r1-r0)*t)
def ovo(p,c,r,giro=0.0):
    """Elipsoide; giro em graus em volta de x."""
    X,Y,Z=p; x,y,z=X-c[0],Y-c[1],Z-c[2]; g=math.radians(giro); y,z=y*math.cos(g)+z*math.sin(g),-y*math.sin(g)+z*math.cos(g); k=np.sqrt((x/r[0])**2+(y/r[1])**2+(z/r[2])**2); return (k-1)*min(r)
def funde(a,b,k=.01): h=np.clip(.5+.5*(b-a)/k,0,1); return b+(a-b)*h-k*h*(1-h)
def fura(a,b,k=.006): return -funde(-a,b,k)
def massa(nome,f,de,ate,passo,mat):
    """Malha onde f(x,y,z)=0 dentro da caixa."""
    import openvdb
    n=[int((b-a)/passo)+1 for a,b in zip(de,ate)]; g=np.meshgrid(*[np.linspace(a,a+passo*(k-1),k,dtype=np.float32) for a,k in zip(de,n)],indexing='ij'); v=f(*g).astype(np.float32)
    G=openvdb.FloatGrid(1.0); G.copyFromArray(v); pts,quads=G.convertToQuads(0.0); pts=pts*passo+np.array(de); o=obj(nome,[tuple(p) for p in pts],[tuple(int(i) for i in q) for q in quads],mat); return o
