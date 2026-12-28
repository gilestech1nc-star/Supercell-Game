# Initial Free Asset Shortlist — Calder Vertical Slice

Last reviewed: 2026-12-28

This is a curated candidate list for evaluation, not a statement that any pack has been downloaded, imported, or approved for the final build. Re-check each original page and retain its licence file when acquiring it.

## Priority A — Environment

| Candidate | Intended use | Licence / format reported by source | Evaluation decision |
|---|---|---|---|
| [Modular Urban Apartments Facade — Poly Haven](https://getassetpack.com/asset/modular_urban_apartments_facade) | Main Calder residential facades, window/door modules, trim and corners | CC0; BLEND, FBX, GLTF, USD; source listing reports 118k polygons | **First environment candidate.** Strong thematic fit. Inspect the original Poly Haven listing, split/LOD modules, reduce texture sizes for Android, and test URP material conversion. |
| [VerticalCity Streetwall — Tenement Facades](https://galbine.itch.io/verticalcity-streetwall) | Background street wall, lived-in facade dressing, AC units, laundry, pipes, tanks, awnings and signs | CC0; GLB and Blender source; source page reports real-world scale | **Secondary candidate.** Useful visual reference and modular background option. Its dense Chinese vertical-city design must be adapted to Calder rather than copied literally. |
| [Free CC0 City Environment Pack](https://getassetpack.com/asset/city-environment-pack) | Individual city props: AC unit, ATM, mailbox, roadblock, dumpster, payphone, rooftop water tank, security camera, bench and streetlight | CC0 as reported by source; source archive reported as 130 MB | **Prop candidate.** Download only the required props; inspect model quality, source provenance and file sizes before importing. |
| [Mint Urban Street and City Models](https://mint.gg/free-3d-models/collection/urban-street-and-city-assets) | Select individual kiosks, buildings, bus stops and street props | Source claims CC0 and GLB; individual models have stated triangle counts | **Selective use only.** The library is mixed in style. Choose individual models that fit the grounded art direction; avoid its cyberpunk/stylised variants. |
| [FPS Buildings Environment Kit](https://github.com/petroulacl/fps-buildings-env-kit) | Modular buildings, roads, vegetation, skyboxes and PBR ground materials | Repository describes a collection of CC0 assets sourced from multiple creators | **Convenience collection, not blanket approval.** Audit every upstream component and its original licence; preserve upstream credits and licence texts. |

## Priority B — Characters and animation foundations

| Candidate | Intended use | Licence / format reported by source | Evaluation decision |
|---|---|---|---|
| [OpenGame Characters and Animations](https://opengame.io/gcd) | Search for compatible rigged base characters and general non-combat acting/locomotion foundations | Site states assets can be used in games, including commercial games, but raw files must not be redistributed as a library or asset pack | **Evaluate for prototype/retargeting only.** Inspect the exact character and animation before selection. Emerson and Diamond still need original final appearance, clothing, facial identity and authored acting. |

No character pack is approved for final use yet. Do not choose a character solely because it is easy to download. The final cast must be visually consistent, distinct and appropriate to the story.

## Priority C — Audio

| Candidate | Intended use | Licence / format reported by source | Evaluation decision |
|---|---|---|---|
| [BVKER Footsteps Foley Library](https://bvker.com/foley-sound-effects/) | Footsteps, doors, impacts, water and general Foley layers | Source states CC0; WAV files | **Audio candidate.** Select only relevant files, keep the included licence, edit and mix for the Calder soundscape. |

The game's signature soundtrack and important character themes should remain original Giles Tech compositions. Generic ambience and Foley can be reused when licensed.

## Asset intake status

| Candidate | Downloaded | Licence copied | Imported | Adapted | Unity tested | Android profiled |
|---|---:|---:|---:|---:|---:|---:|
| Modular Urban Apartments Facade | No | No | No | No | No | No |
| VerticalCity Streetwall | No | No | No | No | No | No |
| Free CC0 City Environment Pack | No | No | No | No | No | No |
| Mint Urban Street and City Models | No | No | No | No | No | No |
| FPS Buildings Environment Kit | No | No | No | No | No | No |
| OpenGame Characters and Animations | No | No | No | No | No | No |
| BVKER Footsteps Foley Library | No | No | No | No | No | No |

## First import batch — recommended order

1. Start with a small selection of facade modules from the Modular Urban Apartments Facade candidate.
2. Add a small set of street props (bench, streetlight, AC unit, water tank and kiosk) from individually reviewed CC0 sources.
3. Add one PBR concrete/asphalt material set from a verified CC0 source.
4. Import into a separate staging/test scene, not directly into the main Calder scene.
5. Check scale against a 1.7–1.8 m human reference, normals, UVs, material response, draw calls and collider setup.
6. Only after approval, replace selected procedural art-pass objects in the Calder scene.
7. Keep the procedural art pass as a fallback until the imported replacement passes visual and gameplay checks.

## Important restrictions and quality gates

- Search result summaries are not sufficient proof of a licence. Open the exact original asset page and preserve its licence at download time.
- CC0 does not grant trademark, privacy or personality rights over third-party names, logos or likenesses.
- Do not redistribute raw source packs. Package only the compiled game content as permitted by the relevant licence.
- No NonCommercial or unclear licence assets in a commercial release.
- Asset quality must match SUPERCELL's grounded near-future African urban direction; low-poly content is suitable for blockout or distant background only unless deliberately restyled.
- No asset has been acquired or tested as part of this shortlist.
