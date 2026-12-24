# Foto rapida de um .blend, so para a forma. Uso: blender -b X.blend -P foto.py -- saida.png largura altura x,y,z alcance angulo,angulo
import bpy,sys,math,subprocess
from mathutils import Vector,Matrix
a=sys.argv[sys.argv.index("--")+1:]; saida,w,h=a[0],int(a[1]),int(a[2]); alvo=Vector(map(float,a[3].split(","))); alt=float(a[4]); angs=[tuple(map(float,x.split("/"))) if "/" in x else (float(x),0) for x in a[5].split(",")]
s=bpy.context.scene; s.render.engine='BLENDER_WORKBENCH'; d=s.display.shading; d.light='STUDIO'; d.color_type='VERTEX'
for o in bpy.data.objects:
    if o.type!='MESH' or not o.data.polygons: continue
    A=o.data.color_attributes
    if 'Cor' not in A:
        t=A.new('Cor','FLOAT_COLOR','CORNER'); m=[x.diffuse_color[:] if x else (.5,.5,.5,1) for x in o.data.materials] or [(.5,.5,.5,1)]
        for p in o.data.polygons:
            for l in p.loop_indices: t.data[l].color=m[min(p.material_index,len(m)-1)]
    o.data.color_attributes.active_color=o.data.color_attributes['Cor']
d.show_cavity=True; d.cavity_type='BOTH'; s.display.render_aa='8'
s.view_settings.view_transform='Standard'
for o in bpy.data.objects:
    if o.type=='ARMATURE': o.hide_render=True
c=bpy.data.cameras.new("c"); o=bpy.data.objects.new("c",c); s.collection.objects.link(o); s.camera=o; c.type='ORTHO'; c.ortho_scale=alt*max(1,w/h); s.render.resolution_x=w; s.render.resolution_y=h; f=[]
for i,(g,e) in enumerate(angs):
    e=math.radians(e); v=Matrix.Rotation(math.radians(g),4,'Z')@Vector((0,-math.cos(e),math.sin(e))); o.location=alvo+v*4; o.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler(); s.render.filepath=f"{saida}.{i}.png"; bpy.ops.render.render(write_still=True); f.append(s.render.filepath)
subprocess.run(["python3","-I","-c","import sys,os\nfrom PIL import Image\nim=[Image.open(x).convert('RGB') for x in sys.argv[2:]]\no=Image.new('RGB',(sum(i.width for i in im),im[0].height))\nx=0\nfor i in im:\n o.paste(i,(x,0)); x+=i.width\no.save(sys.argv[1])\n[os.remove(x) for x in sys.argv[2:]]",saida]+f,env={"PATH":"/usr/bin:/bin"},check=True)
