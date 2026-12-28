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
    /// Non-interactive production entry point for a licensed Unity cloud worker.
    /// It imports staged FBX assets, generates scenes, validates them and writes build settings.
    /// </summary>
    public static class SupercellCloudPipeline
    {
        private const string MainMenuPath = "Assets/Scenes/MainMenu.unity";
        private const string CalderPath = "Assets/Scenes/Calder_Vertical_Slice.unity";
        private static bool hadErrors;

        public static void PrepareAndValidate()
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
                AssetDatabase.Refresh();

                EditorSceneManager.OpenScene(MainMenuPath, OpenSceneMode.Single);
                SupercellMainMenuValidator.Validate();

                EditorSceneManager.OpenScene(CalderPath, OpenSceneMode.Single);
                CalderSceneValidator.Validate();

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

                Debug.Log("[SUPERCELL CLOUD] Project preparation and structural validation completed. Main menu and Calder scenes were generated; nine character and six environment prefabs were checked. Play Mode tests and Android build are separate workflow stages.");
                EditorApplication.Exit(0);
            }
            catch (Exception exception)
            {
                Debug.LogException(exception);
                EditorApplication.Exit(1);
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
