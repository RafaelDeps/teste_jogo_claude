# Modelar um lutador

Tudo é feito por script no Blender 5.2, sem abrir a janela. Cada lutador tem uma pasta em `arte/modelos/lutadores/<id>/`, e o que é comum fica em `arte/modelos/lutadores/oficina/`.
O melhor exemplo para copiar é o mais novo: `capoeirista/` ou `medica/`. Antes de tudo: [estilo.md](estilo.md).

## As etapas

| Arquivo | O que faz | Sai |
|---|---|---|
| `heroi.py` | corpo com proporção de herói, a partir do manequim | `corpo.blend` |
| `rosto.py` | esculpe rosto, olhos, sobrancelha, barba | `heroi.blend` |
| `pano.py` | corta e simula cada roupa sobre o corpo | `p_<peça>.blend` |
| peças próprias (`soro.py`, `ferro.py`...) | o que é duro: armas, mochila, capacete | chamadas pelo `duro.py` |
| `duro.py` | junta tudo: costura, cinto, botas, cabelo, detalhes | `pronto.blend` (malha densa) |
| `tintas.py` | receita de cada material: aspereza, metal, sujeira | usada na foto e na textura |
| `leve.py` | versão do jogo: reduz, põe pesos, grava textura | `<id>.glb`, `<id>_armas.glb` e as duas pinturas |

- `./gerar.sh` refaz do corpo ao `pronto.blend`. `./gerar.sh calca jaleco` também simula essas roupas de novo.
- Depois: `blender -b pronto.blend -P leve.py`. Com `-- semtextura` sai rápido, mas só serve para olhar a forma: as cores embaralham.
- O corpo base são os manequins CC0 da Blender Studio. O masculino e o feminino têm **a mesma malha**, então dá para misturar os dois ponto a ponto e aproveitar os pesos pelo número do ponto.

## Medidas e lados

- No Blender a frente é **−Y** e **+X é a esquerda da pessoa** (`.L`). O modelo gira meia volta ao sair, e +X vira o lado `e` do jogo.
- Ângulos das fotos: 0 frente, 90 lado esquerdo dela, −60 direito, 180 costas.
- Escala da saída: 0,93 (`ESCALA` em `oficina/jogo.py`).
- Hoje cada lutador tem 60 a 71 mil triângulos com as armas. A 009 pede no máximo 32 mil. O peso real de cada um sai em `python3 -I ferramentas/contar_triangulos.py`.

## Fotos para conferir

- Rápida, para a forma: `blender -b X.blend -P aprendizado/scripts/foto.py -- saida.png 460 860 0,0,.98 2.1 0,35,145`
- Bonita, com pintura: `oficina/foto.sh /caminho/x.blend saida.png largura altura x,y,z alcance angulos [amostras]` (10 a 20 s).
- Montar e fotografar corpo e rosto: `aprendizado/scripts/monta.sh <id> [angulos do corpo] [angulos do rosto]`.
- Olhar **sempre** de frente, dos dois lados e de costas, mais o rosto de perto. Muito defeito só aparece em um ângulo.
- Conferir também dentro do jogo. A luz é outra e estoura as cores claras.

## Corpo e rosto

- Músculo inflado e trapézio com calombo: baixar o relevo e suavizar. Exagero vem da proporção, não do músculo.
- Rosto: seguir as medidas do desenho. Erros que já aconteceram: olho afundado, nariz achatado, olho arregalado, maçã do rosto saltada, ruga com cara de risco de caneta (o certo é sombra larga e suave com uma linha fraca).
- Olhos próprios, em vez dos do manequim, que saem do lugar.
- Pálpebra um pouco pesada e sombra em volta do olho dão personalidade.
- Não abrir a boca à força: a malha original fechada é boa.
- Cabelo: massa cheia por baixo e mechas grossas em andares por cima (`oficina/mecha.py`). Mecha fina e solta parece defeito. Deixar folga para não entrar no olho.
- Barba com mecha curta e redonda parece pinha: usar mechas compridas, finas, com sulcos.

## Roupa

- A simulação boa fica guardada em `p_*.blend`. **Não simular de novo sem precisar**: o caimento muda e estraga o que já encaixava.
- Colisor leve, sem o pano colidir com ele mesmo e com poucos quadros. Sem isso, um manto passou de 6 minutos.
- Corte de roupa: dividir as arestas exatamente na curva (`recorta`). Apagar pontos inteiros deixa a beira serrilhada.
- Manto e saia rasgam na axila se pegarem pontos do braço: limitar pelo tronco.
- Alça, cinto e bandoleira calculados com o corpo inteiro **dão a volta nos braços**. Usar a árvore só do tronco.
- Peça que afunda na roupa: usar `por_cima()`, com raio de fora para dentro.
- Bota ou joelheira com marca de dedo: casco convexo e malha refeita por cima.
- A pele embaixo da roupa deve ser apagada (`pele_leve`, `tira_pele`), mas com cuidado perto da borda: pele de menos abre buraco, pele demais atravessa o pano.
- Raio que não acerta nada devolve `None`: cair para o ponto mais perto (`find_nearest`).

## Pesos (qual osso puxa cada ponto)

- Peça recortada do manequim **traz os pesos antigos**. Zerar antes de pôr os novos.
- Peso automático do Blender falhou no corpo inteiro. Copiar dos vizinhos do corpo esculpido funciona (`Corpo.perto`).
- Faixa, corda, cinto e calça: tirar os ossos do braço (`sem_braco`), senão saem lascas compridas atrás da mão.
- Calça: o peso da virilha vai no quadril, senão estica uma mancha entre as pernas.
- Pele e pano perto da cava têm que usar **a mesma conta** (`na_cava`), senão um atravessa o outro com o braço para cima.
- Pontos da perna esquerda não podem ter peso da direita.
- Trança, barba, tira e corrente: fila de ossos com gomos do mesmo tamanho. Gomo desigual estica ou encolhe.
- Polegar precisa de osso próprio.
- No fim, o script tem que dizer `SEM PESO 0`.

## Textura e cor

- A malha densa é gravada na leve: cor (`<id>_cor.png`) e relevo (`<id>_relevo.png`), 2048 x 2048.
- A cor de vértice `Dados` guarda: R metal, G aspereza, B aceso, A quanto a cor do jogador muda aquele ponto. Pele e olho ficam com 0, para a pele não mudar de cor em luta de iguais.
- O exportador usa a cor marcada **para render**, não a ativa (`render_color_index`). Sem isso o modelo sai sem cor de vértice e fica todo brilhante.
- Mancha na textura: gravar a peça em lote separado e aumentar a distância do raio.
- Gravar textura fica lento com muitos objetos: juntar em cerca de 8 lotes. O modelo é salvo antes, porque o Blender já caiu nessa hora.
- Cor lavada na foto: usar a visão `Standard`, não AgX.
- Risquinho escuro que não existe na malha é sombra falsa do Cycles, já tratada em `pintura.py`.
- Roupa clara estoura no jogo: ajustar o ganho em `GANHO`, em `corpo_ossos.gd`.
- **Importação da pintura:** copiar os `[params]` de `arte/texturas/lutadores/tinta_cor.png.import` (e `tinta_relevo`). No formato padrão cada lutador trava o jogo por 0,3 s. O teste `test_peso.gd` acusa.

## Armadilhas do Blender por script

| Problema | O que fazer |
|---|---|
| `leve.py` leva cerca de 2 minutos e morre no meio | rodar em segundo plano |
| Script não acha `tintas` | rodar de dentro da pasta do lutador |
| Objeto sai como `lamina.001` no glb | renomear o antigo antes de criar o novo |
| Arquivo gravado na pasta errada | `comum.py` define `P` como a oficina; cada script redefine `P` para a própria pasta |
| Função sobrescrita por outra de mesmo nome num `exec` | passar `dict(globals())` |
| Cor com 3 números em atributo de 4 | completar com 1 |
| Ler `v.normal` enquanto se escreve cor trava tudo | guardar as normais numa lista antes |
| `KeyError` de cor | a cor tem que ser criada antes da peça que usa |
| Aviso de HIP | é inofensivo |
| Textura marcada `valid=false` no `.import` | Blender gravou enquanto a Godot importava: apagar a linha, tocar no png e importar de novo |
