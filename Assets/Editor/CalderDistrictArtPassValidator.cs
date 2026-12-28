#if UNITY_EDITOR
using UnityEditor;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>Checks that the optional detailed Calder art pass has valid combined meshes and materials.</summary>
    public static class CalderDistrictArtPassValidator
    {
        [MenuItem("Tools/SUPERCELL/Validate Calder Art Pass")]
        public static void Validate()
        {
            GameObject root = GameObject.Find("CALDER DISTRICT ART PASS");
            if (root == null)
            {
                EditorUtility.DisplayDialog("Calder Art Pass", "The detailed art pass is missing. Run Build Calder District Art Pass after generating the base Calder scene.", "OK");
                return;
            }

            MeshFilter[] filters = root.GetComponentsInChildren<MeshFilter>(true);
            MeshRenderer[] renderers = root.GetComponentsInChildren<MeshRenderer>(true);
            int errors = 0;
            int warnings = 0;
            long totalVertices = 0;
            long totalTriangles = 0;
            if (filters.Length == 0) { Debug.LogError("[SUPERCELL] Art pass contains no combined meshes."); errors++; }
            if (filters.Length != renderers.Length) { Debug.LogError("[SUPERCELL] MeshFilter and MeshRenderer counts do not match."); errors++; }

            for (int i = 0; i < filters.Length; i++)
            {
                MeshFilter filter = filters[i];
                if (filter.sharedMesh == null || filter.sharedMesh.vertexCount == 0)
                {
                    Debug.LogError("[SUPERCELL] Missing or empty mesh on " + filter.name);
                    errors++;
                    continue;
                }

                Mesh mesh = filter.sharedMesh;
                totalVertices += mesh.vertexCount;
                totalTriangles += mesh.triangles.LongLength / 3;

                if (mesh.subMeshCount != 1)
                {
                    Debug.LogWarning("[SUPERCELL] Expected one merged submesh on " + filter.name + "; found " + mesh.subMeshCount + ".");
                    warnings++;
                }

                if (mesh.vertexCount > 65535 && mesh.indexFormat != UnityEngine.Rendering.IndexFormat.UInt32)
                {
                    Debug.LogError("[SUPERCELL] Mesh exceeds the 16-bit vertex range but does not use 32-bit indices: " + filter.name);
                    errors++;
                }

                if (mesh.bounds.size.sqrMagnitude <= 0.0001f)
                {
                    Debug.LogWarning("[SUPERCELL] Mesh has zero/negligible bounds: " + filter.name);
                    warnings++;
                }

                MeshRenderer renderer = filter.GetComponent<MeshRenderer>();
                if (renderer == null || renderer.sharedMaterial == null)
                {
                    Debug.LogError("[SUPERCELL] Missing renderer/material on " + filter.name);
                    errors++;
                }
            }

            CheckImportedPlacement(root.transform, "Calder_Planter", 4, ref errors);
            CheckImportedPlacement(root.transform, "Calder_Transit_Bench", 3, ref errors);
            CheckImportedPlacement(root.transform, "Calder_Streetlight", 4, ref errors);
            CheckImportedPlacement(root.transform, "Calder_Kiosk_07", 1, ref errors);
            CheckImportedPlacement(root.transform, "Calder_Rooftop_AC", 1, ref errors);
            CheckImportedPlacement(root.transform, "Calder_Water_Tank", 1, ref errors);

            TextMesh[] signs = root.GetComponentsInChildren<TextMesh>(true);
            if (signs.Length < 3)
            {
                Debug.LogWarning("[SUPERCELL] Expected kiosk, transit and market sign labels; found " + signs.Length + ".");
                warnings++;
            }

            string summary = errors == 0
                ? "Calder art pass structure looks valid. Mesh groups: " + filters.Length +
                  ". Vertices: " + totalVertices + ". Triangles: " + totalTriangles +
                  ". Sign labels: " + signs.Length + ". Warnings: " + warnings +
                  ". Visual quality and Android performance still require manual testing."
                : "Found " + errors + " art-pass structural errors and " + warnings + " warnings. Check the Console.";
            Debug.Log("[SUPERCELL] " + summary);
            EditorUtility.DisplayDialog("Calder Art Pass Validation", summary, "OK");
        }

        private static void CheckImportedPlacement(Transform root, string prefabName, int expectedCount,
            ref int errors)
        {
            string prefabPath = "Assets/Prefabs/Environment/" + prefabName + ".prefab";
            if (AssetDatabase.LoadAssetAtPath<GameObject>(prefabPath) == null) return;

            string instanceName = prefabName + "_Imported";
            int count = 0;
            foreach (Transform child in root.GetComponentsInChildren<Transform>(true))
                if (child.name == instanceName) count++;

            if (count < expectedCount)
            {
                Debug.LogError("[SUPERCELL] Imported prop placement incomplete for " + prefabName +
                    ". Expected " + expectedCount + ", found " + count + ". Rebuild the Calder art pass.");
                errors++;
            }
            else
            {
                Debug.Log("[SUPERCELL] PASS: " + prefabName + " imported placements = " + count);
            }
        }
    }
}
#endif
