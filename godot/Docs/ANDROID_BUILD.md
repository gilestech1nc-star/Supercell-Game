# Android Build

Included: `export_presets.cfg` preset `Android`, package `com.gilestech.supercell`, version 1.0.0 (code 1), arm64-v8a, immersive landscape, `icon.png`, vibrate permission only, no internet/storage/camera/location.

## Local APK
1. Install Godot 4.3+ and matching export templates (Editor > Manage Export Templates).
2. Install JDK 17 and Android SDK command-line tools; in Godot Editor Settings set Java SDK and Android SDK paths.
3. Create a debug keystore for testing or a release keystore for distribution. Never commit keystores or passwords.
4. Project > Export > Android > Export Project to `build/android/SUPERCELL.apk`.
5. Install on a device: `adb install -r build/android/SUPERCELL.apk`.
6. Test: splash, menu, continue after force-stop, touch joystick/buttons, pause/settings, chapter completion, boss, ending, audio volumes, performance/thermals.

## AAB
In the Android preset set Gradle export format to AAB where supported by your Godot/templates version, sign with the release keystore, export, and upload to Play Console internal testing first.

## CI
`.github/workflows/godot-android.yml` is included for the `godot-complete-development` branch. It must be run on GitHub with Actions enabled; review its Godot version and signing secrets before release. Debug APK artifacts are for testing, not store release.

## Honesty note
This delivery environment had no Godot binary, Android SDK export templates, signing key, or physical device, so no APK is claimed or faked here. The preset, icon, package ID, workflow and steps are ready for the first real export.
