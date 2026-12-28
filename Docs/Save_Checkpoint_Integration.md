# Save and Checkpoint Integration

## Scope

The first save system is intentionally local and small: it stores one checkpoint transform and the current mission objective progress in PlayerPrefs. It does not provide cloud saves, encryption, multiple profiles or cross-device sync.

## Scene setup

1. Add `CheckpointSystem` to a scene-level object.
2. Assign the player root and MissionManager.
3. Add `ThirdPersonPlayerControllerRef` to the same player root as the CharacterController. (This marker is only needed when the player reference is not assigned in the Inspector.)
4. Create a checkpoint object with a trigger collider.
5. Add `CheckpointTrigger`, assign the CheckpointSystem and optional respawn point.
6. Confirm the player root uses the configured Player tag.

## Behaviour

- Entering a checkpoint trigger moves the player to its respawn transform and stores it.
- On scene start, the system restores the last stored position and rotation when one exists.
- Mission objective progress is stored by objective ID.
- Progress is restored only when the saved objective count matches the current mission setup. This prevents blindly applying an old save to a changed mission structure.
- ClearSave removes the checkpoint marker. A future save-slot UI can call this method.

## Important setup note

The first checkpoint trigger is a simple prototype. For final production, checkpoint activation should be explicit, show a brief HUD confirmation, and use a stable checkpoint ID so that multiple checkpoints can be supported without overwriting unrelated progress.

## Validation

- First launch with no save leaves the player at the scene spawn.
- Entering the checkpoint stores position and mission progress.
- Restarting the scene restores the checkpoint and objective progress.
- Changing the objective count invalidates the stored mission snapshot.
- Player collision remains enabled after restore.
- A checkpoint placed inside geometry is rejected during level design review.

This system is a local prototype foundation and must be tested in Unity on Android before release.
