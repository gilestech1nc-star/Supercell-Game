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
        [Header("Optional Story Choice Effect")]
        [SerializeField] private CharacterRelationship relationship;
        [SerializeField, Range(-25, 25)] private int trustChange;

        private bool used;

        public string Prompt => prompt;
        public bool CanInteract => !used && (dialogue != null || !string.IsNullOrWhiteSpace(objectiveIdOnUse));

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
                Supercell.Gameplay.MissionManager mission =
                    FindObjectOfType<Supercell.Gameplay.MissionManager>();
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