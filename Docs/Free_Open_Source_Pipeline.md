# Free and Open Asset Production Pipeline

## Goal

Build the SUPERCELL vertical slice with a zero-purchase asset pipeline wherever practical. Prefer original project-made work and assets with clear, documented reuse rights. Do not assume that "free download" means open source, public domain, or permission for commercial use.

## Engine and tools

- **Unity 6.7 LTS / Unity Personal:** the selected game engine. Unity is proprietary software, not open source. Unity Personal is currently offered at no cost to eligible users; verify the current eligibility terms before installation and again before commercial release.
- **Blender:** use for original modelling, UVs, simple rigging, animation blocking, and asset optimisation. Blender is free and open-source.
- **Git + GitHub:** source control and project history. Keep credentials and signing material out of the repository.
- **Krita / Inkscape / Audacity:** optional free creative tools for 2D paint, vector artwork, and audio editing. Check each tool's official terms and each imported asset's licence.

## Preferred asset libraries

Use these as first-choice sources for prototype and production assets, while retaining the original downloaded licence/readme with each pack.

| Source | Useful content | Default policy |
|---|---|---|
| Poly Haven | PBR materials, HDRIs, 3D props | Assets are published as CC0; retain source metadata anyway. |
| ambientCG | PBR materials, HDRIs, models | Assets are published as CC0; retain source metadata anyway. |
| Kenney | Prototype models, environment kits, UI and sound packs | Asset pages identify CC0/public-domain use; verify the individual pack page and keep its licence file. |

Useful official asset portals:
- https://polyhaven.com/
- https://ambientcg.com/
- https://kenney.nl/assets

These sources are a starting shortlist, not a guarantee that every third-party link, logo, preview image, or website element is reusable. Only the downloadable asset covered by the stated licence is in scope.

## Visual direction and asset strategy

SUPERCELL is aiming for a grounded, cinematic near-future city. Many free libraries are stylised or generic; use them mainly for:
1. Greyboxing streets, apartment layouts, collision, scale, and gameplay routes.
2. Temporary props and placeholder UI.
3. Surface materials, vegetation, sky lighting, and generic environmental detail where the visual style matches.

Do not ship a visibly mismatched collection of free packs as the final art direction. Build a coherent art style through a controlled palette, material response, lighting, scale, post-processing, and selective original Blender work.

## Production order

1. **Blockout:** simple primitives and placeholder props; prove the mission path and camera.
2. **Environment pass:** modular street, apartment exterior/interior, signage, pavement, walls, vegetation and skyline.
3. **Hero character:** original Emerson silhouette and clothing design; begin with a placeholder rig until the final model is ready.
4. **Supporting cast:** Diamond and other story characters; maintain consistent proportions and materials.
5. **Animation:** locomotion, turns, starts/stops, idle, interaction, dialogue gestures and ability poses.
6. **Effects/audio:** authored pulse visuals, subtle ambient city layers, UI feedback and dialogue mix.
7. **Optimisation:** LODs where useful, texture-size budgets, mesh simplification, light baking where suitable, and device profiling.

## Licensing rules

- Prefer CC0 or another clearly permissive licence for assets intended for the shipped game.
- CC-BY can be usable, but requires the exact attribution and notices specified by that licence.
- Do not use NonCommercial assets in a commercial game.
- Avoid ShareAlike, GPL, or unclear asset licences for imported game content unless the project owner has reviewed the obligations and confirmed compatibility.
- Never remove an asset's author, licence, or source information.
- Do not assume a pack's licence covers its preview images, creator logo, or unrelated page content.
- Record the download date and licence version where available.
- Keep a copy of the licence/readme inside the asset pack folder.
- If the licence cannot be verified, do not include the asset.

## Asset import and mobile performance

- Prefer FBX or glTF/GLB for interchange, then validate material and animation import in Unity.
- Use project scale consistently: 1 Unity unit = 1 metre.
- Keep collision meshes simple and separate from visual meshes.
- Use texture resolutions appropriate to screen coverage; do not default every asset to 4K.
- Compress textures using platform-appropriate settings after visual review.
- Use mipmaps for 3D textures where appropriate.
- Avoid excessive real-time lights and transparent overdraw on mobile.
- Test materials and shaders in the actual URP renderer and on a physical Android device.

## Asset register

Every third-party asset included in the project must have an entry in `Assets/ThirdParty/ASSET_REGISTER.md`. Record its exact source page, creator, licence, download date, local folder, modifications, and required attribution. A missing record blocks inclusion in a release build.

## Important

Unity Personal is free for eligible users but Unity itself is not open-source. The game can still use Unity while keeping its source code and many imported art/audio assets under open or permissive licences. Check Unity's current plan eligibility and software terms before using it for Giles Tech commercial production.
