"""Receitas de cor do Ronin. nome: (aspereza, metal, forca da borda clara)"""
ASP={"pele":(.55,0,.10),"olho":(.10,0,0),"cabelo":(.60,0,.12),"quimono":(.92,0,.45),"forro":(.92,0,.3),"gola":(.90,0,.45),"hakama":(.94,0,.45),"faixa":(.90,0,.45),"faixa2":(.90,0,.45),"pano":(.92,0,.4),"palha":(.88,0,.55),"palha2":(.90,0,.5),"corda":(.9,0,.4),"laca":(.32,0,.60),"laca2":(.36,0,.55),"ferro":(.42,1,.75),"aco":(.24,1,.80),"ouro":(.36,1,.65),"couro":(.70,0,.55),"tinta_v":(.80,0,0),"ponto":(.9,0,0),"aceso":(.4,0,0)}
T_=(.09,.065,.05,1)
SUJO={"hakama":(T_,.55,.45),"quimono":(T_,.35,.95),"gola":(T_,.35,1.1),"pano":(T_,.55,.5),"palha":((.16,.10,.045,1),.50,1.2),"palha2":(T_,.5,.0),"laca":(T_,.40,.9),"laca2":(T_,.40,1.2),"ferro":((.16,.06,.025,1),.45,1.2),"faixa":(T_,.35,1.0),"couro":(T_,.4,1.0)}
VERT=("pele","olho","cabelo")   # cor pintada por vertice
PANO=("quimono","hakama","faixa","faixa2","gola","pano")
FRESTA={"cabelo":((.60,.60,.63,1),(1,1,1,1),None)}      # cinza sem a sombra roxa padrao
