using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace Supercell.UI
{
    /// <summary>
    /// In-engine logo reveal: fade in, expand radar rings, sweep, then reveal title.
    /// This runs after Unity has started; the native platform splash remains static.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class RadarSplashAnimator : MonoBehaviour
    {
        [Header("Canvas")]
        [SerializeField] private CanvasGroup canvasGroup;
        [SerializeField] private RectTransform logo;
        [SerializeField] private Image[] radarRings = new Image[3];
        [SerializeField] private RectTransform radarSweep;
        [SerializeField] private CanvasGroup titleGroup;
        [SerializeField] private CanvasGroup studioGroup;

        [Header("Timing")]
        [SerializeField, Min(0.1f)] private float fadeInDuration = 0.45f;
        [SerializeField, Min(0.2f)] private float radarDuration = 1.8f;
        [SerializeField, Min(0.1f)] private float titleRevealDuration = 0.55f;
        [SerializeField, Min(0f)] private float holdDuration = 0.65f;
        [SerializeField, Min(0f)] private float fadeOutDuration = 0.4f;
        [SerializeField] private bool playOnEnable = true;

        [Header("Studio bumper timing")]
        [SerializeField, Min(0.1f)] private float studioRevealDuration = 0.45f;
        [SerializeField, Min(0f)] private float studioHoldDuration = 0.55f;
        [SerializeField, Min(0.1f)] private float studioFadeOutDuration = 0.35f;

        private Coroutine sequence;
        private Vector3 logoBaseScale;

        private void Awake()
        {
            if (logo != null) logoBaseScale = logo.localScale;
        }

        private void OnEnable()
        {
            if (playOnEnable) Play();
        }

        private void OnDisable()
        {
            if (sequence != null) StopCoroutine(sequence);
            sequence = null;
        }

        public void Play()
        {
            if (sequence != null) StopCoroutine(sequence);
            sequence = StartCoroutine(PlaySequence());
        }

        /// <summary>Allows a menu button or accessibility prompt to dismiss the intro.</summary>
        public void Skip()
        {
            if (sequence != null) StopCoroutine(sequence);
            sequence = null;
            gameObject.SetActive(false);
        }

        private IEnumerator PlaySequence()
        {
            if (canvasGroup != null) canvasGroup.alpha = 0f;
            if (titleGroup != null) titleGroup.alpha = 0f;
            if (studioGroup != null) studioGroup.alpha = 0f;
            if (logo != null) logo.localScale = logoBaseScale * 0.72f;

            for (int i = 0; i < radarRings.Length; i++)
            {
                if (radarRings[i] == null) continue;
                radarRings[i].enabled = true;
                Color c = radarRings[i].color;
                c.a = 0f;
                radarRings[i].color = c;
                radarRings[i].rectTransform.localScale = Vector3.one * 0.2f;
            }

            if (radarSweep != null)
            {
                radarSweep.gameObject.SetActive(true);
                radarSweep.localRotation = Quaternion.identity;
            }

            yield return Fade(canvasGroup, 0f, 1f, fadeInDuration);

            // Studio identity is deliberately shown first and on its own.
            yield return Fade(studioGroup, 0f, 1f, studioRevealDuration);
            if (studioHoldDuration > 0f)
                yield return new WaitForSecondsRealtime(studioHoldDuration);
            yield return Fade(studioGroup, 1f, 0f, studioFadeOutDuration);

            // Only after the studio bumper clears does the game identity appear.
            float elapsed = 0f;
            while (elapsed < radarDuration)
            {
                elapsed += Time.unscaledDeltaTime;
                float t = Mathf.Clamp01(elapsed / radarDuration);
                if (logo != null)
                {
                    float pulse = 0.72f + 0.28f * Mathf.SmoothStep(0f, 1f, t);
                    logo.localScale = logoBaseScale * pulse;
                }

                for (int i = 0; i < radarRings.Length; i++)
                {
                    Image ring = radarRings[i];
                    if (ring == null) continue;
                    float delay = i * 0.19f;
                    float local = Mathf.Clamp01((t - delay) / Mathf.Max(0.01f, 1f - delay));
                    ring.rectTransform.localScale = Vector3.one * Mathf.Lerp(0.2f, 2.7f, local);
                    Color c = ring.color;
                    c.a = (1f - local) * 0.8f;
                    ring.color = c;
                }

                if (radarSweep != null)
                    radarSweep.Rotate(0f, 0f, -210f * Time.unscaledDeltaTime);
                yield return null;
            }

            if (radarSweep != null) radarSweep.gameObject.SetActive(false);
            yield return Fade(titleGroup, 0f, 1f, titleRevealDuration);
            if (holdDuration > 0f) yield return new WaitForSecondsRealtime(holdDuration);
            yield return Fade(canvasGroup, 1f, 0f, fadeOutDuration);
            gameObject.SetActive(false);
            sequence = null;
        }

        private static IEnumerator Fade(CanvasGroup group, float from, float to, float duration)
        {
            if (group == null) yield break;
            if (duration <= 0f)
            {
                group.alpha = to;
                yield break;
            }

            float elapsed = 0f;
            group.alpha = from;
            while (elapsed < duration)
            {
                elapsed += Time.unscaledDeltaTime;
                group.alpha = Mathf.Lerp(from, to, Mathf.Clamp01(elapsed / duration));
                yield return null;
            }
            group.alpha = to;
        }
    }
}
