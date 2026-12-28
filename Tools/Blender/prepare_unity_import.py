# Prepare validated SUPERCELL FBX files in the exact Unity project folder layout.
import json, os, shutil

OUT = os.path.join(os.path.expanduser("~"), "SUPERCELL_Character_Exports")
UNITY_ROOT = os.path.join(OUT, "UnityImport")
CHARACTERS = ("Emerson", "Diamond", "Lawrencia", "Mary-Ann", "Tony", "Patrick", "Patrice", "Hubert", "Harrison")
PROPS = ("Calder_Kiosk_07", "Calder_Transit_Bench", "Calder_Streetlight", "Calder_Planter", "Calder_Rooftop_AC", "Calder_Water_Tank")

def copy_checked(name, destination):
    source = os.path.join(OUT, name + ".fbx")
    if not os.path.isfile(source) or os.path.getsize(source) < 1024:
        raise RuntimeError("Missing or invalid generated FBX: " + source)
    os.makedirs(destination, exist_ok=True)
    target = os.path.join(destination, name + ".fbx")
    shutil.copy2(source, target)
    if os.path.getsize(target) != os.path.getsize(source):
        raise RuntimeError("Copy verification failed for " + name)
    return target

def main():
    manifest_path = os.path.join(OUT, "SUPERCELL_Asset_Validation.json")
    if not os.path.isfile(manifest_path):
        raise RuntimeError("Run validate_calder_exports.py before preparing Unity import files.")
    with open(manifest_path, "r", encoding="utf-8") as handle:
        manifest = json.load(handle)
    validated = {entry["name"] for entry in manifest.get("characters", [])}
    missing = [name for name in CHARACTERS if name not in validated]
    if missing:
        raise RuntimeError("Validation manifest is missing characters: " + ", ".join(missing))

    character_dir = os.path.join(UNITY_ROOT, "Assets", "ThirdParty", "Characters", "GameReady")
    prop_dir = os.path.join(UNITY_ROOT, "Assets", "ThirdParty", "Environment", "StreetProps")
    copied = [copy_checked(name, character_dir) for name in CHARACTERS]
    copied += [copy_checked(name, prop_dir) for name in PROPS]

    readme = """SUPERCELL Unity import pack

1. Extract this artifact.
2. Open your Unity project folder.
3. Copy the contents of UnityImport/ into the Unity project root and merge the Assets folder.
4. In Unity, wait for asset import to finish.
5. Run Tools > SUPERCELL > Import And Configure Staged Assets.
6. Run Tools > SUPERCELL > Build Environment Prop Prefabs.
7. Run Tools > SUPERCELL > Build Character Prefabs.
8. Run Tools > SUPERCELL > Validate Character Imports and Validate Environment Prop Imports.

The FBX files are Blender round-trip validated. Unity Humanoid Avatar validity, materials, scale, scene appearance and runtime animation still require Unity Editor validation. SourceBlendFiles is optional source material.
"""
    with open(os.path.join(UNITY_ROOT, "README.txt"), "w", encoding="utf-8") as handle:
        handle.write(readme)

    source_dir = os.path.join(OUT, "SourceBlendFiles")
    os.makedirs(source_dir, exist_ok=True)
    for name in CHARACTERS + PROPS:
        source = os.path.join(OUT, name + "_Source.blend")
        if os.path.isfile(source):
            shutil.copy2(source, os.path.join(source_dir, os.path.basename(source)))

    print("[SUPERCELL] Unity import staging passed: " + str(len(copied)) + " FBX files.")
    print("[SUPERCELL] Unity project root payload: " + UNITY_ROOT)

if __name__ == "__main__":
    main()
