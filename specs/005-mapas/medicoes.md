# Measurements: Maps

## 2026-12-23/24, city roofs and Japanese roofs

- **Suite**: 477 of 477. The duel in the coliseum is still identical to the recorded tournament (600 matches).
- **SC-001/SC-002**, bot matches with random fighters: nobody stuck, nobody lost below the map. Falls went down after the bots
  learned to think only about landing while over a gap (559 to 351 in the same 24 matches on the Japanese roofs).
- **SC-003, 1920x1080, RTX 3050 Laptop, 4 fighters**:

| Map | Normal fight, 99% within | Over 16.7 ms | Extreme stress, 99% within | Over 16.7 ms |
|---|---|---|---|---|
| City roofs | 11.9 ms | 1 of 1844 | 16.8 ms | 15 of 1496 |
| Japanese roofs | 11.6 ms | 1 of 1846 | 15.9 ms | 8 of 1524 |

- **Found on the way**: checking every block for every question cost up to 17 ms with bots over a gap; a grid of blocks fixed it.

## 2026-12-24, park, drive-in and port

- **SC-001**, 200 bot matches per map (five formats, 40 each): nobody stuck, nobody outside, every match ended, on all five maps.
- **SC-002**, falls without being thrown, per minute and per fighter:

| Map | Range over the five formats |
|---|---|
| Park, drive-in | 0 (no gaps) |
| Port | 0.08 to 0.48 |
| City roofs | 0.46 to 0.62 |
| Japanese roofs | 0.81 to 1.23 |

  The Japanese roofs pass 1 only in the 1x2 format. Those numbers are from before two fixes made afterwards: the Ronin's special
  no longer stops over a gap, and the Champion bot no longer stomps on someone who is over one. Measured again with everybody
  against everybody (33 matches): 0.85 before, 0.76 after. The 1x2 format was not measured again.
- **SC-003, 1920x1080, RTX 3050 Laptop, 4 fighters** (courier, medic, summoner, DJ):

| Map | Median | 99% within | Worst | Over 16.7 ms |
|---|---|---|---|---|
| Park | 8.1 ms | 12.2 ms | 16.5 ms | 0 of 1812 |
| Drive-in | 8.4 ms | 11.4 ms | 15.2 ms | 0 of 1763 |
| Port | 8.5 ms | 12.2 ms | 16.6 ms | 0 of 1739 |

- **Found on the way**: gaps narrower than a body, between two things or between a thing and the border, pushed people into the
  wall. They are now filled in the rules, and a test walks against every wall of the five maps looking for others.
