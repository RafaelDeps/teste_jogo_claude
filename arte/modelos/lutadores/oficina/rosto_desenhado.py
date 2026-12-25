"""Leva o rosto do desenho para a cabeca do lutador, sem marcar ponto a mao: usa o pontos.json do casa_rosto.py.
uso: blender -b pronto.blend -P rosto_desenhado.py -- pasta saida.blend [forma]     (`forma` para antes da pintura)"""
import sys, os, json; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_]
import bpy, bmesh, math, numpy as np
from projeta import *
a=sys.argv[sys.argv.index("--")+1:]; pasta,saida=a[:2]; J=json.load(open(pasta+"/pontos.json")); q=json.load(open(pasta+"/quadro_rosto.json")); Q=Quadro(q["k"],q["z"]); K=Q.k
o=bpy.data.objects["corpo"]; M,F,L=(np.array(J[n]) for n in("modelo","frente","lado")); v0,v1=J["v"]; Z=lambda v:Q.z-(v-512)*K
base_=lambda n:n.split(".")[0]
for x in list(bpy.data.objects):
    if x.type=='MESH' and base_(x.name) in("brilho","sobrancelha"): bpy.data.objects.remove(x)      # a sobrancelha agora e pintada: a de malha nao seguia a expressao
# Mais pontos so no rosto, para a pintura caber.
queixo=Z(M[152,1]); bm=bmesh.new(); bm.from_mesh(o.data)
for _ in range(2):
    e=[e for e in bm.edges if min(v.co.z for v in e.verts)>queixo-.03 and max(v.co.y for v in e.verts)<.03 and e.calc_length()>.0011]
    bmesh.ops.subdivide_edges(bm,edges=e,cuts=1,use_grid_fill=True,smooth=.4); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
bm.to_mesh(o.data); bm.free()
if os.path.exists(pasta+"/forma.json"):
    fo=json.load(open(pasta+"/forma.json"))
    for x in bpy.data.objects:      # cranio mais estreito e pescoco mais forte, com tudo o que mora neles
        if x.type!='MESH': continue
        X=pontos(x); z=X[:,2]
        if z.max()<queixo-.16 or base_(x.name) in("casaco","gola","regata","pelo"): continue
        X[:,0]*=1-(1-fo["cranio"])*sv(queixo-.02,queixo+.05,z); w=(fo["pescoco"]-1)*sv(queixo-.15,queixo-.09,z)*sv(queixo+.03,queixo-.03,z)*sv(.13,.08,np.abs(X[:,0])); X[:,0]*=1+w; poe(x,X)
P0=pontos(o); ar=BVHTree.FromObject(o,bpy.context.evaluated_depsgraph_get())
def toca(u,v):
    x,z=Q.mundo([(u,v)]); return ar.ray_cast(Vector((x[0],-1,z[0])),Vector((0,1,0)),2)
# ---------- forma
OVAL=[10,338,297,332,284,251,389,356,454,323,361,288,397,365,379,378,400,377,152,148,176,149,150,136,172,58,132,93,234,127,162,21,54,103,67,109]
v=np.arange(v0,v1); pm,pd=np.array(J["perfil_modelo"])[v],np.array(J["perfil_desenho"])[v]; dd=np.where((pm>0)&(pd>0),pd-pm,0.); k=np.hanning(19); dd=np.convolve(np.pad(dd,9,'edge'),k/k.sum(),'valid')   # negativo: vem para a frente
n0,n1=F[168,1],F[2,1]+6; fora=(v<n0-6)|(v>n1); resto=np.interp(v,v[fora],dd[fora]); nariz=dd-resto
# O que muda de uma linha para a outra (labio, queixo) so vale no meio do rosto: levado ate a bochecha vira vinco deitado.
q_=np.hanning(141); calmo=np.convolve(np.pad(resto,70,'edge'),q_/q_.sum(),'valid') if os.path.exists(pasta+"/forma.json") else resto
def fundo(u,w): m=abs(u-512); return float(np.interp(w,v,calmo)*sv(200,80,m)+np.interp(w,v,resto-calmo)*sv(80,40,m)+np.interp(w,v,nariz)*.85*sv(38,9,m))*K
D=[];V=[]; perto=np.median([(toca(*M[i])[0] or Vector((0,9,0))).y for i in OVAL])
for i in range(468):
    h=toca(*M[i])
    if h[0] is None or h[1].y>-.12: continue
    olho=min(np.hypot(*(M[i]-M[j])) for j in(468,473)); esq=OVAL.count(i)
    if olho<9: continue            # dentro da abertura do olho nao ha pele
    f=.9 if esq and os.path.exists(pasta+"/forma.json") else .6 if esq else 1.; D.append(h[0][:]); V.append(((F[i,0]-M[i,0])*K*f,fundo(*M[i]),-(F[i,1]-M[i,1])*K*f))
D,V=np.array(D),np.array(V)
# Um ponto que discorda dos vizinhos e erro de leitura.
r=np.linalg.norm(D[:,None]-D[None],axis=2); viz=np.argsort(r,1)[:,1:7]; ruim=np.linalg.norm(V-np.median(V[viz],1),axis=1); fica=ruim<.0035; D,V=D[fica],V[fica]; print("PECA pontos",len(D),"fora",int((~fica).sum()),"maior mm",(np.abs(V).max(0)*1000).round(1))
# Nuca, orelhas, alto da cabeca e pescoco ficam onde estao.
c=Vector((0,-.01,(Z(M[10,1])+Z(M[2,1]))/2)); X=[]
for az in range(0,360,20):
    for el in(-8,12,35,60,85):
        d=Vector((math.sin(math.radians(az))*math.cos(math.radians(el)),-math.cos(math.radians(az))*math.cos(math.radians(el)),math.sin(math.radians(el)))); h=ar.ray_cast(c+d,-d)
        if h[0] and (h[0].y>-.035 or h[0].z>Z(M[10,1])+.035): X.append(h[0][:])
    d=Vector((math.sin(math.radians(az)),-math.cos(math.radians(az)),0)); h=ar.ray_cast(Vector((0,-.01,queixo-.045))+d,-d); h[0] and X.append(h[0][:])
D=np.concatenate([D,X]); V=np.concatenate([V,np.zeros((len(X),3))]); alivia=lambda D:np.eye(len(D))
def anda(ob,z0,z1):
    X=pontos(ob); i=np.where(X[:,2]>z0)[0]
    if len(i): X[i]+=molda(D,V,X[i])*sv(z0,z1,X[i,2])[:,None]; poe(ob,X)
anda(o,queixo-.045,queixo-.02)
for x in bpy.data.objects:      # o que mora no rosto vai junto
    if x.type=='MESH' and base_(x.name) in("barba","bigode","sobrancelha","argola","brinco") and max(p[2] for p in pontos(x))>queixo-.02: anda(x,queixo-.045,queixo-.02)
# Bochecha: a forma ponto a ponto deixa covinha e vinco que a pintura esconde e a luz do jogo mostra. Alisa so ali e marca a maca do rosto.
def bochecha(X):
    G=Q.frente(X); f=lambda i,a_,b_:np.hypot((G[:,0]-F[i,0])/a_,(G[:,1]-F[i,1])/b_)
    longe=np.min([f(468,74,50),f(473,74,50),f(4,62,70),f(168,60,90),f(13,abs(F[291,0]-F[61,0])*.5+4,34),f(152,75,60)],0)
    return sv(1.,1.40,longe)*sv(F[10,1]+30,F[10,1]+90,G[:,1])*sv(queixo-.01,queixo+.012,X[:,2])*sv(-.080,-.094,X[:,1]-.006)
def linha(X,A,B):
    e=B-A; t=np.clip(((X-A)@e)/(e@e),0,1); return np.linalg.norm(X-A-t[:,None]*e,axis=1)
def maca(X):
    """Osso (1 em cima dele) e o vao embaixo, dos dois lados."""
    r=np.zeros((2,len(X)))
    for s_ in(1,-1):
        for j,(a_,b_) in enumerate(OSSO): r[j]=np.maximum(r[j],np.exp(-(linha(X,a_*(s_,1,1),b_*(s_,1,1))/(.011,.010)[j])**2))
    return r
OSSO=[]
if os.path.exists(pasta+"/forma.json"):
    X=pontos(o); m=bochecha(X); e=np.empty(len(o.data.edges)*2,'i'); o.data.edges.foreach_get("vertices",e); e=e.reshape(-1,2); e=e[(m[e]>0).any(1)]; gr=np.maximum(np.bincount(e.ravel(),minlength=len(X)),1)
    for _ in range(260):
        N_=np.stack([np.bincount(e[:,0],X[e[:,1],c_],len(X))+np.bincount(e[:,1],X[e[:,0],c_],len(X)) for c_ in range(3)],1)/gr[:,None]; X+=(N_-X)*(m*.6)[:,None]
    poe(o,X); ar=BVHTree.FromObject(o,bpy.context.evaluated_depsgraph_get())
    def lado3(u,v): x,z=Q.mundo([(u,v)]); return np.array(ar.ray_cast(Vector((.3,x[0],z[0])),Vector((-1,0,0)),1)[0])
    def frente3(u,v): return np.array(toca(u,v)[0])
    OSSO=[(frente3(512+112,512),lado3(292,486)),(frente3(512+98,592),lado3(285,556))]; k_=maca(X)*m; N_=normais(o); X+=N_*(k_[0]*.0016-k_[1]*.0016*fo.get("vao",1))[:,None]
    if fo.get("lisa"):      # segunda passada, no rosto quase todo: calombo de cinzel antigo e canto do nariz a boca. A ruga fica na pintura.
        G=Q.frente(X); f=lambda i,a_,b_:np.hypot((G[:,0]-F[i,0])/a_,(G[:,1]-F[i,1])/b_); m2=sv(1.,1.5,np.min([f(468,46,24),f(473,46,24),f(2,44,26),f(4,34,44),f(13,abs(F[291,0]-F[61,0])*.5+2,20)],0))*sv(queixo-.01,queixo+.012,X[:,2])*sv(-.070,-.090,X[:,1]); e=np.empty(len(o.data.edges)*2,'i'); o.data.edges.foreach_get("vertices",e); e=e.reshape(-1,2); e=e[(m2[e]>0).any(1)]; gr=np.maximum(np.bincount(e.ravel(),minlength=len(X)),1)
        for _ in range(fo["lisa"]):
            N_=np.stack([np.bincount(e[:,0],X[e[:,1],c_],len(X))+np.bincount(e[:,1],X[e[:,0],c_],len(X)) for c_ in range(3)],1)/gr[:,None]; X+=(N_-X)*(m2*.6)[:,None]
    poe(o,X); print("PECA bochecha",int((m>.5).sum()))
# Osso da mandibula: a borda sai um fio e a carne logo abaixo entra. Sem isso a bochecha escorre para o pescoco e o rosto fica sem canto.
def mandibula_do_perfil():
    """O osso como o desenho de lado mostra, encurtado: a cabeca do modelo e mais rasa que a do desenho."""
    q=L[[152,148,176,149,150,136,172,58,132] if L[454,0]<L[234,0] else [152,377,400,378,379,365,397,288,361]]; r=np.c_[118+(q[:,0]-q[0,0])*.73,q[:,1]]; return np.concatenate([[[100,q[0,1]-10]],r])
MAND=np.zeros((0,2))
if os.path.exists(pasta+"/forma.json"): MAND=np.array(fo.get("mandibula") or mandibula_do_perfil(),float); print("PECA mandibula",MAND.round().astype(int).tolist())
def da_mandibula(X):
    """Distancia em metros ate a linha do osso, vista de lado; negativa abaixo dela."""
    G=Q.lado(X); d=np.full(len(G),1e9); l=np.ones(len(G))
    for a_,b_ in zip(MAND[:-1],MAND[1:]):
        e=b_-a_; t=np.clip(((G-a_)@e)/(e@e),0,1); w=G-a_-t[:,None]*e; r=np.hypot(*w.T); p=r<d; d=np.where(p,r,d); l=np.where(p,np.where(e[0]*w[:,1]-e[1]*w[:,0]>0,-1.,1.),l)
    return d*l*K
if len(MAND):
    X=pontos(o); d=da_mandibula(X); m=sv(.012,.032,np.abs(X[:,0]))*sv(.095,.075,np.abs(X[:,0]))*sv(MAND[-1,1]-8,MAND[-1,1]+50,Q.lado(X)[:,1])
    X[:,0]+=np.sign(X[:,0])*m*(.0016*np.exp(-((d-.005)/.007)**2)-.0075*sv(.001,-.010,d)*sv(-.050,-.016,d)); poe(o,X)
TEM=lambda n,p=0: fo.get(n,p) if os.path.exists(pasta+"/forma.json") else p
OLHOS=[]
for x in bpy.data.objects:
    if x.type=='MESH' and base_(x.name)=="olho":
        X=pontos(x); l=np.sign(X[:,0]-1e-9)
        for s in(1,-1):
            if (l==s).any(): m=X[l==s].mean(0); b=molda(D,V,np.array([m+(0,-.012,0)]))[0]; X[l==s]+=(b[0]*.8,b[1],b[2]*.8)
        poe(x,X); OLHOS.append(x)
print("PECA forma")
if "forma" not in a:
    # ---------- pintura
    FR=imagem(pasta+"/rosto_frente.png"); LD=imagem(pasta+"/rosto_lado.png"); P=pontos(o); Nn=normais(o); fu=Q.frente(P); su=Q.lado(P); ar=BVHTree.FromObject(o,bpy.context.evaluated_depsgraph_get())
    at=o.data.color_attributes["Cor"]; old=np.empty(len(P)*4,'f'); at.data.foreach_get("color",old); old=old.reshape(-1,4)[:,:3].astype('f8')
    frente_=(P[:,1]<-.06)&(np.abs(P[:,0])<.05)&(P[:,2]>queixo+.01)&(P[:,2]<Z(M[10,1])); cola=(P[:,2]>queixo-.13)&(P[:,2]<queixo-.05)&(P[:,1]<-.03)&(np.abs(P[:,0])<.12)
    # O tom fica no meio do caminho entre o desenho e a pele que o corpo ja tinha, e os dois mudam juntos.
    am=np.concatenate([le(FR,F[OVAL]*(1-f)+F[4]*f) for f in(.15,.25,.35,.45,.55)]); CRU=FR; PELE=np.median(am[am.sum(1)>np.median(am.sum(1))*.6],0); TOM=PELE**.3*np.median(old[cola],0)**.7; FR=FR*TOM/PELE; LD=LD*TOM/PELE; print("PECA pele",PELE.round(3),TOM.round(3)); PELE=TOM
    if TEM("plana"): az=sv(.95,.70,FR[...,0]/np.maximum(FR[...,2],1e-6)*PELE[2]/PELE[0]*TOM[0]/TOM[2]*.0+CRU[...,0]/np.maximum(CRU[...,2],1e-6))[...,None]; FR=FR*(1-az)+CRU*az
    FR0=CRU if TEM("plana") else FR.copy()      # o olho fica com a cor do desenho, sem abaixar o brilho
    def brilho(I): l=I.sum(2)/PELE.sum(); return I*(np.where(l>1.12,1.12+(l-1.12)*.35,l)/np.maximum(l,1e-6))[...,None]    # brilho estourado do desenho: quem poe luz e o jogo
    OLHO=(F[[33,133,159,145]].mean(0),F[[263,362,386,374]].mean(0)); perto_olho=lambda uv:np.min([np.hypot((uv[...,0]-c[0])/46,(uv[...,1]-c[1]+12)/40) for c in OLHO],0)
    vv,uu=np.mgrid[0:1024,0:1024]; mo=sv(.95,1.25,perto_olho(np.stack([uu,vv],2).astype(float)))
    if TEM("clara"): mo=np.minimum(mo,sv(1.,1.4,np.min([np.hypot((uu-F[i,0])/22,(vv-F[i,1])/16) for i in(70,63,105,66,107,55,46,53,300,293,334,296,336,285,276,283)],0)))
    if TEM("clara"): cl=sv(1.15,1.6,FR[...,2]/np.maximum(FR[...,0],1e-6)*PELE[0]/PELE[2])*sv(.55,.8,FR.sum(2)/PELE.sum())*sv(1.35,.95,np.min([np.hypot((uu-F[i,0])/22,(vv-F[i,1])/14) for i in(70,63,105,66,107,55,46,53,300,293,334,296,336,285,276,283)],0)); FR=FR*(1-cl*.85)[...,None]+np.array((.86,.87,.90))*(cl*.85)[...,None]
    mo=mo[...,None]; FR=FR*(1-mo)+brilho(FR)*mo; LD=brilho(LD)
    # Olho e sobrancelha sao so do desenho de frente: no de lado somem, senao aparecem duas vezes na tempora.
    ES=[263,362,386,374,446,342]; SO=[300,293,334,296,336,285,276,283]
    if L[454,0]<L[234,0]: ES=[33,133,159,145,226,113]; SO=[70,63,105,66,107,55,46,53]
    tam=[]
    for g,fx,fy in((ES,14,16),(SO,18,16)): q0,q1=L[g].min(0),L[g].max(0); m_=(q0+q1)/2; tam.append((m_[0]+8,m_[1],(q1[0]-q0[0])/2+fx+14,(q1[1]-q0[1])/2+fy))
    if "escorre" in a: tam[0]=(tam[0][0],tam[0][1]+52,tam[0][2]+16,tam[0][3]+66)      # maquiagem que desce na bochecha: so a da frente
    LD=apaga(LD,tam,1500)
    # Mapa do lado: pontos do rosto que o perfil enxerga amarram o desenho de lado no modelo.
    G0=[];G1=[]
    for i in range(468):
        if F[i,0]<512+25 or np.hypot(*(F[i]-F[473]))<12: continue
        h=toca(*F[i])
        if h[0] and h[1].x>.25: G0.append(Q.lado(np.array([h[0][:]]))[0]); G1.append(L[i])
    G0,G1=np.array(G0),np.array(G1); T=G1-G0; r=np.linalg.norm(G0[:,None]-G0[None],axis=2); viz=np.argsort(r,1)[:,1:9]; ok=np.linalg.norm(T-np.median(T[viz],1),axis=1)<14; G0,T=G0[ok],T[ok]
    n=len(G0); lis=np.linalg.lstsq(np.c_[G0,np.ones(n)],T,rcond=None)[0]; print("PECA lado",n,"sobra px",np.abs(T-np.c_[G0,np.ones(n)]@lis).mean().round(1))
    cx=su@lis[:2]+lis[2]; ps=molda(G0,T,su,nucleo=lambda r:r); longe=np.sqrt(((su[:,None,:]-G0[None,::4])**2).sum(2)).min(1) if len(su)<60000 else np.concatenate([np.sqrt(((su[i:i+20000,None]-G0[None,::4])**2).sum(2)).min(1) for i in range(0,len(su),20000)]); m=sv(60,20,longe)[:,None]; G=su+ps*m+cx*(1-m)
    Cf,Cl=le(FR,fu),le(LD,G)
    # Rosto de frente ate onde a pele vira de lado; o resto vem do perfil.
    ov=F[OVAL]; ang=np.arctan2(ov[:,1]-440,ov[:,0]-512); rr=np.hypot(ov[:,0]-512,ov[:,1]-440); od=np.argsort(ang); raio=np.interp(np.arctan2(fu[:,1]-440,fu[:,0]-512),ang[od],rr[od],period=2*math.pi); raz=np.hypot(fu[:,0]-512,fu[:,1]-440)/raio
    alto=sv(500,450,fu[:,1]); wf=(1-sv(.80+.10*alto,.95+.09*alto,raz))*sv(.10,.45,-Nn[:,1])
    # Asa do nariz e canto: de lado so entra onde o perfil ve a bochecha.
    wf=np.maximum(wf,sv(75,60,np.abs(fu[:,0]-512))*(P[:,1]<-.05)*np.maximum(sv(.92,.85,raz),sv(540,600,fu[:,1])))
    # testa: [linha do cabelo no desenho, onde a pintura ja vale inteira], em px: o desenho sobe ate o cabelo em vez de parar no meio da testa.
    TE=TEM("testa"); QB=sv(88,68,np.abs(fu[:,0]-512))*sv(F[17,1]-4,F[17,1]+10,fu[:,1])*(P[:,1]<-.06)*sv(.75,.35,-Nn[:,2])*sv(1.03,.98,raz) if TEM("cavanhaque") else np.zeros(len(P)); TS=sv((TE+[128])[2] if TE else 128,(TE+[128])[2]-26 if TE else 100,np.abs(fu[:,0]-512))*sv(F[10,1]+70,F[10,1]+25,fu[:,1])*(P[:,1]<-.06) if TE else np.zeros(len(P))
    wf=np.maximum(wf,np.maximum(QB,TS)*sv(.10,.45,-Nn[:,1])); TE=TE or [F[10,1]-14,F[10,1]+52]; C=Cl*(1-wf)[:,None]+Cf*wf[:,None]
    if TEM("pescoco_limpo"):
        a0,a1=TEM("pescoco_limpo"); li=sv(queixo+a0,queixo+a0+.010,P[:,2])*sv(queixo+a1+.012,queixo+a1,P[:,2])*sv(.060,.045,P[:,1]); old=old*(1-li)[:,None]+np.median(old[cola],0)*li[:,None]
    gan=PELE/np.median(old[cola],0); pele_=old*gan
    # Onde comeca o cabelo pintado do modelo fica o do modelo.
    escuro=sv(.45,.20,old.sum(1)/max(1e-6,np.median(old[frente_].sum(1)))); pele_=pele_*(1-escuro)[:,None]+old*escuro[:,None]
    # Contorno do rosto no perfil: orelha, cabelo e pescoco ficam fora dele.
    LO=[103,54,21,162,127,234,93,132,58,172,136,150,149,176,148] if L[454,0]<L[234,0] else [332,284,251,389,356,454,323,361,288,397,365,379,378,400,377]
    pl=L[LO]; sg=np.full(len(G),1e9); lado_=np.ones(len(G))
    for a_,b_ in zip(pl[:-1],pl[1:]):
        e=b_-a_; tt=np.clip(((G-a_)@e)/(e@e),0,1); dv=G-a_-tt[:,None]*e; d_=np.hypot(*dv.T); perto_=d_<sg; sg=np.where(perto_,d_,sg); lado_=np.where(perto_,np.sign(e[0]*(G[:,1]-a_[1])-e[1]*(G[:,0]-a_[0])),lado_)
    sg=sg*lado_       # positivo do lado do nariz
    dentro=np.where(wf>.5,1,sv(14,52,sg))*(1-sv(.99,1.08,raz)*sv(560,640,fu[:,1]))*sv(TE[0],TE[1],fu[:,1])*(P[:,1]<.02)*sv(.35,.0,Nn[:,1]*(np.abs(P[:,0])<.04))
    # Fio de cabelo ou contorno preto que cairia na pele, fora de olho, sobrancelha e boca, vira pele.
    lum=C.sum(1)/PELE.sum(); trac=np.minimum(np.min([np.hypot((fu[:,0]-F[i,0])/a_,(fu[:,1]-F[i,1])/b_) for i,a_,b_ in((468,72,72),(473,72,72),(13,72,40),(2,50,30))],0),np.min([np.hypot((fu[:,0]-F[i,0])/20,(fu[:,1]-F[i,1])/16) for i in(70,63,105,66,107,55,46,53,300,293,334,296,336,285,276,283)],0)); borda=np.maximum(sv(.80,.92,raz),sv(110,70,sg)*(wf<.5)); risco=np.maximum(sv(.34,.18,lum)*sv(.70,.85,raz),sv(.75,.50,lum)*borda)*sv(1,1.25,trac); jaw=sv(.90,.97,raz)*sv(590,640,fu[:,1])*(1-QB); risco=risco*(1-QB)*(1-TS); C=C*(1-jaw)[:,None]+PELE*.90*jaw[:,None]; C=C*(1-risco[:,None])+PELE*.85*risco[:,None]
    if TEM("ruga"):       # resto de cabelo grisalho do perfil na tempora
        ci=sv(1.08,1.30,C[:,2]/np.maximum(C[:,0],1e-6)*PELE[0]/PELE[2])*sv(.6,.3,wf)*sv(1.0,1.3,trac); C=C*(1-ci)[:,None]+PELE*.97*ci[:,None]
    if OSSO:       # bochecha limpa: o resto de tinta do perfil sai, a maca pega luz e o vao embaixo pega sombra quente
        b_=bochecha(P); lm=C.sum(1)/PELE.sum(); lim=np.maximum(sv(.93,.66,wf),sv(.55,.80,lm)*.55)*b_*(1-fo.get("ruga",0)); C=C*(1-lim)[:,None]+PELE*lim[:,None]
        if TEM("ruga"):
            e=np.empty(len(o.data.edges)*2,'i'); o.data.edges.foreach_get("vertices",e); e=e.reshape(-1,2); e=e[(b_[e]>0).any(1)]; gr=np.maximum(np.bincount(e.ravel(),minlength=len(P)),1); azul=sv(1.05,.75,C[:,0]/np.maximum(C[:,2],1e-6)*PELE[2]/PELE[0]*1.6); g_=C*(1-azul)[:,None]+PELE*azul[:,None]
            for _ in range(90): g_=g_+(np.stack([np.bincount(e[:,0],g_[e[:,1],c_],len(P))+np.bincount(e[:,1],g_[e[:,0],c_],len(P)) for c_ in range(3)],1)/gr[:,None]-g_)*(b_>0)[:,None]*.8
            C=C*(1+(np.clip(PELE*.97/np.maximum(g_,1e-6),.7,2.2)-1)*(b_*.80*(1-azul))[:,None]); lm=C.sum(1)/PELE.sum()
        k_=maca(P)*b_*sv(.25,.6,lm); C=C*(1+k_[0]*.07-0)[:,None]*(1-k_[1][:,None]*np.array((.16,.27,.25)))
    if TEM("forca"):       # traco e sombra da arte: a luz do jogo lava a pintura, entao ela entra mais funda no rosto da frente
        l_=np.clip(C.sum(1)/PELE.sum(),.02,3); wz=wf*sv(.80,1.05,C[:,0]/np.maximum(C[:,2],1e-6)); C=C*(np.where(l_<1,l_**(TEM("forca")*wz),l_**(TEM("forca")*.35*wz)))[:,None]
    if TEM("lado_liso"): k_=TEM("lado_liso")*sv(.75,.25,wf)*sv(F[2,1]+90,F[2,1]+40,fu[:,1]); C=C*(1-k_)[:,None]+PELE*.98*k_[:,None]      # risco do perfil na tempora e na bochecha vira rachadura
    # Lateral do nariz: a frente so escorre ali; fica a pele com sombra leve.
    nl=sv(.50,.22,-Nn[:,1])*sv(70,45,np.abs(fu[:,0]-512))*sv(F[6,1],F[195,1],fu[:,1])*sv(F[2,1]+14,F[2,1]+2,fu[:,1]); C=C*(1-nl[:,None])+PELE*np.array((.90,.80,.78))*nl[:,None]
    C=C*(1-.80*QB*sv(1.05,.80,np.hypot((fu[:,0]-512)/66,(fu[:,1]-F[152,1]+4)/40)))[:,None]
    dentro=np.maximum(dentro,QB*sv(queixo-.006,queixo+.004,P[:,2])); C=C*dentro[:,None]+pele_*(1-dentro)[:,None]; sob=sv(-.35,-.75,Nn[:,2])*sv(queixo-.045,queixo-.02,P[:,2])*sv(queixo+.045,queixo+.012,P[:,2])*sv(.0,-.04,P[:,1]); C*=1-sob[:,None]*np.array((.36,.46,.44))
    if os.path.exists(pasta+"/forma.json"):      # sombra no pescoco logo abaixo da mandibula: sem ela o queixo derrete no pescoco visto de lado
        ab=np.maximum(sv(1.0,1.05,raz)*sv(1.42,1.12,raz)*sv(620,680,fu[:,1])*sv(.05,.3,-Nn[:,1]),sv(4,-10,sg)*sv(-80,-22,sg)*(wf<.5))*sv(queixo+.045,queixo+.022,P[:,2])*sv(queixo-.075,queixo-.03,P[:,2])*sv(.05,.01,P[:,1])*(1-dentro)
        if len(MAND): d=da_mandibula(P); ab=np.maximum(ab*.5,sv(.001,-.006,d)*sv(-.045,-.010,d)*sv(.10,.08,np.abs(P[:,0]))*sv(MAND[-1,1],MAND[-1,1]+50,su[:,1])*(P[:,1]<.0))
        C*=1-ab[:,None]*np.array((.28,.38,.36))
    at.data.foreach_set("color",np.concatenate([np.clip(C,0,1),np.ones((len(C),1))],1).astype('f').ravel())
    for x in OLHOS:
        bpy.context.view_layer.objects.active=x; m=x.modifiers.new("s",'SUBSURF'); m.levels=2 if len(x.data.vertices)<4000 else 1; m.subdivision_type='SIMPLE'; bpy.ops.object.modifier_apply(modifier="s"); c=np.clip(le(FR0,Q.frente(pontos(x)))*TEM("olho",1.),0,1); at=x.data.color_attributes.get("Cor")
        if at and at.domain!='POINT': x.data.color_attributes.remove(at); at=None
        at=at or x.data.color_attributes.new("Cor",'FLOAT_COLOR','POINT'); at.data.foreach_set("color",np.concatenate([c,np.ones((len(c),1))],1).astype('f').ravel()); x.data.color_attributes.active_color=at
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(saida),compress=True); print("PRONTO",len(o.data.vertices))
