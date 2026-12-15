# LAST SURVIVOR — Reuse-First Engineering Audit

Date: 2026-12-15
Target engine: Godot 4.8 stable
Target platform: Android first
Purpose: replace unnecessary from-scratch work with carefully selected, license-compatible reusable systems.

This is an engineering audit, not a claim that any external project has been integrated. External repositories are treated as untrusted source code until their scripts, import hooks, dependencies, assets, and runtime behavior are reviewed.

## Decision

Keep the current Godot 4.8 project and Android export pipeline as the production shell. Do not replace it wholesale with a different game. Reuse isolated, well-understood systems and asset packs behind clear boundaries. A wholesale template swap would risk losing the working Android build and current quest/scene foundation.

## Candidate audit

| Candidate | What it offers | Version / licence evidence | Fit for LAST SURVIVOR | Decision |
|---|---|---|---|---|
| [GOAT — Godot Open Adventure Template](https://github.com/miskatonicstudio/goat) | 3D adventure plugin with inventory, object/screen interaction, voice recordings with subtitles, settings, and dialogue integration. | Repository MIT. README identifies Godot 4.3. | Best conceptual match for modular adventure systems, but the project has moved to a plugin and its own README warns documentation may be outdated. Third-party models include CC-BY-NC assets, so those models must not be carried into a commercial-ready project. | **System reference / conditional code candidate.** Audit all editor/import callbacks and runtime scripts before enabling. Do not import its demo assets. |
| [Adventure Game Template](https://github.com/naddicott-dtech/AdventureGameTemplate) | Room-based exploration, inspect/pickup/switch/door interactions, flags, simple inventory, NPC conversations, manual save/load. | Repository MIT. Godot 4.5. | 2D, not a 3D game foundation. Its quest-like flags, room transitions, and save concepts are useful reference patterns. | **Reference only.** Do not use as the game base. |
| [Godot Mobile Template](https://github.com/KyleMcMullin/GodotMobileTemplate) | Mobile menus, navigation, settings, audio preferences, touch input patterns, tests and CI. | Repository MIT. Godot 4.7.1. | Useful for mobile UX and project organization, but its export preset is a placeholder and it bundles optional native service integrations that this project does not need. Current project targets Godot 4.8. | **Reference only.** Borrow only specific, dependency-free UI patterns after review. |
| [3D Exploration / Inventory Project](https://github.com/yassine-mathlouthi/3d-horror-game) | Godot 3D exploration, item pickup, inventory UI, mobile joystick addon, animated model and scene optimization. | Repository Apache-2.0. Godot 4.5. | First-person and uses a distinct atmosphere; asset licensing is mixed/individually scoped and not established by the code licence. Some useful architecture may be inspected, but assets and complete project are not suitable as a drop-in base. | **Selective code reference only.** Do not copy its art/assets without individual licence review. |
| [Kenney Nature Kit](https://kenney.nl/assets/nature-kit) | 330 nature assets. | Creator page states CC0. | Useful environment source; still needs style and Android import checks. | **Asset candidate; import separately.** |
| [Kenney Modular Dungeon Kit](https://kenney.nl/assets/modular-dungeon-kit) | 40 modular environment assets. | Creator page states CC0. | Useful for selected interior/ruin spaces. | **Asset candidate; import separately.** |
| [Quaternius Stylized Nature MegaKit](https://quaternius.com/packs/stylizednaturemegakit) | 116 stylized nature models and glTF format. | Creator page states CC0, but says only 60–70% of the pack is free; the complete engine implementation/source content may require paid access. | Good art direction for stylized environments; use only the free downloadable subset. | **Asset candidate; verify free download contents first.** |

## Security and supply-chain gate

GOAT's public issue tracker contains an open report about potentially high-privilege editor/import callbacks. This report is not proof of an exploit, but it is enough reason not to enable the plugin blindly. Before any integration:

1. Review every EditorPlugin, EditorImportPlugin, tool script, import callback, and @tool script.
2. Check all external dependencies and pinned versions.
3. Compare the code to the repository's MIT licence and preserve required notices.
4. Exclude all demo assets with non-commercial or unclear terms.
5. Run import and startup checks in an isolated CI job before merging anything into the production branch.

No external plugin should be allowed to run arbitrary editor-time code merely because its gameplay feature looks useful.

## Integration architecture

Keep the existing project as the stable shell:

- **Game shell:** project settings, Android export, boot flow, scene routing, safe-area UI.
- **Player & camera:** retain current implementation until a replacement demonstrably improves touch control, camera behavior, and Android performance.
- **Interaction & quests:** evaluate reusable interaction/dialogue/quest modules independently; preserve the current quest IDs and save compatibility.
- **Inventory & collectibles:** add as a standalone module with resource-based item definitions; no dependency on an unrelated demo game.
- **World content:** use separate world scenes and shared environment materials; keep only assets required by the current Android slice.
- **Save service:** one versioned save format, with migrations when fields change.
- **Local multiplayer:** a separate later module; do not introduce online services or API keys into the offline core.

## Acceptance checklist for any imported module

- [ ] Exact source repository, commit/tag, author, and licence recorded.
- [ ] Runtime code and editor-time code reviewed separately.
- [ ] All included third-party assets and fonts checked individually.
- [ ] No mandatory paid service, account, API key, telemetry, ad SDK, or purchase SDK.
- [ ] Godot 4.8 import succeeds.
- [ ] Headless startup succeeds.
- [ ] Android debug export succeeds.
- [ ] Touch controls, aspect ratios, and safe areas reviewed.
- [ ] APK size and memory/performance impact measured.
- [ ] Existing quest progress and scene behavior remain intact.
- [ ] Changes isolated on the production branch and reversible.

## Current status

No external project or plugin has been merged into the active game. The existing Godot 4.8 project, Android CI workflow, quest loop, and Nexus Frontier blockout remain the production foundation. The next technical step is to inspect GOAT's code-only modules in isolation and decide whether any can be safely adapted; the alternative is to keep the current systems and reuse only independent MIT/CC0 components.