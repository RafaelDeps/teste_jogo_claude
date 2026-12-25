"""Passe comum do estilo novo (014): tira a cabeca antiga, poe a nova, alisa pano e pele em planos grandes, apaga costura miuda.
Cada lutador tem um cara.py com a cabeca e um dicionario FICHA; `refaz` abre o pronto.blend dele e grava novo.blend."""
from comum import *
import numpy as np, re
from mathutils.kdtree import KDTree
sc=bpy.context.scene
def nome(o): return re.sub(r"(\.\d+)?(_R)?(\.\d+)?$","",o.name)
def coordenadas(me): a=np.empty(len(me.vertices)*3,np.float32); me.vertices.foreach_get("co",a); return a.reshape(-1,3).astype(np.float64)
def grava(me,P): me.vertices.foreach_set("co",P.astype(np.float32).ravel()); me.update()
def arestas(me): a=np.empty(len(me.edges)*2,np.int32); me.edges.foreach_get("vertices",a); return a.reshape(-1,2)
def media(X,E,g,n): return np.stack([np.bincount(E[:,0],X[E[:,1],k],n)+np.bincount(E[:,1],X[E[:,0],k],n) for k in range(X.shape[1])],1)/g[:,None]
def alisa(o,voltas,passo=.6,trava=None):
    """Tira ruga fina sem encolher (vai e volta). trava(co) de 0 a 1 segura onde a forma nao pode mudar."""
    me=o.data; P=coordenadas(me); E=arestas(me); n=len(P); g=np.maximum(1,np.bincount(E.ravel(),minlength=n)); w=1.0
    # A beira solta do pano fica onde esta.
    k=np.zeros(len(E),np.int32); le=np.empty(len(me.loops),np.int32); me.loops.foreach_get("edge_index",le); k=np.bincount(le,minlength=len(E)); beira=np.zeros(n,bool); beira[E[k<2].ravel()]=True; w=np.where(beira,.15,1.0)
    if trava: w=w*np.array([1-trava(v.co) for v in me.vertices])
    for i in range(voltas): P=P+(media(P,E,g,n)-P)*(passo*w)[:,None]; P=P-(media(P,E,g,n)-P)*(passo*1.03*w)[:,None]
    grava(me,P)
def planos(o,voltas=8,abre=22,trava=None):
    """Faz a superficie quebrar em planos largos, como escultura de personagem: media das normais so entre vizinhas parecidas."""
    me=o.data; me.calc_loop_triangles(); T=np.empty(len(me.loop_triangles)*3,np.int32); me.loop_triangles.foreach_get("vertices",T); T=T.reshape(-1,3); P=coordenadas(me); n=len(P); cosmin=math.cos(math.radians(abre)); P0=P.copy()
    # Faces vizinhas por aresta.
    ar=np.sort(np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]),axis=1); f=np.tile(np.arange(len(T)),3); ch=ar[:,0].astype(np.int64)*n+ar[:,1]; od=np.argsort(ch,kind="stable"); ch,f=ch[od],f[od]; ig=ch[1:]==ch[:-1]; A,B=f[:-1][ig],f[1:][ig]
    def norm(P): N=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]); a=np.linalg.norm(N,axis=1); return N/np.maximum(a,1e-12)[:,None],a
    N,a=norm(P); M=N.copy()
    for _ in range(voltas*3):
        w=np.clip(((M[A]*M[B]).sum(1)-cosmin)/(1-cosmin),0,1)**.5; S=M*a[:,None]
        for k in range(3): S[:,k]+=np.bincount(A,w*a[B]*M[B,k],len(T))+np.bincount(B,w*a[A]*M[A,k],len(T))
        M=S/np.maximum(np.linalg.norm(S,axis=1),1e-12)[:,None]
    q=np.maximum(1,np.bincount(T.ravel(),minlength=n)); tr=np.array([1-trava(v.co) for v in me.vertices]) if trava else 1.0
    for _ in range(voltas):
        c=P[T].mean(1); D=np.zeros_like(P)
        for j in range(3): d=((c-P[T[:,j]])*M).sum(1)[:,None]*M; D+=np.stack([np.bincount(T[:,j],d[:,k],n) for k in range(3)],1)
        P=P+(D/q[:,None])*(tr[:,None] if trava else 1.0)
    P=P0+np.clip(P-P0,-.004,.004); grava(me,P)
def limpa_cor(o,voltas=12):
    """Apaga o chuvisco da cor pintada nos pontos; o desenho grande fica."""
    at=o.data.color_attributes.get("Cor")
    if not at or at.domain!='POINT': return
    n=len(o.data.vertices); C=np.empty(n*4,np.float32); at.data.foreach_get("color",C); C=C.reshape(-1,4).astype(np.float64); E=arestas(o.data); g0=np.maximum(1,np.bincount(E.ravel(),minlength=n))
    for _ in range(voltas):
        d=np.abs(C[E[:,0],:3]-C[E[:,1],:3]).sum(1); w=np.exp(-(d/.16)**2); g=np.bincount(E[:,0],w,n)+np.bincount(E[:,1],w,n)+1
        C[:,:3]=np.stack([C[:,k]+np.bincount(E[:,0],w*C[E[:,1],k],n)+np.bincount(E[:,1],w*C[E[:,0],k],n) for k in range(3)],1)/g[:,None]
    at.data.foreach_set("color",C.astype(np.float32).ravel())
def funde_cor(o,f):
    """Troca a cor de cada ponto por f(ponto, normal, cor)."""
    nor=[v.normal.copy() for v in o.data.vertices]; at=o.data.color_attributes["Cor"]; q=[tuple(x.color[:3]) for x in at.data]; colore(o,lambda v:f(v.co,nor[v.index],q[v.index]))
def cobre(mat,f):
    """Pinta ponto a ponto todas as pecas de um material: f(ponto, objeto) devolve a cor. O material tem que estar no VERT das tintas."""
    for o in sc.objects:
        if o.type=='MESH' and any(m and m.name==mat for m in o.data.materials): colore(o,lambda v,o=o:f(v.co,o))
def refaz(pasta,cara,tira=(),pescoco=1.49,emenda=.045,liso={},plano={},cores_novas={},pele_corpo=None,escala=1.0,desloca=(0,0,0),gira=None,antes=None,depois=None,sem_cabeca=False,raio=.22,trapezio=.6,garganta=.064):
    """tira: nomes de pecas que saem. liso/plano: voltas por peca ('*' vale para as outras). pele_corpo: cor da pele, ou funcao (co, normal, cor)."""
    bpy.ops.wm.open_mainfile(filepath=pasta+"/pronto.blend"); global sc; sc=bpy.context.scene
    for m in bpy.data.materials: MAT[m.name]=m
    O=[o for o in sc.objects if o.type=='MESH']; olhos=[o for o in O if nome(o)=="olho"]; ce=lambda o:sum(((o.matrix_world@v.co) for v in o.data.vertices),Vector())/len(o.data.vertices)
    for o in O:
        if o.matrix_world!=Matrix(): o.data.transform(o.matrix_world); o.matrix_world=Matrix()
    if olhos: m=sum((ce(o) for o in olhos),Vector())/len(olhos); print("OLHOS antigos",[tuple(round(x,4) for x in ce(o)) for o in olhos])
    corpo=bpy.data.objects["corpo"]
    if antes: antes()
    fora=set(tira)|({"olho","brilho","cabelo","sobrancelha"} if not sem_cabeca else set())
    for o in list(sc.objects):
        if o.type=='MESH' and (nome(o) in fora or (nome(o),o.data.materials[0].name if o.data.materials else "") in fora): bpy.data.objects.remove(o)
    cores(cores_novas)
    # Alisa e quebra em planos; o que esta preso em cima (fivela, debrum) anda junto.
    GRANDE=set(liso)|set(plano); mudou=[]
    for o in [o for o in sc.objects if o.type=='MESH']:
        n=nome(o); a,b=liso.get(n,liso.get("*",0) if len(o.data.vertices)>5000 else 0),plano.get(n,plano.get("*",0) if len(o.data.vertices)>5000 else 0)
        if not(a or b): continue
        P0=coordenadas(o.data)
        if a: alisa(o,a)
        if b: planos(o,b)
        mudou.append((P0,coordenadas(o.data)-P0)); limpa_cor(o); o["alisado"]=1
    if mudou:
        P0=np.concatenate([a for a,_ in mudou]); D=np.concatenate([b for _,b in mudou]); s=max(1,len(P0)//60000); P0,D=P0[::s],D[::s]; k=KDTree(len(P0)); [k.insert(p,i) for i,p in enumerate(P0)]; k.balance()
        for o in sc.objects:
            if o.type=='MESH' and not o.get("alisado"):
                for v in o.data.vertices:
                    q=k.find_n(v.co,4); w=sum(1/(d+.002) for _,_,d in q); d0=q[0][2]
                    if d0<.03: v.co+=sum((Vector(D[i])/(d+.002) for _,i,d in q),Vector())/w*suave(.03,.012,d0)
    if pele_corpo:
        if not callable(pele_corpo): b=linear(pele_corpo); f=lambda co,no,c:b
        else: f=pele_corpo
        if "Cor" not in corpo.data.color_attributes: colore(corpo,lambda v:(1,1,1))
        funde_cor(corpo,f)
    if not sem_cabeca:
        c,olhos_,outros=cara(); M=Matrix.Translation(m+Vector(desloca))@(Matrix.Rotation(math.radians(gira[0]),4,gira[1]) if gira else Matrix())@Matrix.Scale(escala,4); c.poe(corpo,M,pescoco,emenda,olhos_+outros,raio=raio,trapezio=trapezio,garganta=garganta)
    elif cara: cara()
    if depois: depois()
    print("PRONTO novo",sum(len(o.data.polygons) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=pasta+"/novo.blend",compress=True)
def encosta(nomes,folga=.003,alvo="corpo"):
    """Empurra faixa, lenco ou oculos para fora da pele nova."""
    ar=arvore(sc.objects[alvo])
    for o in sc.objects:
        if o.type=='MESH' and nome(o) in nomes:
            for v in o.data.vertices:
                h=ar.find_nearest(v.co)
                if h[0]: k=(v.co-h[0]).dot(h[1]); v.co+=h[1]*max(0,folga-k)
def aperta(nomes,fx,fy,yc,dz=0.0):
    """Estreita uma peca em volta do eixo (0, yc)."""
    for o in sc.objects:
        if o.type=='MESH' and nome(o) in nomes:
            for v in o.data.vertices: v.co.x*=fx; v.co.y=yc+(v.co.y-yc)*fy; v.co.z+=dz
def principal(pasta,cara,**k):
    """uso: blender -b --factory-startup -P cara.py -- novo | saida.png (so a cabeca, sem o corpo)"""
    import sys
    if sys.argv[-1]=="novo": refaz(pasta,cara,**k); return
    [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]; cores(k.get("cores_novas",{})); c,O,r=cara(); from retrato import foto; foto(sys.argv[-1],560,620,(0,0,-.01),.42,[(0,0),(40,0),(-45,0),(180,0)])
