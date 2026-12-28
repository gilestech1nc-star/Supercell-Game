# Third-Party Asset Register

Record each external asset pack or file before importing it into the Unity project. This register is the source of truth for provenance and licence review.

| Asset / pack | Creator | Exact asset page | Licence / version | Download date | Local path | Changes made | Attribution / notices | Review status |
|---|---|---|---|---|---|---|---|---|
| _No external files imported yet._ | | | | | | | | |

## Approved source shortlist (not yet imported)

These are candidate libraries, not a record of assets already downloaded or approved individually.

| Library | Intended use | Default licence position | Required check |
|---|---|---|---|
| [Poly Haven](https://polyhaven.com/) | PBR materials, HDRIs and selected environment props | Library states its assets are CC0 | Record exact asset page and verify each asset metadata before import |
| [Kenney](https://kenney.nl/assets) | UI, props, simple environment/gameplay packs | Check the licence shown for the exact pack; many packs use permissive terms | Preserve pack readme and attribution/notice requirements |
| [Unity Asset Store](https://assetstore.unity.com/) | Free environment, animation, editor and utility packages | Asset Store EULA or clearly labelled non-standard/restricted terms | Review exact listing, render-pipeline compatibility, redistribution limits and SDK restrictions |
| [OpenGameArt](https://opengameart.org/) | Candidate 2D, audio and 3D assets | Varies by individual submission | Review exact asset licence and attribution requirements; exclude unclear items |

## Mandatory rules

- Link the exact asset page, not only the library homepage.
- Preserve the original licence, readme and attribution text alongside downloaded files.
- Record a separate row for assets with different licences inside one pack.
- Never mark an asset as CC0 based only on a search snippet; verify the source's licence statement.
- Do not include NonCommercial, NoDerivatives, unclear or incompatible assets in a commercial release without permission and a documented review.
- Do not assume that an open-source tool's software licence also applies to content created with it.
- Do not claim third-party assets as original Giles Tech creations.
- Do not redistribute raw asset packs or expose source assets for extraction from the shipped game.
- Prefer CC0 or clearly permissive licences for assets likely to ship in the game.
- Keep a copy of the exact licence/version and the date reviewed; licences and store terms can change.
- Any asset used for model training, fine-tuning or dataset creation needs explicit licence permission for that use. Ordinary game-use permission is not automatically AI-training permission.

## Import and adaptation checklist

1. Confirm the exact asset, author, source URL, licence and commercial-use permissions.
2. Check whether attribution, notices, share-alike or source-distribution obligations apply.
3. Inspect scale, pivot, orientation, topology, UVs, materials, texture sizes and polygon count.
4. Check whether it is compatible with the project's Unity/URP version.
5. Remove unused files and variants; keep original source files in a clearly labelled folder.
6. Create game-ready LODs/colliders/material variants where permitted.
7. Adapt colour, roughness, surface detail and proportions to SUPERCELL's Calder art direction.
8. Profile draw calls, material count, texture memory and frame time on target Android hardware.
9. Add the asset to this register before merging it into the production scene.
10. Re-check licence and attribution before release.

## Asset quality gate

An asset is not accepted merely because it is free. It must:
- Fit the grounded near-future Calder setting and the SUPERCELL visual language.
- Look coherent beside other assets after material and lighting adaptation.
- Be technically sound and mobile-optimised.
- Have a documented licence and provenance.
- Pass in-scene visual review and Android performance testing.


## Candidate asset shortlist (not imported)

See `Docs/Initial_Free_Asset_Shortlist.md` for the exact candidate pages and evaluation notes. Current candidates include modular urban apartment facades, a CC0 tenement streetwall, selected city props, a curated environment repository, character/animation foundations and CC0 Foley. All candidate rows remain pending original-page licence verification, acquisition, import, adaptation, Unity review and Android profiling.

## Staging and audit tools

- `Assets/Editor/SupercellAssetStagingSetup.cs` creates organised staging folders and intake README files.
- `Assets/Editor/SupercellThirdPartyAssetAudit.cs` creates a technical inventory and screening report.
- These tools are source committed but have not yet been run in Unity.


## Character foundation tool candidate

- [MPFB — MakeHuman Plugin for Blender](https://extensions.blender.org/add-ons/mpfb/) is a candidate for generating human base meshes and rigs.
- MPFB source code is GPL-3.0-or-later; the MakeHuman project's core graphical assets are documented as CC0. These are distinct licence scopes. Verify each extra asset pack separately.
- MPFB is a tool candidate, not a downloaded character asset. See `Docs/Initial_Free_Asset_Shortlist.md` for the intended workflow.
