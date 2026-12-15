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

## Approved candidate shortlist (not yet imported)

| Priority | Pack / source | Planned use | Licence evidence | Status |
|---|---|---|---|---|
| P0 | Quaternius — [Stylized Nature MegaKit](https://quaternius.com/packs/stylizednaturemegakit) | Nexus Frontier trees, plants, flowers, rocks and grass. The creator lists 116 models, glTF, a Godot implementation, and CC0. | Creator pack page states CC0 and Godot project version 4.3; target project is Godot 4.8. | Candidate; download and inspect before import |
| P0 | Kenney — [Nature Kit](https://kenney.nl/assets/nature-kit) | Additional modular foliage and rocks if it visually matches the selected Quaternius set. | Creator page states CC0. | Candidate; visual compatibility pending |
| P1 | Kenney — [Modular Dungeon Kit](https://kenney.nl/assets/modular-dungeon-kit) | Shadow Realm interior / ruin modules. | Creator page states CC0. | Candidate; world-fit pending |
| P1 | Kenney — [Graveyard Kit](https://kenney.nl/assets/graveyard-kit) | Select atmospheric props for Shadow Realm only if they fit the game's tone. | Creator page states CC0. | Candidate; selective use only |
| P1 | Poly Haven — [Asset Licence](https://polyhaven.com/en/license) | A small number of ground/rock PBR materials and environment lighting references, selectively stylized to avoid realism/style clash. | Creator states all assets are CC0. | Candidate; choose individual assets later |

## Style and mobile budget

- The game remains anime-fantasy in identity. These packs are supporting environment geometry, not the final character-art direction.
- Establish one shared palette, lighting setup, fog treatment, and material response so mixed packs read as one world.
- Keep high-detail photoreal PBR assets out of stylized hero shots unless intentionally adapted.
- Use glTF/GLB where available and test imported materials, scale, origin, and collision in Godot 4.8.
- Keep the first Android slice light: only assets visible in Nexus Frontier should be packaged in the first scene. Other worlds are added as separate streamed scenes later.

## Import log

No third-party asset pack has been imported into the active project yet. The current Nexus Frontier is still built from Godot primitive meshes. This avoids silently adding unverified files or licensing obligations.
