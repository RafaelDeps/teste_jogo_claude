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
- "FORA DA META" escrito pelo `torneio.sh` usa a régua antiga, mais apertada.
- Não dizer que está equilibrado antes de ler o resultado final. Já fiz isso com o arquivo ainda vazio.
