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
        private const string ReducedShakeKey = "supercell_reduced_screen_shake";

        [Header("Screen Shake")]
        [SerializeField, Range(0f, 0.25f)] private float maximumShakeOffset = 0.08f;
        [SerializeField, Min(0.1f)] private float shakeFrequency = 22f;

        private float shakeRemaining;
        private float shakeDuration;
        private float shakeAmplitude;
        private bool reducedScreenShake;

        public float LookSensitivity => lookSensitivity;
        public bool ReducedScreenShake => reducedScreenShake;

        private void Awake()
        {
            lookSensitivity = Mathf.Clamp(PlayerPrefs.GetFloat(SensitivityKey, lookSensitivity), 0.02f, 0.5f);
            reducedScreenShake = PlayerPrefs.GetInt(ReducedShakeKey, 1) != 0;
        }

        public void SetLookSensitivity(float value)
        {
            lookSensitivity = Mathf.Clamp(value, 0.02f, 0.5f);
            PlayerPrefs.SetFloat(SensitivityKey, lookSensitivity);
            PlayerPrefs.Save();
        }

        public void SetReducedScreenShake(bool reduced)
        {
            reducedScreenShake = reduced;
            PlayerPrefs.SetInt(ReducedShakeKey, reduced ? 1 : 0);
            PlayerPrefs.Save();
            if (reduced) shakeRemaining = 0f;
        }

        /// <summary>Requests a brief camera impulse. Intensity is automatically limited for comfort.</summary>
        public void AddScreenShake(float amplitude, float duration)
        {
            if (reducedScreenShake || maximumShakeOffset <= 0f) return;
            float safeDuration = Mathf.Clamp(duration, 0.05f, 0.8f);
            float safeAmplitude = Mathf.Clamp(amplitude, 0f, maximumShakeOffset);
            if (safeAmplitude <= 0f) return;

            shakeDuration = Mathf.Max(shakeDuration, safeDuration);
            shakeRemaining = Mathf.Max(shakeRemaining, safeDuration);
            shakeAmplitude = Mathf.Max(shakeAmplitude, safeAmplitude);
        }

        private Vector3 GetScreenShakeOffset()
        {
            if (shakeRemaining <= 0f || shakeDuration <= 0f) return Vector3.zero;

            shakeRemaining = Mathf.Max(0f, shakeRemaining - Time.deltaTime);
            float envelope = Mathf.Clamp01(shakeRemaining / shakeDuration);
            float phase = Time.time * shakeFrequency;
            Vector3 noise = new Vector3(
                Mathf.PerlinNoise(phase, 0.17f) - 0.5f,
                Mathf.PerlinNoise(0.31f, phase) - 0.5f,
                0f) * 2f;

            if (shakeRemaining <= 0f)
            {
                shakeAmplitude = 0f;
                shakeDuration = 0f;
            }

            return noise * (shakeAmplitude * envelope);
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
            desiredPosition += rotation * GetScreenShakeOffset();\n            transform.position = Vector3.Lerp(transform.position, desiredPosition, blend);
            transform.rotation = Quaternion.Slerp(transform.rotation, rotation, blend);
        }

        public void SetTarget(Transform newTarget) => target = newTarget;
    }
}