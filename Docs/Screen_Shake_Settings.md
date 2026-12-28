# Screen Shake Comfort Setting

## Runtime behaviour

- Reduced screen shake is enabled by default.
- The preference is stored locally under `supercell_reduced_screen_shake`.
- Camera impulses are ignored while reduced shake is enabled.
- When disabled, impulses are clamped to a short duration (0.05–0.8 seconds) and the configured maximum offset.
- Re-enabling reduced shake immediately cancels any active impulse.

## Unity scene wiring

1. Add a Toggle to the Settings accessibility section.
2. Add `ScreenShakeSettingsUI` to a scene object that remains active while the settings panel is open.
3. Assign the Toggle to `Reduced Shake Toggle`.
4. Assign the scene's `ThirdPersonCameraRig` to `Camera Rig`; runtime lookup is a fallback, not a substitute for clear scene wiring.
5. Set the Toggle label to **Reduce screen shake** and ensure the checked state means reduced shake is enabled.
6. Test changing the setting, leaving the menu, restarting the app and returning to gameplay.

## Calling a camera impulse

Gameplay systems may call `ThirdPersonCameraRig.AddScreenShake(amplitude, duration)` for a restrained, short camera impulse. The camera applies its configured maximum offset and ignores all requests when reduced shake is enabled. Keep amplitudes subtle and never use camera shake as the only indicator of damage, danger or ability activation.

## Validation

- Reduced shake is checked on first launch.
- The setting persists after restarting.
- A request while reduced shake is enabled produces no camera impulse.
- A request while disabled remains within the configured offset and duration limits.
- Re-enabling the option cancels an in-progress impulse.
- Mission objectives and hit/ability feedback remain understandable with shake disabled.

This source integration has not been compiled or tested in Unity yet. Scene wiring and Play Mode/device validation remain required.
