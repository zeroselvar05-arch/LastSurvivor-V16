# LAST SURVIVOR — Engine Decision Record

Date: 2026-12-15
Status: Provisional selection; Android proof-of-concept pending.

## Decision
Use Godot 4.8 stable as the leading engine candidate for a reversible Android-first proof-of-concept.

## Why
- Open-source engine under the MIT license; no Unity-style paid seat/license is required.
- Native 3D scene workflow and Android export support.
- Can be run headlessly in a cloud CI workflow.
- The existing Unity repository is only a small prototype on Unity 2022.3.20f1 and does not establish a working Android build.

## Preserved legacy sources
- `LastSurvivor-V16` archive remains untouched.
- Existing Unity project remains untouched.
- The Godot proof-of-concept is isolated under `GodotProject/`.

## Required proof before final commitment
1. Godot project imports successfully in CI.
2. Android SDK/JDK/export templates are configured in a reproducible workflow.
3. A real APK is produced and passes package/signature/integrity checks.
4. Offline Android launch and 3D rendering are confirmed.
5. Touch input, local save, and LAN feasibility are assessed before production scale-up.

## Cost policy
Prefer public GitHub repositories and standard GitHub-hosted runners. GitHub documents standard runner usage in public repositories as free; artifact storage remains subject to account storage allowances and retention limits. Do not introduce paid infrastructure or a payment-card requirement without explicit review.

## Scope
This repository contains game development files only. No in-game world editor, player content-creation toolkit, or game-making platform is part of the product.
