# SUPERCELL — Production Roadmap

## Product goal
Deliver a polished Android, single-player, offline-first cinematic action-adventure vertical slice set in Calder (2038). Build a complete short experience before expanding into a larger game.

## Phase 0 — Project foundation
- [x] Create GitHub source repository and initial design documents.
- [x] Add initial third-person movement and camera scripts.
- [x] Add mobile movement joystick and action-button input bridge.
- [x] Add mobile camera-look pad and input reset handling.
- [x] Add repository ignore rules and Unity setup guidance.
- [ ] Confirm Unity LTS editor version and compatible URP package.
- [ ] Confirm Android Build Support, SDK/NDK and JDK versions.
- [ ] Establish a clean Unity project and reproducible build workflow.
- [ ] Add automated C# compile/build validation where the runner supports Unity.
Exit criteria: clean checkout opens in selected Unity editor without missing packages or project settings.

## Phase 1 — Playable foundation
- [ ] Create first gameplay scene and bootstrap scene.
- [ ] Create player prefab with CharacterController and camera target.
- [ ] Wire movement joystick, camera look pad and action buttons.
- [ ] Add safe-area-aware HUD canvas and EventSystem.
- [ ] Add player animation controller and movement blend tree.
- [x] Add persistent camera sensitivity setting and slider-binding source.
- [ ] Wire the sensitivity slider to the active camera rig in the Unity settings scene.
- [ ] Validate camera collision, smoothing and sensitivity on Android.
- [ ] Add ground, collision layers and simple test arena.
- [ ] Validate multitouch and pause/focus reset on Android.
Exit criteria: player can move, rotate camera, sprint and perform basic actions on a physical Android device.

## Phase 2 — Calder neighbourhood
- [ ] Greybox compact residential district with a clear route.
- [ ] Create original modular buildings, roads, props and landmarks.
- [ ] Establish night lighting, atmosphere, reflections and fog within performance limits.
- [ ] Add ambient city audio and spatial sound.
- [ ] Add navigation boundaries and collision checks.
- [ ] Optimise draw calls, textures, shadows and occlusion.
Exit criteria: navigable, visually coherent neighbourhood runs at target frame rate on a representative device.

## Phase 3 — Mission and interaction systems
- [ ] Mission state machine and objective progression.
- [ ] Checkpoints and local save data.
- [ ] Interactable interface and interaction detector.
- [ ] NPC conversation trigger and dialogue runner.
- [ ] Objective markers and waypoint guidance.
- [ ] Mission completion and result screen.
Exit criteria: Mission 01 can be completed from start to finish and progress survives restart.

## Phase 4 — Story and Supercell systems
- [ ] Opening cinematic and title sequence.
- [ ] Diamond's first meeting and dialogue.
- [ ] Signal investigation sequence.
- [ ] Introduce fictional Supercell phenomenon through evidence and character discovery.
- [ ] Add one carefully tuned starter ability and safe tutorial.
- [ ] Add ability cooldown/resource feedback and VFX.
- [ ] Establish story continuity and character motivations.
Exit criteria: first mission communicates the mystery and player understands the first ability without confusing the fictional phenomenon with real medical conditions.

## Phase 5 — Menus, accessibility and polish
- [x] Add offline audio routing foundation for music, ambience and one-shot SFX.
- [ ] Main menu, pause menu, settings and credits.
- [x] Add `AudioSettingsUI` source to bind music, effects and ambience sliders to `GameAudioManager`.
- [ ] Attach the component and assign sliders in the Unity settings scene.
- [ ] Validate master volume and channel-volume persistence on Android.
- [ ] Subtitle sizing and background options.
- [ ] Adjustable touch controls.
- [ ] Reduced camera shake and high-contrast prompts.
- [ ] Loading, save and error states.
- [ ] Performance profiling and device QA.
Exit criteria: complete first-playable experience with no blocking UX defects.

## Phase 6 — Android release candidate
- [ ] Build signed test APK/AAB using protected credentials.
- [ ] Test install, launch, suspend/resume and offline behaviour.
- [ ] Test low, mid and higher-tier Android devices.
- [ ] Verify frame rate, thermal behaviour, storage and memory.
- [ ] Resolve crashes and critical defects.
- [ ] Prepare release notes, privacy information and store assets.
Exit criteria: repeatable release build and documented device compatibility.

## Scope guardrails
- Do not build a huge open world before the vertical slice is complete.
- Do not add multiplayer, online accounts or monetisation to the first milestone.
- Do not claim features are complete until integrated and tested.
- Use original or properly licensed assets only.
- Keep credentials and signing keys out of Git.
- Record known limitations and test evidence with each milestone.

## Story foundation
The first playable story beat is Mission 01 — Find Diamond. The broader seven-part arc is recorded in Story_Bible.md. Character biographies, the exact origin and rules of the Supercell phenomenon, and later mission details remain creator decisions until confirmed; implementation should not silently invent definitive canon.
