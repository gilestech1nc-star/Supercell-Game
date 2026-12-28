# SUPERCELL Blender FBX round-trip validator
# Blender 4.2+ | Imports exported character FBX files into a clean scene.
import bpy
import json
import os

OUT = os.path.join(os.path.expanduser("~"), "SUPERCELL_Character_Exports")
CHARACTERS = ("Emerson", "Diamond", "Lawrencia", "Mary-Ann", "Tony", "Patrick", "Patrice", "Hubert", "Harrison")
PROPS = (
    "Calder_Kiosk_07",
    "Calder_Transit_Bench",
    "Calder_Streetlight",
    "Calder_Planter",
    "Calder_Rooftop_AC",
    "Calder_Water_Tank",
)

def ensure_fbx_importer():
    try:
        bpy.ops.preferences.addon_enable(module="io_scene_fbx")
    except Exception as exc:
        print("FBX importer enable note:", exc)
    if not hasattr(bpy.ops.import_scene, "fbx"):
        raise RuntimeError("Blender FBX importer is unavailable; cannot validate character exports.")

def validate_character(name):
    path = os.path.join(OUT, name + ".fbx")
    if not os.path.isfile(path) or os.path.getsize(path) < 4096:
        raise RuntimeError(name + " FBX is missing or unexpectedly small: " + path)

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=path, use_anim=True)

    armatures = [obj for obj in bpy.context.scene.objects if obj.type == "ARMATURE"]
    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    if not armatures:
        raise RuntimeError(name + " FBX imported without an armature.")
    if not meshes:
        raise RuntimeError(name + " FBX imported without a mesh.")

    bone_count = max(len(obj.data.bones) for obj in armatures)
    if bone_count < 15:
        raise RuntimeError(name + " rig has only " + str(bone_count) + " bones; expected a usable humanoid starter rig.")

    armature_set = set(armatures)
    skinned_meshes = [
        mesh for mesh in meshes
        if any(mod.type == "ARMATURE" and mod.object in armature_set for mod in mesh.modifiers)
        and len(mesh.vertex_groups) >= 8
    ]
    if not skinned_meshes:
        raise RuntimeError(name + " has no mesh with vertex groups and an armature deformation modifier.")

    actions = [action.name for action in bpy.data.actions]
    expected_actions = ("Idle", "Walk", "Run", "Jump", "Pulse", "Talk")
    missing_actions = [
        expected for expected in expected_actions
        if not any(expected.lower() in action.lower() for action in actions)
    ]
    if missing_actions:
        raise RuntimeError(name + " FBX is missing expected animation actions: " + ", ".join(missing_actions) +
                           ". Imported actions: " + ", ".join(actions))

    result = {
        "name": name,
        "fbx_bytes": os.path.getsize(path),
        "armature_count": len(armatures),
        "mesh_count": len(meshes),
        "bone_count": bone_count,
        "skinned_mesh_count": len(skinned_meshes),
        "animation_actions": actions,
    }
    print("[SUPERCELL FBX VALIDATION PASS]", json.dumps(result, sort_keys=True))
    return result

def main():
    ensure_fbx_importer()
    os.makedirs(OUT, exist_ok=True)
    results = {"characters": [], "props": []}

    for name in CHARACTERS:
        results["characters"].append(validate_character(name))

    for name in PROPS:
        path = os.path.join(OUT, name + ".fbx")
        if not os.path.isfile(path) or os.path.getsize(path) < 1024:
            raise RuntimeError("Expected environment prop FBX is missing or unexpectedly small: " + path)
        results["props"].append({"name": name, "fbx_bytes": os.path.getsize(path)})

    manifest_path = os.path.join(OUT, "SUPERCELL_Asset_Validation.json")
    with open(manifest_path, "w", encoding="utf-8") as handle:
        json.dump(results, handle, indent=2)
    print("[SUPERCELL] All character FBX round-trip checks and six prop file checks passed.")
    print("[SUPERCELL] Validation manifest:", manifest_path)

if __name__ == "__main__":
    main()
