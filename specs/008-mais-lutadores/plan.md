# Implementation Plan: Two More Fighters

**Branch**: `001-duelo-arena` | **Date**: 2026-12-24 | **Spec**: [spec.md](spec.md)

## Summary

Same recipe as [006-elenco](../006-elenco/plan.md): one kit file per fighter in jogo/regras/poderes/, one data file per power, one
visual file per kit, one body made with the workshop in arte/modelos/lutadores/oficina/.

## Constitution Check

I and II: rules and bot with tests before any drawing. III: measured with four. V: one fighter whole before the next. VII: bodies
and sounds are made here. No violations.

## Design

- **Pieces**: `Efeito.Tipo.SUCATA`, with phases flying, lying, coming back. Coming back, each one keeps its own list of who it hurt.
- **Plating**: `Lutador.chapas` and `chapas_passos`. Tested in `Combate.atingir` and in the shot, before life is taken; does not
  stop a grab nor a special.
- **Magnet**: the enemy gets a push towards him (`recuo`), never a state that holds.
- **Press**: `Efeito.Tipo.PRENSA`, a shadow that counts down and hits once.
- **Ginga**: `Lutador.ginga` (count) and `ginga_golpe` (last move), read where the damage of a hit is worked out.
- **Roda**: `Efeito.Tipo.RODA`; inside it, positions are kept within the circle in the arena step.
- **Bot**: ranges in the data; extra readings only for the magnet (is somebody on the way of a piece?) and for the shadow.

## Order inside each fighter

Tests, rules, data, bot, tournament, body, poses, effects, sounds, captures.
