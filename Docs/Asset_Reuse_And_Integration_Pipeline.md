# Asset Reuse, Adaptation and Integration Pipeline

## Production decision

SUPERCELL will use a hybrid production model:

- **Reuse first:** search for a suitable, legally usable asset before commissioning or building a replacement.
- **Adapt second:** adjust materials, scale, silhouette, textures, rigging, animation and presentation to fit the game's original art direction.
- **Build only what is distinctive or missing:** protagonist and key cast identity, signature Supercell effects, story-critical props, bespoke locations and any asset for which suitable rights-cleared material cannot be found.
- **Never ship an unreviewed asset:** every imported asset must pass provenance, licence, technical and visual checks.

This is a production acceleration strategy, not a change to the game's story, ownership, creative direction or quality target.

## Engine and toolchain

- Unity 6.7 LTS + URP remains the target runtime and scene editor.
- Blender is the main open-source 3D adaptation, modelling, rigging and animation tool.
- Krita/GIMP are used for texture and image editing.
- Inkscape is used for original vector graphics and branding.
- Audacity and LMMS are used for audio editing and original music production.
- GitHub is the source-control and provenance record for project code, documentation and small source assets.

Unity is proprietary software, not open source. Unity Personal may be free when eligibility requirements are met. The supporting art/audio tools above are open source; third-party asset content has its own separate licence.

## Candidate asset sources

These are discovery sources. The exact asset page and licence must be checked before any download is approved.

| Source | Best use in SUPERCELL | How we will use it |
|---|---|---|
| [Poly Haven](https://polyhaven.com/) | PBR materials, HDRIs, selected realistic props | Prefer CC0 assets; adapt material values and lighting for URP/mobile |
| [Kenney](https://kenney.nl/assets) | UI components, generic props, prototypes and selected game assets | Use as a fast foundation where the pack's exact licence and style fit |
| [Unity Asset Store](https://assetstore.unity.com/) | Free Unity packages, environment packs, animation tools, editor utilities | Check the exact EULA, render-pipeline support, SDK restrictions and package dependencies |
| [OpenGameArt](https://opengameart.org/) | Selected 2D art, sound and other game content | Licence review per individual submission; avoid unclear or incompatible terms |
| [Blender](https://www.blender.org/) | Adaptation, mesh cleanup, UVs, retopology, rigging and original assets | Use Blender to turn licensed source assets into consistent game-ready content |

Useful licence references:
- Poly Haven states that its asset library is CC0, including commercial use: https://polyhaven.com/en/license
- Unity explains that third-party Asset Store publishers license their own assets and that commercial use depends on the applicable EULA: https://assetstore.unity.com/browse/eula-faq
- Blender documents glTF export for meshes, materials, textures, cameras, lights and animation: https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html

## What we should reuse versus create

### Reuse and adapt wherever practical
- Generic buildings, modular walls, doors, windows and rooftops.
- Trees, plants, street furniture, bins, road props and generic vehicles.
- PBR materials such as concrete, plaster, asphalt, glass, painted metal and fabric.
- Generic ambient city sound layers and appropriately licensed one-shot effects.
- Common locomotion foundations and generic animation clips, where licence and rig compatibility permit.
- UI layout foundations and editor utilities, provided they do not dictate the final SUPERCELL identity.

### Keep original or substantially customised
- Giles Tech studio identity and SUPERCELL game identity.
- Emerson, Diamond and the principal cast's final character designs.
- Story-critical locations, clues, signature signal architecture and Supercell visual effects.
- The game's mission flow, dialogue, character relationships, lore and original soundtrack themes.
- Signature animations and cinematic moments that communicate the game's identity.

Generic source assets can be used underneath original design work. A reused building kit can become a recognisable Calder street through a coherent palette, signage, layout, weathering, lighting and storytelling details.

## Character and animation reuse

- Reuse a generic animation clip only after confirming its licence, source rig and intended commercial use.
- Retarget suitable clips to the approved character skeleton in Blender or Unity.
- Keep the final character proportions, clothing, face and acting style consistent with the character production specification.
- Create bespoke key animations for story-critical moments and signature abilities.
- Do not describe retargeting as AI training. It is a technical adaptation of animation data to a compatible rig.
- Do not use third-party character likenesses or proprietary game characters as substitutes for the original cast.

## Mobile optimisation gate

Every imported asset must be evaluated for:
- Polygon/vertex count and mesh complexity.
- Texture resolution, compression and memory use.
- Material count and shader complexity.
- Number of renderers and draw calls.
- LOD availability and distance-based visibility.
- Collider complexity and physics cost.
- Animation bone count and skinned-mesh cost.
- URP compatibility and shader fallbacks.
- Visual quality on the target mid-range Android device.

Use shared materials, atlasing, LODs, occlusion and instancing where appropriate. Do not lower quality blindly; profile first and preserve the most important visual details.

## Asset intake workflow

1. Search the approved source libraries for an asset that fits the production need.
2. Open the exact item page and verify the author, licence, commercial rights and restrictions.
3. Record the item in `Assets/ThirdParty/ASSET_REGISTER.md`.
4. Download only the required files and preserve the source licence/readme.
5. Inspect the asset in Blender or a safe isolated Unity test scene.
6. Adapt it to Calder's scale, palette, material response and lighting.
7. Create optimised runtime versions and colliders/LODs where needed.
8. Test in the actual scene and profile on Android.
9. Review the asset with the art-direction and legal checklist before merging it into the release branch.

## AI and dataset policy

The team may use AI tools for ideation or permitted production assistance, but:
- Do not assume that permission to use an asset in a game includes permission to train an AI model on it.
- Use only datasets with explicit rights for the intended training use.
- Keep dataset sources and licence records separate from the runtime asset register.
- Do not train on personal data, private material or proprietary game assets without the necessary rights.
- AI output must be reviewed for visual quality, originality, licence risk and consistency with the game's art direction.

## Current status — honest production boundary

The repository already contains source foundations, procedural Calder scene/art-pass builders, branding sources, gameplay systems and integration documentation. The asset-reuse policy and intake process are being added now.

This document does **not** mean that external asset packs have already been downloaded, imported, adapted or tested. The Calder district art pass remains procedural source code until it is executed and reviewed inside Unity. The actual Unity project, final character models/rigs, final animation clips, production environment assets and Android build still require Editor-side integration and validation.

## Next asset production priorities

1. **Calder environment kit:** realistic modular building facades, windows, balconies, shopfronts, road/pavement materials, trees, street furniture and utility details.
2. **Character foundation:** rights-cleared base human rigs/animation foundations, then original Emerson and Diamond models and appearance.
3. **Animation library:** locomotion, idle, turns, dialogue gestures, reactions and traversal; bespoke story/ability animation where it matters.
4. **Audio library:** city ambience, interiors, footsteps, UI feedback and original music themes.
5. **VFX and materials:** restrained signal glow, pulse response, rain/wet surfaces, atmospheric fog and readable mobile-friendly effects.
6. **Android validation:** import, build, profile, visual review and iterate before accepting any pack into the production scene.


## Automated asset screening

- Added the Unity Editor command **Tools → SUPERCELL → Audit Third-Party Assets** in `Assets/Editor/SupercellThirdPartyAssetAudit.cs`.
- The tool scans `Assets/ThirdParty` and generates `Assets/ThirdParty/ASSET_AUDIT_REPORT.md` with asset counts, imported mesh vertex totals, large-texture warnings and detected licence/readme files.
- The report is a technical screening aid only. It cannot establish licence compliance, visual quality, shader compatibility or real-device performance; manual checks remain mandatory.


## Initial asset shortlist and intake automation

The first candidate shortlist is documented in `Docs/Initial_Free_Asset_Shortlist.md`. It prioritises modular residential facades, selected city props, background street dressing and licensed Foley. It deliberately distinguishes candidate sources from assets actually downloaded or approved.

The Unity Editor command **Tools → SUPERCELL → Prepare Asset Staging Folders** creates organised source/game-ready folders and intake READMEs under `Assets/ThirdParty`. The separate **Audit Third-Party Assets** command inventories imported content and generates a screening report. Neither tool downloads content or grants licence approval.


## Character generation foundation

- Added MPFB (MakeHuman Plugin for Blender) to the character-production candidate pipeline: https://extensions.blender.org/add-ons/mpfb/.
- MPFB can generate parametric human meshes and create rigs inside Blender. Its add-on source is GPL-3.0-or-later; the MakeHuman project's core graphical assets are documented as CC0. Keep software-code licensing separate from exported art and separately downloaded asset-pack licences.
- The intended workflow is to generate base meshes, then create original Emerson and Diamond identities through custom facial features, hair, clothing, materials, proportions, and authored animation. Do not ship generic default characters as the final cast.
- Blender 4.2 or newer is required for MPFB 2.x according to its project documentation.


## Character workflow reference

The detailed MPFB process for generating original character foundations, preserving licence records, exporting to Unity Humanoid and validating performance is documented in `Docs/MPFB_Character_Generation_Workflow.md`. MPFB is a tool, not a finished character pack; final cast appearance and acting remain original production work.
