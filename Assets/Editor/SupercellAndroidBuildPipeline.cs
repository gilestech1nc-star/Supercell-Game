#if UNITY_EDITOR
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>Prepares the Android scene list and builds a local development APK.</summary>
    public static class SupercellAndroidBuildPipeline
    {
        private const string MainMenu = "Assets/Scenes/MainMenu.unity";
        private const string Calder = "Assets/Scenes/Calder_Vertical_Slice.unity";
        private const string OutputPath = "Builds/Android/SUPERCELL-Development.apk";

        [MenuItem("Tools/SUPERCELL/Configure Android Build Scenes")]
        public static void ConfigureBuildScenes()
        {
            string[] required = { MainMenu, Calder };
            string[] missing = required.Where(path => !File.Exists(path)).ToArray();
            if (missing.Length > 0)
            {
                if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Android Setup",
                    "Generate these scenes first:\n" + string.Join("\n", missing), "OK");
                return;
            }

            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(MainMenu, true),
                new EditorBuildSettingsScene(Calder, true)
            };
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            AssetDatabase.SaveAssets();

            Debug.Log("[SUPERCELL] Android build scenes configured in order: MainMenu, Calder_Vertical_Slice.");
            EditorUtility.DisplayDialog("SUPERCELL Android Setup",
                "Build scene order configured. MainMenu is first, followed by Calder_Vertical_Slice. Confirm the Android modules, package identifier, scripting backend and signing settings before building.",
                "OK");
        }

        [MenuItem("Tools/SUPERCELL/Build Android Development APK")]
        public static void BuildDevelopmentApk()
        {
            string[] scenes = EditorBuildSettings.scenes
                .Where(scene => scene.enabled)
                .Select(scene => scene.path)
                .ToArray();

            if (scenes.Length == 0 || !scenes.Contains(MainMenu) || !scenes.Contains(Calder))
            {
                if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Android Build",
                    "Run Configure Android Build Scenes after generating and validating both scenes.", "OK");
                return;
            }

            string[] missing = scenes.Where(path => !File.Exists(path)).ToArray();
            if (missing.Length > 0)
            {
                EditorUtility.DisplayDialog("SUPERCELL Android Build",
                    "Missing enabled scene files:\n" + string.Join("\n", missing), "OK");
                return;
            }

            if (string.IsNullOrWhiteSpace(PlayerSettings.GetApplicationIdentifier(BuildTargetGroup.Android)) ||
                PlayerSettings.GetApplicationIdentifier(BuildTargetGroup.Android).StartsWith("com.DefaultCompany"))
            {
                EditorUtility.DisplayDialog("SUPERCELL Android Build",
                    "Set a unique Android Package Name in Project Settings > Player before building. Do not publish with a default identifier.",
                    "OK");
                return;
            }

            if (!Application.isBatchMode && !EditorUtility.DisplayDialog("Build Android Development APK",
                "Build a local development APK to " + OutputPath +
                "? This does not sign a public release or verify the game on a device.",
                "Build APK", "Cancel"))
                return;

            string directory = Path.GetDirectoryName(OutputPath);
            if (!Directory.Exists(directory)) Directory.CreateDirectory(directory);

            BuildPlayerOptions options = new BuildPlayerOptions
            {
                scenes = scenes,
                locationPathName = OutputPath,
                target = BuildTarget.Android,
                options = BuildOptions.Development
            };

            BuildReport report = BuildPipeline.BuildPlayer(options);
            BuildSummary summary = report.summary;
            string message = "Result: " + summary.result +
                "\nErrors: " + summary.totalErrors +
                "\nWarnings: " + summary.totalWarnings +
                "\nOutput: " + OutputPath;

            if (summary.result == BuildResult.Succeeded)
                Debug.Log("[SUPERCELL] Android development APK built. " + message);
            else
                Debug.LogError("[SUPERCELL] Android build did not succeed. " + message);

            if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Android Build", message, "OK");
        }
    }
}
#endif
