using UnityEngine;

namespace Supercell.Gameplay
{
    /// <summary>Place on a trigger collider to advance one mission objective when the player enters.</summary>
    [RequireComponent(typeof(Collider))]
    public sealed class MissionObjectiveTrigger : MonoBehaviour
    {
        [SerializeField] private MissionManager mission;
        [SerializeField] private string objectiveId;
        [SerializeField] private string playerTag = "Player";
        [SerializeField] private bool disableAfterActivation = true;

        private bool activated;

        private void Reset()
        {
            Collider trigger = GetComponent<Collider>();
            trigger.isTrigger = true;
        }

        private void OnTriggerEnter(Collider other)
        {
            if (activated || mission == null || !other.CompareTag(playerTag)) return;
            if (!mission.AddProgress(objectiveId)) return;

            activated = true;
            if (disableAfterActivation) gameObject.SetActive(false);
        }
    }
}