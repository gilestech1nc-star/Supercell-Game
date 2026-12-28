using UnityEngine;
using UnityEngine.EventSystems;

namespace GilesTech.Supercell.Input
{
    /// <summary>Attach to a UI Button/Image to map touch presses to gameplay actions.</summary>
    public sealed class MobileActionButton : MonoBehaviour, IPointerDownHandler, IPointerUpHandler
    {
        public enum ActionType { Jump, Interact, Ability, Sprint, Shield, Dash }

        [SerializeField] private ActionType actionType;
        private bool isHeld;
        private int activePointerId = int.MinValue;

        public void OnPointerDown(PointerEventData eventData)
        {
            if (activePointerId != int.MinValue) return;
            activePointerId = eventData.pointerId;

            switch (actionType)
            {
                case ActionType.Jump: MobileInputState.PressJump(); break;
                case ActionType.Interact: MobileInputState.PressInteract(); break;
                case ActionType.Ability: MobileInputState.PressAbility(); break;
                case ActionType.Shield: MobileInputState.PressShield(); break;
                case ActionType.Dash: MobileInputState.PressDash(); break;
                case ActionType.Sprint:
                    isHeld = true;
                    MobileInputState.SprintHeld = true;
                    break;
            }
        }

        public void OnPointerUp(PointerEventData eventData)
        {
            if (eventData.pointerId != activePointerId) return;
            activePointerId = int.MinValue;
            Release();
        }

        private void OnDisable()
        {
            activePointerId = int.MinValue;
            Release();
        }

        private void Release()
        {
            if (!isHeld) return;
            isHeld = false;
            MobileInputState.SprintHeld = false;
        }
    }
}
