# Poses, tecido, efeitos, câmera e telas

## Como o corpo se mexe

- Não há animação gravada. `poses.gd` diz onde ficam mãos, pés, tronco e cabeça, e `corpo_ossos.gd` calcula os ossos.
- As mesmas poses servem para todos: são convertidas para as medidas de cada corpo.
- Por golpe: `preparo`, uma pose por batida em `acerto` e, se precisar, `volta`, `momentos` e `corre`. Quem tem golpes comuns próprios entra em `Poses.DE_QUEM`.
- **A pose muda já no primeiro passo** do golpe. É isso que mantém a resposta abaixo de 50 ms.
- O golpe tem que encostar onde a regra diz. `test_golpe_bate_onde_a_regra_diz` confere, e chute curto demais se ajusta na pose.
- Medir a posição da mão ou da arma e corrigir pelo número. Acertar no olho demorou mais.
- Ver poses soltas: `aprendizado/scripts/ver_pose.sh saida.png <angulo> golpe:p golpe:0 DESCANSO`, com `QUEM=<id>`.

## Tecido, cabelo e corrente

- São tiras de ossos com conta própria (`pano_ossos.gd`), sempre a 60 passos por segundo: fica igual em qualquer taxa de quadros.
- A perna empurra o pano para fora. Perna mais grossa precisa de fator próprio.
- Vetor zero ao girar osso dá erro: tratar como "sem giro".

## Efeitos

- Energia no corpo: `cor_clarao` + `clarao` do material e a cor do contorno já bastam, sem mexer no texto do shader (mexer faz todo computador preparar os desenhos de novo). Clarão a 0,27: com 0,6 o corpo vira um boneco azul chapado.
- Luz que avisa regra liga e desliga no mesmo quadro, sem transição.
- Kit de cada lutador herda de `KitVisao`. Guardar **um jogo de peças para cada um dos 4 lugares** (`LUGARES`): com 2, a luta de 4 dava erro sem ninguém perceber.
- `limpar()` tem que tirar tudo. Marreta e partícula já sobraram de uma luta para a outra.
- Quem morre no mesmo passo em que solta o poder fica com `golpe_atual` nulo. Conferir antes de usar.
- Efeito novo usa o estoque de `efeitos_poder.gd`, em vez de nascer no meio da luta.
- Conferir a frente da peça: a ponta da lança é +Z e a frente do lutador é −Z.
- Cor em `MultiMesh` precisa de `srgb_to_linear()`, senão sai lavada.
- Face virada some ou fica preta: conferir o lado, ou usar `cull_disabled` quando for um plano.
- Nome de variável igual a uma função no shader dá "Redefinition": trocar o nome.

## Câmera

- Lutador saindo pelo topo ou encoberto: a câmera abre mais rápido, segue a altura e desvia para o lado de perto.
- Projetar na tela algo que está atrás da câmera dá "Invalid polygon data". Conferir antes de desenhar.
- Câmera lenta muda **duas coisas juntas**: `Engine.time_scale` e `Engine.physics_ticks_per_second`. As duas sempre voltam.

## Telas

- Desenho da tela no estilo de `estilo.gd`: tinta escura, amarelo, rosa, letra inclinada.
- Trocar de tela com `Troca.para()`; ir para a luta com `Carregando.ir()`. Trocar direto trava.
- Tela de carregamento só ao abrir e antes da luta, nunca entre menus.
- Conferir em 1080p sempre que entrar lutador, mapa ou botão novo.
- Linha de texto embaixo passa por cima dos botões dos poderes. Não basta caber na tela: o teste compara com o lugar do último botão.
- Tecla apertada numa tela não pode valer na próxima.
