# Calder Atmosphere and Weather

## Visual direction

Calder should feel cinematic and lived-in, not permanently stormy or saturated with neon. Atmosphere supports the story and keeps navigation readable.

## Weather presets

The `WorldAtmosphereController` provides Inspector-authored presets:
- Clear: warm late-afternoon ambient light, low fog, no rain.
- Overcast: softer light, cooler fog colour and reduced sun intensity.
- LightRain: cooler atmosphere, restrained fog and an assigned rain particle system.

The presets are authored in the Inspector. The controller does not generate random weather or claim a real forecast.

## Recommended story use

- Apartment opening: clear, warm late afternoon.
- First signal anomaly: subtle local lighting/VFX cue, not a sudden global weather change.
- Street meeting: overcast or blue-hour mood.
- Later story sequences: light rain can heighten tension when it serves a narrative purpose.

## Unity setup

1. Add WorldAtmosphereController to a scene-level environment root.
2. Assign the directional sun light.
3. Create three preset entries and set their enum, ambient light, ambient intensity, fog colour, fog density, sun intensity and rain toggle.
4. Assign a lightweight rain ParticleSystem with mobile-friendly emission and particle count.
5. Ensure the active render pipeline supports the selected fog configuration; verify the visual result in the exact URP version.
6. Keep rain collision, transparent overdraw and shadow casting disabled unless profiling proves they are affordable.

## Mobile performance

- Prefer simple particles over complex screen-space rain.
- Avoid full-screen transparent layers on low-end devices.
- Use baked lighting for static architecture.
- Keep fog subtle and test visibility at actual phone brightness.
- Never make weather effects obscure objectives, subtitles or interaction prompts.

## Validation

- [ ] Clear, overcast and rain presets blend without visible lighting jumps.
- [ ] Rain starts and stops correctly.
- [ ] Weather transitions work when Time.timeScale is zero only if intentionally designed; current transitions use scaled time.
- [ ] Fog settings are restored to the expected state after a preset change.
- [ ] The scene remains readable and within the mobile frame-time budget.

## Scope

The controller and preset architecture are in source. Actual presets, particle assets, lighting, URP compatibility and device performance must be configured and validated in Unity.
