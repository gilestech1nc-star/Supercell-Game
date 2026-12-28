# SUPERCELL
### A Giles Tech action-adventure project

> Working title. Before public commercial release, the name and branding must undergo trademark clearance because a major existing game publisher uses the name Supercell.

SUPERCELL is a planned Android-first, single-player cinematic action-adventure set in the fictional near-future city of Calder (2038).

## Current development status
This repository is the source of truth for the project. The first milestone is a polished, playable vertical slice—not a large unfinished open world.

**Engine direction:** Unity + C# + Universal Render Pipeline (URP). The exact Unity LTS version will be selected when the build environment is established.

**Target:** Android, landscape orientation, offline-first.
**Performance goals:** 30 FPS baseline on supported mid-range devices; 60 FPS target on capable devices.

## First playable milestone
- Branded main menu and settings
- Third-person playable protagonist
- Responsive touchscreen movement and action controls
- One polished Calder neighbourhood
- One NPC interaction and dialogue sequence
- One complete mission with objectives and checkpoint
- Pause menu and local save/load
- Android build pipeline and device testing

## Project structure
- `Docs/` — game design, narrative and UX specifications
- `Assets/Scripts/` — gameplay systems and UI scripts
- `Assets/Scenes/` — Unity scenes (to be created in the Unity project)
- `Assets/Prefabs/` — reusable game objects
- `Assets/Art/` — original or properly licensed art assets
- `Assets/Audio/` — original or properly licensed audio
- `ProjectSettings/` — Unity project settings (generated/maintained by Unity)

## Important story distinction
The fictional Supercell phenomenon is a separate science-fiction concept. Real sickle cell disease does not grant supernatural abilities, and the story must never imply that it does or that it can be cured by fictional powers.

## Development principles
1. Build and test one complete playable slice before expanding scope.
2. Prioritize readable controls, camera comfort, accessibility and performance.
3. Use original or properly licensed character, environment, animation and audio assets.
4. Never commit passwords, signing keys, API keys or Unity license credentials.
5. Document what is implemented versus what is still planned.

## Build status
No playable APK has been built yet. Unity editor installation/licensing and Android build automation remain setup tasks.
