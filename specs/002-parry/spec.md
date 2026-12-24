# Feature Specification: Parry

**Feature Branch**: `001-duelo-arena` (same working branch) | **Created**: 2026-12-22 | **Status**: Ready
**Changed by**: [010-parry-rework](../010-parry-rework/spec.md) on 2026-12-24: own key (G), new window, miss and opening. FR-001, FR-002, FR-005 and FR-009 below are history.
**Input**: "I want a parry mechanic in the game", refined with the user: same button as defense, reward for
timing, works in the air, projectiles go back, specials cannot be parried.

Extends FR-007 of [001-duelo-arena](../001-duelo-arena/spec.md) ("perfect defense"), which becomes the parry.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Turn the fight with timing (Priority: P1)

The player taps defense right before a hit lands. The hit does nothing, the attacker is left open, and the
player gets resources to start a counter-attack at once.

**Why this priority**: it is the mechanic itself; every other story decorates or extends it.

**Independent Test**: fight a dummy that repeats one attack and parry it, too early, on time and too late.

**Acceptance Scenarios**:

1. **Given** a fighter not defending, **When** defense is pressed up to 0.13 s before a hit lands, **Then** no
   damage is taken, the attacker is exposed for 0.5 s, and the fighter can act immediately.
2. **Given** a successful parry, **When** it resolves, **Then** the fighter gains 10 special and 1 dash charge,
   never above their limits.
3. **Given** defense pressed earlier than the window and held, **When** the hit lands, **Then** it is a normal block.
4. **Given** defense tapped repeatedly, **When** a hit lands less than 0.33 s after the previous release, **Then**
   there is no parry.
5. **Given** a successful parry, **When** the fighter presses defense again at once, **Then** the next parry is
   available without the wait of scenario 4.
6. **Given** a fighter in the air, **When** defense is pressed right before a hit, **Then** it is parried as on the
   ground; outside the window there is no air block and the hit lands in full.

### User Story 2 - Feel it and see it (Priority: P1)

A parry is the loudest moment of a normal exchange: the fight freezes for an instant, flashes, rings and shows
"PARRY!".

**Why this priority**: an unrewarding parry is a parry nobody uses (Principle I).

**Independent Test**: watch a parry and a block side by side and tell them apart without looking at life bars.

**Acceptance Scenarios**:

1. **Given** a parry, **When** it happens, **Then** freeze, flash, camera shake, its own sound and the callout
   appear in the same instant, and the callout is gone in under 1 s.
2. **Given** a block, **When** it happens, **Then** none of the parry signals appear.

### User Story 3 - Parry powers (Priority: P2)

Flying shots go back to the shooter. Melee powers leave the attacker open. Ground and area attacks and specials
must be dodged instead.

**Why this priority**: needs the powers of 001 (stories 2 to 4) to exist.

**Independent Test**: parry one projectile, one melee power, one area power and one special.

**Acceptance Scenarios**:

1. **Given** a projectile, **When** it is parried, **Then** it flies back to the shooter with the same damage and
   can hit, be blocked or be parried again.
2. **Given** a volley, **When** the first shot is parried and defense stays held, **Then** the window restarts, so
   the whole volley can be parried.
3. **Given** an attack marked as not parryable, **When** defense is pressed on time, **Then** it is a normal block
   on the ground and a full hit in the air.

### User Story 4 - A bot that parries (Priority: P2)

Easy never tries, medium does it now and then, hard does it often.

**Independent Test**: count parries per minute for each difficulty in simulated fights.

**Acceptance Scenarios**:

1. **Given** equal opponents, **When** 20 rounds are simulated per difficulty, **Then** hard parries at least twice as
   often as medium, and medium parries more than easy.

### Edge Cases

- Both hits land on the same step and both fighters are parrying: impossible, a parrying fighter is not attacking.
- Defense pressed while recovering or stunned: the window counts from the press, not from when control returns, so
  holding the button never grants a free parry.
- Defense pressed during the impact freeze: counts from the first step after the freeze.
- Air stance ends on landing with the button held: continues as a normal ground block.
- The shooter was defeated or the round ended before the returned projectile arrives: it disappears.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Parry MUST use the defense button, with no new control.
- **FR-002**: A hit landing up to 8 steps (0.13 s) after a fresh press MUST be parried: zero damage, no stun.
- **FR-003**: A parried melee attacker MUST be exposed for 30 steps; the defender MUST be free at once.
- **FR-004**: A parry MUST grant 10 special and 1 dash charge, within limits.
- **FR-005**: The window MUST count from the press. A press less than 20 steps after the last release MUST NOT open a
  window, except right after a successful parry.
- **FR-006**: Parry MUST work in the air; blocking MUST NOT.
- **FR-007**: Parried projectiles MUST return to the shooter with unchanged damage.
- **FR-008**: Every attack MUST declare whether it can be parried. Ground, area and special attacks cannot.
- **FR-009**: A successful parry MUST restart the window while the button stays held.
- **FR-010**: A parry MUST have its own freeze, flash, shake, sound and callout, distinct from a block.
- **FR-011**: Bots MUST parry only through the same commands as a player. Easy MUST NOT try on purpose.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every attack of the training dummy can be parried by pressing in any of the 8 steps before the hit.
- **SC-002**: In simulated medium-bot rounds, parries happen between 0.2 and 3 times per round on average.
- **SC-003**: Average round time stays between 30 and 75 s (001 SC-005).
- **SC-004**: The user plays 5 fights, lands parries on purpose and approves the feel.

## Assumptions

- Numbers are starting points, live in the balance data and will be tuned by playing.
- No penalty beyond the lockout for a missed parry: the user chose the defense button over a riskier separate one.
- Projectiles, area powers and specials arrive with 001; story 3 is completed together with them.
