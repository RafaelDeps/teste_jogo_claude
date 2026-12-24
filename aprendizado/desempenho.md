# Desempenho: barulho e engasgadas

Números completos em [medidas.md](../specs/009-otimizacao/medidas.md). Máquina: RTX 3050 6 GB, i5-13420H, 1080p, tela de 144 Hz.

## A regra mais importante

**Medir antes de mexer.** Quase todo palpite estava errado:

- O limite de 60 quadros sozinho quase não ajudava na luta: 59,7 para 52,4 W.
- O vilão era o **céu**, recalculado por inteiro a cada quadro sem ninguém usar. Junto com o limite: 21,4 W.
- Polígono quase não pesa: metade dos triângulos poupou 0,24 de 7,56 ms, e nada de energia. Menos polígono serve para arquivo menor e computador fraco.

## Causas de engasgada

| Causa | Quanto travava | Solução |
|---|---|---|
| Pintura no formato padrão, aberta pelo processador | 0,3 s por lutador | comprimida para a placa (modo 2, alta qualidade, mipmaps) |
| Ler tudo ao entrar na luta | 2,5 s | `Estoque` lê tudo ao abrir e segura na memória |
| A placa prepara cada desenho na primeira vez | até 7 s num computador novo | `Preparo` mostra tudo uma vez, atrás da tela de carregamento |
| Fabricar todos os efeitos no mesmo quadro | 0,1 s | um pouco por quadro |
| Desfazer a tela velha e montar a nova juntas | 0,05 s | `Troca` desfaz a velha depois |
| Montar de novo a luta do fundo no menu | 0,05 s | a mesma luta fica guardada |

- O preparo dos desenhos vale por computador e refaz quando o jogo ou o driver muda. Leva uns 47 s, e a barra ainda para por até 4 s de cada vez.
- Desenhar de novo cada poder antes de cada luta não mudou nada e custava 3 s: foi tirado.

## Código do desenho (entrega 2 da 009)

Medido com `medir_partes.gd` numa luta de 4: de 6,56 para 4,32 ms por quadro.

- **Pano e cabelo** eram o mais caro. Calcular uma vez o que é comum ao corpo inteiro e pular o empurrão das pernas para tira longe delas.
- **Painel da luta:** cada pedaço se desenha sozinho, só quando o valor dele muda. Antes tudo era desenhado de novo a cada quadro.
- **Poderes:** só o kit de quem está na luta é atualizado.
- **Ossos:** procurar por nome uma vez e guardar o número.
- Não rendeu: guardar contas da câmera (0,246 para 0,247 ms). Foi desfeito.
- Prova de que nada mudou: comparar a posição de todos os ossos e as fotos do painel, antes e depois.

## Medir

| Quero saber | Comando |
|---|---|
| Energia, temperatura, processador | `ferramentas/energia.gd` |
| Engasgadas do menu ao fim da luta | `ferramentas/passeio.gd` (`frio` = computador novo; `partida=N` = uma inteira) |
| Tempo de quadro ou de resposta | `ferramentas/medir_quadros.gd` |
| Quanto cada parte do nosso código custa | `ferramentas/medir_partes.gd` |
| Triângulos | `python3 -I ferramentas/contar_triangulos.py` |

- Sozinho na máquina, na tomada, com a janela na frente.
- **Temperatura engana:** depois de 45 minutos de uso ela sobe de novo, mesmo gastando menos. Comparar energia.
- Olhar o **pior quadro**, não a média: engasgada some na média.
- Computador novo: usar pastas provisórias para o guardado da placa (`passeio.gd -- frio` faz isso). Nunca apagar os de verdade.
- Tela de 144 Hz não divide certo por 60. Sobra uma diferença de até 7 ms que não dá para tirar.

## Ao criar coisa nova

- Pintura: copiar os parâmetros das da Tinta. Céu: modo incremental. `test_peso.gd` confere os dois.
- Processos em paralelo ajudam nos testes e torneios. Threads dentro do GDScript deixaram mais lento.
- Pedido de otimização: listar o que vai sumir **antes** de tirar.
- Confirmado pelo usuário jogando (24/12/2026): o barulho melhorou muito e as pinturas comprimidas não mudaram nada que ele percebesse.
