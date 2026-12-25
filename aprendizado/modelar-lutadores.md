# Modelar um lutador

Tudo é feito por script no Blender 5.2, sem abrir a janela. Cada lutador tem uma pasta em `arte/modelos/lutadores/<id>/`, e o que é comum fica em `arte/modelos/lutadores/oficina/`.
O melhor exemplo para copiar é o mais novo: `capoeirista/` ou `medica/`. Antes de tudo: [estilo.md](estilo.md).
**Desde a 014 há um passo a mais, o `cara.py`: a cabeça e a pintura são do estilo novo.** Ver a última parte desta página.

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
- Depois: `blender -b --factory-startup -P cara.py -- novo` (gera `novo.blend`, 45 s) e `blender -b novo.blend -P leve.py` (2 min). Com `-- semtextura` sai rápido, mas só serve para olhar a forma: as cores embaralham.
- O corpo base são os manequins CC0 da Blender Studio. O masculino e o feminino têm **a mesma malha**, então dá para misturar os dois ponto a ponto e aproveitar os pesos pelo número do ponto.

## Medidas e lados

- No Blender a frente é **−Y** e **+X é a esquerda da pessoa** (`.L`). O modelo gira meia volta ao sair, e +X vira o lado `e` do jogo.
- Ângulos das fotos: 0 frente, 90 lado esquerdo dela, −60 direito, 180 costas.
- Escala da saída: 0,93 (`ESCALA` em `oficina/jogo.py`).
- **Limite: 32 mil triângulos por lutador, com as armas; armas até 4 mil.** `test_peso.gd` acusa quem passar. O peso de cada um sai em `python3 -I ferramentas/contar_triangulos.py`.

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

## Menos triângulos sem ninguém notar (009)

Os doze foram de 60 a 71 mil para menos de 32 mil. Quem faz é `enxuga()`, em `oficina/jogo.py`; `malhas(..., total=)` já chama. Ordem que funcionou:

1. **Juntar todas as peças e tirar a face presa entre camadas**, que nenhum raio de 6 cm alcança. Rende só de 1 a 3%, mas é de graça.
2. **Reduzir tudo junto, não peça por peça.** O Blender escolhe sozinho onde sobra detalhe.
3. **Não mexer em rosto, olho, sobrancelha, máscara e armas.** O rosto é o que o jogador reconhece. Arma pequena cortada junto com o corpo virava 300 triângulos.
4. A pintura e o relevo são gravados de novo a partir do `pronto.blend`, e devolvem o detalhe que saiu da malha.

- O `total` de cada `leve.py` é o do corpo **sem** as armas que ficam em outro arquivo. Se passar, diminuir o `total` ou o tamanho da arma no `ALVO`.
- **Ponto perdido:** reduzir deixa vértice sem face, e a caixa da arma fica com 20 m e a origem errada. Apagar vértice solto (já está em `enxuga`; há teste).
- **Pele furando o pano na cava:** depois de reduzir, cada ponto muda de lugar e o peso antigo não serve mais. Na Tinta os pesos são calculados de novo no lugar novo, com média em volta do ponto (`macio`). Só mudar o peso não estraga a pintura já gravada: dá para usar `-- semtextura`, desde que as posições e o mapa da pintura saiam iguais.
- O que muda quando se olha de muito perto: aba de chapéu, capuz e peças redondas ficam um pouco mais retas.
- Conferir com fotos do corpo, costas, rosto e 5 poses, antes e depois: `fotografar.gd` e `lado_a_lado.py` ([ferramentas.md](ferramentas.md)). Buraco só aparece nas poses de braço aberto.
- Voltar um modelo antigo: `arte/modelos/guardados/LEIA-ME.md`.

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

## Escultura por volume, para bicho, osso e pedra (013)

- `oficina/massa.py`: formas simples (`capsula`, `ovo`) fundidas com `funde` e furadas com `fura`; `massa()` devolve a malha. Usa o `openvdb` que já vem no Blender. Bom para crânio, chifre e corpo de fera, onde o manequim não serve.
- Pelo: tufos **finos e compridos**, em camadas. Tufo largo parece escama. Alisar o pelo antes de reduzir, senão a redução come as pontas.
- `aceso` só brilha em peça que tem malha própria.
- `L.malhas(..., total=...)` precisa sempre de `rosto=`.

## Estilo de personagem de jogo: cabeça, planos e pintura (014)

Os catorze modelos foram refeitos porque caíam "no vale da estranheza": proporção de gente, pele com ruído de foto e rosto pequeno de manequim. O que resolveu, por ordem de efeito:

1. **Cabeça maior e desenhada por medidas** (`oficina/cabeca.py`): olho, nariz, queixo, maçã do rosto e boca são números no `cara.py` de cada um. Cada rosto tem que sair diferente já sem cabelo e sem cor.
2. **Cabelo em blocos** (`oficina/blocos.py`): uma casca por baixo e 10 a 20 placas grandes por cima, com luz pintada. Fio fino nunca.
3. **Planos largos** (`oficina/estilo.py`): alisa a ruga miúda do pano e quebra a forma em planos, com quina marcada.
4. **Pintura sem ruído** (`oficina/pincel.py`): cor limpa, luz de cima, sombra colorida nas covas, fio claro nas quinas. Nada de poro, mancha e trama.
5. **Mão, antebraço e pé maiores, cintura mais fina** (`oficina/proporcao.py`), na malha e nos ossos ao mesmo tempo, na saída.
6. **No jogo**, shader próprio (`pintado.gdshader`) e contorno fino só no lutador. Ganho igual para todos (1,1).

Quem usa máscara ou é bicho (Sombra, fera) entra com `sem_cabeca=True`: só planos e pintura.

### Emendar a cabeça nova no corpo

O pescoço foi o que deu mais trabalho. Costurar os dois contornos, esticar tubo e só encostar uma malha na outra deixam degrau ou dobra. Funcionou `Cabeca.poe()`:

- fundir em volume (remesh por voxel de 2,6 mm) o toco do pescoço antigo com o pé do pescoço novo, alisar só perto da junta e usar isso como remendo;
- **medir o meio do pescoço pela nuca.** Pela frente, o queixo entra na conta e o centro sai até 4 cm errado;
- **remesh por voxel só vale com a malha fechada.** Um buraco que o Blender não tapou faz o volume inteiro sumir, sem erro. Tirar aresta com três faces e fechar em leque o que sobrar;
- cortar a malha com plano (`bisect_plane`), não apagando ponto: beira reta tapa, beira em dente dobra;
- pintar cada parte de uma cor (corpo, remendo, cabeça) mostra em uma foto o que a cor de pele esconde;
- `pescoco=` alto demais traz o ombro da cabeça nova junto; baixo demais corta o trapézio de quem é forte.

Conferir sem cabelo, de costas, de lado, a 30 graus e de cima.

## Coisas da Motoqueira (016)

- `torno` tampa as duas pontas: roda, aro e pneu precisam de um anel sem tampa (`anelado`, em `motoqueira/moto.py`).
- `placa` com chanfro 0 dá erro de modificador; usar `loft`.
- Fila de ossos com elos de menos de 2 cm entre si se amontoa quando balança. Três pontos bastam para uma ponta de corrente.
- Cada fila que balança tem um começo de nome só dela em `PANOS`: `corrente_` já prende no peito, a do braço virou `elo_`.

## Do Vocalista (018)

- Cava cortada no casaco pode quebrar o pano em ilhas: cortar com oval e ficar só com o maior pedaço (`so_maior`).
- A aba do casaco se mede na própria barra (`cintura(...)`), e uma tira com tachas esconde a costura.
- Fenda atrás da saia deixa um fiapo de pontos que desce até o chão no meio das pernas. O sinal é `SAIA gomos` com dois números bem maiores. `leve.py` apaga o que está a menos de 7,5 cm do eixo do corpo.
- Tatuagem fina só sai nítida se a malha dali for subdividida antes de pintar (`antes=aperta_malha`).
- Barba em bico: poucas mechas próprias. Casca em volta do queixo sobe pela boca.
- Raio que acerta pano com grossura pega a parede de dentro: dar folga de 1,5 cm para o que fica por fora.
- `corpo.py`: mudar `VOLTA` de fora exige mudar também `_grade.__defaults__`, senão o Blender fecha sozinho.

## Rosto e pintura a partir de desenho (021)

O caminho que deu certo depois de a 014 ser recusada. Cabeça feita por medidas nunca chegou perto.

1. **Retrato reto, de frente e de perfil**, da mesma pessoa do conceito: cabelo para trás, olhos, orelhas e queixo à mostra, luz lisa, fundo cinza.
2. **Forma primeiro** (`oficina/projeta.py`): marcar uns 50 pontos iguais no modelo e no desenho e puxar a malha com uma superfície lisa. Conferir o perfil: testa e sobrancelha recuadas fazem o nariz parecer enorme.
3. **Depois a pintura**, projetada de frente e de lado. A borda da pálpebra e a íris caem no globo pela mesma projeção, então nunca desencontram.
4. Tudo que é do desenho de frente (olho, sobrancelha, cicatriz, narina) se apaga do de perfil, senão aparece um segundo olho na têmpora. O contorno preto da asa do nariz também sai: ele escorre pela lateral.
5. **Corpo e roupa**: `reta.py` fotografa o modelo reto em metades (frente, costas, lados), a pintura é feita por cima da foto sem mudar o enquadramento e `pinta_foto.py` devolve. Frente e costas primeiro; os lados se fotografam já com elas.
6. Sempre misturar a pintura com a foto a 50% antes de usar: uma em oito veio com a mão fora do lugar. Perna e bota de um lado servem para o outro, espelhadas.
7. Luz do jogo macia (`pintura.gdshader`): a pintura já tem luz. A chapada da 014 cobria o detalhe com manchas.
8. 32 mil triângulos bastam. O que faltava era pintura, não malha.

**Cota**: o Antigravity deu umas 15 imagens e parou por 4 dias e meio. Um lutador gasta dez (dois retratos e oito fotos): juntar tudo antes de pedir.

**Para os outros lutadores**: a ficha de cada rosto fica em `specs/021-pintura-a-mao/faces.md` e se escreve antes do desenho. `reta.py` mede o lutador e grava `quadro.json` junto das fotos; `pinta_foto.py` lê dali (sem o arquivo vale o da Tinta). Base: `pronto.blend`, menos Motoqueira e Vocalista, que só têm cabeça no `novo.blend`. Frente e perfil num pedido só economiza cota. As fotos dos 16 levam uns 5 minutos.

### Sem cota e sem marcar ponto: o caminho automático (Arsenal, 25/12/2026)

O gerador de imagens roda neste PC (`~/gerador_de_imagens`, FLUX.2 klein 4B, licença livre): 22 s por retrato, 35 s editando uma foto, até 3 GB da placa. Nunca junto com o Blender na placa: falta memória e um dos dois cai.

0. **Primeiro a atitude, depois a forma.** Retrato neutro, reto e sem cabelo, tipo foto de documento, foi recusado: fica genérico. `oficina/atitude.py` parte da foto do nosso modelo (roupa e cabelo certos), troca só o rosto e pede uma expressão forte, sobrancelhas diferentes e cabeça inclinada. Mostrar esse para aprovar; a frente limpa para modelar sai dele e guarda a expressão. Palavras como "scar" viram o mesmo X em todo mundo: dar cicatriz a poucos. Mulher forte ou idosa vira homem se o pedido não disser cílios, batom e queixo fino.
1. `oficina/atitude.py pasta ids modelar` escreve os pedidos de frente limpa e perfil, com o que tem de continuar igual em cada rosto. **Não dar o rosto de outro lutador como referência de estilo**: ele copia os traços, até as cicatrizes. Só texto, ou o conceito do próprio.
2. Perfil: pedir a partir do retrato ("exact 90 degree side profile facing left, only one eye visible"); duas sementes, escolher a que não mostra o outro olho.
3. `cabeca_reta.py` fotografa a cabeça, `casa_rosto.py` acha 468 pontos nos dois e alinha, `rosto_desenhado.py` puxa a malha e pinta. Um minuto no total.
4. `reta.py` fotografa o corpo, `desenha.py` pinta por cima, `veste_foto.py` aproveita **só o detalhe fino e mantém a cor do modelo**: o gerador troca as cores e às vezes a peça.
5. Pasta com `desenho/f_cima.png` faz o `jogo.py` gravar a cor em 4096 com a pintura. Pôr o nome em `PINTADOS_A_MAO`.

6. **Conferir a largura do rosto contra o conceito, não contra a frente limpa.** O gerador sempre devolve a frente mais larga e curta, e o crânio do modelo também é largo: a bochecha sobra e o rosto vira triângulo (Maldita, recusada por isso). Medir comprimento (raiz do cabelo ao queixo) dividido pela largura na maçã: a arte dela dá 1,43 e o modelo dava 1,24. `forma.json` na pasta de trabalho corrige: `cranio` estreita a cabeça, `largura` por altura estreita em cima e alarga mandíbula e queixo, `macas` murcha a bochecha, `pescoco` engrossa. Pescoço fino também faz o rosto parecer triângulo.
   **Nem triângulo nem caixa.** Alargar mandíbula e queixo para fugir do triângulo deixou a Maldita quadradona (recusada também). Olhando a Silver (Deadlock) e a Vi (LoL), só como proporção: o ponto mais largo é a maçã, alta; dali a lateral desce quase reta e inclinada; o canto da mandíbula fica na altura da boca; o queixo é pequeno e reto embaixo. Na boca o rosto tem uns 3/4 da largura da maçã. `largura` dela: 0,91 na maçã, 0,84 na boca, 0,91 no queixo.
   `mandibula` (linha do osso vista de lado, em pixels) levanta a borda e afunda a carne logo abaixo: sem isso a bochecha escorre para o pescoço. `olhos` e `boca` aumentam ou encolhem cada um; não encolher boca que tem sorriso de deboche.
   **Olhar a forma sem pintura.** A bochecha da Maldita ficou "estranha" e na foto pintada não dava para ver por quê: só cinza, com luz de lado (`oficina/barro.py`), apareceram vincos deitados e covinhas. Duas causas no `rosto_desenhado.py`: a diferença do perfil, linha por linha, era levada até a bochecha (agora só a parte suave vai), e cada um dos 468 pontos puxava a pele um pouco diferente (agora `bochecha` alisa fora de olho, nariz, boca e queixo). Depois disso `maca` levanta 1,6 mm no osso, afunda 1,6 mm embaixo e pinta a sombra quente ali: bochecha lisa e sem sombra parece inchada.
   Mostrar o rosto ao usuário ANTES de pintar e gravar a versão do jogo: são 10 minutos jogados fora se ele recusar.
7. Cabelo: tubo reduzido vira tira dura. Fazer a lista de mechas uma vez e gerar dela o cheio (sulcos, vai para a textura) e o leve pronto (`maldita/juba.py`, `troca_malha` no `jogo.py`). Panos largos na frente, camada de fora curta e pontuda, raiz escura.
8. Sobrancelha de malha sai: a pintada segue a expressão. `afasta` no `jogo.py` impede a pele de furar alça e faixa.
9. Cabelo claro sai lilás no jogo: `tinta.pintar` escurece fresta com roxo e cabelo de mechas é só fresta. `tinta.FRESTA["cabelo"]` troca por sombra quente (Maldita). Cabelo que já vem pintado mecha por mecha não recebe a pintura da roupa (`medido` no `leve.py` dela).
10. Blusa e alça: `tira_avesso` apaga a camada de dentro (na versão leve ela briga com a de fora), `por_cima` levanta o pano acima da pele já reduzida, e a alça usa o MESMO peso da pele de baixo, senão fura ao levantar o braço. Em pé parece certo; conferir na pose de guarda.
11. O que está na frente do corpo (corrente, colar) sai desenhado na pele pela pintura das fotos e aparece duas vezes: zerar a pintura naquela faixa.

Tropeços: o fundo do perfil vaza no queixo (o meio do rosto sempre vem da frente); corte seco de altura vira linha reta na queixada; limpar traço escuro não pode pegar a ponta da sobrancelha; testa que avança fura faixa e chapéu.

**Cacho e mola não se reduzem**: viram papel amassado. Fazer um canudo torcido de 5 lados no mesmo caminho e gravar nele o cacho detalhado (`cachos` em `arsenal_v2/leve.py`).

**Antes de criar arquivo na oficina, ver se o nome já existe.** `desenho.py` já era de outra coisa e foi sobrescrito (voltou pelo git).

### Rosto de gente velha, barba e cabelo preso (Invocadora, DJ e Ronin, 25/12/2026)

- **Medir a largura na arte antes de mexer:** `oficina/medida_da_arte.py` compara o retrato aprovado com o desenho de frente, altura por altura. O desenho de frente sai sempre mais largo embaixo que o retrato (até 13%). A razão vai direto em `largura` do `forma.json`. Com isso o formato saiu certo na primeira.
- A linha da mandíbula sai sozinha do perfil quando `mandibula` não está no `forma.json`.
- Chaves novas do `forma.json`: `ruga` (0 a 1: tira mancha larga da bochecha e guarda a ruga fina), `lisa` (voltas de alisar o rosto quase todo), `vao` (força da covinha debaixo da maçã; 1 deixa buraco em rosto magro, usar 0,3 a 0,5), `clara` (sobrancelha branca, que antes sumia como se fosse brilho), `testa` ([linha do cabelo, onde a pintura já vale] em px, para pintura que sobe até o cabelo), `cavanhaque`, `pescoco_limpo` (tira barba velha pintada).
- **Pintura de guerra no perfil atrapalha:** pedir o perfil de rosto limpo. A faixa vem só da frente.
- **Cabelo preso ou em cacho:** `oficina/penteado.py` + `cabelo_novo.py` de cada um. `leque` reparte as mechas em volta do nó; repartir pelo ângulo da testa deixa buraco no alto. A largura da mecha acompanha o vão até a vizinha. A raiz começa fina e dentro da pele, senão parece telha cortada. `couro` pinta a sombra do cabelo na pele.
- **Raio que procura a pele precisa de limite:** sem distância máxima ele passa do centro e acha o outro lado do crânio, e de longe ele para no ombro. Os dois casos viram mecha em lugar absurdo.
- Conferir a nuca: no jogo a câmera fica atrás.
- **Primeira versão da Invocadora e do Ronin recusada ("rosto feio, principalmente a barba", 25/12):** o desenho de frente tinha perdido a raiva da arte (sobrancelha fina, traço claro) e a luz lavou o resto. Pedir a frente com o traço grosso e a expressão escritos ("same bold comic line art with thick dark ink lines", sobrancelha grossa, olhar bravo) e **comparar a expressão com a arte antes de modelar**.
- `plana` no `forma.json` (0,30): tira a sombra larga que vem pintada no desenho e deixa só o traço. Sem isso o lado escuro vira mancha preta na bochecha. Olho, sobrancelha, cicatriz branca e pintura azul ficam com a cor do desenho. `forca` (0,45) escurece o traço, `olho` (1,12) acende o olho, `lado_liso` (0,9) tira os riscos do perfil, que viram rachadura na têmpora.
- **Barba:** mechas finas e iguais parecem macarrão. Funciona: bigode grosso que faz a curva por fora da boca, barba em duas camadas que nasce no lábio e fecha no cordão, ponta depois dele (`ronin/cabelo_novo.py`). Sobrancelha grossa ganha malha (`penteado.sobrancelhas`).
- Cabelo preso tem que chegar perto do fim da sobrancelha; linha recuada deixa a têmpora pelada.
- **Objeto que parece outro, quebrado, tem que sair:** a corneta rosa do DJ lia como boné bugado, e na arte já era boné. Boné: aba que anda para a frente sem abrir em leque, costura entre os gomos, sem fita na base (com fita vira chapéu).

### Vestir vários de uma vez e o que quebra na versão leve (25/12/2026)

- **Vários juntos:** fotografar os três ao mesmo tempo, mandar os 24 pedidos numa carga só do gerador e gravar os três ao mesmo tempo. Deu 27 minutos para três, contra 11 a 15 cada um. Antes de gastar isso, rodar `leve.py -- semtextura` (1 minuto) para conferir triângulos e pesos.
- **Manga larga:** a pele tapada pela roupa é apagada, e com o braço no alto aparece um buraco no cotovelo (Ronin). A cobertura do pano vale só até perto do ombro (`abs(c.x)<.20`), e o braço entra em `rosto=` do `L.malhas`, senão o `enxuga` apaga de novo.
- **Cabelo e pele:** só apagar a pele debaixo do cabelo atrás da testa (`c.y>-.06`). Fio solto na frente apagava pedaço de têmpora. Cabelo de cachos separados não esconde pele: não entra na cobertura.
- **Gola e camisa justa:** `tira_avesso`, tamanho garantido em `inteiros` e `por_cima` no fim. Sem isso a pele fura o pano.
- **Peça presa no cabelo ou na barba** (argola, cordão) precisa de grupo próprio: `troca_malha` apaga o que estiver junto.
- `penteado.nao_repinta()` protege o cabelo já pintado; `penteado.leve(..., na=, nl=, raiz=)` controla o tamanho; `penteado.petalas` faz o cacho leve em gota (16 triângulos): o tubo reduzido virava pipoca quadrada.
- **Furo que continua depois de tirar as coberturas** já está no corpo denso (`desenho.blend`): contar arestas com uma face só na região. `tapa_furo(corpo, onde)` no `leve.py` fecha com a cor da beira. O corpo dos outros feitos do mesmo manequim pode ter o mesmo furo na dobra do cotovelo.
