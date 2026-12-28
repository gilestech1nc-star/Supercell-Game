using System;
using UnityEngine;

namespace Supercell.Gameplay
{
    [Serializable]
    public sealed class MissionObjective
    {
        [SerializeField] private string id;
        [SerializeField] private string title;
        [SerializeField, Min(1)] private int requiredCount = 1;
        [SerializeField] private int currentCount;

        public string Id => id;
        public string Title => title;
        public int RequiredCount => Mathf.Max(1, requiredCount);
        public int CurrentCount => Mathf.Clamp(currentCount, 0, RequiredCount);
        public bool IsComplete => CurrentCount >= RequiredCount;
        public float Progress => (float)CurrentCount / RequiredCount;

        public MissionObjective(string objectiveId, string objectiveTitle, int count = 1)
        {
            id = objectiveId;
            title = objectiveTitle;
            requiredCount = Mathf.Max(1, count);
            currentCount = 0;
        }

        public bool AddProgress(int amount = 1)
        {
            if (IsComplete || amount <= 0) return false;
            currentCount = Mathf.Min(RequiredCount, currentCount + amount);
            return true;
        }

        public void SetProgress(int value) => currentCount = Mathf.Clamp(value, 0, RequiredCount);
        public void ResetProgress() => currentCount = 0;
    }
}