#!/usr/bin/env python3
"""Report model-source surface counts without modifying source assets."""
import json
import pathlib
import struct

ROOT = pathlib.Path(__file__).resolve().parents[1]
ASSETS = ROOT / "Assets" / "ThirdParty"

def read_gltf(path):
    if path.suffix.lower() == ".gltf":
        return json.loads(path.read_text(encoding="utf-8"))
    data = path.read_bytes()
    if len(data) < 20 or data[:4] != b"glTF":
        raise ValueError("invalid GLB header")
    _, version, total = struct.unpack_from("<4sII", data, 0)
    offset = 12
    while offset + 8 <= min(total, len(data)):
        length, kind = struct.unpack_from("<II", data, offset)
        offset += 8
        chunk = data[offset:offset + length]
        offset += length
        if kind == 0x4E4F534A:
            return json.loads(chunk.decode("utf-8").rstrip(" \x00"))
    raise ValueError("GLB JSON chunk not found")

print("=== GLTF/GLB mesh primitive audit ===")
for path in sorted(list(ASSETS.rglob("*.gltf")) + list(ASSETS.rglob("*.glb"))):
    try:
        doc = read_gltf(path)
        meshes = doc.get("meshes", [])
        counts = [len(mesh.get("primitives", [])) for mesh in meshes]
        mats = len(doc.get("materials", []))
        print(f"{path.relative_to(ROOT)}: meshes={len(meshes)} primitives_per_mesh={counts} materials={mats} total_primitives={sum(counts)}")
        if any(n >= 256 for n in counts):
            print("  WARNING: mesh reaches/exceeds 256 primitive surfaces")
    except Exception as exc:
        print(f"PARSE_ERROR {path.relative_to(ROOT)}: {exc}")

print("=== OBJ material-run audit ===")
for path in sorted(ASSETS.rglob("*.obj")):
    lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
    mats = [line[7:].strip() for line in lines if line.startswith("usemtl ")]
    faces = sum(line.startswith("f ") for line in lines)
    print(f"{path.relative_to(ROOT)}: material_runs={len(mats)} distinct_materials={len(set(mats))} faces={faces}")

print("=== Imported sidecars and FBX/GLB sources ===")
for suffix in (".import", ".fbx", ".glb"):
    found = sorted(ASSETS.rglob("*" + suffix))
    print(f"{suffix}: {len(found)} files")
    for path in found:
        print(path.relative_to(ROOT))
