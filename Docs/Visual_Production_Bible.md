# SUPERCELL — Visual Production Bible

This document turns the premium cinematic target into practical art direction for a mobile vertical slice. It is a production target, not a claim that these assets or scenes are already built.

## Art direction

**Identity:** grounded near-future African urban science fiction. Cinematic and premium, but human and believable—not a generic neon cyberpunk city.

### Environment layers
1. **Foreground:** readable street furniture, doors, signs, parked vehicles, plants and character silhouettes.
2. **Playable space:** clear sidewalks, corners, doorways, landmarks and navigation routes.
3. **Background:** layered buildings, elevated transit, skyline silhouettes, distant lights and subtle atmospheric depth.

Build one neighbourhood with a strong visual identity before expanding the map. Reuse modular architecture intelligently, but vary storefronts, props, lighting and silhouettes so spaces do not feel duplicated.

## Mobile rendering priorities

- Use URP and profile the actual target Android devices before selecting expensive effects.
- Prefer baked lighting for static environment geometry; use a small number of real-time lights for characters and important effects.
- Use LOD groups on buildings and props; use occlusion culling where the scene layout benefits.
- Use texture atlases and shared materials to reduce draw calls.
- Use GPU instancing for repeated props where supported.
- Keep transparent particles, overdraw and full-screen effects limited.
- Use reflection probes selectively; do not rely on expensive real-time reflections.
- Set sensible texture import sizes and compression for Android.
- Offer Low, Medium and High presets. Low should preserve readability and core atmosphere, not simply make the game look broken.
- Establish a stable 30 FPS baseline first; treat 60 FPS as a device-dependent option.

## Character presentation

Emerson needs a readable silhouette at gameplay distance. Keep the face and body animation expressive in dialogue. Use a consistent material response across characters so they belong in the same world.

Character production checklist:
- approved model proportions and silhouette
- clean mobile topology and UVs
- authored material set with restrained shader complexity
- rig and tested retargeted animations
- idle, walk, run, turn, stop, interact and reaction animations
- facial expressions or lightweight facial animation for close dialogue
- LODs and Android memory checks

Do not use placeholder primitive characters in marketing screenshots or call them final art.

## Supercell visual effects

The energy effect should be recognisable from shape and timing, not brightness alone:
1. short anticipation cue
2. compact cyan-white core
3. restrained expanding pulse
4. a few directional particles
5. quick fade and recovery

The effect must not hide the player, objective marker, subtitle or nearby interactable. Include reduced-effects settings and test visibility on small screens.

## Camera and composition

- Maintain a comfortable third-person distance and avoid clipping through walls.
- Keep the player in a predictable screen region during traversal.
- In dialogue, frame both speakers when possible and cut to reactions only when useful.
- During cinematics, protect subtitle safe areas.
- Do not shake the camera continuously; reserve subtle shake for brief, meaningful emphasis.
- Provide camera sensitivity and inversion settings where appropriate.

## UI art direction

Premium smoked-glass panels, restrained blur, crisp typography, clear hierarchy and generous touch targets. Cyan is the active gameplay accent. Avoid tiny text, excessive gradients, decorative clutter and controls that overlap the world interaction area.

## Required review gates

Before approving an environment or effect:
- view on a small Android screen and a larger phone
- test in bright and dark surroundings
- confirm objective and subtitle contrast
- profile frame time, memory and overdraw
- compare Low / Medium / High presets
- confirm safe areas and landscape aspect ratios
- confirm the visual remains clear while the player moves

## Vertical-slice art asset list

**Environment:** modular apartment exterior/interior, street kit, shopfront, road and pavement kit, street lights, rooftop silhouettes, distant skyline, research-facility entrance.

**Characters:** Emerson, Diamond, two background residents, one researcher silhouette. Add more cast models after the first scene is stable.

**UI:** main menu background composition, logo lockup, HUD icons, objective marker, dialogue panel, pause/settings panels, mission result panel.

**Effects/audio:** Supercell signal pulse, subtle ambient particles, power activation, interaction feedback, Calder ambience and original music cues.

Use original or properly licensed assets only. Record source and license for every imported asset.


## Calder signature landmark and reactive environment pass

The opening route now has a specific visual identity rather than relying only on generic greybox buildings:

- A **District 07 gateway** frames the route and gives the player a memorable location marker.
- A raised transit beam and street-light rhythm create a layered near-future skyline silhouette.
- Three cyan signal pylons establish a repeatable environmental motif.
- Pylons respond to the Supercell pulse with a restrained emission bloom and a brief scale resonance. The response is deliberately readable rather than a full-screen flash.

These are greybox composition elements, not final environment art. Replace their primitive meshes with original modular architecture, authored signage, proper emissive materials and optimised LODs after the route and camera are validated in Unity.
