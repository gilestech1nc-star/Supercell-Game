using UnityEngine;
using GilesTech.Supercell.Input;

namespace GilesTech.Supercell.Player
{
    /// <summary>Collision-aware third-person follow camera with touch-driven orbit.</summary>
    public sealed class ThirdPersonCameraRig : MonoBehaviour
    {
        [SerializeField] private Transform target;
        [SerializeField] private Vector3 targetOffset = new Vector3(0f, 1.55f, 0f);
        [SerializeField, Min(0.5f)] private float distance = 4.2f;
        [SerializeField, Min(0.1f)] private float followSharpness = 12f;
        [SerializeField, Range(-20f, 80f)] private float pitch = 12f;
        [SerializeField] private float yaw;
        [SerializeField] private float lookSensitivity = 0.12f;
        [SerializeField, Min(0.1f)] private float minDistance = 0.7f;
        [SerializeField] private LayerMask collisionMask = ~0;

        private const string SensitivityKey = "supercell_camera_sensitivity";

        public float LookSensitivity => lookSensitivity;

        private void Awake()
        {
            lookSensitivity = Mathf.Clamp(PlayerPrefs.GetFloat(SensitivityKey, lookSensitivity), 0.02f, 0.5f);
        }

        public void SetLookSensitivity(float value)
        {
            lookSensitivity = Mathf.Clamp(value, 0.02f, 0.5f);
            PlayerPrefs.SetFloat(SensitivityKey, lookSensitivity);
            PlayerPrefs.Save();
        }

        private void LateUpdate()
        {
            if (target == null)
            {
                MobileInputState.ConsumeLookDelta();
                return;
            }

            Vector2 look = MobileInputState.ConsumeLookDelta();
            yaw += look.x * lookSensitivity;
            pitch = Mathf.Clamp(pitch - look.y * lookSensitivity, -10f, 65f);

            Quaternion rotation = Quaternion.Euler(pitch, yaw, 0f);
            Vector3 pivot = target.position + targetOffset;
            Vector3 desiredPosition = pivot - rotation * Vector3.forward * distance;
            Vector3 castDirection = desiredPosition - pivot;

            if (Physics.SphereCast(pivot, 0.22f, castDirection.normalized,
                    out RaycastHit hit, distance, collisionMask, QueryTriggerInteraction.Ignore))
            {
                float safeDistance = Mathf.Max(minDistance, hit.distance - 0.12f);
                desiredPosition = pivot - rotation * Vector3.forward * safeDistance;
            }

            float blend = 1f - Mathf.Exp(-followSharpness * Time.deltaTime);
            transform.position = Vector3.Lerp(transform.position, desiredPosition, blend);
            transform.rotation = Quaternion.Slerp(transform.rotation, rotation, blend);
        }

        public void SetTarget(Transform newTarget) => target = newTarget;
    }
}