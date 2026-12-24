# O que ele joga: porta de carro, chapa de sucata e carro prensado, no tamanho do jogo, longe do corpo. Roda dentro de duro.py.
def malha_fina(o,passo):
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(7):
        e=[x for x in bm.edges if x.calc_length()>passo]
        if not e: break
        bmesh.ops.subdivide_edges(bm,edges=e,cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.normal_update(); return bm
def solta(bm,o): bm.to_mesh(o.data); bm.free(); [setattr(p,"use_smooth",True) for p in o.data.polygons]
FER,PRI=linear("#6e3216"),linear("#a3978a")
def lata(cor,escala=5,quanto=.0):
    """Tinta velha: descasca para o primer e enferruja nas manchas."""
    k_=linear(cor); cl_=mistura(k_,(1,1,1),.18)
    def f(v):
        c=v.co; n=n_(c,escala)+.5*n_(c,escala*3.1)+.25*n_(c,escala*9); c0=mistura(k_,cl_,suave(-.3,.5,n_(c+Vector((5,1,2)),escala*.7))); c0=mistura(c0,PRI,.8*suave(.20-quanto,.25-quanto,n)); return mistura(c0,mistura(FER,linear("#34180e"),suave(-.3,.4,n_(c,escala*8))),suave(.27-quanto,.33-quanto,n))
    return f
# ---------- porta: face no plano XZ, lado de fora em -Y, 1,05 de largura
DP=Vector((20,0,0)); OUT=[(-.50,-.40),(-.44,-.47),(.36,-.47),(.44,-.40),(.52,-.18),(.52,.06),(-.50,.06)]; MP=base(DP,TR,(1,0,0))
o=placa("solta_porta",OUT,.050,"lataria",MP@Matrix.Translation((0,0,-.025)),.012); bm=malha_fina(o,.030)
for v in bm.verts:
    c=v.co-DP; k=suave(.0,-.02,c.y); c2=c.copy(); c2.y-=.030*k*(1-((c.z+.20)/.30)**2)*suave(.54,.40,abs(c.x)); c2.y+=.012*k*math.exp(-((c.z+.13+.02*c.x)/.018)**2); c2.y+=.050*k*math.exp(-((Vector((c.x-.16,c.z+.30))).length/.11)**2)+.006*n_(c,7); c2.x+=.008*n_(c+Vector((2,0,0)),4); v.co=DP+c2
solta(bm,o); colore(o,lata("#3d8088",5,.03)); ap=arvore(o)
JA=[Vector((-.485,0,.05)),Vector((-.40,0,.22)),Vector((-.22,.01,.42)),Vector((-.02,.012,.475)),Vector((.32,.005,.470)),Vector((.44,0,.40)),Vector((.505,0,.05))]
q=curva(JA,60); A=[]
for i,p in enumerate(q): T=(q[min(60,i+1)]-q[max(0,i-1)]).normalized(); A.append(anel(base(DP+p,T,YY),.020,.024,10,3))
o=loft("solta_porta",A,"lataria",tampa=True); colore(o,lata("#3d8088",6,.06))
fio([DP+Vector((.245,.0,.05)),DP+Vector((.255,.0,.465))],.011,"preto",10,"solta_porta",8)
# Vidro quebrado: so sobraram os cacos dos cantos.
for P_ in([(-.47,.055),(-.10,.055),(-.20,.16),(-.27,.12),(-.31,.26),(-.35,.255)],[(.24,.055),(.24,.30),(.17,.20),(.12,.22),(.02,.055)],[(.27,.46),(.27,.30),(.33,.36),(.42,.40),(.34,.46)]): placa("solta_porta",[(x,z) for x,z in P_][::1],.007,"vidro",base(DP+Vector((0,.003,0)),TR,(1,0,0)),.001)
hz=lambda x,z:(lambda h:h[0] if h[0] else DP+Vector((x,-.03,z)))(ap.ray_cast(DP+Vector((x,-1,z)),FR,2))
fio([hz(-.40,-.02)+TR*.004,hz(-.38,-.02)+TR*.026,hz(-.30,-.02)+TR*.028,hz(-.24,-.02)+TR*.026,hz(-.22,-.02)+TR*.004],.013,"cromo",24,"solta_porta",10); torno([(.0001,.007),(.014,.006),(.017,.0)],"cromo",base(hz(-.17,-.02),TR,UP),16,"solta_porta")
A=[[hz(x,-.300)+Vector((0,y,z)) for y,z in((.004,-.016),(-.010,-.014),(-.014,0),(-.010,.014),(.004,.016))] for x in[-.47+.93*i/30 for i in range(31)]]; loft("solta_porta",A,"preto",tampa=True)
# Retrovisor pendurado, forro de dentro e dobradicas arrancadas.
c=DP+Vector((.47,-.085,.11)); fio([DP+Vector((.46,-.01,.06)),DP+Vector((.465,-.05,.075)),c],.012,"preto",8,"solta_porta",8); M=base(c,Vector((-.25,.95,.1)).normalized(),UP); torno([(.0001,-.050),(.040,-.040),(.062,-.010),(.066,.010),(.060,.014)],"lataria",M@Matrix.Diagonal((.75,1.15,1,1)),24,"solta_retro"); colore(O[[x.name for x in sc.objects if x.name.startswith("solta_retro")][-1]],lata("#3d8088",8)); torno([(.0001,.011),(.058,.011)],"cromo",M@Matrix.Diagonal((.75,1.15,1,1)),24,"solta_porta")
placa("solta_porta",[(-.42,-.36),(.32,-.36),(.42,-.16),(.42,-.02),(-.42,-.02)],.016,"plastico",base(DP+Vector((0,.022,0)),YY,(-1,0,0))@Matrix.Scale(-1,4,(1,0,0)),.006); placa("solta_porta",[(-.20,-.15),(.18,-.15),(.18,-.10),(-.20,-.10)],.050,"plastico",base(DP+Vector((0,.030,0)),YY,(-1,0,0))@Matrix.Scale(-1,4,(1,0,0)),.012)
for z in(-.05,-.30): placa("solta_porta",[(-.030,-.024),(.030,-.018),(.026,.022),(-.030,.026)],.012,"ferro2",base(DP+Vector((.535,.0,z)),Vector((.15,1,0)).normalized(),(1,0,0)),.003)
# ---------- chapa: telha de ferro torcida, com beirada rasgada, rebites e faixa de perigo
DC=Vector((23,0,0)); nx,nz=88,108; vs=[]; W_,H_=.30,.40
for i in range(nx+1):
    for j in range(nz+1):
        u,v_=2*i/nx-1,2*j/nz-1; x=W_*u*(1+.10*n_(Vector((v_*3.2,1,0)),1)*(abs(u)>.0)*abs(u)**3)+.05*u**3*n_(Vector((v_*9,7*(u>0),0)),1); z=H_*v_*(1+.0)+.055*abs(v_)**5*(1 if v_>0 else -1)*(n_(Vector((u*8,3 if v_>0 else 9,0)),1)-.2)
        y=.060*u*u-.040+.012*n_(Vector((u*2,v_*2,1)),1)+.0085*math.sin(u*26)*(abs(v_)<.97)+.05*suave(.5,1,u*.7+v_*.7); vs.append(DC+Vector((x,y,z)))
o=obj("solta_chapa",vs,[(i*(nz+1)+j,(i+1)*(nz+1)+j,(i+1)*(nz+1)+j+1,i*(nz+1)+j+1) for i in range(nx) for j in range(nz)],"lataria"); mod(o,'SOLIDIFY',thickness=.012,offset=0)
[setattr(p,"use_smooth",True) for p in o.data.polygons]; lt1=lata("#8c8780",5,.10); AMA,PRT=linear("#e08a1e"),linear("#1d1b1a")
def cor_ch(v):
    c=v.co-DC; k=lt1(v); f=suave(.095,.088,abs(c.z-.16-.03*c.x)); fx=AMA if ((c.x*1.0+c.z)*9.5)%1<.5 else PRT; gasto=suave(.10,.22,n_(v.co,16)+.3*n_(v.co,40)); return mistura(k,fx,f*(1-gasto)*.95)
colore(o,cor_ch); ach=arvore(o)
for x,z in((-.22,-.32),(.22,-.31),(-.23,.02),(.23,.0),(-.21,.33),(.18,.33),(0,-.33)):
    h=ach.ray_cast(DC+Vector((x,-1,z)),FR,2)
    if h[0]: torno([(.0001,.012),(.011,.010),(.016,.0),(.016,-.004)],"ferro",base(h[0],TR,UP),12,"solta_chapa")
A=[anel(base(DC+p,T,YY),.015,.015,8) for p,T in(((Vector((-.16,-.045,-.42))),UP),(Vector((-.155,-.055,-.2)),UP),(Vector((-.16,-.060,.05)),UP),(Vector((-.15,-.050,.24)),UP))]; loft("solta_chapa",A,"ferro2",tampa=True)
# ---------- carro prensado: um cubo de lata dobrada de 1,0 de lado, com roda, para-choque, farol e cano de fora
DQ=Vector((26,0,.5)); o=placa("solta_prensa",[(-.5,-.46),(.5,-.46),(.5,.46),(-.5,.46)],.96,"lataria",Matrix.Translation(DQ-UP*.48),.05); bm=malha_fina(o,.032); CORES=[linear(h) for h in("#b5391f","#b5391f","#3d8088","#c9a43a","#8c8780","#b5391f")]; QT={}
def dobra(c):
    """Camadas de lata amassada: linhas quase deitadas, que ondulam e se quebram."""
    f=c.z*8.5+1.5*n_(c,2.1)+.7*n_(c,5.3); r=f-math.floor(f); return r,math.floor(f)
for v in bm.verts:
    c=v.co-DQ; r,k=dobra(c); lado_=suave(.40,.46,max(abs(c.x)/1.0,abs(c.y)/.92)); fun=-.060*(math.exp(-(r/.13)**2)+math.exp(-((1-r)/.13)**2))+.030*math.sin(math.pi*r)
    topo_c=suave(.42,.47,abs(c.z)); d=v.normal*(fun*lado_*(1-topo_c)+.055*(n_(c,4.2)+.5*abs(n_(c,9)))*topo_c+.035*n_(c+Vector((9,0,0)),6)); v.co+=d
bm.normal_update(); solta(bm,o); lt2=lata("#b5391f",4,.06)
def cor_pr(v):
    c=v.co-DQ; r,k=dobra(c); b=CORES[int(k*7+3)%6] if abs(c.z)<.44 else CORES[0]; n=n_(c,6)+.5*n_(c,19)+.25*n_(c,50); q=mistura(b,PRI,.7*suave(.20,.26,n)); q=mistura(q,FER,suave(.24,.32,n)); return mistura(q,PRT,.80*max(suave(.16,.02,r),suave(.86,.98,r))*(abs(c.z)<.45))
colore(o,cor_pr)
M=base(DQ+Vector((.20,-.47,-.16)),Vector((.12,-1,.10)).normalized(),UP); torno([(.10,.0),(.155,.055),(.205,.070),(.232,.040),(.236,-.02),(.215,-.08)],"pneu",M,40,"solta_prensa",lambda a,h:1+.012*math.sin(a*24)*(h<.05)+.05*math.sin(a+1)); torno([(.0001,.040),(.040,.044),(.052,.030),(.110,.020),(.140,.040),(.158,.052),(.158,.030)],"cromo",M,30,"solta_prensa",lambda a,h:1+.04*math.sin(a+1)); [torno([(.0001,.050),(.010,.048),(.012,.030)],"ferro2",M@Matrix.Translation((.080*math.cos(t),.080*math.sin(t),0)),6,"solta_prensa") for t in[math.tau*i/5 for i in range(5)]]
fio([DQ+Vector((-.56,-.30,.22)),DQ+Vector((-.45,-.53,.17)),DQ+Vector((-.12,-.56,.20)),DQ+Vector((.18,-.50,.25)),DQ+Vector((.42,-.53,.20)),DQ+Vector((.57,-.36,.26))],lambda t:.040+.008*math.sin(t*17),"cromo",40,"solta_prensa",12)
M=base(DQ+Vector((-.27,-.47,-.03)),Vector((-.18,-1,-.08)).normalized(),UP); torno([(.105,-.03),(.112,.030),(.100,.044),(.092,.034)],"cromo",M,28,"solta_prensa"); torno([(.0001,.052),(.050,.046),(.093,.030)],"farol",M,28,"solta_prensa"); colore([x for x in sc.objects if x.name.startswith("solta_prensa") and x.data.materials[0].name.startswith("farol")][-1],lambda v:mistura(linear("#fff3cf"),linear("#8a8372"),suave(.03,.09,(v.co-M.translation).length)))
fio([DQ+Vector((.46,.10,.40)),DQ+Vector((.58,.05,.46)),DQ+Vector((.66,-.05,.60))],.034,"ferro2",12,"solta_prensa",10); fio([DQ+Vector((-.46,.20,-.30)),DQ+Vector((-.60,.16,-.34)),DQ+Vector((-.64,.02,-.30)),DQ+Vector((-.52,-.06,-.22))],.020,"ferro",16,"solta_prensa",8)
placa("solta_prensa",[(-.13,-.045),(.13,-.045),(.13,.045),(-.13,.045)],.010,"creme",base(DQ+Vector((-.10,-.515,-.335)),Vector((.05,-1,.12)).normalized(),(1,0,.10)),.004)
for i,ch_ in enumerate(((-.085,-.05),(-.045,.02),(.02,-.01),(.07,.03))): placa("solta_prensa",[(ch_[0]-.012,-.024),(ch_[0]+.012,-.024),(ch_[0]+.012,.024),(ch_[0]-.012,.024)],.0135,"preto",base(DQ+Vector((-.10,-.515,-.335)),Vector((.05,-1,.12)).normalized(),(1,0,.10)),.002)
