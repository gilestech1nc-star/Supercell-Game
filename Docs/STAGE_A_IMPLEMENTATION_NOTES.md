# Stage A implementation notes

## Scope

Stage A only: Emerson's controller, camera drag, virtual joystick, jump input, existing HUD, fullscreen landscape and separation of game/studio branding. Stage B remains locked until the user installs and tests the Stage A APK on a physical phone and explicitly approves the movement feel.

## Controller adaptation

- Upstream: https://github.com/Jeh3no/Godot-Third-Person-Controller
- License: MIT; notice retained at `Game/scripts/adapted_controller/LICENSE`.
- Adapted: finite-state-machine pattern and distinct idle, walk, run, jump, in-air and landing states.
- Excluded: the sample plush character, demo map, sample audio, font and texture bundle because those materials have separate provenance/licensing and are unnecessary for Emerson.
- Emerson continues to use the existing original FBX and `CharacterActionController` animation binding.
- Godot `SpringArm3D` remains responsible for camera collision; camera drag is handled by SUPERCELL's existing right-side touch region.

## Mobile joystick

- Upstream: https://github.com/CfStudiosDev/Virtual-Joystick-CF
- License: MIT; notice retained at `addons/virtual_joystick_cf/LICENSE`.
- Uses the upstream dynamic joystick scene, analog direction signal, deadzone and independent touch tracking.
- Dynamic activation is limited to the left side of the screen so the right side remains available for camera drag.
- Joystick visual scale and opacity remain adjustable through the existing touch settings.

## Stage A validation gate

The CI workflow must:
1. Import and parse the Godot 4.5.1 project.
2. Load all nine original character FBX scenes.
3. Verify Emerson's imported Idle, Walk, Run and Jump clips plus generated Fall/Land fallback clips.
4. Exercise walk, run, jump, fall and land transitions in the live Calder scene.
5. Verify the Virtual Joystick CF scene is present and exposes its direction signal.
6. Export an ARM64 Android development APK and verify SDK metadata and artifact upload.

A passing CI build is not a substitute for physical phone testing. Touch feel, camera drag, frame pacing, heat and actual device compatibility remain pending until the user tests the APK.

## Explicitly out of scope

- City asset packs, Kenney or Quaternius imports.
- Dialogue Manager, QuestSystem or minimap.
- NPC/combat/Pulse expansion.
- Release AAB, production signing or Play Store submission.
- Any change to the Unity project on `main`, other than the isolated Stage A CI workflow file required to run this branch's Android verification.
