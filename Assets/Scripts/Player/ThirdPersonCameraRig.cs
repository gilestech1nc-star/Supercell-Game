using UnityEngine;

namespace GilesTech.Supercell.Player
{
    /// <summary>Simple collision-aware follow camera. Assign a head/chest target on the player.</summary>
    public sealed class ThirdPersonCameraRig : MonoBehaviour
    {
        [SerializeField] private Transform target;
        [SerializeField] private Vector3 targetOffset = new Vector3(0f, 1.55f, 0f);
        [SerializeField, Min(0.5f)] private float distance = 4.2f;
        [SerializeField, Min(0.1f)] private float followSharpness = 12f;
        [SerializeField, Range(-20f, 80f)] private float pitch = 12f;
        [SerializeField] private float yaw;
        [SerializeField] private float lookSensitivity = 150f;
        [SerializeField] private float minDistance = 0.7f;
        [SerializeField] private LayerMask collisionMask = ~0;

        private void LateUpdate()
        {
            if (target == null) return;

            Vector2 look = GilesTech.Supercell.Input.MobileInputState.Look;
            yaw += look.x * lookSensitivity * Time.deltaTime;
            pitch = Mathf.Clamp(pitch - look.y * lookSensitivity * Time.deltaTime, -10f, 65f);

            Quaternion rotation = Quaternion.Euler(pitch, yaw, 0f);
            Vector3 pivot = target.position + targetOffset;
            Vector3 desiredPosition = pivot - rotation * Vector3.forward * distance;

            if (Physics.SphereCast(pivot, 0.22f, desiredPosition - pivot,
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