using UnityEngine;
using Supercell.Gameplay;

namespace Supercell.Save
{
    /// <summary>
    /// Stores a local checkpoint and mission objective progress. This is a simple
    /// single-device save foundation, not cloud sync or tamper-proof storage.
    /// </summary>
    public sealed class CheckpointSystem : MonoBehaviour
    {
        [SerializeField] private Transform player;
        [SerializeField] private MissionManager mission;
        [SerializeField] private string saveSlot = "slot_01";
        [SerializeField] private bool loadCheckpointOnStart = true;

        private string Prefix => "supercell." + saveSlot + ".";

        private void Awake()
        {
            if (player == null)
            {
                ThirdPersonPlayerControllerRef found = FindObjectOfType<ThirdPersonPlayerControllerRef>();
                if (found != null) player = found.transform;
            }
            if (mission == null) mission = FindObjectOfType<MissionManager>();
        }

        private void Start()
        {
            if (loadCheckpointOnStart) LoadCheckpoint();
        }

        public void SetCheckpoint(Transform checkpoint)
        {
            if (checkpoint == null || player == null) return;
            player.SetPositionAndRotation(checkpoint.position, checkpoint.rotation);
            SaveCheckpoint();
        }

        public void SaveCheckpoint()
        {
            if (player == null) return;

            Vector3 p = player.position;
            Vector3 r = player.eulerAngles;
            PlayerPrefs.SetFloat(Prefix + "px", p.x);
            PlayerPrefs.SetFloat(Prefix + "py", p.y);
            PlayerPrefs.SetFloat(Prefix + "pz", p.z);
            PlayerPrefs.SetFloat(Prefix + "rx", r.x);
            PlayerPrefs.SetFloat(Prefix + "ry", r.y);
            PlayerPrefs.SetFloat(Prefix + "rz", r.z);
            PlayerPrefs.SetInt(Prefix + "has_checkpoint", 1);

            if (mission != null) mission.SaveProgress(Prefix + "mission");
            PlayerPrefs.Save();
        }

        public bool LoadCheckpoint()
        {
            if (player == null || PlayerPrefs.GetInt(Prefix + "has_checkpoint", 0) != 1)
                return false;

            Vector3 position = new Vector3(
                PlayerPrefs.GetFloat(Prefix + "px"),
                PlayerPrefs.GetFloat(Prefix + "py"),
                PlayerPrefs.GetFloat(Prefix + "pz"));
            Vector3 rotation = new Vector3(
                PlayerPrefs.GetFloat(Prefix + "rx"),
                PlayerPrefs.GetFloat(Prefix + "ry"),
                PlayerPrefs.GetFloat(Prefix + "rz"));

            CharacterController controller = player.GetComponent<CharacterController>();
            if (controller != null) controller.enabled = false;
            player.SetPositionAndRotation(position, Quaternion.Euler(rotation));
            if (controller != null) controller.enabled = true;

            if (mission != null) mission.LoadProgress(Prefix + "mission");
            return true;
        }

        public void ClearSave()
        {
            PlayerPrefs.DeleteKey(Prefix + "has_checkpoint");
            PlayerPrefs.Save();
        }
    }

    /// <summary>
    /// Marker component used to identify a player root without hard-coding a project namespace.
    /// Add this to the same object as the CharacterController.
    /// </summary>
    public sealed class ThirdPersonPlayerControllerRef : MonoBehaviour { }

    /// <summary>Attach to a trigger volume to save a checkpoint when the player enters.</summary>
    public sealed class CheckpointTrigger : MonoBehaviour
    {
        [SerializeField] private CheckpointSystem checkpointSystem;
        [SerializeField] private string playerTag = "Player";
        [SerializeField] private Transform respawnPoint;

        private void Awake()
        {
            if (checkpointSystem == null) checkpointSystem = FindObjectOfType<CheckpointSystem>();
            if (respawnPoint == null) respawnPoint = transform;
        }

        private void OnTriggerEnter(Collider other)
        {
            if (!other.CompareTag(playerTag) || checkpointSystem == null) return;
            checkpointSystem.SetCheckpoint(respawnPoint);
        }
    }
}