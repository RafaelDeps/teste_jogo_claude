# Guia de validação: Duelo na Arena

## Preparo

Godot 4.8 no terminal como `godot`. Nada mais é necessário para jogar ou testar.

## Rodar

```bash
./testar.sh
```

```bash
godot --path .
```

O primeiro comando roda todos os testes sem abrir janela e termina com 0 falhas. O segundo abre o jogo.

## Etapa 1a: luta crua

1. Pular duas vezes, dar dash no chão e no ar. Esperado: resposta imediata, 2 cargas de dash.
2. Emendar 4 golpes leves. Esperado: o último arremessa.
3. Cancelar um golpe que acertou em dash e continuar batendo.
4. Defender no último instante. Esperado: sem dano, e o bot fica exposto.
5. Arremessar o bot no muro. Esperado: dano extra, e ele quica.
6. Passar por cima do bot. Esperado: a câmera acompanha sem tranco.
7. Vencer 2 rounds.
8. **Porta da sensação**: o usuário joga 5 partidas e diz se está gostoso. Nada de arte ou telas antes.

## Etapa 1b: história inteira

1. Escolher a dificuldade, pausar e voltar.
2. Desligar o controle no meio da luta. Esperado: o jogo pausa e avisa.
3. Pedir revanche. Esperado: nova luta em até 5 segundos.
4. **Porta de saída**: o usuário confirma.

## Etapas 2 a 4: lutadores

Para cada lutador, conferir cada cenário da história correspondente na [spec](spec.md), usar os três
poderes no mesmo combo e soltar o especial. No fim da etapa 4, rodar o torneio de bots: nenhum confronto
entre lutadores diferentes passa de 60%.

## Etapa 5: show

1. Entradas de até 4 segundos, que podem ser puladas.
2. Provocar com e sem ser atingido.
3. Música mais intensa com pouca vida; câmera lenta no último golpe.
4. Mostrar as três silhuetas a pessoas de fora: 9 em 10 respostas certas.

## Desempenho, em toda etapa

Medir uma partida inteira a 1080p, com especiais. Repetir na cena de estresse com os dois
efeitos de especial. Esperado: 99% dos quadros em até 16,7 ms. Desligar a
sincronia vertical na medição para enxergar a folga real.

## Referências

[Regras](contracts/regras.md) · [Dados](contracts/dados.md) · [Controles](contracts/controles.md) ·
[Modelo de dados](data-model.md)
