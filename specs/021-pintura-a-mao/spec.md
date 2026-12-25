# Feature Specification: Hand-Painted Fighters

**Created**: 2026-12-25 | **Status**: Pilot approved on 2026-12-25

**Input**: "os modelos ficaram piores, vc so tirou os detalhes deles, e os rostos que eram feios ficaram mais feios ainda" (about feature 014)

## User Story 1 - One fighter that looks right (P1)

The user opens the game and sees Tinta with the face of her approved drawing and with clothes full of detail: stitches, folds, wear, paint.

**Independent test**: before/after pictures taken inside the game with the same camera.

1. **Given** the approved drawing, **When** her face is seen from the front, three quarters and side in the game, **Then** brows, eyes, scars, nose, mouth and jaw match the drawing and there is no double eye, smear or seam.
2. **Given** the arena light, **When** she is in shadow or in light, **Then** the painted detail stays readable.
3. **Given** the pilot, **When** the user has not approved it, **Then** no other fighter is changed.

## User Story 2 - The other fourteen (P2)

After approval, each fighter goes through the same path, one at a time, each with their own face.

1. **Given** all faces side by side without hair, **When** the user looks at them, **Then** they are different people: bones, age, nose, eyes, mouth and jaw differ.
2. **Given** any face, **Then** it has no triangular chin and no cheek sunken in or bulging out (the user's words about 014).

## Requirements

- **FR-001**: The approved dense model is the source; the 014 heads and flat paint are not used.
- **FR-002**: The head shape follows a front and a side drawing of the same person.
- **FR-003**: Skin, hair and clothes carry hand-painted light, ink lines, stitches and wear from every side.
- **FR-004**: Triangle limit (32,000 with weapons), skeleton, animations, rules and powers stay the same.
- **FR-006**: No two fighters share a portrait; each has a written face sheet before any drawing.
- **FR-005**: Parry blue, hit flash, second player colour and outline keep working.

## Success Criteria

- **SC-001**: The user approves the pilot from in-game pictures.
- **SC-002**: Four fighters keep 60 fps at 1080p.
- **SC-003**: The whole test suite passes with no recorded fight changed.
