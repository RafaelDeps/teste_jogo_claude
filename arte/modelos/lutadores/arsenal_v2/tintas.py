"""Receitas de cor da mecanica. nome: (aspereza, metal, forca da borda clara)"""
ASP={"pele":(.52,0,.10),"olho":(.12,0,0),"dente":(.25,0,0),"boca":(.5,0,0),"cabelo":(.50,0,.10),"mascara":(.48,0,.95),"visor":(.12,0,.3),"tinta":(.6,0,0),"tinta2":(.6,0,0),"cinta":(.8,0,.3),"regata":(.92,0,.30),"mancha":(.95,0,0),"macacao":(.90,0,.45),"macacao2":(.90,0,.45),"costura":(.9,0,0),"remendo":(.9,0,.4),"luva":(.66,0,.60),"luva2":(.62,0,.65),"ferro":(.42,1,.75),"ferro2":(.50,1,.60),"cobre":(.38,1,.60),"madeira":(.55,0,.45),"couro":(.60,0,.60),"couro2":(.62,0,.60),"sola":(.85,0,.45),"corda":(.9,0,.4),"metal":(.40,1,.60),"borracha":(.80,0,.35),"fita":(.85,0,.45),"cartucho":(.45,0,.5),"queimado":(.35,1,.5),"amarelo":(.5,0,.9)}
T_=(.10,.075,.055,1)
SUJO={"mascara":(T_,.62,2.1),"macacao":(T_,.60,.62),"macacao2":(T_,.60,.80),"luva":(T_,.45,.9),"couro":(T_,.5,.10),"couro2":(T_,.5,.10),"ferro":((.16,.06,.025,1),.42,1.2),"ferro2":((.16,.06,.025,1),.50,1.2),"regata":((.02,.017,.015,1),.35,.9),"remendo":(T_,.5,.6),"fita":(T_,.5,1.2),"amarelo":(T_,.5,1.4),"cartucho":(T_,.35,1.4)}
VERT=("pele","olho","cabelo")   # cor pintada por vertice
PANO=("regata","macacao","macacao2","remendo","fita")
