using UnityEngine;
using UnityEngine.UI;
using Supercell.Gameplay;

namespace Supercell.UI
{
    /// <summary>Shows mission completion on a fresh finish or when a completed save is restored.</summary>
    public sealed class MissionCompletionPanel : MonoBehaviour
    {
        [SerializeField] private MissionManager mission;
        [SerializeField] private GameObject panel;
        [SerializeField] private Text titleText;
        [SerializeField] private Text detailText;

        private void Awake()
        {
            if (mission == null) mission = FindObjectOfType<MissionManager>();
            if (panel != null) panel.SetActive(false);
        }

        private void OnEnable()
        {
            if (mission == null) mission = FindObjectOfType<MissionManager>();
            if (mission == null) return;
            mission.MissionCompleted += Show;
            mission.ProgressRestored += RefreshFromRestoredProgress;
            RefreshFromRestoredProgress();
        }

        private void OnDisable()
        {
            if (mission == null) return;
            mission.MissionCompleted -= Show;
            mission.ProgressRestored -= RefreshFromRestoredProgress;
        }

        private void RefreshFromRestoredProgress()
        {
            if (mission != null && mission.IsComplete) Show();
            else if (panel != null) panel.SetActive(false);
        }

        private void Show()
        {
            if (titleText != null) titleText.text = "MISSION COMPLETE";
            if (detailText != null) detailText.text = "You uncovered another piece of the signal.";
            if (panel != null) panel.SetActive(true);
        }

        public void ContinuePressed()
        {
            if (panel != null) panel.SetActive(false);
        }
    }
}