# SUPERCELL Production Readiness Audit

**Audit date:** 28 December 2026  
**Branch reviewed:** main

## Executive result

The repository contains a substantial Unity-oriented source and Editor-tool foundation, but it is **not yet a complete Unity project and is not a playable build**. This audit distinguishes files verified in GitHub from work that still requires Unity Editor, imported assets, and physical Android hardware.

## Repository checks performed

The following paths were checked directly on the main branch:

- Player movement and animation driver.
- Supercell pulse and resonance ability routing.
- Resonance Memory Echo receiver and reveal behaviour.
- Calder scene builder and scene validator.
- Main menu builder.
- Calder district art pass.
- Unity Editor validation checklist.

The latest source includes a trigger collider on the first memory echo anchor, a reveal animation, and validator checks for that collider. The player animation driver uses CharacterController horizontal velocity for its locomotion blend input. The Calder builder attaches the driver, but it creates a capsule placeholder and does not supply a character Animator, Humanoid rig, Animator Controller, or animation clips.

## Unity project completeness

The following expected Unity-generated project files were checked by exact repository path and were not found:

- Packages/manifest.json
- ProjectSettings/ProjectVersion.txt
- Assets/Scenes/MainMenu.unity
- Assets/Scenes/Calder_Vertical_Slice.unity

Therefore the Editor builders have not produced real scene assets in this repository. Their C# source exists, but it has not been compiled or executed in Unity in this environment.

## CI and build evidence

No GitHub Actions push workflow run was returned for the audit documentation commit. This is not evidence of a passing build. No Unity compilation, Play Mode test, Android APK build, installation, or physical-device performance test is verified.

## Corrections made during this audit

- Updated the Unity Editor validation checklist to use the actual generated scene name, Calder_Vertical_Slice, rather than the obsolete Calder_Prototype label.
- Added the real menu and scene-builder command order.
- Added the requirement to run menu, Calder scene, and district art validators.
- Documented the current character Animator limitation explicitly.

## Required path to a real playable vertical slice

1. Create and open a Unity 6.7 LTS 3D URP project using Unity Hub with Android Build Support, SDK/NDK and OpenJDK installed.
2. Import the repository Assets source into that project and resolve every compiler error.
3. Run Build Main Menu and Validate Main Menu.
4. Run Build Calder Vertical Slice, then Build Calder District Art Pass.
5. Run all scene validators and resolve errors; review all warnings.
6. Import approved Emerson and Diamond character models, rigs, animation clips and licensed environment/audio assets. Assign Animator Controllers and validate their parameters.
7. Add both scenes to the Android Build Profile and test the first mission in Play Mode.
8. Build, install and test a development APK on a physical Android device. Record device, frame rate, memory, thermal behaviour and defects.

## Release gate

Do not describe SUPERCELL as playable or ready for final release until the Unity Editor compile, generated-scene validation, Play Mode acceptance tests, and Android device tests have passed. A GitHub source commit alone does not satisfy these gates.
