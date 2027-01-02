# SUPERCELL — Godot Edition

By **GilesTech Studios**. Android-first, offline, single-player cinematic action-adventure set in Calder, 2038.

Emerson, Diamond and ECHO follow a repeating signal in the Supercell storm, restore Market Row, recover a missing transit record, enter the Archive Vault, defeat the Sentinel Warden, and choose whether Calder gets its memory back.

> Working title. Trademark clearance is required before public commercial release because a major game publisher uses the name Supercell. This was already noted in the original repository.

## Play in Godot
1. Install Godot 4.3 or newer from godotengine.org.
2. Import this folder by selecting `project.godot`.
3. Press Play / F5.
4. Landscape 1280x720. Touch joystick and buttons on Android; WASD/arrows, Q pulse, F/J burst, K shield, L dash, E use, H medkit, P pause on desktop.

## Campaign
1. Signal in the Rain — meet Diamond, shards, first Memory Echo, Sentinels.
2. Kiosk Blackout — power cells, unlock Energy Shield.
3. The Transit Line — Diamond's brother, unlock Phase Dash.
4. Archive Vault — Memory Echo, Sentinels, Sentinel Warden boss.
5. Supercell Heart — relay defence, Warden Prime, final choice, two endings, New Game+.

Systems: splash, menu, continue, chapters, settings (music, SFX, subtitles, screen shake, difficulty), dialogue, ordered objectives, combat, abilities, enemy patrol/chase/attack/retreat/stun, boss phases and summons, XP/levels, shards, medkits, trust, pause, game over/retry, chapter rewards, ending, JSON save with corrupt-file fallback, original synthesized music/SFX/rain.

## Structure
- `scenes/main/main.tscn` — entry scene
- `scripts/core/` — main state machine, save, audio
- `scripts/data/` + `data/chapters.json` — authored story data
- `scripts/gameplay/` — player controller, world renderer
- `scripts/enemies/` — Sentinel AI
- `scripts/systems/` — missions, dialogue
- `scripts/ui/` — UI kit
- `assets/` — original characters, Calder environment, branding, audio
- `Docs/` — assessment, GDD, Android, GitHub, testing, release notes
- `tests/validate_project.py` — static project validation

## Android
Export preset `Android` is included: package `com.gilestech.supercell`, arm64-v8a, immersive landscape, icon, minimal permissions (vibrate only). See `Docs/ANDROID_BUILD.md`. An APK must be exported with Godot export templates and Android SDK/JDK, or by the included GitHub Actions workflow on the `godot-complete-development` branch. No fake APK is included.

## GitHub
Target branch: `godot-complete-development`. See `Docs/GITHUB_BRANCH.md` for exact non-destructive commands. Do not overwrite `main` history.

CI note: the Android workflow also performs explicit GDScript parsing checks and installs the matching Godot Android Gradle build template before exporting.
