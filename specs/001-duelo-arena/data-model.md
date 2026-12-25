# Modelo de dados: Duelo na Arena

Tempos em **passos** (60 por segundo), distâncias em metros. Os números são o ponto de partida: moram
em `dados/` e serão ajustados jogando.

## Lutador

| Campo | Significado | Regra |
|---|---|---|
| `posicao`, `velocidade` | onde está e para onde vai | sempre a até 11,5 m do centro; altura ≥ 0 |
| `direcao` | para onde olha | vira para o inimigo quando livre |
| `vida` | 0 a 2000 (era 1800; subiu na 011, com os combos) | nunca passa dos limites |
| `especial` | 0 a 100 | só é gasto quando o especial sai |
| `estado`, `passos_no_estado` | ver transições | um estado por vez |
| `golpe_atual`, `ja_acertou` | golpe em andamento | um golpe acerta o mesmo alvo uma vez por batida |
| `pulos_restantes` | 2 (3 no Elementos) | volta ao tocar o chão |
| `cargas_dash` | 0 a 2 | 1 carga volta a cada 45 passos |
| `recargas[3]` | passos até cada poder | nunca negativa |
| `comando_guardado` | última ação pedida cedo demais | vale por 8 passos |
| `combo_recebido` | acertos, passos preso, já bateu no muro | zera ao ficar livre |

### Estados e transições

```text
LIVRE ──golpe ou poder──> ATACANDO ──fim──> LIVRE
ATACANDO ──acertou, e a ação está em cancela_em──> ATACANDO (nova ação), DASH ou pulo (LIVRE no ar)
ATACANDO(Mergulho) ──fim do preparo──> MERGULHADO (imune, invisível) ──20 passos──> ATACANDO
LIVRE ou ATACANDO(acertou) ──especial cheio──> EM_ESPECIAL (imune) ──fim──> LIVRE
LIVRE ──defesa──> DEFENDENDO ──solta──> LIVRE (após golpe defendido, preso 8 passos)
LIVRE, DEFENDENDO ou ATACANDO(acertou) ──dash──> DASH ──fim, ou golpe a partir do passo 8──> LIVRE ou ATACANDO
LIVRE ──provoca──> PROVOCANDO ──completa──> LIVRE (+especial)
qualquer, exceto imune ──golpe comum──> ATORDOADO ──fim──> LIVRE
qualquer, exceto imune ──arremesso──> ARREMESSADO ──muro──> ARREMESSADO (quica, 1 vez por combo)
ARREMESSADO ──chão──> LEVANTANDO (imune) ──fim──> LIVRE
ATACANDO ──golpe defendido no último instante──> EXPOSTO ──fim──> LIVRE
qualquer ──vida 0──> DERROTADO
```

"No ar" é uma condição (altura > 0), não um estado: vale junto com os outros. Enquanto alguém está
EM_ESPECIAL, o especial do outro é negado e não é gasto.

## Golpe

| Campo | Significado | Regra |
|---|---|---|
| `preparo`, `ativo`, `recuperacao` | duração de cada fase | todas ≥ 1 |
| `dano` | vida tirada, somando todas as batidas | ≥ 0 |
| `atordoamento` | passos que o alvo fica preso | ≥ 0 |
| `arremesso` | velocidade para longe / para cima, em m/s | 0 / 0 = golpe comum |
| `empurrao` | metros que o alvo recua num golpe comum | ≥ 0 |
| `alcance`, `altura`, `raio` | centro da área de acerto à frente e acima do lutador, e seu tamanho | `raio` > 0 |
| `avanco` | metros que o lutador anda ao golpear | ≥ 0 |
| `pausa_impacto` | passos em que a luta congela | ≥ 0 |
| `cancela_em` | ações aceitas depois de acertar | ver abaixo |

| Golpe | Preparo / ativo / recuperação | Dano | Atordoa | Arremesso | Empurra | Alcance / altura / raio | Avança | Pausa |
|---|---|---|---|---|---|---|---|---|
| Leve 1 | 5 / 3 / 10 | 30 | 20 | — | 0,5 | 1,2 / 1,1 / 0,9 | 0,8 | 3 |
| Leve 2 | 5 / 3 / 10 | 30 | 20 | — | 0,5 | 1,2 / 1,1 / 0,9 | 0,8 | 3 |
| Leve 3 | 6 / 3 / 12 | 40 | 22 | — | 0,6 | 1,3 / 1,1 / 1,0 | 0,9 | 4 |
| Leve 4 | 9 / 4 / 20 | 70 | — | 14 / 7 | — | 1,4 / 1,1 / 1,1 | 1,2 | 8 |
| Pesado | 14 / 4 / 22 | 110 | — | 18 / 8 | — | 1,5 / 1,1 / 1,2 | 1,5 | 8 |
| Aéreo | 6 / 4 / 12 | 45 | 24 | — | 0,3 | 1,0 / 0,6 / 1,0 | 0 | 4 |

- **Cancelamentos**: Leve 1 a 3 aceitam o próximo leve, pesado, dash, pulo, poder e especial. Leve 4,
  Pesado e Aéreo aceitam dash, pulo, poder e especial. Valem do acerto até o fim da recuperação.
- **Aéreo** num alvo que está no ar o levanta a 4 m/s, e os leves 1 a 3 a 2 m/s, para continuar o combo.
- A sequência de leves também segue no fim de um golpe que errou.
- `Comando.mover` é no plano do mundo; quem lê o controle converte pelo giro da câmera.
- O combo de 4 leves MUST encaixar inteiro a partir de um acerto no primeiro passo ativo.

## Valores gerais

| Valor | Início |
|---|---|
| Vida | 2000 desde a 011 (os combos encurtaram os rounds); antes 1800. Com 1000 o round entre bots médios durava 21 s; o SC-005 pede de 30 a 75. Rever quando os poderes entrarem |
| Corrida | 8 m/s, chega ao máximo em 6 passos (12 no ar) |
| Gravidade / força do pulo | 32 m/s² / 11,5 m/s (cerca de 2 m de altura). Golpeando ou atordoado no ar, a gravidade cai a 40% |
| Parry | ver [002-parry](../002-parry/spec.md): janela de 8 passos contada do aperto |
| Dash | 14 passos a 20 m/s (cerca de 4,7 m), imune nos passos 1 a 6; aceita golpe a partir do passo 8 |
| Defesa | reduz 80% do dano; perfeita nos 6 primeiros passos. Só no chão. Soltar e apertar de novo em menos de 20 passos não dá defesa perfeita; a perfeita libera contra-ataque na hora |
| Exposto após defesa perfeita | 30 passos |
| Muro | 40 de dano, 1 vez por combo; volta com 40% da velocidade e 7 m/s para cima |
| Altura máxima | 8 m; acima disso a velocidade para cima é zerada |
| Queda de dano no combo | do 3º acerto em diante, −10% por acerto, mínimo 30%. Um golpe, poder ou especial conta como 1 acerto, com todas as suas batidas |
| Limite do combo | 15 acertos ou 150 passos preso; depois o alvo cai imune. Conferido entre ações: nunca corta um poder ou especial no meio |
| Dano contínuo | vence o round e enche o especial; não atordoa, não pausa e não conta no combo |
| Câmera | gira no máximo 270 graus por segundo |
| Pouca vida | 30% ou menos |
| Levantar | 20 passos, imune |
| Especial | +12% do dano causado, +8% do recebido, +15 por provocação (60 passos, no chão; um golpe no meio perde tudo, dano contínuo não); continua de um round para o outro |
| Partida | abertura de 60 passos, fim de round de 120; os lutadores começam a 6 m um do outro |
| Arena | raio 12 m; lutador com raio de 0,5 m |

## Poder

Golpe com `recarga`, `lutador` e, se deixar algo na arena, o `efeito` criado. Se a condição não for
atendida (Mergulho sem poça), não sai e não gasta recarga. A recarga começa quando o poder sai.

| Lutador | Poder | Recarga | Resumo |
|---|---|---|---|
| Elementos | Fogo | 300 | 60 de dano + 8 a cada 20 passos, 6 vezes |
| | Água | 420 | puxa de até 9 m; 40 de dano |
| | Terra | 420 | aviso de 18 passos no chão; 80 de dano; joga para o alto |
| Tinta | Rajada | 240 | 5 jatos de 18; cada um deixa poça de 1 m |
| | Bomba de lata | 420 | explode em 45 passos; 90 de dano; poça de 2,5 m |
| | Mergulho | 480 | some 20 passos e ataca pela poça mais perto do inimigo; 70 de dano |
| Arsenal | Escopeta | 300 | até 120 de perto, caindo com a distância; recua 3 m |
| | Marreta a jato | 420 | avança 6 m; 100 de dano; arremessa |
| | Torreta | 720 | dura 360 passos, 60 de vida, 10 por tiro a cada 30 passos |

Tempos, alcance e efeito no alvo. Fora destes valores, valem as regras de `Golpe`:

| Poder | Preparo / ativo / recuperação | Alcance / raio | No alvo |
|---|---|---|---|
| Fogo | 12 / 1 / 14 | rajada a 24 m/s por até 8 m / 0,8 | atordoa 20 |
| Água | 14 / 6 / 16 | 9 / 0,8 | puxa até 1,5 m do lutador; atordoa 26 |
| Terra | 18 / 4 / 18 | sob o inimigo, a até 10 m / 1,3 | arremessa 2 / 14 |
| Rajada | 10 / 20 / 12 | 7 / 0,6 por jato, um a cada 4 passos | atordoa 14 por jato |
| Bomba de lata | 10 / 1 / 12 | cai a até 6 m / 2,5 na explosão | arremessa 8 / 9 |
| Mergulho | 8 / 4 / 14 | poça escolhida / 1,5; ela borbulha nos 12 passos antes | arremessa 4 / 10 |
| Escopeta | 10 / 2 / 20 | cone de 4; 120 de dano até 1,5 m, caindo a 40 em 4 m | arremessa 12 / 5 |
| Marreta a jato | 16 / 10 / 22 | 1,5 / 1,3 durante o avanço | arremessa 18 / 8 |
| Torreta | 14 / 1 / 10 | tiro de até 8 m / 0,3 | dano contínuo |

| Passiva | Regra |
|---|---|
| Ar (Elementos) | terceiro pulo |
| Tinta fresca (Tinta) | dono +25% de velocidade na própria poça; inimigo −30% |
| Troca quente (Arsenal) | arma diferente até 30 passos após acertar: preparo −30% (nunca abaixo de 8 passos), dano +20% |

| Especial | Preparo / duração / recuperação | Alcance | Dano |
|---|---|---|---|
| Quatro elementos | 24 / 60 / 20 | 10 | 280 em 4 batidas |
| Explosão de tinta | 24 / 10 / 20 | toda poça própria, mais 3 m em volta do lutador | 180 a 320, conforme a tinta sob o inimigo |
| Todas as armas | 24 / 64 / 20 | 8 | 280 em 8 batidas |

O especial pode ser evitado: se o alvo estiver imune ou fora do alcance na primeira batida, as outras não
o prendem. A barra é gasta no início do preparo.

## Dados do lutador

Nome, pulos, golpes, 3 poderes, passiva, especial, `cor`, `cor_alternativa` (diferente de `cor`) e
`treino`. Com `treino` ligado, poderes, passiva e especial ficam vazios e ele não aparece na escolha.

## Efeito na arena

| Campo | Regra |
|---|---|
| `dono` | índice do lutador que criou |
| `tipo` | um de: poça, lata, rajada, pedra, torreta |
| `posicao`, `raio` | dentro da arena; `raio` > 0 |
| `passos_restantes` | ≥ 0; em 0 o efeito acaba |
| `vida` | só na torreta; em 0 ela é destruída |

Poças duram 600 passos, com no máximo 40 na arena: a mais antiga sai. Tudo some no fim do round.

## Round e Partida

- **Partida**: `ABERTURA → LUTANDO → FIM_DE_ROUND → LUTANDO... → FIM_DE_PARTIDA`; vence quem fizer 2.
- **Round**: 5400 passos (90 s), que não correm na pausa de impacto. Tempo esgotado: maior porcentagem
  de vida vence.
- **Empate**: ninguém pontua e o round é refeito. Após 2 seguidos, os dois começam com 200 de vida.

## Comando

Pedido de um lutador em um passo: `mover` (vetor de tamanho até 1, relativo à câmera), `defender`
(segurado) e as ações apertadas naquele passo: pulo, dash, leve, pesado, poder 1 a 3, especial, provocar.

## Dificuldade do bot

| | Fácil | Médio | Difícil |
|---|---|---|---|
| Atraso do que vê | 28 | 18 | 11 |
| Chance de errar a escolha | 35% | 15% | 5% |
| Tenta defesa perfeita | nunca | às vezes | com frequência |
| Tamanho do combo | 2 | 4 | 4 + poder |

Vida e dano são iguais em todas.
