"""Pintura a mao dos materiais (014): cor limpa, luz pintada de cima, sombra colorida nas covas e fio claro nas quinas. Sem ruido."""
import bpy
LUZ=(1.14,1.10,1.04,1); FUNDO=(.66,.62,.78,1)
def pintar(ASP,VERT,emitir=False,ao=.09,vivo=1.0,altura=(.1,1.6)):
    for m in list(bpy.data.materials):
        n=m.name.split(".")[0]
        if n not in ASP: continue
        ru,me,bo=ASP[n]; m.use_nodes=True; t=m.node_tree; N=t.nodes; K=t.links.new; N.clear(); out=N.new("ShaderNodeOutputMaterial")
        if n in VERT and any(o.type=="MESH" and m.name in o.data.materials and "Cor" in o.data.color_attributes for o in bpy.data.objects): c=N.new("ShaderNodeVertexColor"); c.layer_name="Cor"
        else: c=N.new("ShaderNodeRGB"); c.outputs[0].default_value=m.diffuse_color
        cor=c.outputs[0]
        def mix(modo,f,x,y):
            q=N.new("ShaderNodeMix"); q.data_type='RGBA'; q.blend_type=modo; q.clamp_result=False
            for i,v in((0,f),(6,x),(7,y)):
                if hasattr(v,"is_linked"): K(v,q.inputs[i])
                else: q.inputs[i].default_value=v
            return q.outputs[2]
        def faixa(x,a,b,v0=0,v1=1):
            q=N.new("ShaderNodeMapRange"); q.interpolation_type='SMOOTHSTEP'
            for i,v in enumerate((a,b,v0,v1)): q.inputs[i+1].default_value=v
            K(x,q.inputs[0]); return q.outputs[0]
        def conta(op,x,y):
            q=N.new("ShaderNodeMath"); q.operation=op; K(x,q.inputs[0])
            if hasattr(y,"is_linked"): K(y,q.inputs[1])
            else: q.inputs[1].default_value=y
            return q.outputs[0]
        if n!="olho" and not n.startswith("aceso"):
            base=cor; geo=N.new("ShaderNodeNewGeometry"); sn=N.new("ShaderNodeSeparateXYZ"); K(geo.outputs["Normal"],sn.inputs[0]); sp=N.new("ShaderNodeSeparateXYZ"); K(geo.outputs["Position"],sp.inputs[0])
            pele=n=="pele"; forca=.45 if pele else 1.0
            # Luz pintada: de cima e um pouco da frente.
            cima=conta('ADD',conta('MULTIPLY',sn.outputs[2],.8),conta('MULTIPLY',sn.outputs[1],-.30)); lv=lambda c:tuple(1+(x-1)*forca for x in c[:3])+(1,)
            cor=mix('MULTIPLY',1.0,cor,mix('MIX',faixa(cima,-.75,.55),lv((.70,.66,.80)),lv((1.16,1.12,1.06))))
            cor=mix('MULTIPLY',1.0,cor,mix('MIX',faixa(sp.outputs[2],*altura),lv((.72,.70,.84)),(1.04,1.03,1.02,1)))
            # Cova: a propria cor, mais escura e mais viva, nunca cinza.
            a=N.new("ShaderNodeAmbientOcclusion"); a.inputs["Distance"].default_value=ao; a.samples=12
            g=N.new("ShaderNodeGamma"); K(base,g.inputs[0]); g.inputs[1].default_value=1.45; som=mix('MULTIPLY',1.0,g.outputs[0],(.62,.40,.42,1) if pele else (.50,.44,.60,1))
            cor=mix('MIX',faixa(a.outputs[1],.80,.30,0,.62 if pele else .85),cor,som)
            if bo>0 and not pele: cor=mix('SCREEN',faixa(geo.outputs["Pointiness"],.54,.62,0,bo*.55),cor,mix('MIX',.45,base,(1,.96,.88,1) if me else (.90,.84,.90,1)))
        if emitir: e=N.new("ShaderNodeEmission"); K(cor,e.inputs[0]); K(e.outputs[0],out.inputs[0])
        else:
            b=N.new("ShaderNodeBsdfPrincipled"); K(b.outputs[0],out.inputs[0]); K(cor,b.inputs[0]); b.inputs["Roughness"].default_value=max(.35,ru); b.inputs["Metallic"].default_value=me*.6; b.inputs["Specular IOR Level"].default_value=.2
