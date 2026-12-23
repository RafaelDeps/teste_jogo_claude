import bpy,sys
import os; P=os.path.dirname(os.path.abspath(__file__))+"/"
for p in sys.argv[sys.argv.index("--")+1:]:
    with bpy.data.libraries.load(P+f"p_{p}.blend") as (a,b): b.objects=[n for n in a.objects]
    for o in b.objects: bpy.context.scene.collection.objects.link(o)
bpy.ops.wm.save_as_mainfile(filepath=P+"junto.blend")
