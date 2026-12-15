# LAST SURVIVOR — Godot Android Foundation

This is the active, reversible Android-first Godot implementation branch. The legacy Unity prototype and archived V16 ZIP remain preserved and untouched.

## Verified build pipeline
- Godot 4.8 stable.
- Android debug APK export for arm64-v8a.
- GitHub Actions verifies the APK exists and uploads it as `LAST-SURVIVOR-ANDROID-POC`.
- The current proof-of-concept artifact has been downloaded and its ZIP/APK archive integrity checked.
- This is a development proof-of-concept, not a release build or a device-tested final game.

## Current playable foundation
- 3D CharacterBody player with third-person follow camera.
- Keyboard directional movement for desktop validation.
- On-screen virtual joystick for touch movement.
- Right-side touch drag rotates the camera.
- Procedural Nexus Frontier blockout: twelve ruin pillars, seven waystones, nine crystals, and the Nexus gate.
- Relic-led opening quest: find the relic, awaken three independently saved waystones, then reach the Nexus gate.\n- Title screen offers begin/continue based on locally saved progress; the HUD stays hidden until the player enters the world.
- Local quest progress persistence using Godot ConfigFile in the user data directory.
- Mobile interaction button and keyboard interaction fallback.
- First Nexus Wayfinder NPC with proximity-based talk interaction.
- Reusable bilingual linear dialogue panel with pause-safe presentation.
- First title screen with begin/continue detection and exit action.
- Persistent three-waystone puzzle gating the Nexus gate objective.
- Ground collision aligned to the world-space floor plane.

## Release completeness

The project is currently a prototype foundation, not a complete game. The release-blocking feature checklist and acceptance gates are maintained in `Docs/RELEASE_COMPLETENESS_AUDIT.md`. A successful APK export is not a completion claim.

## Current limitations
- Placeholder capsule character and primitive environment only.
- No final anime character art, production animation, peaceful companion AI, or LAN multiplayer yet.
- The APK is arm64-v8a and debug-signed with a temporary key.
- Archive integrity and CI startup/export checks do not replace a real-device play test.
- A release build requires a deliberate signing and release process.

## Build
The Android APK is built by the GitHub Actions workflow:
`.github/workflows/godot-android-apk.yml`

The headless import/startup check is defined in:
`.github/workflows/godot-foundation.yml`

Do not overwrite the preserved legacy Unity project or archived ZIP when extending this branch.

## Reuse-first engineering
The external project audit, integration decisions, and security gates are documented in `Docs/REUSE_FIRST_ENGINEERING_AUDIT.md`. The project remains the stable production shell; external modules are only candidates until reviewed and tested.

## Asset policy
The curated candidate list, creator-page licence evidence, and import gates are maintained in `Docs/ASSET_REGISTRY.md`. No third-party pack has been imported yet; the current blockout still uses built-in primitive meshes and materials. Each pack must pass licence, Godot 4.8 import, visual consistency, and Android size/performance checks before inclusion.
