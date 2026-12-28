# Mission System Setup

The mission foundation is event-driven and intentionally separate from scene presentation.

## Components

- `MissionManager`: owns the ordered objective list and reports objective progress.
- `MissionObjective`: serializable objective data (stable ID, display title, required count, current count).
- `MissionObjectiveTrigger`: advances an objective when the Player-tagged character enters its trigger.
- `MissionHUD`: optional Unity UI presenter for mission title, current objective and completed/total count.

## First mission configuration

Add a `MissionManager` to the mission scene and create objectives in this order:

1. `leave_home` — Leave the apartment.
2. `reach_signal` — Follow the signal.
3. `find_diamond` — Find Diamond.
4. `investigate_signal` — Investigate the disturbance.

Use each exact ID on a corresponding `MissionObjectiveTrigger`. Assign the scene's MissionManager reference and ensure the player GameObject has the `Player` tag. Each trigger needs a Collider with **Is Trigger** enabled. A CharacterController can invoke trigger callbacks when it moves through trigger volumes.

## HUD wiring

Create a Canvas with three legacy Unity UI Text elements and an optional CanvasGroup. Add `MissionHUD` to a HUD object and assign the manager and text references. The HUD listens to mission events and updates without polling every frame. A TMP version can replace the legacy Text fields later if TextMeshPro is selected for the project.

## Validation

- Entering a trigger advances only its matching objective.
- Re-entering a completed trigger does not add progress again.
- Unknown IDs produce a warning and do not change mission state.
- Completing the final objective raises MissionCompleted once.
- Disabling the HUD unsubscribes from events.
- Confirm all trigger volumes are reachable and do not overlap in a way that skips the intended order.

This is a code foundation, not a configured Unity scene or tested Android build. Test the scripts in the selected Unity LTS editor before treating the mission as playable.
