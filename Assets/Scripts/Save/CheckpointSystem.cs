using UnityEngine;
using Supercell.Gameplay;

namespace Supercell.Save
{
    /// <summary>Local checkpoint and mission progress storage for the first vertical slice.</summary>
    public sealed class CheckpointSystem : MonoBehaviour
    {
        [SerializeField] private Transform player;
        [SerializeField] private MissionManager mission;
        [SerializeField] private string saveSlot = "slot_01";
        [SerializeField] private bool loadCheckpointOnStart = true;

        private string Prefix => "supercell." + saveSlot + ".";
        private bool checkpointReady;

        private void Awake()
        {
            if (player == null)
            {
                GameObject playerObject = GameObject.FindGameObjectWithTag("Player");
                if (playerObject != null) player = playerObject.transform;
            }
            if (mission == null) mission = FindObjectOfType<MissionManager>();
        }

        private void OnEnable()
        {
            if (mission != null) mission.ObjectiveChanged += HandleObjectiveChanged;
        }

        private void OnDisable()
        {
            if (mission != null) mission.ObjectiveChanged -= HandleObjectiveChanged;
        }

        private void Start()
        {
            if (loadCheckpointOnStart) LoadCheckpoint();
            checkpointReady = true;
        }

        private void HandleObjectiveChanged(MissionObjective objective, int completed, int total)
        {
            // Once a checkpoint exists, persist each newly completed objective so
            // progress is not lost if the app closes before another checkpoint.
            if (checkpointReady && PlayerPrefs.GetInt(Prefix + "has_checkpoint", 0) == 1)
                SaveCheckpoint();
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

    /// <summary>Save the assigned checkpoint when the player enters this trigger.</summary>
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