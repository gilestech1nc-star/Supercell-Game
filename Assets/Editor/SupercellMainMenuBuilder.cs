#if UNITY_EDITOR
using System.IO;
using UnityEditor;
using UnityEditor.Events;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using Supercell.UI;

namespace GilesTech.Supercell.EditorTools
{
    public static class SupercellMainMenuBuilder
    {
        private const string ScenePath = "Assets/Scenes/MainMenu.unity";
        private const string ArtPath = "Assets/Art/Branding/Generated/SUPERCELL_Menu_Background.png";

        [MenuItem("Tools/SUPERCELL/Build Main Menu")]
        public static void Build()
        {
            if (!Application.isBatchMode && !EditorUtility.DisplayDialog("Build SUPERCELL Main Menu", "Create or replace the generated MainMenu scene?", "Build", "Cancel")) return;
            EnsureFolder("Assets", "Scenes");
            EnsureFolder("Assets/Art", "Branding");
            EnsureFolder("Assets/Art/Branding", "Generated");
            CreateBackground();

            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            GameObject cameraObject = new GameObject("Main Menu Camera", typeof(Camera), typeof(AudioListener));
            Camera camera = cameraObject.GetComponent<Camera>();
            camera.clearFlags = CameraClearFlags.SolidColor;
            camera.backgroundColor = new Color(0.015f, 0.03f, 0.055f);
            cameraObject.tag = "MainCamera";
            new GameObject("EventSystem", typeof(EventSystem), typeof(StandaloneInputModule));

            GameObject canvasObject = new GameObject("SUPERCELL Main Menu Canvas", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            Canvas canvas = canvasObject.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            CanvasScaler scaler = canvasObject.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1920, 1080);
            scaler.matchWidthOrHeight = 0.5f;

            GameObject background = MakeObject("Background", canvasObject.transform, typeof(Image));
            Stretch(background.GetComponent<RectTransform>());
            Image bg = background.GetComponent<Image>();
            bg.sprite = AssetDatabase.LoadAssetAtPath<Sprite>(ArtPath);
            bg.raycastTarget = false;

            GameObject safe = MakeObject("Safe Content", canvasObject.transform, typeof(RectTransform));
            Stretch(safe.GetComponent<RectTransform>());
            safe.AddComponent<SafeAreaFitter>();

            Text eyebrow = MakeText("STORY-DRIVEN ACTION ADVENTURE", safe.transform, 20, new Color(0.32f, 0.76f, 0.9f), FontStyle.Bold, TextAnchor.MiddleLeft);
            SetRect(eyebrow.rectTransform, new Vector2(0.08f, 0.78f), new Vector2(0.62f, 0.85f));
            Text title = MakeText("SUPERCELL", safe.transform, 88, new Color(0.92f, 0.97f, 1f), FontStyle.Bold, TextAnchor.MiddleLeft);
            SetRect(title.rectTransform, new Vector2(0.075f, 0.59f), new Vector2(0.68f, 0.79f));
            Text tagline = MakeText("THE SIGNAL CHANGES EVERYTHING.", safe.transform, 22, new Color(0.56f, 0.72f, 0.82f), FontStyle.Normal, TextAnchor.MiddleLeft);
            SetRect(tagline.rectTransform, new Vector2(0.08f, 0.53f), new Vector2(0.7f, 0.6f));

            GameObject panel = MakeObject("Main Menu Panel", safe.transform, typeof(Image));
            SetRect(panel.GetComponent<RectTransform>(), new Vector2(0.08f, 0.12f), new Vector2(0.39f, 0.49f));
            panel.GetComponent<Image>().color = new Color(0.02f, 0.065f, 0.11f, 0.91f);
            panel.GetComponent<Image>().raycastTarget = false;

            GameObject controllerObject = new GameObject("Game Menu Controller");
            GameMenuController controller = controllerObject.AddComponent<GameMenuController>();
            SerializedObject so = new SerializedObject(controller);
            so.FindProperty("mainMenuPanel").objectReferenceValue = panel;
            so.FindProperty("gameplaySceneName").stringValue = "Calder_Vertical_Slice";
            so.FindProperty("mainMenuSceneName").stringValue = "MainMenu";

            GameObject settingsPanel = MakeObject("Settings Panel", safe.transform, typeof(Image));
            SetRect(settingsPanel.GetComponent<RectTransform>(), new Vector2(0.28f, 0.2f), new Vector2(0.72f, 0.8f));
            settingsPanel.GetComponent<Image>().color = new Color(0.02f, 0.06f, 0.1f, 0.98f);
            Text settingsTitle = MakeText("SETTINGS", settingsPanel.transform, 38, Color.white, FontStyle.Bold, TextAnchor.MiddleLeft);
            SetRect(settingsTitle.rectTransform, new Vector2(0.1f, 0.76f), new Vector2(0.9f, 0.94f));

            Text volumeLabel = MakeText("MASTER VOLUME", settingsPanel.transform, 20, new Color(0.7f, 0.83f, 0.9f), FontStyle.Bold, TextAnchor.MiddleLeft);
            SetRect(volumeLabel.rectTransform, new Vector2(0.1f, 0.54f), new Vector2(0.44f, 0.68f));
            GameObject sliderGo = MakeObject("Master Volume Slider", settingsPanel.transform, typeof(Slider));
            SetRect(sliderGo.GetComponent<RectTransform>(), new Vector2(0.48f, 0.57f), new Vector2(0.9f, 0.66f));
            Slider slider = sliderGo.GetComponent<Slider>();
            slider.minValue = 0; slider.maxValue = 1; slider.value = 1;
            GameObject track = MakeObject("Track", sliderGo.transform, typeof(Image));
            Stretch(track.GetComponent<RectTransform>());
            track.GetComponent<Image>().color = new Color(0.12f, 0.2f, 0.27f);
            slider.targetGraphic = track.GetComponent<Image>();
            GameObject fill = MakeObject("Fill", sliderGo.transform, typeof(Image));
            RectTransform fillRect = fill.GetComponent<RectTransform>();
            fillRect.anchorMin = Vector2.zero; fillRect.anchorMax = Vector2.one;
            fillRect.offsetMin = Vector2.zero; fillRect.offsetMax = Vector2.zero;
            fill.GetComponent<Image>().color = new Color(0.1f, 0.72f, 0.9f);
            slider.fillRect = fillRect;
            GameObject handle = MakeObject("Handle", sliderGo.transform, typeof(Image));
            RectTransform handleRect = handle.GetComponent<RectTransform>();
            handleRect.sizeDelta = new Vector2(28f, 28f);
            handle.GetComponent<Image>().color = new Color(0.88f, 0.96f, 1f);
            slider.handleRect = handleRect;
            slider.targetGraphic = handle.GetComponent<Image>();
            slider.direction = Slider.Direction.LeftToRight;

            Text subLabel = MakeText("SUBTITLES", settingsPanel.transform, 20, new Color(0.7f, 0.83f, 0.9f), FontStyle.Bold, TextAnchor.MiddleLeft);
            SetRect(subLabel.rectTransform, new Vector2(0.1f, 0.34f), new Vector2(0.44f, 0.48f));
            GameObject toggleGo = MakeObject("Subtitles Toggle", settingsPanel.transform, typeof(Toggle));
            SetRect(toggleGo.GetComponent<RectTransform>(), new Vector2(0.49f, 0.35f), new Vector2(0.61f, 0.47f));
            Toggle toggle = toggleGo.GetComponent<Toggle>();
            GameObject toggleBg = MakeObject("Background", toggleGo.transform, typeof(Image));
            Stretch(toggleBg.GetComponent<RectTransform>());
            toggleBg.GetComponent<Image>().color = new Color(0.12f, 0.2f, 0.27f);
            GameObject check = MakeObject("Checkmark", toggleGo.transform, typeof(Image));
            Stretch(check.GetComponent<RectTransform>());
            check.GetComponent<Image>().color = new Color(0.1f, 0.72f, 0.9f);
            toggle.targetGraphic = toggleBg.GetComponent<Image>();
            toggle.graphic = check.GetComponent<Image>();

            so.FindProperty("settingsPanel").objectReferenceValue = settingsPanel;
            so.FindProperty("masterVolumeSlider").objectReferenceValue = slider;
            so.FindProperty("subtitlesToggle").objectReferenceValue = toggle;
            so.ApplyModifiedPropertiesWithoutUndo();

            Button start = MakeButton("NEW GAME", panel.transform, 0.8f, 0.80f, true);
            UnityEventTools.AddPersistentListener(start.onClick, controller.StartNewGame);
            Button continueButton = MakeButton("CONTINUE", panel.transform, 0.8f, 0.60f, false);
            ContinueGameButton continueAction = continueButton.gameObject.AddComponent<ContinueGameButton>();
            SerializedObject continueSo = new SerializedObject(continueAction);
            continueSo.FindProperty("gameplaySceneName").stringValue = "Calder_Vertical_Slice";
            continueSo.ApplyModifiedPropertiesWithoutUndo();
            Button settings = MakeButton("SETTINGS", panel.transform, 0.8f, 0.40f, false);
            UnityEventTools.AddPersistentListener(settings.onClick, controller.OpenSettings);
            Button quit = MakeButton("QUIT GAME", panel.transform, 0.8f, 0.20f, false);
            UnityEventTools.AddPersistentListener(quit.onClick, controller.QuitGame);
            Button back = MakeButton("BACK", settingsPanel.transform, 0.3f, 0.14f, false);
            UnityEventTools.AddPersistentListener(back.onClick, controller.CloseSettings);
            settingsPanel.SetActive(false);

            Text credit = MakeText("A GILES TECH GAME  •  CREATIVE INNOVATION", safe.transform, 16, new Color(0.35f, 0.53f, 0.65f), FontStyle.Bold, TextAnchor.MiddleLeft);
            SetRect(credit.rectTransform, new Vector2(0.02f, 0.015f), new Vector2(0.6f, 0.07f));
            Text location = MakeText("CALDER  /  2038", safe.transform, 15, new Color(0.35f, 0.53f, 0.65f), FontStyle.Normal, TextAnchor.MiddleRight);
            SetRect(location.rectTransform, new Vector2(0.72f, 0.015f), new Vector2(0.98f, 0.07f));

            Text profileBadge = MakeText("PLAYER  /  GUEST PLAYER  /  OFFLINE", safe.transform, 15, new Color(0.58f, 0.78f, 0.88f), FontStyle.Bold, TextAnchor.MiddleRight);
            SetRect(profileBadge.rectTransform, new Vector2(0.52f, 0.91f), new Vector2(0.98f, 0.97f));
            profileBadge.gameObject.AddComponent<LocalPlayerProfileBadge>();

            EditorSceneManager.MarkSceneDirty(scene);
            EditorSceneManager.SaveScene(scene, ScenePath);
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            EditorSceneManager.OpenScene(ScenePath, OpenSceneMode.Single);
            Selection.activeObject = AssetDatabase.LoadAssetAtPath<SceneAsset>(ScenePath);
            if (!Application.isBatchMode) EditorUtility.DisplayDialog("Main Menu Created", "Add MainMenu and Calder_Vertical_Slice to Build Profiles, with MainMenu first. Then test the buttons in Play Mode.", "OK");
        }

        private static void CreateBackground()
        {
            const int size = 1024;
            Texture2D texture = new Texture2D(size, size, TextureFormat.RGBA32, false);
            for (int y = 0; y < size; y++)
            for (int x = 0; x < size; x++)
            {
                float ny = y / (float)(size - 1);
                float glow = Mathf.Clamp01(1f - Vector2.Distance(new Vector2(x / (float)size, ny), new Vector2(0.84f, 0.48f)) * 1.45f);
                Color c = Color.Lerp(new Color(0.01f, 0.022f, 0.042f), new Color(0.025f, 0.075f, 0.12f), ny * 0.7f);
                c += new Color(0f, 0.055f, 0.08f) * glow * 0.4f;
                texture.SetPixel(x, y, c);
            }
            texture.Apply();
            File.WriteAllBytes(ArtPath, texture.EncodeToPNG());
            Object.DestroyImmediate(texture);
            AssetDatabase.ImportAsset(ArtPath, ImportAssetOptions.ForceUpdate);
            TextureImporter importer = AssetImporter.GetAtPath(ArtPath) as TextureImporter;
            if (importer != null) { importer.textureType = TextureImporterType.Sprite; importer.mipmapEnabled = false; importer.SaveAndReimport(); }
        }

        private static GameObject MakeObject(string name, Transform parent, params System.Type[] components)
        {
            GameObject go = new GameObject(name, components);
            go.transform.SetParent(parent, false);
            return go;
        }
        private static Text MakeText(string value, Transform parent, int size, Color color, FontStyle style, TextAnchor anchor)
        {
            GameObject go = MakeObject(value + " Text", parent, typeof(Text));
            Text t = go.GetComponent<Text>(); t.text = value; t.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
            t.fontSize = size; t.color = color; t.fontStyle = style; t.alignment = anchor;
            t.horizontalOverflow = HorizontalWrapMode.Overflow; t.verticalOverflow = VerticalWrapMode.Truncate; t.raycastTarget = false;
            return t;
        }
        private static Button MakeButton(string label, Transform parent, float width, float y, bool primary)
        {
            GameObject go = MakeObject(label + " Button", parent, typeof(Image), typeof(Button));
            SetRect(go.GetComponent<RectTransform>(), new Vector2(0.1f, y - 0.1f), new Vector2(width, y + 0.1f));
            Image image = go.GetComponent<Image>(); image.color = primary ? new Color(0.04f, 0.48f, 0.67f) : new Color(0.07f, 0.14f, 0.2f);
            Button button = go.GetComponent<Button>(); button.targetGraphic = image;
            ColorBlock colors = button.colors; colors.highlightedColor = new Color(0.12f, 0.64f, 0.82f); colors.pressedColor = new Color(0.03f, 0.32f, 0.46f); button.colors = colors;
            Text text = MakeText(label, go.transform, 21, Color.white, FontStyle.Bold, TextAnchor.MiddleCenter); Stretch(text.rectTransform);
            return button;
        }
        private static void SetRect(RectTransform rect, Vector2 min, Vector2 max) { rect.anchorMin = min; rect.anchorMax = max; rect.offsetMin = Vector2.zero; rect.offsetMax = Vector2.zero; }
        private static void Stretch(RectTransform rect) { SetRect(rect, Vector2.zero, Vector2.one); }
        private static void EnsureFolder(string parent, string child) { string path = parent + "/" + child; if (!AssetDatabase.IsValidFolder(path)) AssetDatabase.CreateFolder(parent, child); }
    }
}
#endif