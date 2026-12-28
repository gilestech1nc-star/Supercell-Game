# Player Movement and Animation Integration

## Runtime ownership

- `ThirdPersonPlayerController` owns CharacterController movement, gravity, jump velocity and facing direction.
- `PlayerAnimatorDriver` owns continuous Animator parameters: `MoveSpeed`, `IsGrounded` and `IsSprinting`. It also exposes `PlayJump()` and `PlayPulse()` for event-driven animation.
- `ThirdPersonCameraRig` owns touch orbit, collision-aware follow, sensitivity and optional reduced screen shake.
- The mobile input layer owns pointer tracking and publishes movement, sprint, jump and look state. Do not let UI widgets write directly to the Animator.

## Required player hierarchy

Create this hierarchy in the Unity Editor:

```text
PlayerRoot
├── CharacterController
├── ThirdPersonPlayerController
├── PlayerAnimatorDriver
└── VisualRoot
    └── CharacterModel
        └── Animator
```

Assign the same Animator to both player components if using explicit Inspector references. The player controller can discover a child Animator automatically, but explicit references are preferred for production scenes.

## Animator controller contract

Create an Animator Controller with these parameters:

| Name | Type | Purpose |
|---|---|---|
| MoveSpeed | Float | Blend idle, walk and run locomotion |
| IsGrounded | Bool | Grounded / airborne state |
| IsSprinting | Bool | Sprint locomotion selection |
| Jump | Trigger | Jump start |
| Pulse | Trigger | Ability action |

Use a locomotion blend tree driven by `MoveSpeed` and transitions that respect `IsGrounded`. Configure jump and pulse transitions with short, readable blends. Do not rely on animation root motion to move the player: the CharacterController remains authoritative.

## Inspector wiring

1. Add a CharacterController to PlayerRoot and size its capsule around the character.
2. Add ThirdPersonPlayerController and PlayerAnimatorDriver to PlayerRoot.
3. Assign the camera Transform to ThirdPersonPlayerController when the camera is not tagged MainCamera.
4. Assign the character Animator to both scripts.
5. Ensure the camera rig target is PlayerRoot (or a dedicated upper-body follow anchor).
6. Place the mobile joystick, look pad and action buttons under a Canvas with an EventSystem and the correct input module.
7. Keep the camera collision mask from including the player's own layer.

## First-pass tuning

These are starting points, not final device-validated values:

- Walk speed: 3.8
- Sprint speed: 5.8
- Rotation sharpness: 14
- Gravity: 22
- Jump height: 1.1
- Camera distance: 4.2
- Camera follow sharpness: 12

Tune against the actual character scale, animation cadence and target Android device. Avoid increasing movement speed to compensate for an incorrectly scaled character.

## Validation checklist

- [ ] Joystick movement is camera-relative and diagonal movement is clamped.
- [ ] Player rotates smoothly toward movement direction.
- [ ] Sprint only changes speed while movement input is active.
- [ ] Jump is consumed once and cannot retrigger while airborne.
- [ ] Landing returns to grounded locomotion without animation sticking.
- [ ] Camera orbit does not steal joystick or action-button touches.
- [ ] Camera collision prevents clipping through walls and does not collide with PlayerRoot.
- [ ] Animator parameter names and types exactly match the controller.
- [ ] No root-motion / CharacterController double movement.
- [ ] Verify idle, walk, sprint, jump and pulse on a physical Android device.

## Current limitation

The scripts provide runtime foundations only. The Animator Controller, animation clips, character model, hierarchy, serialized references and scene wiring must be created in Unity. This document is not evidence of a successful compile or playable build.
