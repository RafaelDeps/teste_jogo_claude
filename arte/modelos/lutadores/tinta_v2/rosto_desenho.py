"""Rosto da Tinta levado do desenho para a cabeca aprovada. Abre pronto.blend e grava desenho.blend. `-- forma` para antes da pintura."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from comum import *; from projeta import *
SO_FORMA="forma" in sys.argv
bpy.ops.wm.open_mainfile(filepath=A_+"/pronto.blend"); o=bpy.data.objects["corpo"]; Q=Quadro(.4352/1024,1.6273)
# A cabeca toda precisa de pontos para guardar o traco.
bm=bmesh.new(); bm.from_mesh(o.data)
for _ in range(2):
    e=[e for e in bm.edges if min(v.co.z for v in e.verts)>1.515 and e.calc_length()>.0011]
    bmesh.ops.subdivide_edges(bm,edges=e,cuts=1,use_grid_fill=True,smooth=.4); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
bm.to_mesh(o.data); bm.free(); print("PECA pontos",len(o.data.vertices))
P=pontos(o)
# (ponto na cabeca, ponto no desenho)
F=[((382.7,436.7),(386.7,440.5)),((472.7,452.3),(466,456)),((422.3,427.3),(422.3,427.5)),((425,458.3),(422,457.6)),((643.3,436),(640.7,440.5)),((552.7,451.7),(556.7,456)),((601,427),(599.5,427.3)),((602,458),(599.5,457.4)),
   ((466,560),(463.3,547)),((559,560),(559,547)),((512.7,576.7),(513.3,571)),((507,520),(511,528)),((475,577),(479,564)),((552.7,578.3),(546,565)),((511,480),(512,481)),((511,440),(512,440)),
   ((446.7,640.7),(441,618)),((576.7,639.3),(588,604)),((512.3,628.7),(513,620)),((511.7,613.3),(512.7,604)),((512.3,658.3),(513.3,648.5)),((480,633),(478,621)),((545,633),(546,617)),((487,612),(490,601)),((538,612),(536,599)),((480,655),(481,642)),((545,655),(545,642)),
   ((515,743.3),(515,727)),((426.7,716.7),(436.7,701)),((598,716.7),(593,699)),((380,650),(386,650)),((631.7,673.3),(633,658)),((345,596.7),(358,598)),((680,596.7),(670,590)),((512,690),(514,680)),
   ((330,520),(338,520)),((700,520),(689,520)),((512,300),(512,300)),((400,300),(400,300)),((620,300),(620,300)),((345,380),(347,380)),((685,380),(684,380)),((400,384),(398,384)),((620,384),(622,384)),((470,410),(468,410)),((552,410),(554,410)),
   ((385,520),(385,517)),((635,520),(635,517)),((410,600),(410,592)),((620,600),(620,588))]
ar=BVHTree.FromObject(o,bpy.context.evaluated_depsgraph_get()); D=[]; V=[]
def toca(u,v,de=(0,-1,0)):
    x,z=Q.mundo([(u,v)]); h=ar.ray_cast(Vector((x[0],-1,z[0])),Vector((0,1,0)),2); return h[0]
# Quanto cada altura vem para a frente (pixels): testa, sobrancelha e raiz do nariz estavam recuadas em relacao ao perfil do desenho.
def frente(u,v):
    f=np.interp(v,(180,250,300,384,410,440,470,500,540),(4,20,25,24,20,14,9,4,0)); return f if abs(u-512)>24 or not 415<v<580 else np.interp(v,(415,440,462,482,502,525,545,580),(20,15,1,-6,-11,-7,-5,-3))   # dorso do nariz: reto e curto, com a ponta para cima
for a,b in F+[((512,462),)*2,((511,502),(511,505)),((512,545),(512,541)),((489,500),)*2,((535,500),)*2,((488,470),)*2,((536,470),)*2,((512,250),)*2,((430,250),)*2,((594,250),)*2,((512,205),)*2,((512,345),)*2,((440,345),)*2,((584,345),)*2,((360,300),)*2,((664,300),)*2]:
    p=toca(*a)
    if p is None: print("PECA fora",a); continue
    lado=float(sv(195,110,abs(a[0]-512))); D.append(p[:]); V.append(((b[0]-a[0])*Q.k,-frente(*a)*Q.k*lado,-(b[1]-a[1])*Q.k))
# Orelhas sobem e diminuem, presas no lugar.
for a,b in(((290,447),(299,414)),((331,592),(334,552)),((281,480),(284,440)),((731.7,447),(723,412)),((693,592),(682,549)),((744,480),(740,436))):
    p=toca(*a)
    if p is None: print("PECA fora",a); continue
    D.append(p[:]); V.append(((b[0]-a[0])*Q.k,0,-(b[1]-a[1])*Q.k))
# O que nao pode andar: nuca, alto da cabeca e pescoco.
alto=P[P[:,2]>1.51]; C=np.array((0,-.03,1.68))
for az in range(0,360,30):
    for el in(20,50,78): d=Vector((math.sin(math.radians(az))*math.cos(math.radians(el)),-math.cos(math.radians(az))*math.cos(math.radians(el)),math.sin(math.radians(el)))); h=ar.ray_cast(Vector(C)+d,-d); (h[0] and (80<az<280 or(el==50 and 40<az<320))) and (D.append(h[0][:]),V.append((0,0,0)))
    d=Vector((math.sin(math.radians(az)),-math.cos(math.radians(az)),0)); h=ar.ray_cast(Vector((0,0,1.505))+d,-d); h[0] and (D.append(h[0][:]),V.append((0,0,0)))
D,V=np.array(D),np.array(V)
def anda(ob,z0=1.495,z1=1.525):
    X=pontos(ob); i=np.where(X[:,2]>z0)[0]; d=molda(D,V,X[i])*sv(z0,z1,X[i,2])[:,None]; X[i]+=d; poe(ob,X); return 1000*np.linalg.norm(d,axis=1).max() if len(i) else 0
print("PECA maior passo mm",round(anda(o),1))
for x in list(bpy.data.objects):
    n=x.name.split(".")[0]
    if n=="cabelo": anda(x,1.60,1.68)
    if n in("brilho","brinco"): bpy.data.objects.remove(x)
OLHOS=[]
for x in bpy.data.objects:      # o globo anda inteiro, junto das palpebras
    if x.name.startswith("olho"): X=pontos(x); l=np.sign(X[:,0]); C=[]; [C.append(X[l==q].mean(0)) for q in(1,-1) if (l==q).any()]; c=molda(D,V,np.array(C)+(0,-.012,0)); OLHOS.append((x,[Vector(a+(0,b[1],0)) for a,b in zip(C,c)])); [X.__setitem__(l==q,X[l==q]+(0,b[1],0)) for q,b in zip((1,-1),c)]; poe(x,X); print("PECA olho",np.round(c*1000,1).tolist())
if SO_FORMA:
    bpy.ops.wm.save_as_mainfile(filepath=A_+"/desenho.blend"); print("PRONTO"); sys.exit()

# ---------- pintura
FR=imagem(A_+"/desenho/rosto_frente.png"); LD=imagem(A_+"/desenho/rosto_lado.png")
# O lado direito dela usa o mesmo perfil espelhado, sem as cicatrizes e sem os riscos da maquina.
OLHO_FORA=[(385,440,72,46),(425,392,34,20),(330,400,40,26),(325,540,16,26),(335,490,24,16),(368,612,18,14)]   # vem do desenho de frente
RISCOS=[(396,474,14,10),(406,486,12,14),(420,508,14,18),(434,532,13,18),(442,545,8,10)]
LD=apaga(LD,OLHO_FORA+RISCOS); LM=apaga(LD,[(450,482,16,16),(454,620,22,24),(478,628,18,16),(490,315,50,26)])
# O contorno preto da asa do nariz escorreria pela lateral dela.
FR=apaga(FR,[(461,545,9,24),(562,543,11,25)])
v_,u_=np.mgrid[0:1024,0:1024]
for cx in(422,599.5): k=sv(19,16,np.hypot(u_-cx,v_-441))[...,None]*(FR.max(2)<.35)[...,None]; lum=FR.mean(2)[...,None]; FR=FR*(1-k)+k*(lum*np.array((1.15,2.5,1.35)))
P=pontos(o); Nn=normais(o); ar=BVHTree.FromObject(o,bpy.context.evaluated_depsgraph_get()); fu=Q.frente(P); su=Q.lado(P)
# Pontos que existem nos dois desenhos amarram o de lado no de frente; o resto e a orelha, a queixada e a nuca. (de frente, de lado)
PAR=[((663,310),(463,313)),((663,275),(445,276)),((685,370),(515,388)),((656,536),(440,546)),((632,475),(400,473)),((668,394),(444,398)),((640,441),(403,443)),((583,303),(354,310)),((623,413),(384,414)),((591,602),(369,613)),((560,545),(332,543)),((559,455),(352,455)),((622,372),(385,371)),((641,630),(478,625)),((599,440),(370,441)),((513,300),(294,300)),((513,350),(284,350)),((513,690),(309,680)),((560,660),(357,662)),((600,680),(400,695)),((636,650),(480,658))]
a=[];b=[]
for f,l in PAR:
    p=toca(*f)
    if p is None: print("PECA fora",f); continue
    a.append(Q.lado(np.array([p[:]]))[0]); b.append(l)
for g,l in(((416,403.6),(619,402)),((453.6,450),(660,447)),((374,554.5),(566,553)),((383,441),(563,447)),((376,527),(573,513)),((417,418),(617,420)),((425,490),(626,490)),((440,515),(642,505)),((400,550),(600,551)),
    ((350,668),(528,636)),((285,702),(462,670)),((230,716),(415,694)),((372,600),(553,590)),((270,724),(448,682)),((200,726),(380,710)),((420,200),(590,232)),((600,300),(675,300)),((540,200),(640,245)),((400,700),(560,690)),((300,775),(480,775))): a.append(g); b.append(l)
G=molda(np.array(a),np.array(b)-np.array(a),su,nucleo=lambda r:r)+su
Cl=np.where((P[:,0]>0)[:,None],le(LD,G),le(LM,G)); Cf=le(FR,fu)
meia=np.interp(fu[:,1],(250,300,400,480,560,600,650,680,700,727),(165,172,185,178,165,152,128,105,80,45)); raz=np.abs(fu[:,0]-513)/meia
Cl=np.where((sv(640,655,su[:,1])>0)[:,None],np.maximum(Cl,Cl+(np.array((.36,.17,.11))-Cl)*sv(640,665,su[:,1])[:,None]),Cl)
wf=(1-sv(.89,.98,raz))*sv(-.045,-.075,P[:,1])
C=Cl*(1-wf)[:,None]+Cf*wf[:,None]
q=(sv(625,645,fu[:,1])*sv(.62,.75,raz)*(P[:,1]<.0))[:,None]; C=np.maximum(C,C+(np.array((.42,.20,.13))-C)*q)
PELE=np.median(FR[560:590,400:440].reshape(-1,3),0); SOMB=le(FR,np.array([(470.,760.)]))[0]; RASPA=np.median(LD[380:420,560:590].reshape(-1,3),0); PRETO=np.array(linear("#17141a"))
tri=lambda x,a,b: a+np.abs((x-a)%(2*(b-a))-(b-a)); RT=le(LD,np.stack([tri(su[:,0],555,650),tri(su[:,1]*1.0,250,385)],1))
print("PECA pele",[round(float(x),3) for x in PELE])
# Atras da orelha e na nuca o desenho tem cabelo solto: entra o raspado, que some no pescoco.
u,v=su.T; tras=sv(455,475,u)*sv(395,430,v)+sv(436,448,u)*sv(490,510,v)+sv(395,415,u)*sv(612,636,v)+sv(418,430,u)*sv(552,566,v)+sv(570,600,u); tras=np.clip(tras,0,1)*(np.abs(P[:,0])<.092); nuca=RT+(PELE*.93-RT)*sv(500,575,v)[:,None]; C=C*(1-tras[:,None])+nuca*tras[:,None]
# Alto da cabeca: raspado no lado dela, preto debaixo do cabelo.
topo=sv(245,225,fu[:,1]); risca=sv(-.012,-.004,P[:,0])[:,None]; C=C*(1-topo[:,None])+(PRETO+(RT-PRETO)*risca)*topo[:,None]
dire=sv(.0,-.02,P[:,0]+.03)*sv(.0,.05,P[:,1]+.055)*sv(470,430,v)*(P[:,2]>1.6); C=C*(1-dire[:,None])+PRETO*dire[:,None]*1.0
# Pescoco: a pele pintada do desenho sem os fios do cabelo, com a sombra tracejada debaixo do queixo.
sob=sv(-.30,-.62,Nn[:,2])*sv(690,712,fu[:,1])*(P[:,2]>1.50); pesc=sv(722,734,fu[:,1]); q=fu.copy(); q[:,0]=513+np.clip(q[:,0]-513,-95,95); Np=le(FR,q); lat=sv(70,105,np.abs(fu[:,0]-513))[:,None]*1.0; Np=Np*(1-lat)+PELE*.80*lat
C=C*(1-pesc[:,None])+Np*pesc[:,None]; esc=np.maximum(sob,sv(735,722,v)*0)[:,None]; C=C*(1-esc)+(PELE*np.array((.52,.40,.42)))*esc
# O corpo segue o tom do rosto.
at=o.data.color_attributes["Cor"]; old=np.empty(len(P)*4,'f'); at.data.foreach_get("color",old); old=old.reshape(-1,4)[:,:3]; m=(P[:,2]>1.36)&(P[:,2]<1.46)&(P[:,1]<-.05); gan=PELE/np.median(old[m],0); corpo=old*gan
desce=sv(1.548,1.508,P[:,2])[:,None]; C=C*(1-desce)+corpo*desce; C=np.where((P[:,2]>1.50)[:,None],C,corpo)
at.data.foreach_set("color",np.concatenate([np.clip(C,0,1),np.ones((len(C),1))],1).astype('f').ravel())
# Olho: a mesma pintura cai no globo, entao a borda da palpebra e a do desenho nunca se desencontram.
for x,_ in OLHOS:
    ativo(x); m=x.modifiers.new("s",'SUBSURF'); m.levels=2; m.subdivision_type='SIMPLE'; bpy.ops.object.modifier_apply(modifier="s"); X=pontos(x); c=le(FR,Q.frente(X)); at=x.data.color_attributes.get("Cor") or x.data.color_attributes.new("Cor",'FLOAT_COLOR','POINT')
    if at.domain!='POINT': x.data.color_attributes.remove(at); at=x.data.color_attributes.new("Cor",'FLOAT_COLOR','POINT')
    at.data.foreach_set("color",np.concatenate([c,np.ones((len(c),1))],1).astype('f').ravel()); x.data.color_attributes.active_color=at
# Argolas de verdade por cima das pintadas, para aparecerem no contorno.
meio=np.array((415.,490.)); cores({"metal":"#b9b4c4"})
for (a,b),r in(((659,447),.0050),((651,489),.0050),((629,531),.0056),((588,553),.0072)):
    k=np.where((P[:,0]>.07)&(np.abs(su[:,0]-415)<60)&(np.abs(su[:,1]-490)<90))[0]; q=k[np.argmin(((G[k]-(a,b))**2).sum(1)-0*P[k,0])]; c=su[q]; R=Vector((0,(c[0]-meio[0]),-(c[1]-meio[1]))).normalized(); X=Vector((1,0,0)); T=R.cross(X)
    M=Vector(P[q])+R*r*.55 if r<.007 else Vector(P[q])+Vector((.001,0,-r*.7)); R2=R if r<.007 else Vector((0,.25,-1)).normalized(); X2=(X-R2*X.dot(R2)).normalized()
    if r>=.007: X2=Vector((0,1,0)); X2=(X2-R2*X2.dot(R2)).normalized()
    A=[anel(base(M+(R2*math.cos(t)+X2*math.sin(t))*r,(X2*math.cos(t)-R2*math.sin(t))),.0012,.0012,8) for t in[math.tau*i/28 for i in range(29)]]; loft("brinco",A,"metal")
# Raiz do cabelo entra na cabeca ao longo da risca, para nao aparecer o toco da mecha.
ar=BVHTree.FromObject(o,bpy.context.evaluated_depsgraph_get())
for x in bpy.data.objects:
    if x.name.split(".")[0]!="cabelo": continue
    for v in x.data.vertices:
        if v.co.x<-.03 or v.co.z<1.70: continue
        h=ar.find_nearest(v.co,.03)
        if h[0]: d=(v.co-h[0]).dot(h[1]); w=suave(-.024,-.010,v.co.x)*suave(.020,.010,d); v.co-=h[1]*(d+.005)*w
bpy.ops.wm.save_as_mainfile(filepath=A_+"/desenho.blend"); print("PRONTO")
