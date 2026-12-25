"""Receita de cor de cada material: usada na foto e na textura que vai para o jogo."""
import bpy
# nome: (aspereza, metal, forca da borda clara)
ASP={"fraque":(.82,0,.35),"fraque2":(.8,0,.4),"forro":(.6,0,.3),"regata":(.8,0,.35),"calca":(.78,0,.35),"costura":(.9,0,0),"couro":(.48,0,.65),"couro2":(.45,0,.7),"sola":(.85,0,.4),"metal":(.38,1,.6),"faixa":(.9,0,.4),"tinta":(.16,0,.25),"lima":(.55,0,0),"roxo":(.55,0,0),"corda":(.8,0,.3),"pele":(.52,0,.10),"olho":(.12,0,0),"cabelo":(.46,0,.08)}
# Encardido: (cor, quanto cobre, altura em que comeca a pesar para baixo)
SUJO={"fraque":((.23,.13,.065,1),.62,.75),"fraque2":((.23,.13,.065,1),.5,.9),"forro":((.2,.12,.08,1),.5,.8),"calca":((.12,.07,.04,1),.38,.50),"couro":((.16,.09,.05,1),.55,.12),"couro2":((.17,.10,.055,1),.65,.12),"sola":((.17,.10,.055,1),.6,.05),"faixa":((.25,.14,.08,1),.5,.9)}
VERT=("pele","olho","cabelo","tinta","fraque","calca")   # cor pintada por vertice
def pintar(emitir=False):
    """Monta os materiais. Com `emitir`, a cor pronta sai como luz, para gravar em textura."""
    for n,(ru,me,bo) in ASP.items():
        m=bpy.data.materials[n]; t=m.node_tree; N=t.nodes; K=t.links.new; N.clear()
        out=N.new("ShaderNodeOutputMaterial"); b=N.new("ShaderNodeBsdfPrincipled"); K(b.outputs[0],out.inputs[0])
        if n in VERT and any(o.type=="MESH" and m.name in o.data.materials and "Cor" in o.data.color_attributes for o in bpy.data.objects): c=N.new("ShaderNodeVertexColor"); c.layer_name="Cor"; cor=c.outputs[0]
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
        if n not in("olho","lima","roxo","costura"):
            cor=mix('MULTIPLY',1.0,cor,mix('MIX',faixa(rz.outputs[0],.35,.65),(.80,.78,.88,1),(1.16,1.12,1.10,1)))
            cor=mix('MULTIPLY',1.0,cor,mix('MIX',faixa(sp.outputs[2],.2,1.7),(.72,.68,.86,1),(1.12,1.10,1.06,1)))
            if n in SUJO:
                tom,quanto,alt=SUJO[n]; s1=N.new("ShaderNodeTexNoise"); s1.inputs["Scale"].default_value=5.5; s1.inputs["Detail"].default_value=7; s1.inputs["Roughness"].default_value=.68; s1.inputs["Distortion"].default_value=.7; K(tc.outputs["Object"],s1.inputs["Vector"])
                baixo=faixa(sp.outputs[2],alt+.55,alt-.05,0,.11); som=N.new("ShaderNodeMath"); som.operation='ADD'; K(s1.outputs[0],som.inputs[0]); K(baixo,som.inputs[1])
                cor=mix('MIX',faixa(som.outputs[0],.57,.70,0,quanto),cor,tom)
            cor=mix('MULTIPLY',.85,cor,mix('MIX',faixa(ao.outputs[1],.25,.95),(.30,.22,.46,1),(1,1,1,1)))
            cor=mix('SCREEN',faixa(pt,.545,.68,0,bo*.42),cor,mix('MIX',.5,cor,(.80,.72,.92,1) if me==0 else (1,.95,.85,1)))
        K(cor,b.inputs["Base Color"]); b.inputs["Roughness"].default_value=ru; b.inputs["Metallic"].default_value=me*.85
        if n=="cabelo": b.inputs["Specular IOR Level"].default_value=.18
        if n in("fraque","fraque2","regata","calca","forro","faixa"): b.inputs["Sheen Weight"].default_value=.10; b.inputs["Sheen Roughness"].default_value=.4
        if emitir:
            em=N.new("ShaderNodeEmission"); K(cor,em.inputs[0]) if hasattr(cor,"links") else None; K(em.outputs[0],out.inputs[0])
