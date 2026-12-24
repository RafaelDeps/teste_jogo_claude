# Quickstart: checking the lighter game

Plugged in, nothing else heavy open, and the game window left alone while it measures. Numbers to compare with: [research.md](research.md).

## Rules untouched (SC-006)

```bash
./testar.sh
```

Everything passes, recorded matches included.

## Hitches and limit (SC-001, SC-003, SC-005)

```bash
godot --path . -s ferramentas/passeio.gd
```

It walks through the whole game and prints, for each moment, frames per second, the longest frame and how many passed 25 and 50 ms.
Expected: never above 61 per second, none above 50 ms outside the loading screens, opening within 10 s (longer only when it has to prepare the effects) and fight within 5 s. With `todos`
at the end it plays the 10 matches of SC-003. With `frio` it does the same as a new computer would, without touching the real caches.

## Energy (SC-002)

```bash
godot --path . -s ferramentas/energia.gd
```

Expected: at most 35.8 W in the duel and 41.6 W in the fight of 4 (today 59.7 and 59.5).

## Reaction (FR-007)

```bash
godot --path . -s ferramentas/medir_quadros.gd -- resposta
```

Expected: worst within 50 ms for attack, jump and dash.

## Models (SC-004)

```bash
python3 -I ferramentas/contar_triangulos.py
```

Expected: every line within the limit of [data-model.md](data-model.md). Then look at the before and after pictures of each fighter in
`docs/capturas/009/`, at fight distance and up close.

## The user (SC-007)

Play for 15 minutes: fans, hitches in the menus, start of the fight, look of the fighters.
