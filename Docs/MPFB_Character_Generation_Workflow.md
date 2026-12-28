# Emerson and Diamond — MPFB Character Creation Workflow

## Purpose

Use MPFB (MakeHuman Plugin for Blender) to accelerate the creation of original human base meshes and rigs for the SUPERCELL cast. MPFB is a starting point, not the final character design.

Official sources:
- Blender extension listing: https://extensions.blender.org/add-ons/mpfb/
- MPFB getting started: https://www.makehumancommunity.org/mpfb/docs/getting_started.html
- MPFB project: https://github.com/makehumancommunity/mpfb2
- MakeHuman licence explanation: https://static.makehumancommunity.org/about/license.html

MPFB 2.x requires Blender 4.2 or newer. The add-on source code is GPL-3.0-or-later. The MakeHuman project's core graphical assets are documented as CC0. Treat separately downloaded clothes, hair, body parts, materials and other asset packs according to their own licence.

## Production stages

### 1. Prepare Blender

1. Install Blender 4.2 or newer from the official Blender website.
2. Install MPFB through Blender's official Extensions platform.
3. Install only the required MakeHuman system asset packs from the official project source.
4. Keep a copy of the MPFB source licence and the licence information for each downloaded graphical asset pack.
5. Set the character scale consistently with the Unity project before generating the first mesh.

### 2. Generate separate base characters

Create separate Blender files for Emerson and Diamond. Do not duplicate one final character and merely change the outfit.

For each base:
- Generate a human mesh with MPFB.
- Select a rig suitable for the intended Unity Humanoid workflow.
- Check the rig hierarchy and rest pose.
- Apply a neutral, readable material setup.
- Save a clearly labelled source file before customisation.

### 3. Create original identities

Use Blender to create recognisable, story-consistent characters:
- Custom facial features and silhouette.
- Distinct hairstyle and hairline.
- Original clothing layers and accessories.
- Materials that fit Calder's near-future setting.
- Deliberate colour palettes that remain readable in daylight, night and interior lighting.
- Facial shape keys or compatible facial controls where the chosen rig and export pipeline support them.

The generated defaults are only base meshes. The final cast must not look like stock mannequins.

### 4. Clothing and secondary assets

- Prefer original clothing meshes made in Blender or asset packs with clear commercial-use rights.
- Verify each garment, hair, shoe and material pack independently.
- Check skinning and deformation at shoulders, elbows, hips, knees and neck.
- Avoid intersecting layers and excessive geometry.
- Keep clothing silhouettes compatible with the animation set.

### 5. Export to Unity

1. Apply a consistent scale and forward/up-axis convention.
2. Apply transforms where appropriate and check the character's origin at the feet.
3. Export FBX for the Unity Humanoid workflow, preserving the armature and required animation data.
4. Keep a separate high-quality Blender source file.
5. Import into a dedicated Unity staging folder before touching the production scene.
6. Configure the model's Rig tab as Humanoid only if the skeleton passes Unity's Avatar validation.
7. Confirm Avatar mapping, T-pose, materials, root orientation and scale.
8. Create a prefab only after the imported model passes the staging checks.

### 6. Animation integration

- Use one approved skeleton/Avatar contract for the main playable character where possible.
- Retarget compatible locomotion and general acting clips only after checking the source licence and bone mapping.
- Keep story-specific dialogue gestures, facial acting and signature Supercell ability animations bespoke.
- Connect clips to the existing player Animator contract documented in `Docs/Character_Animation_Free_Training_Pipeline.md`.
- Verify transitions, foot contact, root motion settings and mobile performance in Unity.

### 7. Mobile optimisation

- Keep the base mesh topology clean and avoid unnecessary hidden geometry.
- Use texture sizes appropriate to the camera distance and target device.
- Use LODs for distant NPCs where needed.
- Keep material count low and share materials where visually appropriate.
- Profile skinned-mesh cost, bone count, shadows and animation update cost on the target Android device.
- Do not remove visible facial detail or silhouette features without checking the actual in-game camera.

## Acceptance checklist

- [ ] Blender 4.2+ and MPFB installed from official sources.
- [ ] MPFB and every extra asset pack have licence records.
- [ ] Separate source files exist for Emerson and Diamond.
- [ ] Both characters have original facial, hair and clothing identities.
- [ ] Rig hierarchy and neutral pose are valid.
- [ ] Export scale, axis and origin are consistent.
- [ ] Unity Humanoid Avatar validates without mapping errors.
- [ ] Materials and textures render correctly in URP.
- [ ] General animation retargeting is clean.
- [ ] Dialogue and signature acting have been reviewed.
- [ ] Android performance and visual quality have been checked.

## Current status

This workflow is documented only. MPFB has not been installed in this repository workflow, and Emerson/Diamond meshes have not yet been generated, exported or tested in Unity. Do not mark the character milestone complete until the checklist has been performed and evidence is recorded.
