using UnityEngine;

namespace Supercell.UI
{
    /// <summary>Keeps HUD/menu content inside display cutouts and system gesture areas.</summary>
    [RequireComponent(typeof(RectTransform))]
    public sealed class SafeAreaFitter : MonoBehaviour
    {
        private RectTransform rectTransform;
        private Rect lastSafeArea;
        private Vector2Int lastResolution;
        private ScreenOrientation lastOrientation;

        private void Awake()
        {
            rectTransform = GetComponent<RectTransform>();
            ApplySafeArea();
        }

        private void Update()
        {
            if (lastSafeArea != Screen.safeArea ||
                lastResolution.x != Screen.width || lastResolution.y != Screen.height ||
                lastOrientation != Screen.orientation)
                ApplySafeArea();
        }

        private void ApplySafeArea()
        {
            if (rectTransform == null) rectTransform = GetComponent<RectTransform>();

            Rect safe = Screen.safeArea;
            lastSafeArea = safe;
            lastResolution = new Vector2Int(Screen.width, Screen.height);
            lastOrientation = Screen.orientation;

            Vector2 anchorMin = safe.position;
            Vector2 anchorMax = safe.position + safe.size;
            anchorMin.x /= Mathf.Max(1, Screen.width);
            anchorMin.y /= Mathf.Max(1, Screen.height);
            anchorMax.x /= Mathf.Max(1, Screen.width);
            anchorMax.y /= Mathf.Max(1, Screen.height);

            rectTransform.anchorMin = anchorMin;
            rectTransform.anchorMax = anchorMax;
            rectTransform.offsetMin = Vector2.zero;
            rectTransform.offsetMax = Vector2.zero;
        }
    }
}