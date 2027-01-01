# SUPERCELL — Development progress

## Emerson V1 asset milestone
- [x] Confirm private source GLB is present in the conversation workspace.
- [x] Inspect source mesh topology and bounds (10,002 vertices, 20,000 triangles, watertight, one connected component).
- [x] Add `private_refs/` to `.gitignore`.
- [x] Add Blender 4.5.x local pipeline for UV/material/rig/blocking animation generation.
- [x] Add source-custody and acceptance documentation.
- [ ] Run Blender pipeline and validate generated GLB (Blender executable unavailable in current build environment).
- [ ] Inspect UVs and front portrait projection; no texture-stretch approval yet.
- [ ] Add and inspect curly hair geometry/cards and GilesTech cyan/gold suit details/E emblem.
- [ ] Validate skin weights, animation blending, foot contact and LODs.
- [ ] Import Emerson into Godot lobby and battle scenes.
- [ ] Android CI APK, screenshots and device performance evidence.

## Current evidence
- Source mesh: 1 mesh, 10,002 vertices, 20,000 triangles, watertight, consistent winding, zero non-manifold edges, no UVs, no bones, no materials.
- Source bounds: X 1.3031, Y 1.9612, Z 0.3530 (source units; scale not calibrated).
- Private source and portrait are not committed.
- Branch: `emerson-v1-work`.
- This milestone is in progress. No claim of finished rig, finished likeness, or playable Emerson is made.
