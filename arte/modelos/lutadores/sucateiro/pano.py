"""Panos do Sucateiro. uso: blender -b heroi.blend -P pano.py -- calca|regata|avental"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
ZC=J["cintura"][0].z; ZP=J["pescoco"][0].z; ZT=J["pe.L"][0].z; ZJ=J["canela.L"][0].z; BX=J["braco.L"][0].x
print("ALTURAS",[round(z,3) for z in(ZC,ZP,ZT,ZJ,BX)])
if qual=="calca":
    # Cos baixo, por baixo da barriga; perna larga e gasta.
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and ZT+.10<c.z<ZC+.01 and abs(c.x)<.36,lambda c:.010+.020*suave(ZC,ZC-.2,c.z)+.018*suave(ZJ+.1,ZJ-.08,c.z))
    colide(corpo,.004); simula(o,lambda c:1.0 if c.z>ZC-.03 or c.z<ZT+.135 else 0,56,cresce=.13,dobra=.6,grav=1.35); acaba(o,"calca",2)
elif qual=="regata":
    o=recorte("regata",lambda c,d:(d in TRONCO or d.startswith(("clavicula","coxa"))) and ZC-.09<c.z<ZP+.06 and abs(c.x)<.29,.006,alisa=4)
    def dentro(c):
        x=abs(c.x); r=[c.z-(ZC-.055)]; dec=(ZP-.085+max(0,x/.095)**2.6*.09) if c.y<.01 else (ZP-.030+max(0,x/.09)**2.4*.08)
        if c.z>ZP-.12: r.append(max(dec-c.z,(x-.105)*.9))
        r.append(BX-.035+.075*suave(ZP-.09,ZP-.15,c.z)-x); return min(r)
    mod(o,'SMOOTH',factor=.5,iterations=12); pele_fora(o,.005); recorta(o,dentro,6); pele_fora(o,.0055); colide(corpo,.003)
    simula(o,lambda c:1.0 if c.z>ZP-.08 or c.z<ZC-.03 else 0,40,cresce=.05,dobra=.4,grav=.9,esp=.0035,auto=False); pele_fora(o,.005); acaba(o,"regata",1)
elif qual=="avental":
    # Peitilho estreito e saia de borracha pesada, rasgada na barra, que cai reta da barriga.
    ok={v.index for v in corpo.data.vertices if not dono[v.index].startswith(('braco','antebraco','mao'))}; ar=BVHTree.FromPolygons([v.co.copy() for v in corpo.data.vertices],[tuple(p.vertices) for p in corpo.data.polygons if all(i in ok for i in p.vertices)])
    nt,nv=110,96; topo=ZP-.165; barra=ZJ+.02; vs=[]; cy=-.01
    for col in range(nt+1):
        u=2*col/nt-1; fundo=0
        for i in range(nv+1):
            z=topo+(barra-topo)*i/nv; meio=.62+.40*suave(ZC+.20,ZC+.04,z)+.10*suave(ZC,ZJ,z); th=u*meio*1.18; d=Vector((math.sin(th),-math.cos(th),0))
            h=ar.ray_cast(Vector((0,cy,z))+d*.6,-d,.6)[0]; r=(h-Vector((0,cy,z))).length if h else .1; r=min(r,.40)
            r=max(r+.018,fundo-(.0030 if z<ZC+.05 else .02)); fundo=r; rasg=.045*noise.noise(Vector((u*3.1,2,0)))+.030*noise.noise(Vector((u*9,5,0)))
            zz=z+rasg*suave(ZJ+.14,barra,z)+.05*abs(u)**3*suave(ZC-.1,barra,z); vs.append(Vector((0,cy,zz))+d*(r+.010*math.sin(th*7+1)*suave(ZC-.05,ZJ,z)))
    n=nv+1; fs=[(c*n+i,c*n+i+1,(c+1)*n+i+1,(c+1)*n+i) for c in range(nt) for i in range(nv)]
    m=bpy.data.meshes.new("avental"); m.from_pydata(vs,[],fs); m.update(); o=bpy.data.objects.new("avental",m); sc.collection.objects.link(o)
    with bpy.data.libraries.load(P+"p_calca.blend") as (a,b): b.objects=["calca"]
    sc.collection.objects.link(b.objects[0]); colide(b.objects[0],.010,4000); colide(corpo,.013); simula(o,lambda c:1.0 if c.z>ZC+.06 else 0,34,massa=.6,dobra=5,tensao=30,esp=.008,auto=False); acaba(o,"avental",3)
