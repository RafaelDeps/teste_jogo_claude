# Como arte nova entra no jogo

O que segue evita que o barulho e as engasgadas voltem. `testes/visao/test_peso.gd` confere quase tudo sozinho.

| O que entra | Limite ou formato |
|---|---|
| Lutador com as armas | até 32 mil triângulos |
| Armas de um lutador | até 4 mil triângulos |
| Arquivo das feras | até 40 mil triângulos |
| Mapa | até 25 mil triângulos |
| Pintura | comprimida para a placa, em alta qualidade, com mipmaps |
| Céu de um mapa | atualizado aos poucos (`process_mode = 2`) |

## Pintura nova

1. Gravar em 2048 x 2048, no máximo.
2. Importar uma vez, com `godot --headless --path . --import`.
3. Copiar a parte `[params]` de `arte/texturas/lutadores/tinta_cor.png.import` para o `.import` da pintura nova. Se for relevo, copiar de `tinta_relevo.png.import`.
4. Importar de novo.

## Lutador novo

1. Modelo detalhado em `pronto.blend`, à vontade: ele não entra no jogo.
2. `leve.py` faz a versão do jogo. O número que manda é `total`; rosto e armas não são cortados.
3. Conferir o peso com `python3 -I ferramentas/contar_triangulos.py`.
4. Conferir o desenho com `ferramentas/fotografar.gd`, de corpo, de rosto e em poses de luta.

O passo a passo completo fica em [lutador-novo.md](../aprendizado/lutador-novo.md), e as medidas em [medidas.md](../specs/009-otimizacao/medidas.md).
