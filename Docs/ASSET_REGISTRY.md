# LAST SURVIVOR — Asset Registry & Import Policy

This registry is the source of truth for third-party assets considered for the Godot 4.8 Android-first project. A listing here is a vetted candidate, **not a claim that the files have already been downloaded or imported**.

## Import gates

Every asset pack must pass all of these checks before it enters the repository:

1. Verify the licence on the creator's own pack page and retain the licence text shipped with the download.
2. Prefer CC0. Quaternius packs may also use QAL; QAL permits use in a game/product but prohibits redistributing the assets as a standalone asset pack. Do not mix licence assumptions across packs.
3. Prefer glTF 2.0 / GLB for Godot. If another format is supplied, verify the actual importer result in Godot 4.8.
4. Inspect the pack for unwanted content, style mismatch, duplicate files, oversized textures, and unnecessary meshes.
5. For Android, create optimized runtime copies where permitted: reduce texture resolution to fit the target scene, use mesh LOD or simplified meshes where appropriate, and avoid loading unused pack content.
6. Record source URL, creator, exact pack name, licence, attribution requirement, import date, files used, and any modifications below.
7. Never commit credentials, private keys, or unrelated user files with asset packs.

## Selected direction for the first environment pass

The first environment pass will use only two free CC0 candidates, subject to archive inspection and Godot 4.8 import checks:

1. **Kenney Nature Kit** — primary source for foliage, trees, rocks, and ground-side details around Nexus Frontier. The creator page lists 330 3D assets under CC0.
2. **Kenney Modular Dungeon Kit** — selective source for ancient ruin and gate architecture. The creator page lists 40 modular 3D assets under CC0.

These are environment-support packs, not the game's final anime art direction. I will use a small coherent subset, recolor and light it consistently, and keep the anime identity for original characters, effects, and key landmarks. No pack is considered integrated until its downloaded archive, included licence, file formats, and mobile import cost have been checked.

Quaternius Stylized Nature MegaKit remains a backup only because the creator describes a mixed free/paid pack. Poly Haven remains a selective material source, not the main environment style.

## Approved candidate shortlist (not yet imported)

| Priority | Pack / source | Planned use | Licence and availability evidence | Status |
|---|---|---|---|---|
| P0 | Quaternius — [Stylized Nature MegaKit](https://quaternius.com/packs/stylizednaturemegakit) | Nexus Frontier trees, plants, flowers, rocks and grass. The creator lists 116 models, glTF, and CC0. | Creator page says 60–70% of the pack is free; the full source/engine implementation includes additional content and may require paid patron access. Only use the free download unless a complete free download is confirmed. | Best visual candidate; free subset must be inspected |
| P0 | Kenney — [Nature Kit](https://kenney.nl/assets/nature-kit) | Additional foliage and rocks if they visually match the selected environment set. | Creator page states 330 assets under CC0 and offers a free download. | Strong free candidate; visual compatibility pending |
| P1 | Kenney — [Modular Dungeon Kit](https://kenney.nl/assets/modular-dungeon-kit) | Shadow Realm interior / ruin modules. | Creator page states 40 assets under CC0 and offers a free download. | Strong free candidate; world-fit pending |
| P1 | Kenney — [Graveyard Kit](https://kenney.nl/assets/graveyard-kit) | Select atmospheric environment props if they fit the game's tone. | Creator page states CC0. | Candidate; selective use only |
| P1 | Poly Haven — [Asset Licence](https://polyhaven.com/en/license) | A small number of ground/rock PBR materials and environment lighting references, selectively adapted to avoid realism/style clash. | Creator states all assets are CC0, with no attribution requirement. | Candidate; choose individual assets later |

## Style and mobile budget

- The game remains anime-fantasy in identity. These packs are supporting environment geometry, not the final character-art direction.
- Establish one shared palette, lighting setup, fog treatment, and material response so mixed packs read as one world.
- Keep high-detail photoreal PBR assets out of stylized hero shots unless intentionally adapted.
- Use glTF/GLB where available and test imported materials, scale, origin, and collision in Godot 4.8.
- Keep the first Android slice light: only assets visible in Nexus Frontier should be packaged in the first scene. Other worlds are added as separate scenes later.
- Do not depend on a paid tier, account, or subscription for the core build.

## Import log

No third-party asset pack has been imported into the active project yet. The current Nexus Frontier is still built from Godot primitive meshes. This avoids silently adding unverified files or licensing obligations.
