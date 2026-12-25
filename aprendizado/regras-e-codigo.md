# Regras, poderes, bot e código

## Como o jogo é dividido

- `jogo/regras` e `jogo/bot`: a luta em si. Não conhecem tela, som, teclado, relógio nem sorteio global. `test_pureza.gd` proíbe até `load(`.
- `jogo/visao`: só **lê** o estado e os `eventos` e desenha. Nunca muda a luta.
- `jogo/entrada`: transforma teclas em `Comando`. `jogo/telas`: menus.
- `dados/*.tres`: todo valor de equilíbrio. Número de balanceamento não fica no código.
- Mesma semente e mesmos comandos dão sempre a mesma luta. Isso permite torneio, partida gravada e repetir um bug.

## Contas que confundem

- A regra anda 60 passos por segundo. Tempos são em passos.
- Um estado começa com `passos_no_estado = 1`. O golpe acerta quando `passos > preparo` e acaba quando `passos > duracao`.
- Ordem de cada passo: guardar o comando, pausa de impacto, contar, decidir, mover, limitar na arena, poderes, efeitos, acertos, partida.
- A **pausa de impacto** congela tudo por alguns passos, inclusive o relógio. É a causa mais comum de teste que falha por poucos passos.
- Um golpe com vários projéteis usa a mesma `salva`, para contar como um só.
- `Evento` tem `quem` e `em`, e nem sempre os dois. Em dano de veneno, queda ou muro, quem sofre está em `quem` e `em` vale −1.

## Ao mexer nas regras

- Mudança que não devia afetar os outros: comparar o torneio de antes e depois, ou `test_partidas_gravadas.gd`. Tem que dar **idêntico**.
- Não gastar sorteio a mais quando o lutador ou o efeito não está na luta: muda todas as outras lutas.
- Valor novo no fim de um `enum`, para não mudar os números antigos.
- Estado novo tem que ser zerado no começo do round em `partida.gd`.
- Primeira ideia grande demais costuma afetar outro lutador. No parry do leque do Sombra, a regra geral mudou a Tinta; a certa valia só para o leque.
- **Parry e defesa (010)**: parry é ação própria (estado `APARANDO`): 15 passos valendo e 15 aberto se errar. Perguntar sempre por `aparando()`, nunca pelo estado: depois de um acerto o parry ainda vale por 15 passos com o lutador livre.
- Golpe comum na defesa não tira vida; habilidade tira 30%. Quem decide é a classe do golpe: `DadosPoder` é habilidade, `DadosGolpe` puro é comum.
- Ação nova no fim do `enum` quebra conta feita com o número dela. Usar `Comando.e_poder()`.
- Decidido pelo usuário: a barra de especial passa de um round para o outro, e quem derruba do mapa enche a barra.

## Bot

- Usa os mesmos comandos do jogador e vê a luta com atraso. A dificuldade muda só atraso, erro e repertório.
- Se o bot fácil defende melhor que o difícil, a defesa está saindo por sorte, e não por leitura.
- Poder novo precisa de peso alto o bastante para ser usado: contar os usos em 8 partidas.
- Para aparar tiro, somar o tempo de voo. Pela hora do lançamento, o bot aperta cedo e erra.
- Só vale aparar o que fere na chegada. O disco do DJ estoura depois, e o bot aparava à toa (`Vista.fere`).
- Em mapa com vão, dash, golpe no ar e especial precisam olhar onde vão cair.
- Escolha que vale para um combo inteiro tem que ser esquecida no golpe que abre o próximo. O bot guardava a meta e repetia o mesmo combo a luta toda; só contando os usos apareceu.
- Plano que aperta golpe com a pausa do combo aberta solta o golpe da pausa sem querer. Quem não sabe usar a pausa espera ela fechar (`BotCombos.fora_do_ritmo`).
- Preso num combo, o bot apertava golpe no escuro e o aperto guardado saía assim que ele se soltava, antes de ler a pausa.
- O bot só abria com o leve no ar: comando aéreo que começa no pesado nunca saía. Contar os sete comandos de cada lutador, não a média.
- Mudar o jeito de bater muda a distância da luta: com os combos o Sombra passou a usar menos a corrente, e o peso dela subiu.

## Combos (011)

- A lista de cada lutador (`DadosCombo`) vira uma árvore (`ArvoreCombos`). Regras, bot e a página COMBOS leem a mesma lista.
- Golpe próprio é `DadosAssinatura`, que também é `DadosPoder`. Lugar novo que pergunte "é um poder?" precisa decidir o que fazer com ele; as decisões estão em `specs/011-rhythm-combos/medidas.md`.
- Medir dano de combo com `muro_dano = 0`: a batida no muro conta como dano e engana a conta.

## GDScript e Godot

| Armadilha | O que fazer |
|---|---|
| Classe nova não é encontrada | `godot --headless --path . --import` |
| `class_name` repetido | nome único no projeto (a visão da arena virou `ArenaVisao`) |
| Lista sem tipo em campo com tipo dá erro e para o resto da função | `.assign()` |
| `SCRIPT ERROR` não derruba o jogo e passa despercebido | olhar a saída; `testar.sh` conta como falha |
| Em `extends SceneTree`, a cena não está pronta logo após `add_child` | `await process_frame` antes |
| `load()` lê do disco de novo se ninguém segura o recurso | o `Estoque` segura tudo |
| Câmera de uma ferramenta fica no lugar da do jogo | apagar a dela e chamar `make_current()` |
| Tamanho da janela errado em foto | usar o tamanho da imagem, não `root.size` |
| Campo repetido em classe filha de recurso | declarar só na mãe |
| `StringName` não ordena em ordem alfabética | ordenar como texto (`String(nome)`) |
| O padrão da engine não aceita A nem B do controle nos menus | `ui_accept` e `ui_cancel` estão escritos no `project.godot`; não tirar |
| "resources still in use at exit" em ferramenta | inofensivo |

GDScript com tipos e tabs. Comentário no código sem acento e só quando explica o porquê.

- Dano que não vem de golpe (parede, caixa que atropela, fogo, veneno) precisa conferir `Partida.Fase.LUTANDO`: depois do nocaute ele zerava quem tinha vencido, e a pessoa ficava em pé com vida zero. `Arena._ferir` faz isso.
