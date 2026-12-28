# Unity Scene, Compile and Android Build Pipeline

## Scene generation

Once the repository source is in a real Unity 6.7 LTS URP project and the Console has no compile errors:

1. Run **Tools → SUPERCELL → Build Main Menu**.
2. Run **Tools → SUPERCELL → Validate Main Menu**.
3. Run **Tools → SUPERCELL → Build Calder Vertical Slice**.
4. Run **Tools → SUPERCELL → Build Calder District Art Pass**.
5. Run the Calder scene and art-pass validators.
6. Run **Tools → SUPERCELL → Configure Android Build Scenes**. This adds MainMenu first and Calder_Vertical_Slice second, and sets landscape-left orientation.

## Character and environment import

1. Run the Blender generator described in `Docs/3D_Asset_Import_And_Character_Production.md`.
2. Copy character FBX files to `Assets/ThirdParty/Characters/GameReady/`.
3. Copy prop FBX files to `Assets/ThirdParty/Environment/StreetProps/`.
4. Run **Tools → SUPERCELL → Import And Configure Staged Assets**.
5. Run **Tools → SUPERCELL → Build Character Prefabs** and **Validate Character Imports**.
6. Rebuild the Calder scene so the imported character prefabs are selected instead of capsule fallbacks.
7. Run **Tools → SUPERCELL → Audit Third-Party Assets** and review materials, mesh counts and licence records.

## Compile and runtime validation

- Wait for Unity's script compilation to finish.
- Resolve all red Console errors before continuing.
- Run the Main Menu and Calder validators.
- Enter Play Mode and test menu navigation, controls, camera, Diamond interaction, dialogue lock, mission progression, abilities, checkpoint restore, pause/resume and app focus loss.
- Review character Avatar mapping and visual deformation. The generated starter models have no authored locomotion or facial animation clips; they are not final character animation.
- Record the Editor revision and test outcomes in the production status document.

## Android development APK

The new Editor tool provides:
- **Tools → SUPERCELL → Configure Android Build Scenes**
- **Tools → SUPERCELL → Build Android Development APK**

The build tool checks that both scenes are enabled and exist, requires a non-default Android package identifier, and writes a development APK to `Builds/Android/SUPERCELL-Development.apk`. It does not create release signing credentials.

After the APK succeeds:
1. Install it on a physical Android device.
2. Verify first launch, main menu, guest profile, landscape layout and scene loading.
3. Test multitouch movement/look/actions, dialogue, mission, pulse and save/restore.
4. Check frame pacing, memory and thermal behaviour.
5. Record device model, Android version, build result and any errors.

## Verification rule

The build tool is committed source only until run inside the matching Unity Editor. A successful Editor build is not a successful device test; the APK must be installed and exercised on hardware before calling the vertical slice playable.
