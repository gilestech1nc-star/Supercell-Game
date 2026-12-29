#if UNITY_EDITOR
using System;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Generates and registers required scenes after the batch Editor has completed
    /// its initial startup and Asset Database refresh.
    /// </summary>
    [InitializeOnLoad]
    internal static class SupercellCloudBuildSceneBootstrap
    {
        private const string MainMenuScene = "Assets/Scenes/MainMenu.unity";
        private const string CalderScene = "Assets/Scenes/Calder_Vertical_Slice.unity";
        private static bool scheduled;
        private static bool configured;

        static SupercellCloudBuildSceneBootstrap()
        {
            ScheduleBatchBootstrap();
        }

        [InitializeOnLoadMethod]
        private static void OnEditorInitialized()
        {
            ScheduleBatchBootstrap();
        }

        [DidReloadScripts]
        private static void OnScriptsReloaded()
        {
            // Unity may reload this assembly after the initial startup callback.
            // Re-arm the readiness poll so scene setup runs after compilation.
            ScheduleBatchBootstrap();
        }

        private static void ScheduleBatchBootstrap()
        {
            if (!Application.isBatchMode || scheduled || configured)
                return;

            scheduled = true;
            // Poll Editor readiness rather than relying on a single delayCall:
            // Unity Cloud Build can still be compiling/importing at startup.
            EditorApplication.update += WaitForEditorReady;
        }

        private static void WaitForEditorReady()
        {
            if (!Application.isBatchMode || configured)
            {
                EditorApplication.update -= WaitForEditorReady;
                scheduled = false;
                return;
            }

            if (EditorApplication.isCompiling || EditorApplication.isUpdating)
                return;

            EditorApplication.update -= WaitForEditorReady;
            EditorApplication.delayCall += ConfigureForBatchBuild;
        }

        private static void ConfigureForBatchBuild()
        {
            scheduled = false;

            if (!Application.isBatchMode || configured)
                return;

            if (EditorApplication.isCompiling || EditorApplication.isUpdating)
            {
                ScheduleBatchBootstrap();
                return;
            }

            configured = true;
            try
            {
                Debug.Log("[SUPERCELL] Batch bootstrap started after Editor initialization.");

                if (!AssetDatabase.IsValidFolder("Assets/Scenes"))
                    AssetDatabase.CreateFolder("Assets", "Scenes");

                if (AssetDatabase.LoadAssetAtPath<SceneAsset>(MainMenuScene) == null)
                {
                    Debug.Log("[SUPERCELL] Generating MainMenu scene.");
                    SupercellMainMenuBuilder.Build();
                }

                if (AssetDatabase.LoadAssetAtPath<SceneAsset>(CalderScene) == null)
                {
                    Debug.Log("[SUPERCELL] Generating Calder vertical-slice scene.");
                    CalderVerticalSliceBuilder.Build();
                }

                AssetDatabase.SaveAssets();
                AssetDatabase.Refresh(ImportAssetOptions.ForceSynchronousImport);

                if (AssetDatabase.LoadAssetAtPath<SceneAsset>(MainMenuScene) == null ||
                    AssetDatabase.LoadAssetAtPath<SceneAsset>(CalderScene) == null ||
                    !File.Exists(MainMenuScene) || !File.Exists(CalderScene))
                {
                    throw new FileNotFoundException(
                        "SUPERCELL scene generation did not produce both required scenes.");
                }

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
