# Espada quebrada com lamina de luz. Roda dentro de duro.py. Vai tambem para ../ronin_armas.glb.
LAM=.93      # ate onde vai a luz, contando do meio do punho
def _curva(z): return .058*max(0,(z-.12)/.8)**2      # a lamina enverga para tras (-x e o fio)
def espada(M):
    """Punho no eixo z, meio da mao em z=0, lamina para +z, fio para -x."""
    antes=set(sc.objects); P=lambda x,y,z:M@Vector((x+_curva(z),y,z))
    # Punho enrolado em cordao, com losangos.
    A=[]
    for i in range(37):
        z=-.135+.245*i/36; r=1+.05*math.sin(i*1.9); A.append([P(.0175*r*math.cos(a),.0128*r*math.sin(a),z) for a in[math.tau*k/14 for k in range(14)]])
    loft("punho",A,"couro",tampa=True)
    for s in(1,-1): fio([P(.0190*math.cos(t*9.2)*1.0,s*.0142*math.sin(t*9.2),-.125+.225*t) for t in[k/80 for k in range(81)]],.0030,"pano",80,"punho",6)
    torno([(.0001,-.150),(.013,-.150),(.0195,-.143),(.0205,-.130),(.0175,-.124)],"ferro",M@Matrix.Diagonal((1,.78,1,1)),20,"punho")
    # Guarda gasta, com uma bateria de luz presa nela.
    torno([(.012,.110),(.042,.110),(.0455,.113),(.0455,.119),(.042,.122),(.012,.122)],"ferro",M@Matrix.Diagonal((1,.86,1,1)),36,"guarda",lambda a,h:1+.05*math.cos(4*a)-(.16 if 1.9<a<2.35 else 0))
    torno([(.012,.122),(.0205,.123),(.0205,.134),(.016,.137)],"ouro",M@Matrix.Diagonal((1,.62,1,1)),24,"guarda")
    for y in(.0175,-.0175): fio([P(-.004,y,.124),P(-.004,y*.95,.150),P(-.002,y*.62,.190)],.0042,"ferro",8,"guarda",8); torno([(.0001,-.012),(.0036,-.011),(.0036,.011),(.0001,.012)],"aceso",M@Matrix.Translation((_curva(.15)-.0085,y*1.02,.152)),10,"celula")
    # Aco: um palmo e pouco, partido em dente.
    def corte(z,k): return[P(-.0170*k,0,z),P(-.0060*k,-.0036,z),P(.0150*k,-.0042,z),P(.0175*k,0,z),P(.0150*k,.0042,z),P(-.0060*k,.0036,z)]
    A=[corte(.120+.19*i/12,1) for i in range(13)]; o=loft("aco",A,"aco",tampa=True)
    vs=o.data.vertices; q0=[(-.017,.390),(-.006,.352),(.015,.415),(.0175,.402),(.015,.415),(-.006,.352)]; me=o.data
    B=[]; base_=len(vs)-6
    ponta=[P(-.0168,0,.392),P(-.0060,-.0022,.350),P(.0100,-.0026,.408),P(.0172,0,.372),P(.0100,.0026,.408),P(-.0060,.0022,.350)]
    vs_=[v.co.copy() for v in vs]+ponta; fs=[tuple(p.vertices) for p in me.polygons if len(p.vertices)==4]+[(5,4,3,2,1,0)]+[(base_+k,base_+(k+1)%6,base_+6+(k+1)%6,base_+6+k) for k in range(6)]+[(base_+6,base_+7,base_+11),(base_+7,base_+8,base_+10,base_+11),(base_+8,base_+9,base_+10)]
    bpy.data.objects.remove(o); obj("aco",vs_,fs,"aco",liso=False)
    # Luz: preenche o que falta, saindo do meio do aco.
    A=[]
    for i in range(29):
        t=i/28; z=.150+(LAM-.150)*t; k=1-.12*t if t<.90 else (1-.108)*max(.02,1-((t-.90)/.10)**1.6); e=.0080*(1-.35*t)*(1 if t<.93 else .5); d=.0095*suave(.88,1,t); A.append([P(-.0310*k+d*2,0,z),P(-.004*k+d,-e,z),P(.0180*k+d*.5,-e*.8,z),P(.0240*k+d*.5,0,z),P(.0180*k+d*.5,e*.8,z),P(-.004*k+d,e,z)])
    loft("lamina",A,"aceso",tampa=True)
    for x in set(sc.objects)-antes: x["arma"]="lamina" if x.name.startswith("lamina") else "espada"
W0,W1=B_["mao.R"]; dm=(W1-W0).normalized(); fr_m=Vector((0,-1,.10)); fr_m=(fr_m-dm*fr_m.dot(dm)).normalized(); palma=W0+dm*.108*(W1-W0).length/.128+Vector((.030,.012,.0))
QE=base(palma,fr_m,-dm); espada(QE); sc["quadro_espada"]=[x for l in QE for x in l]
