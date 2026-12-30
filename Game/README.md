# SUPERCELL — Main Game Project

SUPERCELL is the main Godot game project for the Calder 2038 story. This branch is the active Godot implementation; the original Unity project remains preserved on `main`.

## Project entry points

- `project.godot` — main project configuration.
- `Game/scenes/main.tscn` — current Calder game scene.
- `Game/scripts/main.gd` — third-person player, camera, environment and opening-scene orchestration.
- `Game/scripts/character_catalog.gd` — central runtime catalogue for the complete nine-character roster.
- `GameData/character_roster.json` — stable character IDs, names, roles and source model paths.
- `Assets/ThirdParty/Characters/GameReady/` — original character FBX source assets.
- `Assets/ThirdParty/Environment/StreetProps/` — original Calder street-prop source assets.

## Main character roster

Emerson is the playable protagonist. Diamond is present in the opening Calder scene. Lawrencia, Mary-Ann, Tony, Patrick, Patrice, Hubert and Harrison are registered in the shared character catalogue for their story appearances.

## Production direction

The game is being developed as the complete SUPERCELL title, not as a disposable prototype. Features are added to the main project and retained as production work. Development APKs are internal test packages only; they are not a declaration that the full game is complete.

The current work is the foundation for the opening Calder chapter. The full game still requires authored story missions, interiors, district environments, character animation/acting, dialogue and choice systems, ability progression, audio, menus, save data, optimisation and device testing.

## Android build

GitHub Actions workflow: `.github/workflows/supercell-android.yml`

The workflow checks all nine original character FBX files, imports and validates the Godot project, runs the main scene headlessly, and exports an ARM64 Android development APK. An exported APK is considered successful only after the export and artifact-upload steps pass.

## M3 movement and camera validation

The live Calder scene reuses the imported Emerson character and CharacterActionController. Run the M3 smoke test after Godot resource import:

`godot --headless --path . --script res://Game/tests/emerson_movement_smoke.gd`

It checks imported locomotion, jump/fall/land transitions, right-mouse camera orbit, SpringArm collision protection, and the timed dodge action/cooldown.
