# Berimbau: arco de biriba pintado, arame aceso, cabaca com desenho e o caxixi. Roda dentro de duro.py.
def berimbau(A,B,F,pre=""):
    """A, B: pontas de baixo e de cima. F: para onde o arco abre (para longe do corpo)."""
    E=(B-A); L=E.length; E.normalize(); F=(F-E*F.dot(E)).normalized(); X=E.cross(F); fl=.125*L; no=lambda t:A+E*(L*t)+F*(fl*(1-(2*t-1)**2))
    N_=70; pts=[no(i/N_) for i in range(N_+1)]; w=lambda t:.0125-.0030*abs(2*t-1)
    faixas=[(.0,.045,"couro"),(.10,.125,"tinta1"),(.13,.155,"tinta2"),(.16,.185,"tinta1"),(.70,.725,"tinta2"),(.73,.755,"tinta1"),(.76,.785,"tinta2"),(.945,1.0,"couro")]
    fio(pts,lambda t:w(t)*(1+.06*math.sin(t*61)*math.sin(t*23)),"madeira",N_,pre+"verga",12)
    for a,b,m in faixas: fio([no(a+(b-a)*k/6) for k in range(7)],lambda t:.0140-.0030*abs(2*a-1)+(.0012 if m=="couro" else 0),{"tinta1":"corda2","tinta2":"corda"}.get(m,m),8,pre+"verga_f",12)
    # Arame aceso, um dedo para dentro das pontas, amarrado com barbante.
    a_,b_=no(.012)-F*.012,no(.985)-F*.010; fio([a_,b_],.0034,"arame",30,pre+"arame",6)
    for t in(.03,.965):
        c=no(t); T=(no(min(1,t+.01))-no(max(0,t-.01))).normalized()
        for k in range(5): torno([(.0145,-.0022),(.0168,0),(.0145,.0022)],"palha",base(c+T*(.0046*(k-2)),T,X),16,pre+"barbante")
    # Cabaca: perto da ponta de baixo, do lado de fora do arco, boca virada para fora.
    tc=.215; c=no(tc); Mc=base(c+F*.010,F,E)
    perfil=[(.0001,.0),(.022,.002),(.040,.010),(.070,.030),(.090,.058),(.0955,.085),(.088,.112),(.074,.130),(.070,.1335),(.066,.1300),(.080,.108),(.086,.085),(.080,.060),(.055,.030),(.0001,.018)]
    torno(perfil,"cabaca",Mc,44,pre+"cabaca",lambda a,h:1+.012*math.sin(3*a+1)+.008*math.sin(5*a))
    zg=[(h,r) for r,h in perfil[:9]]
    def rc_(h):
        for (h0,r0),(h1,r1) in zip(zg,zg[1:]):
            if h<=h1: return r0+(r1-r0)*(h-h0)/(h1-h0)
        return zg[-1][1]
    pc=lambda a,h,mais=.0014:Mc@Vector(((rc_(h)*(1+.012*math.sin(3*a+1)+.008*math.sin(5*a))+mais)*math.cos(a),(rc_(h)*(1+.012*math.sin(3*a+1)+.008*math.sin(5*a))+mais)*math.sin(a),h))
    for h,m,r in((.050,"cabaca2",.0026),(.056,"aceso",.0022),(.104,"aceso",.0022),(.110,"cabaca2",.0026)): fio([pc(math.tau*k/48,h) for k in range(49)],r,m,48,pre+"cab_risco",5)
    n=14
    fio([pc(math.tau*k/(2*n),.064 if k%2 else .096) for k in range(2*n+1)]if False else [q for k in range(2*n) for q in[pc(math.tau*(k+j/4)/(2*n),(.064+.032*(j/4)) if k%2==0 else (.096-.032*(j/4))) for j in range(4)]]+[pc(0,.064)],.0024,"aceso",2*n*8,pre+"cab_risco",5)
    for k in range(n): a=math.tau*(k+.5)/n; torno([(.0001,.0022),(.0050,.0016),(.0062,-.001)],"cabaca2",base(pc(a,.074,0),(pc(a,.074,.01)-pc(a,.074,0)),E),10,pre+"cab_risco")
    # Laco de barbante que prende a cabaca na verga e puxa o arame.
    for dz in(-.008,0,.008): fio([c+E*dz+F*.014,c+E*dz+X*.017,c+E*dz-F*.02+X*.006,c+E*dz-F*(fl*(1-(2*tc-1)**2)+.010),c+E*dz-F*.02-X*.006,c+E*dz-X*.017,c+E*dz+F*.014],.0024,"palha",40,pre+"barbante",6)
    return no,E,F,X
def caxixi(M,pre=""):
    """Cestinho de palha com tampa de cabaca e alca."""
    torno([(.0001,-.050),(.034,-.050),(.037,-.046),(.036,-.020),(.031,.004),(.022,.026),(.010,.040),(.0001,.044)],"palha",M,40,pre+"caxixi",lambda a,h:1+.030*math.sin(a*14+(h*420 if h>-.045 else 0)))
    torno([(.0001,-.054),(.030,-.054),(.0385,-.050),(.0385,-.044),(.036,-.042)],"cabaca",M,32,pre+"caxixi")
    for h,r in((-.034,.0385),(-.008,.0355)): torno([(r-.003,h-.005),(r+.0012,h-.003),(r+.0012,h+.003),(r-.003,h+.005)],"corda" if h<-.02 else "corda2",M,32,pre+"caxixi")
    fio([M@Vector(p) for p in((-.012,0,.034),(-.020,0,.062),(0,0,.080),(.020,0,.062),(.012,0,.034))],.0042,"palha",20,pre+"caxixi")
