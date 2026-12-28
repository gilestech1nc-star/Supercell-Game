#if UNITY_EDITOR && UNITY_CLOUD_BUILD
using System;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Unity Cloud Build starts from a clean checkout, so generated scenes do not
    /// exist yet. Create the project scenes and register them before Cloud Build
    /// validates the Build Settings scene list.
    /// </summary>
    [InitializeOnLoad]
    internal static class SupercellCloudBuildSceneBootstrap
    {
        private const string MainMenuScene = "Assets/Scenes/MainMenu.unity";
        private const string CalderScene = "Assets/Scenes/Calder_Vertical_Slice.unity";
        private static bool configured;

        static SupercellCloudBuildSceneBootstrap()
        {
            if (!Application.isBatchMode || configured)
                return;

            configured = true;
            try
            {
                if (!File.Exists(MainMenuScene))
                {
                    Debug.Log("[SUPERCELL] Cloud build: generating MainMenu scene.");
                    SupercellMainMenuBuilder.Build();
                }

                if (!File.Exists(CalderScene))
                {
                    Debug.Log("[SUPERCELL] Cloud build: generating Calder vertical-slice scene.");
                    CalderVerticalSliceBuilder.Build();
                }

                if (!File.Exists(MainMenuScene) || !File.Exists(CalderScene))
                    throw new FileNotFoundException(
                        "SUPERCELL scene generation did not produce both required scenes.");

                EditorBuildSettings.scenes = new[]
                {
                    new EditorBuildSettingsScene(MainMenuScene, true),
                    new EditorBuildSettingsScene(CalderScene, true)
                };

                AssetDatabase.SaveAssets();
                AssetDatabase.Refresh();
                Debug.Log("[SUPERCELL] Cloud build scene setup complete. Enabled scenes: MainMenu, Calder_Vertical_Slice.");
            }
            catch (Exception exception)
            {
                Debug.LogException(exception);
                throw;
            }
        }
    }
}
#endif
