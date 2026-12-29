# SUPERCELL character action framework

## Purpose
A shared animation-state layer for Emerson, Diamond and the wider character roster. It separates gameplay requests from the animation clip names exported by each character rig.

## Controller
`Game/scripts/character_action_controller.gd` exposes:
- `bind_character(character_root)` — discovers the rig's AnimationPlayer.
- `play_locomotion(state)` — idle, walk, run, jump, fall or land.
- `request_action(action)` — requests dodge, primary, secondary, ability, hit or victory clips when present.
- `has_action(action)` — lets character setup validate which clips a rig actually contains.
- `cancel_action()` — returns to the current locomotion state.

The controller uses animation-name aliases because imported FBX files may label equivalent clips differently. Missing clips are reported rather than silently inventing animations. The same controller can be attached to every character while each character supplies its own rig and animation library.

## Integration policy
1. Inspect each FBX rig and its actual animation list before assigning action mappings.
2. Retarget or author missing clips in the animation pipeline; do not substitute primitive meshes for characters.
3. Keep combat presentation fictional and non-graphic. Game actions are animation/state requests, not real-world weapon guidance.
4. Add mobile HUD buttons only after the rig/action inventory is confirmed.
5. Validate transitions, interruptions, cooldowns and Android frame pacing in an actual exported build.

## Current limitation
This is the reusable controller foundation. It does not claim that every imported character already contains every listed animation, and it is not yet wired into the live player scene. Rig inventory and integration are the next engineering steps.
