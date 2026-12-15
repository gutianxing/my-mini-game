# Third-Party Assets and Licenses

## 0x72 DungeonTileset II v1.7

- **Author:** 0x72 (Robert)
- **License:** CC0 1.0 Universal (Public Domain Dedication) — <https://creativecommons.org/publicdomain/zero/1.0/>
- **Original page:** <https://0x72.itch.io/dungeontileset-ii> (states: *"You can use this tileset for whatever you like (CC-0)."*)
- **Local files:** `assets/0x72/` — the v1.7 pack as downloaded (376 files: 370 sprite frames for 25 actors, 3 tile atlases, the 512×512 tileset sheet, README, `tile_list_v1.7`) plus this project's `LICENSE.md`.
- **Download note:** itch.io was unreachable from the build machine on 2026-12-15, so the files were retrieved from the GitHub mirror `marceloferreira357/bun-crawler-client` → `public/sprites/0x72_DungeonTilesetII_v1.7/`. The CC0 license was verified on the original page on the same day.
- **License notice:** `assets/0x72/LICENSE.md`

## Original / generated assets

- `assets/generated/` — pixel assets created for this project (arena background, player and enemy projectiles, XP orb). The arena background incorporates CC0 0x72 floor tiles; the rest are original. See `assets/generated/README.md`.

## Fonts and audio

No font or audio files are bundled yet. The Chinese UI currently renders with the operating system's installed CJK font via Godot's `SystemFont` (for example Microsoft YaHei on Windows); this is not a distributed asset. A bundled pixel font and CC0 audio will be added and recorded here in a later stage.
