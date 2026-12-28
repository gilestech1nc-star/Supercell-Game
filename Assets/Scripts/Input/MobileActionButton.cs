using UnityEngine;
using UnityEngine.EventSystems;

namespace GilesTech.Supercell.Input
{
    /// <summary>Attach to a UI Button/Image to map touch presses to gameplay actions.</summary>
    public sealed class MobileActionButton : MonoBehaviour, IPointerDownHandler, IPointerUpHandler
    {
        public enum ActionType { Jump, Interact, Ability, Sprint }

        [SerializeField] private ActionType actionType;
        private bool isHeld;\n        private int activePointerId = int.MinValue;

        public void OnPointerDown(PointerEventData eventData)
        {
            switch (actionType)
            {
                case ActionType.Jump: MobileInputState.PressJump(); break;
                case ActionType.Interact: MobileInputState.PressInteract(); break;
                case ActionType.Ability: MobileInputState.PressAbility(); break;
                case ActionType.Sprint:
                    isHeld = true;
                    MobileInputState.SprintHeld = true;
                    break;
            }
        }

        public void OnPointerUp(PointerEventData eventData)\n        {\n            if (eventData.pointerId != activePointerId) return;\n            activePointerId = int.MinValue;\n            Release();\n        }

        private void OnDisable()\n        {\n            activePointerId = int.MinValue;\n            Release();\n        }

        private void Release()
        {
            if (!isHeld) return;
            isHeld = false;
            MobileInputState.SprintHeld = false;
        }
    }
}