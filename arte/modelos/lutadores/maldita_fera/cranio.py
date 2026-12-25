"""Caveira da fera, com o queixo solto e os chifres de carneiro. Medidas em volta do encaixe do pescoco; frente em -y."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from massa import *
from mathutils import noise
OLHO=(.050,-.112,.050); DOBRA=(0,-.012,-.028)   # dobradica do queixo
def topo(X,Y,Z):
    p=(np.abs(X),Y,Z); d=ovo(p,(0,.010,.066),(.082,.108,.078)); d=funde(d,capsula(p,(0,-.085,.040),(0,-.245,-.030),.060,.031),.045)
    d=funde(d,ovo(p,(0,-.215,-.034),(.041,.060,.030)),.02)                                       # focinho mais cheio na ponta
    d=funde(d,capsula(p,(.014,-.112,.092),(.082,-.078,.074),.017,.015),.014)                     # sobrancelha brava
    d=funde(d,capsula(p,(.040,-.158,.004),(.088,-.070,.016),.013,.015),.014); d=funde(d,capsula(p,(.088,-.070,.016),(.078,.020,.010),.014,.012),.014)
    d=funde(d,capsula(p,(0,-.040,.140),(0,.070,.130),.010,.012),.030)                            # crista
    d=fura(d,ovo(p,OLHO,(.028,.046,.023),-12),.008); d=fura(d,ovo(p,(.092,-.012,.052),(.024,.044,.034)),.012)
    d=fura(d,ovo(p,(.012,-.262,-.018),(.0095,.040,.0165),20),.004); d=fura(d,ovo(p,(0,-.120,-.050),(.030,.150,.030)),.008)
    d=fura(d,capsula(p,(.036,-.185,.012),(.050,-.150,.018),.007),.008); return d
def baixo(X,Y,Z):
    p=(np.abs(X),Y,Z); d=capsula(p,(.080,.004,-.012),(.070,-.018,-.066),.013,.016); d=funde(d,capsula(p,(.070,-.018,-.066),(.024,-.205,-.088),.0165,.014),.016); d=funde(d,capsula(p,(.024,-.205,-.088),(0,-.228,-.090),.016,.017),.016)
    return funde(d,capsula(p,(0,-.226,-.092),(0,-.232,-.108),.012,.007),.010)
def dentes(quem,mat="osso"):
    """(ponto, rumo, comprimento, raio) de cada dente do lado esquerdo."""
    r=[]
    if quem=="topo":
        for i,(x,y,z,l,g) in enumerate(((.007,-.268,-.052,.016,.0046),(.019,-.260,-.052,.018,.0050),(.031,-.240,-.050,.046,.0082),(.037,-.212,-.046,.020,.0060),(.041,-.186,-.041,.024,.0066),(.046,-.158,-.034,.020,.0066),(.051,-.130,-.026,.017,.0064))): r.append((Vector((x,y,z)),Vector((.10,-.10,-1)),l,g))
    else:
        for i,(x,y,z,l,g) in enumerate(((.008,-.236,-.076,.016,.0044),(.021,-.226,-.075,.038,.0074),(.031,-.196,-.072,.016,.0054),(.040,-.166,-.068,.021,.0062),(.049,-.136,-.064,.018,.0060),(.057,-.106,-.060,.014,.0056))): r.append((Vector((x,y,z)),Vector((.05,-.14,1)),l,g))
    return r
OS=[linear(h) for h in("#ddcfae","#9b8058","#4a3524","#241512")]
def cor_osso(p,q=1.0,fundo=0.0):
    n=noise.noise(p*30); f=noise.noise(p*90); veio=abs(noise.noise(Vector((p.x*24,p.y*70,p.z*24)))); c=mistura(OS[0],OS[1],min(1,max(0,.28+.8*n+.3*f))); c=mistura(c,OS[2],.75*suave(.045,.0,veio)*suave(-.1,.25,n)); return mistura(c,OS[3],fundo)
def cranio(M):
    """Monta tudo e leva para o lugar por M. Devolve onde fica a dobradica do queixo e a brasa dos olhos."""
    es=M.to_scale().x; fs=[]
    for nome_,f,de,ate in(("caveira",topo,(-.125,-.300,-.090),(.125,.140,.175)),("queixo",baixo,(-.115,-.270,-.135),(.115,.040,.025))):
        o=massa(nome_,f,de,ate,.0032,"osso"); mod(o,'SMOOTH',factor=.5,iterations=2)
        bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
        for v in bm.verts: c=v.co; v.co+=v.normal*(.0016*noise.noise(c*48)-.0022*suave(.05,.0,abs(noise.noise(Vector((c.x*24,c.y*70,c.z*24)))))*suave(-.1,.25,noise.noise(c*30)))
        bm.to_mesh(o.data); bm.free(); E=Vector(OLHO)
        def cor(v):
            c=v.co; m=Vector((abs(c.x),c.y,c.z)); fundo=max(suave(1.15,.75,math.sqrt(((m.x-E.x)/.030)**2+((m.y-E.y)/.050)**2+((m.z-E.z)/.026)**2)),suave(1.2,.8,math.sqrt(((m.x-.012)/.011)**2+((m.y+.262)/.040)**2+((m.z+.018)/.018)**2)))*.92
            t=cor_osso(c,1,fundo); return mistura(t,OS[2],.55*suave(-.030,-.055,c.z)*suave(.0,.5,1) if nome_=="caveira" else .35*suave(-.080,-.066,c.z))
        colore(o,cor); fs.append(o)
        for p,d,l,g in dentes("topo" if nome_=="caveira" else "baixo"):
            for s in(1,-1):
                q=Vector((p.x*s,p.y,p.z)); d_=Vector((d.x*s,d.y,d.z)).normalized(); A=[]; tor=Vector((0,.35 if l>.03 else .1,0))
                for i in range(8): t=i/7; r=g*(1-t**1.6)+.0002; c=q-d_*.007+d_*((l+.007)*t)+tor*(l*t*t); A.append(anel(base(c,(d_+tor*t).normalized(),(1,0,0)),r*.85,r*1.15,8))
                x=loft("dente_c" if nome_=="caveira" else "dente_q",A,"osso",tampa=True); z0=q.z; colore(x,lambda v,z0=z0,l=l:mistura(OS[2],OS[0],suave(.05,.55,abs(v.co.z-z0)/l))); fs.append(x)
    # Brasa no fundo de cada olho.
    for s in(1,-1):
        b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=16,v_segments=10,radius=.0105); b.verts.index_update(); x=obj("brasa_olho",[v.co+Vector((s*.0465,-.094,.049)) for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"aceso"); b.free(); fs.append(x)
    # Chifres: nascem na testa, vao para tras, descem e a ponta volta para a frente, abrindo para fora.
    for s in(1,-1):
        n=120; A=[]; C=[]
        for i in range(n+1):
            t=i/n; a=math.radians(108-392*t); R=.104*(1-.42*t); C.append(Vector((s*(.040+.165*t**.85),.052+math.cos(a)*R,.052+math.sin(a)*R*.95)))
        for i,p in enumerate(C):
            t=i/n; T=(C[min(n,i+1)]-C[max(0,i-1)]).normalized(); an=abs(math.sin(t*math.pi*15))**.55; r=(.041*(1-t)**.80+.0025)*(1+.13*an-.04); r*=.8+.2*suave(0,.04,t); M_=base(p,T,(s,0,0)); l=[]
            for k in range(20): b=math.tau*k/20; q=1+.10*math.cos(2*b)+.05*math.cos(3*b); l.append(M_@Vector((r*math.cos(b)*q,r*.88*math.sin(b),0)))
            A.append(l)
        x=loft("chifre",A,"osso",tampa=True); C1,C2,C3=linear("#6b5642"),linear("#2b2019"),linear("#c3ac84")
        def cor(v): t=(v.index//20)/n; an=abs(math.sin(t*math.pi*15))**.55; c=mistura(C2,C1,min(1,max(0,an*.9+.35*noise.noise(v.co*60)))); return mistura(c,C3,.75*suave(.62,1.0,t))
        colore(x,cor); fs.append(x)
    for o in fs: o.data.transform(M)
    return fs
if __name__=="__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True); cores({"osso":"#d9ccae","aceso":"#ff3a14"}); cranio(Matrix.Identity(4)); print("PRONTO",sum(len(o.data.vertices) for o in bpy.data.objects)); bpy.ops.wm.save_as_mainfile(filepath=A_+"/junto.blend")
