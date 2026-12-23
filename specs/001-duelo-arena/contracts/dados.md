# Contrato: arquivos de equilíbrio

Recursos `.tres` da Godot, editáveis no painel ou como texto. Os campos seguem o
[modelo de dados](../data-model.md).

| Arquivo | Tipo | Conteúdo |
|---|---|---|
| `dados/geral.tres` | `DadosGerais` | movimento, defesa, combo, especial, arena, partida |
| `dados/golpes/<nome>.tres` | `DadosGolpe` | tempos, dano, alcance, arremesso, pausa, cancelamentos |
| `dados/golpes/<poder>.tres` | `DadosPoder` | tudo de `DadosGolpe` + recarga e efeito |
| `dados/lutadores/<nome>.tres` | `DadosLutador` | nome, pulos, golpes, 3 poderes, passiva, especial, cores, treino |
| `dados/bot/<dificuldade>.tres` | `DadosBot` | atraso, erro, defesa perfeita, combo |

## Validação

Um teste carrega todos os arquivos e falha se:

- algum tempo de golpe for menor que 1, ou dano, raio ou recarga for negativo;
- um lutador sem `treino` não tiver exatamente 3 poderes, 1 passiva e 1 especial;
- um lutador tiver a cor alternativa igual à principal;
- o combo de 4 leves não encaixar com os tempos dos arquivos;
- um poder tiver menos de 8 passos de aviso antes de acertar;
- a dificuldade do bot tentar mudar vida ou dano.

Os testes de regra usam valores próprios, criados no teste. Assim, ajustar o equilíbrio em `dados/` não
quebra testes de regra.
