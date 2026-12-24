# Pecas de som do DJ: alto-falante, corneta, toca-discos e paredao. Roda dentro de duro.py; as mesmas pecas viram a caixa do chao, em ../dj_armas.glb.
def falante(M,r,cor_="aceso",nome="falante",aro="ferro"):
    """Alto-falante de frente para +z."""
    torno([(r*1.00,-.004),(r*1.10,0),(r*1.10,.004),(r*1.02,.008),(r*.95,.006)],aro,M,40,nome); torno([(r*.95,.006),(r*.92,.0105),(r*.86,.0110),(r*.80,.0060),(r*.79,.004)],"borracha",M,40,nome)
    torno([(r*.80,.005),(r*.55,-.006),(r*.32,-r*.30)],"cone",M,36,nome); torno([(r*.80,.0062),(r*.775,.0075),(r*.75,.0055),(r*.745,.003)],cor_,M,40,nome)
    torno([(r*.33,-r*.28),(r*.30,-r*.17),(r*.20,-r*.08),(r*.08,-r*.045),(.0001,-r*.04)],"plastico",M,24,nome)
    for k in range(4): a=math.tau*k/4+.785; torno([(.0001,.0030),(.0030,.0026),(.0044,.0008),(.0046,-.001)],"ferro",M@Matrix.Translation((r*1.055*math.cos(a),r*1.055*math.sin(a),.0045)),8,nome)
def caixote(M,w,h,d,mat,nome="caixa",bev=.006): c=placa(nome,[(-w,-h),(w,-h),(w,h),(-w,h)],d,mat,M,bev); return c
def corneta(M,s=1.0,nome="corneta"):
    """Corneta de carro de som, boca para +z."""
    torno([(.012*s,-.075*s),(.030*s,-.072*s),(.032*s,-.045*s),(.020*s,-.040*s),(.017*s,-.010*s)],"plastico",M,26,nome)
    A=[]
    for i in range(11): t=i/10; w=(.016+.075*t**2.0)*s; h=(.016+.046*t**2.0)*s; A.append(anel(M@Matrix.Translation((0,0,(-.012+.135*t)*s)),w,h,40,2+1.6*t))
    A+=[anel(M@Matrix.Translation((0,0,.128*s)),.097*s,.068*s,40,3.6),anel(M@Matrix.Translation((0,0,.120*s)),.088*s,.059*s,40,3.6)]
    for i in range(9,1,-1): t=i/10; A.append(anel(M@Matrix.Translation((0,0,(-.012+.135*t)*s)),(.012+.075*t**2.0)*s,(.012+.046*t**2.0)*s,40,2+1.6*t))
    loft(nome,A,"puffer",tampa=True)
def disco(M,r,nome="disco"):
    A=[(r,-.0012),(r*1.004,0),(r,.0012)]; k=.96
    while k>.42: A+=[(r*k,.0014),(r*(k-.018),.0002)]; k-=.042
    torno(A+[(r*.40,.0014),(r*.38,.0014)],"vinil",M,56,nome); torno([(r*.385,.0008),(r*.38,.0024),(r*.09,.0024),(r*.05,.0040),(.0001,.0042)],"aceso2",M,36,nome)
    for a in(.4,2.5,4.6): torno([(r*.06,.0024),(r*.06,.0032),(.0001,.0034)],"vinil",M@Matrix.Translation((r*.24*math.cos(a),r*.24*math.sin(a),0)),10,nome)
def paredao(M,nome="mochila"):
    """Caixa de som remendada; frente em +z, alto em +y."""
    caixote(M@Matrix.Translation((0,-.02,-.10)),.135,.165,.105,"madeira",nome,.008)
    # Compensado aparece na lateral; frente forrada de tela.
    caixote(M@Matrix.Translation((0,-.02,.003)),.124,.154,.006,"tela",nome,.003)
    falante(M@Matrix.Translation((0,-.085,.009)),.078,"aceso",nome); falante(M@Matrix.Translation((-.055,.075,.009)),.046,"aceso2",nome)
    # Painel de volume: barras acesas subindo e descendo.
    caixote(M@Matrix.Translation((.066,.078,.007)),.043,.044,.006,"plastico",nome,.003)
    for i,h in enumerate((4,6,3,5,2)):
        for j in range(h): caixote(M@Matrix.Translation((.034+.016*i,.044+.0125*j,.012)),.0058,.0042,.0025,"aceso2" if j<4 else "aceso",nome,.0008)
    for sx in(1,-1):
        for sy in(1,-1):
            c=M@Matrix.Translation((sx*.128,-.02+sy*.158,-.047)); caixote(c@Matrix.Translation((0,0,-.057)),.012,.012,.114,"ferro",nome,.004)
    # Alca de ferro em cima e fita prateada segurando uma quina.
    fio([M@Vector(p) for p in((-.05,.143,-.05),(-.045,.172,-.05),(.045,.172,-.05),(.05,.143,-.05))],.006,"ferro",16,nome)
    for y,g in((-.115,.0),(.010,.03)): A=[M@Vector((x,y+g*x*3,z)) for x,z in((-.139,-.02),(-.139,.004),(-.126,.0125),(-.085,.0115))]; fita_dura(A,.016,"fitaprata",nome,M.to_3x3()@Vector((0,1,0)))
def fita_dura(P,w,mat,nome,Y):
    vs_=[]; [vs_.extend([p-Y*w,p+Y*w]) for p in P]; o=obj(nome,vs_,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(P)-1)],mat,normal=False); mod(o,'SOLIDIFY',thickness=.0016,offset=0); return o
