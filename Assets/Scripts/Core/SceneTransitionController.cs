using System.Collections;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace Supercell.Core
{
    /// <summary>Optional persistent loading overlay for scene changes. Falls back to native scene flow when not installed.</summary>
    public sealed class SceneTransitionController : MonoBehaviour
    {
        public static SceneTransitionController Instance { get; private set; }

        [Header("Optional loading UI")]
        [SerializeField] private CanvasGroup loadingGroup;
        [SerializeField] private Slider progressSlider;
        [SerializeField] private Text statusLabel;

        [Header("Timing")]
        [SerializeField, Min(0f)] private float fadeDuration = 0.2f;
        [SerializeField, Min(0f)] private float minimumDisplayTime = 0.65f;

        private bool isLoading;
        public bool IsLoading => isLoading;

        private void Awake()
        {
            if (Instance != null && Instance != this)
            {
                Destroy(gameObject);
                return;
            }

            Instance = this;
            DontDestroyOnLoad(gameObject);
            SetOverlay(false, 0f);
        }

        private void OnDestroy()
        {
            if (Instance == this) Instance = null;
        }

        public bool LoadScene(string sceneName)
        {
            if (isLoading || string.IsNullOrWhiteSpace(sceneName))
                return false;

            StartCoroutine(LoadSceneRoutine(sceneName));
            return true;
        }

        private IEnumerator LoadSceneRoutine(string sceneName)
        {
            isLoading = true;
            float startedAt = Time.unscaledTime;
            SetOverlay(true, 0f);
            if (statusLabel != null) statusLabel.text = "PREPARING";

            yield return FadeOverlay(1f);

            AsyncOperation operation = SceneManager.LoadSceneAsync(sceneName, LoadSceneMode.Single);
            if (operation == null)
            {
                Debug.LogError("Could not start loading scene: " + sceneName, this);
                isLoading = false;
                yield return FadeOverlay(0f);
                SetOverlay(false, 0f);
                yield break;
            }

            operation.allowSceneActivation = false;
            while (operation.progress < 0.9f)
            {
                UpdateProgress(Mathf.Clamp01(operation.progress / 0.9f));
                yield return null;
            }

            float remaining = minimumDisplayTime - (Time.unscaledTime - startedAt);
            while (remaining > 0f)
            {
                UpdateProgress(1f);
                remaining -= Time.unscaledDeltaTime;
                yield return null;
            }

            UpdateProgress(1f);
            if (statusLabel != null) statusLabel.text = "READY";
            operation.allowSceneActivation = true;
            while (!operation.isDone) yield return null;

            // The persistent overlay is hidden after the new scene is active.
            yield return FadeOverlay(0f);
            SetOverlay(false, 0f);
            isLoading = false;
        }

        private void UpdateProgress(float value)
        {
            if (progressSlider != null) progressSlider.SetValueWithoutNotify(value);
        }

        private void SetOverlay(bool visible, float alpha)
        {
            if (loadingGroup == null) return;
            loadingGroup.gameObject.SetActive(visible);
            loadingGroup.alpha = alpha;
            loadingGroup.interactable = false;
            loadingGroup.blocksRaycasts = visible;
        }

        private IEnumerator FadeOverlay(float target)
        {
            if (loadingGroup == null)
            {
                yield return null;
                yield break;
            }

            loadingGroup.gameObject.SetActive(true);
            float start = loadingGroup.alpha;
            if (fadeDuration <= 0f)
            {
                loadingGroup.alpha = target;
                yield break;
            }

            float elapsed = 0f;
            while (elapsed < fadeDuration)
            {
                elapsed += Time.unscaledDeltaTime;
                loadingGroup.alpha = Mathf.Lerp(start, target, Mathf.Clamp01(elapsed / fadeDuration));
                yield return null;
            }

            loadingGroup.alpha = target;
        }
    }
}
