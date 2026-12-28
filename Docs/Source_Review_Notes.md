# Source Review Notes — 28 December 2026

## Scope

A repository-level source review was performed against the current `main` branch. This was a text/source inspection only. It was not a Unity compilation, Play Mode test, Android build, or device test.

## Checks reviewed

- Input bridge namespace and the references from the player, interaction and ability systems.
- Supercell pulse API used by the ability HUD.
- Mission objective and mission manager types.
- Dialogue sequence and dialogue line data types.
- Interaction target and dialogue manager references.
- ECHO companion references to mission and dialogue systems.
- Checkpoint system references to player and mission services.
- Mobile graphics settings and menu controller Unity API usage.

## Findings

- `MobileInputState` is declared in `GilesTech.Supercell.Input`, matching the imports in the player and interaction scripts.
- `SupercellPulse` references the fully qualified input bridge type and exposes the charge and readiness properties used by `AbilityChargeHUD`.
- `MissionObjective` and `MissionManager` are both declared in `Supercell.Gameplay`.
- `DialogueLine` is declared inside `DialogueSequence.cs` in the `Supercell.Dialogue` namespace. It is not a separate source file; this is valid C#.
- `CheckpointSystem.cs` contains both `CheckpointSystem` and `CheckpointTrigger`; multiple types in one C# source file are valid.
- The code uses Unity APIs such as `FindObjectOfType`; depending on the exact Editor API surface, Unity may emit obsolete-API warnings. Replace these only after confirming the warning and the selected Editor's recommended replacement.
- `GameMenuController` and `MobileGraphicsSettings` currently persist quality selections under different PlayerPrefs keys. Scene wiring should choose one quality-settings owner or explicitly synchronize the two settings paths before release.
- Mission completion, load-from-save behaviour, pause/focus recovery, and checkpoint timing still require Play Mode testing.

## Required next validation

1. Open the project in the selected Unity Editor.
2. Wait for compilation and package import to finish.
3. Capture and resolve all Console errors.
4. Resolve warnings that affect supported Android APIs or runtime behaviour.
5. Wire the serialized references in the real scenes.
6. Run the first-mission acceptance checklist.
7. Build, install and test on a physical Android device.

## Status

No source file is certified as compiled or runtime-tested by this review. The repository still needs Unity-generated project settings, package manifests, scenes, prefabs, art/audio assets and a verified Android build.
