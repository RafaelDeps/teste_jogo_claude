# Implementation Plan: Hand-Painted Fighters

**Spec**: [spec.md](spec.md) | Godot 4.8, Blender 5.2 by script, Antigravity (Tinta) and a local image generator (all others) for 2D images only

1. Drawings: front and side portrait of the approved concept, straight camera (`tinta_v2/desenho/rosto_*.png`).
2. `oficina/projeta.py` + `tinta_v2/rosto_desenho.py`: landmarks pull the approved head to the drawing (thin-plate surface), profile fixed, then both drawings are projected and blended. `pronto.blend` -> `desenho.blend`.
3. `oficina/reta.py`: straight pictures of the model, upper and lower halves, four sides. Each is painted over in 2D with the same framing.
4. `oficina/pinta_foto.py`: each point takes the colour of the picture that sees it best; hidden points keep the material colour.
5. `leve.py`: game mesh as before (32k), colour texture 4096, relief 2048.
6. `pintura.gdshader`: soft light, because the painting already has its own. Listed in `CorpoOssos.PINTADOS_A_MAO`.

**Constitution**: tests first for the shader choice and limits; recorded in `aprendizado/`; no rule touched.

**From Arsenal on**: images come from FLUX.2 klein 4B running on this PC (Apache 2.0, no quota, outside the repo in `~/gerador_de_imagens`). Landmarks are found by software in both the drawing and the head (`casa_rosto.py`), so steps 1 and 2 need no marks by hand (`rosto_desenhado.py`). The painting gives only fine detail; colours stay from the model (`veste_foto.py`).

**Risk**: the generator changes colours and objects; every picture is mixed back over the base and looked at.
