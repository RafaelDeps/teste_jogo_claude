"""Acha os mesmos pontos no rosto do modelo e no desenho e poe o desenho na medida do modelo.
uso: ~/gerador_de_imagens/amb/bin/python -I casa_rosto.py pasta frente.png perfil.png     (a pasta ja tem cab_*.png do cabeca_reta.py)
Grava rosto_frente.png, rosto_lado.png (alinhados) e pontos.json."""
import sys,os,json,numpy as np,cv2,mediapipe as mp
from mediapipe.tasks.python import vision,BaseOptions
pasta,ff,fl=sys.argv[1:4]
D=vision.FaceLandmarker.create_from_options(vision.FaceLandmarkerOptions(base_options=BaseOptions(model_asset_path=os.path.expanduser("~/gerador_de_imagens/pontos_do_rosto.task")),num_faces=1,min_face_detection_confidence=.15,min_face_presence_confidence=.15))
def acha(im):
    r=D.detect(mp.Image(image_format=mp.ImageFormat.SRGB,data=cv2.cvtColor(im,cv2.COLOR_BGR2RGB))).face_landmarks
    if not r: raise SystemExit("ROSTO nao achado")
    return np.array([(p.x*im.shape[1],p.y*im.shape[0]) for p in r[0]])
abre=lambda f:cv2.resize(cv2.imread(f),(1024,1024),interpolation=cv2.INTER_CUBIC)
def move(im,s,t): return cv2.warpAffine(im,np.float32([[s,0,t[0]],[0,s,t[1]]]),(1024,1024),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
OVAL=[10,338,297,332,284,251,389,356,454,323,361,288,397,365,379,378,400,377,152,148,176,149,150,136,172,58,132,93,234,127,162,21,54,103,67,109]
def limpa(im,P,ref=None,espelho=False):
    """Pele por igual: tira a luz que o desenho escolheu (um lado mais claro, brilho estourado) e o tom que varia de um lugar para outro."""
    lab=cv2.cvtColor(im,cv2.COLOR_BGR2LAB).astype('f4'); m=np.zeros(im.shape[:2],'u1'); cv2.fillConvexPoly(m,cv2.convexHull(P[OVAL].astype('i4')),255); dentro=m>0
    lmed=np.median(lab[...,0][dentro]); pele=dentro&(lab[...,0]>lmed-28); cor=np.array([np.median(lab[...,c][pele]) for c in range(3)]) if ref is None else ref
    w=cv2.GaussianBlur(pele.astype('f4'),(0,0),30)+1e-3; baixo=np.stack([cv2.GaussianBlur(lab[...,c]*pele,(0,0),30)/w for c in range(3)],2); peso=np.clip(cv2.GaussianBlur(m.astype('f4')/255,(0,0),25)*1.4,0,1)[...,None]
    alvo=baixo.copy()
    if espelho: alvo[...,0]=(baixo[...,0]+baixo[:,::-1,0])/2
    alvo[...,0]=cor[0]+(alvo[...,0]-cor[0])*.6; alvo[...,1:]=cor[1:]+(baixo[...,1:]-cor[1:])*np.array((.6,.35)); lab+=(alvo-baixo)*peso
    # Brilho estourado vira pele clara: quem poe luz e o jogo. Olho e boca ficam como foram pintados.
    v,u=np.indices(im.shape[:2]); fora=np.clip((np.min([np.hypot((u-P[i][0])/a,(v-P[i][1])/b) for i,a,b in((468,46,30),(473,46,30),(13,66,30))],0)-1)*3,0,1); L=lab[...,0]; q=np.clip((L-cor[0]-4)/16,0,1)*fora*peso[...,0]
    lab[...,1:]+=(cor[1:]-lab[...,1:])*(q*.85)[...,None]; t=cor[0]+9; lab[...,0]=np.where(L>t,L+(t+(L-t)*.35-L)*fora*peso[...,0],L)
    return cv2.cvtColor(np.clip(lab,0,255).astype('u1'),cv2.COLOR_LAB2BGR),cor
def plana(im,P,f,risco=1.):
    """Tira a sombra larga que o desenho pintou na pele e deixa so o traco. f: quanto da sombra larga fica (0 a 1).
    Olho, sobrancelha, boca, cabelo, cicatriz branca e pintura azul ficam como estao. Devolve tambem a mascara do que nao e pele."""
    lab=cv2.cvtColor(im,cv2.COLOR_BGR2LAB).astype('f4'); v,u=np.indices(im.shape[:2]); el=lambda n:cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(n,n))
    m=np.zeros(im.shape[:2],'u1'); cv2.fillConvexPoly(m,cv2.convexHull(P[OVAL].astype('i4')),255); m=cv2.dilate(m,el(25))>0
    cor=np.array([np.median(lab[...,c][m&(lab[...,0]>np.median(lab[...,0][m]))]) for c in range(3)])
    # risco: forca do traco; no perfil ele fica fraco, senao a ruga do canto do olho vira rachadura na tempora.
    # Traco e o que some quando se fecha a imagem; o que sobra e a sombra larga.
    fe=np.stack([cv2.morphologyEx(cv2.medianBlur(lab[...,c].astype('u1'),3),cv2.MORPH_CLOSE if c==0 else cv2.MORPH_OPEN,el(17)) if c==0 else cv2.medianBlur(lab[...,c].astype('u1'),21) for c in range(3)],2).astype('f4'); fe[...,0]=cv2.GaussianBlur(fe[...,0],(0,0),3)
    fora=np.zeros(im.shape[:2],'f4')
    for g in((33,160,158,133,153,144),(263,387,385,362,380,373)): cv2.fillConvexPoly(fora,cv2.convexHull(P[list(g)].astype('i4')),1.)
    fora=cv2.dilate(fora,el(9))
    for g in((70,63,105,66,107,55,65,52,53,46),(300,293,334,296,336,285,295,282,283,276)): q=np.zeros_like(fora); cv2.fillConvexPoly(q,cv2.convexHull(P[list(g)].astype('i4')),1.); fora=np.maximum(fora,cv2.dilate(q,el(11)))
    bo=np.zeros_like(fora); cv2.fillConvexPoly(bo,cv2.convexHull(P[[61,40,37,0,267,270,291,321,314,17,84,91]].astype('i4')),1.); fora=np.maximum(fora,cv2.dilate(bo,el(5))*.8)
    azul=((lab[...,2]<cor[2]-24)&(lab[...,2]<124)&(lab[...,1]<136)).astype('u1'); azul=cv2.morphologyEx(cv2.morphologyEx(azul,cv2.MORPH_OPEN,el(5)),cv2.MORPH_CLOSE,el(9)); n_,ro,es,_=cv2.connectedComponentsWithStats(azul); azul=np.isin(ro,[i for i in range(1,n_) if es[i,4]>1500]).astype('f4'); branco=((lab[...,0]>215)&(np.abs(lab[...,1]-128)<9)&(np.abs(lab[...,2]-128)<12)).astype('f4')
    fora=cv2.GaussianBlur(np.maximum(fora,np.maximum(cv2.dilate(azul,el(9)),cv2.dilate(branco,el(5)))),(0,0),1.6); w=(cv2.GaussianBlur(m.astype('f4'),(0,0),6)*(1-fora))[...,None]
    traco=np.power(np.maximum(lab[...,0],1)/np.maximum(fe[...,0],1),risco); luz=cor[0]*np.power(np.clip(fe[...,0]/cor[0],.05,1.4),f); novo=np.stack([luz*np.clip(traco,0,1.08),cor[1]+(lab[...,1]-cor[1])*(.25+.5*f),cor[2]+(lab[...,2]-cor[2])*(.25+.5*f)],2)
    # Dentro do traco a cor puxa para marrom quente.
    es_=np.clip(1-traco,0,1)[...,None]; novo[...,1:]=novo[...,1:]*(1-es_)+np.array((138,140))*es_
    return cv2.cvtColor(np.clip(lab*(1-w)+novo*w,0,255).astype('u1'),cv2.COLOR_LAB2BGR),fora
FO=json.load(open(pasta+"/forma.json")) if os.path.exists(pasta+"/forma.json") else {}
MEIO=[10,151,9,8,168,6,197,195,5,4,1,2,0,13,14,17,18,200,199,175,152]
M=acha(abre(pasta+"/cab_frente.png")); im=abre(ff); F=acha(im)
# Escala pela distancia dos olhos ate o queixo e pela largura do rosto, sem girar.
a=F-F.mean(0); b=M-M.mean(0); s=(a*b).sum()/(a*a).sum(); olho=lambda P:P[[33,133,362,263]].mean(0); t=np.array((512-s*F[MEIO,0].mean(),olho(M)[1]-s*olho(F)[1]))
im=move(im,s,t); F=F*s+t
if "plana" in FO: im,fo_=plana(im,F,FO["plana"]); q_=im.copy(); im,cor=limpa(im,F,None,True); im=(im*(1-fo_[...,None])+q_*fo_[...,None]).astype('u1')
else: im,cor=limpa(im,F,None,True)
if os.path.exists(pasta+"/forma.json"):
    # Largura do rosto por altura, do jeito do conceito: a frente limpa do gerador sai sempre mais larga e curta que a arte.
    fo=json.load(open(pasta+"/forma.json")); k=json.load(open(pasta+"/quadro_rosto.json"))["k"]; sv=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1)); vq=M[152,1]
    # Lentes: olho maior, boca menor. Cada uma cresce ou encolhe em volta do seu centro e morre no raio.
    LE=[(F[i].mean(0),*fo["olhos"],62.) for i in([33,133,159,145],[263,362,386,374])]+[((F[61]+F[291])/2,*fo["boca"],118.)]
    def lente(P):
        Q=P.astype(float).copy()
        for c,sx,sy,r in LE: d=P-c; w=1-sv(.45,1,np.hypot(d[...,0]/r,d[...,1]/(r*.72))); Q[...,0]+=d[...,0]*(sx-1)*w; Q[...,1]+=d[...,1]*(sy-1)*w
        return Q
    v_,u_=np.indices((1024,1024)).astype(float); alvo=np.stack([u_,v_],2); X=alvo.copy()
    for _ in range(12): X+=alvo-lente(X)
    im=cv2.remap(im,X[...,0].astype('f4'),X[...,1].astype('f4'),cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE); F=lente(F)
    M[:,0]=512+(M[:,0]-512)*(1-(1-fo["cranio"])*sv(vq+.02/k,vq-.05/k,M[:,1])); lv,ls=np.array(fo["largura"],float).T; ch=lambda v:sv(440,500,v)*sv(fo.get("ate",640),fo.get("ate",640)-50,v)
    vai=lambda d,v:d*np.interp(v,lv,ls)*(1-(1-fo["macas"])*sv(90,190,np.abs(d))*ch(v)); F[:,0]=512+vai(F[:,0]-512,F[:,1])
    d=np.arange(-512,512.); mx=np.stack([np.interp(d,vai(d,float(v)),d) for v in range(1024)])+512; im=cv2.remap(im,mx.astype('f4'),np.indices((1024,1024))[0].astype('f4'),cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
cv2.imwrite(pasta+"/rosto_frente.png",im)
lp=abre(fl); L=acha(lp); A=np.stack([L[MEIO,1],np.ones(len(MEIO))],1); (sl,tl),*_=np.linalg.lstsq(A,F[MEIO,1],rcond=None); L1=L*sl; lp=move(lp,sl,(0,tl)); L1[:,1]+=tl
def perfil(im):
    """Primeiro pixel que nao e fundo, em cada linha, vindo da esquerda."""
    f=im.astype('f4'); fundo=np.median(f[:,:12],axis=1)[:,None]; d=np.abs(cv2.GaussianBlur(f,(0,0),1.2)-fundo).max(2)>26; r=np.where(d.any(1),d.argmax(1),-1).astype(float); return r
v0,v1=int(F[10,1]),int(F[152,1])-6; pm=perfil(abre(pasta+"/cab_lado.png")); pd=perfil(lp); v=np.arange(v0,v1); ok=(pm[v]>0)&(pd[v]>0); nariz=(v>F[168,1])&(v<F[2,1]+8); d=(pm-pd)[v]
tu=float(np.median(d[ok&~nariz])); lp=move(lp,1,(tu,0)); L1[:,0]+=tu; pd+=tu; lp=plana(lp,L1,FO["plana"],.3)[0] if "plana" in FO else lp; lp,_=limpa(lp,L1,cor); cv2.imwrite(pasta+"/rosto_lado.png",lp)
json.dump(dict(modelo=M.tolist(),frente=F.tolist(),lado=L1.tolist(),perfil_modelo=pm.tolist(),perfil_desenho=pd.tolist(),v=[v0,v1]),open(pasta+"/pontos.json","w"))
print("CASA escala",round(s,3),round(sl,3),"passo medio",np.abs(F-M).mean(0).round(1),"perfil",np.abs((pm-pd)[v][ok]).max().round(1))
q=np.concatenate([im,lp,abre(pasta+"/cab_lado.png")],1)
for P,x0 in((M,0),(L1,1024)): [cv2.circle(q,(int(p[0]+x0),int(p[1])),2,(0,0,255),-1) for p in P]
for y in range(v0,v1): q[y,2048+int(np.clip(pd[y],0,1023))]=(0,0,255); q[y,2048+int(np.clip(pd[y],0,1022))+1]=(0,0,255)
cv2.imwrite(pasta+"/confere.png",cv2.resize(q,None,fx=.6,fy=.6,interpolation=cv2.INTER_AREA))
