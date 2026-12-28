# Character Animation and Ability HUD

## Emerson Animator setup

Add an Animator to the character model and assign a controller containing these parameters:
- `MoveSpeed` — float, 0 idle to 1 full locomotion.
- `IsGrounded` — bool.
- `IsSprinting` — bool.
- `Jump` — trigger.
- `Pulse` — trigger.

Suggested first controller:
- Idle/walk/run blend tree driven by MoveSpeed.
- Sprint locomotion state driven by IsSprinting.
- Jump and landing states with transitions back to locomotion.
- Pulse anticipation/release/recovery animation.
- Dialogue idle and listening states can be added when the first NPC scene is assembled.

Add `PlayerAnimatorDriver` to the player root and assign the Animator. The script reads the shared mobile movement state and CharacterController grounded state. It does not create animation clips or an Animator Controller; those assets must be authored or licensed and imported.

## Ability charge HUD

1. Add a small charge bar and percentage Text to the gameplay Canvas.
2. Add a readiness label such as READY / RECHARGING.
3. Add `AbilityChargeHUD` to a HUD presenter.
4. Assign the player's SupercellPulse component and the UI references.
5. Keep the bar compact and readable; do not use colour alone to communicate readiness.

The charge event updates the numeric value when the ability is used or charge is restored. The readiness label polls the ability's cooldown state so it can update when cooldown expires.

## Animation polish rules

- Avoid full-body action animations that hide important movement feedback.
- Keep pulse anticipation short and clearly readable.
- Blend back into locomotion without snapping.
- Use root motion only after validating it with the CharacterController.
- Test animation readability at actual phone resolution and frame rate.


## Phase Dash movement integration review

Phase Dash now exposes a temporary horizontal dash velocity from ResonanceCombatController, and ThirdPersonPlayerController applies that velocity during its normal movement step. This keeps the player's CharacterController.Move call centralised instead of issuing a second movement call from the ability component in the same frame.

Unity validation still needs to confirm dash distance across frame rates, collision response near walls, interaction with slopes/steps, and animation timing. The dash remains a short fictional traversal ability; the player controller continues to own gravity and vertical movement.
