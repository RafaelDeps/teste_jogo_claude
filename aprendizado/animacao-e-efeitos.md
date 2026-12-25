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
- Copiar o corpo de um lutador (eco da sombra): `pele.skeleton = NodePath("..")` precisa ser posto à mão, senão a cópia fica parada em pé.
- `MeshInstance3D` criado fora da árvore vira nó órfão no teste. Criar em `vestir()`.
- Clarão grande tapa o golpe. Olhar a foto e conferir se os dois corpos aparecem.
- Nome de variável igual a uma função no shader dá "Redefinition": trocar o nome.

## Câmera

- Lutador saindo pelo topo ou encoberto: a câmera abre mais rápido, segue a altura e desvia para o lado de perto.
- Projetar na tela algo que está atrás da câmera dá "Invalid polygon data". Conferir antes de desenhar.
- Câmera lenta muda **duas coisas juntas**: `Engine.time_scale` e `Engine.physics_ticks_per_second`. As duas sempre voltam.

## Golpes de combo (011)

- Peça que aparece no golpe herda de `DesenhoCombo`: quem não é pedida no quadro encolhe e some sozinha, então golpe cortado não deixa nada na tela.
- Malha pelo avesso fica escura e só com as faixas de sombra. O jorro d'água estava assim desde o começo e ninguém viu; apareceu comparando com a foto do lado certo.
- Malha com `Objetos.material()` só tem cor se a cor estiver nos vértices. Sem isso sai branca.
- `Objetos.peca()` cria um nó: usar com `guardar()`. Pegar só a malha dela deixa um nó solto a cada luta (GdUnit sai com código 101, "orphan", sem apontar falha).
- `const` com `class_name` de quem também usa a classe dá erro de dependência em círculo. `preload("res://...")` resolve.
- Aro e nuvem grandes tapam a luta. Aro: 3 a 5% do raio. Nuvem: até 0,42 de tamanho por baforada.
- Chave repetida num arquivo de poses derruba as poses **de todos**, e os corpos ficam parados. Conferir com `--check-only`.

## Telas

- Desenho da tela no estilo de `estilo.gd`: tinta escura, amarelo, rosa, letra inclinada.
- Trocar de tela com `Troca.para()`; ir para a luta com `Carregando.ir()`. Trocar direto trava.
- Tela de carregamento só ao abrir e antes da luta, nunca entre menus.
- Conferir em 1080p sempre que entrar lutador, mapa ou botão novo.
- Linha de texto embaixo passa por cima dos botões dos poderes. Não basta caber na tela: o teste compara com o lugar do último botão.
- Tecla apertada numa tela não pode valer na próxima.
- Página por cima da pausa (COMBOS): Esc, B e Start voltam para a pausa, com o foco no botão de onde ela saiu.
- O ensaio da cortina (`Preparo.ensaiar`) precisa mostrar todo golpe novo uma vez. Golpe curto: os dois lutadores juntos, longe um do outro, senão um corta o golpe do outro.

## Da Maldita (013)

- `Baforadas`: o miolo clareia sozinho. Cor quase preta vira cinza sujo; usar cor viva e escurecer no fim.
- Risco de garra visto pela câmera de trás é só um fio: inclinar o arco para ela (`ABRE` em `rasgo_visao.gd`). Largura negativa em rachaduras vira mancha.
- `Elos` (`efeitos/elos.gd`): corrente que segue uma curva, elo por elo.
- Fotografar com o inimigo longe **e** perto: garra que voa não aparece na foto de perto.

## Do Vocalista (018)

- Mão direita na frente pede `tronco.y` positivo; mão esquerda, negativo. Trocado, o ombro vai para trás e o golpe fica curto.
- Muita gente ao mesmo tempo: `MultiMesh` com poucos modelos (4 para 32 pessoas), a altura do pulo no shader e um número da sorte em `INSTANCE_CUSTOM`.
- Vulto escuro visto de longe vira mancha: a borda acesa precisa pegar metade do corpo.
- Sumir com pontos (`discard` por sorteio) dispensa transparência e não briga com a ordem de desenho.
- Arma que troca de lugar (costas, chão, mãos): um lugar pedido por quadro e uma passagem curta entre o antigo e o novo (`VocalistaVisao._segurar`). Fica tudo em uma função.
- Ícone que se cruza (forma de laço) não desenha e só avisa no registro. Conferir com `Geometry2D.triangulate_polygon`.
