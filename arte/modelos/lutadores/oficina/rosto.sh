#!/bin/bash
# Rosto de um lutador a partir de frente.png e perfil.png. uso: rosto.sh pasta_do_lutador pasta_de_trabalho [arquivo.blend] [escorre]
# Deixa pasta_de_trabalho/v.png para olhar e x.blend com o rosto pronto.
O=$(cd "$(dirname "$0")"; pwd); L=$O/../$1; D=$2; b=${3:-$L/pronto.blend}
[ -f $D/cab_frente.png ] || blender -b $b -P $O/cabeca_reta.py -- $D 2>&1 | grep -E "Error|line [0-9]"
~/gerador_de_imagens/amb/bin/python -I $O/casa_rosto.py $D $D/frente.png $D/perfil.png 2>&1 | grep -vE "^W|^I|INFO|WARN" | tail -5
blender -b $b -P $O/rosto_desenhado.py -- $D $D/x.blend $4 2>&1 | grep -E "PECA|Error|PRONTO|line [0-9]+" | grep -v HIP
