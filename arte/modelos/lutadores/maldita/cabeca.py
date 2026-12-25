# Cabelo descolorido, picotado e sem pente, com a raiz escura; coleira de osso com a corrente arrebentada. Roda dentro de duro.py.
RE,RC_,CI,PO,SO=(linear(h) for h in("#1f1310","#5a3d2b","#8a7350","#f0dba4","#8f6b3a"))
K=Vector((0,-.012,1.668)); RX,RY,RZ=.082,.108,.112
def eixo(p): b=IC@p; return MC@Vector((0,-.010+.0*b.y,min(b.z,1.668)))
corpo_ca=junta_arv(corpo,ca,*[o for o in sc.objects if o.type=='MESH' and o.name.split(".")[0]=="gola"]); H=Mechas(pele,eixo,(RE,RC_,CI,PO,SO))
def ell(az,el,h):
    a,e_=math.radians(az),math.radians(el); return Vector((math.sin(a)*math.cos(e_)*(RX+h),K.y-math.cos(a)*math.cos(e_)*(RY+h),K.z+math.sin(e_)*(RZ+h)))
def fora(p,d):
    """Nunca entra na pele nem no casaco, e na altura do rosto fica do lado."""
    b=IC@p
    if 1.515<b.z<1.728 and b.y<-.045: s=1 if b.x>=0 else -1; b.x=s*max(abs(b.x),.069+.006*suave(1.70,1.60,b.z)); p=MC@b
    p=H.fora(p,d); h=corpo_ca.find_nearest(p,.06)
    if h[0]:
        k=(p-h[0]).dot(h[1]); 
        if h[1].dot((p-Vector((0,CY,p.z))).normalized())>-.2 and k<d and p.z<1.56: p=p+h[1]*(d-k)
    return p
RI=.022   # a risca nem fica no meio
def madeixa(az,h,fim,larg,ponta,vira=.0,cheio=1.0,desce_de=8,gira=0,n=30):
    """Sai da risca, cobre a cabeca naquela volta e cai ate `fim` (altura na medida da cabeca)."""
    s=1 if (az+180)%360-180>=0 else -1; t=abs((az+180)%360-180); r0=ell(az*.5 if t<150 else az,88 if t<120 else 74,-.002); r0.x=r0.x*.35+RI*.65*(1-suave(110,170,t)); r0.z=max(r0.z,1.768-.02*suave(60,20,t)); az+=u_(-3,3)
    P=[r0]+[ell(az+u_(-2,2),e_,h*k) for e_,k in((66,.62),(44,.95),(22,1.12),(desce_de,1.2))]; u=P[-1]; d=Vector((u.x,u.y-K.y,0)).normalized(); L=u.z-fim; am=u_(.006,.016); fa=u_(0,6)
    for k in(.28,.55,.80,1.0): P.append(Vector((u.x,u.y,u.z-L*k))+d*(cheio*.030*math.sin(math.pi*min(1,k*.85))-.012*k+vira*max(0,k-.55)*2.2)+Vector((-d.y,d.x,0))*(am*math.sin(fa+k*5.5)))
    H.faz([MC@P[0]]+[fora(MC@p,.004+.35*h) for p in P[1:]],larg,larg*.24,n=n,gira=gira,ponta=ponta,cheia=u_(.55,.72),raiz=.50)
# Forro escuro que fecha a cabeca, depois tres camadas cada vez mais claras e mais curtas.
for i in range(26): madeixa(58+244*(i+u_(.3,.7))/26,.007,u_(1.44,1.50),.0245,.42,0,.6)
for i in range(38): madeixa(52+256*(i+u_(.1,.9))/38,.017,u_(1.33,1.44),u_(.015,.023),u_(.33,.46),u_(-.012,.030),1.0,gira=u_(-.25,.25))
for i in range(40): madeixa(50+260*(i+u_(.1,.9))/40,.026,u_(1.34,1.54),u_(.009,.017),u_(.32,.46),u_(.0,.045),1.2,gira=u_(-.5,.5))
for i in range(30): madeixa(56+248*r_.random(),.034,u_(1.46,1.62),u_(.006,.012),u_(.34,.50),u_(.020,.060),1.3,14,gira=u_(-.6,.6),n=24)
# Alto da cabeca amassado: no de quem dormiu de lado.
for i in range(20):
    az=u_(75,285); a=ell(az,u_(70,86),.012); b=ell(az+u_(-14,14),u_(54,64),.036); c=ell(az+u_(-26,26),u_(30,44),.046); H.faz([MC@a,MC@b,MC@c,MC@(c+Vector((c.x*.20,(c.y-K.y)*.20,u_(-.045,-.010))))],u_(.007,.012),.0030,n=18,gira=u_(-.4,.4),ponta=u_(.42,.60),cheia=.5)
# Franja torta: cai por cima do olho direito dela e abre do outro lado, sem tapar o rosto.
def testa_p(pts,larg,ponta=.36): H.faz([H.fora(MC@Vector(p),.0035) for p in pts],larg*.85,larg*.24,n=22,gira=u_(-.2,.2),ponta=ponta,cheia=.55,raiz=.5)
for x1,y1,z1,x2,z2,la in((-.030,-.142,1.735,-.050,1.655,.0125),(-.046,-.134,1.732,-.066,1.622,.0160),(-.060,-.120,1.728,-.078,1.575,.0190),(-.014,-.146,1.738,-.026,1.678,.0085),(-.038,-.140,1.738,-.052,1.690,.0100),(-.070,-.104,1.724,-.086,1.545,.0200)):
    testa_p([(RI-.004,-.074,1.768),(RI*.3+x1*.55,-.124,1.762),(x1,y1-.012,z1),((x1+x2)/2-.004,y1-.018,(z1+z2)/2),(x2,y1-.004+.010*(abs(x2)>.06),z2)],la)
for x1,y1,z1,x2,z2,la in((.046,-.134,1.734,.070,1.640,.0140),(.060,-.118,1.728,.080,1.590,.0180),(.034,-.142,1.738,.055,1.690,.0090),(.070,-.100,1.722,.087,1.550,.0190)):
    testa_p([(RI+.004,-.074,1.768),(RI*.6+x1*.55,-.122,1.762),(x1,y1-.012,z1),((x1+x2)/2+.005,y1-.016,(z1+z2)/2),(x2,y1+.004,z2)],la)
H.junta("cabelo")
# Fios soltos para todo lado.
for i in range(26):
    az=u_(0,360); t=abs((az+180)%360-180)
    if t<48: continue
    a=ell(az,u_(20,80),.020); d=Vector((a.x,a.y-K.y,u_(-.05,.05))).normalized(); b=a+d*u_(.018,.036)-UP*.01; H.faz([MC@a,MC@b,MC@(b+d*u_(.006,.030)-UP*u_(.03,.10))],u_(.0028,.0045),.0022,n=14,m=6,gira=u_(-1,1),ponta=.1)
H.junta("fio_solto")
# Sobrancelha escura: a cor de verdade dela.
S_=Mechas(pele,hc(0,-.01,1.60),(linear("#1c100e"),linear("#4a3024"),CI,PO))
for s in(1,-1):
    for d_,l in((0,.0046),(.0018,.0034)):
        P=[]
        for k in range(8):
            t=k/7; x=.0130+.049*t; z=1.6720+d_+.0125*math.sin(math.pi*min(1,t*.80+.08))+(.0025 if s<0 else -.001); h=pele.ray_cast(hc(s*x,-.4,z),(RC@Vector((0,1,0))).normalized()); P.append(h[0]+h[1]*.0006)
        S_.faz(P,l,.0022,n=20,m=8,cheia=.45,raiz=.6)
S_.junta("sobrancelha")
# ---------- coleira: tira de couro, dentes de osso e a corrente pendurada na frente
ZL=ZP+.040; Rl=cintura(ZL,.0,[pele],alt=.012); incl=lambda g:.016*math.cos(math.radians(g)); A=[]
def no_pesc(g,z,f): p=na_cintura(Rl,0,ZL+z-incl(g),g,f); a=math.radians(g); return p,Vector((math.sin(a),-math.cos(a),0))
for i in range(73): g=360*(i%72)/72; A.append([no_pesc(g,z,f)[0] for z,f in((-.013,-.003),(-.013,.0045),(-.010,.0065),(.010,.0065),(.013,.0045),(.013,-.003))])
loft("coleira",A,"couro",fecha=False)
OS1,OS2=linear("#e4d8ba"),linear("#8a6f4c")
for i in range(15):
    g=360*(i+.5)/15+u_(-3,3); p,d=no_pesc(g,-.006,.0085); fr=suave(120,0,min(g,360-g)); L=(.020+.026*fr)*u_(.85,1.15); X=UP.cross(d).normalized(); P=[p+UP*.010,p-UP*L*.45+d*.006,p-UP*L+d*(.002+.006*fr)+X*u_(-.004,.004)]; o=fio(P,lambda t,L=L:(.0062+.05*(L-.02))*(1-suave(.15,1,t)**1.1)*(1 if t>.08 else .75)+.0004,"osso",12,"dente",8); z0=p.z; colore(o,lambda v,z0=z0,L=L:mistura(OS2,OS1,suave(-.2,.55,(z0-v.co.z)/L+.15*noise.noise(v.co*90)))); torno([(.0001,.0040),(.0030,.0030),(.0044,.0002)],"ferro",base(p+UP*.004+d*.0052,d,UP),8,"coleira")
p,d=no_pesc(0,-.004,.010); fio([p+d*.004+Vector((.0105*math.cos(a),0,.0105*math.sin(a)-.008)) for a in[math.tau*k/20 for k in range(21)]],.0026,"ferro",24,"argola",8)
are2=junta_arv(corpo,re_); P=[p+d*.004-UP*.018]
for z,x in((ZL-.075,.004),(ZL-.12,.010),(ZL-.165,.012),(ZL-.205,.018)): h=are2.ray_cast(Vector((x,-.6,z)),Vector((0,1,0)),1); P.append(h[0]+Vector((0,-.0085,0)))
corrente(P,.0115,.0025,"ferro","corrente")
sc["corrente"]=[x for p_ in P for x in p_]
