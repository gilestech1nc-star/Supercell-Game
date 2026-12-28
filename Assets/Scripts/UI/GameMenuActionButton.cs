using UnityEngine;
using UnityEngine.UI;

namespace Supercell.UI
{
    /// <summary>Runtime-binds a generated menu button to a GameMenuController action.</summary>
    [RequireComponent(typeof(Button))]
    public sealed class GameMenuActionButton : MonoBehaviour
    {
        public enum ActionType { TogglePause, Resume, RestartCurrentScene }

        [SerializeField] private GameMenuController menu;
        [SerializeField] private ActionType actionType;

        private Button button;

        private void Awake()
        {
            button = GetComponent<Button>();
            if (menu == null) menu = FindObjectOfType<GameMenuController>();
        }

        private void OnEnable()
        {
            if (button == null) button = GetComponent<Button>();
            button.onClick.AddListener(InvokeAction);
        }

        private void OnDisable()
        {
            if (button != null) button.onClick.RemoveListener(InvokeAction);
        }

        private void InvokeAction()
        {
            if (menu == null) return;
            switch (actionType)
            {
                case ActionType.TogglePause: menu.TogglePause(); break;
                case ActionType.Resume: menu.ResumeGame(); break;
                case ActionType.RestartCurrentScene: menu.RestartCurrentScene(); break;
            }
        }
    }
}
