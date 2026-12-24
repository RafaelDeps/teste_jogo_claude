# Tasks: Duelo na Arena

**Input**: Design documents from `/specs/001-duelo-arena/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: obrigatórios (Princípio II da constituição). Toda tarefa de teste é escrita antes, e o teste
MUST ser visto falhando pelo motivo certo antes da tarefa de código seguinte.

**Já pronto antes desta lista**: `project.godot`, `testar.sh`, `.gitignore`, GdUnit4 em `addons/`,
`docs/CREDITOS.md` e o protótipo da arena em `prototipos/arena`.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: pode ser feita ao mesmo tempo que as vizinhas marcadas (arquivos diferentes, sem dependência)
- **[USn]**: história da spec
- Campos citados como `Entidade.campo` seguem a definição de [data-model.md](data-model.md)

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: pastas, configuração e ferramentas de conferência

- [X] T001 Criar as pastas do plan.md (`jogo/`, `dados/`, `arte/`, `ferramentas/`, `testes/`) e configurar janela 1080p, interpolação da engine desligada e cena principal em project.godot
- [X] T002 Registrar no project.godot todas as ações de teclado, mouse e controle de contracts/controles.md
- [X] T003 [P] Criar ferramenta que abre uma cena, envia comandos roteirizados e salva capturas em ferramentas/capturar.gd
- [X] T004 [P] Criar ferramenta que mede o tempo de quadro de uma partida e informa mediana, 99% e pior caso, com modo de estresse que força os efeitos dos dois especiais na imagem, em ferramentas/medir_quadros.gd

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: esqueleto da simulação, de que todas as histórias dependem

**⚠️ CRITICAL**: nenhuma história começa antes desta fase

- [X] T005 [P] Teste que falha se `jogo/regras` ou `jogo/bot` usar nó, tela, som, controle, relógio ou sorteio global em testes/regras/test_pureza.gd
- [X] T006 [P] Teste do comando: tamanho de data-model.md `Comando.mover`, defesa segurada e ações apertadas em testes/regras/test_comando.gd
- [X] T007 Implementar o comando com data-model.md `Comando.mover` em jogo/regras/comando.gd
- [X] T008 [P] Teste de validação dos arquivos de equilíbrio conforme contracts/dados.md, incluindo o encaixe do combo de 4 e a exceção do lutador de treino, em testes/regras/test_dados.gd
- [X] T009 Criar os tipos `DadosGerais`, `DadosGolpe` (data-model.md `Golpe.preparo`, `Golpe.ativo`, `Golpe.recuperacao`, `Golpe.dano`, `Golpe.atordoamento`, `Golpe.arremesso`, `Golpe.empurrao`, `Golpe.raio`, `Golpe.avanco`), `DadosPoder` e `DadosLutador` (data-model.md "Dados do lutador") em jogo/regras/dados/
- [X] T010 Criar dados/geral.tres com a tabela "Valores gerais" de data-model.md
- [X] T011 Teste do contrato da luta: um passo por chamada, eventos trocados a cada passo, mesma semente com mesmo resumo em testes/regras/test_luta_contrato.gd
- [X] T012 Implementar o estado do lutador com data-model.md `Lutador.posicao`, `Lutador.vida`, `Lutador.especial`, `Lutador.estado` e `Lutador.recargas` em jogo/regras/lutador.gd
- [X] T013 Implementar `avancar`, `eventos` e `resumo` na ordem de passo de contracts/regras.md em jogo/regras/luta.gd e jogo/regras/evento.gd

**Checkpoint**: a simulação avança vazia, repete igual e passa no teste de pureza

---

## Phase 3: User Story 1 - Trocar porrada com um bot (Priority: P1) 🎯 MVP

**Goal**: luta completa contra um bot, com bonecos simples e sem poderes, que seja gostosa de jogar

**Independent Test**: jogar uma partida inteira e o usuário aprovar a sensação (SC-001)

### Regras: movimento

- [X] T014 [US1] Teste de corrida, aceleração, gravidade, pulo duplo e recuperação no chão em testes/regras/test_movimento.gd
- [X] T015 [US1] Implementar movimento e pulos com data-model.md `Lutador.pulos_restantes`, `Lutador.velocidade` e `Lutador.direcao` em jogo/regras/movimento.gd
- [X] T016 [US1] Teste do dash no chão e no ar, imunidade, cargas e recuperação em testes/regras/test_dash.gd
- [X] T017 [US1] Implementar o dash com data-model.md `Lutador.cargas_dash` em jogo/regras/movimento.gd
- [X] T018 [US1] Teste de limite da arena, separação dos corpos e retorno de quem é lançado alto demais em testes/regras/test_arena.gd
- [X] T019 [US1] Implementar muro, chão e separação com data-model.md `Lutador.posicao` em jogo/regras/arena.gd

### Regras: golpes

- [X] T020 [US1] Teste das fases do golpe, área de acerto, um acerto por batida e golpes simultâneos em testes/regras/test_golpes.gd
- [X] T021 [US1] Implementar execução e acerto com data-model.md `Lutador.golpe_atual`, `Lutador.ja_acertou` e `Golpe.alcance` em jogo/regras/combate.gd
- [X] T022 [P] [US1] Criar os seis golpes comuns da tabela de data-model.md em dados/golpes/ e o boneco com `treino` ligado em dados/lutadores/boneco.tres
- [X] T023 [US1] Teste do combo leve de 4, cancelamentos após acerto e comando guardado em testes/regras/test_combo.gd
- [X] T024 [US1] Implementar combo, data-model.md `Golpe.cancela_em` e `Lutador.comando_guardado` em jogo/regras/combate.gd
- [X] T025 [US1] Teste da pausa de impacto: tudo congela, relógio parado, comando guardado em testes/regras/test_pausa_impacto.gd
- [X] T026 [US1] Implementar data-model.md `Golpe.pausa_impacto` em jogo/regras/luta.gd
- [X] T027 [US1] Teste da defesa, da defesa perfeita e do atacante exposto em testes/regras/test_defesa.gd
- [X] T028 [US1] Implementar a defesa em jogo/regras/combate.gd
- [X] T029 [US1] Teste de arremesso, batida no muro uma vez por combo, quique e levantar imune em testes/regras/test_arremesso.gd
- [X] T030 [US1] Implementar o arremesso em jogo/regras/combate.gd e jogo/regras/arena.gd
- [X] T031 [US1] Teste da queda de dano por ação, e não por batida, e do limite de combo conferido entre ações em testes/regras/test_limite_combo.gd
- [X] T032 [US1] Implementar os limites com data-model.md `Lutador.combo_recebido` em jogo/regras/combate.gd

### Regras: partida e bot

- [X] T033 [US1] Teste de round, relógio, melhor de 3, empate, dois empates seguidos e revanche em testes/regras/test_partida.gd
- [X] T034 [US1] Implementar a partida conforme data-model.md "Round e Partida" em jogo/regras/partida.gd
- [X] T035 [P] [US1] Teste do bot: vê com atraso, respeita as regras, difere por dificuldade sem mudar vida ou dano em testes/bot/test_bot.gd
- [X] T036 [US1] Implementar o bot e as três dificuldades em jogo/bot/bot.gd, jogo/bot/dados_bot.gd e dados/bot/

### Entrada e câmera

- [X] T037 [P] [US1] Teste da conversão de teclado e controle em comando, relativa à câmera em testes/entrada/test_leitor.gd
- [X] T038 [US1] Implementar o leitor e o aviso de controle desconectado em jogo/entrada/leitor.gd
- [X] T039 [P] [US1] Teste das contas da câmera: os dois na tela, dentro do muro, giro máximo de 270 graus por segundo quando o inimigo passa por cima em testes/visao/test_camera.gd
- [X] T040 [US1] Implementar as contas em jogo/visao/camera_contas.gd e a câmera em jogo/visao/camera_luta.gd

### Luta crua na tela

- [X] T041 [US1] Criar a cena de luta crua, com chão e muro lisos, luz simples e reinício por tecla, direto contra o bot médio em jogo/telas/luta.tscn
- [X] T042 [US1] Criar o boneco simples, de cor chapada e um tom por lutador, e poses por código para cada estado e golpe, mudando já no primeiro passo, em jogo/visao/boneco.gd
- [X] T043 [US1] Ligar a simulação à imagem, com mistura entre passos e teleporte sem rastro em jogo/visao/luta_visao.gd
- [X] T044 [P] [US1] Criar efeitos de impacto, defesa, dash e muro conforme a força do evento em jogo/visao/efeitos/impacto.gd
- [X] T045 [P] [US1] Gerar por script os sons de impacto, dash, defesa e muro em ferramentas/gerar_sons.gd e arte/sons/
- [X] T046 [US1] Tocar sons e tremor de câmera pelos eventos em jogo/visao/som_luta.gd
- [X] T047 [P] [US1] Criar o painel com vida, cargas de dash, tempo e rounds em jogo/visao/painel.gd
- [X] T048 [US1] Teste que joga 50 partidas inteiras entre bots sem erro e com estado sempre válido, e informa a duração média do round com bot médio (SC-005), em testes/bot/test_partidas_inteiras.gd e testes/bot/test_duracao_round.gd
- [X] T049 [US1] Capturar cada estado do boneco e a câmera nos casos difíceis com ferramentas/capturar.gd, corrigir o que estiver ruim e guardar em docs/capturas/us1/
- [X] T050 [US1] Medir quadros a 1080p e o tempo entre comando e reação e anotar em specs/001-duelo-arena/medicoes.md
- [X] T051 [US1] **PORTA DA SENSAÇÃO**: o usuário joga 5 partidas (SC-001); ajustar valores em dados/ até a aprovação e anotar em specs/001-duelo-arena/medicoes.md

**⚠️ Nada de arte nem telas antes desta aprovação (Princípio I).**

### Acabamento da história

- [X] T052 [P] [US1] Levar o protótipo para arte/modelos/arena/arena.py e gerar arena.glb, com os anéis do chão como pintura e não relevo
- [X] T053 [P] [US1] Criar o shader cartoon e os contornos de cenário e de lutador em jogo/visao/shaders/ a partir de prototipos/arena/shot.gd
- [X] T054 [US1] Montar a arena com luz e sombra e trocar a crua por ela em jogo/visao/arena.tscn
- [X] T055 [US1] Criar as telas de início com dificuldade, luta com pausa e fim com revanche em jogo/telas/
- [X] T056 [US1] Capturar arena e telas em docs/capturas/us1/, medir quadros de novo e anotar em specs/001-duelo-arena/medicoes.md
- [ ] T057 [US1] **PORTA**: o usuário confirma a história inteira; anotar em specs/001-duelo-arena/medicoes.md

**Checkpoint**: luta completa e aprovada. Não seguir sem a aprovação.

---

## Phase 4: User Story 2 - Dominar os quatro elementos (Priority: P2)

**Goal**: primeiro lutador com modelo próprio, 3 poderes, passiva e especial

**Independent Test**: usar cada poder dentro de um combo contra o boneco sem poderes

- [X] T058 [US2] Teste geral de poderes: recarga, aviso, poder negado sem gasto, cancelar golpe em poder em testes/regras/test_poderes.gd
- [X] T059 [US2] Implementar a base de poderes com data-model.md `Poder.recarga` e `Lutador.recargas` em jogo/regras/poderes/poder.gd
- [X] T060 [US2] Teste do especial: ganho, limite, fica entre rounds, um por vez, dois no mesmo passo, várias batidas contando como um acerto em testes/regras/test_especial.gd
- [X] T061 [US2] Implementar o especial com data-model.md `Lutador.especial` em jogo/regras/poderes/especial.gd
- [X] T062 [US2] Teste de Ar, Fogo, Água, Terra, Quatro elementos e dano contínuo (FR-026) em testes/regras/test_elementos.gd
- [X] T063 [US2] Implementar o kit em jogo/regras/poderes/elementos.gd e criar seus dados em dados/golpes/ e dados/lutadores/elementos.tres
- [X] T064 [US2] Teste, visto falhando, e depois implementação do bot usando poderes e especial conforme a situação em testes/bot/test_bot_poderes.gd e jogo/bot/bot.gd
- [X] T065 [P] [US2] Gerar no Antigravity o conceito original do lutador, obter o ok do usuário e guardar em docs/conceito/elementos_01.png e docs/CREDITOS.md (conceito provisório: a aprovação fica na porta T074)
- [X] T066 [US2] Trocar as animações prontas por poses próprias e registrar a escolha (pedido do usuário em 2026-12-22) em specs/001-duelo-arena/research.md e docs/CREDITOS.md
- [X] T067 [US2] Modelar o lutador em partes com juntas comuns por script em arte/modelos/lutadores/elementos.py
- [X] T068 [US2] Criar as poses com exagero e tempos iguais aos das regras em jogo/visao/poses.gd
- [X] T069 [US2] Trocar o boneco pelo modelo animado, mantendo a mesma ligação com as regras em jogo/visao/lutador_visao.gd
- [X] T070 [P] [US2] Criar os efeitos de fogo, água, terra, ar e especial, com aviso visível, em jogo/visao/efeitos/elementos/
- [X] T071 [P] [US2] Gerar no Antigravity as texturas de grafite e aplicá-las na arena em arte/texturas/arena/, com teste em testes/visao/test_muro.gd (a pedra ficou desenhada pelo cartoon.gdshader, sem textura)
- [X] T072 [US2] Mostrar recargas e especial no painel em jogo/visao/painel.gd
- [X] T073 [US2] Capturar cada poder em docs/capturas/us2/, medir quadros em partida e na cena de estresse com dois especiais e anotar em specs/001-duelo-arena/medicoes.md
- [ ] T074 [US2] **PORTA**: o usuário joga com Elementos e aprova; anotar em specs/001-duelo-arena/medicoes.md

**Checkpoint**: um lutador completo e aprovado, com o caminho de arte provado

---

## Phase 5: User Story 3 - Pintar a arena (Priority: P3)

**Goal**: lutador que domina o espaço com tinta, e escolha de lutador

**Independent Test**: escolher Tinta, cobrir o chão e vencer usando a vantagem

- [X] T075 [US3] Teste dos efeitos na arena: dono, duração, máximo de poças, limpeza no fim do round em testes/regras/test_efeitos.gd
- [X] T076 [US3] Implementar os efeitos com data-model.md `Efeito na arena.dono`, `Efeito na arena.tipo`, `Efeito na arena.posicao`, `Efeito na arena.raio`, `Efeito na arena.passos_restantes` e `Efeito na arena.vida` em jogo/regras/efeito.gd
- [X] T077 [US3] Teste de Tinta fresca, Rajada, Bomba de lata, Mergulho com e sem poça e Explosão de tinta em testes/regras/test_tinta.gd
- [X] T078 [US3] Implementar o kit em jogo/regras/poderes/tinta.gd e criar seus dados em dados/golpes/ e dados/lutadores/tinta.tres
- [X] T079 [US3] Teste, visto falhando, e depois implementação do bot que busca a própria tinta e evita a do inimigo em testes/bot/test_bot_tinta.gd e jogo/bot/bot.gd
- [X] T080 [P] [US3] Gerar o conceito original, obter o ok do usuário e guardar em docs/conceito/tinta_01.png e docs/CREDITOS.md
- [X] T081 [US3] Modelar o lutador em arte/modelos/lutadores/tinta.py e criar suas poses em jogo/visao/poses.gd
- [X] T082 [P] [US3] Desenhar as poças no chão, com cor que mostra o dono, em jogo/visao/tinta_no_chao.gd
- [X] T083 [US3] Criar os efeitos dos poderes de tinta em jogo/visao/efeitos/tinta/
- [X] T084 [US3] Criar a tela de escolha do lutador do jogador e do bot, inclusive iguais com a cor alternativa no segundo, e a opção de trocar de lutador no fim da partida em jogo/telas/escolha.tscn e jogo/telas/menu_luta.gd
- [X] T085 [US3] Capturar cada poder em docs/capturas/us3/, medir quadros com 40 poças e anotar em specs/001-duelo-arena/medicoes.md
- [ ] T086 [US3] **PORTA**: o usuário joga com Tinta e aprova; anotar em specs/001-duelo-arena/medicoes.md

**Checkpoint**: dois lutadores bem diferentes e aprovados

---

## Phase 6: User Story 4 - Trocar de arma no meio do combo (Priority: P4)

**Goal**: completar o trio, com os três equilibrados

**Independent Test**: acertar um combo que use as três armas

- [X] T087 [US4] Teste de Troca quente, Escopeta com recuo, Marreta a jato, Torreta que pode ser destruída e Todas as armas em testes/regras/test_arsenal.gd
- [X] T088 [US4] Implementar o kit, com a torreta usando data-model.md `Efeito na arena.vida`, em jogo/regras/poderes/arsenal.gd e criar seus dados em dados/golpes/ e dados/lutadores/arsenal.tres
- [X] T089 [US4] Teste, visto falhando, e depois implementação do bot que troca de arma e ataca torretas em testes/bot/test_bot_arsenal.gd e jogo/bot/bot.gd
- [X] T090 [P] [US4] Gerar o conceito original, obter o ok do usuário e guardar em docs/conceito/arsenal_01.png e docs/CREDITOS.md
- [X] T091 [US4] Modelar o lutador e as armas em arte/modelos/lutadores/arsenal.py e arte/modelos/efeitos/efeitos.py e criar suas poses em jogo/visao/poses.gd
- [X] T092 [US4] Criar os efeitos das armas e do especial em jogo/visao/efeitos/arsenal/
- [X] T093 [P] [US4] Criar o torneio de bots com 300 lutas por confronto, lados trocados e processos paralelos em ferramentas/torneio.gd e ferramentas/torneio.sh
- [X] T094 [US4] Rodar o torneio, ajustar dados/ até nenhum confronto passar de 60% e o round médio ficar entre 30 e 75 segundos, e anotar em specs/001-duelo-arena/medicoes.md
- [X] T095 [US4] Capturar cada arma em docs/capturas/us4/, medir quadros e anotar em specs/001-duelo-arena/medicoes.md
- [ ] T096 [US4] **PORTA**: o usuário joga com Arsenal e aprova o equilíbrio do trio; anotar em specs/001-duelo-arena/medicoes.md

**Checkpoint**: três lutadores aprovados e equilibrados

---

## Phase 7: User Story 5 - Entrar no show (Priority: P5)

**Goal**: dar à luta a atitude das músicas de referência

**Independent Test**: jogar uma partida inteira e reconhecer cada lutador pela silhueta e pelo movimento

- [X] T097 [US5] Teste da provocação: ganho ao completar, nada se for atingido em testes/regras/test_provocacao.gd
- [X] T098 [US5] Implementar a provocação em jogo/regras/provocacao.gd
- [X] T099 [US5] Teste da intensidade da música, com 30% de vida como limite, em testes/visao/test_intensidade.gd
- [ ] T100 [US5] Apresentar ao usuário opções de trilha originais ou licenciadas e registrar a escolhida em arte/sons/musica/ e docs/CREDITOS.md
- [X] T101 [US5] Implementar a trilha que reage à luta em jogo/visao/musica.gd
- [X] T102 [US5] Criar entrada, provocação e pose de vitória dos três em jogo/visao/cenas.gd
- [X] T103 [US5] Criar a abertura de até 4 segundos que pode ser pulada em jogo/visao/abertura.gd
- [X] T104 [US5] Criar o golpe final com câmera lenta só na imagem, enquadramento e pose em jogo/visao/golpe_final.gd
- [X] T105 [P] [US5] Criar onomatopeias e letreiros de round em jogo/visao/letreiros.gd
- [X] T106 [P] [US5] Trocar os sons provisórios pelos finais em arte/sons/ e registrar em docs/CREDITOS.md
- [X] T107 [US5] Aplicar o estilo final às telas em jogo/telas/
- [ ] T108 [US5] Gerar as silhuetas para o teste com pessoas (SC-007) em docs/capturas/us5/ e anotar o resultado em specs/001-duelo-arena/medicoes.md
- [ ] T109 [US5] **PORTA**: o usuário joga e aprova o show; anotar em specs/001-duelo-arena/medicoes.md

**Checkpoint**: a primeira versão inteira, com identidade

---

## Phase 8: Polish & Cross-Cutting Concerns

- [X] T110 Percorrer todos os casos de borda da spec.md jogando e criar um teste para cada falha encontrada em testes/
- [X] T111 Medir uma partida inteira de cada confronto a 1080p e corrigir o que passar de 16,7 ms em 99% dos quadros, anotando em specs/001-duelo-arena/medicoes.md
- [X] T112 [P] Conferir que todo asset tem origem e licença em docs/CREDITOS.md
- [ ] T113 Observar alguém que nunca jogou nos primeiros 2 minutos (SC-004) e anotar em specs/001-duelo-arena/medicoes.md
- [X] T114 Percorrer specs/001-duelo-arena/quickstart.md do início ao fim e corrigir o que não bater
- [ ] T115 Com o ok do usuário, exportar o jogo para PC em export_presets.cfg

---

## Phase 9: New 3D model for Tinta (requested by the user, 2026-12-23)

**Goal**: replace Tinta's body with the approved painter (docs/conceito/estilo/pintora_b4.png), in the same style and
with the same pipeline as the Apostador (specs/003-apostador, T079 to T084). Rules, powers and hit areas do not change.

- [X] T116 Keep the current model in arte/modelos/lutadores/guardados/
- [X] T117 Body, face, hair, tailcoat, clothes, boots and paint arm in arte/modelos/lutadores/tinta_v2/, pictures in docs/conceito/tinta_3d/
- [X] T118 **GATE**: the user approves the still model
- [X] T119 Tests first, then the low-poly version with skeleton, baked textures, poses and coat motion in the game
- [X] T120 Suite, frames, captures of every pose and power; note in specs/001-duelo-arena/medicoes.md

---

## Phase 10: New look for Elementos and Arsenal (requested by the user, 2026-12-23)

**Goal**: replace the last two old bodies with the looks agreed with the user, in the same style and with the same
pipeline as Tinta (Phase 9). Elementos: the chosen one who never answered the call, one-shoulder ceremonial cloth.
Arsenal: a woman mechanic, yellow welding mask, knuckle gloves, weapon rack on her back. Rules, powers and hit areas
do not change.

- [X] T121 Concept sheets (front, back, face) and one action drawing for each, in docs/conceito/estilo/
- [X] T122 **GATE**: the user approves the drawings
- [X] T123 Keep the current models in arte/modelos/lutadores/guardados/
- [X] T124 Still model of Elementos in arte/modelos/lutadores/elementos_v2/, pictures in docs/conceito/elementos_3d/
- [X] T125 Still model of Arsenal in arte/modelos/lutadores/arsenal_v2/, pictures in docs/conceito/arsenal_3d/
- [X] T126 **GATE**: the user approves the still models (2026-12-23; Elementos renamed Elementalista, Arsenal with a closed mouth)
- [X] T127 Tests first in testes/visao/test_corpo_ossos.gd, then the low-poly version of Elementos with skeleton, baked textures, poses, beard and cloth motion in the game
- [X] T128 Tests first in testes/visao/test_corpo_ossos.gd, then the low-poly version of Arsenal with skeleton, baked textures, poses, hair motion and weapon swap in the game
- [X] T129 Suite, frames, captures of every pose and power; note in specs/001-duelo-arena/medicoes.md

---

## Dependencies & Execution Order

### Phase Dependencies

```text
Setup → Foundational → US1 → US2 → US3 → US4 → US5 → Polish
```

As histórias seguem em ordem, com porta de aprovação entre elas (Princípio V). Não são paralelas de
propósito: cada uma aproveita o que o usuário aprovou na anterior.

### Within Each User Story

- Teste antes do código, visto falhando
- Regras antes da imagem; imagem antes da conferência; conferência antes da porta
- Conceito do lutador aprovado antes de modelar

### Parallel Opportunities

- **Setup**: T003 e T004
- **Foundational**: T005, T006 e T008
- **US1**: T022 com T023; T035, T037 e T039; T044, T045 e T047; T052 e T053
- **US2 a US4**: o conceito (T065, T080, T090) anda junto com as regras do mesmo lutador

## Parallel Example: User Story 1

```bash
# Depois das regras de combate, três frentes sem arquivos em comum:
Task: "T035 Teste do bot em testes/bot/test_bot.gd"
Task: "T037 Teste do leitor em testes/entrada/test_leitor.gd"
Task: "T039 Teste das contas da câmera em testes/visao/test_camera.gd"
```

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Com o ok do usuário, primeiro commit da base na branch `001-duelo-arena`
2. Setup e Foundational (T001 a T013)
3. Luta crua (T014 a T050)
4. **Parar em T051**: o usuário joga e aprova a sensação, ou ajustamos até aprovar
5. Arena cartoon e telas (T052 a T056), e a confirmação em T057

### Incremental Delivery

Cada história termina jogável, medida e aprovada. Se o projeto parar em qualquer porta, o que existe até
ali funciona sozinho.

## Notes

- Commit só com o ok do usuário; sugestão: um por par de teste e código
- Tarefas que baixam ou publicam algo param e pedem o ok
- Uma tarefa visual só é marcada depois de vista rodando
