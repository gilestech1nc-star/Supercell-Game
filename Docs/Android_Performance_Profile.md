# Android Graphics Quality and Profiling Plan

## Principle

Visual quality is not the highest possible settings on every phone. The target is a consistent, attractive image with responsive controls and stable frame pacing on the supported device range.

## Three named presets

| Setting | Low | Balanced | High |
|---|---|---|---|
| Render scale | Reduced if needed | Native target | Native target |
| Shadows | Off or minimal | Short-range | Higher quality, still limited |
| Texture quality | Reduced | Medium/high | High where memory allows |
| Anti-aliasing | Off/low | Modest | Higher only if measured |
| Effects | Minimal | Standard | Enhanced |
| Frame-rate target | 30 | 30 | 60 only on validated devices |

The exact Unity Quality Settings indices must be assigned in the Editor. The current code exposes preset selection but does not create the project quality levels automatically.

## Scene rendering rules

- Prefer baked lighting for static environment elements.
- Limit real-time shadow casters and shadow distance.
- Avoid large transparent particle layers and full-screen effects.
- Share materials and atlas repeated props.
- Use LODs for complex characters and environment meshes where useful.
- Keep reflection probes selective and avoid continuous updates unless justified.
- Avoid unnecessary cameras and expensive post-processing.
- Use compressed textures and inspect memory use on target devices.

## Device test matrix

Record actual device model, OS version, screen resolution, graphics API, preset, average frame rate, worst frame-time spikes, memory use, thermal behaviour and battery impact.

Test:
1. Main menu idle for five minutes.
2. Continuous street traversal.
3. Camera orbit near walls and dense geometry.
4. Dialogue scene with character animation.
5. Supercell pulse with all VFX enabled.
6. Pause/resume and app background/foreground.
7. Long session to check thermal slowdown.

## Acceptance

- Baseline target: stable 30 FPS on the lowest supported device.
- High preset target: 60 FPS only where repeated device tests demonstrate stable performance.
- No severe frame-time spikes during the opening mission.
- No UI touch delay caused by expensive visual effects.
- No device overheating during the agreed test session.

## Project settings still required

- Configure URP renderer and quality-level assets.
- Configure Android landscape orientation and safe-area behaviour.
- Enable optimized frame pacing where appropriate for the selected Unity version and devices.
- Select graphics APIs based on device compatibility testing.
- Profile both CPU and GPU; do not rely on Editor FPS as a mobile performance result.

Unity's official documentation notes that higher quality can reduce frame rate on mobile and that Android uses `Application.targetFrameRate` to set its target. Device capability and refresh rate still affect the result. See Unity's [Quality Settings](https://docs.unity3d.com/Manual/class-QualitySettings.html), [Application.targetFrameRate](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Application-targetFrameRate.html), and [Android Player Settings](https://docs.unity3d.com/Manual/class-PlayerSettingsAndroid.html).
