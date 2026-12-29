# Duelo na Arena

Jogo de luta em arena 3D, rápido e cheio de poderes, feito em menos de uma semana com ajuda de IA. São 15 lutadores, 10 mapas e lutas de até quatro ao mesmo tempo, contra bots.

![Luta entre Ronin e Tinta nos Telhados da Lua](docs/leiame/luta_telhados.jpg)

[Como baixar e jogar](#como-baixar-e-jogar) · [Controles](#controles) · [Lutadores](#lutadores) · [Mapas](#mapas) · [Como foi feito](#como-foi-feito)

## Por que este projeto existe

A inspiração veio do streamer El Gato, que ficou conhecido em dezembro de 2026 por programar jogos inteiros com o Claude usando *vibe code*: pedir as coisas para a IA sem acompanhar de perto o que está sendo feito, deixando para ela a maior parte das decisões.

Resolvi fazer algo parecido, com menos de uma semana de prazo, mas por outro caminho. Em vez de só ir no *vibe*, usei duas técnicas de desenvolvimento de software:

- **SDD** (*Spec-Driven Development*): primeiro se escreve o que o jogo deve fazer, depois se planeja, e só então se programa.
- **TDD** (*Test-Driven Development*): o teste é escrito antes do código que ele confere.

As decisões do projeto foram minhas. A exceção foi parte do visual: no design dos personagens, deixei muita coisa para a IA decidir.

### O resultado

Achei satisfatório: saiu um jogo completo, divertido e sem muitos bugs. Para mim, isso mostra que essa tecnologia talvez possa ajudar no desenvolvimento de jogos, desde que alguém continue tomando as decisões.

## O jogo

É um *battle arena* com câmera atrás do personagem. As principais inspirações:

| Inspiração | O que veio dela |
|---|---|
| Naruto Shippuden (jogos de luta) | Parte da gameplay: luta 3D em arena aberta |
| Overwatch, Deadlock e League of Legends | O design dos personagens e o sistema de habilidades |
| Devil May Cry | Os combos, em que o ritmo dos botões muda o golpe |

**Habilidades.** Cada lutador tem três habilidades comuns, uma passiva só dele e uma mais forte, a *Ultimate* (Ult), que precisa ser carregada durante a luta.

**Combos por ritmo.** Aqui não conta só a ordem dos botões: apertar rápido, ou esperar um instante entre um golpe e outro, muda o golpe que sai. Cada lutador tem sete combos próprios. A lista fica no menu de pausa.

**Parry.** Apertar na hora certa anula o golpe do inimigo. Errar o tempo deixa você aberto.

**Modos.** Duelo, todos contra todos, 2 contra 2, 1 contra 2 e 1 contra 3, com bots em três dificuldades.

| Tela de escolha | Luta de quatro |
|---|---|
| ![Tela de escolha de lutador](docs/leiame/escolha.jpg) | ![Luta de quatro no Drive-in do Deserto](docs/leiame/luta_de_quatro.jpg) |

## Como baixar e jogar

Ainda não existe uma versão pronta, de clicar e jogar. Por enquanto, o jogo roda pelo Godot, que é gratuito e não precisa ser instalado.

**Você precisa de:**

- [Godot 4.8](https://godotengine.org/download), versão padrão (não a .NET)
- [Git](https://git-scm.com/downloads)
- Placa de vídeo com suporte a Vulkan
- Cerca de 3 GB livres no disco

O jogo foi feito e testado no Linux, com uma RTX 3050 de notebook, a 60 quadros por segundo. No Windows ele ainda não foi testado.

**1. Baixe o projeto.** O `--depth 1` traz só a versão atual, sem o histórico, e deixa o download menor (cerca de 1 GB):

```bash
git clone --depth 1 https://github.com/RafaelDeps/teste_jogo_claude.git
```

**2. Abra no Godot.** Na janela inicial do Godot, clique em **Importar**, escolha o arquivo `project.godot` da pasta baixada e abra o projeto. Na primeira vez ele prepara os modelos e as texturas, o que pode levar uns 10 minutos. Espere a barra terminar: antes disso o jogo abre com erros.

**3. Jogue.** Aperte **F5**.

<details>
<summary>Prefere o terminal?</summary>

Dentro da pasta do projeto, prepare os arquivos (só na primeira vez, pode levar uns 10 minutos):

```bash
godot --headless --path . --import
```

Depois, abra o jogo:

```bash
godot --path .
```

</details>

## Controles

| Ação | Teclado e mouse | Controle (Xbox) |
|---|---|---|
| Andar | W A S D | Analógico esquerdo |
| Câmera | Mouse | Analógico direito |
| Pular | Espaço | A |
| Dash | Shift | B |
| Golpe leve | Botão esquerdo | X |
| Golpe pesado | Botão direito | Y |
| Defender | Ctrl | LT |
| Parry | G | Direcional para baixo |
| Habilidades 1, 2 e 3 | Q, E, R | RT, RB, LB |
| Ultimate | F | Apertar o analógico esquerdo |
| Travar a mira | Tab ou botão do meio | Apertar o analógico direito |
| Trocar de alvo | C ou roda do mouse | Direcional para a direita |
| Provocar | T | Direcional para cima |
| Pausar | Esc | Start |

## Lutadores

![Os 15 lutadores](docs/leiame/lutadores.jpg)

| Lutador | Passiva |
|---|---|
| Elementalista | **Pé de Vento**: tem um terceiro pulo |
| Tinta | **Tinta Fresca**: corre mais na própria tinta, e o inimigo afunda nela |
| Arsenal | **Troca Quente**: ao acertar, a próxima arma sai mais rápida e mais forte |
| Sombra | **Corrente**: o terceiro pulo puxa para cima; junto do dash, puxa para o lado |
| Invocadora | **Coleira**: com uma fera solta, tudo recarrega mais rápido |
| DJ | **No Ritmo**: acertar na batida machuca mais |
| Ronin | **O Fio**: depois de um parry, o próximo golpe bate mais |
| Campeã | **Plateia**: quem ela joga derruba quem estiver no caminho |
| Entregadora | **Embalo**: correr sem parar deixa o próximo golpe mais rápido e mais forte |
| Médica | **Diagnóstico**: bate mais forte em quem já está envenenado |
| Sucateiro | **Ferro-Velho**: ao apanhar forte, solta sucata que o ímã chama de volta |
| Capoeirista | **Ginga**: cada golpe diferente que acerta deixa o próximo mais forte |
| Maldita | **Maldição**: bater e apanhar enche a raiva, até ela virar a fera |
| Motoqueira | **Gasolina**: bate mais em quem pega fogo, e o fogo não apaga |
| Vocalista | **Sangue na Voz**: paga os poderes com a própria vida e recupera batendo |

## Mapas

![Os 10 mapas](docs/leiame/mapas.jpg)

## Como foi feito

| Parte | Ferramenta |
|---|---|
| Motor do jogo | Godot 4.8, em GDScript |
| IA | Claude, nos modelos Opus 5.5 e Opus 5.6 |
| Especificações (SDD) | [Spec Kit](https://github.com/github/spec-kit) |
| Testes (TDD) | GdUnit4, com 1.303 testes automáticos |
| Modelos 3D | Blender, por scripts |
| Sons | Criados por código |

Cada parte do jogo passou pelo mesmo caminho: especificação, plano, lista de tarefas, testes e código. Tudo isso está guardado no repositório:

| Pasta | O que tem |
|---|---|
| [`specs/`](specs) | As especificações, os planos e as tarefas (em inglês) |
| [`jogo/`](jogo) | O código: regras, bots, telas e visual |
| [`dados/`](dados) | Os números de cada lutador e de cada mapa |
| [`testes/`](testes) | Os testes automáticos |
| [`arte/`](arte) | Modelos, texturas e sons, com os scripts que geram boa parte deles |
| [`aprendizado/`](aprendizado) | O que deu certo e o que deu errado pelo caminho |

Para rodar os testes no Linux, com o comando `godot` disponível no terminal:

```bash
./testar.sh
```

## Créditos

A origem e a licença de cada material usado estão em [`docs/CREDITOS.md`](docs/CREDITOS.md).

Naruto Shippuden, Overwatch, Deadlock, League of Legends e Devil May Cry pertencem aos seus donos e aparecem aqui só como inspiração. Este projeto não tem ligação com eles.
