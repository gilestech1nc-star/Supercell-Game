# SUPERCELL Android Controls Test

## Build under test

- Branch: `mobile-controls-rework`
- Commit: fill with the exact tested commit SHA from the GitHub Actions run.
- Godot: 4.5.1 stable.
- APK artifact: `SUPERCELL-Android-Development`.
- Device: Samsung Android phone, model to be confirmed by the tester.
- Tester/date: pending owner test.
- Result: **PENDING — CI is not physical-device evidence.**

## Automated CI checks

| Check | Expected result | Result |
|---|---|---|
| Godot project import | No parse/import errors | Pending latest control commit CI |
| Fixed joystick node | Visible, lower-left, ignores GUI mouse input | Pending latest control commit CI |
| Two-finger move + camera | Both move vector and camera yaw change | Pending latest control commit CI |
| Movement release | Move vector returns to zero | Pending latest control commit CI |
| Buffered jump press | Jump buffer becomes active | Pending latest control commit CI |
| Camera + jump | Camera yaw changes while jump buffer remains active | Pending latest control commit CI |
| Dodge | Dodge movement timer and cooldown start | Pending latest control commit CI |
| Android ARM64 export | Non-empty APK with expected package metadata | Pending latest control commit CI |

## Manual phone test — required before Stage 1B approval

Install the APK from the Actions artifact for the exact commit above. Use landscape orientation. Record a screen video with the HUD visible and keep the camera angle consistent between test clips.

| ID | Exact steps | Expected result | Pass/Fail |
|---|---|---|---|
| M1 | Launch game and enter Calder gameplay. | HUD is readable; joystick, jump, dodge, pause and settings are visible. | PENDING |
| M2 | Press and hold the left joystick, then drag forward/back/left/right. | Emerson moves smoothly in the matching direction. | PENDING |
| M3 | While holding the left joystick, drag a second finger on the right half of the screen. | Character keeps moving while camera yaw/pitch responds. | PENDING |
| M4 | Hold joystick near its outer edge for one second. | Sprint engages; stamina decreases. | PENDING |
| M5 | Release the joystick while moving. | Character stops; joystick knob returns to centre. | PENDING |
| M6 | Hold movement and tap JUMP. | Character jumps without losing movement or camera input. | PENDING |
| M7 | Drag camera with the right thumb and tap JUMP with another finger. | Camera keeps rotating and jump triggers. | PENDING |
| M8 | Move near Diamond until INTERACT appears; tap it while still moving. | Dialogue opens; movement is intentionally suspended during dialogue. | PENDING |
| M9 | Tap DODGE while moving. | Character performs a short directional evade; button enters a brief cooldown. | PENDING |
| M10 | Tap PAUSE, then SETTINGS, then RESUME. | Pause/settings are reachable, controls do not leak through overlays, game resumes. | PENDING |
| M11 | Repeat M2–M10 after rotating the phone or using a display cutout, if available. | Controls remain inside the safe area and do not overlap the gameplay centre. | PENDING |

## Evidence capture

Attach:
1. Screenshot of the live HUD and fixed joystick.
2. Screen recording of M3 (movement + camera).
3. Screen recording of M6 and M7 (movement + jump; camera + jump).
4. Screen recording of M8 and M9 (interaction and dodge).
5. Actions run URL and exact APK artifact commit.
6. Device model, Android version, observed FPS and any touch latency or layout defects.

## Acceptance rule

Do not mark Stage 1B complete until the latest CI run is green, the exact APK installs on a physical phone, all manual tests M1–M11 pass, and evidence is attached. A headless Godot test cannot prove real touchscreen behaviour, safe-area layout or device performance.
