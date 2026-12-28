using System.Collections;
using UnityEngine;

namespace Supercell.Abilities
{
    /// <summary>
    /// Gives a world prop a stylised energy-resonance response when reached by the Supercell pulse.
    /// Uses a MaterialPropertyBlock so shared materials are not duplicated at runtime.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class SupercellPulseReactiveProp : MonoBehaviour, ISupercellReactive
    {
        [SerializeField] private Renderer targetRenderer;
        [SerializeField, Min(0.05f)] private float responseDuration = 1.1f;
        [SerializeField, Min(0f)] private float emissionStrength = 2.4f;
        [SerializeField, Min(0f)] private float scalePulse = 0.12f;
        [SerializeField] private Color resonanceColor = new Color(0.08f, 0.8f, 1f, 1f);

        private MaterialPropertyBlock block;
        private Vector3 baseScale;
        private Coroutine responseRoutine;
        private static readonly int EmissionColor = Shader.PropertyToID("_EmissionColor");
        private static readonly int BaseColor = Shader.PropertyToID("_BaseColor");
        private static readonly int LegacyColor = Shader.PropertyToID("_Color");

        private void Awake()
        {
            if (targetRenderer == null) targetRenderer = GetComponentInChildren<Renderer>();
            block = new MaterialPropertyBlock();
            baseScale = transform.localScale;
        }

        public void OnSupercellPulse(Vector3 origin)
        {
            if (targetRenderer == null) return;
            if (responseRoutine != null) StopCoroutine(responseRoutine);
            responseRoutine = StartCoroutine(ResonanceRoutine());
        }

        private IEnumerator ResonanceRoutine()
        {
            float elapsed = 0f;
            while (elapsed < responseDuration)
            {
                elapsed += Time.deltaTime;
                float t = Mathf.Clamp01(elapsed / responseDuration);
                float envelope = Mathf.Sin(t * Mathf.PI);
                float glow = envelope * emissionStrength;
                float scale = 1f + envelope * scalePulse;

                transform.localScale = baseScale * scale;
                targetRenderer.GetPropertyBlock(block);
                block.SetColor(EmissionColor, resonanceColor * glow);
                block.SetColor(BaseColor, Color.Lerp(Color.white, resonanceColor, envelope * 0.35f));
                block.SetColor(LegacyColor, Color.Lerp(Color.white, resonanceColor, envelope * 0.35f));
                targetRenderer.SetPropertyBlock(block);
                yield return null;
            }

            transform.localScale = baseScale;
            targetRenderer.GetPropertyBlock(block);
            block.SetColor(EmissionColor, Color.black);
            targetRenderer.SetPropertyBlock(block);
            responseRoutine = null;
        }

        private void OnDisable()
        {
            if (responseRoutine != null) StopCoroutine(responseRoutine);
            responseRoutine = null;
            transform.localScale = baseScale;
            if (targetRenderer != null && block != null)
            {
                targetRenderer.GetPropertyBlock(block);
                block.SetColor(EmissionColor, Color.black);
                targetRenderer.SetPropertyBlock(block);
            }
        }

        private void OnValidate()
        {
            responseDuration = Mathf.Max(0.05f, responseDuration);
            emissionStrength = Mathf.Max(0f, emissionStrength);
            scalePulse = Mathf.Max(0f, scalePulse);
        }
    }
}
