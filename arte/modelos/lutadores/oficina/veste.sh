#!/bin/bash
# Depois do rosto aprovado: fotos do corpo, pintura, versao do jogo. uso: veste.sh id pasta_do_lutador [pasta_de_trabalho_do_rosto]
O=$(cd "$(dirname "$0")"; pwd); R=$(cd $O/../../../..; pwd); K=$1; L=$O/../$2; F=$R/build/pintura/$2; mkdir -p $L/desenho $F
if [ -n "$3" ]; then cp $3/rosto_frente.png $3/rosto_lado.png $3/pontos.json $3/quadro_rosto.json $L/desenho/; cp $3/x.blend $L/desenho.blend; fi
f(){ grep -E "Error|line [0-9]" | grep -v HIP; }
blender -b $L/desenho.blend -P $O/reta.py -- $F 2>&1 | f
python3 -I $O/roupas.py $K $F > $F/pedidos.json; ~/gerador_de_imagens/amb/bin/python -I $O/desenha.py $F/pedidos.json 2>&1 | grep -E "Error" | grep -v memory
~/gerador_de_imagens/amb/bin/python -I $O/veste_foto.py $F $F/pintura $L/desenho 2>&1 | tail -3
cd $L; blender -b desenho.blend -P leve.py 2>&1 | grep -E "Error:|line [0-9]|LEVE tri|SEM PESO|prontas"
