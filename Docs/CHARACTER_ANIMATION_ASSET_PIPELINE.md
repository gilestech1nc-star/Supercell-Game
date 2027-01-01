# SUPERCELL — Character, Animation and Asset Pipeline

## Engine and source of truth

- Godot 4.5.1 remains the active engine on `godot-main-game`.
- The nine existing story character FBX files remain the canonical cast: Emerson, Diamond, Lawrencia, Mary-Ann, Tony, Patrick, Patrice, Hubert and Harrison.
- Do not replace story characters wholesale with unrelated placeholder models. New free assets may be used for background NPCs, prototypes, props or animation references after visual and licence review.

## Character and animation workflow

1. Inspect each source model's scale, materials, skeleton hierarchy, bind pose and authored clips.
2. Keep the existing authored Idle, Walk, Run, Jump, Pulse and Talk clips where they import and play correctly.
3. Use Blender for mesh cleanup, retargeting, animation blending preparation and export to a Godot-friendly format such as glTF 2.0.
4. Add missing locomotion and interaction animations only after testing them on the actual target skeleton. Do not label generated or retargeted placeholders as final motion-captured animation.
5. In Godot, use AnimationTree/state-machine blending where it improves transitions; verify foot contact, root motion, facing direction and animation speed in the live player scene.
6. Keep character textures and materials efficient for Android: sensible texture sizes, compressed formats, limited material count and no unnecessary transparency.

## Permitted asset sources and licence checks

- Kenney: prefer individual packs marked CC0. The specific pack page and included licence file must be retained in the asset manifest. Kenney's animated-character packs can be useful for background NPCs and prototypes, but their visual style must be checked against SUPERCELL's more grounded cast.
- OpenGameArt: licences vary per item. Record the exact asset page, author, licence and attribution requirements. Do not assume the whole site is CC0.
- Mixamo: useful as an animation/auto-rigging source for humanoids, but it is not an open-source asset library. Adobe's FAQ describes royalty-free use in video games; do not redistribute raw character/animation files as a standalone asset pack. Keep the downloaded source within the project team and retain the applicable terms/source record.
- ComfyUI: optional art-production tool for concept references or texture experiments. It is not a game engine dependency and does not need to run on the player's phone.

## Required asset manifest

Every external asset added to the repository must have a record containing:
- asset filename and in-game purpose;
- source page URL and creator;
- exact licence name/version and a copy or link to its licence text;
- attribution text, if required;
- original file format and any edits/retargeting performed;
- date acquired and the commit that introduced it.

Reject assets with unclear provenance, missing licence terms, or restrictions incompatible with a finished Android game.

## Mobile graphics and performance

- Build the world and all real-time graphics in Godot; external tools only prepare source assets.
- Keep the Android Compatibility renderer until profiling proves another renderer is both supported by the target devices and measurably better. Do not switch renderers based on screenshots alone.
- Prefer baked/static lighting where possible, efficient geometry, occlusion/frustum culling, LODs for distant buildings and conservative shadow distances.
- Profile on the actual target phone. Treat 30 FPS as a measured target, not a guarantee.
- Keep quality presets honest: each setting must change real runtime rendering options.

## Acceptance

An asset or animation is accepted only after it imports into the pinned Godot version, appears correctly in the live Calder scene, plays through the intended state transitions, and survives an Android export. CI success does not replace physical-device visual review.
