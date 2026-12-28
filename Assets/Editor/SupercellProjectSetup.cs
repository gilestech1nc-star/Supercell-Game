#if UNITY_EDITOR
using UnityEditor;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>Applies consistent studio identity and Android orientation settings.</summary>
    public static class SupercellProjectSetup
    {
        private const string AndroidIdentifier = "com.gilestech.supercellgame";

        [MenuItem("Tools/SUPERCELL/Apply Project Settings")]
        public static void Apply()
        {
            PlayerSettings.companyName = "Giles Tech";
            PlayerSettings.productName = "SUPERCELL";
            PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, AndroidIdentifier);
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.allowedAutorotateToPortrait = false;
            PlayerSettings.allowedAutorotateToPortraitUpsideDown = false;
            PlayerSettings.allowedAutorotateToLandscapeLeft = true;
            PlayerSettings.allowedAutorotateToLandscapeRight = true;
            PlayerSettings.runInBackground = false;
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            EditorUtility.SetDirty(EditorSettings.serializationMode == SerializationMode.ForceText
                ? (UnityEngine.Object)AssetDatabase.LoadMainAssetAtPath("ProjectSettings/ProjectSettings.asset")
                : null);
            AssetDatabase.SaveAssets();

            Debug.Log("[SUPERCELL] Project identity and landscape Android settings applied. Identifier: " +
                AndroidIdentifier + ". Confirm the identifier is legally available before publishing.");
            EditorUtility.DisplayDialog("SUPERCELL Project Settings",
                "Studio: Giles Tech\nProduct: SUPERCELL\nAndroid ID: " + AndroidIdentifier +
                "\nOrientation: Landscape\nArchitecture: ARM64\n\nThis is a development identity. Check name and trademark availability before public release.",
                "OK");
        }
    }
}
#endif
