# SUPERCELL Engine Decision

**Decision date:** 29 December 2026  
**Decision owner:** Project owner  
**Status:** Approved, conditional  
**Official engine:** Godot 4.5.1  
**Official development branch:** `godot-main-game`  
**Preserved legacy branch:** `main` (Unity project)

## Decision

Godot 4.5.1 is the official engine for active SUPERCELL development. All new approved game work and Android development builds must use the `godot-main-game` branch.

This decision is conditional on the project meeting its movement, animation, Android build and device-validation gates. If Emerson cannot move correctly with the required animation states, or Android exports repeatedly fail after reasonable diagnosis and fixes, development pauses for an explicit engine reassessment.

## Engine lock and preservation rules

1. No engine switch, migration or change of official engine is allowed without the project owner's explicit approval.
2. `godot-main-game` is the active source of truth for Godot development and Android builds.
3. `main` remains the preserved Unity branch. Do not delete it, force-push over it, rewrite its history, or remove its Unity project files without explicit permission.
4. Unity-specific assets, scripts, scenes and pipeline work are legacy material; they are not assumed to be compatible with Godot.
5. Do not silently move or archive Unity files. Any future folder reorganisation requires an explicit, reviewed plan and owner approval.
6. Keep changes scoped to the approved stage. Stage 1 is Emerson locomotion only: idle, walk, run, jump, fall and land. Combat, dodge, abilities, mobile-button redesign and environment redesign are out of scope.

## Animation evidence gate

The Godot 4.5.1 imported-scene audit on 29 December 2026 confirmed the same six authored animation clips in all nine character FBX scenes: `Idle`, `Jump`, `Pulse`, `Run`, `Talk` and `Walk`.

| Character | Authored source clips | Missing Stage 1 source clips |
|---|---|---|
| Emerson | Idle, Walk, Run, Jump | Fall, Land |
| Diamond | Idle, Walk, Run, Jump | Fall, Land |
| Harrison | Idle, Walk, Run, Jump | Fall, Land |
| Hubert | Idle, Walk, Run, Jump | Fall, Land |
| Lawrencia | Idle, Walk, Run, Jump | Fall, Land |
| Mary-Ann | Idle, Walk, Run, Jump | Fall, Land |
| Patrice | Idle, Walk, Run, Jump | Fall, Land |
| Patrick | Idle, Walk, Run, Jump | Fall, Land |
| Tony | Idle, Walk, Run, Jump | Fall, Land |

Every character also has authored `Pulse` and `Talk` clips. Those are not part of Stage 1.

Emerson's live controller now prefers the imported `Idle`, `Walk`, `Run` and `Jump` clips. It generates only `Fall` and `Land` as procedural pose-based fallbacks because those two source clips are absent. The generated fall/land clips are placeholders, not authored animation takes. CI verifies clip selection and live state transitions; visual polish still requires a physical-device review.

## Android CI build

The official workflow is:

`.github/workflows/supercell-android.yml`

It runs on pushes to `godot-main-game` when relevant Godot/game asset/workflow paths change, and can also be started manually with GitHub Actions' **Run workflow** control.

The workflow currently:
1. Checks out the repository branch.
2. Installs Java 17 (Temurin).
3. Installs Android SDK platform 35 and build-tools 35.0.0.
4. Downloads Godot 4.5.1 stable and matching 4.5.1 Android export templates.
5. Verifies the nine character FBX source files.
6. Imports and headlessly validates the Godot project and main scene.
7. Runs the Emerson movement smoke test.
8. Creates an ephemeral CI-only Android debug signing key.
9. Exports an ARM64 Android development APK.
10. Uploads `SUPERCELL-Android-Development.apk` as the `SUPERCELL-Android-Development` workflow artifact for 14 days.

A workflow run is not considered successful until all validation steps and the APK export/upload complete successfully. A previous successful run from before a code change does not validate that later change.

## Local Android export prerequisites

- Godot **4.5.1 stable**.
- The matching Godot **4.5.1 Android export templates** installed through Godot's export-template manager.
- Java 17.
- Android SDK with platform 35 and build-tools 35.0.0.
- The Android export preset in `export_presets.cfg`.

Open the project in Godot 4.5.1, allow the initial asset import to finish, then use **Project → Export → Android** and choose the Android preset. For a development test build, export a debug APK. For a Play Store release, configure a separately protected release keystore and export an AAB; never commit keystore files or passwords to the repository.

## Downloading the CI APK

1. Open the repository's **Actions** tab.
2. Open the successful **SUPERCELL Android Development Build** run for the exact commit being tested.
3. Confirm the run's commit SHA matches the intended `godot-main-game` commit.
4. Under **Artifacts**, download `SUPERCELL-Android-Development`.
5. Extract the ZIP and install `SUPERCELL-Android-Development.apk` on a compatible ARM64 Android device.

The artifact is a development/debug APK, not a Play Store release. Its size and minimum Android version must be reported from the actual exported APK and preset, not guessed from earlier builds.

## Stage 1B — controls, HUD and full-screen acceptance

Stage 1B follows the Emerson animation gate and is limited to the live Calder gameplay scene and phone presentation. It does not expand combat, add new abilities, redesign the Calder environment or begin Stage 2.

Required work:
- landscape immersive fullscreen with expand-to-fill aspect handling and notch-safe UI;
- dynamic left joystick with a deadzone, graded walk/run input, independent multi-touch camera drag and reliable release/focus-loss reset;
- smooth third-person follow and turn, collision-aware spring arm, jump input and safe recovery if the player leaves the playable floor;
- readable objective/distance/direction, health, stamina and Pulse status, compass/radar, pause/settings and contextual interaction prompt;
- Dodge remains visibly unavailable until its later approved gameplay stage;
- settings are reported honestly by whether each setting is implemented and actually affects the runtime.

The Stage 1B automated smoke test checks required HUD/control nodes, fullscreen landscape project settings, and the existing Emerson locomotion state transitions. This is an automated structural/logic gate only. It does not certify screen layout, touch ergonomics, visual animation quality, notch behaviour or performance on the owner's phone. Physical-device acceptance remains mandatory.

## Stage 1 acceptance and reporting

Stage 1 is limited to Emerson in the live Calder player scene:
- Idle while stationary.
- Walk at normal movement speed.
- Run while sprint input is held.
- Jump on takeoff.
- Fall while airborne and descending.
- Land on ground contact and return cleanly to idle or locomotion.

Before Stage 1 code changes, provide the nine-character source animation audit, with Emerson first. After implementation, run the Android GitHub Actions workflow, inspect logs, fix failures and rerun as necessary. Report only verified results, including:
- commit SHA and workflow run link;
- successful APK artifact link;
- actual APK file size;
- Android minimum version from the export configuration/APK metadata;
- controls used to test movement;
- which animations are authored source clips, procedural placeholders, missing or visually unverified.

Do not call Stage 1 complete based solely on a successful script smoke test. It must also export successfully and receive a real-device movement check.

## Current baseline at decision time

The Godot branch head when this decision was recorded was:

`d020fbd6d6fe110fbca20dcb8467303125e33925`

This is a recorded baseline, not a claim that the latest Stage 1 implementation or Android export has passed.


## Stage 1B Android build record — 29 December 2026

- Build branch: `godot-main-game`
- Build source commit: `dc364defabc85f9601bc145d73fe598a5f`
- GitHub Actions run: [#71 — successful Android ARM64 export](https://github.com/gilestech1nc-star/Supercell-Game/actions/runs/52566630879)
- Godot: 4.5.1
- APK: 30,196,321 bytes (28.80 MiB)
- Android minimum SDK: 24 (Android 7.0), verified from the exported APK manifest by CI.
- Android target SDK: 35, verified from the exported APK manifest by CI.
- APK SHA-256: `d98aa092bf71d93cb7875d4e5c46561239bdf1ea8a5fe837debf128bf740726e`
- Automated project import, nine-character audit, Emerson locomotion/HUD smoke test, APK export, SDK metadata check and artifact upload all passed.

This is a development build for owner testing. The CI result does not establish visual quality, notch safety, touch comfort, thermal behaviour or stable 30 FPS on a physical phone. Stage 1B remains pending owner device acceptance. Stage 2 is locked until that approval.
