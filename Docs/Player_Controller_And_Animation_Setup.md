# Player Controller and Animation Setup

## Player hierarchy

Recommended hierarchy:

```text
PlayerRoot
├── CharacterController
├── ThirdPersonPlayerController
├── PlayerAnimatorDriver
├── PlayerInteraction
├── SupercellPulse
└── VisualRoot
    └── CharacterModel
        └── Animator
```

Keep the CharacterController on PlayerRoot. The visual model can be offset vertically inside VisualRoot so the capsule aligns with the character's feet. Assign PlayerInteraction.playerRoot to PlayerRoot.

## CharacterController starting point

Use these as blockout values, then tune against the imported character:
- Height: approximately 1.8
- Radius: approximately 0.32
- Center: approximately (0, 0.9, 0)
- Slope Limit: 45 degrees
- Step Offset: 0.3
- Skin Width: approximately 0.08

Do not treat these as final values for every character model. Validate capsule fit and stair movement.

## Animator parameters

Create these parameters with exact spelling:
- Float: `MoveSpeed`
- Bool: `IsGrounded`
- Bool: `IsSprinting`
- Trigger: `Jump`
- Trigger: `Pulse`

PlayerAnimatorDriver reads the mobile movement state and CharacterController grounding state. ThirdPersonPlayerController also fires the Jump trigger when a jump begins. SupercellPulse fires Pulse when an ability pulse is accepted.

## Suggested locomotion states

- Idle
- Walk blend tree
- Run blend tree
- Jump start
- Falling
- Landing
- Pulse action overlay or upper-body layer

Use a 1D locomotion blend tree driven by MoveSpeed. Suggested blend thresholds: 0.0 idle, 0.35 walk, 1.0 run. Configure sprint transitions using IsSprinting only if the imported animation set needs separate walk/run behaviour.

## Camera

1. Place ThirdPersonCameraRig on the gameplay camera.
2. Assign the player root as target.
3. Keep the camera collision mask from including the Player layer.
4. Keep environment collision on, but exclude trigger-only layers.
5. Tune targetOffset and distance after testing in the actual apartment and street geometry.
6. Set lookSensitivity using the settings UI and verify touch look on a phone.

## Mobile controls

- Left joystick: movement.
- Right look pad: camera orbit.
- Sprint: hold.
- Jump: tap.
- Ability: tap pulse.
- Interact: tap when a valid target prompt is visible.

Keep buttons away from Android system gesture edges and reserve safe areas for devices with cut-outs.

## Validation

- [ ] Character capsule aligns with the visible model.
- [ ] Walk and sprint transitions do not flicker.
- [ ] Jump trigger plays once per jump.
- [ ] Landing returns to locomotion.
- [ ] Pulse animation plays only when charge and cooldown permit.
- [ ] Camera does not collide with the player capsule.
- [ ] Camera does not clip through walls or ceilings.
- [ ] Touch controls work simultaneously without pointer conflicts.
- [ ] The player can navigate stairs, slopes and doorways.
- [ ] The same scene is readable on 16:9 and taller phone aspect ratios.

## Current boundary

The controller and animation-driver scripts exist. This guide defines the Unity hierarchy and Animator setup. Character model, animation clips, controller asset and scene wiring remain to be authored and validated in Unity.
