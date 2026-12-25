# Contract: commands and what each layer can expect

## Grammar of a command

```text
comando = [ "ar: " ] toque { " " [ "... " ] toque }
toque   = "L" | "P"
```

- `L` light, `P` heavy, `...` pause before the next press. A command never starts or ends with a pause.
- In the documents in English heavy is written H; in the data and on the screen, P.
- Examples: `"L L L L"`, `"L ... L L"`, `"P ... P"`, `"ar: L ... P"`.

## Buttons

| Press | Keyboard and mouse | Controller |
|---|---|---|
| Light | left button of the mouse | X |
| Heavy | right button of the mouse | Y |

No new key. Parry (G), special (F) and defense (Ctrl) do not change.

## Rules → who asks

| Call | Answer |
|---|---|
| `Combos.pedir(luta, l, acao)` | node that comes out with this press now, or none if the fighter cannot attack |
| `Combos.esperando(l)` | is there a pause open to be used? |
| `Combos.contar(luta, l)` | one step of the wait, the event and the hold of the enemy |
| `Combos.largar(l)` | ends the combo |
| `DadosLutador.arvore()` | the tree, always the same object |

Promises:

1. Same seed and same presses give the same fight.
2. When a light or heavy is pressed and the fighter can attack, an attack always comes out.
3. Canceling always ends: it goes deeper into the tree, and leaves the list only once, by a heavy after lights.
4. The hold of the pause never goes beyond the limits of the combo.
5. A fighter without a list behaves as today, step by step, except for the slack of 4 steps after an attack.

## Rules → picture and sound

| Event or state | Picture | Sound |
|---|---|---|
| `GOLPE_INICIOU` with a name | movement from the first step | of the signature attack |
| `RITMO_ABRIU`, only for the player's fighter | flash of 0.1 s, never blue | click |
| `golpe_atual` is `DadosAssinatura` | effect and weapon of the kit | |
| attack ended or was interrupted | weapon goes back, energy goes out | |

The picture never decides anything: turning it off does not change the fight.

## List on the screen

Pause → COMBOS. Seven lines: name, buttons, bar for the pause, marks NO AR, SOBE, DESCE. Back with Esc or the controller's back button. Shows the fighter of the player.
