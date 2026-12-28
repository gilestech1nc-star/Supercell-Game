# Free Asset Intake — First Production Batch

Reviewed: 2026-12-28

This is the fastest low-cost route to move Calder beyond procedural placeholder geometry while keeping asset provenance clear. It is a selection and integration plan; it does not claim that files have been downloaded or imported.

## Batch 1 — Calder street dressing

1. [City Props Kit 1](https://codingcreature.com/assets/city-props-kit-1/) — listing reports 130+ mid-poly urban models in FBX, GLB and OBJ under CC0. Select a small coherent subset first: street furniture, bins, signs, barriers and shopfront details.
2. [Free CC0 City Environment Pack](https://3dmodelscc0.itch.io/city-environment-pack) — 11 props including AC units, rooftop water tanks, mailboxes, dumpsters, payphones, security cameras, benches and streetlights. The creator notes this is an older-generation pack; inspect each selected model.
3. [Poly Haven](https://polyhaven.com/) — use only selected CC0 PBR materials and lighting assets. Prefer 1K–2K texture variants for mobile where available.

## Batch 2 — Emerson and Diamond

Use [MPFB](https://www.makehumancommunity.org/mpfb/index.html), a free/open-source Blender human generator. MPFB 2.x requires Blender 4.2 or newer. Its official documentation describes automatic rigging and Rigify support. The project distinguishes GPL-licensed add-on code from CC0 core graphical assets; separately downloaded clothes, hair and other packs need separate review.

Create two distinct human bases, not generic duplicated characters. Customise silhouette, face, hair, clothing layers, materials and colour palette in Blender. Export FBX with a clean armature, apply transforms, check scale and test a basic idle/walk cycle before importing into Unity.

## Import gates

- Keep the original archive and licence/readme in the intake folder.
- Record creator, exact asset URL, licence, version, download date and modifications in `Assets/ThirdParty/ASSET_REGISTER.md`.
- Import into `Assets/ThirdParty/Incoming`; do not overwrite the procedural Calder scene before reviewing the asset.
- Inspect scale, pivot, normals, UVs, materials, texture resolution and triangle count.
- Create mobile-ready material variants and colliders; use LODs for repeated or distant geometry.
- Replace only a small group of procedural props at a time, then compare scene coherence and performance.
- Run the third-party asset audit, Calder art-pass validator and visual review in Unity.
- Profile on a physical Android device before accepting assets.

## Immediate Unity Editor actions

After the source repository is imported into a Unity 6.7 LTS URP project:

1. Run **Tools → SUPERCELL → Prepare Asset Staging Folders**.
2. Download the first-batch assets from their original pages and preserve the licence/readme.
3. Put the selected files into the matching folders under `Assets/ThirdParty/Incoming`.
4. Let Unity import FBX/texture files. Use Blender for GLB/GLTF inspection and conversion when required.
5. Run **Tools → SUPERCELL → Audit Third-Party Assets** and review the generated report.
6. Open the Calder scene, add only the accepted assets, and run the visual/performance checks.

## Current limitation

The GitHub repository is still a source-and-documentation repository, not a complete Unity project. It does not contain Unity-generated `ProjectSettings/`, `Packages/`, actual scene files, or imported third-party model binaries. Those cannot be truthfully generated or validated by committing text files alone. Unity must create the project metadata and import the assets locally before we can claim a playable scene or APK.
