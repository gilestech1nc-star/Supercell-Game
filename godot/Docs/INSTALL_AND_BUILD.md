# SUPERCELL — Install, Open, Build, Export

## Play the Godot project
1. Install Godot 4.3 or newer (standard, not .NET) from godotengine.org.
2. Unzip SUPERCELL_GILES_TECH_FINAL_GODOT.zip.
3. In Godot Project Manager choose Import and select `project.godot` inside the unzipped folder.
4. Press Play (F5). Landscape 1280x720. Controls: WASD/arrows move, Shift sprint,
   Space jump, Q Pulse, F/J Burst, K Shield, L Dash, E Use/talk, H medkit, P pause.
   Touch: left joystick, right BURST/PULSE/SHIELD/DASH/JUMP/USE/HEAL buttons.

## Build the Android APK (debug, installable)
1. In Godot: Editor > Manage Export Templates > Download and Install (matching version).
2. Install JDK 17 and Android SDK command-line tools. In Editor Settings set the
   Java SDK path and Android SDK path. Install SDK platform/build-tools Godot asks for.
3. Create a debug keystore if Godot has not: keytool -genkeypair -v -keystore debug.keystore
   -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048
   -validity 10000 -dname "CN=Android Debug,O=Android,C=US"
   Never commit keystores.
4. Project > Export > Android (preset included: SUPERCELL, com.gilestech.supercell,
   ARM64, immersive landscape, icon) > Export Project to SUPERCELL_GILES_TECH_FINAL.apk.
5. Install on phone: enable USB debugging, then `adb install -r SUPERCELL_GILES_TECH_FINAL.apk`,
   or copy the APK to the phone and open it (allow install from that source).
6. This is a signed debug APK for testing, not a Play Store production release.
   For Play: release keystore, AAB export format, Play Console internal testing.

## GitHub Actions APK
Push this project under `godot/` on branch `godot-complete-development`
(see Docs/GITHUB_BRANCH.md). The included workflow exports a debug APK artifact
named SUPERCELL-android-debug. Download it from the Actions run.

## Project structure
- scenes/main/main.tscn entry scene
- scripts/core main state machine, save, audio
- scripts/data + data/chapters.json story data
- scripts/gameplay player, world renderer
- scripts/enemies Sentinel AI (melee, ranged, boss)
- scripts/systems missions, dialogue
- scripts/ui UI kit
- assets characters, environment, branding, audio (16 original WAV files)
- Docs assessment, GDD, Android, GitHub, testing, release notes, this file
- tests/validate_project.py static validation

## Known limitations
- 2D cinematic action-adventure translation, not validated Unity 3D scenes.
- Godot editor import, APK export and physical-device testing must run where
  Godot templates, Android SDK, signing and a device exist.
- Working title: trademark clearance required before commercial release.
