# SUPERCELL

**Game title:** SUPERCELL  
**Subtitle:** CALDER • 2038  
**Tagline:** One discovery will connect two families.

SUPERCELL is a single-player, Android-first science-fiction adventure set in Calder, a fictional near-future African city in 2038. Emerson is the playable protagonist; Diamond is a central character in the opening chapter.

## Separate studio identity

**GILES TECH STUDIOS** is the studio and organization behind SUPERCELL. It is not part of the game title.

The launch flow is:
1. GILES TECH STUDIOS GT broadcast-tower logo splash, with the studio name visibly rendered beneath the mark.
2. SUPERCELL main menu.
3. Calder gameplay.

The studio mark uses its own GT geometry and red accent. The game title and game icon remain separate. The Android app name is SUPERCELL; the launcher icon uses the safely padded GT studio mark as requested.

## Official engine and repository rules

- Engine: **Godot 4.5.1**.
- Active branch: **`godot-main-game`**.
- Android target: ARM64, minimum Android 7.0 / API 24, target API 35.
- Unity remains preserved on **`main`** as legacy work.
- No engine migration or branch replacement without explicit owner approval.
- All new approved Godot work and Android builds must be made from `godot-main-game`.

See [Docs/ENGINE_DECISION.md](Docs/ENGINE_DECISION.md) and [Docs/ANDROID_BUILD_GUIDE.md](Docs/ANDROID_BUILD_GUIDE.md).

## Current production stage

Work is being delivered in owner-approved stages:

1. **Stage 1B — controls, HUD and full-screen phone layout.** Dynamic touch movement, independent camera drag, action controls, objective/status HUD, safe-area layout and persisted control settings.
2. **Stage 2 — Calder Sector world and exploration.**
3. **Stage 3 — menu, save/load and UI/UX polish.**

Only one stage is active at a time. Stage 2 cannot begin until the owner approves Stage 1B after physical-phone testing.

### Character animation source audit

The nine imported character FBX scenes currently contain authored `Idle`, `Walk`, `Run`, `Jump`, `Pulse` and `Talk` clips. Authored `Fall` and `Land` clips are not present. Emerson's current fall/land states use procedural pose-based fallback clips; these are placeholders, not final animation takes. The other eight characters are not yet wired into the playable controller.

## Latest Stage 1B build

The latest successful Android development export is [GitHub Actions run #71](https://github.com/gilestech1nc-star/Supercell-Game/actions/runs/52566630879), source commit `dc364defabc85f9601bc145d73fe598a5f`. APK size is 28.80 MiB; minimum Android API is 24 and target API is 35. This build has passed CI but still requires physical-phone visual and control acceptance.

## Android CI

Workflow: [SUPERCELL Android Development Build](.github/workflows/supercell-android.yml)

The workflow installs Java 17, Android SDK platform 35, Godot 4.5.1 and matching Android export templates; validates the imported character assets and gameplay scene; runs the Emerson/Stage 1B smoke test; exports an ARM64 development APK; and uploads the artifact for 14 days.

A passing CI run verifies automated checks and export. It does not prove visual quality or physical-device performance. Every stage report must include the exact commit, workflow run, APK artifact, actual file size and known limitations.

## Development principles

- Use original or properly licensed assets, fonts and audio.
- Keep the game responsive on lower-end Android devices; target 30 FPS as a measured goal, not a guaranteed result.
- Do not label placeholder animations, art, audio, settings or gameplay as finished.
- Preserve the distinction between implemented, automated-test-passed and physically device-verified work.
- Preserve Unity legacy work on `main`; never delete or overwrite it without permission.
