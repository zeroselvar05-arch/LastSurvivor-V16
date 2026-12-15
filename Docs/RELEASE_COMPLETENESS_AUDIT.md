# LAST SURVIVOR — Release Completeness Audit

Audit date: 2026-12-16
Active branch: `production/godot-foundation`
Engine target: Godot 4.8
Primary target: Android (arm64)
Release status: **NOT COMPLETE — prototype foundation only**

This checklist is the release gate. A successful APK export proves only that the current project can be packaged; it does not prove that the game is content-complete, playable end-to-end, performant on target phones, or ready for release. Items marked partial or missing must not be represented as finished.

## 1. Verified implementation today

| System | Evidence in current branch | Status |
|---|---|---|
| Godot 4.8 project and Android export preset | `GodotProject/project.godot`, `export_presets.cfg` | Implemented |
| Android arm64 debug export workflow | `.github/workflows/godot-android-apk.yml`; successful run 49656582788 | CI verified |
| Headless import/startup | Foundation workflow run 49656582651 | CI verified |
| Basic 3D player capsule and follow camera | `Scenes/Player.tscn`, `Scripts/player_controller.gd` | Prototype |
| Touch movement joystick and camera drag | `Scripts/virtual_joystick.gd`, player controller | Prototype |
| Nexus Frontier blockout | `Scripts/nexus_frontier_builder.gd` | Prototype geometry |
| Nexus introductory quest | `Scripts/quest_manager.gd`, `interaction_controller.gd`; relic, three saved waystones, and gate | First multi-stage exploration loop |
| Local quest, inventory, world-flag, and checkpoint persistence | SaveService ConfigFile schema 3 in user data | Partial; save slots and corruption recovery remain |
| Interaction prompt | runtime HUD button and keyboard fallback | Prototype |
| Nexus Wayfinder NPC | Stylized primitive guide character with proximity talk interaction | First NPC prototype |
| Dialogue panel | Reusable bilingual dialogue panel with sequential lines and pause-safe UI | First dialogue framework; branching/choices remain missing |
| Three-waystone puzzle | Three independently saved waystone activations gate the Nexus gate objective | First persistent environmental puzzle |
| Title screen | Begin/continue entry flow, offline-save status, and exit action | Prototype shell; visual/safe-area polish remains |
| Collectible pickup | Memory Shard node, saved inventory count, HUD counter | One-item vertical-slice mechanic |
| Pause overlay | Runtime pause panel with resume, local checkpoint save, camera sensitivity | Prototype; device safe-area review pending |
| Player checkpoint | Position and camera orientation restored from local save | Implemented; suspend/resume and corruption tests pending |

## 2. Release-blocking missing or incomplete systems

### Game shell and user experience
- [ ] Production title screen, new game, continue, and exit flow. (A first title screen with begin/continue detection and exit is implemented; new-game reset/save-slot design remains.)
- [ ] Production pause menu and safe resume behavior. (A prototype pause overlay and resume action now exist.)
- [ ] Settings: audio, graphics/performance, language, controls, camera sensitivity. (A live camera-sensitivity slider now exists; persistence and broader settings remain.)
- [ ] Save slots or a clearly defined single-save flow, versioned save schema, corruption recovery, and migration. (Schema 3 now stores quest, inventory, world flags, and player checkpoint state; robust backup/recovery remains.)
- [ ] Android safe-area handling, different aspect ratios, back-button behavior, and touch target sizing.
- [ ] Loading screens, scene transitions, and graceful error handling.

### Player and presentation
- [ ] Final original anime player character model and coherent visual identity.
- [ ] Production-quality locomotion/idle/interaction animations.
- [ ] Character profile, story, abilities used for exploration, and progression UI.
- [ ] Camera collision/occlusion handling and tested touch-camera feel.
- [ ] Accessibility and readable UI scaling.

### World and narrative
- [ ] Nexus hub expanded beyond the current small blockout.
- [ ] Shadow Realm, Magic Realm, Slayer Realm, and Dragon Realm built as distinct playable regions.
- [ ] Traversal/transition system between regions and return-to-Nexus flow.
- [ ] Main story arc, chapter objectives, dialogue, NPCs, and companion interactions. (A first Nexus guide NPC and reusable linear dialogue panel now exist; branching, choices, and story content remain.)
- [ ] Side quests, environmental puzzles, discoveries, collectibles, and rewards. (A three-stone persistent Nexus puzzle now gates the first quest's final gate interaction.)
- [ ] World map, navigation cues, landmarks, and quest tracking.
- [ ] Production environment art, lighting, sky, weather/ambient effects, and optimized collision.

### Gameplay systems
- [ ] Reusable interaction framework for objects, NPCs, doors, clues, and puzzle devices. (The first NPC proximity interaction now shares the mobile interaction control; generalized interactable interfaces remain.)
- [ ] Full item catalog, inventory screen, collection history, inspection, and item-use rules. (A single persistent Memory Shard pickup and counter now exist as a first implementation.)
- [ ] Quest data model with prerequisites, branching outcomes where needed, rewards, and save persistence. (The opening quest now has a relic prerequisite, three saved waystone flags, a gate stage, and completion state; reusable branching/reward data remains.)
- [ ] Character progression and ability unlocks.
- [ ] Exploration/survival loop, resource tracking, safe rest/checkpoint rules, and balanced difficulty.
- [ ] Tutorial/onboarding that teaches controls and core systems.
- [ ] Full end-to-end campaign path with a defined ending and post-completion state.

### Audio and localization
- [ ] Licensed/original music, ambient sound, and interaction feedback.
- [ ] Audio mixer and independent volume settings.
- [ ] Arabic and English UI/dialogue support with font coverage and right-to-left review.
- [ ] Subtitles and text-speed/readability settings where dialogue audio is used.

### Multiplayer and offline behavior
- [ ] Offline single-player verified without network access, including first launch and saved progress.
- [ ] Local Wi-Fi/hotspot multiplayer architecture and host/join flow.
- [ ] Disconnect/reconnect handling and local session state rules.
- [ ] Multiplayer synchronization tests on at least two Android devices.
- [ ] Clear separation between offline core and optional future online services.
- Note: local multiplayer is not implemented in the current prototype.

### Quality, performance, licensing, and release
- [ ] Import and review actual third-party asset archives; retain exact licence files/notices.
- [ ] Final art consistency review; exclude incompatible, paid-only, or unclear-license content.
- [ ] Automated scene, script, save/load, quest, and transition tests.
- [ ] Android device testing across low/mid-range hardware, memory, thermal, battery, and frame-time checks.
- [ ] APK size budget and texture/audio compression review.
- [ ] Touch usability, orientation, suspend/resume, permissions, and Android version checks.
- [ ] No required API keys, paid services, forced accounts, ads, or telemetry in the offline core.
- [ ] Release signing key securely managed by the owner; do not use the temporary CI debug key for release.
- [ ] Final release build, checksum, install/upgrade test, and complete regression pass.
- [ ] Credits and third-party notices included in the game.

## 3. Acceptance rule

The game is not "complete" until:
1. Every release-blocking item above is implemented or explicitly removed from the agreed game scope.
2. The full campaign can be played from first launch to ending, with progress saved and restored.
3. All four realms and the Nexus are present if they remain part of the agreed vision.
4. Offline single-player works without a network connection.
5. Local Wi-Fi/hotspot multiplayer works if it remains a release requirement.
6. The final Android build passes automated checks and real-device verification.
7. All assets have verified licences and the release is signed with an owner-controlled release key.

## 4. Next implementation order

1. Stabilize project shell: new-game/save-slot flow, production pause/settings, save recovery, and safe-area UI.
2. Complete one polished vertical slice in Nexus Frontier: player presentation, exploration, NPC dialogue, collectible/inventory, puzzle, quest, checkpoint, and transition.
3. Build the four realms using reusable world/quest/interaction systems and curated assets.
4. Add campaign progression, audio, localization, and full offline save behavior.
5. Implement local Wi-Fi multiplayer as an isolated feature and verify it on multiple devices.
6. Run performance, compatibility, licensing, and end-to-end release gates.

## 5. Honesty note

The current APK artifact is a **debug proof-of-concept**, not a finished game. The current branch contains a small procedural test area, a placeholder capsule player, and one short quest. No final character art, full realms, inventory, campaign, NPC dialogue system, or LAN multiplayer is present yet. This audit intentionally records those gaps so the project cannot be mistakenly marked complete because CI happens to pass.
