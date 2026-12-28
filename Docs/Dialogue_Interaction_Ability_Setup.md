# Dialogue, Interaction and Supercell Pulse Setup

This document wires the first reusable gameplay interaction layer into a Unity scene. The scripts use built-in Unity components and the existing mobile input bridge; they do not require TextMeshPro or the new Input System.

## 1. Dialogue content

1. In the Project window choose **Create → SUPERCELL → Dialogue Sequence**.
2. Name the asset, for example `Dialogue_Diamond_FirstMeeting`.
3. Set its sequence ID and add dialogue lines in order.
4. Enter a short speaker label and the line text for each entry. Keep subtitles concise and readable on a phone.

Dialogue is authored as data, not hard-coded in the NPC script. The same sequence can be reused for alternate scenes or localization later.

## 2. Scene dialogue manager and UI

1. Create an empty scene object named `DialogueSystem`.
2. Add `DialogueManager`.
3. Create a Canvas panel for dialogue, with speaker, subtitle and counter Text components.
4. Add a CanvasGroup to the panel and add `DialogueUI` to a presenter object.
5. Assign the manager, CanvasGroup and Text references.
6. Add a Continue button and connect its OnClick event to `DialogueUI.ContinuePressed`.
7. Keep the dialogue panel above the gameplay HUD in Canvas sorting order. Use a safe-area layout and large subtitle text.

The manager publishes events and has no dependency on the visual design. The panel can later be restyled as a premium glass card without changing dialogue data or playback.

## 3. World interactions

1. Add `PlayerInteraction` to the player root.
2. Assign the gameplay camera. Set the interaction range to about 3 metres.
3. Put interactable colliders on a dedicated layer and configure Interaction Layers to match.
4. Add `InteractableTarget` to Diamond or an investigation object.
5. Assign a dialogue asset. For a mission objective, enter its exact objective ID and progress amount.
6. Ensure the existing mobile Interact button calls `MobileInputState.PressInteract()`.

For Mission 01, the objective ID for finding Diamond is `find_diamond`. Use a separate target for investigating the signal with objective ID `investigate_signal`.

## 4. Prompt UI

Subscribe a small HUD presenter to `PlayerInteraction.PromptChanged`. Show the supplied prompt while the boolean is true; hide it otherwise. Keep the prompt near the lower centre, above the action buttons, and do not obscure subtitles.

## 5. Supercell Pulse

1. Add `SupercellPulse` to the player root.
2. Ensure the existing Ability button calls `MobileInputState.PressAbility()`.
3. Add a receiver component to environmental objects that should react to the scan and implement `ISupercellReactive`.
4. Subscribe a VFX presenter to `PulseFired` and play a short cyan-white pulse effect.
5. Subscribe the HUD charge display to `ChargeChanged`.

The pulse is an exploration and discovery mechanic. It does not damage characters. Keep effects brief, readable and restrained for mobile performance.

## 6. Validation checklist

- Dialogue assets with no lines do not start.
- A second dialogue cannot interrupt an active sequence.
- Continue advances one line and hides the panel at the end.
- Interaction prompt appears only while a valid target is in range and in view.
- The Interact button starts the assigned dialogue or advances its configured mission objective.
- A one-shot target cannot be used repeatedly.
- Pulse cannot fire without enough charge or during cooldown.
- Environmental receivers respond once per pulse overlap.
- Losing application focus clears mobile input using the existing input reset component.
- Test touch controls and UI raycast order on a real Android device.

## Current implementation boundary

These are source foundations and setup instructions. They still need to be imported into a configured Unity project, wired in a scene, and compiled/tested in the Unity Editor. No playable Android build is implied by these commits.
