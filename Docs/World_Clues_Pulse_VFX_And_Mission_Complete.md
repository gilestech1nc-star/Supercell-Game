# World Clues, Pulse VFX and Mission Completion

## Environmental clue objects

1. Add a collider to the clue object and set it to a layer included by the player's SupercellPulse receiver mask.
2. Add `SupercellReactiveObject`.
3. Assign the renderers that should become visible when scanned. For a hidden clue, disable those renderers in the initial scene state.
4. Optionally assign a marker object and a short reveal audio cue.
5. Keep the object readable after the pulse; avoid a bright effect that hides the clue itself.

The component reveals renderers and an optional marker when the pulse reaches the object's collider. It is a simple first-slice mechanic, not a full puzzle system.

## Pulse visual effects

1. Create a ParticleSystem with a brief ring/energy burst.
2. Keep the emission short and the particle count modest.
3. Add `SupercellPulseVFX` beside `SupercellPulse`.
4. Assign the particle system and optional effect origin.
5. Tune the effect on a real Android device; reduce transparency and particle count if frame time or overdraw rises.

The pulse effect should be a clear cyan-white signal, not a screen-filling explosion. Do not use the VFX as a damage effect.

## Mission completion panel

1. Create a hidden Canvas panel with a title, short result text and Continue button.
2. Add `MissionCompletionPanel` to a UI presenter.
3. Assign the MissionManager, panel and Text components.
4. Wire the button to `ContinuePressed`.
5. Confirm that all mission objectives have unique IDs and that the final objective completes only once.

The current panel only presents completion. A later production pass can add rewards, replay, save confirmation and transition to the next chapter.

## Suggested Mission 01 objective IDs

- `leave_home` — Leave apartment.
- `reach_signal` — Follow signal.
- `find_diamond` — Find Diamond.
- `investigate_signal` — Investigate disturbance.

Keep these IDs identical in MissionObjective assets, InteractableTarget components and checkpoint save data.
