using UnityEngine;
using UnityEngine.UI;

namespace Supercell.Dialogue
{
    /// <summary>Connects the dialogue runtime to legacy Unity UI Text and a CanvasGroup.</summary>
    public sealed class DialogueUI : MonoBehaviour
    {
        [SerializeField] private DialogueManager dialogue;
        [SerializeField] private CanvasGroup panel;
        [SerializeField] private Text speakerText;
        [SerializeField] private Text dialogueText;
        [SerializeField] private Text counterText;

        private void Awake()
        {
            if (dialogue == null) dialogue = DialogueManager.Instance;
            SetVisible(false);
        }

        private void OnEnable()
        {
            if (dialogue == null) dialogue = DialogueManager.Instance;
            if (dialogue == null) return;

            dialogue.LineChanged += ShowLine;
            dialogue.DialogueEnded += Hide;
        }

        private void OnDisable()
        {
            if (dialogue == null) return;
            dialogue.LineChanged -= ShowLine;
            dialogue.DialogueEnded -= Hide;
        }

        public void ContinuePressed()
        {
            if (dialogue != null) dialogue.Advance();
        }

        private void ShowLine(DialogueLine line, int current, int total)
        {
            if (line == null) return;
            if (speakerText != null) speakerText.text = line.Speaker;
            if (dialogueText != null) dialogueText.text = line.Text;
            if (counterText != null) counterText.text = current.ToString("00") + " / " + total.ToString("00");
            SetVisible(true);
        }

        private void Hide()
        {
            SetVisible(false);
        }

        private void SetVisible(bool visible)
        {
            if (panel == null) return;
            panel.alpha = visible ? 1f : 0f;
            panel.interactable = visible;
            panel.blocksRaycasts = visible;
        }
    }
}