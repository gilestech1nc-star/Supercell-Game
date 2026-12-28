using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using Supercell.Core;
using GilesTech.Supercell.Input;

namespace Supercell.UI
{
    /// <summary>Small scene-wired menu controller for main menu, pause and settings panels.</summary>
    public sealed class GameMenuController : MonoBehaviour
    {
        [Header("Panels")]
        [SerializeField] private GameObject mainMenuPanel;
        [SerializeField] private GameObject pausePanel;
        [SerializeField] private GameObject settingsPanel;

        [Header("Scene Flow")]
        [SerializeField] private string gameplaySceneName = "Calder_Vertical_Slice";
        [SerializeField] private string mainMenuSceneName = "MainMenu";
        [SerializeField] private SceneTransitionController sceneTransition;

        [Header("Optional Settings Controls")]
        [SerializeField] private Slider masterVolumeSlider;
        [SerializeField] private Toggle subtitlesToggle;

        private bool isPaused;
        private float previousTimeScale = 1f;

        public bool IsPaused => isPaused;

        private void Start()
        {
            if (masterVolumeSlider != null)
            {
                masterVolumeSlider.SetValueWithoutNotify(PlayerPrefs.GetFloat("supercell_volume", 1f));
                masterVolumeSlider.onValueChanged.AddListener(SetMasterVolume);
                SetMasterVolume(masterVolumeSlider.value);
            }
            else
            {
                AudioListener.volume = PlayerPrefs.GetFloat("supercell_volume", 1f);
            }

            if (subtitlesToggle != null)
            {
                subtitlesToggle.SetIsOnWithoutNotify(PlayerPrefs.GetInt("supercell_subtitles", 1) == 1);
                subtitlesToggle.onValueChanged.AddListener(SetSubtitles);
            }

            int savedQuality = PlayerPrefs.GetInt("supercell_quality", QualitySettings.GetQualityLevel());
            if (QualitySettings.names != null && QualitySettings.names.Length > 0)
                QualitySettings.SetQualityLevel(Mathf.Clamp(savedQuality, 0, QualitySettings.names.Length - 1), true);

            if (mainMenuPanel != null) mainMenuPanel.SetActive(SceneManager.GetActiveScene().name == mainMenuSceneName);
            if (pausePanel != null) pausePanel.SetActive(false);
            if (settingsPanel != null) settingsPanel.SetActive(false);
        }

        private void OnDestroy()
        {
            if (masterVolumeSlider != null) masterVolumeSlider.onValueChanged.RemoveListener(SetMasterVolume);
            if (subtitlesToggle != null) subtitlesToggle.onValueChanged.RemoveListener(SetSubtitles);
            if (isPaused) Time.timeScale = previousTimeScale;
        }

        public void StartNewGame()
        {
            SetPaused(false);
            if (!string.IsNullOrWhiteSpace(gameplaySceneName))
                LoadScene(gameplaySceneName);
            else
                Debug.LogError("Gameplay scene name has not been configured.", this);
        }

        public void TogglePause() => SetPaused(!isPaused);
        public void ResumeGame() => SetPaused(false);

        public void OpenSettings()
        {
            if (settingsPanel != null) settingsPanel.SetActive(true);
            if (pausePanel != null && isPaused) pausePanel.SetActive(false);
            if (mainMenuPanel != null && mainMenuPanel.activeSelf) mainMenuPanel.SetActive(false);
        }

        public void CloseSettings()
        {
            if (settingsPanel != null) settingsPanel.SetActive(false);
            if (isPaused && pausePanel != null) pausePanel.SetActive(true);
            else if (!isPaused && mainMenuPanel != null &&
                     SceneManager.GetActiveScene().name == mainMenuSceneName)
                mainMenuPanel.SetActive(true);
        }

        public void RestartCurrentScene()
        {
            SetPaused(false);
            string currentScene = SceneManager.GetActiveScene().name;
            if (!string.IsNullOrWhiteSpace(currentScene))
                LoadScene(currentScene);
        }

        public void ReturnToMainMenu()
        {
            SetPaused(false);
            if (!string.IsNullOrWhiteSpace(mainMenuSceneName))
                LoadScene(mainMenuSceneName);
        }

        public void SetMasterVolume(float value)
        {
            AudioListener.volume = Mathf.Clamp01(value);
            PlayerPrefs.SetFloat("supercell_volume", AudioListener.volume);
            PlayerPrefs.Save();
        }

        public void SetSubtitles(bool enabled)
        {
            PlayerPrefs.SetInt("supercell_subtitles", enabled ? 1 : 0);
            PlayerPrefs.Save();
        }

        public void SetQualityLevel(int level)
        {
            if (QualitySettings.names == null || QualitySettings.names.Length == 0)
            {
                Debug.LogWarning("No Unity quality levels are configured.", this);
                return;
            }

            int safeLevel = Mathf.Clamp(level, 0, QualitySettings.names.Length - 1);
            QualitySettings.SetQualityLevel(safeLevel, true);
            PlayerPrefs.SetInt("supercell_quality", safeLevel);
            PlayerPrefs.Save();
        }

        public void QuitGame()
        {
            SetPaused(false);
            Application.Quit();
        }

        private void LoadScene(string sceneName)
        {
            MobileInputState.ResetAll();
            SceneTransitionController transition = sceneTransition != null
                ? sceneTransition
                : SceneTransitionController.Instance;

            if (transition != null)
            {
                transition.LoadScene(sceneName);
                return;
            }

            SceneManager.LoadScene(sceneName);
        }

        private void SetPaused(bool paused)
        {
            if (isPaused == paused) return;
            MobileInputState.ResetAll();

            if (paused)
            {
                previousTimeScale = Time.timeScale;
                Time.timeScale = 0f;
            }
            else
            {
                Time.timeScale = previousTimeScale <= 0f ? 1f : previousTimeScale;
            }

            isPaused = paused;
            if (pausePanel != null) pausePanel.SetActive(paused);
            if (settingsPanel != null && !paused) settingsPanel.SetActive(false);
        }
    }
}