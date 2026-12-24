# Measurements: Sucateiro and Capoeirista

## 2026-12-24, tournaments

100 matches per pair between medium bots (margin about 10 points per pair), each new fighter against all the others with its final
values. Wins of the new fighter:

| Against | Sucateiro | Capoeirista |
|---|---|---|
| **Overall** | **54%** | **45%** |
| Sombra | 62% | 52% |
| Arsenal | 54% | 33% |
| Campea | 48% | 48% |
| DJ | 57% | 47% |
| Elementalista | 51% | 43% |
| Entregadora | 52% | 31% |
| Invocadora | 56% | 51% |
| Medica | 48% | 47% |
| Ronin | 62% | 57% |
| Tinta | 55% | 43% |
| The other new one | 58% | 42% |

- Overall target 38-62%, no pair above 70%: met by the measured numbers. The Capoeirista's worst pair (Entregadora, 69%) is within the
  margin of the limit, so it may be over it in truth.
- The Sucateiro overall was measured before the Capoeirista existed; the last row comes from the Capoeirista's tournament.
- The averages of the other ten were not redone with the two new ones in the roster. After the tournaments, the Entregadora's special
  stopped ending inside walls; the tournament arena has no blocks, so its numbers should not change, but it was not played again.

## Frames

Sucateiro, Capoeirista, Campea and DJ together, 1920x1080, RTX 3050 6GB laptop, about 1,800 frames per map:

| Map | Median | 99% | Worst | Above 16.7 ms |
|---|---|---|---|---|
| Parque | 8.1 ms | 10.8 ms | 13.8 ms | 0 |
| Drive-in | 7.8 ms | 10.7 ms | 15.7 ms | 0 |
| Porto | 8.4 ms | 10.5 ms | 12.3 ms | 0 |
| City rooftops | 7.9 ms | 10.0 ms | 12.1 ms | 0 |
| Japanese rooftops | 7.9 ms | 10.8 ms | 13.1 ms | 0 |

The coliseum was not measured with the two new ones.

## Other checks

- Silhouettes of the twelve: `docs/capturas/008/silhuetas.png`. Looked at by the author only.
- Random-input matches with all twelve: 360 with rules only, before the wall fix (which they uncovered), and 400 after it; 36 with the
  screen. No script error; what remains are known one-step contacts with a wall or with a grab.
- Body: 64,237 triangles for the Capoeirista (limit 65,000).
