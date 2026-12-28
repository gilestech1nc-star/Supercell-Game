# SUPERCELL — First Playable Vertical Slice Blueprint

## Goal

Deliver one polished 8–12 minute opening chapter that proves the core experience: cinematic introduction, responsive third-person movement, a believable Calder location, a character conversation, a discovery mechanic and a complete mission loop.

This is a production target, not a claim that the scene already exists.

## Required Unity scenes

### 1. MainMenu
- Full-screen Calder night skyline background.
- SUPERCELL title and Giles Tech — Creative Innovation credit.
- New Game, Settings, Credits and Quit.
- Slow ambient motion only; keep UI responsive and legible.
- One EventSystem and one menu controller.
- Main menu scene added to Build Settings.

### 2. Calder_Prototype
- One compact street block with a clear route from Emerson's apartment to Diamond.
- Player spawn, ground collision, environment collision and camera collision layers.
- Player root: CharacterController, ThirdPersonPlayerController, PlayerAnimatorDriver, PlayerInteraction, SupercellPulse and CheckpointSystem reference.
- Camera: Camera component and ThirdPersonCameraRig targeting the player.
- Canvas: safe-area root, joystick, look pad, jump, sprint, interact, pulse, mission HUD, ability charge HUD and dialogue panel.
- Scene-level systems: MissionManager, DialogueManager, CheckpointSystem and GameMenuController.
- One EventSystem; verify UI raycast order so look-pad touches do not block action buttons.

## Mission 01 sequence

| Beat | Player experience | System |
|---|---|---|
| Opening | Calder skyline and title | Cinematic camera / authored sequence |
| Start | Emerson leaves home | Mission objective: leave_home |
| Signal | Follow a subtle environmental clue | Objective: reach_signal |
| Meeting | Find Diamond and talk | InteractableTarget + DialogueSequence |
| Discovery | Scan the archive disturbance | SupercellPulse + reactive clue |
| Finish | Receive mission-complete presentation | MissionManager + completion panel |

## Recommended object hierarchy

```
Calder_Prototype
├── Systems
│   ├── MissionManager
│   ├── DialogueManager
│   ├── CheckpointSystem
│   └── GameMenuController
├── World
│   ├── Calder_Blockout
│   ├── Lighting
│   ├── Clue_ArchiveTerminal
│   └── Checkpoint_Street
├── Characters
│   ├── Player_Emerson
│   └── NPC_Diamond
├── CameraRig
│   └── Main Camera
└── UI
    ├── EventSystem
    └── GameplayCanvas
        ├── SafeArea
        ├── MissionHUD
        ├── AbilityHUD
        ├── InteractionPrompt
        ├── TouchControls
        ├── DialoguePanel
        └── PauseAndSettings
```

## Art and scene assembly order

1. Greybox the street with primitive geometry and correct collision.
2. Validate movement, camera orbit, touch multitouch and interaction distance.
3. Replace the greybox with modular original Calder building assets.
4. Add the player and Diamond models, rigs and animations.
5. Add lighting, baked environment illumination, post-processing only where affordable, and controlled atmosphere.
6. Add pulse particles, audio and clue reveal.
7. Polish UI spacing, safe areas, typography and transitions.
8. Profile and test on the lowest supported Android device.

## Acceptance criteria

- The player can complete the full mission without a keyboard or mouse.
- Movement and camera remain controllable during simultaneous joystick/look-pad use.
- UI controls remain reachable on tall and wide phone aspect ratios.
- Dialogue cannot be accidentally interrupted by interaction spam.
- Objective progress and checkpoint restore work after restarting the scene.
- Pulse reveals a clue once per target and cannot be spammed while cooling down.
- Mission completion appears exactly once in normal play.
- No missing references, console exceptions or unassigned scene dependencies.
- Performance is measured on a real device; target FPS is not treated as achieved until measured.

## Not included in the first slice

- Open-world streaming.
- Multiplayer or online accounts.
- In-game purchases, ads or monetisation.
- Large weapon/combat systems.
- Cloud saves.
- A live generative AI connection.

The opening slice should be excellent before the project expands.
