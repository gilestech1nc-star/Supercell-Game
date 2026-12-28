# 3D Asset Import and Character Production Pipeline

## What this adds

- `Tools/Blender/generate_calder_characters.py` generates original rigged starter characters for Emerson, Diamond, Lawrencia, Mary-Ann, Tony, Patrick, Patrice, Hubert and Harrison, each with basic Idle, Walk, Run, Jump, Pulse and Talk clips. It also exports optional FBX prop source variants.
- The Blender script requires Blender 4.2+ and exports to `~/SUPERCELL_Character_Exports`.
- Copy all nine character FBX files into `Assets/ThirdParty/Characters/GameReady/`. The six static Calder OBJ props are already committed in the Unity staging folder; no Blender export is required for those.
- Keep the Blender-exported prop FBX variants as optional editable alternatives. Do not copy them beside the committed OBJ files unless intentionally replacing/comparing the same asset.
- `Assets/Editor/SupercellAssetImportPipeline.cs` configures staged FBX files for Unity, creates character prefabs from valid Humanoid Avatar imports, and validates the results.

## Character model quality boundary

The generated characters are original, rigged low-poly starter models with distinct clothing palettes, Humanoid skeletons and simple blocking clips for idle, walk, run, jump, pulse and talk. They are not final cinematic-quality characters. They do not include authored facial expressions, lip sync, polished skin/hair shaders, final clothing simulation or finished performance animation. The purpose is to replace the capsule placeholders with real rigged human meshes early, then iterate art and animation in Blender.

## Unity steps

1. Import the repository into the Unity 6.7 LTS URP project and wait for compilation.
2. Run **Tools → SUPERCELL → Prepare Asset Staging Folders**.
3. Run the Blender script in Blender 4.2+ to generate the two rigged character FBX files and their starter clips.
4. Copy `Emerson.fbx` and `Diamond.fbx` into `Assets/ThirdParty/Characters/GameReady/`; preserve the generated `*_Source.blend` files outside the Unity runtime folders as editable source. The six static Calder OBJ props are already committed; no Blender export is required for those.
5. Update `Assets/ThirdParty/ASSET_REGISTER.md` with the generated source, author (Giles Tech procedural source), date, and modifications. These are original project-generated assets, not third-party packs.
6. Run **Tools → SUPERCELL → Import And Configure Staged Assets**.
7. Run **Tools → SUPERCELL → Build Character Prefabs**.
8. Run **Tools → SUPERCELL → Validate Character Imports**.
9. Rebuild the Calder scene. If the character prefabs exist, the scene builder uses them automatically; otherwise it retains its capsule fallback.
10. Inspect Humanoid Avatar mapping, imported Idle/Walk/Run/Jump/Pulse/Talk clips, scale, facing direction, foot contact, lighting and collider fit in Unity.

## Scene integration

- Emerson prefab: `Assets/Prefabs/Characters/Emerson.prefab`
- Diamond prefab: `Assets/Prefabs/Characters/Diamond.prefab`
- Environment props: committed OBJ models under `Assets/ThirdParty/Environment/StreetProps/`, with generated prefabs under `Assets/Prefabs/Environment/`

The scene builder keeps CharacterController and interaction colliders on separate gameplay roots. Imported visual meshes are children and must not add competing physics colliders.

## Compile, scene and Android test gates

After importing:
- Resolve every red Console error before generating scenes.
- Run the Main Menu builder and validator.
- Run the Calder Vertical Slice builder and validator.
- Run the Calder District Art Pass and its validator.
- Add MainMenu first and Calder_Vertical_Slice second to Build Profiles.
- Play Mode: movement, camera, Diamond interaction, dialogue lock, mission sequence, pulse, checkpoint save/restore, pause and app-focus checks.
- Android: build a development APK, install it, and test touch input, safe areas, memory, thermal behaviour and frame pacing on a physical device.

## Limitations

This workflow generates source FBX files only when run in Blender and imports them only when run in Unity. GitHub commits of scripts do not mean the FBX files have been generated, imported, compiled or tested. The Android build must be made and installed locally before it can be marked verified.

## Committed static environment models

Six original OBJ props are already committed and can be imported directly by Unity from `Assets/ThirdParty/Environment/StreetProps/`:

- `Calder_Kiosk_07.obj`
- `Calder_Transit_Bench.obj`
- `Calder_Streetlight.obj`
- `Calder_Planter.obj`
- `Calder_Rooftop_AC.obj`
- `Calder_Water_Tank.obj`
- Shared material library: `Calder_Props.mtl`

These are original Giles Tech low-poly starter props, not third-party downloads. They are committed and ready for Unity's OBJ importer, but still require visual inspection, material verification, pivot/scale review and scene placement. The Blender generator also exports FBX variants; do not import duplicate FBX and OBJ copies with the same names unless intentionally comparing them.

After Unity imports the OBJ files, run **Tools → SUPERCELL → Import And Configure Staged Assets**, **Build Environment Prop Prefabs**, and **Validate Environment Prop Imports**.

## Automatic Calder prop integration

When the environment prefabs exist, **Tools → SUPERCELL → Build Calder District Art Pass** uses the imported planter, bench and streetlight models in their repeated street positions. It also places the kiosk, rooftop AC unit and water tank at authored district positions. If a prefab is missing, the art pass retains its procedural fallback for the repeated planter/bench/streetlight details. Run **Validate Calder Art Pass** after rebuilding; it checks expected imported prop instance counts for every prefab that is present.

Build environment prop prefabs before running the art pass. If you create the art pass first, rerun it after the prefab import so the imported assets replace the matching procedural details.

## Dialogue gesture integration

The Blender generator creates a simple `Talk` blocking clip for both characters. The Unity import pipeline includes it as a Talk-trigger state when present. `DialogueAnimationCue` listens to `DialogueManager.LineChanged` and triggers only the character whose configured speaker ID matches the active line (`EMERSON` or `DIAMOND`). This is a simple gesture cue, not lip-sync or facial performance animation. The character import validator checks for the Talk clip, Humanoid Avatar, Animator Controller and cue component.

## Optional GitHub-hosted Blender generation

The repository includes `.github/workflows/generate-blender-assets.yml`. It downloads the official Blender 4.2.0 archive on a GitHub-hosted runner, runs the committed generator, checks that all nine roster FBX files exist, and uploads the output as a 14-day artifact named `supercell-blender-assets`.

To run it manually, open the repository's **Actions** tab, choose **Generate SUPERCELL Blender Assets**, and select **Run workflow** on `main`. If the run succeeds, download the artifact and copy all nine character FBX files into `Assets/ThirdParty/Characters/GameReady/`. The OBJ environment props are already committed, so the optional FBX prop variants are not required.

The earlier successful workflow artifact contained validated Emerson and Diamond assets. The expanded nine-character workflow must complete successfully before the full roster is considered generated and validated. The FBX round-trip checks are Blender checks, not Unity import or Humanoid Avatar checks.
