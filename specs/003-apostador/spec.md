# Feature Specification: O Apostador

**Feature Branch**: `001-duelo-arena` (same working branch)

**Created**: 2026-12-23

**Status**: Draft

**Input**: User description (translated): "Create a character named O Apostador (The Gambler). Looks: a man with a
white mask, similar to the jackal's from the ninja RPG mixed with the ones from Absolver, wearing a black overcoat and
a hood. He is a test character. Powers: throws dice whose result gives random effects, and throws cards like Gambit.
His movement is special: on the third jump he throws a chain. If he is dashing after the second jump, the chain goes
in the dash direction; if he only presses the third jump, it is thrown upwards and used for movement. His ult lets him
steal the opponent's ult and use it. His last ability is a shadow slash fired forward."

Adds a fighter to [001-duelo-arena](../001-duelo-arena/spec.md) and follows its kit format (FR-012): 3 powers (Dice,
Cards, Shadow Slash), 1 passive (Chain) and 1 special (Steal). Parry rules come from [002-parry](../002-parry/spec.md).

## Clarifications

### Session 2026-12-23

- Q: What does each die number do, and can a roll be bad for him? → A: 1 throws him away from the opponent, briefly
  open; 2 temporary speed bonus; 3 heals him a little; 4 the die bursts into a ring of cards where it is; 5 explosion on
  the opponent; 6 black hole where the die is, pulling the opponent and hurting on touch. Dice are physical objects in
  the arena. He stores up to 3 and can throw them all in a row, one per press. All his abilities are made of shadow.
- Q: Does the opponent lose their special charge when it is stolen? → A: they lose half of what they had.
- Q: Where does the test character appear? → A: in the selection screen with the others, labelled "TESTE"; the bot can
  use him too.
- Q: What does his special do against another O Apostador? → A: takes half of the charge and throws six dice at once,
  each with its own random result.

### Changes after the first fights, 2026-12-23

- Dice can be thrown while he is attacking or using another power.
- His slash, and similar powers of the other fighters, go towards the opponent in any direction, diagonals and height
  included, which makes dodging matter more.
- The mask is a human face of engraved metal, not an animal.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Move with the chain (Priority: P1)

With both jumps spent, the player presses jump once more and O Apostador throws a chain that yanks him through the
air: upwards on its own, or along the dash when he is dashing.

**Why this priority**: it is what makes him move like nobody else, and it can be judged before any power exists.

**Independent Test**: with no powers, cross the arena and escape a corner using only jumps, dash and chain.

**Acceptance Scenarios**:

1. **Given** O Apostador in the air with both jumps spent and not dashing, **When** jump is pressed, **Then** the chain
   flies up and pulls him upwards.
2. **Given** both jumps spent and an air dash in progress or finished less than 0.25 s ago, **When** jump is pressed,
   **Then** the chain flies in the dash direction and pulls him that way, farther than a normal dash.
3. **Given** the chain already used in this airtime, **When** jump is pressed again, **Then** nothing happens until he
   touches the ground.
4. **Given** he is being pulled, **When** he is hit, **Then** the pull ends and he reacts to the hit as usual.
5. **Given** the pull has ended, **When** he is still in the air, **Then** he can attack or use a power right away.

---

### User Story 2 - Fight at range with cards and shadow (Priority: P2)

The player pressures from a distance with charged shadow cards that explode on contact and a shadow slash fired at the
opponent.

**Why this priority**: these are the reliable tools; the gamble only works on top of something dependable.

**Independent Test**: beat the easy bot using only basic hits, cards and the slash.

**Acceptance Scenarios**:

1. **Given** Cards ready, **When** used, **Then** he throws a fan of 3 cards wrapped in shadow, and each one explodes
   in shadow when it touches the opponent.
2. **Given** Shadow Slash ready, **When** used, **Then** a wide blade of shadow leaves his hand towards where the
   opponent is at that moment, at any side or height, faster than the cards, hitting once.
3. **Given** a card or the slash about to land, **When** the opponent parries, **Then** it returns to O Apostador as
   any parried projectile.
4. **Given** a basic hit that landed, **When** cards or slash are used, **Then** they chain from it as other powers do.
5. **Given** the slash already in the air, **When** the opponent moves out of its path, **Then** it keeps its direction
   and misses.

---

### User Story 3 - Roll the dice (Priority: P2)

The player throws a die into the arena. It lands, both sides see the number, and the number decides what happens. With
up to 3 dice stored, the player chooses between one careful roll and three in a row.

**Why this priority**: it is the character's identity, but it needs a stable kit around it.

**Independent Test**: roll repeatedly against the training dummy and see every outcome happen and be recognised.

**Acceptance Scenarios**:

1. **Given** at least one stored die, **When** Dice is used, **Then** one die is thrown, rolls and stops on the arena
   floor, shows its number in large size, and only then its effect happens.
2. **Given** 3 stored dice, **When** Dice is pressed three times in a row, **Then** three dice go out one after the
   other, all can be in the arena together, and each one resolves its own number.
3. **Given** no stored dice, **When** Dice is pressed, **Then** nothing is thrown until one recharges.
4. **Given** a **1**, **When** it resolves, **Then** O Apostador is thrown away from the opponent and stays open to hits
   for a moment, with no damage from the roll itself.
5. **Given** a **2**, **When** it resolves, **Then** he moves faster for a limited time.
6. **Given** a **3**, **When** it resolves, **Then** he recovers a little life, never above the maximum.
7. **Given** a **4**, **When** it resolves, **Then** the die bursts where it is into cards flying out in a full circle.
8. **Given** a **5**, **When** it resolves, **Then** a shadow explosion is announced and then happens on the opponent.
9. **Given** a **6**, **When** it resolves, **Then** a black hole opens where the die is, pulls the opponent for a short
   time and hurts them if they touch it.
10. **Given** many rolls, **When** they are counted, **Then** every number comes out with the same chance.
11. **Given** the same match with the same inputs and the same seed, **When** it is replayed, **Then** the rolls are
    identical.
12. **Given** he is in the middle of a basic hit, a power or a special, **When** Dice is pressed with a stored die,
    **Then** the die goes out right away and the action continues as if nothing had been pressed.

---

### User Story 4 - Steal the ult (Priority: P3)

With the special bar full, O Apostador takes the opponent's special and uses it against its owner.

**Why this priority**: the biggest moment of the character, but it depends on every other fighter's special.

**Independent Test**: fill the bar and use the special against each fighter, checking that theirs comes out.

**Acceptance Scenarios**:

1. **Given** a full bar, **When** the special is used against Elementos, Tinta or Arsenal, **Then** a short stealing
   gesture is shown and O Apostador performs that fighter's special, aimed at its owner.
2. **Given** a stolen special, **When** it is performed, **Then** it has the same damage, reach and warning as the
   original.
3. **Given** an opponent with some special charge, **When** the steal happens, **Then** half of that charge is lost, once,
   when the stealing gesture completes.
4. **Given** a stolen special that depends on something in the arena, such as Tinta's paint, **When** it is performed,
   **Then** it uses what is there, whoever put it there.
5. **Given** both fighters are O Apostador, **When** one uses the special, **Then** the other loses half of their charge
   and six dice fall in the arena, each resolving its own random number.

---

### User Story 5 - Recognise him (Priority: P3)

Hood, a pale human mask of engraved metal and a long black overcoat make him readable at a glance,
with an entrance, taunt and victory pose of his own.

**Why this priority**: identity matters, but the final look waits for the art style the user is still choosing.

**Independent Test**: show his still silhouette next to the other three.

**Acceptance Scenarios**:

1. **Given** the selection screen or a fight, **When** he appears, **Then** hood, white mask and overcoat are visible,
   and he is distinct from the other fighters.
2. **Given** the selection screen, **When** the player browses the fighters, **Then** O Apostador is listed with the
   others, carries the "TESTE" label and can be picked for either side.
3. **Given** a match, **When** it starts, he taunts, or he wins, **Then** each moment has its own animation.

### Edge Cases

- Chain near the wall or the upper limit: he stops at the limit and never leaves the arena.
- Dash pressed before the second jump: does not count; only a dash made after both jumps are spent aims the chain.
- No dash charge left: the upward chain still works, because it does not spend dash.
- Air dash with no direction: the chain follows the direction the dash actually took.
- O Apostador against O Apostador: there is no ult to steal, so six dice are thrown (FR-023). Equal numbers can come out
  and follow the same rules as any other dice.
- Both specials on the same step: the 001 rule applies, the first one happens and the other is not spent.
- He is hit during the stealing gesture: follows the same interruption rule as every other special. If it is
  interrupted before completing, the opponent keeps their charge.
- The round ends with dice in the arena: they disappear with no effect, and he starts the next round with 3 stored.
- Several dice showing the same number: speed only renews its time; two black holes do not add their pull, the nearest
  one acts; heals, card rings and explosions each happen on their own.
- He is hit after the die left his hand: the die keeps rolling and resolves normally.
- Dice pressed while he is stunned, thrown, getting up or being pulled by the chain: no die goes out in that state.
- The opponent changes place after a power was aimed: the power does not follow them.
- A die thrown at the wall: bounces back and stops inside the arena.
- A **1** rolled while he is attacking, dashing or being pulled by the chain: he is thrown anyway and that action ends.
- A **1** rolled while he is already stunned or thrown: it has no extra effect.
- The black hole near the wall: never pushes or pulls anyone out of the arena.
- Card returned by a parry: explodes on O Apostador with the same damage.

## Requirements *(mandatory)*

### Functional Requirements

**Movement**

- **FR-001**: With both jumps spent, O Apostador MUST have one chain use per airtime, on the jump button, recovered on
  landing.
- **FR-002**: Without a dash, the chain MUST pull him upwards. During an air dash made after the second jump, or up to
  0.25 s after it ends, it MUST pull him in the dash direction.
- **FR-003**: The directional pull MUST cover more distance than a normal dash. The chain MUST NOT cause damage, pull
  the opponent or grant immunity.
- **FR-004**: The chain MUST be usable anywhere in the arena, without needing a surface to hook on.

**Powers**

- **FR-005**: Cards MUST throw 3 projectiles in a fan that explode on contact, each one parryable. Together they count
  as one hit in a combo.
- **FR-006**: Shadow Slash MUST fire one wide projectile, parryable, that hits at most once per use. It is aimed as
  in FR-025.
- **FR-007**: Each die MUST produce a number from 1 to 6 with equal chance, drawn from the match's own randomness so
  that a replay gives the same result.
- **FR-008**: Each number MUST always have the same effect: **1** throws him away from the opponent and leaves him open;
  **2** temporary speed; **3** small heal; **4** ring of cards from the die; **5** explosion on the opponent; **6** black
  hole at the die that pulls the opponent and damages on touch.
- **FR-009**: The rolled number MUST be visible to both sides for at least 0.4 s before its effect.
- **FR-018**: Each die MUST be a visible object that flies, bounces and stops in the arena. It MUST NOT block movement,
  hits or projectiles.
- **FR-019**: He MUST store up to 3 dice, start each round with 3 and recover them one at a time. Each press MUST throw
  exactly one, with no recharge wait between stored dice.
- **FR-024**: Dice MUST be usable during his basic hits, powers and specials, stolen ones included, without interrupting,
  delaying or changing them.
- **FR-020**: Cards from a **4** MUST be parryable like his other cards. The explosion of a **5** and the black hole of a
  **6** are area attacks and MUST NOT be parryable; both MUST be avoidable by moving after their warning.
- **FR-021**: The black hole MUST NOT pull O Apostador, and the opponent MUST be able to escape it with a dash.
- **FR-025**: Aimed powers of every fighter MUST go towards where the opponent is when they are fired, at any side and
  height, and MUST NOT follow the opponent after that. Water aims a moment before it leaves, so it can be dodged. Powers
  that are not aimed shots (rock, paint can, turret and hammer) are not affected.
- **FR-010**: Every power MUST show a warning before hitting, as in 001 FR-015.

**Special**

- **FR-011**: The special MUST perform the opponent's special with its original damage, reach and duration, against the
  opponent.
- **FR-012**: Using it MUST spend O Apostador's full bar, and the opponent MUST lose
  half of the charge they have at that moment. It MUST work with any opponent charge, including zero.
- **FR-023**: Against another O Apostador, the special MUST take half of the opponent's charge and throw six dice at once,
  spread across the arena, each with its own independent random number. These dice MUST NOT spend the stored ones.
- **FR-013**: A fighter added later MUST be stealable with no change to O Apostador.

**Presence in the game**

- **FR-014**: As a test character, he MUST be selectable in the normal selection screen, for the player and for the bot,
  with a visible "TESTE" label. The label MUST be removable without changing his rules.
- **FR-015**: The bot MUST be able to play as him, using the chain, the three powers and the special under the same
  rules as a player.
- **FR-016**: He MUST wear a pale mask, a hood and a black overcoat. The mask MUST be a human face of engraved metal, with
  no animal features, and an original design; the cited works are only references for mood.
- **FR-022**: Cards, dice, explosions, black hole, slash, chain and the stealing gesture MUST share one shadow theme,
  while the die number and every warning stay readable against the arena.
- **FR-017**: The three existing fighters MUST keep their current behaviour, except for the aim of FR-025. Their numbers
  may change only to keep every matchup between 40% and 60% after it.

### Key Entities

- **O Apostador**: fighter with 3 powers, the chain as passive and the steal as special.
- **Chain**: one use per airtime, with a direction (up or the dash's).
- **Die**: object in the arena with a position, a number from 1 to 6, an owner and the effect tied to the number.
- **Stored dice**: from 0 to 3, recovered one at a time.
- **Black hole**: arena effect with an owner, a position and a short duration.
- **Card**: explosive projectile that can be returned.
- **Shadow Slash**: wide projectile that can be returned.
- **Stolen special**: the opponent's special performed by another owner.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The user plays 5 fights with him and approves the feel of the chain, the powers and the steal.
- **SC-002**: The chain goes in the intended direction in 100% of the tested presses, up and in at least 8 dash
  directions.
- **SC-003**: In 6,000 rolls, each number comes out between 15% and 18.5% of the time.
- **SC-004**: The special performs the right ult against each of the other fighters, with the same total damage as the
  original in the same situation.
- **SC-005**: In 300 simulated fights per matchup between equal bots, he wins between 40% and 60% against each fighter.
  While he is a test character, a result outside the range is recorded and does not block delivery.
- **SC-006**: The image holds 60 frames per second in a full match and in the stress scene with a stolen special.
- **SC-007**: After 3 fights, the user can say what each die number does without looking it up.

## Assumptions

- Damage, times, distances and cooldowns are starting points, live in the balance data and are tuned by playing.
- "Like Gambit" means charged cards that explode on contact. The name and look of that character are not used.
- The chain is movement only, as described; it does not grab or hurt the opponent.
- He is built with a provisional look. The final model waits for the art style approved by the user.
- Basic hits (light, heavy, aerial) reuse the shared set of the other fighters, with his own poses.
- Out of scope: other test characters, new modes, online and changes to the other fighters' kits beyond
  FR-017 and FR-025.
- The approvals still open in 001 and 002 remain open; starting this feature does not close them.
