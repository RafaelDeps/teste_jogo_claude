"""Etapa 2: rosto e pele. Abre corpo.blend e grava heroi.blend."""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from comum import *
from mathutils import noise
bpy.ops.wm.open_mainfile(filepath=P+"corpo.blend"); o=bpy.data.objects["corpo"]
cores({"pele":"#d29a78","olho":"#ffffff"})
# Rosto mais fino: a pintura e a expressao precisam de pontos.
bm=bmesh.new(); bm.from_mesh(o.data)
bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if all(v.co.y<-.055 and 1.535<v.co.z<1.735 and abs(v.co.x)<.075 for v in e.verts)],cuts=3,use_grid_fill=True,smooth=.5)
bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
OX,OZ=.0385,1.658
EX,EY,EZ,ER=.0374,-.1300,1.6575,.0216   # globo do olho
def bola(c,p,r): 
    d=(c-Vector(p)).length/r; return (1-d*d)**2 if d<1 else 0
def plano(x,z,cx,cz,rx,rz):
    d=((x-cx)/rx)**2+((z-cz)/rz)**2; return (1-d)**2 if d<1 else 0
def tabela(z,t):
    """Valor suave entre pares (altura, valor), de baixo para cima."""
    if z<=t[0][0]: return t[0][1]
    for (a,b),(c,d) in zip(t,t[1:]):
        if z<=c: return b+(d-b)*suave(a,c,z)
    return t[-1][1]
# Largura do rosto medida no desenho: maca alta, bochecha reta e queixo estreito.
LARGO=((1.500,1.0),(1.530,.88),(1.548,.835),(1.575,.875),(1.605,.935),(1.640,.975),(1.700,.97),(1.735,1.0))
# Terco de baixo mais comprido: nariz, boca e queixo descem juntos.
DESCE=((1.500,0),(1.535,-.0050),(1.580,-.0052),(1.610,-.0100),(1.640,-.0025),(1.655,0))
for v in bm.verts:
    c=v.co
    if c.z<1.50: continue
    frente=suave(-.05,-.10,c.y); s=1 if c.x>=0 else -1; x=abs(c.x); z=c.z; y=c.y; dx=dy=dz=0
    face=suave(.035,-.045,y); dx+=x*(tabela(z,LARGO)-1)*face; dz+=tabela(z,DESCE)*suave(.0,-.07,y)
    # Olhos amendoados: mais largos, canto de fora alto, palpebra de cima pesada.
    k=plano(x,z,OX,OZ,.036,.030)*frente
    dx+=(x-OX)*.34*k; dz+=(z-OZ)*.34*k; dz+=(x-OX)*.22*k; dz-=.0036*k*suave(OZ-.001,OZ+.005,z)
    # Olho a flor do rosto: palpebras e bolsa vem para a frente junto com o globo.
    dy-=.0062*plano(x,z,OX,OZ-.002,.054,.044)*frente
    # Sobrancelha: osso marcado, mais baixo perto do nariz.
    k=plano(x,z,.032,1.685,.042,.017)*frente; dy-=.0016*k; dz-=.0066*k*suave(.055,.012,x)
    # Macas altas e bochecha seca.
    k=plano(x,z,.060,1.636,.030,.020)*suave(-.03,-.08,y); dx+=.0030*k; dy-=.0030*k
    k=plano(x,z,.050,1.598,.026,.024)*frente; dy+=.0020*k
    # Queixo pequeno e firme.
    k=plano(x,z,0,1.545,.026,.020)*suave(-.07,-.12,y); dy-=.0050*k
    # Nariz reto: dorso alto e fino desde a testa, ponta arredondada, asas estreitas.
    k=plano(x,z,0,1.645,.019,.030)*frente; dy-=.0042*k
    k=plano(x,z,0,1.615,.030,.020)*suave(-.125,-.145,y); dx+=x*.12*k
    # Boca: canto firme, um pouco para baixo.
    k=plano(x,z,.026,1.582,.018,.012)*frente; dx+=.0026*k; dz-=.0030*k*suave(.014,.027,x)
    # Pescoco menos grosso que o da base misturada.
    k=suave(1.500,1.53,z)*suave(1.60,1.55,z)*suave(-.11,-.06,y); dx-=x*.09*k*(1-face*.6)
    c.x+=s*dx; c.y+=dy; c.z+=dz
bm.normal_update()
# As palpebras encostam no globo, sem deixar ele furar a pele.
for v in bm.verts:
    s=1 if v.co.x>=0 else -1; C=Vector((s*EX,EY,EZ)); d=v.co-C; r=d.length
    if r<ER+.0011 and d.y<0 and v.normal.dot(d/r)>.25: v.co=C+d/r*(ER+.0011)
bm.normal_update(); bm.to_mesh(o.data); bm.free()
# ---------- pintura da pele
PELE=linear("#e3b190"); SOMBRA=linear("#bd7f66"); VERM=linear("#cf7460"); LABIO=linear("#b57267"); PRETO=linear("#17121a"); RASPADO=linear("#54433f"); CICA=linear("#f0c4ab"); CORTE=linear("#b5604f"); OLHEIRA=linear("#8d4a55"); ESFUMA=linear("#3d1d28")
def seg(p,a,b):
    a,b=Vector(a),Vector(b); t=max(0,min(1,(p-a).dot(b-a)/(b-a).length_squared)); return (p-(a+(b-a)*t)).length,t
def linha(x,z,pts,larg):
    """Traco que afina nas pontas: devolve de 0 a 1."""
    p=Vector((x,z)); m=0; n=len(pts)-1
    for i in range(n):
        d,t=seg(p,pts[i],pts[i+1]); u=(i+t)/n; w=larg*(.25+.75*math.sin(math.pi*(.12+.8*u))); m=max(m,suave(w*1.1,w*.45,d))
    return m
def pele(v):
    c=v.co; x,y,z=c; ax=abs(x); n=noise.noise(c*26); cor=mistura(PELE,SOMBRA,.10+.16*n)
    if z>1.50:
        fr=suave(-.08,-.11,y)
        cor=mistura(cor,VERM,.55*bola(c,(0,-.170,1.622),.030)+.34*bola(Vector((ax,y,z)),(.052,-.115,1.624),.036))
        cor=mistura(cor,SOMBRA,.40*bola(Vector((ax,y,z)),(.058,-.085,1.590),.044))
        cor=mistura(cor,OLHEIRA,.70*plano(ax,z,.036,1.645,.027,.014)*fr)
        if y<-.10:
            # Labios.
            lb=1.5760-.0022*suave(.014,.027,ax); top=lb+.0092*max(0,1-(x/.0285)**2)-.0022*max(0,1-abs(x)/.005); bot=lb-.0118*max(0,1-(x/.0265)**2)**.7
            cor=mistura(cor,LABIO,suave(.0300,.0268,ax)*suave(top+.0012,top-.0008,z)*suave(bot-.0012,bot+.0008,z))
            # Sombra esfumada: cobre a palpebra ate a sobrancelha, puxa para fora e volta por baixo.
            ex,ez=ax-EX,z-EZ; ez-=.16*ex; r_=math.hypot(ex/(.031 if ex>0 else .026),ez/(.0215 if ez>0 else .0165)); som=suave(1.0,.52,r_)*(1 if ez>0 else .72)
            cor=mistura(cor,ESFUMA,.80*som*(1+.10*noise.noise(c*220)))
            # Contorno dos olhos borrado: risco grosso em cima, sombra solta embaixo.
            gap=(Vector((ax,y,z))-Vector((EX,EY,EZ))).length-ER; fora_=suave(EX-.012,EX+.018,ax); cor=mistura(cor,PRETO,(.97*suave(.0046+.0026*fora_,.0030+.0018*fora_,gap) if z>EZ-.001+.10*(ax-EX) else .78*suave(.0030,.0017,gap))*suave(.028,.024,abs(ax-EX)))
            # Sobrancelhas; a do lado raspado tem a cicatriz no meio.
            s=linha(ax,z,[(.0115,1.6686),(.028,1.6764),(.0465,1.6852),(.0640,1.6805)],.0068)
            if x>0: s*=1-linha(x,z,[(.0375,1.696),(.0435,1.672)],.0034)
            cor=mistura(cor,PRETO,.96*s)
            if x>0: cor=mistura(cor,CORTE,.75*linha(x,z,[(.031,1.712),(.037,1.696),(.0435,1.672)],.0019)*suave(1.672,1.675,z))
            # Cortes no nariz e na bochecha.
            cor=mistura(cor,linear("#a3473d"),.70*max(linha(x,z,[(-.0125,1.6375),(-.004,1.6425),(.004,1.6425),(.0125,1.6385)],.0017),.7*linha(x,z,[(-.060,1.632),(-.053,1.606)],.0014),.6*linha(x,z,[(-.053,1.630),(-.048,1.614)],.0012)))
        # Lado raspado: dela a esquerda, contornando a orelha ate a nuca.
        r=raspado(c); cor=mistura(cor,RASPADO,r*(.80+.12*noise.noise(c*900))*(.55+.45*suave(1.66,1.74,z)))
        r=cabeludo(c); cor=mistura(cor,PRETO,r)
    # Juntas, cotovelos e ombros mais quentes; arranhoes de briga.
    if z<1.5 and ax>.2:
        cor=mistura(cor,VERM,.35*suave(.9,.86,z)+.25*bola(Vector((ax,y,z)),(.305,.045,1.18),.05)+.18*bola(Vector((ax,y,z)),(.235,0,1.44),.09))
        if x>0:
            for a,b in(((.255,1.375),(.285,1.345)),((.262,1.362),(.291,1.335)),((.375,1.09),(.392,1.05))): cor=mistura(cor,CICA,.8*linha(x,z,[a,b],.0024)*suave(.03,-.01,y))
    return cor
def testa(ax,y):
    """Altura da linha do cabelo: alta na testa, desce na tempora e passa atras da orelha."""
    if y<-.055: return 1.733-.030*suave(.045,.075,ax)
    return 1.703+(1.645-1.703)*suave(-.055,-.030,y)+(1.585-1.645)*suave(.005,.075,y)
def raspado(c):
    if c.x<.006: return 0
    return suave(testa(abs(c.x),c.y)-.004,testa(abs(c.x),c.y)+.006,c.z)*(1 if not(.070<c.x and -.045<c.y<.012 and c.z<1.665) else 0)
def cabeludo(c):
    if c.x>.020: return 0
    return suave(testa(abs(c.x),c.y)-.002,testa(abs(c.x),c.y)+.004,c.z)*suave(.018,.010,c.x)
pinta(o,["pele"]); colore(o,pele)
# ---------- olhos: globo proprio, iris clara, pupila pequena de quem nao dorme
for s in(1,-1):
    b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=64,v_segments=48,radius=ER); b.verts.index_update()
    e=obj("olho",[v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"olho"); b.free()
    e.data.transform(Matrix.Rotation(math.pi/2,4,'X')); alvo=Vector((.03*s,-1,-.02)).normalized()
    def cor(v,alvo=alvo):
        a=math.degrees(v.co.normalized().angle(alvo)); n=noise.noise(v.co*600)
        if a<8.0: return linear("#0a080c")
        if a<20: return mistura(linear("#8f9a78"),linear("#4a5639"),min(1,max(0,(a-8)/12+.35*n)))
        if a<23: return linear("#2b3420")
        return mistura(linear("#f3ece6"),linear("#c98d86"),.55*suave(34,62,a))
    colore(e,cor); e.data.transform(Matrix.Translation((s*EX,EY,EZ)))
    r=Vector((-.0050,-.0204,.0032)); br=bmesh.new(); bmesh.ops.create_uvsphere(br,u_segments=12,v_segments=8,radius=.0019); br.verts.index_update()
    q=obj("brilho",[v.co+r+Vector((s*EX,EY,EZ)) for v in br.verts],[[v.index for v in f.verts] for f in br.faces],"olho"); colore(q,lambda v:(1,1,1))
print("PRONTO rosto",len(o.data.vertices))
bpy.ops.wm.save_as_mainfile(filepath=P+"heroi.blend",compress=True)
