# Contrato: regras da luta

Fronteira entre a simulação (`jogo/regras`) e o resto do jogo.

## Uso

```gdscript
var luta := Luta.new(config, semente)          # ConfigLuta: lutadores e valores
luta.avancar(comando_a, comando_b)             # exatamente um passo de 1/60 s
luta.lutadores[0].vida                         # leitura livre do estado
luta.eventos                                   # o que aconteceu neste passo
luta.resumo()                                  # número que identifica o estado inteiro
```

## Garantias

1. `avancar` é o único jeito de mudar o estado. A camada visual só lê.
2. Mesma configuração, semente e comandos produzem o mesmo `resumo()` em cada passo.
3. Não usa nós, tela, som, controle, relógio nem sorteio global.
4. Comando impossível é guardado por 8 passos ou ignorado. Nunca causa erro.
5. A ordem de A e B não dá vantagem: os acertos do passo são calculados para os dois antes de serem
   aplicados. Dois golpes no mesmo passo acertam ambos.
6. Só um especial por vez: vale o que começou primeiro. No mesmo passo, a semente decide. O outro não é
   gasto.
7. Um golpe, poder ou especial conta como um acerto no combo, com todas as suas batidas. Dano contínuo
   não conta.

## Ordem de um passo

1. Guardar os comandos novos.
2. Se há pausa de impacto, contar e encerrar o passo.
3. Atualizar recargas, cargas e duração dos efeitos.
4. Trocar estados e iniciar ações.
5. Mover, aplicar gravidade, chão, muro e separação entre os corpos.
6. Achar todos os acertos e só então aplicar.
7. Conferir fim de round e de partida.

## Eventos

Cada evento tem `tipo`, `quem`, `posicao` e `forca`.

| Tipo | Quando |
|---|---|
| `PULO`, `DASH`, `ATERRISSOU` | movimento |
| `GOLPE_INICIOU` | começo do preparo, usado como aviso |
| `ACERTO`, `DEFENDIDO`, `DEFESA_PERFEITA` | resultado do golpe |
| `DANO_CONTINUO` | queimadura ou tiro de torreta |
| `BATEU_NO_MURO`, `ESCAPOU_DO_COMBO` | arremesso e limite |
| `PODER_SAIU`, `PODER_NEGADO`, `ESPECIAL_SAIU` | poderes |
| `EFEITO_NASCEU`, `EFEITO_ACABOU` | poças, lata, torreta |
| `PROVOCOU`, `PROVOCACAO_FALHOU` | provocação |
| `ROUND_COMECOU`, `ROUND_ACABOU`, `PARTIDA_ACABOU` | partida |

A lista vale só para o passo atual e é trocada no próximo.

## Bot

```gdscript
var bot := Bot.new(dificuldade, semente)
var comando := bot.decidir(luta, 1)            # 1 = índice do lutador que ele controla
```

O bot só lê o estado atrasado pela dificuldade e devolve um `Comando` igual ao do jogador.
