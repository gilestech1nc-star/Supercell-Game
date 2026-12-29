# SUPERCELL Android Build Guide

This guide applies to the official Godot 4.5.1 project on `godot-main-game`. The Unity project on `main` is preserved legacy work.

## Continuous integration (recommended)

Workflow: [SUPERCELL Android Development Build](../../actions/workflows/supercell-android.yml)

The workflow is triggered by relevant pushes to `godot-main-game` or manually from the repository's Actions tab.

The workflow installs:
- Java 17 (Temurin)
- Android SDK platform 35
- Android build-tools 35.0.0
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

## Movement controls for Stage 1

- Keyboard: **W/A/S/D** to move, **Shift** to run, **Space** to jump.
- Touch: left side to move, right side to look, lower-right action area to jump; the existing touch sprint gesture is retained.
- Stage 1 does not redesign the mobile buttons or touch layout.

## Evidence required before calling a build complete

Record the exact commit SHA and Actions run URL. Confirm all workflow steps pass and the APK artifact exists. Report the actual APK size and Android minimum version from the exported package/configuration. A smoke test is not a substitute for testing movement on a physical Android device.
