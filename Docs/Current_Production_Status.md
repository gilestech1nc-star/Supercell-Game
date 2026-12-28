# Current Production Status

Last reviewed: 2026-12-28

## What exists in the repository

### Runtime source foundations
- Third-person CharacterController movement, camera orbit/follow and player animation parameter driver.
- Mobile joystick, look-pad and action-button input bridge with multi-touch pointer ownership guards.
- Mission objective progression, local progress persistence and checkpoint foundation.
- Dialogue data, dialogue manager and subtitle presenter with accessibility scaling/background controls.
- Interaction targets and player interaction foundation, with optional relationship trust effects.
- ECHO companion hint routing through authored offline dialogue.
- Supercell pulse ability, charge feedback and environmental reaction/VFX hooks.
- Mission HUD, ability charge HUD and mission completion presenter.
- Main menu, pause and settings controller foundation, with optional persistent asynchronous scene transitions and loading overlay.
- Mobile graphics quality settings foundation.
- Offline character relationship trust component and optional trust changes on successful interactions.
- Lightweight Inspector-authored Calder atmosphere controller for clear, overcast and light-rain presets.
- Offline music, ambience and one-shot SFX manager, plus audio channel settings bindings.
- Persistent camera sensitivity and reduced-screen-shake settings with UI binding components.

### Production documentation
- Story and visual production bibles, opening cinematic and vertical-slice blueprint.
- Art, animation and audio asset pipeline.
- Android performance profile and Unity Editor validation checklists.
- Audio, dialogue, interaction, save, HUD and accessibility integration guides.
- Player movement and animation integration guide.
- Scene transition/loading overlay integration guide.
- Calder opening level layout and first-mission route blueprint.

## What is not yet complete

The repository is not currently a verified playable Unity project. It still needs:
- A Unity-generated project structure, including ProjectSettings/ and Packages/.
- A compatible URP package resolved by the selected Unity Editor.
- Actual scenes, prefabs, UI hierarchy, EventSystem and serialized Inspector references.
- Original or properly licensed character, environment, animation, VFX and audio assets.
- Final story and mission content wired into scenes.
- Android input, rendering, audio, save and lifecycle testing.
- A repeatable Android build and signed test package.

## Latest production work

- Hardened virtual joystick and action-button pointer ownership so unrelated secondary touches cannot interrupt an active control.
- Added subtitle size presets and adjustable subtitle background opacity to the dialogue presenter.
- Added a reduced-screen-shake preference and a bounded camera impulse API.
- Added SceneTransitionController for optional asynchronous scene loading, progress UI and duplicate-request protection; integrated it into menu scene changes with a direct-load fallback.
- Designed the Calder opening level route from Emerson's apartment to Diamond's meeting point, with mission gates, environmental clues and mobile art priorities.
- Added persistent character trust state and optional relationship changes to interaction targets.
- Added a lightweight weather/atmosphere controller and documented preset setup, mobile constraints and validation.
- Added story-choice and ability-progression design guides.
- Added a Toggle binding component and documented the camera/player animation hierarchy, Animator parameter contract and Inspector wiring.
- Corrected an escaped newline in ThirdPersonCameraRig.cs that would have made the C# source invalid.

## Validation truth

The changes above have been committed through GitHub. They have not been compiled or run in the Unity Editor in this workflow. A source commit is not proof of a successful Unity build. Complete the Editor checklist and record actual test results before marking the vertical slice playable.

## Next production gate

1. Open or create the Unity 6.7 LTS project using the documented Editor baseline.
2. Import the repository source and resolve URP through Package Manager.
3. Create the bootstrap, main menu and Calder prototype scenes in Unity.
4. Wire scripts, Animator Controller and UI references using the integration documents.
5. Add licensed placeholder assets, then replace them with final art-direction assets.
6. Run Play Mode checks and build/test on a physical Android device.


## Latest interaction hardening

- Updated PlayerInteraction to use a reusable non-allocating raycast buffer.
- Player self-colliders under the assigned player root are skipped, so they do not block the interaction target.
- The nearest valid interactable is selected and the prompt is cleared when the component is disabled.
- Added an opening mission integration guide covering objective IDs, Diamond dialogue, ECHO hints, checkpoints and Editor test cases.

## Next Unity validation gate

Create the actual Unity project and scene assets, assign PlayerInteraction.playerRoot explicitly, author the DialogueSequence assets and mission objectives, then run the full Play Mode checklist. Source changes remain uncompiled and unverified in Unity.


## Mission flow and player animation integration

- MissionManager now rejects progress for later objectives until the current objective is complete, preserving the authored first-mission sequence.
- Added player hierarchy, CharacterController, Animator parameter, camera collision and mobile-control setup documentation.
- Added an opening mission guide for dialogue assets, Diamond interaction, ECHO hints and checkpoint placement.

## Remaining production gate

The source and integration specifications are progressing, but the actual Unity project, character models, animation clips, scenes, lighting, audio assets and Android build are still outstanding. No Unity compilation or Play Mode validation is claimed.


## First playable automation milestone

- Added `Assets/Editor/CalderVerticalSliceBuilder.cs`, a Unity Editor menu tool that generates a primitive greybox scene, player/camera, mission objectives and triggers, Diamond dialogue, pulse-reactive clue, checkpoint and mobile HUD controls.
- Added `Assets/Editor/CalderSceneValidator.cs` to check generated scene wiring and report missing core components/references.
- Hardened InteractableTarget with optional active-objective gating, preventing one-shot interactions from being consumed before their mission step is active.
- Repaired VirtualJoystick and MobileActionButton pointer ownership and source formatting. Only the active pointer can control or release each touch control.
- Added `Docs/Unity_Editor_First_Playable_Run.md` with exact project creation, source-copy, scene-generation and validation steps.

## Remaining truth and acceptance gate

The repository still is not a complete Unity project. The builder source has not been executed in Unity, so the generated scene is not yet present or verified. First playable acceptance requires a clean Unity compile, builder run, validator pass, complete Play Mode mission test, Android build and physical-device testing. The greybox uses primitive placeholder art, not final characters or production environments.


## Interaction feedback

- Added InteractionPromptUI and exposed current target/prompt state from PlayerInteraction.
- The generated scene builder now wires a live on-screen interaction prompt, and the scene validator checks that the presenter exists.


## HUD and ability loop extension

- Added pulse-charge meter and readiness state to the generated gameplay HUD.
- Added mission-completion presentation with a continue action.
- Added `SupercellChargePickup`, a one-use energy cache that restores charge only when the player has spent some; a full-charge pass does not consume it.
- The generated Calder scene places the cache on the return route so the player can collect it after using the pulse.
- Extended the Editor validator to check the ability HUD, completion panel and cache object.


## Generated UI event binding hardening

- Added `DialogueContinueButton` and `MissionCompletionContinueButton` runtime binders. The Editor builder no longer relies on transient UnityEvent listeners registered while generating the scene.
- Moved the mission completion presenter onto the always-active gameplay Canvas while keeping only its visual panel inactive until completion. This ensures the presenter is subscribed before the mission can finish.
- Updated the scene validator to check both button binders and to detect the initially inactive signal reveal marker.


## Pause and restart flow

- Added a generated pause overlay with Pause, Resume and Restart Mission controls.
- Added `GameMenuActionButton` runtime bindings and `GameMenuController.RestartCurrentScene()` so pause actions survive scene serialization.
- Extended the Editor validator to require the menu controller and all three action buttons.
- The generated slice currently has no MainMenu scene; the restart action is wired, while return-to-main-menu remains outside this generated scene milestone.


## Calder visual identity and pulse-reactive environment

- Added a District 07 gateway, raised transit silhouette and repeated street-light landmarks to the generated Calder scene.
- Added three cyan signal pylons with `SupercellPulseReactiveProp`, which respond to the non-combat pulse using a short emission and scale resonance.
- The response uses a `MaterialPropertyBlock` to avoid instantiating a separate material per prop.
- Extended the Editor validator to check the gateway and all three reactive pylons.
- This is a distinctive greybox art-direction pass, not final destruction simulation or final environment art. Final meshes, lighting, materials, VFX and Android performance still require Unity production and testing.


## Pulse-reactive prop material preservation

- Updated `SupercellPulseReactiveProp` to capture the prop's starting emission colour and restore it after the resonance animation.
- The effect now layers a temporary cyan contribution over the base emission instead of forcing the material to black at the end.
- This avoids unintentionally removing an authored emissive appearance from a prop after it reacts.
- Unity validation still needs to confirm shader property support, material appearance and repeated-pulse behaviour in Play Mode.


## Follow-up validation hardening

- The Calder validator now checks that each pulse-reactive pylon has a collider, because the pulse system discovers receivers through physics overlap queries.
- The pylon visual component now restores its original emission appearance after each pulse response.
- Remaining checks: confirm URP shader emission behaviour, trigger repeated pulses, and verify that all three pylons respond in Unity Play Mode.


## Pulse-responsive environmental barrier

- Added `DestructibleEnvironmentProp`, a two-state environmental puzzle prop implementing the existing Supercell pulse receiver interface.
- The generated Calder greybox now includes a barrier that changes from intact to damaged after two pulse interactions; its blocking collider is disabled after the state change.
- Added an Editor validator check for the barrier and its component.
- Added `Docs/Environmental_Destruction_And_Reactive_Props.md` with Inspector setup, mobile visual guidance and acceptance checks.
- This is a controlled two-state interaction, not a full physics fracture system. Debris, persistent damage saves and final art remain future work.
- The builder and validator changes have not been executed in Unity; compile and Play Mode checks remain mandatory.


## Character production specification

- Added `Docs/Character_Production_Spec.md` defining Emerson and Diamond's visual direction, performance requirements, rigging/export workflow, Animator contract and Android acceptance checks.
- This is a production specification only. No character model, rig, facial blend shapes or animation clips have been created or imported yet.


## Brand, splash and soundtrack foundation

- Added `Assets/Editor/SupercellBrandingGenerator.cs`, which generates a 512 × 512 radar-emblem launcher icon through **Tools → SUPERCELL → Generate Brand Icon**.
- Added `Assets/Scripts/UI/RadarSplashAnimator.cs` for the in-engine expanding radar rings, rotating sweep, logo reveal, title/studio fade and a callable skip method.
- Added `Docs/Branding_Splash_And_Audio_Production.md` covering native versus in-engine splash timing, Android icon assignment, original soundtrack direction, audio routing and acceptance checks.
- The PNG is generated only after the Editor menu command is run. The splash still needs a Canvas hierarchy and assigned logo/ring/sweep assets. No recorded soundtrack has been imported.
- Native Unity splash is static; the animated radar sequence runs in the first Unity scene after startup.
- No Unity compilation, generated PNG inspection, Play Mode test or Android build has been performed in this workflow.


## Free-first audio and asset production

- Added `Assets/Editor/SupercellProceduralSoundtrackGenerator.cs`. Unity Editor menu **Tools → SUPERCELL → Generate Free Prototype Soundtrack** writes three original synthesised stereo WAV prototype beds to `Assets/Audio/Generated` without paid APIs or external sample packs.
- Added `Docs/Free_Open_Source_Audio_And_Asset_Pipeline.md` with a free workflow using LMMS for composition, Audacity for editing and Blender for original 3D asset production, plus asset licence tracking.
- ElevenLabs soundtrack generation remains optional; its estimated 3,375 credits / USD 33.75 generation was not run and is not a project dependency.
- The procedural generator has not yet been executed or auditioned in Unity. Its output is a prototype score bed, not final mastered music.


## Fictional resonance encounter and character animation pipeline

- Added `Assets/Scripts/Abilities/ResonanceCombatController.cs` with a resonance burst, timed energy shield and short phase dash. These are fictional game abilities, not real-world combat instruction.
- Added `Assets/Scripts/Abilities/ResonanceSentinel.cs`, a simple encounter target that reacts to repeated resonance hits and enters a disabled state.
- Extended the mobile input bridge and touch button enum with shield and dash actions.
- Updated `Assets/Editor/CalderVerticalSliceBuilder.cs` to attach the controller to Emerson, create a sentinel encounter target, and add SHIELD and DASH touch controls.
- Added `Docs/Character_Animation_Free_Training_Pipeline.md` describing a no-subscription character animation workflow using Blender, Unity Animator and carefully licence-checked optional animation sources.
- The new scripts and builder integration are source changes only. They have not been compiled or played in Unity. Final character rigs, authored animation clips, visual effects and Android validation are still required.


## App icon artwork

- Added original editable vector master `Assets/Art/Branding/SUPERCELL_AppIcon_Source.svg` with the radar-ring / metallic signal emblem.
- Export a 512 × 512 PNG in free Inkscape for device-size review, then create Android adaptive icon foreground/background variants. The SVG source is committed; no PNG import or Android launcher validation has yet occurred.

- Follow-up encounter polish: the shield controller now exposes and toggles a visible shield visual; the Calder builder creates and wires a cyan shield sphere around Emerson. The sentinel now has restrained hover/scan motion and its target lookup avoids duplicate notifications from multi-collider objects.
- These are implemented runtime behaviours, but final visual fidelity still depends on authored character rigs, animation clips, VFX materials and device testing.


## Studio-first brand reveal

- Updated `RadarSplashAnimator` so the Giles Tech studio group appears first, holds briefly and fades away before the SUPERCELL crest/radar/title reveal begins.
- Added independent studio reveal, hold and fade-out timing controls for deliberate pacing.
- The component source is committed; the approved Giles Tech logo asset, Canvas hierarchy, SUPERCELL crest/wordmark references and Unity scene wiring are still required. No Unity compile or Play Mode validation is claimed.


## Main menu scene foundation

- Added `Assets/Editor/SupercellMainMenuBuilder.cs`, available from Tools → SUPERCELL → Build Main Menu.
- Builder creates a landscape MainMenu scene with SUPERCELL title, New Game, Settings, Quit, master volume, subtitles, safe-area fitting and a generated temporary dark-blue background.
- New Game targets `Calder_Vertical_Slice`; add both scenes to Build Profiles with MainMenu first.
- Builder source and menu wiring are not yet validated in Unity Editor. The approved studio logo and final Calder background are still outstanding.


## Main menu Continue flow

- Added `Assets/Scripts/UI/ContinueGameButton.cs`, which enables Continue only when `supercell.slot_01.has_checkpoint` exists and loads `Calder_Vertical_Slice` on selection.
- Updated the generated main menu builder to include New Game, Continue, Settings and Quit Game.
- The Continue control uses the same checkpoint key as `CheckpointSystem`. This source-level flow still needs Unity Editor compilation, save/load testing and Android validation.


## Main menu validation hardening

- Added `Assets/Editor/SupercellMainMenuValidator.cs`, available from **Tools → SUPERCELL → Validate Main Menu**. It checks the generated scene's camera, EventSystem, Canvas raycaster, safe-area fitter, menu controller references, serialized button actions, Continue binder, volume slider fill/handle and subtitle toggle.
- Improved the generated master-volume slider with a visible handle for clearer touch interaction.
- Added `Docs/Main_Menu_Validation_And_Playability_Gate.md` with the save/continue acceptance test and the complete first playable Android sign-off checklist.
- Source-level review confirms the Continue button and CheckpointSystem use the same `supercell.slot_01.has_checkpoint` PlayerPrefs key. Continue still requires a real checkpoint save before it becomes active.
- Neither the builder nor validator has been run in Unity. A clean compile, validator pass, full Play Mode mission run and physical Android test are still required before calling the game playable.


## Calder district environment art pass

- Added `Assets/Editor/CalderDistrictArtPass.cs`, available from **Tools → SUPERCELL → Build Calder District Art Pass** after the base Calder scene is generated.
- The art pass adds layered residential facade detailing, recessed window panels, balcony rails, roof parapets and service equipment, a local kiosk/shopfront, transit shelter glazing and signs, planters, street trees, benches, bins, street lighting, overhead utility lines, curbs and road markings.
- Decorative geometry is combined into shared-material mesh groups, and the art materials are created as persistent Unity assets under `Assets/Art/Materials/Calder`.
- Added `Assets/Editor/CalderDistrictArtPassValidator.cs` and `Docs/Calder_District_Art_Pass.md` for structure checks and the build/review sequence.
- Corrected facade detail elevations and road marking placement during source review; signage objects are parented under the generated art-pass root so rebuilding removes only that art pass.
- This is a procedural environment-detail pass, not final authored PBR art. The Editor script has not been executed or compiled in Unity. Scene inspection, lighting review, camera clearance, Android profiling and final asset replacement remain required.


## Asset reuse and open-source integration strategy

- Adopted a reuse-first production policy: search for suitable rights-cleared assets before building replacements, then adapt them to SUPERCELL's original Calder art direction.
- Added `Docs/Asset_Reuse_And_Integration_Pipeline.md` covering approved discovery sources, reuse-versus-original decisions, character/animation retargeting, mobile optimisation, intake workflow and AI dataset permissions.
- Expanded `Assets/ThirdParty/ASSET_REGISTER.md` with candidate sources and a mandatory provenance/licence review process.
- Candidate sources include Poly Haven (CC0 asset library), Kenney, the Unity Asset Store and OpenGameArt. Each exact asset still requires an individual licence and compatibility review.
- This is a sourcing and integration policy, not a claim that external packs have already been downloaded or imported. No third-party asset is marked production-approved until it is registered, adapted, visually reviewed and Android-profiled.


## Third-party asset audit tooling

- Added `Assets/Editor/SupercellThirdPartyAssetAudit.cs`, available from **Tools → SUPERCELL → Audit Third-Party Assets**.
- It inventories imported third-party model/mesh, texture, material, audio, animation and prefab content, flags unusually high mesh vertex counts and large textures, and locates licence/readme files.
- It writes a repeatable report to `Assets/ThirdParty/ASSET_AUDIT_REPORT.md` after the first Unity Editor run.
- This tool has been committed but not compiled or executed in Unity. It is not a legal licence checker or a substitute for Android profiling.


## Initial asset sourcing and staging tools

- Added `Docs/Initial_Free_Asset_Shortlist.md` with candidate environment, character-foundation and Foley sources, plus explicit download/import/licence/Android-validation status columns. All candidates remain unacquired and unapproved until individually checked.
- Added `Assets/Editor/SupercellAssetStagingSetup.cs`, available from **Tools → SUPERCELL → Prepare Asset Staging Folders**. It creates category folders under `Assets/ThirdParty` and non-destructive README intake instructions without downloading or approving content.
- The asset audit command remains available separately under **Tools → SUPERCELL → Audit Third-Party Assets**.
- Both Editor utilities are committed but have not been compiled or run in Unity. The actual Unity project and Editor validation remain outstanding.


## Character production sourcing update

- Added MPFB (MakeHuman Plugin for Blender) as the preferred open-source human base-mesh and rigging foundation in the asset shortlist.
- The tool can generate and rig human meshes in Blender. Its add-on source code and bundled graphical assets have separate licensing; verify separately downloaded clothes, hair and asset packs individually.
- Emerson and Diamond remain original character-design targets. No final character models have been generated or imported yet.


## MPFB character creation workflow

- Added `Docs/MPFB_Character_Generation_Workflow.md` with the Blender/MPFB setup, licence separation, original character customisation, export, Unity Humanoid validation, animation integration and Android acceptance checklist.
- The initial asset shortlist was corrected to remove stale candidate rows and now distinguishes the modular facade listing from the original creator/source verification step.
- No MPFB installation or character generation has occurred yet. Emerson and Diamond remain unbuilt final assets.


## Calder art-pass and Android profiling source review

- Corrected the Calder art-pass combined-mesh index-format decision to use the sum of actual source mesh vertex counts, rather than an estimated fixed count per mesh instance.
- Corrected tree-canopy sphere scaling so the requested world-space diameter matches Unity's built-in sphere dimensions.
- Expanded the Android profiling plan with measured Vulkan/OpenGLES3 comparisons, ARM64/IL2CPP build guidance, per-device Graphics Jobs testing, texture-compression checks, GPU profiling and thermal validation.
- Added explicit guidance to profile Development Builds on the lowest supported physical device and to change one graphics variable at a time.
- These changes are source/documentation only. The art pass has not been rebuilt in Unity, the updated meshes have not been visually inspected, and no Android performance measurements or APK are available yet.


- Strengthened the Calder art-pass validator to report mesh-group, vertex, triangle and signage totals, and to check merged submeshes, mesh bounds and 32-bit index requirements. Warnings are reported separately from structural errors.
- The validator itself remains unexecuted in Unity; these checks have not yet been observed against an Editor-generated scene.


## Phase Dash movement integration

- Centralised CharacterController.Move usage: ResonanceCombatController now exposes dash velocity, while ThirdPersonPlayerController applies it during its existing movement step.
- This avoids competing movement calls from two components in the same frame and leaves gravity/vertical movement under the player controller.
- Added integration notes and outstanding Unity checks for frame-rate consistency, collision behaviour, slopes/steps and animation timing.
- Source committed; no Unity compile or physical-device test has yet been performed.


## Signature discovery mechanic and pulse input ownership

- Added ResonanceMemoryEcho, a pulse-reactive narrative object that reveals an authored memory fragment without requiring a network service or paid generation.
- Added the first memory fragment to the generated Calder vertical-slice scene: MEMORY TRACE 01 / THE SIGNAL KNOWS US.
- The Calder scene validator now checks that the memory echo and its reveal visual are present, and that the player has the central ability input router.
- Fixed an input ownership conflict: the primary PULSE action is now consumed by ResonanceCombatController and routed to SupercellPulse.TryPulse(). SupercellPulse no longer independently consumes the same shared input. This avoids an Update-order race that could make the pulse action unreliable.
- Documented the memory-echo discovery mechanic and its narrative/visual rules in the expanded story bible.
- Source and documentation are committed. Unity compilation, generated-scene validation, visual review and Play Mode testing remain outstanding.


## Resonance Memory Echo receiver correction

- Source review found that the first memory echo had no Collider, while SupercellPulse discovers reactive objects through Physics.OverlapSphere. Without a collider, the fragment could never receive the pulse.
- Added a dedicated trigger SphereCollider to the memory echo anchor while keeping the reveal visual hidden until discovered.
- Corrected the authored caption line break and added a validator check for the receiver collider.
- This is a source-level correction only. The generated scene must still be rebuilt and validated in Unity, then tested in Play Mode for pulse range and visibility.


## Character locomotion animation source refinement

- PlayerAnimatorDriver now normalises the Animator MoveSpeed parameter from the CharacterController's actual horizontal velocity rather than raw touch-stick input.
- This makes the locomotion blend respond to real movement, including phase-dash motion and movement blocked by collisions.
- Sprint state and grounded state remain separate Animator parameters. This remains unverified until a real Humanoid Animator Controller and character rig are assigned and tested in Unity.


## Memory Echo presentation and animation

- Added a short authored reveal animation to ResonanceMemoryEcho: the hidden visual scales into view, then gently floats and rotates after the pulse discovers it.
- Reveal timing and motion amplitude/frequency are Inspector-configurable; the reveal audio remains optional.
- Corrected a stale variable reference in PlayerAnimatorDriver's sprint-state calculation after the locomotion speed refactor.
- These changes are committed source only. The effect, animation parameters and scene wiring still require Unity Editor compilation and Play Mode review.


## Character animation validation visibility

- Calder scene validation now warns when PlayerAnimatorDriver has no Animator assigned, rather than allowing the placeholder character to appear animation-ready.
- This is expected for the current generated greybox: no final character rig or Animator Controller has been imported. The warning is an explicit integration gate for the character production phase.


## Production readiness audit — 28 December 2026

- Added Docs/Production_Readiness_Audit.md with exact repository checks and release gates.
- Verified that Packages/manifest.json, ProjectSettings/ProjectVersion.txt, MainMenu.unity and Calder_Vertical_Slice.unity are not currently present in the repository.
- Verified that no push-triggered GitHub Actions run was returned for the audit commit.
- The source builders, scene validators, player animation driver and Resonance Memory Echo source are present, but have not been compiled or executed in Unity.
- Updated the Unity Editor validation checklist to match the actual Calder_Vertical_Slice scene name and current build/validation menu order.
- Final character rigs, Animator Controllers, animation clips and external game-ready assets remain outstanding. No APK or playable build is verified.


## User-side Unity completion handoff

- Added `Docs/USER_COMPLETION_TASKS.md` with ordered, actionable steps for the local Unity Editor and Android device.
- The guide specifies expected scene paths, exact Editor menu commands, validation sequence, expected missing character Animator warning, Play Mode acceptance checks and evidence to return.
- No local Unity or Android tests are claimed. These remain waiting for the user's Unity Editor/device run.

## Pause and touch-input safety refinement

- Updated the gameplay scene fallback in GameMenuController from the obsolete `Calder_Prototype` name to the generated `Calder_Vertical_Slice` scene.
- GameMenuController now clears shared mobile input state whenever pause state changes and immediately before scene transitions. This prevents held movement/sprint/action input from leaking across pause/resume or scene loading.
- Re-fetched the committed controller and verified the scene fallback, input namespace and reset call are present.
- This is a source-level verification only. Unity compilation, scene execution and device behaviour remain untested.

## Dialogue movement lock

- ThirdPersonPlayerController now checks DialogueManager before reading gameplay controls.
- While a dialogue sequence is active, shared touch input is cleared and the CharacterController receives a zero-motion update. This keeps Emerson from walking away during Diamond's conversation and prevents buffered touch actions from firing after the dialogue.
- Dialogue UI remains interactive because its Continue button is handled independently.
- Source change committed; verify the interaction on the generated scene in Unity Play Mode, including opening/advancing dialogue while holding movement and sprint.

## Checkpoint-backed mission auto-save

- CheckpointSystem now subscribes to MissionManager.ObjectiveChanged.
- After the first checkpoint has been activated, each subsequent objective update saves the player's current transform and mission progress to the existing local save slot.
- This closes the gap where later mission progress could be lost if the app closed before another checkpoint was reached.
- The event is subscribed once in OnEnable and removed in OnDisable; the committed source was re-fetched to verify the single subscription and checkpoint guard.
- Unity Play Mode verification remains required, especially relaunch, checkpoint restoration and objective progression.

### Continue-game restore and startup ordering

- Enabled checkpoint restoration in the generated Calder scene, so the main-menu Continue action can restore the saved player position and mission progress.
- Added a startup readiness guard to CheckpointSystem. ObjectiveChanged events emitted during scene startup or checkpoint restoration cannot overwrite the saved location before the restore completes.
- Re-fetched both files and verified that restore is enabled, the readiness guard is present and the mission event has one subscription.
- This closes a source-level ordering issue; only a real Unity relaunch test can confirm the complete flow.

## Calder scene validator coverage update

- Extended the Calder validator to check CheckpointSystem player/mission references and require restore-on-start for the Continue flow.
- Added checks for the generated legacy StandaloneInputModule and Diamond's assigned first-meeting dialogue asset.
- Updated the Editor acceptance checklist and main-menu save/Continue gate to include automatic objective persistence after checkpoint activation and dialogue movement locking.
- Validator source and documentation are committed but remain unexecuted in Unity.

## Offline player identity and registration

- Added `LocalPlayerProfile`: creates a random local identifier and default guest display name on first launch.
- Added a main-menu profile badge showing the local guest identity and offline status.
- Wired the generated MainMenu builder to create the badge and extended the menu validator to require it.
- Decision: no mandatory online registration for the offline-first single-player release. No email, phone number or password is collected. Cloud accounts can be considered later only if cross-device saves or online features become real requirements.
- The display badge is currently read-only; a dedicated editable profile screen is still future UI work.
- Source is committed but has not been compiled or tested in Unity.

## Newly reviewed free asset candidates

- Added City Props Kit 1 (CC0 listing, FBX/GLB/OBJ) as a first-batch environment prop candidate.
- Added the 11-prop CC0 City Environment Pack as a selective secondary source.
- Reconfirmed MPFB as the preferred free character-foundation workflow and Poly Haven as a CC0 PBR/HDRI source.
- These are candidate sources only. No binary assets have yet been downloaded or imported into a Unity project.

## New 3D asset and build automation

- Added a Blender 4.2+ source generator for original rigged starter characters (Emerson and Diamond) with basic idle, walk, run, jump, pulse and talk clips. The script has been committed but has not been executed; character FBX binaries have not yet been generated.
- Added Unity Editor staged-asset import settings for Humanoid character FBX, static environment FBX and mobile texture compression.
- Added character prefab creation and structural validation for imported Humanoid Avatars.
- Updated the Calder scene builder to use `Assets/Prefabs/Characters/Emerson.prefab` and `Diamond.prefab` when available, retaining capsule fallbacks if the FBX pipeline has not yet run.
- Added Android scene-list configuration and a local development APK build command. The build tool requires both generated scenes and a non-default Android package identifier.
- Added production documentation for asset intake, Blender generation, Unity import, scene compilation and Android build/device acceptance.

## Current asset and build truth

- The Blender generator, Unity import pipeline and Android build pipeline are committed source code.
- Blender has not been run in this environment; Emerson/Diamond FBX and Calder prop FBX files do not yet exist in the repository.
- Unity Editor has not been run here; no imported assets, generated scenes, compilation results or APK have been verified.
- The generated character meshes and clips are starter assets, not final cinematic character art; they still need visual polish, facial details, animation refinement and performance testing.

## Original 3D prop models now committed

- Added six original Y-up OBJ models directly under `Assets/ThirdParty/Environment/StreetProps/`: Calder kiosk, transit bench, streetlight, planter, rooftop AC unit and water tank.
- Added the shared `Calder_Props.mtl` material library and an asset readme.
- These are genuine importable model source files in GitHub. They have not yet been imported or visually checked by Unity.
- Added Editor tooling to configure imported model/texture settings, generate environment prop prefabs and validate the import inventory.
- The Blender generator remains the route for rigged Emerson and Diamond starter models and optional FBX source variants.

## Current 3D asset and scene automation milestone

- Committed six original low-poly OBJ environment props and their shared MTL material library.
- Added Unity Editor automation to configure imported OBJ/FBX/texture settings, create environment prefabs, build Humanoid character prefabs and generate Animator Controllers from imported clips.
- Updated the Calder district art pass to substitute imported planter, bench and streetlight prefabs for matching procedural placeholders, and to place the kiosk, rooftop AC and water tank where the matching prefabs exist. Procedural fallbacks remain available.
- Extended the art-pass validator to check imported prop placement counts whenever those prefabs exist.
- Added an Android build helper that configures scene order and can produce a local development APK after scenes are generated and the package identifier is configured.

## Exact remaining execution work

- The six OBJ files are committed but have not been imported by Unity in this workflow.
- Emerson/Diamond FBX files and starter clips require running the Blender script locally.
- No Unity Editor compile, scene build, validator run, Play Mode test or Android APK build has been executed here.
- Imported prop material appearance, scale, pivot, lighting and scene placement still need visual review.
- Generated characters are starter-quality and need art/animation refinement before release.

- Added `DialogueAnimationCue`: imported Emerson and Diamond Animator Controllers now include a Talk trigger state when the FBX contains the Talk clip; the cue listens to DialogueManager line events and triggers the matching speaker's gesture.
- Extended character import validation to require a Humanoid Avatar, generated Animator Controller, Talk clip and dialogue cue on each imported character prefab.
- Extended Calder scene validation to report missing speaker animation cues when imported character prefabs are present.


## FBX generation validation gate — 28 December 2026

- Expanded the Blender generator to produce the complete nine-character roster: Emerson, Diamond, Lawrencia, Mary-Ann, Tony, Patrick, Patrice, Hubert and Harrison. Each receives a distinct starter colour palette and the same six blocking clips (Idle, Walk, Run, Jump, Pulse and Talk).
- Expanded `Tools/Blender/validate_calder_exports.py` to round-trip validate all nine character FBXs for an armature, skinned mesh, usable bone count and expected animation actions.
- The validator also checks that all six Calder prop FBX exports exist and writes a JSON validation manifest.
- Updated the GitHub Actions workflow so the asset artifact is uploaded only after the FBX round-trip checks pass.
- The earlier successful GitHub Actions run validated Emerson and Diamond plus six props. The expanded nine-character workflow is committed separately; its new run and artifact still need confirmation.
- `SupercellAssetImportPipeline` now builds and validates prefabs for all nine roster characters. The scene builder still places Emerson and Diamond in the opening mission; the other seven are available as character prefabs for later story chapters.
- The Unity import pipeline and scene builders remain unexecuted. The repository still requires a local Unity 6.7 LTS project before C# compilation, scene generation, Play Mode and Android build testing can happen.
