using UnityEngine;
using UnityEngine.UI;
using Supercell.Dialogue;

namespace Supercell.UI
{
    /// <summary>Runtime-binds a dialogue continue button to its dialogue manager.</summary>
    [RequireComponent(typeof(Button))]
    public sealed class DialogueContinueButton : MonoBehaviour
    {
        [SerializeField] private DialogueManager dialogue;
        private Button button;

        private void Awake()
        {
            button = GetComponent<Button>();
            if (dialogue == null) dialogue = DialogueManager.Instance;
        }

        private void OnEnable()
        {
            if (button == null) button = GetComponent<Button>();
            button.onClick.AddListener(Advance);
        }

        private void OnDisable()
        {
            if (button != null) button.onClick.RemoveListener(Advance);
        }

        private void Advance()
        {
            if (dialogue != null) dialogue.Advance();
        }
    }
}
