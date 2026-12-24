"""Mascara de solda levantada na testa, com o sorriso torto pintado a mao."""
from desenho import *
def mascara(corpo):
    cores({"mascara":"#dca326","visor":"#1a2026","tinta":"#17130f","tinta2":"#ece4d0","cinta":"#2d2a28","ferro2":"#5a5753","ferro":"#8c8a86"})
    q=corpo["cabeca"]; H=Matrix([q[i*4:i*4+4] for i in range(4)]); F=H@Matrix.Translation((0,-.004,1.672))@Matrix.Rotation(math.radians(-63.5),4,'X')
    PF=((.128,.040,.080),(.137,.085,.098),(.128,.118,.112),(.100,.139,.121),(.060,.150,.126),(.010,.156,.128),(-.045,.157,.127),(-.095,.152,.122),(-.135,.143,.114),(-.158,.134,.106))   # (altura, frente, lado)
    def pt(u,v,e=0):
        """u de -1 a 1 (orelha a orelha), v de 0 (alto) a 1 (queixo), no sistema da mascara vestida."""
        k=v*(len(PF)-1); i=min(int(k),len(PF)-2); f=k-i; p=[PF[max(0,i-1)],PF[i],PF[i+1],PF[min(len(PF)-1,i+2)]]; z,ry,rx=[.5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3) for a,b,c,d in zip(*p)]
        a=u*math.radians(100); s,c=math.sin(a),math.cos(a); pw=2/2.7; return Vector((math.copysign(abs(s)**pw,s)*(rx+e),-math.copysign(abs(c)**pw,c)*(ry+e),z+(.115*suave(.42,1.0,abs(u))**1.1*suave(.40,1.0,v))))
    nu,nv=72,54; A=[[F@pt(i/nu*2-1,j/nv) for i in range(nu+1)] for j in range(nv+1)]; m=loft("mascara",A,"mascara",fecha=False)
    # Alto da mascara: fecha por cima.
    topo=[F@pt(i/nu*2-1,0) for i in range(nu+1)]; cen=F@Vector((0,-.004,.1235)); A=[[p.lerp(cen,k/5)+(F.to_3x3()@Vector((0,0,1))).normalized()*.004*math.sin(math.pi*k/10) for p in topo] for k in range(6)]; m2=loft("mascara",A,"mascara",fecha=False)
    ativo(m); m2.select_set(True); bpy.ops.object.join(); m=bpy.context.view_layer.objects.active; bm=bmesh.new(); bm.from_mesh(m.data); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0005); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    ce=F@Vector((0,0,0)); 
    if sum((f.calc_center_median()-ce).dot(f.normal) for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    # Amassados de pancada.
    for v in bm.verts:
        l=F.inverted()@v.co
        for c,r,h in((Vector((.075,-.130,.070)),.040,.0045),(Vector((-.095,-.110,-.080)),.045,.0050),(Vector((.055,-.150,-.120)),.028,.0030)): d=(l-c).length/r; v.co-=v.normal*(h*(1-d*d)**2 if d<1 else 0)
    bm.to_mesh(m.data); bm.free(); mod(m,'SOLIDIFY',thickness=.0042,offset=-1); chanfro(m,.0012,2); am=arvore(m)
    par_=lambda P,r,mat,nome,n=80: fio(P,r,mat,n,nome,8)
    # Friso da beirada e nervura no meio.
    par_([F@pt(u/20-1,1,.0010) for u in range(41)],.0034,"mascara","friso"); par_([F@pt(u/20-1,.17,.0002) for u in range(3,38)],.0022,"mascara","friso")
    # Janela do visor: moldura grossa, vidro fundo, parafusos.
    c=pt(0,.47); n=(pt(.02,.47)-pt(-.02,.47)).cross(pt(0,.51)-pt(0,.43)).normalized(); n=n if n.y<0 else -n; W=F@base(c+n*.001,n,(1,0,0)); W3=lambda x,y,z:W@Vector((x,y,z))
    def ret(w,h,r,z,k=6): return [W3(sx*(w-r)+r*math.cos(b),sy*(h-r)+r*math.sin(b),z) for sx,sy,b0 in((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)) for b in[math.radians(b0+90*i/k) for i in range(k+1)]]
    loft("visor",[ret(.064,.030,.008,-.020),ret(.064,.030,.008,.0050),ret(.0625,.0285,.008,.0070),ret(.052,.0185,.005,.0070),ret(.0505,.017,.005,.0055),ret(.0505,.017,.005,.0005)],"ferro2",tampa=False); loft("visor",[ret(.052,.0185,.005,.0012),ret(.030,.010,.004,.0016)],"visor",tampa=True)
    for sx in(1,-1):
        for sy in(1,-1): torno([(.0001,.0103),(.0030,.0099),(.0042,.0083),(.0044,.0060)],"ferro",W@Matrix.Translation((sx*.0575,sy*.0237,0)),12,"rebite")
    # Risco de reflexo raspado no vidro.
    for x,l in((-.022,.012),(-.012,.007)): placa("visor",[(x-.0016,-l),(x+.0016,-l),(x+l*.8+.0016,l),(x+l*.8-.0016,l)],.0004,"ferro2",W@Matrix.Translation((0,0,.0018)),.0001)
    # Sorriso torto pintado com pincel: boca, dentes e covinhas.
    sup=lambda x,z:am.ray_cast(F@Vector((x,-.4,z)),(F.to_3x3()@Vector((0,1,0))).normalized(),1)[0]
    ZB=-.088; cimaS=lambda u:ZB+.020*abs(u)**1.7+.011*u; baixoS=lambda u:ZB+.011*u+.020-.056*(1-abs(u)**2.1)**.62-.002*math.sin(u*9)
    xs=lambda u:.072*u-.003
    for i in range(64):   # fundo claro dos dentes, em pinceladas de pe
        u=-.97+1.94*(i+.5)/64; a,b=sup(xs(u),cimaS(u)-.001),sup(xs(u),baixoS(u)+.001)
        if a and b and (a-b).length>.002: fita([a.lerp(b,t) for t in(0,.5,1)],am,.0021,"tinta2",.0004,n=5,afina=False,longe=.05)
    def pinc(P,w): P=[p for p in P if p]; fita(P,am,w,"tinta",.0008,treme=.0010,longe=.05,passo=.003)
    U=[i/14-1 for i in range(29)]; pinc([sup(xs(u),cimaS(u)) for u in U],.0040); pinc([sup(xs(u),baixoS(u)) for u in U],.0046)
    for u,dx in((-.62,.004),(-.36,-.002),(-.10,.003),(.16,-.002),(.42,.002),(.68,-.003)): pinc([sup(xs(u)+dx*t,cimaS(u)+(baixoS(u)-cimaS(u))*t) for t in(0,.25,.5,.75,1)],.0021)
    for s in(1,-1): pinc([sup(xs(s)+s*dx,cimaS(s)+dz) for dx,dz in((-.004,.010),(.003,.007),(.006,-.001),(.003,-.009))],.0034)
    # Lascas de tinta perto da beirada e riscos compridos: aparece o metal.
    rl=random.Random(21)
    for i in range(30):
        u=rl.uniform(-.80,.80); v=rl.choice((rl.uniform(.90,.985),rl.uniform(.90,.985),rl.uniform(.15,.60))); R=rl.uniform(.0025,.0075)*(1 if v>.88 else .7); g=rl.uniform(0,3)
        fa=rl.uniform(0,6)
        for k in range(-7,8):
            h=R*.13*k; w=R*math.sqrt(max(0,1-(k/7.4)**2))*(1+.22*math.sin(k*.8+fa)); P=[F@pt(u+(w*q*math.cos(g)-h*math.sin(g))/.17,min(.995,v+(w*q*math.sin(g)+h*math.cos(g))/.30)) for q in(-1,0,1)]; fita(P,am,R*.17,"ferro",.00035,n=6,longe=.02,afina=False)
    for u,v,du,dv in((.30,.62,.22,.10),(.34,.66,.16,.07),(-.62,.35,.10,.22),(-.30,.90,.20,.05),(.55,.80,.12,-.09)): fita([F@pt(u+du*t,v+dv*t) for t in(0,.5,1)],am,.0011,"ferro",.0004,longe=.02)
    # Pivos dos lados, tira da cabeca e catraca.
    for s in(1,-1):
        K=F@base(Vector((s*.119,.000,.004)),Vector((s,0,0)),(0,1,0)); torno([(.004,-.006),(.020,-.006),(.0205,.002),(.0185,.0045),(.0135,.0050),(.0135,.0130),(.0120,.0150),(.0005,.0150)],"cinta",K,28,"pivo",lambda a,h:1+(.05*math.cos(a*10) if .005<h<.0145 else 0)); torno([(.0001,.0185),(.0045,.0182),(.0060,.0160),(.0062,.0140)],"ferro",K,6,"rebite")
    ac=arvore(corpo); L=[]
    for i in range(65):
        a=math.tau*i/64; d=Vector((math.sin(a),-math.cos(a),0)); z=1.7270-.020*suave(-.3,1,-math.cos(a)*-1); h=ac.ray_cast(H@(Vector((0,-.010,z))+d*.4),(H.to_3x3()@-d).normalized(),1)[0]; h=h or H@(Vector((0,-.010,z))+d*.1); L.append((h,(H.to_3x3()@d).normalized()))
    up=(H.to_3x3()@Vector((0,0,1))).normalized(); loft("cinta",[[p+d*.0005-up*.011,p+d*.0062-up*.0105,p+d*.0078,p+d*.0062+up*.0105,p+d*.0005+up*.011] for p,d in L],"cinta",fecha=False)
    return F
