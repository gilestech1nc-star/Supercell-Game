# SUPERCELL Main Menu Production

## Generate the scene

In Unity Editor, run Tools → SUPERCELL → Build Main Menu. The builder creates Assets/Scenes/MainMenu.unity and a generated dark navy-to-blue background texture.

The scene includes:
- SUPERCELL title and short story tagline.
- New Game, Continue, Settings and Quit Game buttons. Continue is disabled until the local checkpoint slot has a saved checkpoint.
- Master volume slider and subtitles toggle.
- Safe-area-aware layout for landscape Android displays.
- A restrained Giles Tech studio credit, visually separate from the game title.

New Game targets Calder_Vertical_Slice. The settings panel persists master volume and subtitle preference through the existing GameMenuController. Continue checks the same slot key used by CheckpointSystem and loads the gameplay scene when a checkpoint exists.

## Build profile

Add MainMenu and Calder_Vertical_Slice to the Unity Build Profile / Scenes In Build. Set MainMenu as the first scene. Verify scene names and order exactly.

## Visual direction

The generated background is a temporary atmospheric gradient, not final environment artwork. Replace it with an original, properly licensed Calder environment render or an in-engine menu camera shot during art production. The title and controls are deliberately restrained. Avoid generic AI-art imagery, excessive bloom, floating HUD clutter and decorative fake technical text.

## Acceptance checks

- Test New Game, Settings, Back, Quit and volume/subtitle persistence.
- Verify layout at 16:9, 20:9 and a smaller landscape viewport.
- Verify safe-area margins and readable touch targets on Android.
- Verify menu does not start gameplay movement input.
- Verify return-to-menu works from gameplay.
- Confirm there are no duplicate EventSystem or AudioListener warnings.
- Check accessibility and readable contrast.

## Current boundary

The editor builder and generated scene source have been committed but have not yet been run in Unity. The scene, UI references, Android build profile, approved Giles Tech logo asset and final Calder background still require Unity Editor creation/validation and art integration.