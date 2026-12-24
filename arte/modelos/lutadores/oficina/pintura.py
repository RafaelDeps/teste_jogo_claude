"""Pintura e foto final em Cycles. uso: -- saida w h alvo altura angulos [amostras]"""
import bpy,sys,math,subprocess
from mathutils import Vector
a=sys.argv[sys.argv.index("--")+1:]; saida,w,h=a[0],int(a[1]),int(a[2]); alvo=Vector(map(float,a[3].split(","))); alt=float(a[4]); angs=[tuple(map(float,x.split("/"))) if "/" in x else (float(x),0) for x in a[5].split(",")]; am=int(a[6]) if len(a)>6 else 48
sc=bpy.context.scene
import os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.dirname(bpy.data.filepath)]; from tinta import pintar; from tintas import *; pintar(ASP,SUJO,VERT,PANO)
def luz(p,e,tam,cor):
    l=bpy.data.lights.new("l",'AREA'); l.energy=e; l.size=tam; l.color=cor; o=bpy.data.objects.new("l",l); piv.append((o,Vector(p))); sc.collection.objects.link(o)
piv=[]
# Malha com curva forte criava risquinhos falsos de sombra; este recuo tira.
for o in sc.objects:
    if o.type=='MESH': o.shadow_terminator_shading_offset=.12; o.shadow_terminator_geometry_offset=.4
luz((-2.2,-3.0,3.4),135,1.4,(1,.90,.78)); luz((2.8,-2.2,1.6),45,2.2,(.72,.70,1)); luz((2.0,2.6,2.8),200,.8,(.75,.55,1)); luz((-2.4,2.4,2.0),190,.8,(1,.72,.45))
wd=bpy.data.worlds.new("w"); sc.world=wd; wd.use_nodes=True; wd.node_tree.nodes["Background"].inputs[0].default_value=(.13,.12,.16,1); wd.node_tree.nodes["Background"].inputs[1].default_value=1.0
bpy.ops.mesh.primitive_plane_add(size=14); ch=bpy.context.object; mm=bpy.data.materials.new("chao"); mm.use_nodes=True; mm.node_tree.nodes["Principled BSDF"].inputs[0].default_value=(.12,.115,.13,1); mm.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value=.9; ch.data.materials.append(mm)
sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences
try:
    pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,"use",d.type!='CPU') for d in pr.devices]; sc.cycles.device='GPU'; print('DISP',[(d.name,d.type,d.use) for d in pr.devices])
except Exception as e: print("SEM GPU",e)
sc.cycles.samples=am; sc.cycles.use_denoising=True; sc.view_settings.view_transform='Standard'; sc.view_settings.exposure=.0
cam=bpy.data.objects.new("cam",bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.lens=85; cam.data.sensor_fit='VERTICAL'
dist=alt/2/math.tan(cam.data.angle_y/2) if True else 0; dist=alt*85/24.0*1.0
cam.data.sensor_height=24; sc.render.resolution_x=w; sc.render.resolution_y=h; fs=[]
from mathutils import Matrix
for i,(g,e) in enumerate(angs):
    Rz=Matrix.Rotation(math.radians(g),4,'Z')
    for o,p in piv: o.location=Rz@p; o.rotation_euler=(alvo*0+Vector((0,0,1.0))-o.location).to_track_quat('-Z','Y').to_euler()
    e=math.radians(e); d=Rz@Vector((0,-math.cos(e),math.sin(e))); cam.location=alvo+d*dist; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=f"{saida}.{i}.png"; bpy.ops.render.render(write_still=True); fs.append(sc.render.filepath)
subprocess.run(["python3","-I","-c","import sys,os\nfrom PIL import Image\nf=sys.argv[2:]\nim=[Image.open(x).convert('RGB') for x in f]\no=Image.new('RGB',(sum(i.width for i in im),im[0].height))\nx=0\nfor i in im:\n o.paste(i,(x,0)); x+=i.width\no.save(sys.argv[1])\n[os.remove(x) for x in f]",saida]+fs,env={"PATH":"/usr/bin:/bin"},check=True)
