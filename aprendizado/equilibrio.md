# Equilíbrio

## Metas

- Cada lutador vence entre 38% e 62% no geral, e nunca mais de 70% contra um só.
- Olhar nos níveis médio **e difícil**. No médio estava tudo certo, e no difícil o Sucateiro vencia 67% e o Capoeirista 34%.
- Round de 30 a 75 segundos.
- Bot não joga como gente. O torneio é um alarme; a palavra final é do usuário jogando.

## Como medir

```bash
ferramentas/torneio.sh 100 medio "" saida.txt
```

- Argumentos: lutas por par, nível, só este lutador (vazio = todos), arquivo.
- 66 pares x 100 lutas no médio levam uns 18 minutos. Só um lutador, com 60 lutas, leva 1 ou 2.
- Tabela par a par: `python3 -I aprendizado/scripts/tabela.py saida.txt`. Arquivos a mais substituem os pares repetidos, então dá para medir só quem mudou.
- Mudar status: `python3 -I aprendizado/scripts/status.py id,vida,velocidade,dano,dash`.
- Medir numa cópia (`aprendizado/scripts/copiar.sh`), para poder mexer no projeto enquanto isso.

## O que os números ensinaram

- Com 60 lutas o erro é de uns 13 pontos para cada lado, com 100 uns 10 e com 300 uns 6. A Invocadora parecia 70% em 100 lutas e era 63% em 300.
- 1% a mais no `fator_dano` dá cerca de 1 ponto de vitória no geral.
- Lutador novo quase sempre nasce longe da meta: a Campeã começou em 24% e o Capoeirista em 12%. Precisa de duas ou três rodadas.
- Correção exagerada é comum: o Sucateiro foi de 73% para 42% e depois voltou ao meio. Mudar menos por vez.
- Mexer primeiro no poder que mais pesa, visto no dano por round. Vida e dano gerais só no fim.
- Lutador com pouco uso de um poder pode ser fraqueza do bot, não do lutador.
- Mudou uma regra geral (parry da 010): o médio passou de primeira e o difícil não. O bot difícil apara 90% do que dá para aparar, então cresce quem fere com golpe que não se apara (Tinta, Médica). Medir sempre os dois níveis.
- 5 a 6% de dano geral a menos mexeu de 6 a 12 pontos no lutador, somando com a mudança dos vizinhos. É mais que "1 por 1".
- Par com 72% em 100 lutas virou 67% em 300. Antes de mexer por causa de um par, repetir com 300: `torneio.gd -- a b nivel primeira quantas`, em 4 pedaços ao mesmo tempo, leva menos de um minuto.
- `torneio.sh` sai com erro quando algo está fora da régua antiga: não usar `&&` depois dele.
- "FORA DA META" escrito pelo `torneio.sh` usa a régua antiga, mais apertada.
- Não dizer que está equilibrado antes de ler o resultado final. Já fiz isso com o arquivo ainda vazio.
- Os combos (011) encurtaram os rounds: golpe próprio tira mais e enche mais o especial, e o especial vira a maior fonte de dano. Olhar a duração junto com a vitória.
- Mexer nos status do Sombra tem limite: ele tem que ser o de maior dano e menor vida de todos (`test_status.gd`, pedido do usuário). Ajustar vida e dano juntos.
- Contagem pequena num teste (11 provocações contra 11) passa ou falha por sorte. Aumentar a amostra em partes ao mesmo tempo, nunca afrouxar o limite.
- Combos dos doze (011): a primeira rodada, com 20 lutas por par nos dois níveis, já mostrou quem estava longe (Capoeirista 78%, DJ 23%). Rodada curta para achar, 100 para conferir, 300 só nos pares duvidosos.
- Quem só tem um comando sem pausa (DJ) fica fraco no bot médio, que não usa a pausa, e normal no difícil. Mexer no golpe que o nível fraco usa, não no lutador inteiro.
- Round curto para todos: subir a `vida` de `geral.tres` (1800 para 2000 na 011), não descer o dano de um por um.
- Bot difícil muito pior que o médio (013: 55% contra 37%): medir por segundo, em cada forma, quanto ela dá, quanto toma e quantas vezes fica aberta. Quem não apara sofre muito mais no difícil, porque lá quase todo golpe é aparado.
- Poder que demora a cair (a boca) acerta 1 em 4 no susto e 7 em 10 em quem está caindo. Ensinar o bot difícil a emendar valeu 8 pontos; **guardar** só para essa hora piorou, porque o especial quase não saía.
- Fraqueza de forma se resolve na forma (couro, soltar antes), não nos status gerais, que mexem nos dois níveis juntos.

- Quem paga com vida (018): o que mais mexe no resultado é quanto a vida demora a sumir (`ESCORRE`) e quanto volta por golpe (`VOLTA`), não o dano. Baixar os custos em 10% a 15% levou o pior confronto de 18% para 43%.
