# Feature Specification: Combos by Order and Rhythm

**Feature Branch**: `001-duelo-arena` (same working branch)

**Created**: 2026-12-24

**Status**: Draft

**Input**: User description (translated): "Change in the system of attacks and combos. The game is now inspired by Devil May Cry, where besides the order in which the player
presses the buttons, the rhythm in which they are pressed changes the attack, giving the characters more personality. In these combos they can throw attacks that have to do
with the fantasy of the character, for example Sombra imbuing his fist with dark energy, the weapons one taking one of her weapons and using it, and so on."

Extends the common attacks of [001-duelo-arena](../001-duelo-arena/spec.md) (FR-005, FR-006, FR-009). Powers, passives, specials, parry and defense keep the rules they have.
Devil May Cry is a reference for the feeling. No name, move or character of it is copied.

## Clarifications

### Session 2026-12-24

- Q: How many combos of their own should each fighter have? → A: More than five, the time it takes is not a problem. Set at seven.
- Q: Does a signature attack take life from who is defending? → A: Yes, 30% of its damage, like an ability; the common attacks of the combo still take none.
- Q: Is a rank of style on the screen part of this change? → A: Not now, only the combos. It may become another spec.
- Added by the user: each fighter has their own commands and their own combos, to set the characters further apart. → The same list of buttons for all was dropped.

## How it is today

| Point | Today | Why it bothers |
|---|---|---|
| Light attack | one single sequence of 4, the same for the twelve, with the same damage, reach and time | in the hands, everybody fights the same until a power is used |
| Rhythm | pressing fast or slowly gives the same attack; waiting too long just starts again from the first | nothing to learn or to master |
| Order | light and heavy can be mixed, but heavy is always the same attack, at any point | mixing gives nothing of its own |
| Look | six fighters have their own movements for the common attacks, six share the same ones | the fantasy only shows up in the powers |

## The combos

L = light, H = heavy, `...` = a short pause on purpose. **Each fighter has their own list of commands**: the buttons, the pauses and the length follow the way that person
fights. The first attacks of a combo are common; the last one, or the last ones, are the **signature attacks**, which belong to that fighter alone.

To make a new fighter possible to pick up, four things hold for all: seven combos; one that uses only light without a pause, the easiest; at least one with a pause; one that
lifts the enemy (**up**) and one that brings them down from the air (**down**).

The commands and attacks below are a proposal. The names are for this document; colors follow each fighter, and full blue on the body stays exclusive to the parry.

**Sombra** - deceives: stops where nobody expects it

| Command | Signature attack |
|---|---|
| `L L L L` | the last punch leaves a shadow that repeats it |
| `L ... L L` | fist wrapped in dark energy, blow that goes through |
| `L L H` | hand of shadow comes out of the floor and grabs the feet |
| `L L ... H` | arm of shadow three times the size of his |
| `L H` (**up**) | uppercut with his shadow rising together |
| in the air: `L L L` | three cards used as blades |
| in the air: `L ... H` (**down**) | falls inside the shadow of the enemy |

**Arsenal** - each heavy pulls out another weapon

| Command | Signature attack |
|---|---|
| `L L L` | blow with the butt of the shotgun |
| `L H H` | pulls out the hammer, spins and hits |
| `L L H` | shotgun at point-blank range |
| `H ... H` | hammer from above, cracking the floor |
| `H L` (**up**) | wrench from below |
| in the air: `L L L` | two shots of the pistol and a kick |
| in the air: `L H` (**down**) | shotgun fired downwards, both fall |

**Elementalista** - flows from one element to the next

| Command | Signature attack |
|---|---|
| `L L L L` | fire on the fists in the last blow |
| `L L ... L` | whip of water that sweeps in front |
| `L H H` | stomp that raises a stone |
| `L H ... H` | fist of stone |
| `L L H` (**up**) | column of air |
| in the air: `L L L L` | gusts of air, he is the one who jumps the most |
| in the air: `L ... H` (**down**) | falls wrapped in fire |

**Tinta** - mixes everything, with no order

| Command | Signature attack |
|---|---|
| `L L L L L` | slaps that leave the enemy marked with paint |
| `L H L` | hand of paint grows and closes |
| `L H L H` | wide stroke on the floor, as with a brush |
| `L L ... H` | giant stamp of the hand |
| `H L` (**up**) | jet of paint from the floor |
| in the air: `L H L` | three splashes, one of each color |
| in the air: `L L H` (**down**) | falls as a drop and splashes |

**Invocadora** - hunter: waits, and the beast comes in the pause

| Command | Signature attack |
|---|---|
| `L L L` | cuts with the bone spear |
| `L ... L` | head of the wolf comes out of her arm and bites |
| `L L ... L` | paw of the bear together with hers |
| `L ... H` | both paws of the bear |
| `L H` (**up**) | horns of a beast from below |
| in the air: `L L ... L` | claws of the wolf, twice, and the spear |
| in the air: `L L H` (**down**) | the wolf pulls the enemy down by the leg |

**DJ** - everything in a beat, with pauses always equal

| Command | Signature attack |
|---|---|
| `L L L L` | slaps in a beat, the last with a ring of sound |
| `L ... L ... L` | record as a blade, back and forth |
| `L ... L H` | blow of bass at the feet |
| `L ... L ... H` | speaker brought down on the enemy |
| `H ... L` (**up**) | volume going up: a wave from below |
| in the air: `L ... L L` | scratch of three notes |
| in the air: `L ... H` (**down**) | the record falls spinning with him on top |

**Ronin** - few presses and patience: each one weighs

| Command | Signature attack |
|---|---|
| `L L L` | three cuts, the last with the blade of light |
| `L ... H` | puts the blade away and draws it in a flash |
| `L H` | long thrust |
| `H ... H` | one cut held in both hands, with silence before |
| `L L ... H` (**up**) | rising cut |
| in the air: `L H` | cuts in a cross |
| in the air: `L ... H` (**down**) | falls with the point of the sword down |

**Campeã** - heavy first

| Command | Signature attack |
|---|---|
| `L L L` | elbow with the weight of the body |
| `H H` | slap with both hands, the crowd shouts |
| `L H H` | headbutt with a jump |
| `H H ... H` | holds, turns and throws over the shoulder |
| `H L` (**up**) | lifts by the waist and tosses up |
| in the air: `L L` | two slaps in the air |
| in the air: `H H` (**down**) | falls with the elbow first |

**Entregadora** - never stops: long, fast, a single pause

| Command | Signature attack |
|---|---|
| `L L L L L L` | kicks with the wheels sparking |
| `L L L H` | spin on one skate with a trail of light |
| `L H L` | blow with the delivery bag, on the way through |
| `L L L ... H` | takes a run and goes over the enemy |
| `L L H` (**up**) | kick upwards from a ramp of light |
| in the air: `L L L L` | pedals on the enemy |
| in the air: `L L H` (**down**) | falls with both skates |

**Médica** - short and exact

| Command | Signature attack |
|---|---|
| `L L L` | cuts with the scalpel |
| `L L ... L` | syringe stuck and pressed, a little poison |
| `L L H` | kick with a cloud of gas |
| `L ... L H` | shock with both hands |
| `L H` (**up**) | giant syringe from below |
| in the air: `L L L` | three scalpels |
| in the air: `L ... L` (**down**) | falls with the needle first |

**Sucateiro** - slow, almost only heavy

| Command | Signature attack |
|---|---|
| `L L` | blows with the magnet closed |
| `L ... H` | magnet pulls the enemy by the metal, headbutt |
| `H H` | piece of scrap broken on the enemy |
| `H H ... H` | car engine brought down from above |
| `L H` (**up**) | hook of the crane from below |
| in the air: `L L` | slaps with a hubcap |
| in the air: `H ... H` (**down**) | turns the magnet on to the floor and falls with the enemy |

**Capoeirista** - never the same button twice, except to warm up

| Command | Signature attack |
|---|---|
| `L L L L` | spinning kicks in a row |
| `L ... L H` | stops in the ginga and comes back with a kick from behind |
| `L H ... L` | hands on the floor, two feet to the chest |
| `L H L H` | complete somersault with the heel |
| `H L` (**up**) | kick upwards from a handstand |
| in the air: `L H L` | three turning kicks |
| in the air: `L ... H` (**down**) | double heel from above |

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The rhythm changes the attack (Priority: P1)

With Sombra, the player presses light four times in a row and the fast combo comes out. They press once, hold for an instant and press twice more: the fist covered in dark
energy comes out. The button is the same, only the time changes.

**Why this priority**: it is the request itself. Without it the rest is only new attacks.

**Independent Test**: against the training dummy, with one fighter, do each command of the list ten times and see that the right one comes out.

**Acceptance Scenarios**:

1. **Given** Sombra after one light attack, **When** the next presses come without a pause, **Then** the fast combo goes on.
2. **Given** Sombra after one light attack, **When** the player waits for the signal of the pause and presses, **Then** the other combo starts, with another movement from
   its first frame.
3. **Given** a combo that has begun, **When** the pause goes beyond the limit, **Then** the combo ends and the next press is a first attack.
4. **Given** the moment in which the pause starts to count, **When** it arrives, **Then** the player sees and hears a short, discreet signal on their own fighter.
5. **Given** the attack before the pause hit the enemy, **When** the press comes in the first half of the time of the pause, **Then** the enemy has not recovered yet and the combo
   connects. **When** it comes in the second half, **Then** the enemy can already defend, dodge or parry.
6. **Given** a press made a little early during an attack, **When** the attack ends, **Then** it counts as pressed without a pause.

---

### User Story 2 - The order changes the attack (Priority: P1)

In the middle of a combo, the heavy button no longer gives the same blow as always: it gives what the list of that fighter says.

**Why this priority**: it is the other half of the request, and it is what makes the two buttons matter.

**Independent Test**: with Arsenal, do H alone, L H H, L L H, H `...` H and H L and see five different attacks.

**Acceptance Scenarios**:

1. **Given** a free fighter, **When** heavy is pressed alone, **Then** the heavy attack comes out as today, with the exception of FR-007.
2. **Given** a sequence that is in the list of the fighter, **When** its last button is pressed, **Then** the signature attack of that command comes out.
3. **Given** the command that lifts, **When** it hits, **Then** the enemy goes up, and the player can jump after them and go on in the air.
4. **Given** a sequence that is not in the list, **When** a button is pressed, **Then** a common attack comes out: no press is ever ignored.
5. **Given** any attack of a combo that hit, **When** the player uses dash, jump, power or special, **Then** it cancels as it does today.

---

### User Story 3 - Each fighter with their own commands and fantasy (Priority: P1)

Changing fighter changes the way of pressing: the Ronin waits and hits once, the Entregadora never stops, the DJ fights in a beat. And the signature
attacks show who is fighting: Sombra covers the fist with dark energy, Arsenal pulls a weapon from her back, the Ronin draws the sword.

**Why this priority**: "giving the characters more personality" is the reason for the request.

**Independent Test**: watch the signature attacks of the twelve and say whose each one is without seeing the face. Then use the commands of one fighter with
another and see that they do not give the same.

**Acceptance Scenarios**:

1. **Given** any fighter, **When** a signature attack comes out, **Then** movement, effect and sound are of that fighter alone.
2. **Given** a signature attack that uses a weapon or energy, **When** it ends or is interrupted, **Then** the weapon goes back to its place and the energy goes out.
3. **Given** two signature attacks of different fighters, **When** compared, **Then** at least one of reach, area, time, damage or what it does to the enemy is different.
4. **Given** a signature attack about to land, **When** the enemy looks at it, **Then** there is time to see it and react, and both bodies stay visible.
5. **Given** any two fighters, **When** their lists are compared, **Then** at most three of the seven commands are the same, and even those give different attacks.

---

### User Story 4 - Fighting against it (Priority: P2)

The one being hit has a way out: the pause of a combo is an opening to be read, and a signature attack can be parried.

**Why this priority**: more attack without an answer would break the balance and take the point out of the new parry.

**Independent Test**: defend and parry each kind of combo against the dummy and against the bots.

**Acceptance Scenarios**:

1. **Given** someone defending from the start, **When** any combo hits them, **Then** the defense holds, with the life lost by the rule of FR-011.
2. **Given** a signature attack from the front, **When** the parry is on time, **Then** it works as against any attack that can be parried.
3. **Given** any sequence of combos, **When** it reaches the combo limit of today, **Then** the enemy escapes as today.
4. **Given** the bots, **When** they fight, **Then** easy uses only the command with light alone, medium adds those without a pause, and hard uses the whole list and reads the pause of the enemy.

---

### User Story 5 - Finding out the combos (Priority: P2)

The player opens the pause and sees the combos of their fighter, with the buttons and the pause drawn.

**Why this priority**: with one list for each fighter, nobody can guess the commands. Without showing them, most of the work would never be seen.

**Independent Test**: someone who never saw the list opens it and does the seven combos in training.

**Acceptance Scenarios**:

1. **Given** a fight in pause, **When** the player opens the list, **Then** the combos of their fighter appear with name, buttons and the place of the pause.
2. **Given** the screen where the fighter is chosen, **When** the player looks at a fighter, **Then** the way of fighting of that fighter is told in one line.
3. **Given** a controller in use, **When** the list opens, **Then** it shows the buttons of the controller.

### Edge Cases

- Command that lifts used under a low ceiling or next to a gap: the enemy goes up only to the ceiling and falls where there is floor, or by the rule of falls of today.
- The combo misses: it goes on, with the same rhythm, so that it can be practiced in the air; but only a hit can be cancelled, as today.
- The player is hit, dodges, jumps, parries or uses a power in the middle of the combo: the count goes back to the start.
- Hit during the freeze of an impact: the freeze does not count as a pause.
- Slow motion, end of a round and end of a match: the count goes back to the start.
- Fight of four: a signature attack with an area can hit more than one enemy; the combo follows whoever is in the aim.
- Edge of a map with gaps: an attack that moves forward does not throw its owner into the gap.
- Capoeirista: signature attacks count as different moves for the ginga. DJ: rhythm of the combo and beat of the passive are separate things, and both can happen together.
  Arsenal: a weapon used in a combo counts for the passive of changing weapons. Ronin: the edge lit by the parry goes to the next hit, signature or not.
- Médica: the poison of the combo follows the limit of the poison she already has.
- Two of the same fighter: each one counts their own rhythm.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The next attack of a combo MUST depend on the buttons pressed so far and on whether there was a pause before the last press.
- **FR-002**: There MUST be only two rhythms: without a pause and with a pause. The time of the pause MUST be wide enough for people (at least 0.25 s) and the same for the twelve.
- **FR-003**: The start of the time of the pause MUST be signaled on the body of the attacker and by a sound, only to the player who controls that fighter. The signal MUST NOT use
  the blue of the parry.
- **FR-004**: Each of the twelve fighters MUST have seven combos with commands of their own: at least one with light alone and no pause, one with a pause, one that lifts and one
  that brings the enemy down from the air. Two fighters MUST NOT have more than three commands in common.
- **FR-005**: Each fighter MUST have a signature attack of their own in each combo, with movement, effect and sound that nobody else has.
- **FR-006**: No signature attack may be a copy of a power of the same fighter: it is shorter, weaker and has no waiting time.
- **FR-007**: The heavy alone, the first attack in the air, the powers, passives and specials MUST stay as they are. Exception: in
  fighters with a command that starts with heavy, the first heavy makes the enemy stagger instead of throwing them away, so that the combo can go on.
- **FR-008**: For each fighter, the most damaging combo on the ground MUST be one with a pause, 15% to 40% above the one with light alone, to pay for the risk of the pause.
- **FR-009**: The limits of today MUST hold for the new combos: damage that falls along the combo, maximum number of hits and maximum time held.
- **FR-010**: Every signature attack MUST be preceded by at least 0.13 s of visible movement and MUST be able to be parried, except when it holds the enemy or comes from the floor.
- **FR-011**: A signature attack against a defense MUST take 30% of its damage, like an ability, with the same signals on the screen. The common attacks of the combo MUST go on taking none.
- **FR-012**: Any press of light or heavy MUST give some attack when the fighter can attack. A sequence outside the list MUST give a common attack.
- **FR-013**: Bots MUST use the combos through the same presses as a player, according to their level.
- **FR-014**: The pause menu MUST show the list of combos of the player's fighter, in Brazilian Portuguese, for keyboard and for controller. The screen of choice MUST tell the way of fighting of each one in one line.
- **FR-015**: The six fighters that share the movements of the common attacks MUST get their own movements for the first attacks too.
- **FR-016**: A rank of style (letters that go up when the attacks vary) MUST NOT be part of this change.
- **FR-017**: After the command that lifts and during the combos in the air, both fighters MUST stay in the air at most until the limit of FR-009, and who was lifted MUST fall free after it.

### Key Entities

- **List of commands**: the seven combos of one fighter and the line that tells how they fight.
- **Combo**: name, sequence of buttons with the place of the pause, and the attacks that come out at each press.
- **Signature attack**: an attack of a single fighter: movement, effect, sound, damage, area, time and what it does to the enemy.
- **Rhythm of the fighter**: the buttons already pressed in the current combo and the time since the last attack.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In simulation, pressing inside the time of each rhythm gives the right attack in 100% of the attempts, for the twelve fighters.
- **SC-002**: After 5 minutes of practice with a fighter, the user does each of the seven combos on purpose at least 8 times in 10.
- **SC-003**: In pictures without the panel, the user says whose each signature attack is, for the twelve.
- **SC-004**: The user sees the reaction to each press in at most 0.05 s, as today.
- **SC-005**: Each fighter keeps winning between 38% and 62% of the simulated fights, at medium and hard, and no pair goes beyond 70%.
- **SC-006**: The average round stays between 30 and 75 s, and no combo alone takes more than 35% of the life of the enemy.
- **SC-007**: The game keeps 60 frames per second with four fighters doing signature attacks at the same time, and opening the game or a fight takes at most 10% longer than today.
- **SC-008**: At least 40% of the damage of common attacks of the hard bot comes from combos other than the one with light alone.
- **SC-009**: The user plays with the first two fighters and approves the feeling before the other ten are made; then plays with all and approves.
- **SC-010**: Someone who takes a fighter for the first time does the command with light alone in the first fight, and three other commands after reading the list once.

## Assumptions

- "The weapons one" is the Arsenal. Her name does not change here.
- The lists of commands and signature attacks are a proposal of the author: the ideas of Sombra and Arsenal came from the user, who can change any line.
- "Commands of their own" means sequences of the light and heavy buttons, pauses and being in the air. Directions and new keys are not part of the commands.
- Delivery in two steps: first the system with Sombra and Arsenal, the examples of the user, for them to play and approve; then the other ten.
- Rhythm means a pause between presses. Holding the button to charge an attack is not part of this change.
- No new button. Bodies, clothes and weapons of today are used; only small objects of a signature attack may be new, made for the game.
- The recorded reference fights change on purpose.
