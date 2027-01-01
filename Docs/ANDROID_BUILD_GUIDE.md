# SUPERCELL Android Build Guide

This guide applies to the official Godot 4.5.1 project on `godot-main-game`. The Unity project on `main` is preserved legacy work.

## Continuous integration (recommended)

Workflow: [SUPERCELL Android Development Build](../../actions/workflows/supercell-android.yml)

The workflow is triggered by relevant pushes to `godot-main-game` or manually from the repository's Actions tab.

The workflow installs:
- Java 17 (Temurin)
- Android SDK platform 35
- Android build-tools 35.0.0
- Export preset minimum Android API 24 (Android 7.0)
- Export preset target Android API 35
- Godot 4.5.1 stable
- Matching Godot 4.5.1 Android export templates

It validates the project and main scene, verifies the nine character FBX files, runs the Emerson movement smoke test, exports an ARM64 debug APK and uploads the artifact named `SUPERCELL-Android-Development`.

### Download the APK

1. Open the repository's **Actions** tab.
2. Select the latest successful **SUPERCELL Android Development Build** run for the exact commit you intend to test.
3. Check that the run's commit SHA matches the latest intended `godot-main-game` commit.
4. Download the `SUPERCELL-Android-Development` artifact ZIP.
5. Extract and install `SUPERCELL-Android-Development.apk` on an ARM64 Android device.

Artifacts are retained for 14 days. The CI artifact is a development/debug APK, not a signed Play Store release.

## Local build

### Requirements

- Godot 4.5.1 stable.
- Godot 4.5.1 Android export templates.
- Java 17.
- Android SDK platform 35 and build-tools 35.0.0.
- Android export preset from `export_presets.cfg`.

In Godot, open **Editor → Manage Export Templates** and install the matching 4.5.1 templates. Configure the Android SDK and Java paths in Editor Settings, then open **Project → Export** and select the Android preset.

For a local development build, choose **Export Project → Debug** and save an APK. The configured preset targets ARM64 (`arm64-v8a`).

### Release signing

Do not use the ephemeral CI debug key for a public release. Create and securely back up a dedicated release keystore, configure it in the Android export preset or protected CI secrets, and never commit the keystore or passwords. Export an AAB for Google Play distribution.

## Stage 1B phone controls

- Keyboard: **W/A/S/D** move, **Shift** run, **Space** jump, **E** interact, **Esc** pause.
- Touch: use the always-visible fixed joystick in the lower-left safe area to move; greater joystick displacement requests a run.
- Touch and drag on open space on the right half to rotate the camera independently. The movement and camera fingers must work simultaneously.
- Use the round **JUMP** button to jump.
- **INTERACT** appears when Emerson is close enough to Diamond.
- **PULSE** remains the existing story action when it is unlocked.
- **DODGE** performs a short directional evade with a one-second cooldown; its imported dodge animation plays when the character has a matching clip.
- Pause and settings are separate HUD buttons.

Jump input is buffered briefly so a tap just before landing can still trigger. Multiple fingers should be able to operate movement, camera and an action button at the same time. Touch controls must release cleanly when a finger lifts or the app loses focus. The manual phone checklist in [CONTROLS_TEST.md](CONTROLS_TEST.md) is required before Stage 1B approval.

The project uses landscape immersive fullscreen and an expand-to-fill viewport aspect. The HUD is placed inside a display-safe-area root. Confirm this on a real phone: emulators and headless CI cannot validate every notch/cutout layout.

## Stage 1B settings boundary

The in-game settings panel exposes Low/Medium/High/Auto graphics quality, brightness, camera sensitivity, joystick size, button size and opacity, master/music/SFX bus sliders, vibration, dialogue subtitles and an FPS counter. Values are saved locally and applied immediately. The audio sliders control the Godot audio buses; no final music or sound assets are included yet, so their audible effect must be tested once audio is present.

## Evidence required before calling a build complete

Record the exact commit SHA and Actions run URL. Confirm all workflow steps pass and the APK artifact exists. Report the actual APK size and Android minimum version from the exported package/configuration. A smoke test is not a substitute for testing movement on a physical Android device.


## Latest Stage 1B build

The verified development build is GitHub Actions run [#71](https://github.com/gilestech1nc-star/Supercell-Game/actions/runs/52566630879), from source commit `dc364defabc85f9601bc145d73fe598a5f`.

- APK size: **30,196,321 bytes (28.80 MiB)**.
- Minimum SDK: **24 / Android 7.0**.
- Target SDK: **35**.
- Architecture: ARM64.
- APK SHA-256: `d98aa092bf71d93cb7875d4e5c46561239bdf1ea8a5fe837debf128bf740726e`.

The build is automated-test-passed, not phone-visual-verified. Stage 1B stays open until the owner tests the APK and approves the controls/HUD/fullscreen experience.
