using UnityEngine;
using Supercell.Dialogue;
using Supercell.Characters;

namespace Supercell.Interaction
{
    /// <summary>Place on an NPC or investigation object to make it discoverable by PlayerInteraction.</summary>
    public sealed class InteractableTarget : MonoBehaviour
    {
        [SerializeField] private string prompt = "INTERACT";
        [SerializeField] private DialogueSequence dialogue;
        [SerializeField] private string objectiveIdOnUse = "";
        [SerializeField, Min(1)] private int objectiveProgress = 1;
        [SerializeField] private bool oneShot = true;
        [SerializeField] private bool requireObjectiveActive = false;
        [Header("Optional Story Choice Effect")]
        [SerializeField] private CharacterRelationship relationship;
        [SerializeField, Range(-25, 25)] private int trustChange;

        private bool used;
        private Supercell.Gameplay.MissionManager mission;

        private void Awake()
        {
            mission = FindObjectOfType<Supercell.Gameplay.MissionManager>();
        }

        public string Prompt => prompt;
        public bool CanInteract
        {
            get
            {
                if (used || (dialogue == null && string.IsNullOrWhiteSpace(objectiveIdOnUse))) return false;
                if (!requireObjectiveActive || string.IsNullOrWhiteSpace(objectiveIdOnUse)) return true;
                return mission != null && mission.CurrentObjective != null &&
                    string.Equals(mission.CurrentObjective.Id, objectiveIdOnUse, System.StringComparison.Ordinal);
            }
        }

        public bool Interact()
        {
            if (!CanInteract) return false;

            bool startedDialogue = false;
            if (dialogue != null)
            {
                DialogueManager manager = DialogueManager.Instance;
                if (manager == null || manager.IsPlaying) return false;
                startedDialogue = manager.Begin(dialogue);
                if (!startedDialogue) return false;
            }

            if (!string.IsNullOrWhiteSpace(objectiveIdOnUse))
            {
                if (mission != null)
                    mission.AddProgress(objectiveIdOnUse, objectiveProgress);
            }

            if (relationship != null && trustChange != 0)
                relationship.ChangeTrust(trustChange);

            if (oneShot) used = true;
            return startedDialogue || !string.IsNullOrWhiteSpace(objectiveIdOnUse);
        }
    }
}