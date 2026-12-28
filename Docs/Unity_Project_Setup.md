# Unity project setup

## Locked project baseline

- Unity Editor: **Unity 6.7 LTS, revision 6000.6.12f1**.
- Render pipeline: Universal Render Pipeline (URP).
- Platform: Android only, landscape.
- Scripting: C#.
- Input: Unity EventSystem UI controls with the project-owned mobile input bridge.
- Rendering target: scalable quality tiers; 30 FPS baseline on supported mid-range devices, 60 FPS only on devices where profiling confirms it.

See `Docs/Engine_Version_Decision.md` for the version rationale and module checklist.

## Required editor modules

Install the matching Unity Editor revision and its Android Build Support, Android SDK & NDK Tools, and OpenJDK modules through Unity Hub.

## Required scene services

The first playable scene will need:
1. An EventSystem and a Canvas configured for landscape safe areas.
2. A left movement joystick wired to `VirtualJoystick`.
3. A transparent right-side look surface wired to `MobileLookPad`, behind the action buttons in the raycast order.
4. A player root with a CharacterController and `ThirdPersonPlayerController`.
5. A camera with `ThirdPersonCameraRig`, with its target assigned to a chest/head pivot.
6. A ground collider and a collision layer configured for camera obstruction.
7. MissionManager, DialogueManager, CheckpointSystem and GameMenuController scene services.
8. Dialogue UI, mission HUD, interaction prompt, ability charge HUD and mission-complete panel.

## Current input scripts

- `MobileInputState`: shared input state and one-shot action events.
- `VirtualJoystick`: left-side movement joystick.
- `MobileLookPad`: right-side drag camera control.
- `MobileActionButton`: press/hold action buttons.

The look pad should occupy the right gameplay region but must not block taps on action buttons. Put the action buttons above it in the Canvas hierarchy/raycast order, or use a dedicated raycast arrangement.

## Package and project files

Use Package Manager to install the URP version recommended for the selected Editor revision. Let Unity generate and resolve `Packages/manifest.json`, `Packages/packages-lock.json`, graphics settings and project settings. Commit those generated files after opening the project successfully. Do not fabricate GUID-linked scenes or package locks by hand.

## Validation checklist

- [ ] Open the project in Unity 6.7 LTS and resolve all compiler errors.
- [ ] Confirm multitouch: movement and camera look work simultaneously.
- [ ] Confirm action buttons remain clickable above the look surface.
- [ ] Confirm touch release and app focus loss cannot leave movement/sprint stuck.
- [ ] Confirm camera collision does not clip through walls.
- [ ] Confirm safe-area layout on 16:9 and taller Android screens.
- [ ] Confirm mission progress and checkpoint restore.
- [ ] Confirm 30 FPS baseline on a real supported Android device.
- [ ] Confirm Android build from a clean checkout.

## Secrets

Never commit Unity license credentials, Android signing keys, passwords, tokens or private environment files.
