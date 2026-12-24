#!/usr/bin/env bash
# Fotografa poses soltas dentro do jogo. Uso: QUEM=id [LONGE=4.6] [ALTO=0.98] ver_pose.sh saida.png angulo pose pose ...
# pose: DESCANSO (ou outra constante de poses.gd) | golpe:p (preparo) | golpe:0 (batida) | x:cena:tempo
cd "$(dirname "$0")/../.." || exit 1
timeout 60 godot --path . --disable-vsync --windowed --resolution 960x600 -s aprendizado/scripts/ver_pose.gd -- "$@" 2>&1 | grep -iE "error|at:" | head
