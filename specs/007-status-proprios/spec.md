# Feature Specification: Own Stats for Each Fighter

**Created**: 2026-12-24 | **Status**: Approved in chat (the user asked for it and left the values to the author)

**Input**: "coloque todos eles com status diferentes, incluindo os antigos [...] pode definir do jeito que você achar melhor,
o apostador troque o nome para sombra, ele será um personagem que causa muito dano mas tem menos vida, compensando com uma
velocidade maior"

## User Stories

### US1 - Each fighter feels different before any power (P1)
Every fighter has its own life, run speed, damage and dash recovery.
1. **Given** two different fighters, **Then** at least two of their four stats differ.
2. **Given** a fighter with more damage, **When** any hit, power, burn or poison of theirs lands, **Then** it hurts by that much more.
3. **Given** the final round after two draws, **Then** both start with the same low life, whatever their stats.

### US2 - The Gambler becomes Sombra (P1)
1. **Then** every text on screen says SOMBRA. Mask, dice, cards and chain stay.
2. **Then** among the first five he has the highest damage, the lowest life and the highest speed.

### US3 - I see the stats when choosing (P2)
1. **Given** the selection screen, **Then** the card shows life, speed, damage and dash, five marks each.

## Requirements

- **FR-001**: Stats are factors over the general values (1.0 = general), kept in the fighter data file.
- **FR-002**: Every life bar is full at full life, whatever the total.
- **FR-003**: Factors stay between 0.7 and 1.4; speed between 0.85 and 1.25.
- **FR-004**: The bot reads the real speed and life of each fighter.
- **FR-005**: New fighters (006) are born with their own stats.

## Success Criteria

- **SC-001**: Tournament with every pair: no fighter above 62% overall, no pair above 70%.
- **SC-002**: No two fighters share the same four stats.
