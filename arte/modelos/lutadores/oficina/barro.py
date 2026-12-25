# barro.py -- saida : so a forma do corpo, sem pintura, luz de lado; e a pintura sem luz
import bpy,sys,math; from mathutils import Vector
sai=sys.argv[sys.argv.index("--")+1]; o=bpy.data.objects["corpo"]; sc=bpy.context.scene
for x in bpy.data.objects:
    if x.type=='MESH' and x.name.split(".")[0] not in("corpo","olho"): x.hide_render=True
sc.render.engine='BLENDER_WORKBENCH'; sh=sc.display.shading; sc.render.resolution_x=sc.render.resolution_y=700; sc.render.film_transparent=False; sc.display.render_aa='8'
c=bpy.data.objects.new("cb",bpy.data.cameras.new("cb")); sc.collection.objects.link(c); sc.camera=c; c.data.type='ORTHO'; c.data.ortho_scale=.24; import os,json; J_=os.path.dirname(sai)+"/quadro_rosto.json"; al=Vector((0,-.03,json.load(open(J_))["z"]+.005 if os.path.exists(J_) else 1.62))
for m in("barro","tinta"):
    if m=="barro": sh.light='STUDIO'; sh.color_type='SINGLE'; sh.single_color=(.7,.62,.58); sh.show_cavity=True
    else: sh.light='FLAT'; sh.color_type='VERTEX'; sh.show_cavity=False
    for g in(0,40,75):
        a=math.radians(g); d=Vector((math.sin(a),-math.cos(a),0)); c.location=al+d*2; c.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); sc.render.filepath=f"{sai}_{m}_{g}.png"; bpy.ops.render.render(write_still=True)
