# Unity project setup

## Project baseline

- Engine: Unity LTS with Universal Render Pipeline (URP).
- Platform: Android only, landscape.
- Scripting: C#.
- Input: Unity EventSystem UI controls with a project-owned mobile input bridge.
- Rendering target: scalable quality tiers; target 30 FPS on supported mid-range devices, with 60 FPS on capable devices.

## Version selection gate

Do not add a guessed Unity editor version or package lock. Select and record the exact Unity LTS editor version only after confirming the available build runner/editor image and Android Build Support modules. The editor version, URP package, Input System choice and Android Gradle toolchain must be compatible as a set.

## Required scene services

The first playable scene will need:
1. An EventSystem and a Canvas configured for landscape safe areas.
2. A left movement joystick wired to `VirtualJoystick`.
3. A transparent right-side look surface wired to `MobileLookPad`, behind the action buttons in the raycast order.
4. A player root with a CharacterController and `ThirdPersonPlayerController`.
5. A camera with `ThirdPersonCameraRig`, with its target assigned to a chest/head pivot.
6. A ground collider and a collision layer configured for camera obstruction.

## Current input scripts

- `MobileInputState`: shared input state and one-shot action events.
- `VirtualJoystick`: left-side movement joystick.
- `MobileLookPad`: right-side drag camera control.
- `MobileActionButton`: press/hold action buttons.

The look pad should occupy the right gameplay region but must not block taps on action buttons. Put the action buttons above it in the Canvas hierarchy/raycast order, or use a dedicated raycast arrangement.

## Validation checklist

- [ ] Confirm multitouch: movement and camera look work simultaneously.
- [ ] Confirm action buttons remain clickable above the look surface.
- [ ] Confirm touch release and app focus loss cannot leave movement/sprint stuck.
- [ ] Confirm camera collision does not clip through walls.
- [ ] Confirm safe-area layout on 16:9 and taller Android screens.
- [ ] Confirm 30 FPS baseline on a real mid-range Android device.
- [ ] Confirm Android build from a clean checkout.

## Secrets

Never commit Unity license credentials, Android signing keys, passwords, tokens or private environment files. Use repository/CI secrets for build credentials.
