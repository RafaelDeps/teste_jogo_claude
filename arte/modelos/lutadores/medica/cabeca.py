# Cabelo chanel assimetrico com mecha grisalha, espelho na testa e mascara no queixo. Roda dentro de duro.py.
ESC,CLA,GRI,BRA=linear("#0f0c12"),linear("#4a3f58"),linear("#8d8896"),linear("#d9d5dc"); H=Mechas(pele,hc(0,-.01,1.62),(ESC,CLA,GRI,BRA))
def na_pele(p,f): h=pele.find_nearest(MC@p); return h[0]+h[1]*f
def cranio(th,ph,f=0):
    """th: volta (0 frente, 90 esquerda dela, 180 nuca); ph: 0 no alto, 90 na altura da orelha."""
    a,b=math.radians(th),math.radians(ph); d=Vector((math.sin(a)*math.sin(b),-math.cos(a)*math.sin(b),math.cos(b))); return na_pele(Vector((0,.004,1.660))+d*.13,f)
RISCA=Vector((.030,-.070,1.748))   # risca do lado esquerdo dela
# Volta de mechas longas: do alto ate a ponta, curtas na nuca e compridas na frente (lado direito mais longo).
def comprimento(th):
    t=abs((th+180)%360-180); frente=suave(150,45,t); return (1.600-.072*frente if th%360>180 else 1.612-.040*frente)
for cam,(f,la,n,mais) in enumerate(((.004,.0230,30,0),(.010,.0190,26,.004),(.016,.0130,20,.010))):
    for k in range(n):
        th=34+292*(k+.5*(cam%2)+u_(-.25,.25))/n; dirt=th%360>180; t=abs((th+180)%360-180); raiz_=cranio(th*.35 if th<180 else 360-(360-th)*.35,16+u_(-3,3),.001) if True else None
        r0=MC.inverted()@raiz_; r0.x=r0.x*.4+RISCA.x*.6; r0.z=max(r0.z,1.742); z1=comprimento(th)+u_(-.006,.006)+mais
        P=[na_pele(r0,.0005)]
        for ph in(34,54,72,88): P.append(cranio(th,ph,f+.006+.012*math.sin(math.radians(ph))))
        c=IC@P[-1]; ab_=.010 if t>140 else .016; o=Vector((c.x,c.y+.012,0)); d=o.normalized() if o.length>1e-4 else Vector((0,1,0))
        P.append(MC@Vector((c.x*1.06,c.y*1.04+ab_*d.y*.4,(c.z+z1)/2))); fecha=.86 if t>120 else .92; P.append(MC@Vector((c.x*fecha,c.y*(.98 if t>120 else 1.0)-(.012 if t<110 else 0),z1)))
        cinza=dirt and 34<t<50; H.faz(P,la*u_(.85,1.15),.0085,n=26,gira=u_(-.15,.15),gris=1.0 if cinza else u_(0,.25),ponta=None if not cinza else -.4,cheia=.80,raiz=.55)
# Franja comprida jogada para o lado direito dela.
for k in range(11):
    t=k/10; r0=Vector((RISCA.x-.004*k,-.080-.0016*k,1.744-.0004*k)); x1=-.034-.050*t; z1=1.690-.062*t; br=False
    H.faz([na_pele(r0,.0005),na_pele(Vector((.012-.022*t,-.120,1.738)),.010),na_pele(Vector((-.022-.030*t,-.122+.018*t,1.718-.010*t)),.013),MC@Vector((x1-.006,-.104+.030*t,z1+.016)),MC@Vector((x1-.002,-.100+.030*t,z1-.012-.02*t))],.0125*u_(.85,1.2),.0062,n=22,gira=u_(-.2,.2),gris=.95 if br else u_(0,.2),ponta=-.4 if br else None,cheia=.72,raiz=.55)
H.junta("cabelo")
# Fios soltos.
for x,y,z,dx,L_ in((.066,-.086,1.720,.016,.095),(-.074,-.070,1.700,-.012,.115)):
    p=Vector((x,y,z)); H.faz([na_pele(p,-.001),MC@(p+Vector((dx*.6,-.020,.004))),MC@(p+Vector((dx,-.022,-L_*.5))),MC@(p+Vector((dx*.6,-.016,-L_)))],.0058,.004,n=16,gira=u_(-.6,.6))
H.junta("fio_solto")
# Sobrancelhas finas e altas.
S_=Mechas(pele,hc(0,-.01,1.60),(linear("#0f0c10"),linear("#2c2430"),GRI,BRA))
for s in(1,-1):
    for d_,l in((0,.0040),(.0016,.0030)):
        P=[]
        for k in range(8):
            t=k/7; x=.0130+.049*t; z=1.6725+d_+.0135*math.sin(math.pi*min(1,t*.80+.08))+(.0025 if s<0 else 0); h=pele.ray_cast(hc(s*x,-.4,z),(RC@Vector((0,1,0))).normalized()); P.append(h[0]+h[1]*.0006)
        S_.faz(P,l,.0020,n=20,m=8,cheia=.45,raiz=.6)
S_.junta("sobrancelha")
# ---------- faixa de couro e espelho redondo, levantado e de lado
aca_=junta_arv(corpo,O["cabelo"])
def testa_(th,ph,f): 
    a,b=math.radians(th),math.radians(ph); d=(RC@Vector((math.sin(a)*math.sin(b),-math.cos(a)*math.sin(b),math.cos(b)))).normalized(); c=hc(0,.004,1.660); h=aca_.ray_cast(c+d*.4,-d,.4); return (h[0] if h[0] else c+d*.12)+d*f,d
A=[]; Rf=[]
for i in range(72): th=360*i/72; p,d=testa_(th,58+16*(1-math.cos(math.radians(th)))/2,0); Rf.append((p-hc(0,.004,1.660)).length)
for _ in range(5): Rf=[max(Rf[i],(Rf[i-1]+Rf[i]+Rf[(i+1)%72])/3) if _<2 else (Rf[i-1]+2*Rf[i]+Rf[(i+1)%72])/4 for i in range(72)]
for i in range(73):
    th=360*(i%72)/72; ph=58+16*(1-math.cos(math.radians(th)))/2; a,b=math.radians(th),math.radians(ph); d=(RC@Vector((math.sin(a)*math.sin(b),-math.cos(a)*math.sin(b),math.cos(b)))).normalized(); p=hc(0,.004,1.660)+d*Rf[i%72]; V=(UP-d*UP.dot(d)).normalized(); A.append([p+V*x+d*f for x,f in((-.0105,-.003),(-.0105,.003),(-.008,.005),(.008,.005),(.0105,.003),(.0105,-.003))])
loft("faixa",A,"couro",fecha=False)
i=5; th=25; ph=58; a,b=math.radians(th),math.radians(ph); d=(RC@Vector((math.sin(a)*math.sin(b),-math.cos(a)*math.sin(b),math.cos(b)))).normalized(); pj=hc(0,.004,1.660)+d*(Rf[5]+.006); torno([(.0001,.012),(.007,.011),(.0095,.006),(.0095,-.003)],"latao",base(pj,d,XX),16,"espelho")
nz=(RC@Vector((.30,-.86,.50))).normalized(); ce=pj+d*.020+UP*.026; fio([pj+d*.008,pj+d*.016+UP*.010,ce-nz*.004],.0042,"latao",12,"espelho",8); ME=base(ce,nz,XX); torno([(.0001,-.004),(.030,-.002),(.040,.004),(.0425,.0085),(.0405,.0105),(.0385,.0085)],"latao",ME,40,"espelho")
es=torno([(.0060,.0005),(.018,.0020),(.030,.0052),(.0390,.0090)],"espelho",ME,40,"espelho_vidro"); torno([(.0001,.0002),(.0060,.0004),(.0064,.0020),(.0052,.0024)],"tinta",ME,16,"espelho"); IE=ME.inverted(); colore(es,lambda v:(lambda p:mistura(mistura(linear("#5f7f96"),linear("#f4fbff"),suave(-.03,.03,p.y+.5*p.x)),linear("#8dffd0"),.45*suave(.0,-.035,p.y)))(IE@v.co))
# ---------- mascara cirurgica puxada para o queixo, com pregas e elastico ate a orelha
A=[]
for i in range(13):
    t=i/12; l=[]
    for k in range(33):
        u=2*k/32-1; x=u*.060; z=1.5520-.050*t+.010*u*u+.006*abs(u); prega=.0042*abs(math.sin(math.pi*(t*3)))*(1-abs(u)**4)
        h=pele.ray_cast(hc(x*.95,-.32,max(z,1.512)),(RC@Vector((-x*.9,1,0))).normalized()); p=IC@h[0] if h[0] else Vector((x,-.06,z)); y=min(p.y,-.050-.030*(1-u*u)); y+=.022*suave(.62,1,t); l.append(MC@Vector((p.x+math.copysign(.002,x),y-.0045-prega,z)))
    A.append(l)
ma=loft("mascara",A,"mascara",fecha=False); mod(ma,'SMOOTH',factor=.5,iterations=4); fma=arvore(ma); mod(ma,'SOLIDIFY',thickness=.0032,offset=0)
for i,w in((0,.0036),(12,.0030)): fio(A[i],w,"mascara",48,"mascara",6)
for s in(1,-1):
    q=A[1][32 if s>0 else 0]; q2=A[11][32 if s>0 else 0]
    for a_ in(q,q2): fio([a_,hc(s*.072,-.030,1.578),hc(s*.0835,.008,1.622),hc(s*.086,.022,1.655)],.0017,"etiqueta",20,"elastico",6)
# Brinco de argola fina so de um lado.
p=hc(-.0835,.002,1.603); fio([p+Vector((0,.0095*math.sin(a),-.0095+.0095*math.cos(a))) for a in[math.tau*k/20 for k in range(21)]],.0014,"latao",24,"brinco",6)
