"""Gerador de imagens que roda neste PC, sem cota (FLUX.2 klein 4B, Apache 2.0; instalado em ~/gerador_de_imagens).
uso: ~/gerador_de_imagens/amb/bin/python -I desenha.py pedidos.json
pedidos: [{"sai":"x.png","texto":"em ingles","refs":["a.png"],"l":1024,"a":1024,"semente":1,"passos":4}]
A placa tem 6 GB: as camadas entram nela uma a uma, em precisao cheia."""
import sys,json,os,time; os.environ["HF_HUB_OFFLINE"]="1"
import torch
from PIL import Image
from diffusers import Flux2KleinPipeline
from diffusers.hooks import apply_group_offloading
P=json.load(open(sys.argv[1])); t=time.time(); G=torch.device("cuda")
cano=Flux2KleinPipeline.from_pretrained(os.path.expanduser("~/gerador_de_imagens/modelo"),torch_dtype=torch.bfloat16)
cpu=torch.device("cpu")
# O leitor de texto guarda as camadas mais fundo: por bloco ele entraria inteiro na placa.
apply_group_offloading(cano.text_encoder,onload_device=G,offload_device=cpu,offload_type="leaf_level",use_stream=True,low_cpu_mem_usage=True)
apply_group_offloading(cano.transformer,onload_device=G,offload_device=cpu,offload_type="block_level",num_blocks_per_group=1,use_stream=True,low_cpu_mem_usage=True)
cano.vae.to(G); cano.vae.enable_tiling(); print("DESENHA pronto",round(time.time()-t),flush=True)
for p in P:
    t=time.time(); torch.cuda.reset_peak_memory_stats(); r=[Image.open(f).convert("RGB") for f in p.get("refs",[])]
    im=cano(prompt=p["texto"],image=r or None,width=p.get("l",1024),height=p.get("a",1024),guidance_scale=1.0,num_inference_steps=p.get("passos",4),generator=torch.Generator("cpu").manual_seed(p.get("semente",1))).images[0]
    os.makedirs(os.path.dirname(os.path.abspath(p["sai"])),exist_ok=True); im.save(p["sai"]); print("DESENHA",p["sai"],round(time.time()-t),"s, placa",round(torch.cuda.max_memory_allocated()/1e9,1),"GB",flush=True)
