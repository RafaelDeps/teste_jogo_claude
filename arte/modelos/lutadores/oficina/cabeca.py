"""Cabeca estilizada (014): parte da base CC0 estilizada e e esculpida por uma ficha de medidas. Tudo em metros, com a origem no
meio dos olhos, frente -Y e +X a esquerda da pessoa. Quem monta o lutador da a ficha, a pintura e o lugar da cabeca antiga."""
from comum import *
import numpy as np
from mathutils import noise
from mathutils.kdtree import KDTree
AQUI=os.path.dirname(os.path.abspath(__file__))+"/"
PADRAO=dict(homem=0.0, tam=.86, largo=1.0, alto=1.0, fundo=1.0,
    cranio=1.0, cranio_z=.90, testa=0.0, sobrolho=0.0, tempora=0.0,          # testa: para a frente; sobrolho: osso da sobrancelha
    maca=.004, bochecha=.003, queixada=1.0, queixo=1.0, queixo_z=0.0, queixo_y=0.0, papada=0.0,
    olho=1.0, abre=1.0, afasta=0.0, inclina=5.0, palpebra=6.0, baixa=0.0, saco=0.0, fundo_olho=0.0,   # graus
    baixo=1.0, nariz=1.0, nariz_l=1.0, nariz_z=0.0, nariz_y=0.0, ponte=0.0, gancho=0.0, arrebita=0.0, asa=1.0,
    boca=1.0, boca_z=0.0, labio=1.0, canto_e=0.0, canto_d=0.0, orelha=.66, pescoco=1.0, plano=1.0)
def sv(a,b,v): t=np.clip((v-a)/(b-a),0,1); return t*t*(3-2*t)
def bola(Q,c,r):
    """Peso liso em volta de c: r pode ter um raio por eixo."""
    d=np.sqrt((((Q-np.array(c))/np.array(r if hasattr(r,"__len__") else (r,)*3))**2).sum(1)); t=np.clip(1-d,0,1); return t*t*(3-2*t)
def tabela(z,t): z0,v=zip(*t); return np.interp(z,z0,v)
def gira(P,c,eixo,graus,w):
    """Gira em volta de um eixo que passa por c, cada ponto pelo seu peso."""
    a=np.radians(graus)*w; k=np.array(eixo,float); k/=np.linalg.norm(k); r=P-c; co,si=np.cos(a)[:,None],np.sin(a)[:,None]
    return c+r*co+np.cross(k,r)*si+k*(r@k)[:,None]*(1-co)
class Cabeca:
    def __init__(s,**ficha):
        F=dict(PADRAO); assert set(ficha)<=set(F),set(ficha)-set(F); F.update(ficha); s.F=F; h=F["homem"]
        with bpy.data.libraries.load(AQUI+"base_estilo.blend") as (a,b): b.objects=["ela","ele"]
        ela,ele=sorted(b.objects,key=lambda o:o.name!="ela"); v=lambda o:np.array([p.co[:] for p in o.data.vertices]); m=lambda o:np.array((0,o["olho"][1],o["olho"][2])); fe,ho=v(ela)-m(ela),v(ele)-m(ele)
        Q=fe*(1-h)+ho*h; s.ex=ela["olho"][0]*(1-h)+ele["olho"][0]*h; s.r=ela["raio"]; s.lab=[a*(1-h)+b*h for a,b in((-.0688,-.0725),(-.0843,-.0904),(-.1045,-.1190))]
        s.ny=(-.0466*(1-h)-.0447*h); s.chin=-.109*(1-h)-.128*h; P=s.esculpe(Q.copy(),Q)
        vale=Q[:,2]>-.232; vale&=np.abs(Q[:,0])<.155
        bm=bmesh.new(); bm.from_mesh(ela.data); bm.verts.ensure_lookup_table(); ca=bm.verts.layers.float_vector.new("base")
        for i,p in enumerate(bm.verts): p.co=P[i]; p[ca]=Q[i]
        bmesh.ops.delete(bm,geom=[p for i,p in enumerate(bm.verts) if not vale[i]],context='VERTS'); me=bpy.data.meshes.new("cabeca"); bm.to_mesh(me); bm.free()
        me.materials.clear(); o=bpy.data.objects.new("cabeca",me); bpy.context.scene.collection.objects.link(o); [bpy.data.objects.remove(x) for x in(ela,ele)]
        for p in me.polygons: p.use_smooth=True
        mod(o,'SUBSURF',levels=2); s.o=o; s.P=np.array([p.co[:] for p in o.data.vertices]); s.Q=np.array([a.vector[:] for a in o.data.attributes["base"].data]); s.ar=arvore(o)
    # ---------- escultura
    def esculpe(s,P,Q):
        F=s.F; x,y,z=Q.T; ax=np.abs(x); lado=np.sign(x); frente=sv(-.02,-.10,y); ex,r=s.ex,s.r
        L1,L2,L3=s.lab; orelha=sv(.086,.098,ax)*sv(-.118,-.085,y)*sv(-.12,-.09,z)
        # Larguras por altura: cranio, tempora, macas, queixada, queixo.
        k=tabela(z,((-.24,F["pescoco"]),(s.chin-.045,F["pescoco"]),(s.chin-.004,F["queixo"]),(s.chin+.020,.5*F["queixo"]+.5*F["queixada"]),(s.chin+.045,F["queixada"]),(-.045,.6+.4*F["queixada"]),(-.02,1),(.02,1-F["tempora"]),(.06,1-.3*F["tempora"]),(.10,F["cranio"]),(.2,F["cranio"])))
        P[:,0]*=k*F["largo"]*(1-orelha)+orelha; P[:,1]+=(k-1)*.25*np.where(z<-.05,1,0)*0
        P[:,0]+=orelha*lado*.092*(k*F["largo"]-1)
        # Orelha menor, presa no mesmo lugar.
        c=np.stack([lado*.090*F["largo"]*np.ones_like(x),np.full_like(x,-.012),np.full_like(x,-.020)],1); P+=((c+(P-c)*F["orelha"])-P)*orelha[:,None]
        q=orelha*sv(.098,.125,ax); P[:,0]-=lado*.010*q
        # Testa, osso da sobrancelha, macas, bochecha.
        P[:,1]-=F["testa"]*frente*sv(.02,.07,z)*sv(.17,.09,z)
        P[:,1]-=F["sobrolho"]*(bola(np.stack([ax,y,z],1),(ex*.95,-.055,.034),(.052,.07,.022)))
        w=bola(np.stack([ax,y,z],1),(.066,-.045,-.030),(.034,.050,.024)); P[:,1]-=F["maca"]*.7*w; P[:,0]+=lado*F["maca"]*.9*w
        w=bola(np.stack([ax,y,z],1),(.060,-.035,-.072),(.030,.055,.030)); P[:,0]-=lado*F["bochecha"]*1.2*w; P[:,1]+=F["bochecha"]*w
        # Queixo e papada.
        w=sv(L3+.012,s.chin+.008,z)*sv(.052,.022,ax)*sv(-.005,-.04,y)*sv(s.chin-.05,s.chin-.012,z); P[:,2]+=F["queixo_z"]*w; P[:,1]-=F["queixo_y"]*w
        w=bola(Q,(0,-.035,s.chin-.020),(.060,.060,.045)); P[:,2]-=F["papada"]*w; P[:,1]-=F["papada"]*.6*w
        # Nariz: medidas em volta da raiz do nariz, junto do rosto.
        n=sv(.034,.019,ax+np.where(z>-.02,.010,0))*sv(-.076,-.062,z)*sv(.018,-.008,z)*sv(-.046,-.058,y); c=np.array((0,-.056,-.028)); d=P-c; e=np.stack([d[:,0]*F["nariz_l"]*F["nariz"],d[:,1]*(F["nariz"]+F["nariz_y"]),d[:,2]*F["nariz"]],1); P+=(e-d)*n[:,None]
        P[:,2]+=F["nariz_z"]*n*sv(-.01,-.035,z); w=bola(Q,(0,-.066,-.012),(.018,.030,.030)); P[:,1]-=F["ponte"]*w
        w=bola(Q,(0,-.080,-.028),(.016,.030,.018)); P[:,1]-=F["gancho"]*w; w=bola(Q,(0,-.092,s.ny),(.022,.030,.022)); P[:,2]+=F["arrebita"]*w
        w=bola(np.stack([ax,y,z],1),(.017,-.072,-.050),(.014,.020,.014)); P[:,0]*=1+(F["asa"]-1)*w
        # Boca: largura, volume dos labios, cantos.
        yb=-.074; w=np.clip(1.5*bola(Q,(0,yb,L2),(.062,.055,.036)),0,1); P[:,0]*=1+(F["boca"]-1)*w; P[:,2]+=F["boca_z"]*bola(Q,(0,yb,L2),(.060,.060,.050))
        w=sv(.034,.018,ax)*sv(L3-.004,L3+.007,z)*sv(L1+.005,L1-.004,z)*sv(-.035,-.05,y); m=np.where(z>L2,L2,L2); P[:,2]+=(z-m)*(F["labio"]-1)*w; P[:,1]-=.0045*(F["labio"]-1)*w
        for l,q in((1,F["canto_e"]),(-1,F["canto_d"])):
            w=bola(np.stack([x*l,y,z],1),(.027,-.055,L2),(.022,.040,.020)); P[:,2]+=q*w; P[:,1]+=.35*abs(q)*w; w=bola(np.stack([x*l,y,z],1),(.044,-.045,L2+.022),(.022,.040,.020)); P[:,2]+=.5*q*w; P[:,1]-=.4*max(0,q)*w
        P[:,2]=np.where(z>.045,.045+(P[:,2]-.045)*F["cranio_z"],P[:,2]); P[:,2]=np.where(P[:,2]<-.02,-.02+(P[:,2]+.02)*F["baixo"],P[:,2]); P[:,2]*=F["alto"]; P[:,1]=np.where(True,(P[:,1]+.0)*F["fundo"],0)
        # Olhos por ultimo: tamanho, distancia, inclinacao e palpebras giram em volta do globo.
        s.E=[]; A=np.stack([ax,y,z],1)
        for l in(1,-1):
            c0=np.array((l*ex,0,0)); w=bola(Q,c0+np.array((0,-.012,0)),(.052,.070,.046)); w=np.clip(w*1.6,0,1)*sv(-.004,.012,x*l); c1=c0*np.array((F["largo"],1,1))+np.array((l*F["afasta"],F["fundo_olho"],0)); d=P-c0*np.array((F["largo"],1,1)); P+=((c1+d*np.array((F["olho"],F["olho"],F["olho"]*F["abre"])))-P)*w[:,None]
            P[:]=gira(P,c1,(0,1,0),-l*F["inclina"],w)
            rr=np.linalg.norm(Q-c0,axis=1); perto=sv(1.75*r,1.10*r,rr)*(y<-.004); alto_=perto*sv(-.002,.010,z); P[:]=gira(P,c1,(1,0,0),F["palpebra"],alto_); P[:]=gira(P,c1,(1,0,0),-F["baixa"],perto*sv(.0,-.008,z))
            w=bola(Q,c0+np.array((0,-.030,-.030)),(.030,.030,.012)); P[:,1]-=F["saco"]*w
            s.E.append((c1,r*F["olho"]*.985))
        return P*F["tam"]
    # ---------- contorno do olho, medido na malha pronta
    def contorno(s,k,n=72):
        """Beira das palpebras do olho k (0 = esquerdo): pontos no globo, do angulo 0 (canto de fora) dando a volta por cima."""
        c,r=s.E[k]; c=Vector(c)*s.F["tam"]; r*=s.F["tam"]; l=1 if k==0 else -1; pts=[]
        for i in range(n):
            a=math.tau*i/n; ult=None
            for j in range(4,60):
                q=r*j/60; p=Vector((c.x+l*q*math.cos(a),0,c.z+q*math.sin(a))); p.y=c.y-math.sqrt(max(0,r*r-q*q)); h=s.ar.ray_cast(Vector((p.x,-.5,p.z)),Vector((0,1,0)),1)
                if h[0] and h[0].y<p.y-.0002: break
                ult=p
            pts.append(ult or p)
        return pts
    def na_pele(s,x,z,y0=-.5):
        h=s.ar.ray_cast(Vector((x,y0,z)),Vector((0,1,0)),1); return (h[0],h[1]) if h[0] else (None,None)
    # ---------- pecas
    def olho(s,k,branco="#efe9e4",iris=("#2f5a3a","#7fb36a"),aro="#16181c",pupila=.40,tam=.56,mira=(0,0),brilho=True,aceso=None):
        """Globo com a iris pintada em aneis largos: escura em cima, clara embaixo, com um brilho so. mira: para onde olha, em graus."""
        c,r=s.E[k]; T=s.F["tam"]; c=Vector(c)*T; r*=T; bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=96,v_segments=72,radius=r); R=Matrix.Rotation(math.radians(90),3,'X'); bmesh.ops.rotate(bm,verts=bm.verts,cent=(0,0,0),matrix=R)
        bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.y>.35*r],context='VERTS'); me=bpy.data.meshes.new("olho"); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new("olho",me); bpy.context.scene.collection.objects.link(o); me.materials.append(MAT["olho"]); [setattr(p,"use_smooth",True) for p in me.polygons]
        b,i0,i1,ar=(linear(q) for q in(branco,*iris,aro)); d=Matrix.Rotation(math.radians(mira[0]),3,'Z')@Matrix.Rotation(math.radians(mira[1]),3,'X')@Vector((0,-1,0)); X=Vector((1,0,0)); 
        def cor(v):
            n=v.co.normalized(); q=math.acos(max(-1,min(1,n.dot(d))))/tam; e=n-d*n.dot(d); u=e.z/max(1e-5,e.length); w=e.x/max(1e-5,e.length)
            cc=mistura(b,tuple(x*.55 for x in b),.9*suave(.25,.62,n.z)+.25*suave(1.4,2.2,q))
            ir=mistura(i0,i1,suave(.75,-.75,u)*(1-.25*suave(.5,.95,q))); ir=mistura(ir,tuple(min(1,x*1.7) for x in i1),.65*suave(.2,-.8,u)*suave(.45,.62,q)*suave(.90,.76,q)); ir=mistura(ir,ar,suave(.78,.90,q)); ir=mistura(ar,ir,suave(pupila-.03,pupila+.04,q))
            cc=mistura(ir,cc,suave(.97,1.04,q))
            if brilho:
                g=(n-(d+Vector((-.20,0,.24))*tam*1.6).normalized()).length/tam; cc=mistura((1,1,1),cc,suave(.19,.25,g)); g=(n-(d+Vector((.20,0,-.26))*tam*1.5).normalized()).length/tam; cc=mistura(tuple(min(1,x*2.2+.1) for x in i1),cc,suave(.08,.14,g))
            return cc
        colore(o,cor); me.transform(Matrix.Translation(c)); return o
    def fita(s,pts,larg,fundo,cor,sobe=.0,n=36,m=10,nome="traco"):
        """Traco grosso que segue os pontos: larg(t) e fundo(t) em metros; cor em '#rrggbb' ou funcao de t e altura."""
        c=curva(pts,n); A=[]; T_=[]
        for i,p in enumerate(c):
            t=i/n; T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); h=s.ar.find_nearest(p); N=(h[1]-T*h[1].dot(T)).normalized(); B=T.cross(N); B=B if B.z>0 else -B; an=[]
            for k in range(m): a=math.tau*k/m; an.append(p+N*sobe+B*larg(t)*math.cos(a)*.5+N*fundo(t)*math.sin(a)); T_.append((t,math.cos(a)))
            A.append(an)
        o=loft(nome,A,"pele",tampa=True); lc=(lambda t,u:linear(cor)) if isinstance(cor,str) else cor; colore(o,lambda v:lc(*T_[v.index])); s.pecas.append(o); return o
    pecas=None
    def cilios(s,k,cor="#1a1216",grosso=.0042,asa=.007,sobe=.006,baixo=.0014):
        """Risco grosso da palpebra de cima, que engrossa para fora e termina em ponta; embaixo, um fio."""
        s.pecas=s.pecas or []; T=s.F["tam"]/.86; r=s.contorno(k); l=1 if k==0 else -1; n=len(r); c=Vector(s.E[k][0])*s.F["tam"]
        alto=[r[i%n] for i in range(n//2+2,-3,-1)]; f=[]
        for p in alto: h=s.ar.find_nearest(p+Vector((0,-.004,.0012))); f.append(h[0]+h[1]*.0006)
        for _ in range(4): f=[f[0]]+[(a+b*2+d)/4 for a,b,d in zip(f,f[1:],f[2:])]+[f[-1]]
        u=f[-1]
        if asa: p=u+Vector((l*asa*.6*T,.002,sobe*.45*T)); h=s.ar.find_nearest(p); f.append(h[0]+h[1]*.0005); p=u+Vector((l*asa*1.25*T,.004,sobe*T)); h=s.ar.find_nearest(p); f.append(h[0]+h[1]*.0003)
        s.fita(f[::3]+[f[-1]],lambda t:T*grosso*(.30+.85*suave(.0,.75,t))*(1-.88*suave(.86,1,t)),lambda t:T*.0022*(.5+.6*suave(0,.7,t))*(1-.8*suave(.88,1,t)),cor,nome="cilio")
        if baixo:
            b=[r[i] for i in range(n//2+3,n-1)]; f=[]
            for p in b: h=s.ar.find_nearest(p+Vector((0,-.003,-.0010))); f.append(h[0]+h[1]*.0002)
            s.fita(f[::3]+[f[-1]],lambda t:T*baixo*(.4+.9*suave(.2,1,t)),lambda t:T*.0008,cor,nome="cilio")
    def sobrancelha(s,k,cor,dentro=(.013,.024),pico=(.046,.036),fora=(.070,.024),grosso=.0085,fundo=.0040,corte=None,claro=None):
        """Peca grossa e angulosa, em tres pontos (x, z em volta do meio dos olhos). corte: (comeco, fim) de uma falha."""
        s.pecas=s.pecas or []; l=1 if k==0 else -1; T=s.F["tam"]; P=[]
        for x,z in(dentro,((dentro[0]+pico[0])/2,(dentro[1]+pico[1])/2+.0012),pico,fora):
            p,n=s.na_pele(l*x*T/.86*.86,z*T); P.append(p+n*.0008)
        escuro=linear(cor); cl=linear(claro) if claro else tuple(min(1,q*1.9+.01) for q in escuro); c=lambda t,u:mistura(escuro,cl,.65*suave(.1,.9,u)); T/=.86
        larg=lambda t:T*grosso*(.72+.38*suave(0,.45,t))*(1-.93*suave(.52,1,t)); fu=lambda t:T*fundo*(.75+.25*suave(0,.3,t))*(1-.75*suave(.6,1,t))
        if not corte: s.fita(P,larg,fu,c,nome="sobr"); return
        q=curva(P,40); a,b=corte
        for i0,i1 in((0,int(a*40)),(int(b*40),40)): t0,t1=i0/40,i1/40; s.fita(q[i0:i1+1:3]+[q[i1]],lambda t:larg(t0+(t1-t0)*t),lambda t:fu(t0+(t1-t0)*t),c,nome="sobr")
    # ---------- pintura da pele
    def pinta(s,pele,labio=None,sombra=None,corado=None,extra=None,olheira=.35,contorno=None):
        """Pele limpa: tom, corado largo em macas, nariz e orelha, sombra nas covas e labio. extra(q, cor) devolve a cor final; q e o ponto da base."""
        b=linear(pele); so=linear(sombra) if sombra else tuple(x*y for x,y in zip(b,(.62,.42,.44))); co=linear(corado) if corado else tuple(min(1,x*y) for x,y in zip(b,(1.10,.62,.56))); la=linear(labio) if labio else tuple(x*y for x,y in zip(b,(.90,.58,.56))); L1,L2,L3=s.lab; ex=s.ex; Q=s.Q
        ax=np.abs(Q[:,0]); A=np.stack([ax,Q[:,1],Q[:,2]],1); W={}
        W["cor"]=np.clip(.55*bola(A,(.056,-.06,-.036),(.036,.06,.030))+.55*bola(Q,(0,-.092,s.ny),(.026,.034,.022))+.7*sv(.096,.116,ax),0,1)
        W["som"]=np.clip(.75*bola(A,(ex,-.055,.018),(.040,.050,.024))+olheira*bola(A,(ex*.86,-.050,-.024),(.030,.040,.014))+.55*bola(Q,(0,-.070,s.lab[2]-.004),(.024,.030,.008))+.6*sv(s.chin+.004,s.chin-.030,Q[:,2])*sv(.05,-.02,Q[:,1])+.35*bola(A,(.060,-.030,-.075),(.030,.060,.034)),0,1)
        # Labio: em cima, arco com cova no meio; embaixo, cheio.
        ch=.0305; t=np.clip(ax/ch,0,1); sobe=L1-.0022+(L2-L1+.0022)*np.clip(t,0,1)**2.0+.0012*np.exp(-((ax-.009)/.006)**2)-.0010*np.exp(-(ax/.005)**2); desce=L3+.0045+(L2-L3-.0045)*t**2.6
        z=Q[:,2]; li=sv(-.0012,.0012,sobe-z)*sv(-.0012,.0012,z-desce)*(ax<ch)*sv(-.030,-.045,Q[:,1]); W["lab"]=li; W["risco"]=np.exp(-((z-L2)/.0016)**2)*sv(ch+.004,ch-.004,ax)*sv(-.030,-.045,Q[:,1]); s.W=W; C=[]
        for i in range(len(Q)):
            c=mistura(b,co,.60*W["cor"][i]); c=mistura(c,so,.70*W["som"][i]); q=Q[i]
            if li[i]>0: c=mistura(c,mistura(tuple(x*.72 for x in la),tuple(min(1,x*1.12) for x in la),float(sv(L2-.001,L2-.009,z[i]))),float(li[i]))
            if W["risco"][i]>.02: c=mistura(c,tuple(x*.30 for x in la),.85*float(W["risco"][i]))
            C.append(extra(q,c) if extra else c)
        s.o.data.materials.append(MAT["pele"]); colore(s.o,lambda v:C[v.index]); return s
    # ---------- lugar no corpo
    def poe(s,corpo,M,pescoco_z,emenda=.045,outros=(),raio=.22,trapezio=.6,garganta=.064):
        """Leva tudo para o corpo por M (matriz 4x4) e troca a cabeca antiga. O toco do pescoco antigo (cortado em pescoco_z) e o pescoco novo viram um
        volume so em volta da junta, que depois e alisada; longe dela cada malha fica como era."""
        o=s.o; o.data.transform(M)
        for x in list(s.pecas or [])+list(outros): x.data.transform(M)
        cor_=lambda ob:(lambda c:[tuple(q.color)[:3] for q in c.data] if c else [(1,1,1)]*len(ob.data.vertices))(ob.data.color_attributes.get("Cor"))
        def kd(P): k=KDTree(len(P)); [k.insert(p,i) for i,p in enumerate(P)]; k.balance(); return k
        nv=[v.co.copy() for v in o.data.vertices]; meio=lambda P:(min(P)+max(P))/2
        # Meio do pescoco novo, contado da nuca (na frente o queixo atrapalha), e do antigo, um pouco abaixo.
        nuca=max(p.y for p in nv if abs(p.z-pescoco_z-.015)<.008 and abs(p.x)<.02)
        cy=nuca-.95*min(max(abs(p.x) for p in nv if abs(p.z-pescoco_z-h)<.005 and p.y>nuca-.075) for h in(.0,.01,.02,.03,.04))
        yv=meio([v.co.y for v in corpo.data.vertices if abs(v.co.z-pescoco_z+.035)<.008 and abs(v.co.x)<.02])
        # O toco sobe para os lados, com o musculo. Com o corte alto (pescoco_z perto do queixo antigo) ele desce na frente, para o queixo antigo ir embora.
        alt=lambda c:9 if c.z>pescoco_z+.045+.40*max(0,abs(c.x)-.065)+.40*max(0,c.y-cy-.075) and abs(c.x)<.14 else c.z-trapezio*max(0,abs(c.x)-.035)-2.2*max(0,abs(c.x)-.075)-.15*max(0,c.y-cy)-1.2*max(0,c.y-cy-.075)+min(.07 if emenda<.035 else .055,1.1*max(0,cy-.030-c.y)); perto=lambda c,r:math.hypot(c.x,c.y-cy)<r
        # Embaixo do queixo: plano inclinado, paralelo a mandibula. Acima dele a cabeca nova fica intacta.
        cima=lambda c:c.z-(pescoco_z+min(.050,.030+.2*(c.y-cy)))
        def parte(ob,vale,caixa=None):
            """Copia so o que vale, com os buracos tapados."""
            c=ob.copy(); c.data=ob.data.copy(); bpy.context.scene.collection.objects.link(c); bm=bmesh.new(); bm.from_mesh(c.data)
            # Corte reto deixa beira plana, que tapa sem dobra.
            for ponto,rumo in caixa or(): bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=ponto,plane_no=rumo,clear_outer=True); bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary],sides=0)
            bmesh.ops.delete(bm,geom=[v for v in bm.verts if not vale(v.co)],context='VERTS')
            for _ in range(3):
                # Aresta com tres faces ou beira em oito impede de tapar, e volume furado some inteiro.
                ruins=[v for v in bm.verts if any(len(e.link_faces)>2 or not e.link_faces for e in v.link_edges) or sum(e.is_boundary for e in v.link_edges)>2 or not v.link_faces]
                if not ruins: break
                bmesh.ops.delete(bm,geom=ruins,context='VERTS')
            soltos=set(bm.verts); ilhas=[]
            while soltos:
                p=[soltos.pop()]; il=set(p)
                while p:
                    for e in p.pop().link_edges:
                        for w in e.verts:
                            if w in soltos: soltos.discard(w); il.add(w); p.append(w)
                ilhas.append(il)
            maior=max(ilhas,key=len); bmesh.ops.delete(bm,geom=[v for il in ilhas if il is not maior for v in il],context='VERTS'); bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary],sides=0)
            # Beira que o Blender nao soube tapar: leque ate o meio dela.
            resto={e for e in bm.edges if e.is_boundary}
            while resto:
                p=[resto.pop()]; volta=list(p)
                while p:
                    for v in p.pop().verts:
                        for e in v.link_edges:
                            if e in resto: resto.discard(e); volta.append(e); p.append(e)
                m=bm.verts.new(sum((v.co for e in volta for v in e.verts),Vector())/(2*len(volta))); [bm.faces.new((*e.verts,m)) for e in volta]
            bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
            bm.to_mesh(c.data); bm.free(); return c
        cv,cn=cor_(corpo),cor_(o); kv,kn=kd([v.co for v in corpo.data.vertices]),kd(nv); pele=arvore(corpo); melhor=None
        # O volume so sai inteiro quando os cortes tapam bem; tenta tamanhos ate a pele antiga e a nova aparecerem sem remendo.
        for r_,fundo,teto in((.225,.135,.030),(.19,.10,.045)):
            velho=parte(corpo,lambda c:alt(c)<pescoco_z,[(Vector((0,cy,pescoco_z-fundo)),Vector((0,0,-1))),(Vector((r_,0,0)),Vector((1,0,0))),(Vector((-r_,0,0)),Vector((-1,0,0)))]); fresco=parte(o,lambda c:c.z>pescoco_z-.045 and cima(c)<teto)
            # O pe do pescoco novo abre para virar o ombro dele: aqui ele afina e entra no toco antigo.
            for v in fresco.data.vertices:
                w=suave(pescoco_z+.012,pescoco_z-.022,v.co.z); r=math.hypot(v.co.x,v.co.y-cy); k=min(r,.050)*.55/max(r,1e-5)
                v.co.x+=(v.co.x*k-v.co.x)*w; v.co.y+=(min(yv,cy+.03)+(v.co.y-cy)*k-v.co.y)*w
            av,an=arvore(velho),arvore(fresco); ativo(velho); fresco.select_set(True); bpy.ops.object.join(); u=bpy.context.view_layer.objects.active; u.data.materials.clear(); u.data.materials.append(MAT["pele"])
            m=u.modifiers.new("r",'REMESH'); m.mode='VOXEL'; m.voxel_size=.0026; m.use_smooth_shade=True; bpy.ops.object.modifier_apply(modifier="r")
            P=[v.co.copy() for v in u.data.vertices]; dv=[av.find_nearest(p)[3] for p in P]; dn=[an.find_nearest(p)[3] for p in P]; J=[p for p,a,b in zip(P,dv,dn) if a<.0034 and b<.0034 or a<.0034 and(abs(alt(p)-pescoco_z)<.0045 or p.z>pescoco_z+.038 and perto(p,.120)) and perto(p,.145)]
            kj=kd(J) if J else None; borda=[p for p in P if p.z>pescoco_z-.075 and .115<math.hypot(p.x,p.y-cy)<.150 and cima(p)<0]; certa=sum(1 for p in borda if pele.find_nearest(p)[3]<.0022); topo=sum(1 for p,b in zip(P,dn) if b<.0022 and -.010<cima(p)<.010)
            nota=min(certa,3000)+6*min(topo,500)-3*(len(borda)-certa)-(1e5 if certa<1500 else 0) if J else -9e9
            if melhor is None or nota>melhor[0]:
                if melhor: bpy.data.objects.remove(melhor[1])
                melhor=(nota,u,P,dv,dn,kj,av,an)
            else: bpy.data.objects.remove(u)
        _,u,P,dv,dn,kj,av,an=melhor
        def longe(p): d=kj.find(p)[2]; return d
        L=[longe(p) for p in P]; bm=bmesh.new(); bm.from_mesh(u.data); bm.verts.ensure_lookup_table(); W=[suave(.040,.016,l)*(suave(-.002,-.016,cima(p)) if b<a+.002 else 1) for l,p,a,b in zip(L,P,dv,dn)]; vs=[v for v in bm.verts if W[v.index]>0]
        for _ in range(220):
            q=[sum((e.other_vert(v).co for e in v.link_edges),Vector())/len(v.link_edges) for v in vs]
            for v,c in zip(vs,q): v.co=v.co.lerp(c,.6*W[v.index])
        bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.z<pescoco_z-.078 or not perto(v.co,.152) or cima(v.co)>.012 and dn[v.index]<dv[v.index]],context='VERTS'); bm.normal_update()
        for v in bm.verts:
            if v.co.z<pescoco_z-.058 or not perto(v.co,.133) or cima(v.co)>-.013: v.co-=v.normal*.0002
        bm.to_mesh(u.data); bm.free(); u.name="emenda"
        def cor_u(v):
            p=v.co; a,b=av.find_nearest(p)[3],an.find_nearest(p)[3]; return mistura(cv[kv.find(p)[1]],cn[kn.find(p)[1]],a/(a+b+1e-6))
        colore(u,cor_u)
        def corta(ob,vale):
            bm=bmesh.new(); bm.from_mesh(ob.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if vale(v.co)],context='VERTS'); bm.to_mesh(ob.data); bm.free()
        corta(corpo,lambda c:perto(c,.136) and c.z>pescoco_z-.061 or perto(c,raio) and alt(c)>pescoco_z+.010)
        # Some o pescoco novo original; o que ficou solto embaixo (o ombro dele) vai junto, e o queixo fica.
        bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if cima(v.co)<-.006 and perto(v.co,garganta)],context='VERTS'); bm.verts.ensure_lookup_table()
        p=[max(bm.verts,key=lambda v:v.co.z)]; dentro=set(p)
        while p:
            for e in p.pop().link_edges:
                for w in e.verts:
                    if w not in dentro: dentro.add(w); p.append(w)
        bmesh.ops.delete(bm,geom=[v for v in bm.verts if v not in dentro and v.co.z<pescoco_z+.02],context='VERTS'); bm.to_mesh(o.data); bm.free()
        s.pecas=list(s.pecas or [])+[u]
        if "base" in o.data.attributes: o.data.attributes.remove(o.data.attributes["base"])
        ativo(corpo); o.select_set(True); [x.select_set(True) for x in s.pecas or []]; bpy.ops.object.join(); s.pecas=[]; return corpo
