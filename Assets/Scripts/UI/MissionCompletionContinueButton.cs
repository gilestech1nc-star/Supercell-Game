using UnityEngine;
using UnityEngine.UI;

namespace Supercell.UI
{
    /// <summary>Runtime-binds the mission completion continue button to its presenter.</summary>
    [RequireComponent(typeof(Button))]
    public sealed class MissionCompletionContinueButton : MonoBehaviour
    {
        [SerializeField] private MissionCompletionPanel completionPanel;
        private Button button;

        private void Awake()
        {
            button = GetComponent<Button>();
        }

        private void OnEnable()
        {
            if (button == null) button = GetComponent<Button>();
            button.onClick.AddListener(Continue);
        }

        private void OnDisable()
        {
            if (button != null) button.onClick.RemoveListener(Continue);
        }

        private void Continue()
        {
            if (completionPanel != null) completionPanel.ContinuePressed();
        }
    }
}
