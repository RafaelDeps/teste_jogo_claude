# Feature Specification: Two More Fighters

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-24

**Status**: Approved in advance by the user on the night of 2026-12-23. The two characters were chosen by the author, so the
user still has to say whether they like them.

**Input**: User description (translated): "If everything ends before I am back, you can make more characters, consider them all
approved, I will look at them later."

Follows the kit format of [001-duelo-arena](../001-duelo-arena/spec.md) (3 powers, 1 passive, 1 special), the style and the
requirements FR-001 to FR-006 of [006-elenco](../006-elenco/spec.md), and own status as in
[007-status-proprios](../007-status-proprios/spec.md).

## User Scenarios & Testing *(mandatory)*

Each story is one fighter, delivered whole: rules, bot, body, effects, sounds, entrance, taunt and victory. **Independent
Test** for both: win a duel against the medium bot with them and lose one against them.

### User Story 1 - O Sucateiro (Priority: P1)

A junkyard owner of about 50: big belly, thick arms, moustache, cap, rubber apron, and the round magnet of a crane on his right
arm with the cable going to a battery on his back. Slow and hard to kill. What he throws stays on the floor, and the magnet
brings it back through whoever is in the way.

1. **Scrap**: throws a car door in a straight line. It hurts and stays on the floor where it stops.
2. **Magnet**: pulls every piece of his lying on the floor back to him; each one hurts who is on the way. An enemy in front and
   near is pulled a few metres too. With nothing on the floor and nobody near, nothing comes.
3. **Plating**: up to three pieces of the floor, or one from his own back when there is none, turn around him for some seconds.
   Each one takes one shot or one hit in his place and falls apart.
4. **Passive - Junkyard**: a strong hit on him drops one piece on the floor, up to four at a time.
5. **Special - Press**: a crushed car falls on the place where the enemy is, after a shadow that shows it; it leaves pieces around.

**Acceptance**:

1. **Given** a door on the floor behind the enemy, **When** he uses the magnet, **Then** it crosses the enemy on the way and hurts.
2. **Given** the plating on, **When** a shot reaches him, **Then** one piece breaks and he loses no life.
3. **Given** the shadow of the press, **When** the enemy leaves it in time, **Then** nothing hits them.

### User Story 2 - O Capoeirista (Priority: P2)

A lean man of about 30, bare feet, white trousers with a coloured cord, open waistcoat, short locks, and a berimbau across the
back whose bow stands above the shoulders. He never stops moving, and fights with the legs.

1. **Sweep**: a low spin that knocks down who is on the ground. Jumped over.
2. **Cartwheel**: goes to the side or direction asked, letting shots pass, and comes out with a kick.
3. **Half Moon**: a wide kick from above that breaks a defence held for too long.
4. **Passive - Ginga**: each different move in a row that connects makes the next one hurt more; repeating a move ends it.
5. **Special - Roda**: a circle of light closes around him and the enemy; nobody gets out until it ends, and each beat of the
   berimbau is a kick of his that must be dodged.

**Acceptance**:

1. **Given** an enemy in the air, **When** he sweeps, **Then** nothing happens to them.
2. **Given** a shot on the way, **When** he is in the middle of the cartwheel, **Then** it passes by.
3. **Given** sweep, half moon and heavy in a row, **When** all connect, **Then** the third hurts more than alone.

### Edge Cases

- Special stolen by Sombra: the press works the same but leaves no pieces, since he has no magnet; the circle closes around him.
- Two Sucateiros: each magnet calls only its owner's pieces.
- Map with gaps: a piece that falls is lost; the car falls only where there is floor.
- End of the round: pieces, plating and circle go away.

## Requirements *(mandatory)*

- **FR-001**: Requirements FR-001 to FR-006 of 006-elenco MUST hold for both.
- **FR-002**: No more than four pieces of the same Sucateiro MUST be on the floor.
- **FR-003**: The plating MUST be seen as pieces around the body, one for each hit it still takes.
- **FR-004**: The shadow of the press MUST be seen for at least 40 steps before the car lands.
- **FR-005**: The magnet MUST NOT hold: who is pulled can defend and dash right after.

## Success Criteria *(mandatory)*

- **SC-001**: In a tournament between medium bots, each one wins between 38% and 62% overall and at most 70% against one.
- **SC-002**: Still silhouettes of both are told apart from the other ten.
- **SC-003**: 60 frames per second at 1080p with both in a fight of four.

## Assumptions

- Names on screen are the ones above until the user picks others. No lore.
- One whole fighter before the next. If time ends, the second waits.
