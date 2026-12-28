# SUPERCELL Character Animation and Ability Performance — Free Pipeline

## What "training the characters" means here

For this game, characters do not need a paid AI training subscription to perform authored actions. We create or obtain properly licensed animation clips, retarget them to our character rigs, and connect them to Animator states and gameplay events. The game runtime selects the correct animation based on player input and game state.

The intended performance is fictional, stylised science-fiction action. We do not need real-world fighting instruction, tactical training or realistic combat tutorials.

## Free tools

- **Blender** — create character meshes, rigs, keyframe animation, polish poses and export FBX. https://www.blender.org/
- **Mixamo** — optional browser-based auto-rigging and animation library. Check the current licence and usage terms for every downloaded asset before shipping; do not assume all uses are permitted. https://www.mixamo.com/
- **Cascadeur** — optional free tier for assisted character animation; verify current plan limits and licence before use. https://cascadeur.com/
- **Unity Animator** — blend locomotion and play authored ability/interaction clips at runtime.

No paid mocap suit, motion-capture subscription or generative video service is required.

## Animation set

### Emerson
- Idle: relaxed, alert, signal-aware.
- Locomotion: walk, jog, sprint, start, stop, turn, strafe.
- Traversal: jump start, airborne, land, short ledge step.
- Interaction: inspect clue, use object, speak, react.
- Resonance Burst: anticipation, energy gather, controlled release, recovery.
- Energy Shield: brief activation pose, sustained guarded idle, fade-out.
- Phase Dash: compact anticipation, quick stylised displacement, recovery.
- Stagger/recovery: brief readable response, no graphic injury.
- Supercell Surge: signature transformation pose and energy aura.

### Diamond and other story characters
- Idle variations, walk, run, turn, conversation gestures, emotional reactions, inspect/point, and scene-specific authored actions.
- Each character gets a distinct silhouette, posture and timing rather than copying Emerson's animation set.

### Fictional sentinels
- Hover/idle loop, scan, alert, resonance-hit reaction, disabled/fade state.
- Keep encounters readable and non-graphic.

## Animation production workflow

1. Finalise a consistent character scale and skeleton in Blender.
2. Build a clean humanoid rig; apply transforms and use a consistent forward axis.
3. Animate a small, high-quality core set before adding variants.
4. Export FBX with mesh/armature and only the required clips; use consistent naming.
5. Import into Unity, configure Avatar as Humanoid where the skeleton is compatible, and verify bone mapping.
6. Create Animator states and transitions with parameters documented in `Docs/Character_Production_Spec.md`.
7. Trigger action states from gameplay events, not from animation-only button scripts.
8. Add animation events only for visual timing or sound cues; gameplay state must remain authoritative in code.
9. Profile on Android and use sensible clip compression and avatar reuse.

## Animator parameter contract

Existing locomotion contract:
- `MoveSpeed` (float)
- `IsGrounded` (bool)
- `IsSprinting` (bool)
- `Jump` (trigger)
- `Pulse` (trigger)

New optional action triggers:
- `ResonanceBurst`
- `EnergyShield`
- `PhaseDash`

If a character rig does not contain these parameters, gameplay should still function; Unity may log missing-parameter warnings, so add the parameters when the final Animator Controller is created.

## Quality gates

- No foot sliding in idle/walk/run transitions.
- No sudden root-motion displacement unless intentionally authored and tested.
- Ability effects line up with animation timing.
- Touch controls remain responsive while the animation plays.
- Character silhouettes remain readable against dark environments.
- No clip is considered final until tested on the actual rig and Android device.
- Third-party animations have their source, licence and attribution recorded in the asset register.

## Current boundary

This is a free production workflow and animation specification. The repository does not yet contain final character meshes, rigs, or finished animation clips. Those assets must be authored in Blender or sourced under a verified licence and then imported and tested in Unity.
