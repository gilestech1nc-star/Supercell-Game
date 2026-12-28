using UnityEngine;
using UnityEngine.EventSystems;

namespace GilesTech.Supercell.Input
{
    /// <summary>Touch joystick. Attach to a UI object with a background RectTransform and handle RectTransform.</summary>
    public sealed class VirtualJoystick : MonoBehaviour, IPointerDownHandler, IDragHandler, IPointerUpHandler
    {
        [SerializeField] private RectTransform background;
        [SerializeField] private RectTransform handle;
        [SerializeField, Range(0.2f, 1f)] private float handleRange = 0.65f;
        [SerializeField] private bool invertY;

        private Canvas canvas;
        private Camera uiCamera;
        private int activePointerId = int.MinValue;

        private void Awake()
        {
            if (background == null) background = transform as RectTransform;
            canvas = GetComponentInParent<Canvas>();
            if (canvas != null && canvas.renderMode != RenderMode.ScreenSpaceOverlay)
                uiCamera = canvas.worldCamera;
        }

        public void OnPointerDown(PointerEventData eventData)
        {
            if (activePointerId != int.MinValue) return;
            activePointerId = eventData.pointerId;
            OnDrag(eventData);
        }

        public void OnDrag(PointerEventData eventData)
        {
            if (eventData.pointerId != activePointerId || background == null || handle == null) return;
            if (!RectTransformUtility.ScreenPointToLocalPointInRectangle(
                    background, eventData.position, uiCamera, out Vector2 localPoint))
                return;

            Vector2 halfSize = background.rect.size * 0.5f;
            Vector2 normalized = new Vector2(
                halfSize.x > 0 ? localPoint.x / halfSize.x : 0,
                halfSize.y > 0 ? localPoint.y / halfSize.y : 0);
            normalized = Vector2.ClampMagnitude(normalized, 1f);

            Vector2 output = normalized;
            if (invertY) output.y *= -1f;
            MobileInputState.Move = output;
            handle.anchoredPosition = normalized * halfSize * handleRange;
        }

        public void OnPointerUp(PointerEventData eventData)
        {
            if (eventData.pointerId != activePointerId) return;
            activePointerId = int.MinValue;
            MobileInputState.Move = Vector2.zero;
            if (handle != null) handle.anchoredPosition = Vector2.zero;
        }

        private void OnDisable()
        {
            activePointerId = int.MinValue;
            MobileInputState.Move = Vector2.zero;
            if (handle != null) handle.anchoredPosition = Vector2.zero;
        }
    }
}
