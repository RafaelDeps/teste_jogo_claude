# Feature Specification: Duelo na Arena

**Feature Branch**: `001-duelo-arena`
**Created**: 2026-12-22
**Status**: Draft
**Input**: User description: "Primeira versão jogável de um jogo de luta 3D frenético: 1 contra 1 contra um bot, em arena redonda tipo coliseu, câmera atrás do personagem com mira travada no inimigo, pulos e dash. Três lutadores: um que controla os 4 elementos, um que mexe com tinta e um que mexe com armas. Vibe explicada por músicas: Royal Republic (Club Majesty, em especial Fortune Favors), Friday Pilots Club (Hot Mess), Black Pontiac (Soda Pop Rock), Punk Tactics."

## A vibe em regras

A referência é musical: rock dançante, confiante, debochado e barulhento. Na luta, isso vira:

- **Ritmo:** quase nenhum tempo parado. Todo golpe emenda em outra ação.
- **Pose:** os lutadores se exibem. Entrada, provocação e vitória são parte do show.
- **Humor:** o exagero é de propósito, e o jogo nunca se leva a sério demais.
- **Impacto:** cada pancada forte soa e aparece como uma batida de bateria.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Trocar porrada com um bot (Priority: P1)

O jogador entra na arena redonda com um boneco simples, corre, pula, dá dash e emenda golpes contra
um bot que revida, até um dos dois vencer. A câmera fica atrás do lutador e mantém o inimigo na tela.

**Why this priority**: é a base de tudo. Se isto não for gostoso com bonecos sem arte, poder nenhum
salva o jogo.

**Independent Test**: jogar uma partida completa com bonecos simples e sem poderes, e o usuário
aprovar a sensação de andar, bater e apanhar.

**Acceptance Scenarios**:

1. **Given** o lutador no chão, **When** o jogador pula e pula de novo no ar, **Then** ele faz dois
   pulos e só recupera o segundo ao tocar o chão.
2. **Given** o lutador no chão ou no ar, **When** o jogador usa o dash numa direção, **Then** ele
   avança rápido nessa direção e fica imune a golpes no começo do movimento.
3. **Given** o inimigo ao alcance, **When** o jogador aperta golpe leve em sequência, **Then** sai um
   combo de 4 golpes, e o último arremessa o inimigo.
4. **Given** um golpe leve que acertou, **When** o jogador usa dash, pulo ou golpe pesado, **Then** a
   recuperação do golpe é cancelada e a nova ação sai na hora.
5. **Given** o jogador defendendo, **When** um golpe o acerta, **Then** o dano cai bastante; se ele
   defendeu no último instante, não toma dano e o atacante fica exposto.
6. **Given** um lutador arremessado contra o muro, **When** ele bate, **Then** toma dano extra e
   quica de volta para a arena, ainda podendo ser atingido.
7. **Given** a vida de um lutador em zero, **When** o golpe final acerta, **Then** o round termina com
   destaque, e quem vencer 2 rounds ganha a partida.

---

### User Story 2 - Dominar os quatro elementos (Priority: P2)

O jogador controla o lutador dos **Elementos**: fogo, água e terra são os ataques, e o ar é o jeito de
ele se mover.

**Why this priority**: é o primeiro kit completo e define como todo poder funciona no jogo.

**Independent Test**: jogar com Elementos contra o boneco sem poderes e usar cada poder dentro de um
combo.

**Acceptance Scenarios**:

1. **Given** Elementos no ar com os dois pulos gastos, **When** o jogador pula, **Then** o **Ar** dá um
   terceiro pulo.
2. **Given** o poder pronto, **When** usa **Fogo**, **Then** solta uma rajada para a frente que deixa o
   inimigo queimando, com dano aos poucos.
3. **Given** o poder pronto, **When** usa **Água**, **Then** um chicote puxa o inimigo distante para
   perto.
4. **Given** o poder pronto, **When** usa **Terra**, **Then** uma pedra sobe do chão sob o inimigo e o
   joga para o alto.
5. **Given** o especial cheio, **When** o jogador o ativa, **Then** os quatro elementos atacam em
   sequência, num golpe único com destaque de câmera.

---

### User Story 3 - Pintar a arena (Priority: P3)

O jogador escolhe o lutador da **Tinta**, que suja o chão para mandar no espaço da luta.

**Why this priority**: é o lutador que mais tem a cara do jogo e prova que os kits podem ser bem
diferentes entre si.

**Independent Test**: escolher Tinta, cobrir parte do chão e vencer usando a vantagem da área pintada.

**Acceptance Scenarios**:

1. **Given** chão com a própria tinta, **When** Tinta corre sobre ele, **Then** fica mais rápido; o
   inimigo sobre a mesma tinta fica mais lento.
2. **Given** o poder pronto, **When** usa **Rajada**, **Then** dispara jatos de spray que causam dano e
   pintam o chão onde caem.
3. **Given** o poder pronto, **When** usa **Bomba de lata**, **Then** a lata cai, explode depois de um
   instante e deixa uma poça grande.
4. **Given** uma poça própria na arena, **When** usa **Mergulho**, **Then** some na tinta e sai atacando
   pela poça mais próxima do inimigo.
5. **Given** o especial cheio, **When** o jogador o ativa, **Then** toda a tinta da arena explode ao
   mesmo tempo, e o dano cresce com a área pintada sob o inimigo.

---

### User Story 4 - Trocar de arma no meio do combo (Priority: P4)

O jogador escolhe o **Arsenal**, que saca armas exageradas do nada e não para de trocar entre elas.

**Why this priority**: completa o trio com um lutador de tecnologia, depois de o sistema de poderes
estar provado.

**Independent Test**: escolher Arsenal e acertar um combo que use as três armas.

**Acceptance Scenarios**:

1. **Given** uma arma que acabou de acertar, **When** o jogador usa outra arma em seguida, **Then** a
   segunda sai mais rápida e mais forte (**troca quente**).
2. **Given** o poder pronto, **When** usa **Escopeta**, **Then** causa muito dano de perto e o tiro
   empurra o próprio Arsenal para trás.
3. **Given** o poder pronto, **When** usa **Marreta a jato**, **Then** avança e arremessa quem acertar.
4. **Given** o poder pronto, **When** usa **Torreta**, **Then** planta uma torreta que atira por um
   tempo curto e pode ser destruída.
5. **Given** o especial cheio, **When** o jogador o ativa, **Then** todas as armas surgem em volta dele
   e disparam juntas.

---

### User Story 5 - Entrar no show (Priority: P5)

A luta ganha a atitude das músicas de referência: entrada, provocação, impacto exagerado, trilha
animada e vitória cheia de pose.

**Why this priority**: é o que dá identidade, mas só rende sobre uma luta que já funciona. O impacto
básico dos golpes já faz parte da história 1.

**Independent Test**: jogar uma partida completa e reconhecer os três lutadores pela silhueta e pelo
jeito de se mexer.

**Acceptance Scenarios**:

1. **Given** o começo da partida, **When** os lutadores aparecem, **Then** cada um faz uma entrada
   própria de até 4 segundos, que pode ser pulada.
2. **Given** um lutador livre, **When** o jogador provoca e termina sem ser atingido, **Then** ganha uma
   parte do especial; se for atingido no meio, não ganha nada.
3. **Given** uma partida em andamento, **When** alguém fica com 30% da vida ou menos, **Then** a
   música fica mais intensa.
4. **Given** o último golpe da partida, **When** ele acerta, **Then** há câmera lenta, enquadramento
   especial e pose de vitória.

### Edge Cases

- Os dois zeram a vida no mesmo instante: o round é empate e é jogado de novo.
- O tempo do round acaba: vence quem tem maior porcentagem de vida; se for igual, é empate.
- Dois empates seguidos: o round seguinte começa com os dois com pouca vida, para decidir rápido.
- O inimigo passa por cima ou por trás: a câmera acompanha girando no máximo 270 graus por
  segundo, sem atravessar o muro.
- Os dois lutadores colados no muro: a câmera ainda mostra ambos.
- Alguém é preso num combo muito longo: cada golpe seguido causa menos dano, e existe um limite após o
  qual ele escapa.
- Um lutador é arremessado para muito alto ou para a arquibancada: volta sempre para dentro da arena.
- Dois especiais ao mesmo tempo: o que foi ativado primeiro acontece, e o outro não é gasto.
- Mergulho sem nenhuma poça na arena: o poder não sai e a recarga não é gasta.
- O controle é desconectado durante a luta: o jogo pausa e avisa.

## Requirements *(mandatory)*

### Functional Requirements

**Movimento e câmera**

- **FR-001**: O jogador MUST poder correr em todas as direções, pular, pular de novo no ar e dar dash no
  chão e no ar.
- **FR-002**: O dash MUST ter uma janela curta de imunidade no início e um limite de usos seguidos que
  se recupera em pouco tempo.
- **FR-003**: A câmera MUST ficar atrás do lutador, com a mira travada no inimigo, e manter os dois na
  tela durante a luta comum.
- **FR-004**: A arena MUST ser redonda, plana, sem obstáculos e cercada por muro do qual ninguém sai.

**Combate**

- **FR-005**: Todo lutador MUST ter golpe leve com combo de 4 acertos, golpe pesado, ataque aéreo e
  defesa.
- **FR-006**: Golpes que acertam MUST poder ser cancelados em dash, pulo, golpe pesado ou poder.
- **FR-007**: Defesa no último instante MUST anular o dano e abrir o atacante para contra-ataque.
- **FR-008**: Bater no muro ao ser arremessado MUST causar dano extra e devolver o lutador à arena.
- **FR-009**: O dano MUST diminuir ao longo de um mesmo combo, e o combo MUST ter um limite. Um golpe,
  poder ou especial de várias batidas MUST contar como um acerto só.
- **FR-010**: Todo golpe que acerta MUST ter resposta de imagem e som proporcional à força, com uma
  pausa curta nos golpes fortes.
- **FR-011**: Comandos apertados um pouco antes da hora MUST ser guardados e executados assim que
  possível.

**Poderes**

- **FR-012**: Todo lutador da tela de escolha MUST ter 3 poderes com recarga própria, 1 habilidade passiva
  e 1 especial. O boneco de treino da história 1 é exceção e não aparece na escolha.
- **FR-013**: O especial MUST encher ao causar dano, ao receber dano e ao completar uma provocação.
- **FR-014**: Elementos, Tinta e Arsenal MUST ter os kits descritos nas histórias 2, 3 e 4.
- **FR-015**: Cada poder MUST ter um aviso visual antes de acertar, para poder ser evitado.
- **FR-026**: Dano contínuo (queimadura e tiros de torreta) MUST poder vencer o round e encher o especial,
  mas MUST NOT atordoar nem contar no combo.
- **FR-016**: O jogador MUST ver a vida dos dois, as recargas, o especial, o tempo e os rounds vencidos.

**Partida e bot**

- **FR-017**: O jogador MUST poder escolher o próprio lutador e o do bot, inclusive o mesmo para os dois.
  Se forem iguais, o segundo MUST usar a cor alternativa daquele lutador.
- **FR-018**: A partida MUST ser melhor de 3 rounds, com 90 segundos por round.
- **FR-019**: O bot MUST se mover, atacar, defender, desviar e usar todos os poderes do seu lutador, com
  as mesmas regras do jogador.
- **FR-020**: O bot MUST ter três dificuldades, que mudam reação e escolha, nunca vida ou dano.
- **FR-021**: Ao fim da partida, o jogador MUST poder pedir revanche, trocar de lutador ou sair.
- **FR-022**: O jogador MUST poder pausar e jogar com teclado e mouse ou com controle.

**Atitude**

- **FR-023**: Cada lutador MUST ter entrada, provocação e pose de vitória próprias.
- **FR-024**: A trilha MUST ser rock dançante e animado, original ou com licença que permita uso
  comercial, e reagir ao momento da luta.
- **FR-025**: Lutadores, nomes e visuais MUST ser originais. As músicas citadas são só referência e não
  entram no jogo.

### Key Entities

- **Lutador**: quem luta. Tem vida, especial, estado atual (livre, atacando, defendendo, atordoado,
  arremessado), golpes, 3 poderes e uma passiva.
- **Golpe**: ataque com preparo, momento de acerto, recuperação, dano, alcance e arremesso.
- **Poder**: golpe próprio de um lutador, com recarga e efeito que pode durar na arena.
- **Efeito na arena**: algo que fica no espaço por um tempo, como poça de tinta ou torreta, e tem dono.
- **Round e Partida**: tempo, placar, vencedor e regras de empate.
- **Bot**: decide as ações de um lutador conforme a dificuldade.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: O usuário joga 5 partidas seguidas da história 1, ainda com bonecos simples, e aprova a
  sensação da luta antes de a história 2 começar.
- **SC-002**: Entre apertar um comando possível e ver o lutador reagir passam no máximo 50 ms.
- **SC-003**: A imagem se mantém em 60 quadros por segundo a 1080p na máquina de referência durante uma
  partida inteira, e também numa cena de estresse que mostra os efeitos dos dois especiais ao mesmo tempo.
- **SC-004**: Uma pessoa que nunca jogou consegue correr, dar dash, completar um combo e usar um poder
  nos primeiros 2 minutos.
- **SC-005**: Um round típico contra o bot médio dura entre 30 e 75 segundos.
- **SC-006**: Em 300 lutas simuladas por confronto, entre bots de mesma dificuldade, nenhum lutador vence
  mais de 60% contra outro.
- **SC-007**: Vendo só a silhueta parada, 9 em cada 10 respostas identificam o lutador certo.
- **SC-008**: Da tela final até o começo da revanche passam no máximo 5 segundos.

## Assumptions

- Nomes "Elementos", "Tinta" e "Arsenal" são provisórios, até o usuário batizar os lutadores.
- Os kits de poderes são a proposta inicial e podem mudar depois que forem jogados.
- Uma arena só, baseada no conceito aprovado em `docs/conceito/arena_01.png`.
- Primeira versão só para PC e só para um jogador contra bot.
- Fora desta spec: online, dois jogadores na mesma máquina, celular, progressão, loja, história, outras
  arenas e outros lutadores.
- Provocação com recompensa, tempo de 90 segundos e melhor de 3 são escolhas padrão do gênero ou
  propostas, e o usuário pode trocá-las.
- As histórias são feitas em ordem, e cada uma só começa com a anterior aprovada.
