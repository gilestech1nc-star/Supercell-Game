# SUPERCELL
### A Giles Tech action-adventure project

> Working title. Before public commercial release, the name and branding must undergo trademark clearance because a major existing game publisher uses the name Supercell.

SUPERCELL is an Android-first, single-player cinematic action-adventure set in the fictional near-future city of Calder (2038).

## Creative direction
- Grounded near-future African urban science fiction.
- Character-led mystery about trust, family, responsibility and power.
- Premium cinematic presentation, clear mobile controls and restrained energy effects.
- Emerson is the playable protagonist; Diamond is a central ally.
- ECHO is a fictional in-world archive AI companion with authored offline dialogue.
- The fictional Supercell phenomenon is separate from real sickle cell disease. Real sickle cell disease does not grant supernatural abilities and is not cured by fictional powers.

## Technical direction
- Engine: Unity + C# + Universal Render Pipeline (URP).
- Platform: Android, landscape orientation, offline-first.
- Performance goal: 30 FPS baseline on supported mid-range devices; 60 FPS on capable devices after profiling.
- Exact Unity LTS version and Android build environment remain to be selected and validated.

## Repository structure
- `Docs/` — design, story, art, UX and integration specifications.
- `Assets/Scripts/Input/` — mobile joystick, look pad and action input.
- `Assets/Scripts/Player/` — third-person movement and camera foundations.
- `Assets/Scripts/Missions/` — objective progression.
- `Assets/Scripts/Dialogue/` — dialogue data, playback and UI presenter.
- `Assets/Scripts/Interaction/` — NPC and world-object interaction.
- `Assets/Scripts/Abilities/` — non-combat Supercell pulse foundation.
- `Assets/Scripts/Companion/` — ECHO authored hint system.
- `Assets/Scripts/UI/` — mission HUD, interaction prompt, safe-area and menu foundations.
- `Assets/Scenes/`, `Assets/Prefabs/`, `Assets/Art/`, `Assets/Audio/` — planned Unity content folders.

## Implemented source foundations
- Mobile movement, look, jump, sprint, interact and ability input bridge.
- Third-person player controller and camera rig.
- Mission objective and trigger progression.
- Dialogue sequence assets, runtime manager and UI presenter.
- Interaction targeting and prompt presenter.
- ECHO companion hint routing.
- Supercell pulse charge/cooldown and environmental receiver interface.
- Main menu/pause/settings controller and mobile safe-area helper.
- Mobile graphics preset foundation.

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
The scripts and documents are committed source foundations, not a finished game. Unity scenes, prefabs, original 3D characters, environments, animation clips, audio, scene wiring, compilation and Android builds still need to be produced and validated. No playable APK is currently verified.

## Development principles
1. Finish and test one polished vertical slice before expanding into a large open world.
2. Prioritize readable controls, camera comfort, accessibility and measured performance.
3. Use original or properly licensed art, animation, audio and fonts.
4. Never commit passwords, signing keys, API keys or Unity license credentials.
5. Document the difference between implemented, planned and tested work.
