# SUPERCELL third-party licenses

This register records third-party code and assets actually added to the SUPERCELL Godot project. The entries below apply to the Stage A branch only. Every new dependency must be added here before it is accepted into the game.

## Stage A — controller and mobile input

| Name | Source link | License | What SUPERCELL uses | Attribution needed | Files added |
|---|---|---|---|---|---|
| Jeh3no Godot Third Person Controller | https://github.com/Jeh3no/Godot-Third-Person-Controller | MIT | Adapted finite-state-machine controller architecture and locomotion-state approach. Original demo character, demo map, bundled audio, fonts and textures are excluded. | MIT copyright and permission notice must be retained. | `Game/scripts/adapted_controller/LICENSE`; `Game/scripts/adapted_controller/README.md`; `Game/scripts/adapted_controller/state_machine_script.gd`; `Game/scripts/adapted_controller/state_script.gd`; `Game/scripts/adapted_controller/supercell_player_character.gd`; `Game/scripts/adapted_controller/idle_state_script.gd`; `Game/scripts/adapted_controller/walk_state_script.gd`; `Game/scripts/adapted_controller/run_state_script.gd`; `Game/scripts/adapted_controller/jump_state_script.gd`; `Game/scripts/adapted_controller/inair_state_script.gd`; `Game/scripts/adapted_controller/land_state_script.gd`. |
| Virtual Joystick CF 2.0.1 | https://github.com/CfStudiosDev/Virtual-Joystick-CF | MIT | Dynamic touch joystick with analog direction, deadzone and multi-touch ownership, connected to Emerson movement input. | Retain the MIT notice. The author's README says additional credit is appreciated but not legally required. | `addons/virtual_joystick_cf/LICENSE`; `addons/virtual_joystick_cf/plugin.cfg`; `addons/virtual_joystick_cf/virtual_joystick_cf.gd`; `addons/virtual_joystick_cf/virtual_joystick_cf_plugin.gd`; `addons/virtual_joystick_cf/virtual_joystick_cf_icon.svg`; `addons/virtual_joystick_cf/virtual_joystick_cf.tscn`; `addons/virtual_joystick_cf/direction_utils/direction_utils.gd`; `addons/virtual_joystick_cf/textures/base_texture.svg`; `addons/virtual_joystick_cf/textures/stick_texture.svg`. |

## Excluded or not yet approved

- Sarimoly controller: not included. Its license was not verified for this project.
- Kenney: no Kenney files added in Stage A. Any future pack must be sourced from the official kenney.nl page and its exact CC0 license verified.
- Quaternius Downtown City / Modular Streets: no files added in Stage A. Stage B remains locked pending the user's phone test and approval.
- Dialogue Manager, QuestSystem and minimap: not part of Stage A. Compatibility checks and integration are deferred to later approved work.
- No third-party character models, demo audio, fonts, sample maps or unrelated example projects have been imported.

## Compliance notes

1. Keep the MIT license files in the repository and include this register in the game credits/release notices.
2. A repository-level code license does not automatically license bundled models, textures, fonts, sounds or other third-party materials.
3. Do not add assets with unknown, non-commercial or unclear redistribution terms.
4. Record the exact source URL, license and file paths for every future third-party addition.
