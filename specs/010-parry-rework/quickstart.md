# Quickstart: checking the new parry

## Rules

```bash
./testar.sh testes/regras/test_parry.gd
```

```bash
aprendizado/scripts/suite.sh
```

Expected: everything passes. `test_parry.gd` presses G in each of the 15 steps before a hit (SC-001) and defends 1,000 hits without a single parry (SC-004).

## Look (SC-003)

Pictures of the twelve in defense and in parry, side by side, with `ferramentas/fotografar.gd` in the new mode `parry`. Whoever looks must tell them apart without the panel.
Then a frame-by-frame sequence of one attempt: blue goes out exactly when the window ends.

## Bots and balance (SC-005, SC-006, SC-007)

```bash
./testar.sh testes/bot/test_bot_parry.gd
```

```bash
ferramentas/torneio.sh 100 medio
```

```bash
ferramentas/torneio.sh 100 dificil
```

Expected: 0.5 to 3 parries per medium round, rounds between 30 and 75 s, every fighter between 38% and 62%. The tournaments take about 18 minutes each and run on a copy.

## Weight (SC-008)

`ferramentas/passeio.gd -- quatro` stays without frames above 50 ms, and `ferramentas/medir_quadros.gd -- resposta`, which now also presses G, shows at most 50 ms.

## The user (SC-002, SC-009)

```bash
godot --path /home/rafael/jogo_claude
```

1. In 10 attempts on purpose, after 2 minutes of practice, at least 6 parries.
2. Hold Ctrl against common attacks (no life lost) and against powers (orange piece on the bar).
3. F still releases the special; G only parries.
4. Five fights: is the parry good to use, is the chip damage right?
