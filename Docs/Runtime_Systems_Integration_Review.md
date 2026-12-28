# Runtime Systems Integration Review

**Status:** Source-level review only. Unity Editor compilation and Play Mode validation are still required.

## Changes committed

### Graphics preference ownership
- `GameMenuController` and `MobileGraphicsSettings` now share the `supercell_quality` PlayerPrefs key.
- The value represents a Unity Quality Settings index, avoiding two competing preference formats.
- The preset component clamps saved indices against the quality levels actually configured in the project.
- Frame-rate policy remains in `MobileGraphicsSettings`: 30 FPS baseline, with an optional 60 FPS target for the High preset only when explicitly enabled in the Inspector.

### Mission restore semantics
- `MissionManager.MissionCompleted` now represents a fresh in-session completion only.
- A separate `ProgressRestored` event reports reset or loaded progress.
- `MissionCompletionPanel` checks the restored mission state and displays the panel when a saved mission is already complete, without replaying the fresh-completion event.
- Empty missions are not treated as complete.

## Unity Editor validation checklist

1. Configure at least three named quality levels in Project Settings > Quality, or update the serialized Low/Balanced/High indices to match the levels available.
2. Add `MobileGraphicsSettings` to the gameplay scene and configure its indices. Keep `allowHighFrameRateOnPowerfulDevices` disabled for the baseline mobile profile until device profiling justifies enabling it.
3. Add `GameMenuController` and wire menu, pause and settings panels. Confirm its quality selector writes the same `supercell_quality` preference.
4. Set Low, Balanced and High from the settings UI; restart the scene and confirm the selected Unity quality index is restored.
5. Complete a mission normally and confirm the completion panel appears once.
6. Save a completed mission, reload it, and confirm the panel reflects the restored state without firing a second fresh-completion event.
7. Reset a completed mission and confirm the completion panel hides.
8. Pause, resume, open settings from pause, close settings, and verify the previous pause state and time scale are restored correctly.
9. Test app focus loss and resume on a physical Android device; verify held touch actions do not remain stuck.
10. Check the Console for compile errors, missing Inspector references, and obsolete API warnings.

## Remaining limitations

- This repository still needs a Unity-generated project structure, actual scenes and prefabs, character/environment assets, animation clips, audio, and device builds.
- These changes have not been compiled or run in Unity in this environment.
- `FindObjectOfType` remains in several scene-wired components; check Unity 6.7 warnings and migrate to the supported replacement if required by the editor.
- The settings UI must be wired to one quality-control path in the Inspector; avoid adding duplicate listeners that call both preset and raw quality setters.
