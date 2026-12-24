# Patins da Entregadora. Roda dentro de duro.py: tudo no pe esquerdo, espelhado depois.
Lp=bordas(pa); fpa=Fora(arvore(pa),pele); mod(pa,'SMOOTH',factor=.4,iterations=2)
cp=[v.co for v in pa.data.vertices if v.co.z<R0+.05]; tras=max(c.y for c in cp); fre=min(c.y for c in cp); mx=lambda t:(lambda q:(min(q)+max(q))/2)([c.x for c in cp if t(c)]); H=Vector((mx(lambda c:c.y>tras-.06),tras,R0)); T=Vector((mx(lambda c:c.y<fre+.06),fre,R0)); fp=(T-H); LP=fp.length; fp.normalize(); XP=Vector((-fp.y,fp.x,0))
if XP.x<0: XP=-XP
pf_=lambda c:(c-H).dot(fp)/LP
bm=bmesh.new(); bm.from_mesh(pa.data); risca(bm,H+fp*LP*.79+UP*.03,(fp-UP*.55).normalized(),lambda c:c.z<R0+.12); risca(bm,H+fp*LP*.25,(fp+UP*.18).normalized(),lambda c:c.z<R0+.17); bm.to_mesh(pa.data); bm.free()
tipo=[1 if (p.center-(H+fp*LP*.79+UP*.03)).dot(fp-UP*.55)>0 and p.center.z<R0+.12 or (p.center-(H+fp*LP*.25)).dot(fp+UP*.18)<0 and p.center.z<R0+.17 else 0 for p in pa.data.polygons]; pinta(pa,["patim","patim2","almofada"])
for p,m in zip(pa.data.polygons,tipo): p.material_index=m
mod(pa,'SOLIDIFY',thickness=.0060,offset=-1,material_offset=2,material_offset_rim=2)
for p in pa.data.polygons: p.use_smooth=True; p.material_index=min(2,p.material_index)
apa=arvore(pa)
def patins_():
    for l in Lp: debrum(reparte(l,80),fpa,lambda p,B:B.z<0,.016,"almofada",.0045,.006,alisa=5)
    # Lingua e cadarco.
    linha=[]
    for k in range(9):
        t=k/8
        if t<.55: z=R0+.235-.115*t/.55; c=F0.lerp(K,max(0,(z-F0.z)/(K.z-F0.z))); h=apa.ray_cast(Vector((c.x+.004,-.5,z)),FR,1)
        else: u=(t-.55)/.45; o_=H+fp*LP*(.44+.26*u)+UP*.30; h=apa.ray_cast(o_,Vector((0,.10,-1)).normalized(),1)
        linha.append((h[0],h[1] if h[1].y<.3 else -h[1]))
    lg=[p+n*.003 for p,n in linha]; fita([linha[0][0]+UP*.030-FR*.004]+lg,fpa,.021,"almofada",.0030,longe=.07,afina=False,nome="lingua",lados=7)
    for k,(p,n) in enumerate(linha):
        for s in(1,-1): h=apa.find_nearest(p+XP*s*.026); no=h[1] if h[1].dot(n)>0 else -h[1]; torno([(.0050,.002),(.0056,.0048),(.0034,.0056),(.0028,.0036)],"ferro",base(h[0],no),10,"ilhos")
        if k<8:
            q_,m_=linha[k+1]
            for s in(1,-1):
                a=apa.find_nearest(p+XP*s*.024); b=apa.find_nearest(q_-XP*s*.024); fita([a[0],(a[0]+b[0])/2,b[0]],fpa,.0044,"cadarco",.0088 if s>0 else .0070,longe=.05,afina=False,nome="cadarco",lados=5)
    # Tira com fivela no tornozelo.
    c=F0+UP*.035; e=(K-F0).normalized(); voltas(apa,c,(e-FR*.30).normalized(),0,.4,.0135,.0024,"patim2",ate=.20,n=60,max_=1.6,nome="tira"); h=apa.ray_cast(c+Vector((.3,-.035,.004)),Vector((-1,0,0)),.4)[0]; M=base(h+XX*.004,XX,FR); placa("fivela",[(-.020,-.012),(.020,-.012),(.020,.012),(-.020,.012)],.007,"ferro",M,.002); placa("fivela",[(-.013,-.0075),(.013,-.0075),(.013,.0075),(-.013,.0075)],.0085,"aceso2",M,.0015)
    # Chapa debaixo da bota: um contorno so, do salto ao bico.
    pr=((0,.022),(.05,.034),(.18,.038),(.42,.032),(.62,.044),(.80,.046),(.94,.032),(1.0,.010))
    def wp(t):
        for (a,b),(c_,d) in zip(pr,pr[1:]):
            if t<=c_: return b+(d-b)*(t-a)/(c_-a)
        return pr[-1][1]
    TS=[i/30 for i in range(31)]; ct=lambda ex,z:[H+fp*(LP*(.015+.97*t))+XP*(sg*(wp(t)+ex))+UP*(z) for sg,q_ in((1,TS),(-1,TS[::-1])) for t in q_]
    loft("sola",[ct(-.004,-.0165),ct(.0035,-.0155),ct(.0045,-.006),ct(.0060,.004),ct(.0055,.0150),ct(0,.0185),ct(-.012,.019)],"sola",tampa=True); loft("sola",[ct(.0052,-.0135),ct(.0074,-.0125),ct(.0074,-.0085),ct(.0052,-.0075)],"aceso",tampa=False)
    # Eixos e rodas.
    rr=.0375; zc=rr-R0
    for t in(.17,.76):
        m=H+fp*LP*t; ex=m+UP*zc; fio([m-UP*.016,m-UP*.030+fp*.004,ex+UP*.006],lambda u:.0165-.006*u,"ferro",8,"eixo",14); fio([m-UP*.016-fp*.030,ex+UP*.010-fp*.004],.0065,"ferro",4,"eixo",10); torno([(.0105,-.006),(.0135,-.004),(.0135,.004),(.0105,.006)],"adesivo",base(m-UP*.0235,UP,(1,0,0)),18,"eixo"); fio([ex-XP*.060,ex+XP*.060],.0056,"ferro",3,"eixo",10)
        for s in(1,-1):
            M=base(ex+XP*s*.040,XP*s,UP); torno([(.0200,-.0165),(.0330,-.0165),(.0365,-.0130),(rr,-.0060),(rr,.0060),(.0365,.0130),(.0330,.0165),(.0290,.0168)],"roda",M,34,"roda"); torno([(.0290,.0164),(.0285,.0182),(.0215,.0182),(.0205,.0160)],"aceso",M,34,"roda"); torno([(.0205,.0135),(.0160,.0150),(.0085,.0150),(.0075,.0215),(.0001,.0215)],"ferro",M,20,"roda")
            for k in range(5): a=math.tau*k/5; torno([(.0001,.0165),(.0024,.0160),(.0030,.0145)],"plastico",M@Matrix.Translation((.0130*math.cos(a),.0130*math.sin(a),0)),8,"roda")
    # Freio de borracha no bico.
    m=H+fp*LP*.965; d=(fp*.75-UP).normalized(); torno([(.0080,-.010),(.0085,.012),(.0215,.016),(.0235,.024),(.0225,.036),(.0150,.040),(.0001,.0405)],"adesivo",base(m-UP*.012,d,XP),24,"freio")
    # A seta no lado de fora do cano e costuras da biqueira.
    c=F0+UP*.085; estampa(marca(.030),apa,Vector((-1,.10,0)).normalized(),FR*-1,UP,Vector((c.x,c.y+.006,c.z)),"adesivo",.0014,nome="marca",aneis=2,longe=.25)
par(patins_); espelha(pa)
