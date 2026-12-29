# SUPERCELL adapted third-person controller

The state-machine architecture and movement-state design are adapted from Jeh3no's Godot Third Person Controller.

Source: https://github.com/Jeh3no/Godot-Third-Person-Controller
License: MIT (copyright notice retained in the adjacent LICENSE file).

The original demo character, bundled textures, demo audio, fonts and sample map are intentionally excluded. Their third-party provenance is separate from the controller code and is not required by SUPERCELL.

SUPERCELL uses its existing Emerson FBX and CharacterActionController, the Godot CharacterBody3D/SpringArm3D collision system, and the separately licensed Virtual Joystick CF addon. This adaptation is targeted at Godot 4.5.1 and must pass the repository's headless movement test and Android CI export before being considered accepted.
