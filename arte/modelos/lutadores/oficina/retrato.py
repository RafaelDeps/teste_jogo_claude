"""Foto rapida da cabeca ou do corpo com a pintura nova e luz parecida com a do jogo. uso: blender -b x.blend -P retrato.py -- saida.png larg alt x,y,z alcance angulos"""
import bpy,sys,os,math,subprocess
from mathutils import Vector
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
def foto(saida,w,h,alvo,alt,angs,am=24,pintar=True):
    sc=bpy.context.scene; alvo=Vector(alvo)
    if os.path.exists(os.path.dirname(bpy.data.filepath)+"/tintas.py"):
        sys.path.insert(0,os.path.dirname(bpy.data.filepath)); from tintas import ASP,VERT; import pincel; pincel.pintar(ASP,VERT)
    elif pintar:
        for m in bpy.data.materials:
            if not m.use_nodes: m.use_nodes=True
            t=m.node_tree; t.nodes.clear(); o=t.nodes.new("ShaderNodeOutputMaterial"); b=t.nodes.new("ShaderNodeBsdfPrincipled"); b.inputs["Roughness"].default_value=.55 if m.name!="olho" else .15; b.inputs["Specular IOR Level"].default_value=.25; t.links.new(b.outputs[0],o.inputs[0]); a=t.nodes.new("ShaderNodeVertexColor"); a.layer_name="Cor"
            tem=any(o.type=='MESH' and m.name in [x.name for x in o.data.materials if x] and "Cor" in o.data.color_attributes for o in bpy.data.objects)
            if tem: t.links.new(a.outputs[0],b.inputs[0])
            else: b.inputs[0].default_value=m.diffuse_color
    for p,e,tam,cor in(((-2.0,-3.0,3.2),150,1.0,(1,.92,.82)),((2.6,-2.4,1.4),45,2.4,(.70,.72,1)),((1.6,2.6,2.8),190,.8,(.85,.75,1))):
        l=bpy.data.lights.new("l",'AREA'); l.energy=e; l.size=tam; l.color=cor; o=bpy.data.objects.new("l",l); o.location=p; o.rotation_euler=(alvo-o.location).to_track_quat('-Z','Y').to_euler(); sc.collection.objects.link(o)
    wd=bpy.data.worlds.new("w"); sc.world=wd; wd.use_nodes=True; f=wd.node_tree.nodes["Background"]; f.inputs[0].default_value=(.20,.19,.24,1); f.inputs[1].default_value=1
    sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,"use",d.type!='CPU') for d in pr.devices]; sc.cycles.device='GPU'; sc.cycles.samples=am; sc.cycles.use_denoising=True; sc.view_settings.view_transform='Standard'
    cam=bpy.data.objects.new("cam",bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.lens=85; cam.data.sensor_fit='VERTICAL'; cam.data.sensor_height=24; sc.render.resolution_x=w; sc.render.resolution_y=h; fs=[]; dist=alt*85/24
    for i,(g,e) in enumerate(angs):
        g,e=math.radians(g),math.radians(e); d=Vector((math.sin(g)*math.cos(e),-math.cos(g)*math.cos(e),math.sin(e))); cam.location=alvo+d*dist; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); sc.render.filepath=f"{saida}.{i}.png"; bpy.ops.render.render(write_still=True); fs.append(sc.render.filepath)
    subprocess.run(["python3","-I","-c","import sys,os\nfrom PIL import Image\nf=sys.argv[2:]\nim=[Image.open(x).convert('RGB') for x in f]\no=Image.new('RGB',(sum(i.width for i in im),im[0].height))\nx=0\nfor i in im:\n o.paste(i,(x,0)); x+=i.width\no.save(sys.argv[1])\n[os.remove(x) for x in f]",saida]+fs,env={"PATH":"/usr/bin:/bin"},check=True)
if __name__=="__main__":
    a=sys.argv[sys.argv.index("--")+1:]; foto(a[0],int(a[1]),int(a[2]),tuple(map(float,a[3].split(","))),float(a[4]),[tuple(map(float,x.split("/"))) if "/" in x else (float(x),0) for x in a[5].split(",")])
