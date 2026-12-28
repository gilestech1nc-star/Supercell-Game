# Menu and HUD Integration

## Main menu scene

Create a scene named `MainMenu` and add a Canvas with:
- SUPERCELL title and Giles Tech studio credit.
- New Game, Settings and Quit buttons.
- A cinematic Calder background image or scene render.
- A restrained dark glass panel, readable high-contrast labels and subtle cyan focus states.

Add `GameMenuController` to a scene-level object. Assign the main menu, pause and settings panels. Set the gameplay scene name to the exact name of the first playable scene. Wire buttons to `StartNewGame`, `OpenSettings`, `CloseSettings` and `QuitGame`.

## Pause menu

In the gameplay scene, add the same controller and assign the pause/settings panels. Wire the pause button to `TogglePause`; Resume calls `ResumeGame`; Settings calls `OpenSettings`; Return to Main Menu calls `ReturnToMainMenu`.

The pause controller stores the previous time scale before pausing and restores it when resumed. Avoid placing the same controller twice in one scene.

## Settings

Optional controls:
- Master volume Slider: assign to Master Volume Slider.
- Subtitles Toggle: assign to Subtitles Toggle.
- Quality buttons: call `SetQualityLevel` with a configured quality index.

Configure the Unity Quality settings list deliberately and make sure the indices correspond to the Low, Balanced and High presets used by the graphics settings component. Do not assume the default project quality list matches these labels.

## Safe area

Add `SafeAreaFitter` to the root RectTransform of the gameplay HUD and menu content that must avoid display cutouts. Keep full-screen background art outside the safe-area object so it can extend edge-to-edge.

## Interaction prompt

Add `InteractionPromptHUD` to a HUD presenter. Assign the PlayerInteraction component, CanvasGroup and prompt Text. Place the prompt above the lower action controls and ensure it remains visible without covering subtitles.

## Build and scene checks

- Add `MainMenu` and the gameplay scene to Build Settings / Build Profiles.
- Match scene names exactly, including capitalization.
- Test menu and pause behaviour in Editor and on Android.
- Verify all buttons have EventSystem access and are not blocked by transparent UI graphics.
- Verify settings persist after a full app restart.
- Verify pausing does not leave the game at timeScale 0 after returning to the menu or destroying the scene.

## Current boundary

These scripts are scene-wiring foundations. They do not create the Canvas, art, scene assets or animations automatically. Unity import, scene wiring, compilation and Android device validation remain required.
