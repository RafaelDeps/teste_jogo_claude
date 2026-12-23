# Implementation Plan: Duelo na Arena

**Branch**: `001-duelo-arena` | **Date**: 2026-12-22 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/001-duelo-arena/spec.md`

## Summary

Duelo 3D de 1 contra 1 com um bot, em arena redonda, com três lutadores. As regras são uma simulação
pura de 60 passos por segundo, testada sem janela. Por cima dela, uma camada visual na Godot desenha,
anima, toca som e lê os controles. Jogador e bot mandam o mesmo tipo de comando. A entrega segue as 5
histórias da spec, e cada uma só começa com a anterior jogada e aprovada pelo usuário.

## Technical Context

**Language/Version**: GDScript tipado, Godot 4.8 (Forward+)
**Primary Dependencies**: nenhuma no jogo; GdUnit4 6.2.3 só para testes; Blender 5.2 LTS para modelos
**Storage**: arquivos `.tres` com valores de equilíbrio; nada é salvo do jogador nesta versão
**Testing**: GdUnit4 por `./testar.sh`; torneio de bots; captura de tela e partida para o visual
**Target Platform**: PC (Linux primeiro), teclado e mouse ou controle
**Project Type**: jogo desktop
**Performance Goals**: 60 quadros por segundo a 1080p na RTX 3050 de 6 GB; regras abaixo de 1 ms por passo
**Constraints**: resposta de até 50 ms; mesmas entradas e semente dão o mesmo resultado; sem internet
**Scale/Scope**: 1 arena, 3 lutadores, 9 poderes, 3 especiais, 3 dificuldades, 4 telas (início, escolha,
luta, fim)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano atende | Antes | Depois do desenho |
|---|---|---|---|
| I. A luta vem primeiro | História 1 só com bonecos simples e aprovação do usuário; pose muda no 1º passo | OK | OK |
| II. Teste antes do código | `jogo/regras` e `jogo/bot` não usam nós, tela, som nem controle; tarefas em par teste e código | OK | OK |
| III. 60 quadros | Passo fixo e semente; custo das regras já medido; medição visual por história | OK | OK, com medição visual pendente |
| IV. Atitude em tudo | Lutador lido por silhueta e contorno próprio; provocação e entrada nas regras | OK | OK |
| V. Pouco e excelente | 5 entregas em ordem; fora do escopo listado na spec | OK | OK |
| VI. Nada some, nada vaza | Downloads e commits só com ok; etapas pequenas | OK | OK |
| VII. Assets limpos | CC0 ou próprios, em `docs/CREDITOS.md`; modelos por script guardado | OK | OK |

Nenhuma violação.

## Project Structure

### Documentation (this feature)

```text
specs/001-duelo-arena/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── medicoes.md          # criado na etapa 1: medições e aprovações
├── contracts/
│   ├── regras.md        # como a simulação é chamada e o que ela avisa
│   ├── dados.md         # formato dos arquivos de equilíbrio
│   └── controles.md     # teclas e botões
└── tasks.md             # criado por /speckit-tasks
```

### Source Code (repository root)

```text
jogo/
├── regras/              # simulação pura: luta, lutador, golpes, poderes, efeitos, partida
├── bot/                 # decide comandos a partir do que "vê"
├── entrada/             # teclado, mouse e controle viram comandos
├── visao/               # câmera, bonecos, efeitos, som, painel da luta
└── telas/               # início, escolha, luta, fim
dados/
├── golpes/              # um .tres por golpe ou poder
├── lutadores/           # um .tres por lutador
├── geral.tres           # movimento, combo, partida
└── bot/                 # um .tres por dificuldade
arte/
├── modelos/             # .glb e os scripts de Blender que os geram
├── texturas/
└── sons/
ferramentas/             # torneio de bots, medição de quadros, captura de tela
testes/
├── regras/
├── bot/
├── entrada/
└── visao/               # só contas puras, como a da câmera
```

**Structure Decision**: projeto único na raiz. A separação que importa é `jogo/regras` e `jogo/bot`
contra o resto: um teste automático falha se algum arquivo dessas pastas usar nó, tela, som, controle,
relógio ou sorteio global.

## Ordem de entrega

| Etapa | História | O que dá para jogar no fim | Porta de saída |
|---|---|---|---|
| 1a | Trocar porrada, crua | Luta contra o bot em arena lisa, sem telas | Usuário joga 5 partidas e aprova a sensação |
| 1b | Trocar porrada, inteira | Arena cartoon, telas, pausa e revanche | Usuário confirma a história |
| 2 | Elementos | Primeiro kit de poderes e modelo próprio | Aprovação jogando |
| 3 | Tinta | Chão pintado e tela de escolha | Aprovação jogando |
| 4 | Arsenal | Trio completo | Torneio até 60% e aprovação |
| 5 | Entrar no show | Entradas, provocação, trilha, final | Quadros medidos e aprovação |

O especial entra na etapa 2, enchendo por dano causado e recebido. A provocação, com regra e animação,
entra na etapa 5, como na spec. A arena sai do protótipo na etapa 1b, só
depois de a luta crua ser aprovada (Princípio I), e recebe textura na etapa 2.

O desempenho com dois especiais é medido numa cena de estresse que força os dois efeitos na imagem, já que
as regras permitem um por vez.

O primeiro commit, com a base e estes documentos, vem antes da primeira tarefa, na branch
`001-duelo-arena` e com o ok do usuário. Sem ele não há ponto de retorno (Princípio VI).

## Riscos

| Risco | Sinal | Resposta |
|---|---|---|
| Luta sem peso | Usuário não aprova a etapa 1 | Ajustar tempos, pausa e câmera antes de seguir; não avançar |
| Câmera enjoa ou perde o inimigo | Giro brusco quando alguém passa por cima | Limite de giro testado por conta; ajuste jogando |
| Animação dura | Captura e partida da etapa 2 | Exagero no Blender, poses-chave próprias, menos animações e melhores |
| Pacote gratuito sem os golpes necessários | Conferência da lista antes da etapa 2 | Usar só movimento do pacote e criar os golpes principais |
| Efeitos derrubam os quadros | Medição por etapa | Menos partículas, efeitos em malha, resolução do contorno |

## Complexity Tracking

Sem violações a justificar.
