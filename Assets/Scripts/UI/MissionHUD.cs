using UnityEngine;
using UnityEngine.UI;
using Supercell.Gameplay;

namespace Supercell.UI
{
    /// <summary>Optional HUD presenter using built-in Unity UI Text components.</summary>
    public sealed class MissionHUD : MonoBehaviour
    {
        [SerializeField] private MissionManager mission;
        [SerializeField] private Text missionTitleText;
        [SerializeField] private Text objectiveText;
        [SerializeField] private Text progressText;
        [SerializeField] private CanvasGroup hudGroup;

        private void OnEnable()
        {
            if (mission == null) mission = FindObjectOfType<MissionManager>();
            if (mission == null)
            {
                Debug.LogWarning("MissionHUD could not find a MissionManager.", this);
                return;
            }
            mission.ObjectiveChanged += Refresh;
            mission.MissionCompleted += ShowComplete;
            Refresh(mission.CurrentObjective, mission.CompletedCount, mission.Objectives.Count);
        }

        private void OnDisable()
        {
            if (mission == null) return;
            mission.ObjectiveChanged -= Refresh;
            mission.MissionCompleted -= ShowComplete;
        }

        public void SetVisible(bool visible)
        {
            if (hudGroup == null) return;
            hudGroup.alpha = visible ? 1f : 0f;
            hudGroup.interactable = visible;
            hudGroup.blocksRaycasts = false;
        }

        private void Refresh(MissionObjective objective, int completed, int total)
        {
            if (missionTitleText != null) missionTitleText.text = mission.MissionTitle;
            if (objectiveText != null)
                objectiveText.text = objective == null ? "MISSION COMPLETE" : objective.Title;
            if (progressText != null)
                progressText.text = total <= 0 ? string.Empty : $"{completed:00} / {total:00}";
        }

        private void ShowComplete()
        {
            Refresh(null, mission.CompletedCount, mission.Objectives.Count);
        }
    }
}