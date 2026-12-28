using UnityEngine;
using UnityEngine.UI;
using Supercell.Save;

namespace Supercell.UI
{
    /// <summary>Displays the offline guest identity in the main menu.</summary>
    [RequireComponent(typeof(Text))]
    public sealed class LocalPlayerProfileBadge : MonoBehaviour
    {
        private Text label;

        private void Awake()
        {
            LocalPlayerProfile.EnsureCreated();
            label = GetComponent<Text>();
            Refresh();
        }

        private void OnEnable() => Refresh();

        public void Refresh()
        {
            if (label == null) label = GetComponent<Text>();
            if (label != null)
                label.text = "PLAYER  /  " + LocalPlayerProfile.DisplayName.ToUpperInvariant() + "  /  OFFLINE";
        }
    }
}
