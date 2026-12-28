#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using Supercell.UI;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>Checks the generated main menu before it is added to an Android build.</summary>
    public static class SupercellMainMenuValidator
    {
        private const string ScenePath = "Assets/Scenes/MainMenu.unity";

        [MenuItem("Tools/SUPERCELL/Validate Main Menu")]
        public static void Validate()
        {
            if (!Application.isBatchMode && !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            if (!System.IO.File.Exists(ScenePath))
            {
                Debug.LogError("[SUPERCELL] MainMenu scene is missing. Run Build Main Menu first.");
                if (!Application.isBatchMode) EditorUtility.DisplayDialog("Main Menu Validation", "MainMenu.unity was not found. Run Tools > SUPERCELL > Build Main Menu first.", "OK");
                else throw new System.InvalidOperationException("MainMenu scene missing.");
                return;
            }

            Scene scene = EditorSceneManager.OpenScene(ScenePath, OpenSceneMode.Single);
            int errors = 0;
            int warnings = 0;

            Check(Object.FindObjectOfType<Camera>() != null, "Main menu camera exists.", ref errors);
            Check(Object.FindObjectOfType<EventSystem>() != null, "EventSystem exists.", ref errors);

            GameObject canvasObject = GameObject.Find("SUPERCELL Main Menu Canvas");
            Check(canvasObject != null, "Main menu Canvas exists.", ref errors);
            if (canvasObject != null)
            {
                Check(canvasObject.GetComponent<GraphicRaycaster>() != null, "Canvas has a GraphicRaycaster.", ref errors);
                SafeAreaFitter safeArea = canvasObject.GetComponentInChildren<SafeAreaFitter>(true);
                Check(safeArea != null, "Safe-area fitter exists.", ref errors);
            }

            GameMenuController controller = Object.FindObjectOfType<GameMenuController>(true);
            Check(controller != null, "GameMenuController exists.", ref errors);
            if (controller != null)
            {
                SerializedObject serialized = new SerializedObject(controller);
                Check(serialized.FindProperty("mainMenuPanel")?.objectReferenceValue != null, "Main menu panel is assigned.", ref errors);
                Check(serialized.FindProperty("settingsPanel")?.objectReferenceValue != null, "Settings panel is assigned.", ref errors);
                Check(serialized.FindProperty("masterVolumeSlider")?.objectReferenceValue != null, "Master volume slider is assigned.", ref errors);
                Check(serialized.FindProperty("subtitlesToggle")?.objectReferenceValue != null, "Subtitles toggle is assigned.", ref errors);
            }

            LocalPlayerProfileBadge profileBadge = Object.FindObjectOfType<LocalPlayerProfileBadge>(true);
            Check(profileBadge != null, "Offline guest profile badge exists in the main menu.", ref errors);

            CheckButton("NEW GAME Button", true, ref errors);
            CheckButton("SETTINGS Button", true, ref errors);
            CheckButton("QUIT GAME Button", true, ref errors);
            CheckButton("BACK Button", true, ref errors);

            GameObject continueObject = GameObject.Find("CONTINUE Button");
            Check(continueObject != null && continueObject.GetComponent<ContinueGameButton>() != null,
                "Continue button has its save-aware runtime binder.", ref errors);

            Slider slider = Object.FindObjectOfType<Slider>(true);
            Check(slider != null && slider.fillRect != null && slider.handleRect != null,
                "Master volume slider has a fill and visible handle.", ref errors);

            Toggle toggle = Object.FindObjectOfType<Toggle>(true);
            Check(toggle != null && toggle.graphic != null, "Subtitles toggle has a checkmark graphic.", ref errors);

            if (scene.isDirty) EditorSceneManager.SaveScene(scene);
            string summary = errors == 0
                ? "Main menu validation passed. Run Play Mode and Android device checks next."
                : "Main menu validation found " + errors + " error(s). Fix them before testing.";
            Debug.Log("[SUPERCELL] " + summary + " Warnings: " + warnings);
            if (Application.isBatchMode && errors > 0) throw new System.InvalidOperationException(summary);
            if (!Application.isBatchMode) EditorUtility.DisplayDialog("Main Menu Validation", summary, "OK");
        }

        private static void CheckButton(string objectName, bool requirePersistentAction, ref int errors)
        {
            GameObject go = GameObject.Find(objectName);
            Button button = go != null ? go.GetComponent<Button>() : null;
            Check(button != null, objectName + " exists and has a Button.", ref errors);
            if (button != null && requirePersistentAction)
                Check(button.onClick.GetPersistentEventCount() > 0,
                    objectName + " has a serialized click action.", ref errors);
        }

        private static void Check(bool condition, string message, ref int errors)
        {
            if (condition) Debug.Log("[SUPERCELL] PASS: " + message);
            else { Debug.LogError("[SUPERCELL] FAIL: " + message); errors++; }
        }
    }
}
#endif
