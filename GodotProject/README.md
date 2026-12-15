# LAST SURVIVOR — Godot Android Foundation

This is the active, reversible Android-first Godot implementation branch. The legacy Unity prototype and archived V16 ZIP remain preserved and untouched.

## Verified build pipeline
- Godot 4.8 stable.
- Android debug APK export for arm64-v8a.
- GitHub Actions verifies the APK exists and uploads it as `LAST-SURVIVOR-ANDROID-POC`.
- The first verified artifact was exported and downloaded from Actions on 2026-12-15.
- This is a development proof-of-concept, not a release build.

## Current playable foundation
- 3D CharacterBody player with third-person follow camera.
- Keyboard directional movement for desktop validation.
- On-screen virtual joystick for touch movement.
- Right-side touch drag rotates the camera.
- Basic ground collision and a rotating relic landmark.

## Current limitations
- Placeholder capsule character and primitive environment only.
- No final anime character assets, animation controller, combat, quests, save system, or LAN multiplayer yet.
- Debug signing is temporary. A release build requires a deliberate signing/release process.

## Build
The Android APK is built by the GitHub Actions workflow:
`.github/workflows/godot-android-apk.yml`

Do not overwrite the preserved legacy Unity project or archived ZIP when extending this branch.

## Nexus Frontier environment blockout
- Procedural low-poly ruins, seven waystones, a crystal garden, and the Nexus gate are generated at runtime.
- The blockout uses built-in primitive meshes and materials; no external assets or network calls are required.
- The ground and collision area have been expanded for the first exploration space.
