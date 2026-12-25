# Criar um mapa

Cada mapa é um script em `arte/modelos/mapas/<nome>.py`, feito com `oficina.py`. O mesmo comando cria o **desenho e a parede das regras**, para ninguém bater no que não vê.

- Gerar, importar e fotografar: `aprendizado/scripts/mapa.sh <nome>`
- O script escreve o modelo, as tintas, `dados/mapas/<nome>.tres` e `jogo/visao/mapas/<nome>.tscn`. Não editar esses à mão.
- Medidas do jogo: x para a direita, y para cima, z para trás, em metros.
- Mapa novo entra em `Mapas.ORDEM` (`jogo/telas/mapas.gd`) e precisa de foto para o cartão (`ver_mapa.gd` com dois pontos no fim). Depois da primeira importação, no `.import` da foto: `compress/mode=2`, `high_quality=true`, `mipmaps/generate=true`.

## Tamanhos que importam

| Coisa | Medida |
|---|---|
| Corpo | raio 0,5 m, altura 1,8 m |
| Pulo / pulo duplo | 2,07 m / 4,1 m |
| Dash | 4,7 m |
| Degrau que se sobe andando | 0,45 m |
| Velocidade comum | 8 m por segundo |

## O que deu certo

- Bastante coisa se mexendo: roda-gigante, carrossel, guindaste, telão, chuva, pétalas. Peça móvel usa `m.no = "movel%d"`, no bloco de mesmo número.
- Lugares de começo longe uns dos outros e justos. Conferir com `ferramentas/torneio_grupo.sh`: cada canto deve vencer perto de 25%.
- Quem cai no vão perde um pouco de vida e volta. Meta: menos de 1 queda por minuto para cada lutador.
- Mapa recusado: trem em movimento.

## Peso (009)

- **Limite: 25 mil triângulos por mapa**, conferido em `test_peso.gd`.
- `m.grava(limpa=True)` tira toda face que nenhum lugar da arena enxerga. `m.leve = True` põe menos lados em poste, cano e corda fina e nas letras pequenas.
- O chão e as paredes das regras não mudam: `dados/mapas/*.tres` tem que sair igual. Conferir com `git status`.
- **`tubo` e `rolo` são desenhados com as faces viradas para dentro.** Fica bonito assim e foi aprovado. Mas a primeira limpeza achou que eram invisíveis e apagou a montanha-russa: face de costas para o olho não conta como tampa.
- Pano de dois lados: `m.validate()` apagava um deles.
- Rolo grosso (raio acima de 0,4 m) precisa de todos os lados, senão abre fenda.
- Comparar de **40 lugares** por mapa (`fotografar.gd` com `volta`). Uma foto só não mostrou o que sumiu. As nuvens andam e mudam a conta: olhar as piores fotos, não só o número.

- **Elevador** é um bloco com `balanca` para cima e a base sempre dentro do piso (6 m de altura): ninguém entra embaixo, sem regra nova.
- **Corpo curvo** (serpente): caixas de uns 0,9 m seguindo a curva, com 2 m livres embaixo do meio.
- **Escultura**: `rolo` com raio (de lado, de alto) faz corpo de bicho; pintas e escamas são discos chapados por cima. Máscaras e penas dão cor à parede quase sem peso.
- Chão, parede e teto de uma cor só cansados, e a cor forte só nas peças: o lugar fica alegre e o lutador continua fácil de ver.

- **Vão sem medo** (lago do navio): placa que gira e bicho que sobe e desce servem de ponte; deu 0,5 queda por minuto, sem afastar os bots.
- **Bicho grande que carrega gente** (baleia): bloco com `balanca`, e o desenho dele no `movel` de mesmo número. O jato em bolas ficou melhor do que em cone.
- Rastro de esteira, pegadas e montinhos quebram o vazio de um chão liso e custam quase nada.
- **Beco corredor** (laje): até 4 m de largura, com beirada pintada de claro para ver de longe onde o chão acaba. Onde dois becos se juntam fica largo demais para um pulo: pôr uma laje fina na boca de um deles.
- **Pipa gigante**: bloco de 50 cm com o topo 30 cm acima do piso. Sobe-se nela andando, e ela leva 16 m sem derrubar ninguém.
- **Elevador de obra**: base a 2,1 m passa por cima de quem está no piso; topo na altura dos dois telhados vira ponte.
- **Morro de casas** em volta: caixas de cor chapada, janelas só nas paredes que olham para a luta, e altura que cresce para um lado e desce para o outro. 170 casas custam uns 9 mil triângulos.

- **Buraco redondo** (lago da estufa): quatro lajes em volta de um quadrado e 16 blocos virados que fecham os cantos. O desenho do piso é uma folha só, senão pisca.
- **Carrossel de folhas** (vitórias-régias): bloco com `orbita` e `pivo`, topo 12 cm abaixo do piso. Sobe e desce andando, 24 s a volta, e deu 0,3 queda por minuto no duelo.
- **Flor que fecha a passarela**: bloco alto com `balanca` para cima. Embaixo é degrau, em cima é ponte.
- **Folha bonita e barata**: vinco no meio, um lado claro e outro escuro, 2 ou 3 partes. Dos dois lados, com os pontos repetidos (`dupla`).
- **Planta com dentes**: a boca de baixo e a de cima em dois blocos escondidos com o mesmo ritmo; só a de cima tem balanço para o alto.
- Letra de placa: guardar só a frente (`letras`). Uma placa custava 800 triângulos.
- Sombra das vigas no piso dá vida ao chão de graça.

## O que deu errado

- **Fotografar antes de importar**: a foto saiu com o modelo velho e as tintas novas, tudo trocado. Depois de rodar o Blender, sempre importar (`mapa.sh` já faz).
- **Face dos dois lados com os mesmos pontos**: o Blender apaga uma delas e a que fica pode ser a errada (frente da barraca sumida). Desenhar só o lado que se vê.
- **Poucas partidas enganam**: duelo deu 33 a 67 em 60 partidas e 49 a 51 em 300. Antes de mexer num canto, repetir com 300.

- **Parede alta e larga no meio** (leque de penas): dois bots pararam um de cada lado, sem achar a volta. Encostar na parede do fundo.

- **Bloco escondido embaixo do vão** (usado só para mexer um desenho): o golpe da Tinta que gruda no chão desceu 14 m até ele. Esconder sempre embaixo de piso, nunca do vão. O jogo de teclas ao acaso achou.
- Coisa redonda no telhado perto da borda também faz fresta, e o teste só olha o piso de baixo: deixar 1 m ou encostar.
- **Frestas:** entre um objeto e a borda, ou entre dois blocos, sobrava espaço menor que o corpo, e alguém ficava preso. Preencher com bloco invisível (`m.bloco`). `test_mapas_da_noite.gd` procura isso.
- **Vãos:** poder que anda, golpe no ar e bot distraído acabavam caindo. Poder que desloca tem que parar na beirada.
- **Rampa:** o corpo parecia no ar por arredondamento, porque `Vector3` guarda 32 bits e `float` guarda 64. Depois de pousar, usar `l.chao = l.posicao.y`.
- **Travas:** testar todos os blocos a cada passo ficou caro. Uma grade que só olha os vizinhos resolveu (99% dos quadros: de 17 para 12 ms).
- A oficina escreve o céu com `process_mode = 2` (aos poucos). Escrevia 1, e gerar um mapa de novo traria o problema de volta.
- Céu nunca no modo "quality": sozinho era o maior gasto da placa ([desempenho.md](desempenho.md)).
- Ruído, água e outros sons de fundo são gerados em `ferramentas/gerar_ambiente.py`.
- Vão estreito entre uma coisa alta e a parede: quem corre não entra, mas quem **cai de cima** pousa nele e fica com meio corpo na parede (sai pulando). Encostar caixa e contêiner na parede, ou deixar mais de 1 m. No Barracão foi corrigido e tem teste; no Porto (contêineres do fundo) e no Drive-in ainda há alguns.
- **Barriga de coisa redonda ou telhadinho entre 1,08 m e 1,8 m do piso**: conta como teto mais baixo que a cabeça, e empurrava a pessoa para dentro do chão. A regra foi consertada (019), mas o corpo ainda atravessa o desenho: deixar abaixo de 1,08 m ou acima de 1,8 m.
- **Rampa mais íngreme que 1 por 3 encostada numa parede** prende quem corre contra ela. Fazer mais comprida.
- `m.onde` também desloca o `m.bloco`: voltar a zero antes de criar outro bloco escondido. As bocas das plantas foram parar no céu.
- Vaso grande perto da mureta: preencher atrás (`grande_vaso` já faz).
