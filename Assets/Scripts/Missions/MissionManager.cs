using System;
using System.Collections.Generic;
using UnityEngine;

namespace Supercell.Gameplay
{
    /// <summary>Scene-level mission progression. Assign objectives in order in the Inspector.</summary>
    public sealed class MissionManager : MonoBehaviour
    {
        [SerializeField] private string missionTitle = "MISSION 01 — FIND DIAMOND";
        [SerializeField] private List<MissionObjective> objectives = new List<MissionObjective>();

        public event Action<MissionObjective, int, int> ObjectiveChanged;
        public event Action MissionCompleted;
        public event Action ProgressRestored;

        public string MissionTitle => missionTitle;
        public IReadOnlyList<MissionObjective> Objectives => objectives;
        public bool IsComplete => objectives.Count > 0 && CurrentObjective == null;
        public MissionObjective CurrentObjective
        {
            get
            {
                for (int i = 0; i < objectives.Count; i++)
                    if (!objectives[i].IsComplete) return objectives[i];
                return null;
            }
        }

        public int CompletedCount
        {
            get
            {
                int count = 0;
                for (int i = 0; i < objectives.Count; i++)
                    if (objectives[i].IsComplete) count++;
                return count;
            }
        }

        public bool AddProgress(string objectiveId, int amount = 1)
        {
            if (string.IsNullOrWhiteSpace(objectiveId) || amount <= 0) return false;

            for (int i = 0; i < objectives.Count; i++)
            {
                MissionObjective objective = objectives[i];
                if (!string.Equals(objective.Id, objectiveId, StringComparison.Ordinal)) continue;

                // Objectives are authored as a linear mission sequence. Ignore early
                // triggers for later objectives until the current objective is complete.
                if (objective != CurrentObjective || objective.IsComplete ||
                    !objective.AddProgress(amount))
                    return false;

                ObjectiveChanged?.Invoke(objective, CompletedCount, objectives.Count);
                if (IsComplete) MissionCompleted?.Invoke();
                return true;
            }

            Debug.LogWarning($"Mission objective '{objectiveId}' was not found.", this);
            return false;
        }

        public void ResetMission()
        {
            for (int i = 0; i < objectives.Count; i++) objectives[i].ResetProgress();
            ObjectiveChanged?.Invoke(CurrentObjective, 0, objectives.Count);
            ProgressRestored?.Invoke();
        }

        public void SaveProgress(string keyPrefix)
        {
            if (string.IsNullOrWhiteSpace(keyPrefix)) return;
            PlayerPrefs.SetInt(keyPrefix + ".count", objectives.Count);
            for (int i = 0; i < objectives.Count; i++)
            {
                string id = objectives[i].Id;
                if (!string.IsNullOrWhiteSpace(id))
                    PlayerPrefs.SetInt(keyPrefix + "." + id, objectives[i].CurrentCount);
            }
            PlayerPrefs.Save();
        }

        public void LoadProgress(string keyPrefix)
        {
            if (string.IsNullOrWhiteSpace(keyPrefix)) return;
            if (PlayerPrefs.GetInt(keyPrefix + ".count", -1) != objectives.Count) return;

            for (int i = 0; i < objectives.Count; i++)
            {
                string id = objectives[i].Id;
                if (!string.IsNullOrWhiteSpace(id))
                    objectives[i].SetProgress(PlayerPrefs.GetInt(keyPrefix + "." + id, 0));
            }

            ObjectiveChanged?.Invoke(CurrentObjective, CompletedCount, objectives.Count);
            ProgressRestored?.Invoke();
        }

        private void Start()
        {
            ObjectiveChanged?.Invoke(CurrentObjective, CompletedCount, objectives.Count);
            if (objectives.Count == 0) Debug.LogWarning("Mission has no objectives assigned.", this);
        }
    }
}