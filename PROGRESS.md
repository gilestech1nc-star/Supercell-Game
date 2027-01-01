# SUPERCELL production progress

## Active development

- Engine target: Godot 4.5.1 stable, GDScript, Android ARM64.
- Primary UI direction: premium navy glass with cyan, red and restrained gold accents.
- Controls branch: `mobile-controls-rework`.
- Parallel UI branch: `milestone-1-lobby-heroes`.
- Controls milestone is **not accepted** until CI is green and the owner completes the physical-device checklist in `Docs/CONTROLS_TEST.md`.

## Milestone 1 — lobby and heroes

Status: **IN DEVELOPMENT — CI / visual QA pending**

Implemented in the parallel branch:
- Guest entry and local profile persistence.
- Home lobby navigation and wallet display.
- Heroes roster with roles, rarity, power and unlock costs.
- Hero detail screen with level, power, skills and upgrade action.
- Battle mode selection entry points.
- Shop purchases using local earned coins/gems.
- Daily reward and mission panels.
- Settings for graphics quality, music, SFX, vibration, camera sensitivity and joystick size.
- Emerson preview loads only from `res://assets/characters/emerson/emerson.glb`; it deliberately does not substitute another character when the owner's model is absent.

Not yet proven:
- Godot parse/import and Android export on this branch.
- Actual Emerson 3D preview, because the uploaded source is not yet in the repository.
- Face likeness, UVs, rig, materials and animation.
- Screenshots from the Godot runtime at phone aspect ratio.
- Shop and mission integration with real match result events.

## Emerson owner asset intake

A user-uploaded GLB was inspected in the conversation as `hy3d-model.glb` (GLB 2.0, 360,912 bytes). The mesh has 10,002 vertices and 20,000 triangles. The file contains no UV attributes, normals, materials, skin, skeleton or animation tracks. No face-reference photo files were present in the upload batch.

Do not use an unrelated character model for Emerson. Do not claim facial likeness or final rigging until owner reference photos and the prepared model are available.

Required repository asset location:
`assets/characters/emerson/source/emerson_white.glb`

Target output:
`assets/characters/emerson/emerson.glb`

## Evidence policy

For every milestone, record the exact commit SHA, CI run URL, APK artifact, artifact/APK size, screenshots, automated test results and physical-device results. A headless test is not proof of touchscreen behaviour or phone performance.
