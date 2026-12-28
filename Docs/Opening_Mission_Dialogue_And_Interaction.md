# Opening Mission Dialogue and Interaction Plan

## Purpose

This guide turns the existing dialogue, interaction and mission scripts into a coherent first playable story flow. Dialogue assets and scene objects must be authored in Unity; this document does not pretend those assets already exist.

## Required scene services

Create one scene-level object for each:
- DialogueManager
- MissionManager
- CheckpointSystem
- GameAudioManager or the existing persistent audio service
- SceneTransitionController where scene loading is needed

Ensure there is only one active DialogueManager per scene. Assign references explicitly in the Inspector where possible.

## Mission 01 — Find Diamond

Create the mission objectives in this exact order:

| ID | Player-facing objective | Completion event |
|---|---|---|
| leave_home | Leave the apartment | Player enters the apartment exit trigger |
| reach_signal | Follow the signal | Player reaches the street signal marker |
| find_diamond | Find Diamond | Player successfully interacts with Diamond |
| investigate_signal | Investigate the disturbance | Player interacts with the reactive signal clue |

The IDs must exactly match MissionObjectiveTrigger and InteractableTarget fields. Avoid spaces and do not rename IDs after progress has been saved without a migration.

## Suggested opening dialogue

Create a DialogueSequence asset with ID `emerson_diamond_first_meeting`.

Suggested authored lines:
1. DIAMOND — "You came. I wasn't sure you would."
2. EMERSON — "Your message said you found something about our families."
3. DIAMOND — "I did. And the records don't match what we were told."
4. EMERSON — "Then show me."
5. DIAMOND — "Look at the mark on the wall. It appeared after the signal."

Keep each line short enough for mobile subtitles. These lines are proposed story content and can be revised.

## Interaction setup

1. Add InteractableTarget to Diamond's root object.
2. Assign the opening DialogueSequence.
3. Set the prompt to TALK TO DIAMOND.
4. Optionally assign Diamond's CharacterRelationship and a small positive trust change.
5. Set oneShot true for the first meeting.
6. Add PlayerInteraction to the player and assign the gameplay camera.
7. Assign PlayerInteraction.playerRoot to the actual player root. This is important when the camera or interaction component is nested.
8. Set interactionLayers to include NPC and clue layers, and exclude irrelevant environment layers where practical.

PlayerInteraction now uses a reusable non-allocating raycast buffer and skips colliders under playerRoot. It chooses the nearest valid interactable hit. If the buffer fills, increase its size and profile the scene.

## Objective completion

Use MissionObjectiveTrigger for spatial goals such as leaving the apartment and reaching the signal marker. Use InteractableTarget objective fields for interaction goals. MissionManager now enforces the authored linear order: an early trigger for a later objective is ignored until the current objective is complete.

Do not configure the same objective ID on both a trigger and an interaction unless double progress is intentional.

## ECHO hint authoring

ECHO should guide rather than solve the mission:
- For `leave_home`: "The message is still open. Diamond's location marker is the only useful lead."
- For `reach_signal`: "The interference is stronger outside. Follow the flicker, not the streetlights."
- For `find_diamond`: "Diamond said to meet near the old transit shelter."
- For `investigate_signal`: "The mark is reacting to the pulse. Try scanning it."

Create one DialogueSequence asset per hint and add it to EchoCompanion's hint list with the matching objective ID. These are optional hint lines, not generated AI dialogue.

## Checkpoint placement

Place the first checkpoint after the apartment exit and another after the first Diamond meeting. Avoid placing checkpoints inside active trigger volumes. Verify that player position and mission progress restore together.

## Test cases

- [ ] The player collider never blocks interaction with a target in front of the camera.
- [ ] A non-interactable wall prevents interaction with an object behind it.
- [ ] The nearest valid target wins when multiple targets overlap the ray.
- [ ] Prompt appears and clears as the camera aim changes.
- [ ] Interact does nothing while dialogue is already playing.
- [ ] A one-shot target cannot apply its objective or trust effect twice.
- [ ] Mission objective IDs match exactly.
- [ ] Triggering a later objective early does not skip the current objective.
- [ ] ECHO gives the hint for the current objective only.
- [ ] Checkpoint reload restores expected mission progress.
- [ ] The complete mission remains possible after app restart.

## Known validation boundary

The interaction raycast hardening is committed in source. The scene hierarchy, dialogue assets, objective assignments, trigger colliders and all Play Mode tests still need to be created or run in Unity Editor.


## Active objective gating

InteractableTarget now supports `requireObjectiveActive`. When enabled, the target remains unavailable until its configured objective becomes the current mission objective. The generated Calder scene enables this for Diamond and the revealed signal clue so one-shot interactions cannot be consumed out of order.
