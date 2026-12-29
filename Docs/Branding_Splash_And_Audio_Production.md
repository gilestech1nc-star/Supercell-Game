# SUPERCELL — Studio Splash and Audio Production

## Brand separation

- Game: **SUPERCELL**.
- Subtitle: **CALDER • 2038**.
- Tagline: **One discovery will connect two families.**
- Studio: **GILES TECH STUDIOS**, shown separately as the owner/organization behind the game.

The approved launch flow is the GILES TECH STUDIOS GT broadcast-tower mark with visible native text beneath it, fading out before the SUPERCELL main menu. The studio identity must never be merged into the game title.

## Godot launch implementation

The active Godot project uses `Game/scenes/intro.tscn` and `Game/scripts/intro.gd` for the studio bumper. The mark is loaded from `Assets/Art/Branding/GilesTechStudios_AppIcon.svg`; the visible words “GILES TECH STUDIOS” are rendered as a native Godot Label so the studio name does not depend on SVG font rendering. The intro fades in, holds, fades out and can be skipped with a touch or key press.

The main menu is `Game/scenes/main_menu.tscn` and `Game/scripts/main_menu.gd`. It displays SUPERCELL as the game title, with CALDER • 2038 and the family-discovery tagline. Its footer shows the separate studio mark and studio name.

## Android icon

The Android app name is **SUPERCELL**. The launcher icon uses the GT studio mark in `Assets/Art/Branding/GilesTechStudios_AppIcon.svg`, with additional safe padding to reduce mask cropping. The full logo artwork remains separate from the game title/wordmark. Verify the exported icon at real launcher sizes and on different Android icon masks. Adaptive foreground/background variants remain a release packaging task unless confirmed in the Android export preset.

## Audio policy

Use original music or audio with explicit commercial-use rights. Do not include commercial chart songs or unlicensed game/movie soundtracks. Until original or licensed audio assets are imported and played in the Godot project, the soundtrack is a production brief, not finished game audio.

## Device acceptance

- [ ] Studio mark is centred and not clipped.
- [ ] “GILES TECH STUDIOS” is clearly readable beneath the mark.
- [ ] Studio splash fades in and out and can be skipped.
- [ ] The splash transitions directly to the SUPERCELL main menu.
- [ ] The menu title, subtitle and tagline are readable.
- [ ] The launcher app name reads SUPERCELL.
- [ ] The GT icon stays inside Android's launcher safe zone.
- [ ] No studio text is baked into the SUPERCELL game title.
- [ ] Audio is only called complete after listening on a real Android device.
