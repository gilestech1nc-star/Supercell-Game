# SUPERCELL Free and Open-Source Production Pipeline

## Policy

The project is free-first. Do not make paid subscriptions, metered AI generation, paid asset packs or paid plugins a production dependency. Paid services may be evaluated only if the owner explicitly approves the cost. The current soundtrack flow prepared in ElevenLabs is not required and has not been run.

## Audio production

### Free tools
- **LMMS** — compose original music, sequence instruments, arrange themes and export audio. It is free and open source: https://lmms.io/
- **Audacity** — record, edit, trim, clean and export WAV audio. It is free and open source: https://www.audacityteam.org/
- **Unity built-in audio** — import WAV/OGG files, route music/ambience/SFX through the existing GameAudioManager, and configure AudioMixer groups if/when the project needs more advanced mixing.

### Built-in prototype score generator
Run **Tools → SUPERCELL → Generate Free Prototype Soundtrack** in Unity Editor. It writes three original synthesised stereo WAV files into `Assets/Audio/Generated`:
- `SUPERCELL_Menu_SignalInTheDark.wav`
- `SUPERCELL_Calder_CityBeforeDawn.wav`
- `SUPERCELL_Signal_Resonance.wav`

These are original procedural prototype beds, generated without a paid API, external samples or third-party plugins. They are deliberately simple starting points and must be listened to, mixed and improved before release. They are not represented as finished professional compositions.

For a higher-quality score, use LMMS to compose layered themes and Audacity to edit and master the exported WAVs. Save the editable LMMS project alongside the exported audio so the music remains maintainable.

## Art and 3D pipeline
- **Blender** is free and open source for modelling, UVs, rigging, animation and asset preparation: https://www.blender.org/
- Prefer original assets made for Calder. Use Unity primitives only as greybox placeholders.
- For any third-party asset, record the exact source URL, author, licence, attribution requirement and date obtained in `Assets/ThirdParty/ASSET_REGISTER.md`. Do not assume “free download” means commercial-use permission.

## AI services
- ElevenLabs and other metered generation platforms are optional experiments, not dependencies.
- Never run paid generation without explicit cost approval.
- Avoid cloud AI for core game functionality. Gameplay, dialogue triggers, save data, menus and soundtrack playback must work offline.
- For character voices, use original recordings with appropriate permission or properly licensed audio. Until then, keep dialogue text-based and use non-verbal sound design.

## Licensing and release checks
- Keep the licence of each tool separate from the licence of each asset it produces or distributes.
- Store source project files and a licence note for every external sound, model, texture or font.
- Before release, check that every asset allows the intended commercial use and redistribution inside a game.
- Prefer original compositions and recordings to minimise attribution and takedown risk.

## Current implementation boundary
The Unity Editor generator is source code only until run in the Editor. It has not yet generated WAV files or been auditioned in Unity. No final soundtrack, character voice recordings or third-party music assets are currently claimed as complete.
