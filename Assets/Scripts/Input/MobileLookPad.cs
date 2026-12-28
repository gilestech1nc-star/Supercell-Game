using UnityEngine;
using UnityEngine.EventSystems;

namespace GilesTech.Supercell.Input
{
    /// <summary>
    /// Transparent right-side touch surface for orbiting the third-person camera.
    /// Place it over the right half of the gameplay canvas and keep it behind action buttons.
    /// </summary>
    public sealed class MobileLookPad : MonoBehaviour, IPointerDownHandler, IDragHandler, IPointerUpHandler
    {
        [SerializeField, Min(0.01f)] private float sensitivity = 1f;
        private int activePointerId = int.MinValue;
        private Canvas parentCanvas;

        private void Awake() => parentCanvas = GetComponentInParent<Canvas>();

        public void OnPointerDown(PointerEventData eventData)
        {
            if (activePointerId != int.MinValue) return;
            activePointerId = eventData.pointerId;
        }

        public void OnDrag(PointerEventData eventData)
        {
            if (eventData.pointerId != activePointerId) return;
            float scale = parentCanvas != null ? Mathf.Max(0.01f, parentCanvas.scaleFactor) : 1f;
            MobileInputState.AddLookDelta(eventData.delta / scale * sensitivity);
        }

        public void OnPointerUp(PointerEventData eventData)
        {
            if (eventData.pointerId == activePointerId)
                activePointerId = int.MinValue;
        }

        private void OnDisable()
        {
            activePointerId = int.MinValue;
            MobileInputState.ConsumeLookDelta();
        }
    }
}