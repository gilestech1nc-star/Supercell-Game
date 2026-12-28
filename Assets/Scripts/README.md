# Unity Scripts

This folder contains the Unity C# runtime foundations for the project.

Runtime modules:
- Audio: offline music, ambience and one-shot SFX routing
- Core: persistent asynchronous scene transitions and loading overlay
- Player: third-person movement, camera and ability state
- Input: mobile input abstraction and virtual controls with multi-touch pointer ownership
- UI: main menu, HUD, pause, settings, audio channel sliders, camera sensitivity and reduced screen-shake controls; menu scene changes can use the Core transition controller
- Gameplay: mission objectives, checkpoints and interactions
- Dialogue: conversation data and presentation
- Save: versioned local save data

Scripts are developed in small, testable units. Scene and prefab wiring must be completed and validated in the Unity Editor.

## Characters and world

- `Characters/CharacterRelationship.cs`: offline trust state for named story characters.
- `World/WorldAtmosphereController.cs`: scene-level clear, overcast and light-rain atmosphere presets.
- `Interaction/InteractableTarget.cs`: optional relationship trust effect after a successful interaction.


## Interaction hardening

- `Interaction/PlayerInteraction.cs` uses a reusable non-allocating raycast buffer, skips colliders under the assigned player root and selects the nearest valid interactable.
- Assign `playerRoot` explicitly in the Inspector. See `Docs/Opening_Mission_Dialogue_And_Interaction.md` for complete setup and validation.


## Mission progression

MissionManager accepts progress only for the current incomplete objective, preserving the configured objective order. See `Docs/Opening_Mission_Dialogue_And_Interaction.md` for setup and validation.


## Editor automation

Editor-only generation and validation tools are under `Assets/Editor`:
- `CalderVerticalSliceBuilder.cs` generates the first primitive greybox scene and connects core gameplay systems.
- `CalderSceneValidator.cs` checks the generated scene's core components and references.

See `Docs/Unity_Editor_First_Playable_Run.md` for the required Unity project setup and test sequence.


- `UI/InteractionPromptUI.cs`: displays and hides the current camera-targeted interaction prompt using PlayerInteraction.PromptChanged.


- `Abilities/SupercellChargePickup.cs`: one-use world pickup that restores pulse charge when a player enters while below maximum charge.
- The generated HUD now wires `AbilityChargeHUD` and `MissionCompletionPanel`; see the Editor first-playable run guide.


- `UI/DialogueContinueButton.cs` and `UI/MissionCompletionContinueButton.cs`: register and remove button listeners during runtime enable/disable, avoiding reliance on non-persistent Editor-time UnityEvent listeners.


- `UI/GameMenuActionButton.cs`: runtime binding for pause toggle, resume and current-scene restart actions.
- `GameMenuController.RestartCurrentScene()` safely resumes time before reloading the active scene.


- `Abilities/SupercellPulseReactiveProp.cs`: stylised pulse-reactive environment prop using emission and a brief scale envelope without per-instance material creation.
- The Calder scene builder creates a District 07 gateway, raised transit beam, street lights and three reactive signal pylons.


- `Abilities/DestructibleEnvironmentProp.cs`: two-state pulse-reactive environment prop with configurable pulse threshold and optional damaged visual. See `Docs/Environmental_Destruction_And_Reactive_Props.md`.

