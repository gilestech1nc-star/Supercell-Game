# Accessibility and Comfort UX Specification

## Purpose

Accessibility is part of the core game experience, not a late polish pass. The first vertical slice must be readable and controllable on a phone in landscape orientation, including smaller screens and players who need larger text or stronger visual separation.

## Player-facing settings

### Subtitle presentation
- Subtitles are enabled by default for all spoken dialogue and important non-verbal story cues.
- Provide three readable text scales: Standard, Large and Extra Large.
- Use a dark, semi-opaque subtitle backing panel; never rely on text shadow alone for contrast.
- Keep speaker names visually distinct from dialogue text.
- Do not place subtitles over the primary interaction prompt or ability controls.
- Keep each subtitle line concise and avoid rapid automatic dismissal. Dialogue remains advanceable by the player.
- Preserve line breaks and punctuation from authored dialogue.

### Visual comfort
- Provide a reduced screen-shake option, defaulting to reduced intensity for the first playable slice.
- Avoid repeated full-screen flashes. Communicate ability activation with restrained lighting, audio and HUD feedback.
- Keep critical objectives distinguishable by icon and text, not colour alone.
- Avoid very small text for mission objectives, interaction prompts and settings labels.
- Use safe-area-aware layout on devices with display cut-outs and rounded corners.

### Controls
- Keep movement and camera-look regions clearly separated.
- Make primary action buttons large enough for reliable touch input and space them to reduce accidental presses.
- Provide camera sensitivity adjustment (implemented source foundation).
- Do not make a timed story prompt depend on a single narrow touch target.
- Pause gameplay when the app loses focus or is interrupted, then restore safely.

### Audio
- Provide independent Music, Effects and Ambience volume controls (implemented source foundation).
- Important mission information must also be represented visually; do not require audio to understand objectives.
- Avoid sudden extreme loudness changes between ambience, dialogue and effects.

## Screen shake source implementation\n\nThe third-person camera now exposes a comfort-limited `AddScreenShake(amplitude, duration)` API and a persistent reduced-shake preference, enabled by default. The `ScreenShakeSettingsUI` component binds a Unity Toggle to that preference. See `Docs/Screen_Shake_Settings.md` for wiring and checks. This does not mean all future effects automatically use the API; each camera impulse source must be deliberately connected and tested.\n\n## First-slice acceptance checks

1. Subtitle text can be read against every tested scene background.
2. Large and Extra Large subtitle sizes do not clip at supported landscape aspect ratios.
3. Speaker name and dialogue remain readable in both bright and dark scenes.
4. Objective state is communicated with text and a non-colour cue.
5. Reduced screen shake can be enabled and remains saved after restarting.
6. Settings controls are reachable by touch and remain inside the device safe area.
7. Music, Effects and Ambience settings persist independently.
8. Camera sensitivity remains adjustable and persists.
9. A player can complete Mission 01 with audio muted.
10. App interruption and resume do not leave controls stuck or dialogue input active.

## Subtitle presenter source implementation

`Assets/Scripts/Dialogue/DialogueUI.cs` now provides:
- Standard, Large and Extra Large subtitle presets (1.0x, 1.2x and 1.4x).
- Persistent preset selection using `supercell_subtitle_scale`.
- Adjustable subtitle background alpha, clamped to 0.55–1.0 and persisted using `supercell_subtitle_background_alpha`.
- Optional background Image reference so the subtitle panel's visibility CanvasGroup can remain separate from its backing opacity.

Unity Editor wiring still required:
1. Assign the subtitle backing Image to `Subtitle Background` on the DialogueUI component.
2. Add three settings controls that call `SetSubtitleScale(0)`, `SetSubtitleScale(1)` and `SetSubtitleScale(2)`.
3. Connect an opacity slider to `SetSubtitleBackgroundAlpha(float)`, with a range of 0.55–1.0.
4. Confirm the Text components use sensible baseline font sizes and that larger presets fit all supported landscape layouts.

## Implementation boundary

The subtitle presenter source now contains the scaling and backing-opacity controls, but the settings UI is not yet wired in a Unity scene. Screen-shake settings and the remaining accessibility options are still planned. All options must be validated in Play Mode and on Android hardware before being marked complete.

## Recommended implementation order

1. Implement subtitle scale and subtitle backing opacity through the existing subtitle presenter, after verifying its actual script path and fields.
2. Add reduced screen-shake setting and apply it to every camera impulse source.
3. Audit safe-area layout and touch target sizes in the real Unity scenes.
4. Run the acceptance checks at the smallest supported display size and at a typical mid-range Android resolution.
