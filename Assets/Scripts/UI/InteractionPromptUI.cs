using UnityEngine;
using UnityEngine.UI;
using Supercell.Interaction;

namespace Supercell.UI
{
    /// <summary>Shows the current camera-targeted interaction prompt.</summary>
    public sealed class InteractionPromptUI : MonoBehaviour
    {
        [SerializeField] private PlayerInteraction interaction;
        [SerializeField] private Text promptText;
        [SerializeField] private CanvasGroup group;

        private void OnEnable()
        {
            if (interaction == null) interaction = FindObjectOfType<PlayerInteraction>();
            if (interaction == null) return;

            interaction.PromptChanged += Refresh;
            Refresh(interaction.CurrentPrompt, interaction.HasCurrentTarget);
        }

        private void OnDisable()
        {
            if (interaction != null) interaction.PromptChanged -= Refresh;
        }

        private void Refresh(string prompt, bool visible)
        {
            if (promptText != null) promptText.text = prompt;
            if (group == null) return;
            group.alpha = visible ? 1f : 0f;
            group.interactable = visible;
            group.blocksRaycasts = false;
        }
    }
}
