# Calder District Art Pass

## Goal
The Calder opening route should read as a coherent, lived-in near-future neighbourhood rather than an unadorned greybox. This Editor-generated art pass adds layered facade detail, window recesses, balconies, roof parapets and utility equipment, a small market frontage, transit shelter glazing and signage, planters, street trees, benches, bins, street lighting, overhead utility lines, curbs and road markings.

The art pass uses a small shared material palette and combines static decorative meshes by material. Existing gameplay objects, mission triggers, colliders, player, camera, signal receivers and NPC placeholders are left in place.

## Build order
1. Open the Unity 6.7 LTS project and resolve the URP package.
2. Run **Tools → SUPERCELL → Build Calder Vertical Slice** to create the base route.
3. Open `Assets/Scenes/Calder_Vertical_Slice.unity`.
4. Run **Tools → SUPERCELL → Build Calder District Art Pass**.
5. Run **Tools → SUPERCELL → Validate Calder Art Pass**.
6. Run **Tools → SUPERCELL → Validate Calder Vertical Slice**.
7. Inspect the full route in Scene and Game view. Check that the apartment remains clear, the street is navigable, Diamond remains visible at the meeting point and the signal landmarks are not obscured.

The art pass can be rebuilt: it replaces only its own generated `CALDER DISTRICT ART PASS` root. It does not intentionally replace gameplay systems.

## Visual direction
- Warm, weathered plaster and concrete with dark painted-metal framing.
- Recessed blue-green glazing and restrained warm interior practical lights.
- Small everyday details: benches, bins, planters, street trees, a local kiosk and public-transit information.
- Rooftop water/service equipment and overhead utility lines to establish a layered skyline.
- Cyan remains reserved for the Supercell signal language and a few public information accents.
- Avoid generic cyberpunk clutter, excessive neon, random floating symbols and unreadable fake microtext.

## Performance and quality gates
- Decorative static geometry is combined into shared-material mesh groups to reduce renderer count.
- The art pass currently uses procedural geometry and simple material colours. It does not include final PBR texture sets, decals, baked lightmaps, LOD meshes, reflection probes, animated crowds or final photogrammetry-quality assets.
- Review combined mesh bounds, back-face visibility, normals, material shader compatibility and sign legibility in Unity.
- Profile CPU/GPU frame time, memory, overdraw and thermal behaviour on a representative Android device. Do not infer performance from Editor view.
- Add occlusion and LOD only after measuring the actual camera route and device budget.
- Check that the road overlay does not cover the apartment floor, that street props do not block the critical route and that the camera does not clip through added facade details.

## Validation truth
This is source-level Editor tooling. It has been committed but has not yet been executed in Unity. It is not proof of a final production environment or playable build. The Editor-generated result must be inspected, compiled, validated and tested on Android. Replace any procedural elements that fail the final art-quality bar with authored, optimised original assets.


## Source-review corrections

- Combined-mesh index format is now selected from the sum of the actual source mesh vertex counts, rather than an estimated fixed count per instance. This avoids an incorrect 16-bit/32-bit decision when batches contain different mesh types.
- Street-tree canopy spheres now convert the requested world-space diameter to Unity's built-in sphere scale correctly. This prevents each canopy element from being twice the intended diameter.
- These are source-level corrections only. Rebuild the art pass in Unity and inspect canopy scale, mesh bounds and the complete route before approving the scene.


## Validator coverage update

The art-pass validator now reports combined mesh group, vertex, triangle and sign-label totals. It also checks merged submesh expectations, negligible mesh bounds and the requirement for 32-bit indices when a combined mesh exceeds the 16-bit vertex range. Warnings are distinct from structural errors; passing the validator still does not replace visual review or device profiling.
