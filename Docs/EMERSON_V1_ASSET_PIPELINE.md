# Emerson V1 — private source and character pipeline

## Source custody
- Source filename: `hy3d-model.glb`.
- Local private archive: `private_refs/hy3d-model-source.glb`.
- Private portrait: `private_refs/emerson_front.png`.
- Generated output target: `assets/characters/emerson/emerson.glb`.
- `private_refs/` is gitignored. Never commit source photos, scans, or private reference files.
- Only reviewed derived game assets may enter the public repository.

## Source geometry inspection
| Property | Result |
|---|---:|
| Mesh objects | 1 |
| Vertices | 10,002 |
| Triangles | 20,000 |
| Boundary/non-manifold edges | 0 |
| Watertight | Yes |
| Winding consistent | Yes |
| Connected components | 1 |
| Euler characteristic | 2 |
| UV layers | 0 |
| Bones | 0 |
| Materials | 0 |
| Bounds (X, Y, Z) | 1.3031 × 1.9612 × 0.3530 source units |
| Long axis | Y |
| Assumed front | +Z (verify in Blender before texture approval) |

The source is one closed humanoid mesh in an A-like pose. Scale has not been calibrated to a real-world measurement. No decimation is applied yet: 10k vertices is already modest for a mobile hero and face silhouette should be preserved.

## Build script
`tools/blender/emerson_texture_rig.py` targets Blender 4.5.x. It imports the private source, preserves original objects in the local Blender scene, creates a working copy, unwraps the body, creates separate skin/hair/eye/suit/gold/cyan material slots, applies a first-pass front portrait projection to front-facing head polygons, builds a separate fitted surface shell, adds a humanoid armature with automatic weights, and creates starter blocking actions (idle, walk, run, jump, dodge, punch, lightning skill, ultimate, victory).

Run from repository root after placing the private inputs:
```text
private_refs/
  hy3d-model-source.glb
  emerson_front.png
```
```bash
blender --background --python tools/blender/emerson_texture_rig.py
```

## Important limitations
- The front portrait projection is only a first pass. One front photo cannot provide reliable side/profile likeness or a proper multi-view PBR face texture.
- The current suit shell is a fitted surface duplicate with a navy material; cyan/gold trim, E emblem, gloves/boots details and final garment paneling still need modelling and visual review.
- Automatic weights and generated blocking actions are not approved until shoulder/elbow/wrist/hip/knee/ankle deformation, foot contact, animation blending and root motion are tested.
- The current pipeline does not yet generate curly hair cards/strands, LOD1, calibrated normal/roughness maps, or verified face close-up renders.
- Do not claim Emerson playable or realistic until Blender output is generated, inspected, imported into Godot and tested in the Android build.

## Acceptance gates
1. Run Blender 4.5.x and fix import/script errors.
2. Capture correct front/side/back and face-close-up renders.
3. Inspect front projection stretch; request left three-quarter, right three-quarter and side-profile photos before approving full likeness.
4. Inspect weights and all listed animations.
5. Add hair geometry, suit accents and emblem; create conservative LOD1.
6. Import in Godot 4.5.1; prove lobby hero selection and battle character.
7. Green Android CI and attach APK/screenshots/FPS evidence.
