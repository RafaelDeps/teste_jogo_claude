# Sons e músicas

- Tudo é gerado do zero: `gerar_sons.py` (golpes e poderes), `gerar_ambiente.py` (fundo dos mapas) e `gerar_musica.py`, em `ferramentas/`.
- Uso: `blender -b --factory-startup -P ferramentas/gerar_sons.py -- PASTA`. Roda no Blender porque o Python dele já tem numpy.

## Acrescentar um som

1. Pôr a receita **no fim** de `SONS`. O sorteio é em sequência: no meio, todos os sons antigos mudam.
2. Gerar numa pasta provisória e comparar com `arte/sons`. Os antigos têm que sair idênticos.
3. Copiar só os novos e importar na Godot.
4. Pôr o nome em `NOMES` (e em `VERSOES`, se houver mais de uma) em `som_luta.gd`.

## O que aprendemos

- Som bom de golpe junta corpo grave, estalo e textura, com um resto de sala.
- O começo do som é o que dá o impacto. Saturar várias vezes comeu o ataque: ajustar o volume e saturar uma vez só.
- `test_sons.gd` cobra volume dentro do limite e pontas sem estalo.
- Em teste, a Godot entrega o som já comprimido. Para ler os valores: `AudioStreamWAV.load_from_file`.
- Som de golpe começa no início do preparo, então a pancada fica atrasada `preparo / 60` segundos. Um script que acha os 20 ms mais fortes mostra os que batem fora da hora.
- Nome de função repetido em `gerar_sons.py` troca o som antigo sem avisar. Procurar repetidos antes de gerar.
- A música tem duas camadas do mesmo tamanho, calma e aperto.
- **Ninguém confirmou os sons de ouvido ainda.** O teste automático não diz se é bom: quem julga é o usuário, de fone.

- Motor de dois cilindros (`motor`): o segundo estouro vem a 0,38 da volta, não no meio. É isso que dá o galope. O giro vai por uma lista de estouros por segundo.
- Gerar em pasta separada e copiar só os arquivos novos: os antigos saem quase iguais, e copiar tudo suja o commit.

- **Antes de dar nome a um som novo, ver se já existe em `arte/sons`** (018: `muro` já era a pancada na parede, e o novo ia tomar o lugar dele sem aviso).
- Voz de homem gritando: `gutural_`, com boca mais aberta que a da fera e uma oitava abaixo por baixo. Muita gente: vinte gargantas em notas diferentes, nunca uma só mais alta.
