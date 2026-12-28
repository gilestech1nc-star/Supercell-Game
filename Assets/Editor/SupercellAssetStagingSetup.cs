#if UNITY_EDITOR
using System.IO;
using System.Text;
using UnityEditor;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Creates a consistent staging layout for external assets and licence records.
    /// It does not download, import, or approve any third-party content.
    /// </summary>
    public static class SupercellAssetStagingSetup
    {
        private const string Root = "Assets/ThirdParty";

        private static readonly string[] StagingFolders =
        {
            "Environment/Architecture",
            "Environment/StreetProps",
            "Environment/Vegetation",
            "Environment/Materials",
            "Characters/Source",
            "Characters/GameReady",
            "Animation",
            "Audio/Ambience",
            "Audio/Foley",
            "Audio/Music_References",
            "VFX",
            "UI",
            "Reference"
        };

        [MenuItem("Tools/SUPERCELL/Prepare Asset Staging Folders")]
        public static void Prepare()
        {
            EnsureFolder("Assets", "ThirdParty");
            int created = 0;
            foreach (string relative in StagingFolders)
            {
                string path = Root + "/" + relative;
                if (!AssetDatabase.IsValidFolder(path))
                {
                    EnsurePath(path);
                    created++;
                }

                string readmePath = path + "/README.md";
                if (!File.Exists(readmePath))
                {
                    File.WriteAllText(readmePath, BuildReadme(relative), new UTF8Encoding(false));
                }
            }

            AssetDatabase.Refresh();
            Debug.Log("[SUPERCELL] Asset staging structure prepared. Folder categories checked: " +
                StagingFolders.Length + ". New category folders: " + created +
                ". No assets were downloaded, imported or approved.");
            if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Asset Staging",
                "Asset staging folders are ready under Assets/ThirdParty. Place source files in the matching category and preserve the original licence/readme. Then update ASSET_REGISTER.md and run Audit Third-Party Assets.",
                "OK");
        }

        private static void EnsurePath(string path)
        {
            string[] parts = path.Split('/');
            string current = parts[0];
            for (int i = 1; i < parts.Length; i++)
            {
                string next = current + "/" + parts[i];
                if (!AssetDatabase.IsValidFolder(next))
                    AssetDatabase.CreateFolder(current, parts[i]);
                current = next;
            }
        }

        private static void EnsureFolder(string parent, string child)
        {
            string path = parent + "/" + child;
            if (!AssetDatabase.IsValidFolder(path))
                AssetDatabase.CreateFolder(parent, child);
        }

        private static string BuildReadme(string category)
        {
            return "# " + category.Replace('/', ' ') + "\n\n" +
                "Staging folder for SUPERCELL third-party assets.\n\n" +
                "Before placing content here:\n" +
                "1. Verify the exact original asset page, creator and licence.\n" +
                "2. Preserve the original licence/readme/attribution files.\n" +
                "3. Add the asset to Assets/ThirdParty/ASSET_REGISTER.md.\n" +
                "4. Do not place NonCommercial, unclear or incompatible content in the release pipeline.\n" +
                "5. Keep source files separate from optimised game-ready copies.\n" +
                "6. Run Tools > SUPERCELL > Audit Third-Party Assets after import.\n\n" +
                "This folder is only a staging location. Its contents are not automatically approved for shipping.\n";
        }
    }
}
#endif
