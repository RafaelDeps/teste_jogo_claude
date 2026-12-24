"""Etapa final: veste, arma e penteia a mecanica. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from desenho import *
from cabelo import cabelo
from mascara import mascara
bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend"); sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"macacao":"#d8ab45","macacao2":"#dfb552","costura":"#7a5414","remendo":"#8b7f6c","regata":"#33343a","mancha":"#121114","luva":"#4d3729","luva2":"#6a4c36","ferro":"#8c8a86","ferro2":"#5a5753","cobre":"#9a7a52","visor":"#1a2026","cinta":"#2d2a28","borracha":"#26282c","couro":"#4a382b","couro2":"#5b4534","sola":"#24201f","corda":"#8d7a58","metal":"#9a958a","madeira":"#6d4326","fita":"#b09a72","cabelo":"#3a241a","pele":"#d29a78","olho":"#ffffff","dente":"#f3ece0","boca":"#3a1416"})
traz(A_+"/","calca","regata"); cl,re_=O["calca"],O["regata"]; ossos={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo); CY=-.020
exec(open(A_+"/roupa.py").read())
if os.path.exists(A_+"/armas.py"): exec(open(A_+"/armas.py").read())
cabelo(corpo); mascara(corpo)
apaga(corpo,lambda v:(.05<v.co.z<1.10 and abs(v.co.x)<.27) or v.co.z<=.05 or (1.10<v.co.z<(1.38 if v.co.y<0 else 1.26) and abs(v.co.x)<(.12 if v.co.y<0 else .07)))
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
