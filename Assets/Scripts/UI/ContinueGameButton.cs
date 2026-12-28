using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using Supercell.Core;

namespace Supercell.UI
{
    [RequireComponent(typeof(Button))]
    public sealed class ContinueGameButton : MonoBehaviour
    {
        [SerializeField] private string gameplaySceneName = "Calder_Vertical_Slice";
        [SerializeField] private string saveSlot = "slot_01";
        [SerializeField] private Text label;
        private Button button;

        private void Awake()
        {
            button = GetComponent<Button>();
            if (label == null) label = GetComponentInChildren<Text>();
            button.onClick.AddListener(Continue);
            Refresh();
        }

        private void OnEnable() => Refresh();

        private void OnDestroy()
        {
            if (button != null) button.onClick.RemoveListener(Continue);
        }

        public void Refresh()
        {
            if (button == null) button = GetComponent<Button>();
            bool hasSave = PlayerPrefs.GetInt("supercell." + saveSlot + ".has_checkpoint", 0) == 1;
            button.interactable = hasSave;
            if (label != null) label.color = hasSave ? Color.white : new Color(0.55f, 0.62f, 0.68f, 0.7f);
        }

        private void Continue()
        {
            if (PlayerPrefs.GetInt("supercell." + saveSlot + ".has_checkpoint", 0) != 1)
            {
                Refresh();
                return;
            }
            if (string.IsNullOrWhiteSpace(gameplaySceneName)) return;

            SceneTransitionController transition = SceneTransitionController.Instance;
            if (transition != null)
                transition.LoadScene(gameplaySceneName);
            else
                SceneManager.LoadScene(gameplaySceneName);
        }
    }
}