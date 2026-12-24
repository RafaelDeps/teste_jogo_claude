# Implementation Plan: Six New Fighters

**Branch**: `001-duelo-arena` | **Date**: 2026-12-23 | **Spec**: [spec.md](spec.md)

## Summary

One kit file per fighter in jogo/regras/poderes/, one data file per power, one visual file per kit, one body made with the
workshop in arte/modelos/lutadores/oficina/, as in the last two fighters.

## Constitution Check

I and II: rules and bot with tests before any drawing. III: measured with four. V: one fighter whole before the next.
VII: bodies are made here. No violations.

## Design

- **Beasts and speaker**: `Efeito.Tipo.FERA` and `CAIXA`, with life, broken like the turret. A beast walks on the floor of the
  map, has steps of warning, bite and rest, and chooses the marked enemy or the target of its owner.
- **States on the body**: `Lutador.lento`, `veneno`, `marca`, with who caused them; `Condicoes` counts them down and applies
  poison through `Combate.dano_continuo`, which credits the owner.
- **Two seconds before** (Scratch): `Luta.rastro` keeps the last 120 places of each fighter, only when a DJ is in the fight.
- **Hold**: states `AGARRADO` and `AGARRANDO`; the held one is carried by the holder and cannot act.
- **Specials**: through `Especial.agir`, one branch per name, so the Gambler can steal them.
- **Bot**: ranges in the data (`bot_de`, `bot_ate`, `bot_combo`); extra readings only for beast, stance and shortcut.

## Order inside each fighter

Tests, rules, data, bot, tournament, body, poses, effects, sounds, captures.
