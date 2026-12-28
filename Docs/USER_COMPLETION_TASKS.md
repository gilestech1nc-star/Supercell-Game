# SUPERCELL — Your Unity Completion Tasks

**Prepared:** 28 December 2026  
**Purpose:** The exact hands-on tasks that require the Unity Editor or an Android device. The GitHub source foundation is prepared, but these steps are required before the first playable APK can be verified.

> Work through the stages in order. Do not skip red Console errors. If a menu command is missing, stop and send the exact error or a screenshot of the Unity Console rather than trying random fixes.

## Before starting

- Use the Windows laptop with Unity Hub and the project's selected Unity 6.7 LTS Editor revision, 6000.6.12f1.
- Make sure Android Build Support, Android SDK & NDK Tools, and OpenJDK are installed for that Editor.
- Make sure there is enough free disk space for the Unity project, Android toolchain and imported assets.
- Keep the GitHub repository unchanged as the source of truth. Make a separate local working copy for Unity.
- Never share Unity licence files, passwords, signing keys, private tokens or account credentials.

If Unity 6.7 LTS revision 6000.6.12f1 is not listed in Unity Hub, do not silently select a different version. Tell the project maintainer which exact revisions Unity Hub offers so the baseline can be reviewed.

## Stage 1 — Create or open the real Unity project

1. If you already have a clean SUPERCELL Unity 6.7 URP project, open that project. Otherwise create a new project using the 3D (URP) template and name it SUPERCELL.
2. Let Unity finish first-time import and package resolution.
3. Confirm the project has generated:
   - ProjectSettings/ProjectVersion.txt
   - Packages/manifest.json
   - Packages/packages-lock.json
4. In Unity Hub, verify Android Build Support, Android SDK & NDK Tools and OpenJDK are installed for this Editor.
5. Open the project and check the Console. Record any errors before importing the game source.

**Stop condition:** Do not continue while the new empty project itself has red Console errors.

## Stage 2 — Bring in the GitHub source

1. Open the GitHub repository: https://github.com/gilestech1nc-star/Supercell-Game
2. Download or clone the repository's current main branch to a separate folder.
3. Copy the repository's complete Assets folder into the Unity project's root, merging folders if prompted. Do not copy the repository's Docs folder into Assets.
4. If Unity asks whether to replace an existing file, stop and check before overwriting your own work.
5. Return to Unity and allow asset import and script compilation to finish.
6. Open Window → General → Console.
7. Fix every red compiler error before running any builder. Keep a copy of the first full error message, including file and line number.

**Important:** This repository does not currently contain Unity-generated ProjectSettings or Packages files. Unity must create these. Do not make those files manually.

## Stage 3 — Generate the main menu

After all source scripts compile:

1. Select **Tools → SUPERCELL → Build Main Menu**.
2. Confirm the creation prompt.
3. Wait for the scene to save.
4. Select **Tools → SUPERCELL → Validate Main Menu**.
5. Resolve every reported error. Record warnings separately.
6. Save the scene.

Expected scene path: Assets/Scenes/MainMenu.unity

## Stage 4 — Generate Calder

1. Select **Tools → SUPERCELL → Build Calder Vertical Slice**.
2. Confirm the creation prompt.
3. Wait for the scene and sample dialogue asset to be generated.
4. Select **Tools → SUPERCELL → Validate Calder Vertical Slice**.
5. Resolve every error. The missing player Animator warning is expected until the real character rig and Animator Controller are imported.
6. Save the scene.

Expected scene path: Assets/Scenes/Calder_Vertical_Slice.unity

## Stage 5 — Add the Calder district art pass

1. Open Assets/Scenes/Calder_Vertical_Slice.unity.
2. Select **Tools → SUPERCELL → Build Calder District Art Pass**.
3. Confirm the build prompt.
4. Select **Tools → SUPERCELL → Validate Calder Art Pass**.
5. Inspect the generated district in the Scene and Game views. Look for floating geometry, overlapping shelter details, road markings intersecting the ground, blocked routes, bad lighting and camera obstructions.
6. Save the scene after reviewing it.

This art pass is procedural supporting geometry, not the final authored environment. Do not approve it as final art solely because the validator passes.

## Stage 6 — Configure Android scenes and player settings

1. Open Build Profiles and select Android.
2. Add MainMenu first and Calder_Vertical_Slice second to the active profile's scene list.
3. Set the orientation to landscape.
4. Confirm the application identifier is unique and belongs to the project.
5. Keep a development build profile separate from any release profile.
6. Do not create or share a release signing key as part of this first development test.

## Stage 7 — First Play Mode test

Before importing final art, test the generated greybox systems:

- Main menu opens without Console errors.
- New Game loads Calder.
- Joystick moves the player.
- Right-side look pad rotates the camera while movement is active.
- Action buttons remain tappable and do not get blocked by the look pad.
- Interaction prompt appears for the intended target.
- Dialogue can be opened, advanced and closed.
- Mission objectives advance in the intended order.
- Pulse consumes charge and reacts to the memory echo.
- Memory echo appears after the pulse.
- Shield and dash inputs respond and do not cause movement glitches.
- Checkpoint and Continue behaviour are tested after restarting Play Mode.
- After the first checkpoint, later objective progress is automatically saved; closing and relaunching restores the latest progress and player position.
- While Diamond's dialogue is open, Emerson cannot move; held touch input is cleared until the dialogue ends.
- Pause/resume and application focus changes do not leave controls stuck.

If any test fails, record the exact steps and Console error. Do not label the build playable yet.

## Stage 8 — Character assets (separate production task)

The current player and Diamond are placeholders. Final character production requires Blender 4.2+ and the documented MPFB workflow, or another asset source whose licence is verified.

- Create separate original Emerson and Diamond models.
- Rig and export each character.
- Import each model into a staging folder in Unity.
- Validate the Humanoid Avatar, materials, scale and orientation.
- Create Animator Controllers with the required parameters: MoveSpeed, IsGrounded, IsSprinting, Jump and Pulse. Emerson's ability triggers are ResonanceBurst, EnergyShield and PhaseDash.
- Assign the actual Animator to PlayerAnimatorDriver.
- Test locomotion, interaction, dialogue gestures and ability timing.

Do not replace the working scene character until the new prefab passes staging checks. Keep source Blender files and asset licence records.

## Stage 9 — Android build and device check

Only after the Editor compile and Play Mode checks pass:

1. Build a development APK from the Android Build Profile.
2. Install it on a physical Android device.
3. Test the opening mission from the main menu to its first completion state.
4. Record the phone model, Android version, average frame rate, obvious stutters, heat, crashes and touch-control problems.
5. Keep the first target at a stable 30 FPS. Do not force 60 FPS without profiling evidence.
6. Fix blocking issues and repeat the test.

## What to send back for review

Send these items when each stage is reached:

- A screenshot of Unity Hub showing the installed Editor revision and Android modules.
- A screenshot of the Unity Console after compilation, with errors visible if any.
- Screenshots of the MainMenu and Calder scenes in the Game view.
- The full text of any Console error, including file path and line number.
- Validator output for Main Menu, Calder Vertical Slice and Calder Art Pass.
- Later, the APK build result and the device model/Android version used for testing.

Do not send passwords, tokens, licence credentials or signing-key files.

## Completion tracker

| Stage | What proves completion | Status |
|---|---|---|
| 1. Unity project | Unity-generated settings and packages exist | Waiting for local Editor |
| 2. Source import | Clean compile, no red Console errors | Waiting for local Editor |
| 3. Main menu | Scene generated and validator passes | Waiting for local Editor |
| 4. Calder scene | Scene generated and validator passes | Waiting for local Editor |
| 5. Art pass | Art pass generated, inspected and validated | Waiting for local Editor |
| 6. Android profile | Both scenes added in correct order | Waiting for local Editor |
| 7. Play Mode | First mission acceptance checks pass | Waiting for local Editor |
| 8. Characters | Original models, rigs and animations validated | Outstanding art production |
| 9. APK/device | APK installs and passes device checks | Waiting for build |

## Final gate

The first playable milestone is reached only when the Editor compiles, both scenes generate, validators pass, the first mission works in Play Mode, and a development APK installs and runs on a physical Android device. This is a development milestone, not commercial release approval.
