#if UNITY_EDITOR
using System;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Deterministic Unity Build Automation pre-export pipeline.
    /// Configure the target's Pre-Export Method as:
    /// GilesTech.Supercell.EditorTools.SupercellCloudPipeline.PreExport
    /// </summary>
    public static class SupercellCloudPipeline
    {
        private const string MainMenuPath = "Assets/Scenes/MainMenu.unity";
        private const string CalderPath = "Assets/Scenes/Calder_Vertical_Slice.unity";
        private static bool hadErrors;

        /// <summary>
        /// Called by Unity Build Automation after script compilation and before player export.
        /// Do not call EditorApplication.Exit here: Build Automation must continue into export.
        /// </summary>
        public static void PreExport()
        {
            Debug.Log("[SUPERCELL CLOUD] Pre-export preparation started.");
            PrepareProject();
            Debug.Log("[SUPERCELL CLOUD] Pre-export preparation finished successfully. Both required scenes are generated, validated and enabled.");
        }

        /// <summary>
        /// Optional standalone batch entry point for diagnostics outside the normal UBA build.
        /// </summary>
        public static void PrepareAndValidate()
        {
            try
            {
                PrepareProject();
                Debug.Log("[SUPERCELL CLOUD] Standalone project preparation completed.");
                EditorApplication.Exit(0);
            }
            catch (Exception exception)
            {
                Debug.LogException(exception);
                EditorApplication.Exit(1);
            }
        }

        private static void PrepareProject()
        {
            hadErrors = false;
            Application.logMessageReceived += CaptureLog;
            try
            {
                RequireFile("Assets/ThirdParty/Characters/GameReady/Emerson.fbx");
                RequireFile("Assets/ThirdParty/Characters/GameReady/Diamond.fbx");
                RequireFile("Assets/ThirdParty/Environment/StreetProps/Calder_Kiosk_07.fbx");

                AssetDatabase.Refresh(ImportAssetOptions.ForceSynchronousImport);
                SupercellProjectSetup.Apply();
                SupercellAssetImportPipeline.ConfigureStagedAssets();
                SupercellAssetImportPipeline.BuildCharacterPrefabs();
                SupercellAssetImportPipeline.BuildEnvironmentPropPrefabs();
                SupercellAssetImportPipeline.ValidateCharacterImports();
                SupercellAssetImportPipeline.ValidateEnvironmentPropImports();

                SupercellMainMenuBuilder.Build();
                CalderVerticalSliceBuilder.Build();

                EditorSceneManager.OpenScene(CalderPath, OpenSceneMode.Single);
                CalderDistrictArtPass.Build();
                AssetDatabase.SaveAssets();
                AssetDatabase.Refresh(ImportAssetOptions.ForceSynchronousImport);

                EditorSceneManager.OpenScene(MainMenuPath, OpenSceneMode.Single);
                SupercellMainMenuValidator.Validate();

                EditorSceneManager.OpenScene(CalderPath, OpenSceneMode.Single);
                CalderSceneValidator.Validate();

                // Confirm the scene assets exist before registering them.
                if (AssetDatabase.LoadAssetAtPath<SceneAsset>(MainMenuPath) == null || !File.Exists(MainMenuPath))
                    throw new FileNotFoundException("MainMenu scene was not generated: " + MainMenuPath);
                if (AssetDatabase.LoadAssetAtPath<SceneAsset>(CalderPath) == null || !File.Exists(CalderPath))
                    throw new FileNotFoundException("Calder scene was not generated: " + CalderPath);

                EditorBuildSettings.scenes = new[]
                {
                    new EditorBuildSettingsScene(MainMenuPath, true),
                    new EditorBuildSettingsScene(CalderPath, true)
                };
                PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
                PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
                AssetDatabase.SaveAssets();

                if (hadErrors)
                    throw new InvalidOperationException("One or more Unity validation steps logged errors. See the Editor log for details.");

                foreach (EditorBuildSettingsScene scene in EditorBuildSettings.scenes)
                    if (scene.enabled && !File.Exists(scene.path))
                        throw new FileNotFoundException("An enabled build scene is missing: " + scene.path);

                Debug.Log("[SUPERCELL CLOUD] Build scenes registered: " +
                    string.Join(", ", Array.ConvertAll(EditorBuildSettings.scenes, scene => scene.path)));
                Debug.Log("[SUPERCELL CLOUD] Project preparation and structural validation completed. Play Mode tests and Android device validation remain separate checks.");
            }
            finally
            {
                Application.logMessageReceived -= CaptureLog;
            }
        }

        private static void RequireFile(string path)
        {
            if (!File.Exists(path))
                throw new FileNotFoundException("Required generated asset is missing: " + path, path);
        }

        private static void CaptureLog(string condition, string stackTrace, LogType type)
        {
            if (type == LogType.Error || type == LogType.Exception || type == LogType.Assert)
                hadErrors = true;
        }
    }
}
#endif
