#if UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using UnityEditor;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Audits imported third-party assets for basic mobile-readiness signals and nearby licence files.
    /// This is a screening report, not legal approval or a substitute for visual/device testing.
    /// </summary>
    public static class SupercellThirdPartyAssetAudit
    {
        private const string AssetRoot = "Assets/ThirdParty";
        private const string ReportPath = AssetRoot + "/ASSET_AUDIT_REPORT.md";

        [MenuItem("Tools/SUPERCELL/Audit Third-Party Assets")]
        public static void RunAudit()
        {
            if (!AssetDatabase.IsValidFolder(AssetRoot))
            {
                EditorUtility.DisplayDialog("SUPERCELL Asset Audit",
                    "The Assets/ThirdParty folder is missing. Create it before importing external asset packs.", "OK");
                return;
            }

            string[] guids = AssetDatabase.FindAssets("", new[] { AssetRoot });
            var paths = guids.Select(AssetDatabase.GUIDToAssetPath)
                .Where(p => !string.IsNullOrEmpty(p) && !AssetDatabase.IsValidFolder(p))
                .Where(p => !string.Equals(p, ReportPath, StringComparison.OrdinalIgnoreCase))
                .Distinct().OrderBy(p => p, StringComparer.OrdinalIgnoreCase).ToArray();

            int modelFiles = 0, meshes = 0, vertices = 0, textures = 0, largeTextures = 0;
            int materials = 0, audioFiles = 0, animationClips = 0, prefabs = 0;
            var warnings = new List<string>();
            var rows = new List<string>();

            foreach (string path in paths)
            {
                string lower = path.ToLowerInvariant();
                if (lower.EndsWith(".fbx") || lower.EndsWith(".obj") || lower.EndsWith(".blend") ||
                    lower.EndsWith(".dae") || lower.EndsWith(".gltf") || lower.EndsWith(".glb"))
                    modelFiles++;

                UnityEngine.Object[] loaded = AssetDatabase.LoadAllAssetsAtPath(path);
                foreach (UnityEngine.Object item in loaded)
                {
                    Mesh mesh = item as Mesh;
                    if (mesh != null)
                    {
                        meshes++;
                        vertices += mesh.vertexCount;
                        if (mesh.vertexCount > 100000)
                            warnings.Add("High vertex count (" + mesh.vertexCount + "): " + path);
                    }

                    Texture2D texture = item as Texture2D;
                    if (texture != null)
                    {
                        textures++;
                        TextureImporter importer = AssetImporter.GetAtPath(path) as TextureImporter;
                        int maxSize = importer != null ? importer.maxTextureSize : Mathf.Max(texture.width, texture.height);
                        if (maxSize > 2048 || Mathf.Max(texture.width, texture.height) > 4096)
                        {
                            largeTextures++;
                            warnings.Add("Large texture; inspect compression and target size (" +
                                texture.width + "x" + texture.height + "): " + path);
                        }
                    }

                    if (item is Material) materials++;
                    if (item is AudioClip) audioFiles++;
                    if (item is AnimationClip) animationClips++;
                    if (item is GameObject && lower.EndsWith(".prefab")) prefabs++;
                }

                if (lower.EndsWith(".fbx") || lower.EndsWith(".obj") || lower.EndsWith(".blend") ||
                    lower.EndsWith(".dae") || lower.EndsWith(".gltf") || lower.EndsWith(".glb") ||
                    lower.EndsWith(".png") || lower.EndsWith(".jpg") || lower.EndsWith(".jpeg") ||
                    lower.EndsWith(".tga") || lower.EndsWith(".wav") || lower.EndsWith(".mp3") ||
                    lower.EndsWith(".ogg") || lower.EndsWith(".prefab"))
                    rows.Add("- " + path);
            }

            string[] licenceFiles = Directory.Exists(AssetRoot)
                ? Directory.GetFiles(AssetRoot, "*", SearchOption.AllDirectories)
                    .Where(p => IsLicenceOrReadme(Path.GetFileName(p)))
                    .Select(p => p.Replace('\\', '/')).OrderBy(p => p, StringComparer.OrdinalIgnoreCase).ToArray()
                : Array.Empty<string>();

            if (paths.Length == 0)
                warnings.Add("No third-party asset files found. This is expected until the first pack is imported.");
            if (paths.Length > 0 && licenceFiles.Length == 0)
                warnings.Add("No LICENSE/LICENCE/COPYING/README file found under Assets/ThirdParty. Verify and preserve the source licence before use.");

            var report = new StringBuilder();
            report.AppendLine("# SUPERCELL Third-Party Asset Audit");
            report.AppendLine();
            report.AppendLine("> Generated by Tools → SUPERCELL → Audit Third-Party Assets. This is a technical screening report, not legal approval.");
            report.AppendLine();
            report.AppendLine("## Summary");
            report.AppendLine();
            report.AppendLine("- Files scanned: " + paths.Length);
            report.AppendLine("- Model files: " + modelFiles);
            report.AppendLine("- Meshes found: " + meshes);
            report.AppendLine("- Total mesh vertices (sum of imported meshes): " + vertices);
            report.AppendLine("- Textures: " + textures);
            report.AppendLine("- Large texture warnings: " + largeTextures);
            report.AppendLine("- Materials: " + materials);
            report.AppendLine("- Audio clips: " + audioFiles);
            report.AppendLine("- Animation clips: " + animationClips);
            report.AppendLine("- Prefabs: " + prefabs);
            report.AppendLine("- Licence/readme files: " + licenceFiles.Length);
            report.AppendLine();
            report.AppendLine("## Licence and readme files");
            report.AppendLine();
            if (licenceFiles.Length == 0) report.AppendLine("- None found.");
            else foreach (string file in licenceFiles) report.AppendLine("- " + file);
            report.AppendLine();
            report.AppendLine("## Technical warnings");
            report.AppendLine();
            if (warnings.Count == 0) report.AppendLine("- No automated screening warnings.");
            else foreach (string warning in warnings) report.AppendLine("- " + warning);
            report.AppendLine();
            report.AppendLine("## Candidate asset files");
            report.AppendLine();
            if (rows.Count == 0) report.AppendLine("- No candidate model, texture, audio or prefab files found.");
            else foreach (string row in rows) report.AppendLine(row);
            report.AppendLine();
            report.AppendLine("## Required manual checks");
            report.AppendLine();
            report.AppendLine("- Confirm each asset's exact source page, creator, licence version and commercial-use permission in ASSET_REGISTER.md.");
            report.AppendLine("- Check attribution, share-alike, redistribution, modification and AI-training restrictions.");
            report.AppendLine("- Review model scale, topology, UVs, normals, rig, animation retargeting and material/shader compatibility.");
            report.AppendLine("- Check texture compression, mipmaps, audio import settings, LODs, colliders and draw calls.");
            report.AppendLine("- Open the asset in the target scene, visually inspect it and profile on a physical Android device.");
            report.AppendLine("- Do not treat this report as proof of licence compliance or acceptable runtime performance.");

            File.WriteAllText(ReportPath, report.ToString(), new UTF8Encoding(false));
            AssetDatabase.ImportAsset(ReportPath, ImportAssetOptions.ForceUpdate);
            Debug.Log("[SUPERCELL] Third-party asset audit complete. Files: " + paths.Length +
                ", meshes: " + meshes + ", textures: " + textures + ", warnings: " + warnings.Count +
                ". Report: " + ReportPath);
            EditorUtility.DisplayDialog("SUPERCELL Asset Audit",
                "Audit report generated at " + ReportPath + ". Warnings: " + warnings.Count +
                ". Review the report and the exact asset licences before approving any content.", "OK");
        }

        private static bool IsLicenceOrReadme(string fileName)
        {
            string name = fileName.ToLowerInvariant();
            return name.StartsWith("license") || name.StartsWith("licence") ||
                name.StartsWith("copying") || name.StartsWith("readme") ||
                name.StartsWith("notice") || name.StartsWith("third-party-notices");
        }
    }
}
#endif
