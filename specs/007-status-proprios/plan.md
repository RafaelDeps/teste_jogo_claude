# Implementation Plan: Own Stats

**Spec**: [spec.md](spec.md)

- `DadosLutador`: `fator_vida`, `fator_velocidade`, `fator_dano`, `fator_dash` (recovery time, lower is faster), validated.
- Life in `Partida.preparar_round`; `Lutador.vida_maxima` is the full bar. In the decider the bar keeps the full size.
- Speed in `Lutador.corrida(g)`, used by `Movimento`, `Combate`, `Corrente` and the bot.
- Damage in the three doors every wound passes: `Combate.atingir`, `Combate.dano_continuo`, `Efeitos.ferir_quebraveis`.
- Card: `FichaLutador` draws the marks from `DadosLutador.marcas()`.
- The internal id stays `apostador` (files, tests, saves); only the shown name changes. Tools accept `sombra`.

Constitution: tests first; values only in data; no new assets. No violations.
