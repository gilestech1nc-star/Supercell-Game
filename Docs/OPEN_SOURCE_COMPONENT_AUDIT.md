# Open-Source Component Audit — SUPERCELL

**Reviewed:** 28 December 2026  
**Target:** Unity 6.7 LTS, Android, landscape  
**Decision:** Keep the existing Unity project and selectively adopt compatible components. Do not replace the engine or import a second full game framework.

## Existing project systems to preserve

The repository already contains a custom mobile input bridge and game-specific runtime systems:

- `MobileInputState` provides shared movement, look, jump, interact, ability, shield and dash input.
- `VirtualJoystick`, `MobileLookPad` and `MobileActionButton` provide touch controls with pointer ownership.
- `ThirdPersonPlayerController` uses Unity's CharacterController and camera-relative movement.
- `ThirdPersonCameraRig` provides follow/orbit, collision handling, sensitivity settings and reduced screen-shake support.
- Mission, dialogue, interaction, checkpoint, ability and HUD systems are authored for SUPERCELL's story and first mission.

These are not yet Editor-compiled or device-tested. Their presence is not evidence of a playable build.

## Open-source candidates reviewed

### 1. Denis Rizov — Unity-CharacterController

- Source: https://github.com/dbrizov/Unity-CharacterController
- Licence: MIT.
- Repository describes a third-person controller for Unity 2018.3 or later.
- Documented controls are keyboard/mouse and Xbox controller.
- Decision: **Do not import as the live player controller.** It duplicates the existing CharacterController foundation and its documented controls do not provide the touch-first mobile UX SUPERCELL needs. It may be consulted as a reference, with MIT notice preserved if any code is ever copied.

### 2. PradeepGameDev — SimpleThirdPersonController

- Source: https://github.com/PradeepGameDev/SimpleThirdPersonController
- Licence: MIT.
- Repository describes a Unity 2021.3.21f1-or-newer sample using Cinemachine and the Input System.
- Its README notes third-party character/environment dependencies in the demo.
- Decision: **Do not import the complete sample project.** It adds package and asset dependencies while duplicating movement/camera code. Any future isolated code reuse requires a file-level review and preservation of the MIT licence and third-party notices.

### 3. MolassesLover — FREE Third-Person Controller

- Source page: https://molasseslover.itch.io/unity-player
- Licence stated on the project page: MIT.
- Describes a modular CharacterController framework with gravity, slopes/stairs, Animator support and jump buffering.
- Decision: **Candidate for a later code review only.** Do not import a prebuilt binary or demo blindly; obtain source from the linked GitHub repository, review dependencies and compare its API against SUPERCELL's touch input before considering any code reuse.

## Adoption policy

1. Keep SUPERCELL's custom mobile controls as the source of truth.
2. Do not combine multiple player controllers or camera rigs.
3. Reuse a third-party component only when it solves a measured gap better than the existing implementation.
4. Prefer MIT, BSD, Apache-2.0 or CC0 for code/content where suitable; review each exact licence and every bundled dependency.
5. Preserve copyright and licence notices. A repository's software licence does not automatically cover bundled models, textures, sounds or fonts.
6. Do not claim an asset is integrated until its actual files are present, provenance is recorded, Unity imports it and the scene is visually checked.
7. Do not mark any feature playable until Unity compilation, Play Mode and physical Android checks pass.

## Verified production evidence

- GitHub source-check workflow run: `52362861281` — completed successfully.
- Blender asset-generation workflow run: `52362903382` — completed successfully.
- Blender artifact: `supercell-blender-assets`, artifact ID `18077479168`.
- Artifact SHA-256: `da4e5112f6b8d4da5ba04aeca6f160fb17ed1c7d983fa8427851019d6e7d1f1e`.
- Artifact expiry: 11 January 2027.

The Blender artifact is generated output, not a Unity build. The Unity cloud workflow still needs a valid Unity Personal activation configured through the official Unity Hub route, or the project must be opened and validated locally in Unity.

## Next engineering gate

1. Open the repository as a Unity Editor 6000.6.12f1 project and let Unity resolve packages.
2. Resolve every C# compiler error before generating scenes.
3. Import the generated Blender artifact and validate the character/prop prefabs.
4. Generate and inspect the Main Menu and Calder vertical-slice scenes.
5. Run Play Mode tests.
6. Build an Android development APK and test touch controls, rendering, audio, save behaviour, memory and frame rate on a physical device.

No third-party controller has been imported by this audit. This is deliberate: the current custom mobile controller is a closer match to the game's requirements than the desktop/gamepad-focused alternatives reviewed.
