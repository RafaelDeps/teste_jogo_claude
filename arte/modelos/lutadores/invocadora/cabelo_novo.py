"""Cabelo da Invocadora como no retrato: branco, puxado para tras com volume, fios soltos nas temporas; a tranca continua a mesma."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from penteado import *
BASE="#d9dade"; TONS=tuple(linear(h) for h in("#5f6270","#a4a7b2","#cdd0d8","#f3f4f7")); LUZ=.26; C=(0,-.020,1.775); FORMA={"C":C}
LINHA=[(0,1.843),(12,1.848),(26,1.844),(38,1.828),(47,1.800),(54,1.772),(62,1.748),(76,1.738),(84,1.742),(93,1.785),(108,1.770),(125,1.748),(180,1.735)]; NO=(.008,.072,1.728); EX=(.0,.118,-.030)
def mechas(corpo):
    K=Cabeca(corpo,C,LINHA); r=random.Random(7); L=[]
    sobe=lambda t:math.sin(math.pi*min(1,t*1.15+.08))
    L+=K.leque(26,NO,lambda t,f:.005+.007*sobe(t),.0065,lambda i:r.uniform(-.26,-.10),1.5,varia=lambda i:.0015*(i%2),eixo=EX)
    L+=K.leque(30,NO,lambda t,f:.008+(.009+.009*f)*sobe(t),.0070,lambda i:r.uniform(-.10,.18),1.25,.5,varia=lambda i:(-.001,.003,.001)[i%3],eixo=EX)
    # Fios soltos: um comprido em cada tempora, dois mais finos ao lado.
    for s,x,y,comp,w,ab in((1,.060,-.112,.165,.0072,.026),(1,.069,-.098,.120,.0050,.022),(1,.050,-.128,.075,.0036,.036),(-1,.062,-.110,.150,.0070,.024),(-1,.070,-.096,.175,.0050,.018),(-1,.047,-.130,.085,.0036,.034)):
        h=K.ar.find_nearest(V((s*x,y,1.835)))[0]; L.append(([h,h+V((s*.010,-.016,.012)),h+V((s*ab*.8,-.022,-comp*.25)),h+V((s*ab,-.014,-comp*.62)),h+V((s*ab*.70,-.012,-comp))],w,.0045,r.uniform(.05,.2)))
    return K.solta(L)+sobrancelhas(Rosto(corpo,A_+"/desenho"),1.15,.0042,3,.0,.10)
def brincos(corpo):
    """Gota de prata em cada orelha, pendurada no lobulo por uma argolinha."""
    cores({"ferro":"#b9bfca"}); ar=arvore(corpo); n=14
    for s in(1,-1):
        h=ar.ray_cast(V((s*.2,-.058,1.7245)),V((-s,0,0)))[0]; p=h+V((s*.0030,-.001,-.002)); argola("brinco","ferro",p,(0,1,.15),.0042,.0018,14,6)
        c=p+V((s*.0010,0,-.0045)); q=((0,.0010),(-.004,.0014),(-.008,.0028),(-.014,.0052),(-.019,.0062),(-.0235,.0050),(-.0262,.0022))
        vs=[c+V((r*math.cos(math.tau*j/n),r*math.sin(math.tau*j/n),z)) for z,r in q for j in range(n)]; m=len(q)
        obj("brinco",vs,[(i*n+j,(i+1)*n+j,(i+1)*n+(j+1)%n,i*n+(j+1)%n) for i in range(m-1) for j in range(n)]+[tuple(range(n)),tuple(range(m*n-1,(m-1)*n-1,-1))],"ferro")
def depois(corpo):
    brincos(corpo); gola(corpo)
def gola(corpo):
    """Gola alta com beira enrolada: a la terminava em corte fino e a pele do pescoco furava."""
    la=bpy.data.objects["la"]; dg=bpy.context.evaluated_depsgraph_get(); ar=arvore(la); me=la.data; W=la.matrix_world; topo=max((W@v.co).z for v in me.vertices)
    B_=[]; N=72; EI=V((0,-.030,0))
    for i in range(N):
        a=math.tau*i/N; d=V((math.sin(a),-math.cos(a),0)); melhor=None
        for k in range(120):
            z=topo+.004-k*.001; h=ar.ray_cast(V((0,EI.y,z))+d*.115,-d,.115)[0]
            if h and h.z>1.56: melhor=h; break
        B_.append(melhor)
    ok=[i for i,p in enumerate(B_) if p]; B_=[p or B_[min(ok,key=lambda j:min((i-j)%N,(j-i)%N))].copy() for i,p in enumerate(B_)]
    for _ in range(14): B_=[(B_[i-1]+B_[i]*2+B_[(i+1)%N])/4 for i in range(N)]
    MAT["la"]=la.data.materials[0]; vs=[];fs=[]; M=10
    for i,p in enumerate(B_):
        r=(p-V((0,EI.y,p.z))); u=V((r.x,r.y,0)).normalized()
        for j in range(M): t=math.tau*j/M; vs.append(p+u*(.0010+.0052*math.cos(t))+V((0,0,-.0035+.0095*math.sin(t))))
    for i in range(N):
        for j in range(M): a,b=i*M+j,i*M+(j+1)%M; c,d=((i+1)%N)*M+(j+1)%M,((i+1)%N)*M+j; fs.append((a,d,c,b))
    obj("la",vs,fs,"la")
    # Pele do pescoco para dentro da gola.
    for v in corpo.data.vertices:
        p=v.co
        if p.z>topo+.004 or p.z<1.54 or abs(p.x)>.09: continue
        q=V((p.x,p.y-EI.y,0)); i=int(round(math.atan2(q.x,-q.y)/math.tau*N))%N; f=suave(B_[i].z+.006,B_[i].z-.006,p.z); lim=V((B_[i].x,B_[i].y-EI.y,0)).length-.0045
        if q.length>lim and f>0 and p.z>B_[i].z-.03: q*=(1-f)+f*lim/q.length; v.co=V((q.x,q.y+EI.y,p.z))
if __name__=="__main__": monta(sys.modules[__name__],*sys.argv[sys.argv.index("--")+1:][:2],fora=("cabelo","sobrancelha"))
