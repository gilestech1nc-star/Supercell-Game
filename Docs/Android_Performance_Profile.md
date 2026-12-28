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


## Unity 6 Android profiling refinements

Use the following as measured candidates, not universal switches:

- Build an ARM64 IL2CPP test player. Keep or remove ARMv7 only after deciding which Android device range the game will support.
- Test Vulkan against OpenGLES3 on representative devices. Keep a fallback where the selected Unity version and device matrix support it; do not assume Vulkan wins on every GPU or driver.
- Treat Graphics Jobs as a per-device performance experiment. It can help some mid/high-tier devices and hurt lower-tier devices.
- ASTC is a strong modern texture-compression candidate, but validate texture appearance and device compatibility for the intended Android range.
- Keep one active gameplay camera wherever practical. Avoid unnecessary opaque/depth texture copies and full-screen passes.
- Consider URP render-scale reduction only after GPU profiling identifies a fill-rate or bandwidth bottleneck. Preserve native-resolution UI.
- Profile a Development Build on the lowest supported physical device. Capture CPU and GPU frame time, memory, thermal state and long-session behaviour; Editor FPS is not acceptance evidence.

### Evidence-based profiling checklist

1. Record device model, chipset/GPU, Android version, display resolution and graphics API.
2. Capture a repeatable five-minute route in a Development Build using Unity Profiler.
3. Compare Vulkan and OpenGLES3 where both are supported.
4. Compare Graphics Jobs on/off on each device tier.
5. Inspect GPU cost and thermal behaviour with Android GPU Inspector where available.
6. Change one variable at a time, repeat the same route, and retain the measurements with the build identifier.
7. Lock the release settings only after the lowest supported device passes the 30 FPS baseline without severe frame-time spikes or thermal collapse.

Official Unity references:
- [Android graphics settings and GPU profiling](https://docs.unity.com/en-us/engine/6000.7/manual/platform-specific/android/developing/optimization/mobile-optimize)
- [Recommended mobile settings reference](https://docs.unity.com/en-us/engine/6000.7/manual/analysis/mobile-performance-optimization/mobile-settings-reference)
- [Mobile rendering optimization](https://docs.unity.com/en-us/engine/6000.7/manual/analysis/mobile-performance-optimization/mobile-optimize-rendering)

The recommendations above are test candidates. No graphics API, compression format, render scale or Graphics Jobs configuration is marked approved until it has been profiled on the supported devices.
