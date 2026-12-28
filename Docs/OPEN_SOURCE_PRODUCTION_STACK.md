# SUPERCELL — Open-Source Production Stack

Last reviewed: 2026-12-28

## Decision

Keep Unity 6.7 LTS as the game engine already selected for SUPERCELL. Use free/open-source tools and clearly licensed asset libraries around it. Do not migrate the project to another engine just because that engine is open source; migration would discard existing Unity scenes, scripts and production automation.

The production strategy is reuse-first:
- Build original gameplay, story, characters' identities, Calder layout, UI and visual direction for SUPERCELL.
- Reuse appropriately licensed materials, environmental props, generic ambience and technical utilities where they save time.
- Adapt every reused asset to the grounded near-future Calder art direction.
- Never treat a library listing as proof that a specific asset has been acquired, imported, validated or shipped.

## Core tools

| Tool | Role | Cost/licence position | Project decision |
|---|---|---|---|
| [Blender](https://www.blender.org/) | Model editing, mesh optimisation, UVs, rigs, animation and asset conversion | Free and open source; software is GPL | Keep as the primary 3D production tool. The software licence does not automatically determine the licence of exported content. |
| [GitHub](https://github.com/) | Version control, review, issue tracking and automated workflows | Core Git and repository workflows can be used without paid services; service limits apply | Keep as the source of truth for project files and automation. |
| [Unity](https://unity.com/) | Android game runtime, scene authoring, rendering and build pipeline | Unity Personal is the intended free tier, subject to Unity's current eligibility and licence terms | Keep as the selected engine. Cloud compilation still requires a valid Unity Personal activation. |
| [Poly Haven](https://polyhaven.com/) | Realistic PBR materials, selected models and HDRIs | Its asset library states all assets are CC0 | Preferred first source for surface materials and carefully selected environment assets. |
| [ambientCG](https://ambientcg.com/) | PBR surfaces, decals/material references and HDRIs | Its asset library states all assets are CC0 | Preferred second source for concrete, asphalt, plaster, painted metal and fabric surfaces. |

## Optional code reference — not adopted

[ dbrizov/Unity-CharacterController ](https://github.com/dbrizov/Unity-CharacterController) is an MIT-licensed third-person controller reference. Its repository describes keyboard/mouse and gamepad input and targets older Unity versions. It is **not** being copied into SUPERCELL: the project already has its own CharacterController-based movement, touch-look and mobile-input scripts. Revisit only if a specific missing feature is identified and compatibility is verified.

## Art acquisition priorities

1. Calder building facade modules and background streetwalls.
2. PBR concrete, asphalt, plaster, painted metal, glass and fabric materials.
3. Carefully selected street furniture and rooftop details.
4. Character base-mesh/rig improvements, while preserving distinct original character identities.
5. Generic Foley and ambience, only where exact licence and attribution terms are recorded.
6. Original SUPERCELL-specific music, story cinematics, UI, logos and signature visual effects.

## Mobile quality rules

- Prefer modular meshes and reusable materials over many unique materials.
- Use sensible texture resolutions and compress textures for Android.
- Create LODs for environment meshes where they materially reduce cost.
- Use simple colliders; do not use detailed render meshes as physics colliders by default.
- Avoid large always-on HDRIs, excessive transparent layers and expensive real-time effects on the baseline device profile.
- Keep a consistent scale reference and test imported assets in a dedicated staging scene before replacing Calder scene content.
- Preserve a known-good fallback scene until imported content passes review.
- Target the existing 30 FPS baseline on supported mid-range Android devices; only enable 60 FPS where profiling supports it.

## Licence and provenance gate

Before any asset is committed as an imported production asset:
1. Open the exact original asset page.
2. Confirm the asset's current licence, commercial-use permissions and any attribution/notice obligations.
3. Save the licence/readme and acquisition date with the asset.
4. Record the exact source URL, creator, licence and local path in `Assets/ThirdParty/ASSET_REGISTER.md`.
5. Inspect the actual files, mesh quality, UVs, texture sizes, scale, pivots and material setup.
6. Import into a staging scene and validate in the project's Unity version/render pipeline.
7. Profile on representative Android hardware before release.

CC0 sources are preferred because they reduce attribution complexity, but source-page logos, previews and website artwork are not automatically covered by the asset licence. Do not use an asset if its provenance or licence is unclear.

## Current project status

- Blender-based character/prop generation scripts and a reusable asset workflow exist in the repository.
- Existing procedural Calder props and starter character exports are foundations, not final cinematic assets.
- The open-source libraries above are sources to evaluate; this document does not claim that new third-party packs have been downloaded or imported.
- Unity cloud production, scene compilation, Play Mode tests and Android APK generation remain pending Unity Personal activation and a successful cloud run.
- No playable APK is claimed by this document.

## Next production batch

1. Use the existing Blender-generated Calder exports as the baseline.
2. Select a small, visually coherent set of CC0 facade modules and surface materials from Poly Haven/ambientCG.
3. Record exact asset provenance and licences before acquisition.
4. Stage the assets separately from the main Calder scene.
5. Adapt material response, scale and detail density to the art direction.
6. Run the Unity cloud validation/build pipeline when the licence prerequisite is satisfied.
