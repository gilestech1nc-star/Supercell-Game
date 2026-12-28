# Current Production Status

Last reviewed: 2026-12-28

## What exists in the repository

### Source foundations
- Third-person movement and camera controller foundations.
- Mobile joystick, look-pad and action-button input bridge with pointer ownership guards to prevent secondary touches releasing active controls.
- Mission objective progression and local progress persistence.
- Checkpoint foundation.
- Dialogue data, dialogue manager and subtitle presenter.
- Interaction target and player interaction foundation.
- ECHO companion hint routing through authored offline dialogue.
- Supercell pulse ability, charge feedback and environmental reaction/VFX hooks.
- Mission HUD, ability charge HUD and mission completion presenter.
- Main menu, pause and settings controller foundation.
- Mobile graphics quality settings foundation.
- Offline music, ambience and one-shot SFX manager.
- Audio channel settings slider-binding component.
- Persistent third-person camera sensitivity setting and slider-binding component.\n- Reduced screen-shake camera impulse API and settings Toggle binding component.

### Production documentation
- Story and visual production bibles.
- Opening cinematic and vertical-slice blueprint.
- Art, animation and audio asset pipeline.
- Android performance profile.
- Unity editor setup and validation checklists.
- Audio, dialogue, interaction, save and HUD integration guides.

## What is not yet complete

The repository is not currently a playable Unity project. It still needs:
- A Unity-generated project structure, including ProjectSettings/ and Packages/.
- A compatible URP package resolved by the selected Unity Editor.
- Actual scenes, prefabs, UI hierarchy, EventSystem and serialized Inspector references.
- Original or properly licensed character, environment, animation, VFX and audio assets.
- Final story and mission content wired into the scenes.
- Android input, rendering, audio, save and lifecycle testing.
- A repeatable Android build and signed test package.

## Latest source integration

- Added Assets/Scripts/UI/AudioSettingsUI.cs to bind Music, Effects and Ambience sliders to GameAudioManager.
- Added CameraSensitivitySettingsUI and a persistent sensitivity setting on ThirdPersonCameraRig.
- Hardened GameAudioManager so it becomes a root object before DontDestroyOnLoad, as required for reliable persistence.
- Expanded Docs/Audio_Manager_Integration.md with exact Inspector wiring and validation steps.
- Added Docs/Camera_Sensitivity_Settings.md with scene wiring and device validation steps.
- Updated the roadmap and script index to distinguish source integration from scene wiring.

## Validation truth

These changes were committed through GitHub. They have not been compiled or run in the Unity Editor in this workflow. A source commit is not proof of a successful Unity build. Complete the Editor checklist and record actual test results before marking the vertical slice playable.

## Next production gate

1. Open or create the Unity 6.7 LTS project using the documented editor baseline.
2. Import the repository source into that project and resolve URP through Package Manager.
3. Create the bootstrap, main menu and Calder prototype scenes in Unity.
4. Wire the scripts and UI references using the integration documents.
5. Add licensed placeholder assets, then replace them with the final art direction.
6. Run Play Mode checks and build/test on a physical Android device.
