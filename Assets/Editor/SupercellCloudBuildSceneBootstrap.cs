#if UNITY_EDITOR
using System;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Generates and registers the required scenes when Unity opens this project
    /// in batch mode. This intentionally does not depend on UNITY_CLOUD_BUILD:
    /// that symbol may not be defined for the Editor assembly in every builder.
    /// </summary>
    [InitializeOnLoad]
    internal static class SupercellCloudBuildSceneBootstrap
    {
        private const string MainMenuScene = "Assets/Scenes/MainMenu.unity";
        private const string CalderScene = "Assets/Scenes/Calder_Vertical_Slice.unity";
        private static bool configured;

        static SupercellCloudBuildSceneBootstrap()
        {
            ConfigureForBatchBuild();
        }

        [InitializeOnLoadMethod]
        private static void OnEditorInitialized()
        {
            ConfigureForBatchBuild();
        }

        private static void ConfigureForBatchBuild()
        {
            if (!Application.isBatchMode || configured)
                return;

            configured = true;
            try
            {
                Debug.Log("[SUPERCELL] Batch bootstrap started. Generating required scenes when absent.");

                if (!File.Exists(MainMenuScene))
                {
                    Debug.Log("[SUPERCELL] Generating MainMenu scene.");
                    SupercellMainMenuBuilder.Build();
                }

                if (!File.Exists(CalderScene))
                {
                    Debug.Log("[SUPERCELL] Generating Calder vertical-slice scene.");
                    CalderVerticalSliceBuilder.Build();
                }

                AssetDatabase.SaveAssets();
                AssetDatabase.Refresh(ImportAssetOptions.ForceSynchronousImport);

                if (!File.Exists(MainMenuScene) || !File.Exists(CalderScene))
                    throw new FileNotFoundException(
                        "SUPERCELL scene generation did not produce both required scenes.");

                EditorBuildSettings.scenes = new[]
                {
                    new EditorBuildSettingsScene(MainMenuScene, true),
                    new EditorBuildSettingsScene(CalderScene, true)
                };

                AssetDatabase.SaveAssets();
                Debug.Log("[SUPERCELL] Batch bootstrap completed. Enabled scenes: " +
                    string.Join(", ", Array.ConvertAll(EditorBuildSettings.scenes, scene => scene.path)));
            }
            catch (Exception exception)
            {
                Debug.LogException(exception);
                EditorApplication.Exit(1);
            }
        }
    }
}
#endif
