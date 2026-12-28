using UnityEngine;

namespace Supercell.Abilities
{
    /// <summary>
    /// Reveals a short, authored memory fragment when the Supercell pulse reaches it.
    /// This is a narrative/environmental discovery, not a combat target.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class ResonanceMemoryEcho : MonoBehaviour, ISupercellReactive
    {
        [SerializeField] private GameObject visualRoot;
        [SerializeField] private AudioSource revealAudio;
        [SerializeField, Min(0.1f)] private float revealDuration = 0.65f;
        [SerializeField, Min(0f)] private float floatAmplitude = 0.08f;
        [SerializeField, Min(0f)] private float floatFrequency = 1.2f;
        [SerializeField, Min(0f)] private float rotationSpeed = 22f;
        [SerializeField] private bool revealOnlyOnce = true;

        private bool revealed;
        private float revealStartedAt;
        private Vector3 baseLocalPosition;

        public bool IsRevealed => revealed;

        private void Awake()
        {
            if (visualRoot != null)
            {
                baseLocalPosition = visualRoot.transform.localPosition;
                visualRoot.transform.localScale = Vector3.zero;
                visualRoot.SetActive(false);
            }
        }

        private void Update()
        {
            if (!revealed || visualRoot == null)
                return;

            float elapsed = Mathf.Max(0f, Time.time - revealStartedAt);
            float progress = Mathf.Clamp01(elapsed / Mathf.Max(0.1f, revealDuration));
            float eased = Mathf.SmoothStep(0f, 1f, progress);

            visualRoot.transform.localScale = Vector3.one * eased;
            visualRoot.transform.localPosition = baseLocalPosition +
                Vector3.up * (Mathf.Sin(Time.time * floatFrequency) * floatAmplitude);
            visualRoot.transform.Rotate(Vector3.up, rotationSpeed * Time.deltaTime, Space.Self);
        }

        public void OnSupercellPulse(Vector3 origin)
        {
            if (revealOnlyOnce && revealed)
                return;

            revealed = true;
            revealStartedAt = Time.time;
            if (visualRoot != null)
            {
                visualRoot.SetActive(true);
                visualRoot.transform.localScale = Vector3.zero;
                visualRoot.transform.localPosition = baseLocalPosition;
            }

            if (revealAudio != null)
                revealAudio.Play();
        }
    }
}