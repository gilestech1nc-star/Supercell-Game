# Unity Editor — First Playable Calder Run

## What this adds

The repository now includes an Editor automation tool that creates a first greybox scene from the existing runtime scripts. It creates:
- A basic apartment exit, street, courtyard and transit shelter blockout using Unity primitives.
- Emerson's placeholder player object, CharacterController, third-person movement, camera rig, interaction scan and pulse ability.
- A four-step Mission 01 sequence and its objective triggers.
- Diamond's placeholder character and an authored five-line dialogue asset.
- A hidden signal receiver that reveals an interactable marker after a pulse.
- Checkpoint service and a street checkpoint.
- A mission HUD, live interaction prompt, pulse-charge HUD, mission-completion panel, subtitle panel, EventSystem, virtual joystick, camera look surface and action buttons.
- A one-use Supercell charge cache that restores pulse energy after it has been spent.
- A District 07 gateway, raised transit skyline silhouette, street-light landmarks and three cyan pylons that react visually to the Supercell pulse.
- Runtime-safe button binders for dialogue advancement, mission-completion dismissal, pause, resume and restart, so button actions are registered when the scene runs rather than relying on editor-only listeners.
- Basic scene lighting, fog and placeholder materials.

This is a greybox intended to prove the core loop and scene wiring. It is not final art, final animation, a finished level or a release-ready mobile build.

## Important repository structure note

The GitHub repository is a source-and-documentation repository, not yet a complete Unity project. It does not contain Unity-generated ProjectSettings, Packages manifest/lock files or a verified Unity scene. Do not try to open the repository root directly in Unity Hub as though it were already a complete Unity project.

## Create the Unity project

1. Install Unity Hub and the Unity 6.7 LTS Editor revision selected in the project engine decision.
2. Include Android Build Support, Android SDK & NDK Tools and OpenJDK in the Editor installation.
3. In Unity Hub, create a new project using the Universal 3D template.
4. Name it `SUPERCELL`.
5. Let Unity finish generating the project and importing URP.
6. Clone or download the SUPERCELL GitHub repository separately.
7. Copy the repository's `Assets/Scripts` and `Assets/Editor` folders into the new Unity project's `Assets` folder. Merge folders if Unity already created any; do not overwrite Unity's `ProjectSettings` or `Packages` files.
8. Wait for Unity to compile. Resolve any errors before running the builder.

## Generate the scene

1. In Unity, open the menu **Tools → SUPERCELL → Build Calder Vertical Slice**.
2. Confirm the generated scene replacement prompt.
3. Unity creates `Assets/Scenes/Calder_Vertical_Slice.unity`, the dialogue asset and placeholder materials.
4. Open the generated scene if it is not already active.
5. Run **Tools → SUPERCELL → Validate Calder Vertical Slice**.
6. Resolve any reported errors before entering Play Mode.
7. Press Play and test the first mission sequence.

## Expected first-slice sequence

1. Move Emerson through the apartment exit trigger.
2. Follow the street to the signal zone.
3. Approach Diamond and use the interaction button.
4. Advance through the opening dialogue.
5. Use the pulse ability near the hidden signal receiver.
6. Approach the revealed cyan marker and investigate it.
7. Pass through the cyan charge cache after spending pulse energy to restore charge.
8. Complete the mission and dismiss the completion panel.

The generated touch UI uses Unity's EventSystem and StandaloneInputModule. Confirm the project's active input handling supports the legacy UI input module. If using Input System only, install/configure the matching UI input module and update the generated EventSystem accordingly.

## Important limitations

- Character meshes are primitive placeholders; no final Emerson or Diamond model is included.
- No production animation clips or Animator Controller are generated. The animator driver remains safely inactive when no Animator is assigned.
- The greybox has no final textures, props, traffic, pedestrians, voice acting, music or cinematic camera timeline.
- The scene is not guaranteed to be free of compile or runtime issues until opened in the exact Unity Editor version and tested.
- The generated scene is not an APK. Android build settings, device permissions, touch behaviour and performance still require Editor/device validation.
- URP material shader availability is checked with a Standard shader fallback, but the final visual output must be reviewed in the target URP project.

## Validation checklist

- [ ] Unity compiles all project scripts with no errors.
- [ ] Builder menu appears.
- [ ] Scene is generated and saved.
- [ ] Validator reports no blocking wiring errors.
- [ ] Player moves and camera follows.
- [ ] Joystick, look pad and action buttons respond.
- [ ] Mission objectives advance in order.
- [ ] The interaction prompt appears only when a valid target is aimed at and clears when no target is available.
- [ ] Pulse charge HUD reflects charge changes and readiness.
- [ ] The three signal pylons visibly resonate when reached by the pulse, then return to their normal appearance.
- [ ] Charge cache restores spent pulse charge once and does not disappear when the charge is already full.
- [ ] Mission completion panel appears once and can be dismissed.
- [ ] Dialogue and completion buttons respond after closing and reopening the generated scene.
- [ ] Pause freezes gameplay, Resume restores it, and Restart reloads the current slice.
- [ ] Diamond dialogue opens, advances and closes.
- [ ] Pulse reveals the signal marker.
- [ ] The signal marker is only interactable after reveal and when its objective is active.
- [ ] Checkpoint restores the player to floor height and restores mission progress.
- [ ] No console exceptions occur during a complete Play Mode run.
- [ ] Android build and physical-device tests are completed before claiming a playable mobile milestone.

## Current truth

The Editor builder and validator source have been committed. The generated scene does not exist in the repository until the builder is run inside Unity. No Unity compile, Play Mode or Android build is claimed at this stage.


## Updated production order: real imported characters and environment props

The asset pipeline has now been added. Use this order so the generated Calder scene can pick up the imported character and prop prefabs instead of falling back to capsules and procedural placeholders.

1. In the Unity project, merge the repository's complete `Assets` folder into the new project's `Assets` folder. Preserve Unity's own `Packages` and `ProjectSettings` folders.
2. Let Unity finish importing and compiling. Resolve all red Console errors before continuing.
3. Run **Tools → SUPERCELL → Prepare Asset Staging Folders**.
4. In the GitHub repository, open **Actions → Generate SUPERCELL Blender Assets → Run workflow** on `main`. Wait for the run to finish. Download the `supercell-blender-assets` artifact only if the round-trip validation job passes.
5. Extract `Emerson.fbx` and `Diamond.fbx` into `Assets/ThirdParty/Characters/GameReady/`.
6. The six original OBJ environment props should already be under `Assets/ThirdParty/Environment/StreetProps/`. Confirm they appear in Unity's Project window.
7. Run **Tools → SUPERCELL → Import And Configure Staged Assets**.
8. Run **Tools → SUPERCELL → Build Character Prefabs**, then **Validate Character Imports**. Both Emerson and Diamond must report a Humanoid Avatar, Animator Controller and the six expected clips, including Talk.
9. Run **Tools → SUPERCELL → Build Environment Prop Prefabs**, then **Validate Environment Prop Imports**.
10. Run **Tools → SUPERCELL → Build Main Menu**, then **Validate Main Menu**.
11. Run **Tools → SUPERCELL → Build Calder Vertical Slice**, then **Validate Calder Vertical Slice**.
12. Run **Tools → SUPERCELL → Build Calder District Art Pass**, then **Validate Calder District Art Pass**. Inspect the result in Scene view; the validator cannot judge artistic quality.
13. Run **Tools → SUPERCELL → Configure Android Build Scenes** after both scenes exist.

### Optional command-line compile gate on Windows

Close the Unity Editor first. Adjust the project folder if yours is elsewhere, then run this in PowerShell:

```powershell
$Editor = "C:\Program Files\Unity\Hub\Editor\6000.6.12f1\Editor\Unity.exe"
$Project = "$env:USERPROFILE\Documents\SUPERCELL"
New-Item -ItemType Directory -Force "$Project\Logs" | Out-Null
& $Editor -batchmode -quit -accept-apiupdate -projectPath "$Project" -logFile "$Project\Logs\SUPERCELL-Compile.log"
if ($LASTEXITCODE -ne 0) {
    throw "Unity compile/import gate failed. Inspect Logs\SUPERCELL-Compile.log."
}
Write-Host "Unity Editor import/compile gate exited successfully."
```

This checks Unity project import and script compilation. It does not generate scenes, prove the scenes are wired correctly, run Play Mode, or build an APK. Unity's command-line documentation describes batch mode and the API updater option; do not run a batch process against the same project while its Editor window is open.

### Play Mode acceptance run

After the scene validators report no blocking errors:

- Start from MainMenu and choose New Game.
- Confirm the opening scene loads and Emerson's imported model is visible with no capsule fallback.
- Check the camera follows smoothly; joystick movement, camera look, jump and sprint respond independently.
- Approach Diamond, open the conversation and advance each line. Confirm the correct character's Talk gesture plays and movement remains locked until the dialogue ends.
- Follow the four opening objectives in order. Confirm the signal clue only appears after the pulse interaction and the charge cache behaves once.
- Test the pulse-reactive pylons and barrier, then confirm their visuals return or change to their intended states.
- Pause, resume and restart. Confirm no touch input remains stuck after each transition.
- Activate a checkpoint, progress an objective, stop Play Mode, then run again and confirm saved progress restores correctly.
- Complete one full run with the Console visible. Record any exception, missing reference, pink material, animation import warning, or control failure.

Do not call the game playable or the APK tested until these checks pass in Unity and the Android build has been installed and exercised on a real device.
