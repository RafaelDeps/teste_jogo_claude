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
