"""Fotos retas do lutador para servir de base de pintura: frente, costas e lados, em metades. uso: blender -b X.blend -P reta.py -- pasta [lista] [pasta das pinturas prontas]
Luz macia de cima, sem sombra dura: a pintura feita por cima volta para o modelo pela mesma camera (pinta_foto.py)."""
import bpy,sys,os,math,json
from mathutils import Vector
a=sys.argv[sys.argv.index("--")+1:]; pasta=a[0]; sys.path[:0]=[os.path.dirname(bpy.data.filepath),os.path.dirname(os.path.abspath(__file__))]; import tintas, pinta_foto
if hasattr(tintas,'pintar'): tintas.pintar()
else: import tinta; tinta.pintar(tintas.ASP,tintas.SUJO,tintas.VERT,tintas.PANO)
def mede():
    """Enquadramento que cabe o lutador inteiro. Peca solta ao lado do corpo (arma guardada) nao conta."""
    x=.55; topo=1.87
    for o in bpy.data.objects:
        if o.type!='MESH' or o.hide_render or not o.data.vertices: continue
        p=[o.matrix_world@v.co for v in o.data.vertices]; m=max(abs(q.x) for q in p)
        if m<1: x=max(x,m+.02); topo=max(topo,max(q.z for q in p)+.02)
    alt=round(max(1.10,2*x,(topo+.23)/2),3); return dict(cima=round(topo-alt/2,3),baixo=round(alt/2-.03,3),alt=alt)
Q=pinta_foto.quadro(a[2]) if len(a)>2 else (pinta_foto.quadro(pasta) if os.path.exists(pasta+"/quadro.json") else mede())
os.makedirs(pasta,exist_ok=True); json.dump(Q,open(pasta+"/quadro.json","w"))
QUADROS={f"{v}_{m}":(g,Q[m],Q["alt"]) for v,g in pinta_foto.VISTAS.items() for m in("cima","baixo")}
if len(a)>2: pinta_foto.aplica(a[2])      # ja com as fotos pintadas: para pintar as vistas que faltam
sc=bpy.context.scene
if __name__=="__main__":
    for o in sc.objects:
        if o.type=='MESH': o.shadow_terminator_shading_offset=.12; o.shadow_terminator_geometry_offset=.4
    sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,"use",d.type!='CPU') for d in pr.devices]; sc.cycles.device='GPU'; sc.cycles.samples=64; sc.cycles.use_denoising=True; sc.view_settings.view_transform='Standard'
    w=bpy.data.worlds.new("w"); sc.world=w; w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(.62,.62,.66,1); w.node_tree.nodes["Background"].inputs[1].default_value=.75
    cam=bpy.data.objects.new("c",bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.type='ORTHO'; sc.render.resolution_x=sc.render.resolution_y=1024
    l=bpy.data.lights.new("l",'AREA'); l.energy=95; l.size=2.5; lo=bpy.data.objects.new("l",l); sc.collection.objects.link(lo)
    for n in(a[1].split(",") if len(a)>1 else QUADROS):
        g,z,alt=QUADROS[n]; r=math.radians(g); d=Vector((math.sin(r),-math.cos(r),0)); cam.location=d*4+Vector((0,0,z)); cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); cam.data.ortho_scale=alt
        lo.location=d*2.0+Vector((-d.y*-1.2,d.x*1.2,3.2)); lo.rotation_euler=(Vector((0,0,1))-lo.location).to_track_quat('-Z','Y').to_euler(); sc.render.filepath=f"{pasta}/{n}.png"; bpy.ops.render.render(write_still=True)
