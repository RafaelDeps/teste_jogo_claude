"""Receita de cor de cada material: usada na foto e na textura que vai para o jogo."""
import bpy
# nome: (aspereza, metal, forca da borda clara)
ASP={"pano":(.8,0,.35),"pano2":(.85,0,.4),"forro":(.5,0,.3),"colete":(.65,0,.3),"calca":(.85,0,.3),"couro":(.55,0,.6),"couro2":(.5,0,.6),"ouro":(.32,1,.7),"metal":(.35,1,.7),"metal2":(.4,.9,.8),"mascara":(.38,.15,.5),"osso":(.5,0,.4),"aceso":(.5,0,0),"pele":(.9,0,0)}
VERT=("mascara",)   # cor pintada por ponto
def pintar(emitir=False):
    """Monta os materiais. Com `emitir`, a cor pronta sai como luz, para gravar em textura."""
    for n,(ru,me,bo) in ASP.items():
        m=bpy.data.materials[n]; t=m.node_tree; N=t.nodes; K=t.links.new; N.clear()
        out=N.new("ShaderNodeOutputMaterial"); b=N.new("ShaderNodeBsdfPrincipled"); K(b.outputs[0],out.inputs[0])
        if n=="mascara": c=N.new("ShaderNodeVertexColor"); c.layer_name="Cor"; cor=c.outputs[0]
        else: c=N.new("ShaderNodeRGB"); c.outputs[0].default_value=m.diffuse_color; cor=c.outputs[0]
        def mix(modo,f,x,y):
            q=N.new("ShaderNodeMix"); q.data_type='RGBA'; q.blend_type=modo; q.clamp_result=False
            for i,v in((0,f),(6,x),(7,y)):
                if hasattr(v,"links") or hasattr(v,"is_linked"): K(v,q.inputs[i])
                else: q.inputs[i].default_value=v
            return q.outputs[2]
        def faixa(x,p0,p1,v0=0,v1=1):
            q=N.new("ShaderNodeMapRange"); q.interpolation_type='SMOOTHSTEP'; q.inputs[1].default_value=p0; q.inputs[2].default_value=p1; q.inputs[3].default_value=v0; q.inputs[4].default_value=v1; K(x,q.inputs[0]); return q.outputs[0]
        # Sombra pintada nas dobras, borda clara nas quinas, manchas largas de pincel e degrade ate a barra.
        ao=N.new("ShaderNodeAmbientOcclusion"); ao.inputs["Distance"].default_value=.07; ao.samples=8
        geo=N.new("ShaderNodeNewGeometry"); pt=geo.outputs["Pointiness"]
        tc=N.new("ShaderNodeTexCoord"); rz=N.new("ShaderNodeTexNoise"); rz.inputs["Scale"].default_value=9; rz.inputs["Detail"].default_value=3; K(tc.outputs["Object"],rz.inputs["Vector"])
        sp=N.new("ShaderNodeSeparateXYZ"); K(geo.outputs["Position"],sp.inputs[0])
        if n not in("aceso","pele"):
            cor=mix('MULTIPLY',1.0,cor,mix('MIX',faixa(rz.outputs[0],.35,.65),(.80,.78,.88,1),(1.16,1.12,1.10,1)))
            cor=mix('MULTIPLY',1.0,cor,mix('MIX',faixa(sp.outputs[2],.2,1.7),(.72,.68,.86,1),(1.12,1.10,1.06,1)))
            cor=mix('MULTIPLY',.85,cor,mix('MIX',faixa(ao.outputs[1],.25,.95),(.30,.22,.46,1),(1,1,1,1)))
            cor=mix('SCREEN',faixa(pt,.545,.68,0,bo*.42),cor,mix('MIX',.5,cor,(.80,.72,.92,1) if me==0 else (1,.95,.85,1)))
        K(cor,b.inputs["Base Color"]); b.inputs["Roughness"].default_value=ru; b.inputs["Metallic"].default_value=me*.85
        if n.startswith("pano") or n in("colete","calca","forro"): b.inputs["Sheen Weight"].default_value=.10; b.inputs["Sheen Roughness"].default_value=.4
        if n=="aceso": b.inputs["Emission Color"].default_value=m.diffuse_color; b.inputs["Emission Strength"].default_value=2.2
        if emitir:
            em=N.new("ShaderNodeEmission"); K(cor,em.inputs[0]) if hasattr(cor,"links") else None; K(em.outputs[0],out.inputs[0])
