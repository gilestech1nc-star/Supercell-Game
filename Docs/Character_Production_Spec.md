# SUPERCELL Character Production Specification

## Purpose

Define a consistent, production-ready character workflow for the first Calder vertical slice. This document is an asset specification; it does not claim that character models, rigs or animation clips have been created.

## Character priorities

### Emerson — playable protagonist

**Story direction:** observant, grounded, emotionally readable and determined. Avoid a permanent superhero pose or exaggerated proportions.

**Silhouette and costume direction:**
- Contemporary, practical everyday streetwear suited to Calder in 2038.
- Layered jacket or overshirt, comfortable trousers and practical footwear.
- One restrained cyan signal detail that becomes more noticeable only after the phenomenon awakens.
- Keep the silhouette distinct from Diamond and background residents.
- Costume must support believable shoulder, elbow, hip and knee deformation.

**Required performance:**
- Idle variations, walk, jog, run, start, stop and turns.
- Jump, fall and landing.
- Look-at and small listening reactions.
- Dialogue idle, speaking, concern, surprise and resolve.
- Pulse anticipation, release and recovery.
- Hit reaction only if required by the final story design; keep it non-graphic.

### Diamond — first supporting character

**Story direction:** resourceful, curious and emotionally invested in the family records. Diamond should feel familiar to Emerson, not like a generic mission-giver.

**Visual direction:**
- A silhouette and colour palette clearly distinct from Emerson.
- Practical city clothing with a recognisable personal accessory.
- Natural posture and expressive hands; avoid constant pointing or exaggerated gestures.

**Required performance:**
- Idle, walk, approach and turn.
- Conversational hand gestures.
- Listening, concern, hesitation and determination.
- A short opening interaction animation and dialogue reaction set.

## Shared technical specification

- Use a humanoid rig compatible with Unity's Humanoid Avatar workflow where appropriate.
- Keep consistent scale and a documented root/pivot convention.
- Apply transforms and verify bone orientation before export.
- Keep facial expression controls optional for the first mobile slice; blend shapes are preferred where the model supports them cleanly.
- Use a small, consistent material set and avoid unnecessary transparent layers.
- Create at least one lower-detail LOD for characters that remain visible at distance.
- Keep animation clips concise and avoid unnecessary root motion in the first CharacterController implementation.
- Test retargeted clips for shoulder, wrist, hip and foot deformation.

## Animator integration contract

The current player animation driver expects:
- `MoveSpeed` — float.
- `IsGrounded` — bool.
- `IsSprinting` — bool.
- `Jump` — trigger.
- `Pulse` — trigger.

Do not add new parameter names to the controller without updating the driver and its validation guide. Dialogue and interaction states should be added as a separate, deliberate integration step rather than guessed into the existing controller.

## Blender-to-Unity workflow

1. Block out the character silhouette in Blender.
2. Review proportions from the third-person gameplay camera distance.
3. Complete topology, UVs and material assignments.
4. Rig and weight-paint; inspect deformation in motion.
5. Author or retarget the required animation clips.
6. Export a clean FBX with documented scale and axis settings.
7. Import into Unity and configure the Humanoid Avatar.
8. Create an Animator Controller using the exact parameter contract.
9. Assign the Animator to the player and test movement, pulse and camera framing.
10. Profile CPU, GPU and memory on a physical Android device.

## First-slice acceptance

- Emerson remains recognisable from the gameplay camera.
- Walk, run, stop, turn, jump and pulse transitions do not visibly snap.
- Diamond's dialogue gestures do not intersect the body or nearby props.
- Faces remain readable under Calder's night lighting.
- Character materials and textures fit the Android memory budget.
- No animation clip, model or texture is treated as final until imported and tested in Unity.

## Asset integrity

Use original artwork or assets with a licence that permits the intended commercial use. Record creator, source page, licence, download date and modifications in `Assets/ThirdParty/ASSET_REGISTER.md`. Do not use recognisable copyrighted game characters or extracted assets.

## Dialogue gesture integration

- Imported character prefabs can include `DialogueAnimationCue`, configured with the speaker identifier (`EMERSON` or `DIAMOND`).
- The cue listens to DialogueManager line changes and triggers the Animator's `Talk` state only while that character is speaking.
- The current starter Talk clip is a simple hand/upper-body gesture. It is not lip-sync, facial animation or final acting performance.
