# Feature Specification: Parry on its own key and chip damage

**Feature Branch**: `001-duelo-arena` (same working branch)

**Created**: 2026-12-24

**Status**: Done, played and approved by the user on 2026-12-24

**Input**: User description: "Rework of the parry. Today it is too hard to do, and you cannot tell when someone is defending or trying a parry. It
moves to a new key, F, with effects of its own, such as a blue energy on the character. It leaves the defense, which keeps its default control. Along with it
comes chip damage: abilities that hit a defending character still take part of their damage, to encourage the parry."

Replaces the control, window and lockout rules of [002-parry](../002-parry/spec.md) (FR-001, FR-002, FR-005 and FR-009) and the damage of a
defended hit in [001-duelo-arena](../001-duelo-arena/spec.md) (FR-005). What a successful parry gives stays the same.

## How it is today

| Point | Today | Why it bothers |
|---|---|---|
| Control | the same button as the defense | trying a parry and defending are the same gesture |
| Time to get it right | 0.13 s before the hit | too short; an early press silently becomes a defense |
| Trying again | nothing happens for 0.33 s after letting go of the defense | the player does not know that the attempt did not count |
| Look | same pose as the defense; the defended hit already throws light blue sparks | nobody can tell one from the other |
| Defended hit | every hit, common or ability, takes 20% of its damage | nothing on the screen says so |
| F key | already used by the special | conflicts with the first request; the parry went to G |

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Parry with its own key (Priority: P1)

The player sees the hit coming and taps G. The fighter takes a parry stance for an instant; if the hit lands during it, the hit does nothing, the
attacker is left open and the player can answer at once. Ctrl only defends.

**Why this priority**: it is the request itself. The other stories depend on the two gestures being separate.

**Independent Test**: fight a dummy that repeats one attack. Tap G early, on time and late; then hold Ctrl the whole time and see that no
parry ever comes out.

**Acceptance Scenarios**:

1. **Given** a free fighter, **When** G is tapped and a hit that can be parried lands up to 0.25 s later, **Then** no damage is taken, the attacker is
   left open and the fighter can act immediately, with the same rewards as today.
2. **Given** a fighter that only uses the defense key, **When** it is pressed at any moment before a hit, **Then** the result is always a common
   defense, never a parry.
3. **Given** a fighter holding the defense, **When** G is tapped, **Then** the parry stance starts at once. After a success the fighter goes back to defending
   at once if the defense key is still held; after a miss, only when the opening of scenario 5 ends.
4. **Given** G held down, **When** the stance ends, **Then** it does not start again until the key is released and pressed anew.
5. **Given** a parry that met no hit, **When** the stance ends, **Then** the fighter cannot act for 0.25 s, on the ground
   or in the air, and any hit in that time lands in full.
6. **Given** a successful parry, **When** G is tapped again at once, **Then** a new parry is available with no wait or cost.
7. **Given** a fighter in the air, **When** G is tapped on time, **Then** it works as on the ground.

---

### User Story 2 - Tell a parry from a defense at a glance (Priority: P1)

Whoever plays, and whoever watches, knows in the same instant whether a fighter is defending or trying a parry, for either side of the fight.

**Why this priority**: half of the complaint. Without it, a new key solves only the problem of who presses it.

**Independent Test**: show pictures of the twelve fighters in defense and in parry stance, without the panel, and ask which is which.

**Acceptance Scenarios**:

1. **Given** any fighter, **When** the parry stance starts, **Then** a blue energy covers the body and the pose differs from the defense, visible within 3 frames of
   the key press.
2. **Given** the parry stance, **When** the time in which it works ends, **Then** the blue energy goes out at that same moment, so the light shows exactly when
   the parry is valid.
3. **Given** a fighter defending, **When** hits land on it, **Then** no blue energy appears and the sparks of the defense use another color.
4. **Given** a successful parry, **When** it happens, **Then** the blue energy bursts together with the freeze, flash, sound and "PARRY!" that
   already exist.
5. **Given** a missed parry, **When** the stance ends, **Then** the energy fades with a weak sound of its own, different from the successful one.
6. **Given** a fighter that is itself blue or lit, or a match between two equal fighters, **When** one of them parries, **Then** the energy is still
   recognizable at fight distance.

---

### User Story 3 - Chip damage (Priority: P2)

Defending an ability costs life. Whoever only holds the defense loses the fight little by little and has a reason to risk the parry or the dodge.

**Why this priority**: gives the parry its reason to exist, but the parry is already playable without it.

**Independent Test**: with the dummy, defend one common hit and one ability, and compare the life lost and what the screen shows.

**Acceptance Scenarios**:

1. **Given** a fighter defending, **When** an ability hits it, **Then** it loses 30% of the damage that the ability would have done and stays on its feet, still
   defending.
2. **Given** a fighter defending, **When** a common attack (light, heavy or air) hits it, **Then** no life is lost.
3. **Given** chip damage, **When** it happens, **Then** the life bar shows the part lost in a way different from a full hit, and the player notices that it went
   through the defense.
4. **Given** the same ability, **When** it is parried instead, **Then** no life is lost.
5. **Given** an ability with several hits, **When** all are defended, **Then** the total chip is 30% of the total damage, not more.

---

### User Story 4 - Bots that use both (Priority: P2)

The bot parries and defends through the same commands as a player, and the player can learn by watching it.

**Why this priority**: most fights are against bots; if they do not follow the new rules, the feature does not exist in practice.

**Independent Test**: count parries, attempts and defenses per round in simulated fights at each difficulty.

**Acceptance Scenarios**:

1. **Given** equal opponents, **When** 20 rounds are simulated per difficulty, **Then** hard parries at least twice as often as medium, and easy never tries.
2. **Given** a medium or hard bot, **When** it chooses between answers to an ability, **Then** it weighs the chip damage, and does not only defend.
3. **Given** a medium or hard bot, **When** the player parries wildly, **Then** it takes advantage of the opening left by a miss.

---

### User Story 5 - Know the new controls (Priority: P3)

The player finds out about the new keys without anyone explaining.

**Independent Test**: open the game, read the controls and fight using only what is written there.

**Acceptance Scenarios**:

1. **Given** the list of controls and every place that shows the key of the special, **When** the player reads it, **Then** parry appears as G, separate from defense as Ctrl, and
   the special appears as F.
2. **Given** a controller, **When** the player looks at the controls, **Then** the parry has a button of its own there too.

### Edge Cases

- F is the key of the special: it stays there, and the parry takes G on the keyboard (final choice of the user, instead of the F of the first request). The special also
  keeps its button on the controller. The other powers stay on Q, E and R.
- Attack that cannot be parried (ground, area, special) landing during the parry stance: full hit, on the ground or in the air. The stance is not a defense. The
  same attack against the defense takes chip damage as an ability.
- G pressed while attacking, recovering or stunned: treated like any other action pressed early, remembered for the same short time. It never cancels the player's own
  attack.
- G and Ctrl pressed in the same instant: the parry wins, then the defense.
- Volley of shots: after the first one is parried the stance is renewed, so the whole volley can be parried with one tap.
- Abilities that hold, throw or break the defense keep doing it. Chip damage applies only to what the defense really stopped.
- Damage over time (fire, poison, gas) and falls do not go through the defense and do not change.
- Beasts, turrets and other summoned things: their attacks count as abilities.
- Fighter with little life left defending: chip damage can end the round, as a defended hit already can today. A defended common attack no longer can.
- Round ending, or the fighter being hit, during the stance or the opening of a miss: both end there, and nothing passes to the next round.
- Rōnin: the parry still lights the blade. His own stance, which also holds hits, keeps its look and must not be confused with the blue energy.
- Special stolen by Sombra: follows the same rules as the original.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The parry MUST have a control of its own, G on the keyboard and a free button on the controller.
- **FR-002**: The defense MUST keep its current controls (Ctrl on the keyboard) and MUST NOT produce a parry at any moment.
- **FR-003**: Tapping the parry MUST open a stance of 0.25 s, counted from the press, about twice as long as today's window. A hit that can be parried landing in it is parried.
- **FR-004**: Holding the key MUST NOT extend or repeat the stance.
- **FR-005**: The parry MUST be available from the free state, from the defense and in the air, and MUST NOT cancel the fighter's own attack.
- **FR-006**: A missed parry MUST leave the fighter unable to act, defend or parry for 0.25 s, and the player MUST be able to see that it is happening. The silent wait of
  0.33 s of today MUST end.
- **FR-007**: The rewards and effects of a successful parry on the fight MUST stay as they are: no damage, attacker open for 0.5 s, 10 of special, 1 dash
  charge, shot returned to its owner.
- **FR-008**: The list of attacks that can or cannot be parried MUST stay as it is.
- **FR-009**: The parry stance MUST have a blue energy on the body and a pose of its own, on for exactly as long as the parry is valid.
- **FR-010**: The defense MUST NOT use the blue of the parry in its pose, sparks or sound cue.
- **FR-011**: Start, success and failure of the parry MUST have sounds that can be told apart, and all differ from the defense.
- **FR-012**: A defended ability MUST take 30% of its damage as chip damage. Ability here means the powers, the special and what they create.
- **FR-013**: A defended common attack (light, heavy or air) MUST take no life. It still pushes the defender as today.
- **FR-014**: Chip damage MUST be shown on the life bar and on the character in a way different from a full hit.
- **FR-015**: Chip damage MUST NOT stun, launch, count in the combo or activate what depends on hitting the opponent for real.
- **FR-016**: Bots MUST use the parry and the defense through the same commands as a player, and easy MUST NOT try to parry on purpose.
- **FR-017**: The special MUST stay on F on the keyboard, with the same behavior, and every text or icon that shows controls MUST match.
- **FR-018**: All times and percentages above MUST be adjustable without changing the rules.

### Key Entities

- **Parry stance**: short state with a beginning, a time in which it is valid and an end; ends in success or in a miss.
- **Defense**: state held by the player; reduces the damage and never becomes a parry.
- **Chip damage**: part of an ability's damage that goes through the defense; has an owner, an amount and the attack it came from.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Against the training dummy, every attack that can be parried is parried when the key is pressed at any moment in the 0.25 s before the hit.
- **SC-002**: In 10 attempts against the dummy, the user lands at least 6 parries on purpose, after 2 minutes of practice.
- **SC-003**: In pictures without the panel, the user tells defense from parry in all twelve fighters.
- **SC-004**: 1,000 hits against a fighter that only holds or taps the defense produce 0 parries.
- **SC-005**: In simulated medium rounds there are between 0.5 and 3 parries per round (sum of both), and the average round stays between 30 and 75 s.
- **SC-006**: Each of the twelve fighters keeps winning between 38% and 62% of the fights, at medium and hard.
- **SC-007**: A fighter that only defends against abilities loses in every simulated fight against an equal opponent that attacks.
- **SC-008**: The game keeps 60 frames per second with four fighters in parry stance at the same time.
- **SC-009**: The user plays 5 fights and approves the feel of the parry and the amount of chip damage.

## Assumptions

- "Blue energy on the character in the defense" means the instant of the parry stance, not the common defense: the complaint is precisely not being able to tell them
  apart.
- "Its default control" for the defense means Ctrl on the keyboard and the left trigger on the controller, as today.
- The user plays with keyboard and mouse. On the controller the parry takes one of the two buttons still free, on the directional pad; the comfortable one is
  chosen when a controller is available to test.
- 0.25 s of stance, 0.25 s of opening and 30% are starting points, to be tuned with the user playing and with the tournament.
- The rewards of the parry do not grow: it becomes easier, and chip damage already makes it more valuable.
- Chip damage ending a round is kept from today, because it pushes toward the parry.
- Fights recorded with the old rules change result and are recorded again; this is expected.
- Out of scope: new parry animations per fighter, a tutorial, changing keys in a menu and changing which attacks can be parried.
