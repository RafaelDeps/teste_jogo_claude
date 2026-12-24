# Measurements: Free Aim, Lock-on and Fights of Four

## 2026-12-23, first complete version

- **Suite**: 463 of 463.
- **SC-001, the duel did not change**: 600 bot matches, identical line by line to the ones recorded before
  (base/torneio.txt). Repeat with `ferramentas/torneio.sh 100 medio "" FILE` and `diff`.
- **SC-003**, `ferramentas/torneio_grupo.sh 500`, random fighters, 2500 matches: nobody stuck, nobody outside, no script error.
- **SC-005**, free for all: each seat wins 25% of 500 matches. 2 against 2: 48% and 52%.
- **SC-004, frames at 1920x1080 with 4 fighters, RTX 3050 Laptop**: normal fight 99% within 9.5 ms, worst 15.7 ms, 0 of 2239
  over 16.7 ms. Extreme stress (every special full, 40 puddles, six dice per throw): 99% within 15.0 ms, 6 of 1618 over.
- **Walk through the game** with fake keys and mouse: right, now with loose aim, mouse turn, Tab on and off.
- Teams against equal bots: 1 against 3 and 1 against 2 are lost by the one alone in every bot match, as expected.

| Format | Seconds per match | Seconds per round |
|--------|------------------:|------------------:|
| Duel | 107 | 44 |
| Everyone for themselves | 196 | 60 |
| 2 against 2 | 127 | 53 |
| 1 against 3 | 45 | 22 |
| 1 against 2 | 58 | 29 |
