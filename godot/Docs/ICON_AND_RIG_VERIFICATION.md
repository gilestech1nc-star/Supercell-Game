# SUPERCELL Icon and 3D Verification

## Official icon
- The approved source is `Assets/Art/Branding/SUPERCELL_GameIcon_Master.svg`.
- `godot/icon.png` is an exact 1024x1024 raster of that supplied master.
- `godot/assets/branding/adaptive_foreground.png` is a 432x432 raster of the same master.
- `godot/assets/branding/adaptive_background.png` is a 432x432 deep-navy adaptive background.
- The Android preset uses the separate adaptive foreground and background resources.
- Native boot splash configuration uses `res://icon.png`.
- The in-engine splash and main menu use `res://icon.png`.

## APK launcher verification
- Fresh workflow: `53297897796`
- APK: `SUPERCELL.apk`
- APK size: 79,039,488 bytes
- APK SHA-256: `321496eccc5664d9ad1b201c84868875742c625f0b047aa96710569141e62640`
- APK ZIP integrity: passed
- The APK contains mipmap launcher resources for mdpi, hdpi, xhdpi, xxhdpi and xxxhdpi.
- The APK contains separate adaptive icon foreground and background resources.
- The APK contains `res/mipmap-anydpi-v26/icon.xml`.

## Character verification
The GLB imports were inspected in Godot after a fresh headless import:
- Emerson: 18 mesh instances, 1 Skeleton3D, 1 AnimationPlayer; Idle, Walk, Run, Jump, Victory and Hurt actions.
- Diamond: 19 mesh instances, 1 Skeleton3D, 1 AnimationPlayer; Idle, Walk, Run, Jump, Victory and Hurt actions.
- ECHO: 5 mesh instances, 1 Skeleton3D, 1 AnimationPlayer; Idle, Walk, Run, Jump, Victory and Hurt actions.
- Sentinel: 21 mesh instances, 1 Skeleton3D, 1 AnimationPlayer; Idle, Walk, Run, Jump, Victory and Hurt actions.

## 3D/runtime verification
- The entry scene root is `Node3D`.
- Gameplay uses `CharacterBody3D`, `Camera3D`, `SpringArm3D`, `DirectionalLight3D`, `OmniLight3D`, `WorldEnvironment`, static collision bodies and 3D meshes.
- The previous flat Node2D root and 2D drawing implementation were replaced.
- Character animation names are resolved by the runtime controller for Walk/Run/Idle playback.
- Touch movement, action buttons, keyboard controls and landscape orientation are source-integrated.

## Automated checks
- Static project validation: 116/116 checks passed.
- Godot headless import: passed.
- Headless startup: passed.
- Rig/model structure inspection: passed.
- GitHub Actions Android export: passed.

## Physical-device limitations
No Android device or adb session is available in this environment. Physical installation, logcat crash testing, touch calibration, frame pacing, memory, thermal and visual review require the APK on a real Android phone.
