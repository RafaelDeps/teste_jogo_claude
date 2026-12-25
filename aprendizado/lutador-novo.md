# Um lutador novo, do começo ao fim

Cada um levou de 35 a 60 minutos. O exemplo mais recente e completo é o Capoeirista (commit `890ee5f`): seguir os mesmos lugares.
Um lutador inteiro antes de começar o próximo. Só criar com spec, e spec quem pede é o usuário.

## 1. Regras, com teste antes

- [ ] `testes/regras/test_<id>.gd`: escrever e ver falhar pelo motivo certo
- [ ] `jogo/regras/poderes/<id>.gd`, com `class_name Kit<Nome>`
- [ ] ligar em `poder.gd`, `especial.gd` e, se precisar, em `efeitos.gd`, `combate.gd`, `movimento.gd`, `arena.gd`
- [ ] `dados/lutadores/<id>.tres` e um `dados/golpes/<golpe>.tres` para cada golpe
- [ ] status próprios: vida, velocidade, dano e dash diferentes dos outros
- [ ] zerar em `partida.gd` tudo que o poder guarda, para não passar de um round para o outro
- [ ] entrar na lista de `testes/regras/test_status.gd`

## 2. Bot e equilíbrio

- [ ] `testes/bot/test_bot_<id>.gd`: usa o kit inteiro, e o difícil é melhor que o fácil
- [ ] `jogo/bot/bot_poderes.gd`: quando usar cada poder e como fugir dele
- [ ] acrescentar o id em `ferramentas/torneio.sh`, rodar o torneio dele e ajustar ([equilibrio.md](equilibrio.md))

## 3. Modelo

- [ ] seguir [modelar-lutadores.md](modelar-lutadores.md); na pasta nova, criar `.gdignore`
- [ ] pinturas importadas no formato certo
- [ ] no máximo 32 mil triângulos com as armas ([como](modelar-lutadores.md#menos-triângulos-sem-ninguém-notar-009)); `test_peso.gd` confere

## 4. No jogo

- [ ] `testes/visao/test_<id>_visao.gd`, antes do código
- [ ] `jogo/visao/efeitos/<id>/<id>_visao.gd`, ligado em `efeitos_poder.gd`
- [ ] poses em `poses.gd`; se os golpes comuns forem próprios, também em `Poses.DE_QUEM`
- [ ] cenas e frase em `cenas.gd`: entrada, provocação, vitória, golpe final
- [ ] ícones em `icones.gd`, sons em `som_luta.gd` ([sons.md](sons.md))
- [ ] `corpo_ossos.gd`: ganho da cor e tudo que balança
- [ ] nas listas de `test_corpo_ossos.gd`: quem é, golpes e pano
- [ ] `Escolha.LUTADORES`; conferir se todos os cartões cabem na tela em 1080p

## 5. Combos (011)

Todo lutador tem sete, com comandos só dele. Os dados primeiro, o visual depois.

- [ ] `dados/golpes/combos/<id>/<curto>.tres` (`DadosAssinatura`) e a lista em `dados/lutadores/<id>.tres`; `test_combos_dados.gd` cobra as regras da spec
- [ ] dano: o combo do chão mais forte tem pausa e tira 15% a 40% mais que o só de leve. Medir com `muro_dano = 0`
- [ ] comando que é começo de outro prende o inimigo e não arremessa
- [ ] gesto de cada golpe em `Poses.GOLPES` e golpes comuns próprios em `DE_QUEM`
- [ ] `<id>_combo.gd`, filho de `DesenhoCombo`, ligado em `EfeitosPoder.COMBOS` com `preload`
- [ ] um som por golpe, com o nome do golpe, em `COMBOS` de `gerar_sons.py` e em `SomLuta.NOMES`
- [ ] `test_assinaturas_visao.gd` e fotos de cada golpe em quatro momentos: fim do preparo, batida, depois e volta

## 6. Conferir

- [ ] fotos: `capturar.gd ... lutador <id>`, `visual <id>` e `silhuetas`
- [ ] suíte inteira, bagunça (regras e tela) e quadros com 4 lutadores
- [ ] origem do que entrou em `docs/CREDITOS.md`, capturas em `docs/capturas/`

## O que costuma falhar

- Suíte da visão falha enquanto faltam modelo, cenas ou frase. É esperado no meio do caminho.
- O roubo do Sombra usa o especial de **todos**: `test_roubo` é o primeiro a quebrar.
- Poder que anda pode acabar dentro da parede ou em cima do vão. Testar os dois casos.
- Passiva que aumenta dano não deve valer para especial roubado.

## Lutador com dois corpos (013)

- A outra forma é outra ficha (`DadosLutador.outra`). Trocar `l.dados` troca golpes, combos, velocidade e poderes de uma vez. O que é guardado por posição (recargas) precisa de um par.
- Na tela, os dois corpos são montados antes da luta e só um aparece (`LutadorVisao.OUTRO_CORPO`). O pano do que volta precisa de `largar()`, senão atravessa a arena esticado.
- Ferramenta ou teste que usa a árvore de combos da ficha escolhida se engana quando ela vira: ler `l.dados.arvore()` na hora, ou pular a outra forma.
- Para fotografar: garantir a forma antes de cada golpe. O poder que vira deixa a próxima foto com o corpo errado.
- Página COMBOS, ícones e ensaio da cortina precisam das duas formas.

## Lutador que monta em algo (016)

- O veículo fica solto no mundo e segue o boneco; quem deita ou empina é o corpo inteiro, por `LutadorVisao.apoiar(transform)`, chamado pelo kit em `acompanhar`. Ele se desfaz sozinho no quadro seguinte.
- Empinar é girar em volta do **eixo** da roda de trás. Em volta do ponto do chão, a roda afunda.
- Caindo com o nariz para baixo, limitar o ângulo pela altura que sobra: `asin(altura / distância entre as rodas)`.
- Poder que leva alguém por um caminho fixo (volta do globo) ignora parede e borda. Conferir o espaço **ao marcar**, não durante.
- Se o lutador sobe e desce sem parar, a câmera precisa olhar para outro ponto: `EfeitosPoder.foco`.
- Uma peça do modelo por nó (guidão, cano, roda) deixa os golpes de combo usarem a peça de verdade na mão.
