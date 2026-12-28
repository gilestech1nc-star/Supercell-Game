# SUPERCELL Branding, Animated Splash and Audio Production

## Visual identity

The first production identity pass uses a midnight navy field, restrained cyan radar rings and a pale geometric C/G-inspired signal emblem. The icon must remain legible at small launcher sizes; avoid small text inside the icon.

The vector source artwork is `Assets/Art/Branding/SUPERCELL_AppIcon_Source.svg`. It is an editable original icon master with the radar rings and metallic signal emblem. Use free Inkscape to export a 512 × 512 PNG for launcher testing, or run the Unity procedural generator below to create an alternate native texture. The SVG itself is not a Unity-ready PNG.

The procedural Unity Editor generator is:
- Menu: **Tools → SUPERCELL → Generate Brand Icon**
- Output: `Assets/Art/Branding/Generated/SUPERCELL_AppIcon_512.png`
- Format: 512 × 512 PNG, imported as a Sprite.
- Review at actual launcher size and test against light and dark wallpapers before release.
- Assign the generated image in **Project Settings → Player → Android → Icon**.
- Prepare Android adaptive-icon foreground and background artwork as separate assets before Play Store submission. The generated square image is a first icon asset, not a complete adaptive-icon package.

The app name is a working title. Complete trademark clearance before public commercial release.

## Splash architecture

Android's native Unity splash appears before the first scene is running. It cannot run a Unity C# animation. Use a static dark background and logo for the native splash, then play the animated radar reveal in a lightweight first scene.

Recommended scene sequence:
1. Native static launch screen: midnight navy background and centered emblem.
2. Bootstrap scene: initialise audio, save settings and scene transition service.
3. In-engine studio bumper: the Giles Tech studio group fades in alone, holds briefly, then fades out.
4. Game reveal: the SUPERCELL crest and radar treatment appear, the sweep rotates, then the game wordmark appears and the overlay fades.
4. Main menu scene.

The runtime component is `Assets/Scripts/UI/RadarSplashAnimator.cs`. Add it to a full-screen Canvas overlay and assign:
- `canvasGroup`: root overlay CanvasGroup.
- `logo`: centered emblem RectTransform.
- `radarRings`: three Image components with transparent ring sprites, ordered inner to outer.
- `radarSweep`: a thin cyan sweep graphic pivoted at the emblem centre.
- `titleGroup`: SUPERCELL title CanvasGroup.
- `studioGroup`: small Giles Tech / Creative Innovation CanvasGroup.

The component uses unscaled time so the animation works while gameplay time is paused. It now sequences the studioGroup before the game crest/title: the studio group fades in, holds, and fades out before the radar/game reveal begins. Configure studioGroup with the approved blue Giles Tech logo only; configure logo and titleGroup with SUPERCELL assets. It disables its overlay after the reveal. Keep the full sequence concise, allow users to skip it, and never replay it on every scene load. The component exposes a `Skip()` method for a menu button or accessibility prompt. A persisted skip-intro preference and a reduced-motion path remain follow-up accessibility work.

## Audio identity

Use original music or audio with explicit commercial-use rights. Do not include commercial chart songs or unlicensed game/movie soundtracks.

### Original score palette
- **Main menu — Signal in the Dark:** restrained cinematic electronic theme, warm low synth bed, distant glassy pulses, slow evolving texture, no aggressive percussion.
- **Calder exploration — City Before Dawn:** atmospheric urban ambience, subtle rhythmic pulse, soft tonal motifs and room for dialogue.
- **Signal discovery — Resonance:** rising harmonic layers, sparse low impacts and a clear sonic signature tied to the fictional signal.
- **Tension — Unseen Observer:** minimal bass texture, filtered noise and restrained rhythmic tension; avoid constant loud stingers.
- **Mission completion — First Light:** short hopeful resolution motif.
- **UI audio:** quiet, crisp confirm, back, selection and objective-complete cues. Avoid harsh high-frequency clicks.

### Runtime routing
Use the existing `GameAudioManager` with separate looping music and ambience AudioSources plus one-shot SFX. Keep dialogue/voice on a separate AudioSource if a dialogue system is added, so music ducking can be implemented later without altering SFX.

Recommended starting levels:
- Music: 0.55–0.65
- Ambience: 0.35–0.45
- SFX: 0.75–0.85
- Master: user-controlled, with all channels respecting it.

Do not add empty AudioClip placeholders and call them finished songs. Until original stems or licensed clips are imported, the soundtrack is a production brief only.

## Acceptance checklist

- [ ] Icon remains recognisable at 48 dp and 72 dp.
- [ ] No text is required to recognise the icon.
- [ ] Adaptive icon foreground stays inside Android's safe zone.
- [ ] Native splash is static, centred and not cropped.
- [ ] In-engine radar animation is smooth on the baseline Android device.
- [ ] Splash can be skipped and does not repeat after returning from gameplay.
- [ ] Reduced-motion path avoids expanding rings and excessive rotation.
- [ ] Music, ambience and SFX sliders persist and audibly affect their channels.
- [ ] Music loops cleanly; no abrupt restart on scene changes.
- [ ] All imported audio has a documented licence or is original.
- [ ] No audio asset is described as final until listened to in Unity on device.

## Current boundary

The generator and animation controller are source implementations. The PNG is generated by running the Unity Editor menu item, and the animated splash requires a Unity Canvas hierarchy and assigned sprites. No final recorded soundtrack, licensed music pack, Unity-generated icon file, or verified Android splash has been produced yet.


## Studio-first sequence implementation

`RadarSplashAnimator` now exposes separate studio reveal, hold and fade-out timings. The intended Canvas hierarchy is a full-screen dark root with a `studioGroup` containing only the approved Giles Tech blue mark, followed by the game crest, radar rings/sweep and SUPERCELL title group. Do not put both identities in the same group. This ordering is implemented in source but still needs Inspector wiring and Unity Play Mode timing review.
