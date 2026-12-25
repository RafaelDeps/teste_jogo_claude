# Feature Specification: Maldita, the Cursed One

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-24

**Status**: Idea approved by the user on the night of 2026-12-24; the details below are the author's and the user still has to
play with her.

**Input**: User description (translated): "a cursed one who turns into a monster in the middle of the fight (two ways of
fighting in one)"; "you can make her a woman in the hot mess style, similar to Silver from Deadlock".

Follows the kit of [001](../001-duelo-arena/spec.md), FR-001 to FR-006 of [006](../006-elenco/spec.md), own status
([007](../007-status-proprios/spec.md)), weight ([009](../009-otimizacao/spec.md)), parry
([010](../010-parry-rework/spec.md)) and seven combos by order and rhythm ([011](../011-rhythm-combos/spec.md)).

## Who she is

A woman of about 27 who looks like the morning after: long choppy bleached hair with dark roots, never combed, make-up smudged
around tired eyes, closed mouth with a half smile. A worn wine-coloured fur coat falling off one shoulder, a torn black tank
top, ripped jeans, boots that are not a pair, and a bandaged forearm that glows red through the cloth. Around her neck, a collar
of bone she cannot take off. **The beast**: taller, bent forward, ash-coloured hide cracked with embers, long arms with claws of
bone, a skull with ram horns over the face, and the same hair, now a mane. The reference is only a mood: no shape, name, weapon
or power of anybody else's character.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Lose control, get it back (Priority: P1)

The player fights as the woman, fills the anger by hitting and being hit, and chooses when to let the beast out.

**Independent Test**: fill the anger, change, fight as the beast until it ends, and change back.

**Acceptance Scenarios**:

1. **Given** anger of at least a third, **When** the player uses **Surto** (outburst), **Then** she becomes the beast with a
   blast that pushes who is near, and the common attacks, powers, combos, speed and body are now the beast's.
2. **Given** less than a third, **When** the player uses it, **Then** nothing happens and the panel shows why.
3. **Given** the beast, **When** time passes, **Then** the anger drains, each hit that connects gives a little back, and at zero
   she is herself again, open for an instant.
4. **Given** the beast, **When** the player presses the same power, **Then** she comes back to herself at once, without the open
   instant, and keeps what was left of the anger.
5. **Given** the beast, **When** the player presses defense or parry, **Then** she growls and does not defend.
6. **Given** any change, **When** it happens, **Then** life and special stay as they were.
7. **Given** the end of a round, **When** the next begins, **Then** she is the woman and the anger is zero.

### User Story 2 - Two kits (Priority: P1)

| | Woman: far and slippery | Beast: near and brutal |
|---|---|---|
| Power 1 | **Rasgo** (tear): three red claw cuts fly forward | **Bote** (pounce): leaps on the enemy and knocks them down |
| Power 2 | **Coice** (kick): kicks the enemy away and slides back | **Uivo** (howl): a ring that hurts little and slows down |
| Power 3 | **Surto** (outburst): turns into the beast | **Voltar a si** (come back): turns into the woman |
| Passive | **Maldição** (curse): the anger above | the same |
| Special | **A Fome** (the hunger): a giant mouth of bone opens in the ground under the enemy after a mark, and closes | the same |

**Acceptance Scenarios**:

1. **Given** an enemy out of reach, **When** the beast pounces, **Then** she lands on them, or on the edge if there is a gap.
2. **Given** the mark of the mouth, **When** the enemy leaves it in time, **Then** nothing hits them.
3. **Given** the special used by the woman, **When** it connects, **Then** the anger fills up.
4. **Given** a recharge running, **When** she changes, **Then** each form keeps its own.

### User Story 3 - Two sets of combos (Priority: P2)

1. **Given** each form, **When** the player opens COMBOS, **Then** they see seven commands of the woman and seven of the beast.
2. **Given** the same buttons, **When** used in each form, **Then** the attacks look, sound and hit differently: the woman
   scratches, kicks and uses the coat and the chain of the collar; the beast bites, tears, headbutts and stomps.

### Edge Cases

- Hit in the middle of the change: it stops and nothing is spent.
- The Sombra steals the special: the mouth is the same; no anger for him.
- Both on a slot of recharge shown on the panel: icons change with the form.
- Beast at zero in the middle of an attack or in the air: finishes it first, then comes back.
- Two Malditas in the same fight: each one with her own form.
- Bots: change when the anger is good and the enemy is near; never keep pressing defense as the beast.

## Requirements *(mandatory)*

- **FR-001**: FR-001 to FR-006 of 006-elenco MUST hold for both forms.
- **FR-002**: The form MUST be told apart at a glance: silhouette at least 15% taller or wider, and different posture.
- **FR-003**: The anger MUST be seen on her body (cracks and collar glowing more) and on the panel.
- **FR-004**: The mark of the mouth MUST be seen for at least 40 steps before it closes.
- **FR-005**: The change MUST be deterministic, like every rule.
- **FR-006**: Each form MUST have exactly seven commands that obey the rules of 011.
- **FR-007**: Neither form may be stronger as a whole: the beast hits harder and runs faster, but cannot defend.
- **FR-008**: Only one body is drawn at a time, each within the triangle limit.
- **FR-009**: Everything on the screen in Brazilian Portuguese.

## Success Criteria *(mandatory)*

- **SC-001**: Tournament of bots, medium and hard: 38% to 62% overall and at most 70% against one.
- **SC-002**: In those fights she spends between 25% and 60% of the time as the beast.
- **SC-003**: Silhouettes of both forms are told apart from the other twelve and from each other.
- **SC-004**: 60 frames per second at 1080p with her in a fight of four, the change included, no frame above 25 ms.
- **SC-005**: The user plays, likes her, and says she is not a copy of anybody.

## Assumptions

- Name on the screen: MALDITA, until the user picks another. No lore.
- She appears with the TESTE label until the user approves her.
- Life and dash are the same in both forms; speed and damage change.
