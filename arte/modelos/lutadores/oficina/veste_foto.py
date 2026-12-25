"""Junta a foto reta do modelo com a pintura feita por cima: o detalhe (dobra, costura, traco) vem da pintura, a cor continua a do modelo.
uso: ~/gerador_de_imagens/amb/bin/python -I veste_foto.py pasta_base pasta_pintura pasta_saida"""
import sys,os,glob,shutil,numpy as np,cv2
b,p,s=sys.argv[1:4]; os.makedirs(s,exist_ok=True); g=lambda i,r:cv2.GaussianBlur(i,(0,0),r)
for f in sorted(glob.glob(b+"/*_*.png")):
    n=os.path.basename(f)
    if not os.path.exists(f"{p}/{n}") or n.startswith("cab"): continue
    B,D=(cv2.cvtColor(cv2.resize(cv2.imread(x),(1024,1024),interpolation=cv2.INTER_CUBIC),cv2.COLOR_BGR2LAB).astype('f4') for x in(f,f"{p}/{n}"))
    fino=D-g(D,14); O=B.copy(); O[...,0]=g(B[...,0],14)*.55+B[...,0]*.45+fino[...,0]*np.where(fino[...,0]<0,.66,.58); O[...,1:]+=fino[...,1:]*.30
    # Onde a pintura inventou outra coisa (outra peca, outra cor), fica a foto.
    dif=np.abs(g(B,5)-g(D-np.median(D-B,(0,1)),5)); er=dif[...,0]*.6+dif[...,1]+dif[...,2]; w=1-np.clip((er-26)/22,0,1); w=g(w,4)[...,None]
    cv2.imwrite(f"{s}/{n}",cv2.cvtColor(np.clip(B+(O-B)*w,0,255).astype('u1'),cv2.COLOR_LAB2BGR)); print("VESTE",n,"aproveitado",round(float(w.mean()),2))
shutil.copy(b+"/quadro.json",s)
