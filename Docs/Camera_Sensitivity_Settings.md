# Camera Sensitivity Settings

## Purpose
`CameraSensitivitySettingsUI` exposes a player-adjustable camera-look sensitivity setting for the third-person camera. The value is saved locally and loaded by `ThirdPersonCameraRig` at startup.

## Unity Editor wiring
1. Add a Slider to the Settings panel and label it Camera Sensitivity.
2. Set its visual direction and style to match the game's settings design.
3. Add `CameraSensitivitySettingsUI` to the Settings panel or a child object that is enabled while Settings is open.
4. Assign the Slider to `Sensitivity Slider`.
5. Assign the active gameplay `ThirdPersonCameraRig` to `Camera Rig`. If scenes are loaded separately, use the correct camera rig reference for the settings scene or keep a shared settings object with a valid reference.
6. The component sets a value range of 0.02–0.5, loads the saved value and persists changes.
7. Test the low, middle and high ends on a physical Android device. Choose a comfortable default after testing.

## Technical notes
- PlayerPrefs key: `supercell_camera_sensitivity`.
- Default when no saved value exists: 0.12.
- `ThirdPersonCameraRig.SetLookSensitivity(float)` clamps and persists the value.
- `MobileLookPad` has its own input multiplier. Keep that multiplier at its neutral default unless the team intentionally wants a second tuning layer; the settings slider controls the camera rig sensitivity.

## Validation checklist
- [ ] Slider is assigned in the Inspector.
- [ ] Active camera rig reference is assigned and correct.
- [ ] Sensitivity changes camera orbit speed in Play Mode.
- [ ] Saved sensitivity is restored after app restart.
- [ ] Touch look remains controllable and comfortable on a physical Android device.
- [ ] Settings panel listener is removed when disabled.

**Validation status:** source committed; Unity scene wiring, compilation and Android testing remain outstanding.
