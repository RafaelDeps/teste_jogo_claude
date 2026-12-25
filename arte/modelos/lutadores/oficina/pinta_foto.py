"""Devolve para o modelo a pintura feita por cima das fotos retas (reta.py): cada ponto pega a cor da vista que o enxerga de frente.
aplica(pasta, limite) roda depois de pintar(); o que nenhuma vista enxerga fica com a cor do proprio material."""
import bpy, math, os, json, numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
VISTAS={"f":0,"c":180,"e":90,"d":270}    # frente, costas, lado esquerdo e direito da pessoa
def quadro(pasta):
    """Altura do centro das duas metades e tamanho da foto, em metros. Sem o arquivo vale o da Tinta."""
    f=pasta+"/quadro.json"; return json.load(open(f)) if os.path.exists(f) else dict(cima=1.32,baixo=.52,alt=1.10)
def sv(a,b,v): t=np.clip((v-a)/(b-a),0,1); return t*t*(3-2*t)
def eixo(g): r=math.radians(g); return Vector((math.sin(r),-math.cos(r),0)),Vector((math.cos(r),math.sin(r),0))
def pesos(vistas,limite,ALT=1.10):
    """Peso de cada vista em cada ponto, na camada p_<vista>. limite(nome do material, pontos) devolve quanto a foto vale ali."""
    ms=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.data.polygons and not o.name.startswith("leve_")]; V=[];F=[];n=0
    for o in ms:
        M=o.matrix_world; V+=[M@v.co for v in o.data.vertices]; F+=[[i+n for i in p.vertices] for p in o.data.polygons]; n+=len(o.data.vertices)
    ar=BVHTree.FromPolygons(V,F); mm=ALT/1024
    for o in ms:
        P=np.array([(o.matrix_world@v.co)[:] for v in o.data.vertices]); N=np.array([v.normal[:] for v in o.data.vertices]); W=[]; lim=limite(o.data.materials[0].name.split(".")[0] if o.data.materials else "",P)
        for v in vistas:
            d,r=eixo(VISTAS[v]); w=sv(.22,.55,N@np.array(d[:]))*lim
            if v in "ed": w*=.999
            for i in np.where(w>0)[0]:
                p=Vector(P[i])
                for a,b,peso in((0,0,1),(3,0,.5),(-3,0,.5),(0,3,.5),(0,-3,.5)):   # perto da beira de algo que esta na frente ha contorno pintado
                    q=p+r*(a*mm)+Vector((0,0,b*mm)); h=ar.ray_cast(q+d*3,-d,4)
                    if h[0] and (h[0]-q).dot(d)>.012: w[i]*=1-peso
                    if peso==1 and w[i]==0: break
            W.append(w)
        W=np.array(W); fc=sum(W[i] for i,v in enumerate(vistas) if v in "fc")
        for i,v in enumerate(vistas):
            if v in "ed": W[i]*=np.clip(1-fc,0,1)
        W/=np.maximum(1,W.sum(0))
        for v,w in zip(vistas,W): at=o.data.attributes.get("p_"+v) or o.data.attributes.new("p_"+v,'FLOAT','POINT'); at.data.foreach_set("value",w.astype('f'))
def nos(m,vistas,pasta):
    Q=quadro(pasta); CIMA,BAIXO,ALT=Q['cima'],Q['baixo'],Q['alt']; emenda=(CIMA+BAIXO)/2
    t=m.node_tree; N=t.nodes; K=t.links.new
    alvo=next((n.inputs["Base Color"] if n.type=='BSDF_PRINCIPLED' else n.inputs[0] for n in N if n.type in('EMISSION','BSDF_PRINCIPLED') and n.outputs[0].is_linked and (n.inputs["Base Color"] if n.type=='BSDF_PRINCIPLED' else n.inputs[0]).is_linked),None)
    if not alvo: return
    cor=alvo.links[0].from_socket; geo=N.new("ShaderNodeNewGeometry"); sp=N.new("ShaderNodeSeparateXYZ"); K(geo.outputs["Position"],sp.inputs[0])
    meio=N.new("ShaderNodeMapRange"); meio.interpolation_type='SMOOTHSTEP'; meio.inputs[1].default_value=emenda-.06; meio.inputs[2].default_value=emenda; K(sp.outputs[2],meio.inputs[0])
    def mix(f,a,b): q=N.new("ShaderNodeMix"); q.data_type='RGBA'; K(f,q.inputs[0]); K(a,q.inputs[6]); K(b,q.inputs[7]); return q.outputs[2]
    fotos=None; soma=None
    for v in vistas:
        d,r=eixo(VISTAS[v]); par=[]
        for metade,z0 in(("baixo",BAIXO),("cima",CIMA)):
            u=N.new("ShaderNodeVectorMath"); u.operation='DOT_PRODUCT'; u.inputs[1].default_value=r/ALT; K(geo.outputs["Position"],u.inputs[0]); uu=N.new("ShaderNodeMath"); uu.inputs[1].default_value=.5; K(u.outputs["Value"],uu.inputs[0])
            w=N.new("ShaderNodeMath"); w.operation='MULTIPLY_ADD'; w.inputs[1].default_value=1/ALT; w.inputs[2].default_value=.5-z0/ALT; K(sp.outputs[2],w.inputs[0]); c=N.new("ShaderNodeCombineXYZ"); K(uu.outputs[0],c.inputs[0]); K(w.outputs[0],c.inputs[1])
            i=N.new("ShaderNodeTexImage"); i.image=bpy.data.images.load(f"{pasta}/{v}_{metade}.png",check_existing=True); i.interpolation='Cubic'; i.extension='EXTEND'; K(c.outputs[0],i.inputs[0]); par.append(i.outputs[0])
        a=N.new("ShaderNodeAttribute"); a.attribute_name="p_"+v; foto=mix(meio.outputs[0],*par); x=N.new("ShaderNodeVectorMath"); x.operation='SCALE'; K(foto,x.inputs[0]); K(a.outputs["Fac"],x.inputs[3])
        if fotos is None: fotos,soma=x.outputs[0],a.outputs["Fac"]
        else: s=N.new("ShaderNodeVectorMath"); K(fotos,s.inputs[0]); K(x.outputs[0],s.inputs[1]); fotos=s.outputs[0]; s=N.new("ShaderNodeMath"); K(soma,s.inputs[0]); K(a.outputs["Fac"],s.inputs[1]); soma=s.outputs[0]
    um=N.new("ShaderNodeMath"); um.operation='SUBTRACT'; um.inputs[0].default_value=1; um.use_clamp=True; K(soma,um.inputs[1]); x=N.new("ShaderNodeVectorMath"); x.operation='SCALE'; K(cor,x.inputs[0]); K(um.outputs[0],x.inputs[3]); s=N.new("ShaderNodeVectorMath"); K(x.outputs[0],s.inputs[0]); K(fotos,s.inputs[1]); K(s.outputs[0],alvo)
def rosto_fora(n,P):
    """O rosto ja tem a pintura dele, mais fina."""
    if n=="olho": return np.zeros(len(P))
    if n=="pele": return sv(1.525,1.495,P[:,2])
    return np.ones(len(P))
def rosto_medido(pasta):
    """O mesmo, com o queixo de cada um. Na pele do corpo a pintura entra pela metade: risco forte vira sujeira."""
    q,j=(json.load(open(f"{pasta}/{n}.json")) for n in("quadro_rosto","pontos")); qx=q["z"]-(j["frente"][152][1]-512)*q["k"]
    return lambda n,P: sv(qx-.012,qx-.045,P[:,2])*.5 if n=="pele" else rosto_fora(n,P)
def aplica(pasta,limite=None,vistas=None,pesar=True):
    limite=limite or (rosto_medido(pasta) if os.path.exists(pasta+"/pontos.json") else rosto_fora)
    vistas=vistas or [v for v in VISTAS if os.path.exists(f"{pasta}/{v}_cima.png")]
    if pesar: pesos(vistas,limite,quadro(pasta)['alt'])
    for m in bpy.data.materials:
        if m.use_nodes and m.users: nos(m,vistas,pasta)
    print("PECA fotos",vistas)
