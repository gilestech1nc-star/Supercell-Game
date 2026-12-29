# SUPERCELL
### A Giles Tech action-adventure project

> **OFFICIAL ENGINE DECISION — 29 December 2026**
> SUPERCELL development is officially on **Godot 4.5.1**, branch `godot-main-game`. The Unity project remains preserved on `main` as legacy work and must not be deleted or overwritten without the owner's explicit permission. No engine change is permitted without explicit owner approval. See [`Docs/ENGINE_DECISION.md`](Docs/ENGINE_DECISION.md).


> Working title. Before public commercial release, the name and branding must undergo trademark clearance because a major existing game publisher uses the name Supercell.

SUPERCELL is an Android-first, single-player cinematic action-adventure set in the fictional near-future city of Calder (2038).

## Creative direction
- Grounded near-future African urban science fiction.
- Character-led mystery about trust, family, responsibility and power.
- Premium cinematic presentation, clear mobile controls and restrained energy effects.
- Emerson is the playable protagonist; Diamond is a central ally.
- ECHO is a fictional in-world archive AI companion with authored offline dialogue.
- The fictional Supercell phenomenon is separate from real sickle cell disease. Real sickle cell disease does not grant supernatural abilities and is not cured by fictional powers.

## Technical direction — official Godot project
- Official engine: Godot 4.5.1.
- Official development branch: `godot-main-game`.
- Platform: Android, landscape orientation, offline-first.
- Android CI: `.github/workflows/supercell-android.yml` (Godot 4.5.1, Java 17, Android SDK 35, ARM64 development APK).
- Build, export-template and device-validation instructions: `Docs/ENGINE_DECISION.md` and `Docs/ANDROID_BUILD_GUIDE.md`.
- Unity work is retained on the separate `main` branch as legacy material; it is not the active build source and must not be deleted or overwritten without explicit owner permission.
- See `Docs/Free_Open_Source_Pipeline.md` for asset sourcing and licensing principles.

## Implemented source foundations
- Mobile movement, camera look, jump, sprint, interact and ability input bridge with single-pointer ownership for joystick and action controls.
- Third-person player controller, camera rig and Animator parameter driver.
- Mission objectives, objective persistence and checkpoint save foundation.
- Dialogue sequence assets, runtime manager and subtitle UI presenter with persistent subtitle size and backing-opacity settings.
- Interaction targeting, NPC/world-object prompts and mission progress triggers.
- ECHO companion hint routing through authored offline dialogue.
- Supercell pulse charge/cooldown, animation hook, VFX presenter and environmental clue receiver.
- Mission HUD, ability charge HUD and mission-complete presenter.
- Main menu/pause/settings controller and mobile safe-area helper.
- Offline audio manager foundation for music, ambience, SFX and persistent channel volumes.
- Audio settings slider-binding component for the three channel volumes.
- Adjustable third-person camera sensitivity with local persistence.\n- Reduced screen-shake preference, default-on, persisted and respected by camera impulse requests.
- Low/Balanced/High mobile graphics preset foundation with saved selection.

## Production documents
- `Docs/Story_Bible_Expanded.md` — proposed story arc and character development.
- `Docs/Visual_Production_Bible.md` — visual identity and environment/character art direction.
- `Docs/Opening_Cinematic_Script.md` — proposed opening cinematic.
- `Docs/Vertical_Slice_Build_Blueprint.md` — first playable scene and mission assembly.
- `Docs/Art_And_Animation_Asset_Pipeline.md` — original art and animation pipeline.
- `Docs/Android_Performance_Profile.md` — quality presets and device profiling plan.
- `Docs/Engine_Version_Decision.md` — locked Unity editor baseline.
- `Docs/Unity_Editor_Validation_Checklist.md` — Editor setup and acceptance tests.
- `Docs/Free_Open_Source_Pipeline.md` — free tools, asset sources and licence policy.
- `Assets/ThirdParty/ASSET_REGISTER.md` — mandatory register for imported third-party assets.
- `Docs/Dialogue_Interaction_Ability_Setup.md`, `Docs/Save_Checkpoint_Integration.md`, and `Docs/Menu_HUD_Integration.md` — system wiring.
- `Docs/Audio_Manager_Integration.md` — offline music, ambience, SFX service and settings slider wiring.
- `Docs/Camera_Sensitivity_Settings.md` — camera sensitivity slider wiring and validation.\n- `Docs/Screen_Shake_Settings.md` — reduced screen-shake toggle wiring and validation.\n- `Docs/Accessibility_UX_Spec.md` — subtitle readability, visual comfort, controls and first-slice accessibility acceptance checks.
- `Docs/Current_Production_Status.md` — verified implemented source, remaining production work and next gate.

## Offline player profile

SUPERCELL creates a local guest profile automatically and does not require online registration to play. The initial profile foundation stores a random device-local identifier and display name; it does not collect email addresses, phone numbers or passwords. The main-menu builder displays the guest profile badge. This is not cloud account sync, and the badge is currently read-only. See `Docs/Offline_Player_Profile_And_Registration.md`.

## Free asset intake

The six original Calder OBJ props are committed in the repository. See `Docs/3D_Asset_Import_And_Character_Production.md` for their Unity import and prefab workflow, the Blender character generator, and the optional GitHub Actions artifact workflow. External CC0 candidates remain subject to exact licence checks and are not counted as imported until the actual files are acquired, audited and tested in Unity.

## First playable vertical slice (still in production)
- Main menu and settings scene.
- Emerson character model, rig and animation controller.
- One compact Calder neighbourhood.
- Diamond character, dialogue and facial/gesture animation.
- ECHO voice and archive-device presentation.
- Mission 01 from opening cinematic to mission completion.
- Supercell pulse VFX and environmental clues.
- Pause flow, checkpoint/save behaviour and Android device validation.

## Production truth
The repository currently contains source foundations, six original low-poly Calder OBJ prop models, and a Blender generator for rigged Emerson/Diamond starter characters and blocking animation clips. It does **not** yet contain a complete Unity project, generated/validated Unity scenes, imported character FBX files, final cinematic art, recorded final audio or a verified Android build. The OBJ props still need Unity import, prefab generation and visual review; the character generator must be run in Blender. Nothing is considered playable until Unity compilation, Play Mode and physical Android tests pass.

## Development principles
1. Finish and test one polished vertical slice before expanding into a large open world.
2. Prioritize readable controls, camera comfort, accessibility and measured performance.
3. Use original or properly licensed art, animation, audio and fonts.
4. Never commit passwords, signing keys, API keys or Unity license credentials.
5. Document the difference between implemented, planned and tested work.


## Latest systems and design additions

- Optional asynchronous scene loading and loading-overlay integration.
- Offline character trust state and interaction-based relationship changes.
- Inspector-authored Calder atmosphere presets for clear, overcast and light rain.
- Character relationship, weather and ability progression design guides.

See `Docs/Current_Production_Status.md` for the exact implementation boundary and outstanding Unity validation.


## Opening mission integration

The opening mission dialogue, interaction, ECHO hint and checkpoint setup is documented in `Docs/Opening_Mission_Dialogue_And_Interaction.md`. Player interaction raycasts now skip the assigned player hierarchy and select the nearest valid target using a reusable buffer.


## Player and mission integration

See `Docs/Player_Controller_And_Animation_Setup.md` for the player hierarchy, Animator parameters, camera and mobile controls. MissionManager enforces the authored objective order so later triggers cannot skip earlier steps.


## First playable scene automation

A Unity Editor builder and scene validator are available under `Assets/Editor`. Follow `Docs/Unity_Editor_First_Playable_Run.md` to create a Unity 6.7 LTS URP project, import the source folders, generate the Calder greybox scene and validate its wiring. The repository itself is not yet a complete Unity project and no playable build is claimed.


## Environmental interaction

The opening Calder greybox includes a two-state pulse-responsive barrier. See `Docs/Environmental_Destruction_And_Reactive_Props.md` for its setup and validation boundaries. This is a lightweight environmental puzzle interaction, not a full destruction simulation.


## Character production

See `Docs/Character_Production_Spec.md` for Emerson and Diamond's character direction, rigging, animation requirements and mobile acceptance checks. The document is a specification, not a claim that final character assets exist.


## Branding, launch and soundtrack

- `Assets/Editor/SupercellBrandingGenerator.cs` generates the first 512 × 512 radar-emblem app icon from **Tools → SUPERCELL → Generate Brand Icon**.
- `Assets/Scripts/UI/RadarSplashAnimator.cs` provides the in-engine animated radar reveal and a skip method.
- `Docs/Branding_Splash_And_Audio_Production.md` defines Android icon setup, native/animated splash architecture and original soundtrack production.
- The icon PNG is generated in Unity Editor; the repository does not yet contain the generated image or adaptive-icon variants. Music is routed by the existing audio manager, but final recorded tracks are not yet included.


## Free-first audio and asset workflow

- Use LMMS for original music composition and Audacity for recording/editing; both are free and open source.
- Use Blender for original 3D assets.
- Run **Tools → SUPERCELL → Generate Free Prototype Soundtrack** to create three original synthesised prototype WAV score beds in `Assets/Audio/Generated`.
- See `Docs/Free_Open_Source_Audio_And_Asset_Pipeline.md` for licensing and production rules. Metered AI audio generation is optional and not required.


## Resonance abilities and character animation

- Emerson's new fictional encounter kit includes Resonance Burst, Energy Shield and Phase Dash.
- Calder's generated scene now includes a simple Resonance Sentinel target and SHIELD / DASH mobile controls.
- See `Docs/Character_Animation_Free_Training_Pipeline.md` for the free Blender-to-Unity character animation workflow and animation parameter contract.
- This is gameplay source integration, not a finished animated combat presentation; final rigs, clips, effects and Unity/device testing remain outstanding.


## Brand identity system

- `Assets/Art/Branding/SUPERCELL_GameIcon_Master.svg` is the preferred clean, text-free launcher icon master.
- `Assets/Art/Branding/SUPERCELL_Wordmark.svg` is the horizontal game title lockup.
- `Docs/SUPERCELL_Brand_Identity_Rules.md` defines the separation between the Giles Tech studio bumper and the SUPERCELL game identity, plus visual quality gates.
- The blue Giles Tech studio mark must remain a separate, approved asset. Do not recreate or alter it as part of the game icon.
- The earlier `SUPERCELL_AppIcon_Source.svg` is retained as a first-pass exploration, not the preferred launcher icon.


## Studio-first launch sequence

`RadarSplashAnimator` now presents the Giles Tech studio bumper first, then reveals the SUPERCELL game identity. Assign the approved blue studio logo to `studioGroup`, and assign the SUPERCELL crest and wordmark to the game reveal elements. See `Docs/Branding_Splash_And_Audio_Production.md` and `Docs/SUPERCELL_Brand_Identity_Rules.md`. The sequence is source-level work and still needs Unity Canvas wiring and Play Mode validation.


## Main menu foundation

See `Docs/SUPERCELL_Main_Menu_Production.md`. Run Tools → SUPERCELL → Build Main Menu in Unity Editor to generate the menu scene. Add MainMenu before Calder_Vertical_Slice in Build Profiles. This builder is source-level work and still needs Unity Editor compilation and Play Mode testing.


The generated MainMenu includes a checkpoint-aware Continue action: it remains disabled until the local `slot_01` checkpoint exists. See `Docs/SUPERCELL_Main_Menu_Production.md` for scene generation and validation.


Main menu quality gate: the generated menu now has a Unity Editor validator (**Tools → SUPERCELL → Validate Main Menu**) and a visible master-volume slider handle. The Continue button's save key matches CheckpointSystem. See `Docs/Main_Menu_Validation_And_Playability_Gate.md` for the complete first-playable acceptance criteria. These tools still require Unity Editor execution and Android testing; no playable build is claimed yet.


## Calder environment detail pass

Added a procedural district art pass for residential facade details, balconies, rooftop service equipment, a kiosk, transit shelter glazing/signage, street trees, planters, benches, bins, utility lines, curbs and road markings. Decorative meshes are grouped by material and persistent materials are created under `Assets/Art/Materials/Calder`. Run **Tools → SUPERCELL → Build Calder District Art Pass** after generating the base Calder scene, then **Validate Calder Art Pass**. See `Docs/Calder_District_Art_Pass.md`. This is an unexecuted Editor tool and still requires Unity compilation, visual review and Android profiling; it is not yet a verified final environment.


## Third-party asset intake tooling

- Added `Assets/Editor/SupercellThirdPartyAssetAudit.cs`. In Unity, run **Tools → SUPERCELL → Audit Third-Party Assets** to generate an inventory and technical screening report for imported content under `Assets/ThirdParty`.
- The audit highlights large textures, high-vertex meshes and missing licence/readme files. It does not certify licences or runtime performance.


## Asset sourcing and staging

- See `Docs/Initial_Free_Asset_Shortlist.md` for candidate CC0 environment/prop packs, a character foundation source and a Foley candidate. Candidate links are not proof of import or final approval; each exact asset needs licence and quality review.
- Added `Assets/Editor/SupercellAssetStagingSetup.cs`, which creates organised third-party asset staging folders and intake README files from **Tools → SUPERCELL → Prepare Asset Staging Folders**.
- Added `Assets/Editor/SupercellThirdPartyAssetAudit.cs` to inventory imported content and generate a technical screening report.


- `Docs/MPFB_Character_Generation_Workflow.md` — open-source MPFB workflow for creating and rigging original Emerson and Diamond character foundations, exporting to Unity and validating Android performance.


## Latest production refinements

- Calder art-pass source review corrected combined-mesh index selection and tree-canopy sizing.
- Android profiling documentation now includes device-by-device graphics API comparisons, ARM64/IL2CPP, Graphics Jobs, texture compression, GPU frame-time and thermal testing.
- These are committed source and workflow improvements. Unity Editor execution, visual review, physical-device profiling and APK validation remain outstanding.


- Expanded the Calder art-pass validator with mesh statistics, bounds, submesh and index-format checks. Unity execution and visual/device validation remain outstanding.


- Phase Dash movement is now applied through the main player movement controller, avoiding separate competing CharacterController movement calls. Unity collision/frame-rate validation remains outstanding.


## Signature discovery mechanic

- Added the first pulse-revealed Resonance Memory Echo to the generated Calder scene and documented the mechanic in the expanded story bible.
- Centralised primary PULSE input routing to avoid two components competing to consume the same touch press.
- Expanded Calder scene validation to check the new echo and the input router. These changes still require Unity Editor compilation and Play Mode verification.


- Corrected the first Resonance Memory Echo: it now has a trigger collider required by the pulse overlap query, and the Calder validator checks that receiver. Rebuild and validate the generated scene in Unity before considering the mechanic verified.


- PlayerAnimatorDriver now derives locomotion blend speed from actual CharacterController velocity, so the eventual Animator can reflect dashes and collision-limited movement rather than only touch input. A real rig and Animator Controller are still required for visual verification.


- Resonance Memory Echo now has an authored reveal animation with configurable scale-in, gentle float and rotation, plus optional reveal audio.
- Fixed a stale variable reference in PlayerAnimatorDriver's sprint animation state. Unity compilation and Play Mode validation remain outstanding.


- Calder scene validation now reports a warning when the player animation driver has no assigned Animator. This is expected until the original character rig and Animator Controller are imported; the validator makes that remaining work visible.


- Added Docs/Production_Readiness_Audit.md with evidence-based repository checks and explicit Unity/Android release gates. The repository still lacks Unity-generated project settings and scene files; source is not yet compiled or tested in Unity.


- Added `Docs/USER_COMPLETION_TASKS.md`, a step-by-step handoff for Unity project creation, source import, scene generation, validation, Android setup, Play Mode checks, character assets and APK testing. These steps require the local Unity Editor and device; they are not marked complete until evidence is supplied.

## 3D asset generation and Unity import

- Six original Calder static prop models (kiosk, bench, streetlight, planter, rooftop AC and water tank) are committed as OBJ/MTL under `Assets/ThirdParty/Environment/StreetProps/` and import directly in Unity.
- `Tools/Blender/generate_calder_characters.py` generates original rigged Emerson and Diamond starter models with blocking Idle/Walk/Run/Jump/Pulse/Talk clips using Blender 4.2+. It also exports optional FBX prop variants.
- `Assets/Editor/SupercellAssetImportPipeline.cs` configures model/texture import, builds Humanoid character prefabs and validates the imports.
- The Calder scene builder now automatically uses the imported character prefabs when present, while retaining safe capsule fallbacks.
- See `Docs/3D_Asset_Import_And_Character_Production.md`.

## Android scene and build automation

- `Assets/Editor/SupercellAndroidBuildPipeline.cs` configures the MainMenu and Calder scene order and provides a local development APK build command.
- See `Docs/Unity_Scene_Compile_And_Android_Build_Pipeline.md`.
