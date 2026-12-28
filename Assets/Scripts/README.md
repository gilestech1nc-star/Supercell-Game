# Unity Scripts

This folder contains the Unity C# runtime foundations for the project.

Runtime modules:
- Audio: offline music, ambience and one-shot SFX routing
- Core: game bootstrap, scene flow and service ownership
- Player: third-person movement, camera and ability state
- Input: mobile input abstraction and virtual controls with multi-touch pointer ownership
- UI: main menu, HUD, pause, settings, audio channel sliders, camera sensitivity and reduced screen-shake controls
- Gameplay: mission objectives, checkpoints and interactions
- Dialogue: conversation data and presentation
- Save: versioned local save data

Scripts are developed in small, testable units. Scene and prefab wiring must be completed and validated in the Unity Editor.