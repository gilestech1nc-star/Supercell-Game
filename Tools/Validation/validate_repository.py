#!/usr/bin/env python3
"""Static repository sanity checks. This is not a Unity compiler."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
ROSTER = ("Emerson", "Diamond", "Lawrencia", "Mary-Ann", "Tony", "Patrick", "Patrice", "Hubert", "Harrison")

def strip_csharp_literals_and_comments(source):
    out = []
    i = 0
    state = "code"
    while i < len(source):
        ch = source[i]
        nxt = source[i + 1] if i + 1 < len(source) else ""
        if state == "code":
            if ch == "/" and nxt == "/":
                state = "line"
                out.extend("  ")
                i += 2
                continue
            if ch == "/" and nxt == "*":
                state = "block"
                out.extend("  ")
                i += 2
                continue
            if ch == '"' or (ch in "@$" and (nxt == '"' or (nxt in "@$" and i + 2 < len(source) and source[i + 2] == '"'))):
                if ch == '"':
                    state = "string"
                    out.append(" ")
                    i += 1
                else:
                    quote_index = i + (2 if nxt in "@$" and i + 2 < len(source) and source[i + 2] == '"' else 1)
                    state = "verbatim" if "@" in source[i:quote_index] else "string"
                    out.extend(" " * (quote_index - i + 1))
                    i = quote_index + 1
                continue
            if ch == "'":
                state = "char"
                out.append(" ")
                i += 1
                continue
            out.append(ch)
            i += 1
        elif state == "line":
            if ch == "\n":
                state = "code"
                out.append("\n")
            else:
                out.append(" ")
            i += 1
        elif state == "block":
            if ch == "*" and nxt == "/":
                out.extend("  ")
                i += 2
                state = "code"
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
        elif state in ("string", "char"):
            terminator = '"' if state == "string" else "'"
            if ch == "\\":
                out.extend("  ")
                i += 2
            elif ch == terminator:
                out.append(" ")
                i += 1
                state = "code"
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
        elif state == "verbatim":
            if ch == '"' and nxt == '"':
                out.extend("  ")
                i += 2
            elif ch == '"':
                out.append(" ")
                i += 1
                state = "code"
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
    return "".join(out)

def check_braces(path, source):
    clean = strip_csharp_literals_and_comments(source)
    stack = []
    pairs = {")": "(", "]": "[", "}": "{"}
    for line_no, ch in enumerate(clean, 1):
        if ch in "([{":
            stack.append((ch, line_no))
        elif ch in ")]}":
            if not stack or stack[-1][0] != pairs[ch]:
                raise ValueError(f"{path}:{line_no}: unmatched {ch}")
            stack.pop()
    if stack:
        ch, line_no = stack[-1]
        raise ValueError(f"{path}:{line_no}: unclosed {ch}")

def main():
    errors = []
    required = (ROOT / "ProjectSettings/ProjectVersion.txt", ROOT / "Packages/manifest.json")
    for path in required:
        if not path.is_file():
            errors.append(f"Missing Unity project marker: {path.relative_to(ROOT)}")

    editor_files = sorted((ROOT / "Assets/Editor").glob("*.cs"))
    if not editor_files:
        errors.append("No Unity Editor scripts found.")
    for path in editor_files:
        source = path.read_text(encoding="utf-8")
        try:
            check_braces(path.relative_to(ROOT), source)
        except ValueError as exc:
            errors.append(str(exc))
        if "#if UNITY_EDITOR" not in source or "#endif" not in source:
            errors.append(f"{path.relative_to(ROOT)} is not guarded by UNITY_EDITOR.")

    generator = (ROOT / "Tools/Blender/generate_calder_characters.py").read_text(encoding="utf-8")
    validator = (ROOT / "Tools/Blender/validate_calder_exports.py").read_text(encoding="utf-8")
    importer = (ROOT / "Assets/Editor/SupercellAssetImportPipeline.cs").read_text(encoding="utf-8")
    for name in ROSTER:
        if f'"{name}"' not in generator:
            errors.append(f"Blender generator is missing roster member {name}.")
        if f'"{name}"' not in validator:
            errors.append(f"Blender validator is missing roster member {name}.")
        if f'"{name}"' not in importer:
            errors.append(f"Unity importer is missing roster member {name}.")

    manifest = ROOT / "Packages/manifest.json"
    if manifest.exists():
        import json
        try:
            data = json.loads(manifest.read_text(encoding="utf-8"))
            if "com.unity.ugui" not in data.get("dependencies", {}):
                errors.append("Unity package manifest is missing com.unity.ugui.")
        except json.JSONDecodeError as exc:
            errors.append(f"Packages/manifest.json is invalid JSON: {exc}")

    if errors:
        print("SUPERCELL STATIC CHECK FAILED")
        for error in errors:
            print(" - " + error)
        return 1
    print(f"SUPERCELL static checks passed: {len(editor_files)} Editor C# files, project markers, package manifest and {len(ROSTER)} character roster entries.")
    print("This check does not compile C# or run Unity.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
