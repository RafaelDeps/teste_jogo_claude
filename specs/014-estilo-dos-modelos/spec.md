# Feature Specification: One Stylised Look For Every Fighter

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-25

**Status**: Approved in advance by the user on the night of 2026-12-24

**Input**: User description (translated): "Redo every model in the game, they are very ugly, everything falls into an uncanny
valley: nothing is very realistic, but it is not cartoon either. Take the style of LoL, Deadlock and Overwatch as the base.
You may focus only on this." and "you don't need to ask me anything, consider it approved".

## Why the current ones fail

Seen in close pictures taken inside the game on 2026-12-25: heads with real proportions, small eyes, wrinkles and pores,
under flat cartoon light; cloth covered in fine noise and dirt; black scribbles all over hair, fur and seams. Half real,
half drawing. The way out is to choose the drawn side everywhere: shape, face, hair, paint and light.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - A face that is a drawing, not a mask (Priority: P1)

The player opens the fighter screen and sees people with character: bigger eyes, clear brows, simple planes, clean skin.

**Why this priority**: the uncanny valley lives in the face.

**Independent Test**: close picture of each face in the game light, front and three quarters.

**Acceptance Scenarios**:

1. **Given** any uncovered face, **When** seen up close, **Then** eyes, brows, nose and mouth are each one clear shape,
   without pores, thin wrinkles or stains that are not makeup, scars or paint chosen for that person.
2. **Given** the thirteen faces side by side, **When** compared, **Then** each has its own jaw, nose, eyes and age; no two
   look like the same head with another wig.
3. **Given** a woman's face, **When** at rest, **Then** the mouth is closed, with a smile on one side at most.

### User Story 2 - Hero shapes and clean paint (Priority: P1)

Each body reads from far: bigger hands, forearms and boots, clear waist, hair in big blocks, cloth in big folds, each
material with a clean painted colour.

**Independent Test**: silhouettes and pictures from the camera of the fight.

**Acceptance Scenarios**:

1. **Given** the black silhouettes of all fighters, **When** compared, **Then** each is recognised alone.
2. **Given** a fighter at fight distance, **When** looked at, **Then** there are no black scribbles inside hair, fur or cloth.
3. **Given** any material, **When** seen up close, **Then** it is a clean colour with painted shade and edge light, without
   photographic noise or dirt all over.

### User Story 3 - The same people, the same fight (Priority: P1)

Nothing the player already learned changes.

**Acceptance Scenarios**:

1. **Given** each fighter, **When** seen in the new look, **Then** the outfit, main colours, weapons and idea that the user
   approved are still there.
2. **Given** every pose, combo, power, taunt and special, **When** played, **Then** nothing tears, crosses the body or falls
   out of place more than before.
3. **Given** the recorded fights, **When** replayed, **Then** the results are identical.

### Edge Cases

- Two equal fighters: the colour change still affects clothes and not skin or eyes.
- The parry: its blue energy remains the only strong blue on a body and is still seen on every fighter.
- Hit flash, burning marks, spells painted on the skin: still work.
- Covered faces (Sombra's mask, the beast's skull): follow the same light and paint.
- Pieces shown alone (weapons, illusions, puppets, trophies) follow the new look too.

## Requirements *(mandatory)*

- **FR-001**: All thirteen fighters and the beast MUST be remade in one common style, with one set of tools.
- **FR-002**: Every uncovered head MUST be new: head, eyes, brows and hair.
- **FR-003**: Body proportions MUST be exaggerated per fighter, by a table that can be tuned.
- **FR-004**: Paint MUST be redone without noise: base colour, painted shade, edge light, few chosen marks.
- **FR-005**: Fighters MUST have their own light and outline rules, separate from the scenery, without inner black lines.
- **FR-006**: Bone names, poses, rules, numbers, bots and recorded fights MUST NOT change.
- **FR-007**: Each fighter MUST stay between 20 and 32 thousand triangles with weapons, weapons up to 4 thousand, two
  2048 paintings.
- **FR-008**: Nothing may copy a character of the games used as reference.
- **FR-009**: The current models MUST be kept so that they can come back.
- **FR-010**: Ready-made bases MUST be free for any use (CC0) and credited.

## Success Criteria *(mandatory)*

- **SC-001**: The thirteen faces and bodies, photographed in the game light, pass the three scenarios of story 1 and 2.
- **SC-002**: The whole test suite passes without changing a rule, a number or a recorded fight.
- **SC-003**: Four fighters at 1080p keep 60 frames per second, with no frame above 25 ms after the start.
- **SC-004**: The user looks at them and no longer calls them ugly.

## Assumptions

- The user approved in advance, so nobody waits for approval between the still model and the animated one.
- Arenas, effects and screens stay as they are; they already are drawings.
