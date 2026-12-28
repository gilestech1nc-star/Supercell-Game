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

                MeshRenderer renderer = filter.GetComponent<MeshRenderer>();
                if (renderer == null || renderer.sharedMaterial == null)
                {
                    Debug.LogError("[SUPERCELL] Missing renderer/material on " + filter.name);
                    errors++;
                }
            }

            TextMesh[] signs = root.GetComponentsInChildren<TextMesh>(true);
            if (signs.Length < 2)
            {
                Debug.LogWarning("[SUPERCELL] Expected local shop/transit signage was not found.");
            }

            string summary = errors == 0
                ? "Calder art pass structure looks valid. Combined mesh groups: " + filters.Length + ". Sign labels: " + signs.Length + ". Visual quality and Android performance still require manual testing."
                : "Found " + errors + " art-pass structural errors. Check the Console.";
            Debug.Log("[SUPERCELL] " + summary);
            EditorUtility.DisplayDialog("Calder Art Pass Validation", summary, "OK");
        }
    }
}
#endif
