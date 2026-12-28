using System;
using System.Collections.Generic;
using UnityEngine;
using Supercell.Dialogue;
using Supercell.Gameplay;

namespace Supercell.Companion
{
    [Serializable]
    public sealed class EchoHint
    {
        [SerializeField] private string objectiveId = "";
        [SerializeField] private DialogueSequence dialogue;

        public string ObjectiveId => objectiveId;
        public DialogueSequence Dialogue => dialogue;
    }

    /// <summary>
    /// ECHO is the player's in-world research companion. This first version uses authored,
    /// offline dialogue assets; it is not a networked or generative AI service.
    /// </summary>
    public sealed class EchoCompanion : MonoBehaviour
    {
        [SerializeField] private MissionManager mission;
        [SerializeField] private List<EchoHint> hints = new List<EchoHint>();
        [SerializeField] private float hintCooldown = 8f;

        public event Action HintUnavailable;
        private float nextHintTime;

        private void Awake()
        {
            if (mission == null) mission = FindObjectOfType<MissionManager>();
        }

        public bool RequestHint()
        {
            if (Time.time < nextHintTime || mission == null ||
                DialogueManager.Instance == null || DialogueManager.Instance.IsPlaying)
                return false;

            MissionObjective objective = mission.CurrentObjective;
            if (objective == null)
            {
                HintUnavailable?.Invoke();
                return false;
            }

            for (int i = 0; i < hints.Count; i++)
            {
                EchoHint hint = hints[i];
                if (hint == null || hint.Dialogue == null ||
                    !string.Equals(hint.ObjectiveId, objective.Id, StringComparison.Ordinal))
                    continue;

                if (!DialogueManager.Instance.Begin(hint.Dialogue)) return false;
                nextHintTime = Time.time + hintCooldown;
                return true;
            }

            HintUnavailable?.Invoke();
            return false;
        }
    }
}