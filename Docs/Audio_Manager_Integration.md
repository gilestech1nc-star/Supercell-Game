# Audio Manager Integration

## Purpose
`GameAudioManager` provides a small offline-first audio service for music, environmental ambience and one-shot sound effects. It deliberately avoids a third-party dependency and can be wired using Inspector references.

## Setup
1. In the future bootstrap scene, create an empty GameObject named `GameAudioManager`.
2. Attach `Assets/Scripts/Audio/GameAudioManager.cs`.
3. Optionally create three child AudioSources named Music, Ambience and SFX and assign them, or allow the component to create missing sources at runtime.
4. Assign a licensed startup music clip and a separate ambient loop if available.
5. Keep music and ambience loop clips seamless and avoid overly loud transients.
6. Ensure only one manager exists in the bootstrap scene. It persists between scene loads and destroys duplicates.

## Settings slider wiring
1. Add `AudioSettingsUI` to the settings panel or a child object that remains enabled while the panel is open.
2. Assign the Music, Effects and Ambience Unity UI `Slider` components to the matching fields.
3. Set each slider's direction and visual styling in the Inspector; the script enforces a 0–1 value range.
4. The component loads locally saved values when enabled, updates the manager as sliders move, and removes its listeners when disabled.
5. Keep the existing Master Volume slider connected to `GameMenuController.SetMasterVolume`; it controls all channels through `AudioListener.volume`.
6. Ensure the persistent `GameAudioManager` exists in the bootstrap scene before opening settings. The UI component has a PlayerPrefs fallback if the manager is not present, but playback cannot occur without the manager.

## Runtime API
- `GameAudioManager.Instance.PlayMusic(clip)`
- `GameAudioManager.Instance.StopMusic()`
- `GameAudioManager.Instance.PlayAmbience(clip)`
- `GameAudioManager.Instance.StopAmbience()`
- `GameAudioManager.Instance.PlaySfx(clip, volumeScale)`
- `SetMusicVolume(value)`, `SetSfxVolume(value)`, `SetAmbienceVolume(value)`

Volume values are clamped between 0 and 1 and saved locally. The existing `GameMenuController` continues to own master volume through `AudioListener.volume`; these three controls are independent channel levels beneath master volume.

## UX and performance guidance
- Provide separate Music, Effects and Ambient sliders in the settings UI, with clear labels and accessible touch targets.
- Do not play loud audio automatically at full volume; use the configured defaults and let the player adjust them.
- Use short, compressed mobile-friendly clips for UI feedback and one-shot effects.
- Prefer spatial audio only for world sounds that need positional direction; this manager is intentionally 2D for music, ambience and simple UI/gameplay cues.
- Do not use copyrighted music or sound effects without a suitable licence. Record every imported asset in `Assets/ThirdParty/ASSET_REGISTER.md`.

## Validation
- [ ] Confirm only one manager persists between scene loads.
- [ ] Confirm music and ambience continue across gameplay scene changes.
- [ ] Confirm changing each channel slider persists after app restart.
- [ ] Confirm master volume still affects all channels.
- [ ] Confirm null clips and missing optional source references do not throw errors.
- [ ] Confirm `AudioSettingsUI` is attached and all three sliders are assigned in the actual settings scene.
- [ ] Confirm no audio plays at unexpected volume after pause/resume.
- [ ] Profile memory and audio behaviour on a physical Android device.

**Validation status:** source committed; Unity compilation and device playback testing remain outstanding.
