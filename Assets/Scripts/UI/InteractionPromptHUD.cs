using UnityEngine;
using UnityEngine.UI;
using Supercell.Interaction;

namespace Supercell.UI
{
    /// <summary>Displays the nearby interaction prompt without owning targeting logic.</summary>
    public sealed class InteractionPromptHUD : MonoBehaviour
    {
        [SerializeField] private PlayerInteraction interaction;
        [SerializeField] private CanvasGroup group;
        [SerializeField] private Text promptText;

        private void OnEnable()
        {
            if (interaction == null) interaction = FindObjectOfType<PlayerInteraction>();
            if (interaction == null) return;
            interaction.PromptChanged += Refresh;
            Refresh(string.Empty, false);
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