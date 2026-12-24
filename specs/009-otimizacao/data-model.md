# Data Model: Lighter and Smoother Game

Nothing here changes the rules of the fight or the data of the fighters.

## Store (`Estoque`)

What stays in memory while the game is open.

| Field | Meaning | Rule |
|---|---|---|
| `caminhos` | files to load, found by folder | every fighter, weapon, beast, map, painting, sound, screen and data file; never `guardados/` |
| `guardado` | path to loaded resource | filled once, never emptied while the game is open |
| `pronto` | 0 to 1 | only grows; moves the bar of the loading screen |

States: empty, loading, ready. Asking for something before it is ready loads it on the spot, so tools and tests work without the screen.

## Preparation mark (`PreparationMark`, `user://preparo.cfg`)

| Field | Meaning | Rule |
|---|---|---|
| `jogo` | version of the drawing programs (hash of the shader files) | a difference asks for a new preparation |
| `placa` | graphics chip and driver version | same |

Missing or unreadable file: prepare again. It is written only at the end, so closing in the middle does not count as done.

## Recorded match (`RecordedMatch`, `testes/regras/partidas/*.json`)

Proof for FR-006, recorded before any change.

| Field | Meaning |
|---|---|
| `lutadores`, `formato`, `mapa`, `semente`, `passos` | how to play it again; all required |
| `resumos` | `Luta.resumo()` (everybody, effects and chance) every 60 steps and at the end |

One per fighter at least, some on maps with gaps, one with 4. The replay must be equal in all of them.

## Polygon budget

| Model | Today | Limit |
|---|---|---|
| Fighter with weapons | 60-71 thousand | 32 thousand (weapons at most 4) |
| Beasts, whole file | 77 thousand | 40 thousand |
| Park, drive-in, port, Japanese roofs | 30-39 thousand | 25 thousand |
| City roofs, coliseum, effects | 13-20 thousand | stay as they are |
