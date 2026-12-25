"""Foto reta da cabeca sem cabelo nem chapeu, de frente e do lado esquerdo dela. uso: blender -b pronto.blend -P cabeca_reta.py -- pasta
Grava cab_frente.png, cab_lado.png e quadro_rosto.json (metros por pixel e altura do meio). Olhos sempre na linha 441 de 1024."""
import bpy,sys,os,json,math
from mathutils import Vector
pasta=sys.argv[sys.argv.index("--")+1]; os.makedirs(pasta,exist_ok=True); K=.4352/1024; sc=bpy.context.scene
sys.path[:0]=[os.path.dirname(bpy.data.filepath),os.path.dirname(os.path.abspath(__file__))]
import tintas
if hasattr(tintas,'pintar'): tintas.pintar()
else: import tinta; tinta.pintar(tintas.ASP,tintas.SUJO,tintas.VERT,tintas.PANO)
olho=[o.matrix_world@v.co for o in bpy.data.objects if o.type=='MESH' and o.name.split(".")[0]=="olho" for v in o.data.vertices]
f=pasta+"/quadro_rosto.json"; Q=json.load(open(f)) if os.path.exists(f) else dict(k=K,z=round((min(p.z for p in olho)+max(p.z for p in olho))/2-71*K,4)); json.dump(Q,open(f,"w"))
for o in sc.objects:
    if o.type=='MESH': o.hide_render=o.name.split(".")[0] not in("corpo","olho","brilho","brinco")
sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,"use",d.type!='CPU') for d in pr.devices]; sc.cycles.device='CPU' if os.environ.get('NA_CPU') else 'GPU'; sc.cycles.samples=48; sc.cycles.use_denoising=True; sc.view_settings.view_transform='Standard'
w=bpy.data.worlds.new("w"); sc.world=w; w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(.75,.75,.78,1); w.node_tree.nodes["Background"].inputs[1].default_value=.8
cam=bpy.data.objects.new("c",bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=1024*Q["k"]; sc.render.resolution_x=sc.render.resolution_y=1024
l=bpy.data.lights.new("l",'AREA'); l.energy=22; l.size=1.5; lo=bpy.data.objects.new("l",l); sc.collection.objects.link(lo)
for n,d in(("cab_frente",Vector((0,-1,0))),("cab_lado",Vector((1,0,0)))):
    c=Vector((0,0,Q["z"])); cam.location=c+d*3; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); lo.location=c+d*1.4+Vector((0,0,1)); lo.rotation_euler=(c-lo.location).to_track_quat('-Z','Y').to_euler(); sc.render.filepath=f"{pasta}/{n}.png"; bpy.ops.render.render(write_still=True)
