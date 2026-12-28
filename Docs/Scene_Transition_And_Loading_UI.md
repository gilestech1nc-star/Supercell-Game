# Scene Transition and Loading UI

## Purpose

Use a persistent loading overlay for clean transitions between MainMenu and Calder_Prototype. The transition is optional: GameMenuController retains a direct SceneManager fallback when no transition controller exists.

## Runtime flow

1. MainMenu contains one SceneTransitionController on a root GameObject.
2. The controller becomes a persistent singleton with DontDestroyOnLoad.
3. GameMenuController calls LoadScene for New Game or Return to Main Menu.
4. A short overlay fade appears, then the scene loads asynchronously.
5. Progress is shown while Unity prepares the scene. Scene activation is allowed after preparation and the minimum display time.
6. The overlay fades away after the destination scene is active.

Repeated load requests are ignored while a transition is already running.

## Suggested loading overlay

Create a compact, premium branded overlay:
- Full-screen near-black background with a subtle blue/cyan energy gradient.
- Small Giles Tech / game mark in a restrained corner placement.
- Centre status label: PREPARING, then READY.
- Thin progress track with a restrained cyan fill.
- Optional one-line story hint, authored locally; do not show network or account messaging in this offline-first game.
- No fake percentage increments: display Unity's reported asynchronous progress.

## Unity hierarchy

```text
SceneTransitionRoot
└── LoadingCanvas (Screen Space - Overlay)
    └── LoadingGroup (CanvasGroup)
        ├── Background
        ├── BrandMark
        ├── StatusLabel (Text)
        └── ProgressSlider (Slider)
```

Add SceneTransitionController to SceneTransitionRoot. Assign LoadingGroup, ProgressSlider and StatusLabel. Set the Slider range to 0–1 and disable its handle interaction. Set LoadingGroup inactive in the scene; the controller controls visibility.

## Menu wiring

1. Add SceneTransitionRoot to MainMenu only.
2. Assign the controller to GameMenuController's optional Scene Transition field.
3. Confirm exact build scene names: MainMenu and Calder_Prototype.
4. Add both scenes to Build Profiles / Build Settings for the active Android profile.
5. Wire New Game to GameMenuController.StartNewGame and Return to Menu to ReturnToMainMenu.
6. Test direct fallback by leaving the optional reference empty and confirming scene changes still work.

## Failure and edge-case checks

- [ ] Empty scene names are rejected.
- [ ] Repeated taps do not start parallel loads.
- [ ] The loading overlay blocks accidental UI taps during transition.
- [ ] The overlay survives single-scene replacement and hides after activation.
- [ ] A missing loading UI does not prevent a scene load.
- [ ] A missing transition controller uses the direct SceneManager fallback.
- [ ] Returning to MainMenu restores normal time scale.
- [ ] Test app background/foreground during a load on Android.

## Scope and validation

This is a source-level transition foundation, not a substitute for creating the Canvas hierarchy and assigning Inspector references. The script and scene flow have not been compiled or Play Mode tested in Unity in this workflow.
