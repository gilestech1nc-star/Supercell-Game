# Initial Free Asset Shortlist — Calder Vertical Slice

Last reviewed: 2026-12-28

This is a curated candidate list for evaluation, not a statement that any pack has been downloaded, imported, or approved for the final build. Re-check each original page and retain its licence file when acquiring it.

## Priority A — Environment

| Candidate | Intended use | Licence / format reported by source | Evaluation decision |
|---|---|---|---|
| [Modular Urban Apartments Facade — CC0 listing](https://getassetpack.com/asset/modular_urban_apartments_facade) | Main Calder residential facades, window/door modules, trim and corners | CC0; BLEND, FBX, GLTF, USD; source listing reports 118k polygons | **First environment candidate.** Strong thematic fit. Confirm the creator and original source attribution on the listing, split/LOD modules, reduce texture sizes for Android, and test URP material conversion. |
| [VerticalCity Streetwall — Tenement Facades](https://galbine.itch.io/verticalcity-streetwall) | Background street wall, lived-in facade dressing, AC units, laundry, pipes, tanks, awnings and signs | CC0; GLB and Blender source; source page reports real-world scale | **Secondary candidate.** Useful visual reference and modular background option. Its dense Chinese vertical-city design must be adapted to Calder rather than copied literally. |
| [Free CC0 City Environment Pack](https://getassetpack.com/asset/city-environment-pack) | Individual city props: AC unit, ATM, mailbox, roadblock, dumpster, payphone, rooftop water tank, security camera, bench and streetlight | CC0 as reported by source; source archive reported as 130 MB | **Prop candidate.** Download only the required props; inspect model quality, source provenance and file sizes before importing. |
| [Mint Urban Street and City Models](https://mint.gg/free-3d-models/collection/urban-street-and-city-assets) | Select individual kiosks, buildings, bus stops and street props | Source claims CC0 and GLB; individual models have stated triangle counts | **Selective use only.** The library is mixed in style. Choose individual models that fit the grounded art direction; avoid its cyberpunk/stylised variants. |

## Priority B — Characters and animation foundations

| Candidate | Intended use | Licence / format reported by source | Evaluation decision |
|---|---|---|---|
| [MPFB — MakeHuman Plugin for Blender](https://extensions.blender.org/add-ons/mpfb/) | Generate original human base meshes, adjust proportions, create rigs and prepare character foundations | MPFB add-on source is GPL-3.0-or-later; MakeHuman core graphical assets are CC0 according to the project's licence documentation | **Preferred character foundation tool.** Generate distinct base meshes for Emerson and Diamond, then customise faces, hair, clothing, materials and details in Blender. Keep the tool's source licence separate from the exported character-asset licence. |

MPFB is a character-generation tool rather than a finished character pack. Its official documentation states that MPFB generates and rigs human meshes, and that the bundled core graphical assets are CC0 while the add-on source code is GPL. Verify any separately downloaded clothes, hair or add-on asset pack independently. Emerson and Diamond still need original final appearance, clothing, facial identity and authored acting.

## Priority C — Audio

| Candidate | Intended use | Licence / format reported by source | Evaluation decision |
|---|---|---|---|
| [BVKER Footsteps Foley Library](https://bvker.com/foley-sound-effects/) | Footsteps, doors, impacts, water and general Foley layers | Source states CC0; WAV files | **Audio candidate.** Select only relevant files, keep the included licence, edit and mix for the Calder soundscape. |

The game's signature soundtrack and important character themes should remain original Giles Tech compositions. Generic ambience and Foley can be reused when licensed.

## Priority D — Character creation software

MPFB is an open-source Blender extension rather than a downloadable character pack. Its detailed setup and export process is documented in [MPFB Character Generation Workflow](MPFB_Character_Generation_Workflow.md). MPFB 2.x requires Blender 4.2 or newer. The extension source licence and the core graphical asset licence are separate; extra asset packs require their own review.

## Asset intake status

| Candidate | Downloaded | Licence copied | Imported | Adapted | Unity tested | Android profiled |
|---|---:|---:|---:|---:|---:|---:|
| Modular Urban Apartments Facade | No | No | No | No | No | No |
| VerticalCity Streetwall | No | No | No | No | No | No |
| Free CC0 City Environment Pack | No | No | No | No | No | No |
| Mint Urban Street and City Models | No | No | No | No | No | No |
| MPFB character foundation tool | Not installed | Source licence reviewed | Not generated | No | No | No |
| BVKER Footsteps Foley Library | No | No | No | No | No | No |

## First import batch — recommended order

1. Start with a small selection of facade modules from the Modular Urban Apartments Facade candidate.
2. Add a small set of street props (bench, streetlight, AC unit, water tank and kiosk) from individually reviewed CC0 sources.
3. Add one PBR concrete/asphalt material set from a verified CC0 source.
4. Install MPFB in Blender 4.2 or newer and generate separate human base meshes for Emerson and Diamond; customise them into original characters rather than shipping generic defaults.
5. Import into separate staging/test scenes, not directly into the main Calder scene.
6. Check scale against a 1.7–1.8 m human reference, normals, UVs, material response, draw calls, rig integrity and collider setup.
7. Only after approval, replace selected procedural art-pass objects and placeholder characters in the Calder scene.
8. Keep the procedural art pass as a fallback until imported replacements pass visual and gameplay checks.

## Important restrictions and quality gates

- Search result summaries are not sufficient proof of a licence. Open the exact original asset page and preserve its licence at download time.
- CC0 does not grant trademark, privacy or personality rights over third-party names, logos or likenesses.
- Do not redistribute raw source packs. Package only the compiled game content as permitted by the relevant licence.
- No NonCommercial or unclear licence assets in a commercial release.
- Asset quality must match SUPERCELL's grounded near-future African urban direction; low-poly content is suitable for blockout or distant background only unless deliberately restyled.
- No asset has been acquired or tested as part of this shortlist.

## Additional candidates verified on 2026-12-28

| Candidate | Intended use | Licence / format reported by source | Decision |
|---|---|---|---|
| [City Props Kit 1 — Coding Creature](https://codingcreature.com/assets/city-props-kit-1/) | Street furniture, storefront details and secondary Calder props | Listing reports 130+ mid-poly models in FBX, GLB and OBJ; CC0 | **New first-batch prop candidate.** Download only selected models; inspect pivots, materials, texture sizes and mesh counts before scene use. |
| [Free CC0 City Environment Pack — itch.io](https://3dmodelscc0.itch.io/city-environment-pack) | Rooftop water tank, AC unit, mailbox, dumpster, payphone, security camera, bench and streetlight | Listing reports 11 props under CC0; archive approximately 130 MB | **Selective prop candidate.** The creator warns these are earlier-generation assets; inspect quality and optimise before use. |
| [Poly Haven](https://polyhaven.com/) | PBR surfaces, selected props and lighting HDRIs | Library states assets are CC0 | **Material/lighting source.** Select only the exact assets needed; avoid unnecessarily large textures/HDRIs on mobile. |
| [MPFB official getting-started guide](https://www.makehumancommunity.org/mpfb/docs/getting_started.html) | Generate original Emerson and Diamond base meshes and rigs | MPFB 2.x requires Blender 4.2+; core graphical assets are documented as CC0, while the add-on source is GPL | **Preferred main-character workflow.** Use as a starting point, then customise both characters and validate topology, rig, materials and performance. |

The [MPFB licence FAQ](https://static.makehumancommunity.org/mpfb/faq/is_it_really_free.html) states that the tool has no licence fee or paywall and that core graphical assets are CC0. Separately downloaded clothing, hair and other asset packs still require their own licence checks.

A library listing is not an import. No candidate in this section is marked downloaded, imported, adapted, Unity-tested or Android-profiled until the actual files and evidence are present.
