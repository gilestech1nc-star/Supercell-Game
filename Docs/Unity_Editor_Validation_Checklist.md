# Unity Editor Validation Checklist

This checklist is the gate between the source-code foundation and a playable vertical slice. It is intentionally Editor-driven: Unity must generate and validate project metadata, scenes, prefabs, import settings, and Android build configuration.

## 1. Create the project

- [ ] Install Unity Hub.
- [ ] Install Unity Editor **6000.6.12f1 (Unity 6.7 LTS)**.
- [ ] Include Android Build Support, Android SDK & NDK Tools, and OpenJDK.
- [ ] Create a new **3D (URP)** project named `SUPERCELL`.
- [ ] Set the project location in a stable local development folder.
- [ ] Open the project once and allow the initial import to finish.
- [ ] Confirm Unity generated `ProjectSettings/`, `Packages/manifest.json`, and `Packages/packages-lock.json`.
- [ ] Do not replace Unity-generated package versions with guessed versions. Use the URP release offered as compatible by this Editor installation.

## 2. Configure the target platform

- [ ] Open Build Profiles (or Build Settings, depending on the installed Editor UI) and add Android.
- [ ] Switch the active build target to Android.
- [ ] Set orientation to Landscape Left or Auto Rotation restricted to landscape.
- [ ] Set a unique application identifier before producing distributable builds.
- [ ] Use IL2CPP and ARM64 for the release profile when supported by the selected Unity version and device requirements.
- [ ] Keep development builds separate from release builds.
- [ ] Confirm the Android SDK, NDK, and JDK paths are supplied by Unity Hub's installed modules.

## 3. Import the repository source

- [ ] Copy or clone the repository's `Assets/Scripts/` content into the Unity project's `Assets/Scripts/` folder.
- [ ] Keep the repository's `Docs/` folder available alongside the project.
- [ ] Wait for Unity compilation and asset import to complete.
- [ ] Open the Console and resolve every red compiler error before scene assembly.
- [ ] Record warnings separately; do not hide warnings as a substitute for resolving them.
- [ ] Check every script's namespace and serialized field dependencies against its actual source.

## 4. Compile and dependency checks

- [ ] Confirm all scripts compile in the selected Editor.
- [ ] Confirm all referenced types exist and use matching namespaces.
- [ ] Confirm Unity UI dependencies are available for scripts using `UnityEngine.UI.Text`.
- [ ] Confirm Animator parameter names match the character Animator Controller:
  - `MoveSpeed`
  - `IsGrounded`
  - `IsSprinting`
  - `Jump`
  - `Pulse`
- [ ] Confirm the ability HUD is wired to the actual pulse charge API.
- [ ] Confirm the mission HUD, manager, objective list, and completion panel references are assigned.
- [ ] Confirm the player GameObject uses the expected Player tag where checkpoint logic requires it.
- [ ] Confirm mobile input state is reset safely when the app loses focus or pauses.

## 5. Build the first scenes

### MainMenu
- [ ] Create a real Unity scene named `MainMenu`.
- [ ] Add the SUPERCELL title treatment and Giles Tech studio credit.
- [ ] Add Play, Continue (only when a valid save exists), Settings, and Quit/Exit where supported.
- [ ] Ensure buttons have visible focus/pressed feedback and safe touch targets.
- [ ] Add a settings panel for graphics quality, audio, and control sensitivity.
- [ ] Verify scene navigation and back behaviour.

### Calder_Vertical_Slice
- [ ] Run **Tools → SUPERCELL → Build Calder Vertical Slice** to generate Assets/Scenes/Calder_Vertical_Slice.unity.
- [ ] Add a temporary blockout of Emerson's apartment exterior and the first street route.
- [ ] Add a player capsule or approved placeholder model with a CharacterController.
- [ ] Add a camera rig and verify collision/obstruction behaviour.
- [ ] Add the mobile joystick, look pad, and contextual action buttons.
- [ ] Add mission services, objective triggers, dialogue services, and checkpoint services.
- [ ] Add one test interactable and one pulse-reactive clue.
- [ ] Add a temporary Diamond stand-in at the first meeting point.
- [ ] Add the mission HUD, dialogue UI, ability charge HUD, and completion panel.
- [ ] Add lighting and a basic environment that can be profiled on Android.

## 5A. Current generated-scene build order

The current source uses these exact Editor menu commands and scene names. Follow this sequence after the Unity project compiles:

1. **Tools → SUPERCELL → Build Main Menu** — creates Assets/Scenes/MainMenu.unity.
2. **Tools → SUPERCELL → Validate Main Menu** — checks menu wiring.
3. **Tools → SUPERCELL → Build Calder Vertical Slice** — creates Assets/Scenes/Calder_Vertical_Slice.unity.
4. **Tools → SUPERCELL → Build Calder District Art Pass** — adds procedural district details to the generated Calder scene.
5. **Tools → SUPERCELL → Validate Calder Vertical Slice** and **Validate Calder Art Pass** — run structural checks.
6. Add both scenes to the active Build Profile, with MainMenu first.

Do not run the district art pass before the Calder scene builder. Re-run scene validators after any later rebuild or manual scene edit.

## 5B. Known visual-production limitation

The generated player and Diamond are still placeholders. PlayerAnimatorDriver discovers an Animator on the player or its children, but the current builder does not provide a finished character rig or Animator Controller. The validator reports this as a warning. It is not a playable-character animation pass until approved character models, Humanoid Avatars, animation clips and matching Animator parameters are imported and assigned.

## 6. First playable acceptance test

The first vertical slice is not accepted until all of the following are verified in Play Mode:

- [ ] Main menu opens without Console errors.
- [ ] Run **Tools → SUPERCELL → Build Main Menu** to generate Assets/Scenes/MainMenu.unity.
- [ ] Run **Tools → SUPERCELL → Validate Main Menu** and resolve all errors.
- [ ] Run **Tools → SUPERCELL → Build Calder Vertical Slice**.
- [ ] Run **Tools → SUPERCELL → Build Calder District Art Pass** after the base scene exists.
- [ ] Run **Tools → SUPERCELL → Validate Calder Vertical Slice** and **Validate Calder Art Pass**.
- [ ] Add MainMenu first and Calder_Vertical_Slice second to the active Android Build Profile's scene list.
- [ ] Play loads Calder_Vertical_Slice.
- [ ] Player movement works with touch controls.
- [ ] Camera look works without interfering with joystick input.
- [ ] Player animation parameters update correctly.
- [ ] Mission objectives update in the intended order.
- [ ] Dialogue starts, advances, and closes correctly.
- [ ] Interactions select the intended nearby target.
- [ ] Pulse ability consumes and restores charge correctly.
- [ ] A pulse-reactive clue responds once per pulse event.
- [ ] Checkpoint progress survives an application restart.
- [ ] CheckpointSystem restores saved position and mission progress when Continue loads Calder.
- [ ] After checkpoint activation, each later objective update is saved without requiring another checkpoint.
- [ ] Dialogue locks player movement and clears any held touch input until the conversation ends.
- [ ] Run the Calder validator and confirm it checks checkpoint references, restore-on-start, the dialogue asset, and the legacy UI input module.
- [ ] Mission completion appears only when all required objectives are complete.
- [ ] Pause/resume and Android app focus changes do not leave controls stuck.
- [ ] No missing references, pink materials, or broken UI layouts remain.

## 7. Android performance and build verification

- [ ] Test on a physical Android device, not only the Editor Game view.
- [ ] Start with the Balanced graphics preset.
- [ ] Profile CPU, GPU, memory, thermal behaviour, and frame pacing.
- [ ] Treat 30 FPS as the initial baseline; enable 60 FPS only where profiling supports it.
- [ ] Test Low, Balanced, and High presets on representative devices.
- [ ] Confirm touch controls remain usable across supported aspect ratios and safe areas.
- [ ] Build and install a development APK.
- [ ] Run the complete first-mission acceptance test on-device.
- [ ] Record device model, Android version, average frame rate, memory observations, and any crashes.
- [ ] Only call the vertical slice playable after the on-device checks pass.

## 8. Release hygiene

- [ ] Keep generated folders such as `Library/`, `Temp/`, `Obj/`, and local build outputs out of Git.
- [ ] Commit Unity project metadata and assets required to reproduce the project.
- [ ] Never commit signing passwords, private keys, access tokens, or personal credentials.
- [ ] Confirm asset licences and attribution requirements before including third-party models, textures, audio, or fonts.
- [ ] Keep the working title subject to trademark clearance before commercial release.

## Important status rule

A script committed to GitHub is not proof that the game runs. A scene is not validated until opened in the selected Unity Editor. An Android build is not verified until it installs and runs on a physical device. Record each milestone only after its corresponding test has passed.

## 5C. Imported character and prop batch

- [ ] Run the Blender generator in Blender 4.2+.
- [ ] Copy Emerson.fbx and Diamond.fbx to `Assets/ThirdParty/Characters/GameReady/`.
- [ ] Copy Calder prop FBX outputs to `Assets/ThirdParty/Environment/StreetProps/`.
- [ ] Update the third-party/original-asset register with provenance and status.
- [ ] Run **Tools → SUPERCELL → Import And Configure Staged Assets**.
- [ ] Run **Tools → SUPERCELL → Build Character Prefabs**.
- [ ] Run **Tools → SUPERCELL → Validate Character Imports** and resolve all Avatar mapping failures.
- [ ] Rebuild Calder Vertical Slice; confirm Emerson and Diamond prefab visuals replace the capsule fallbacks.
- [ ] Inspect scale, facing direction, material appearance, feet alignment, Animator Avatar and collider fit.
- [ ] Run the third-party asset audit and review its report.

## 5D. Android build helper

- [ ] Run **Tools → SUPERCELL → Configure Android Build Scenes** after both scenes pass validation.
- [ ] Confirm the Android package identifier is unique and not a default placeholder.
- [ ] Confirm Android Build Support, SDK/NDK and OpenJDK are installed for the selected Unity Editor.
- [ ] Run **Tools → SUPERCELL → Build Android Development APK**.
- [ ] Install the generated APK on a physical device and complete the device acceptance tests.

## 5E. Committed OBJ environment props

- [ ] Confirm the six Calder OBJ models and shared MTL are present under `Assets/ThirdParty/Environment/StreetProps/`.
- [ ] Wait for Unity to import all OBJ files and the MTL material library.
- [ ] Run **Tools → SUPERCELL → Import And Configure Staged Assets**.
- [ ] Run **Tools → SUPERCELL → Build Environment Prop Prefabs**.
- [ ] Run **Tools → SUPERCELL → Validate Environment Prop Imports**.
- [ ] Open each prefab and inspect front/back orientation, metre scale, pivot, normals, material assignments and collider needs.
- [ ] Place props deliberately in the Calder scene and check they do not intersect the route, interactables or camera.

### Updated asset-first order

Before running the Calder district art pass, import the committed OBJ props and create their prefabs:

1. Run **Tools → SUPERCELL → Prepare Asset Staging Folders**.
2. Confirm the committed OBJ and MTL files appear under `Assets/ThirdParty/Environment/StreetProps/`.
3. Run **Tools → SUPERCELL → Import And Configure Staged Assets**.
4. Run **Tools → SUPERCELL → Build Environment Prop Prefabs**.
5. Run **Tools → SUPERCELL → Validate Environment Prop Imports**.
6. Generate and import Emerson/Diamond using the Blender/character steps in `Docs/3D_Asset_Import_And_Character_Production.md`.
7. Run **Tools → SUPERCELL → Build Character Prefabs** and **Validate Character Imports**.
8. Build/rebuild the MainMenu and Calder scenes, then run the Calder art pass. The art pass will use imported prop prefabs where available and use its procedural fallback for missing prefabs.
9. Run all scene and art-pass validators. Inspect the scene visually before Play Mode.
