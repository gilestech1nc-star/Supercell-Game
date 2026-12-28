using System;
using System.Collections;
using UnityEngine;

namespace Supercell.Abilities
{
    /// <summary>
    /// Fictional autonomous signal sentinel used for a non-graphic energy encounter.
    /// It is disabled by resonance feedback rather than using realistic weapon combat.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class ResonanceSentinel : MonoBehaviour, IResonanceEncounterTarget
    {
        [SerializeField] private Renderer[] visualRenderers;
        [SerializeField] private Collider[] collidersToDisable;
        [SerializeField] private Light statusLight;
        [SerializeField, Min(1)] private int resonanceHitsRequired = 2;
        [SerializeField, Min(0.1f)] private float disableAnimationDuration = 0.55f;
        [SerializeField] private Color activeColour = new Color(0.12f, 0.72f, 1f);
        [SerializeField] private Color disabledColour = new Color(0.08f, 0.16f, 0.22f);

        public event Action<ResonanceSentinel> Disabled;
        public int ResonanceHits { get; private set; }
        public bool IsDisabled { get; private set; }

        private void Awake()
        {
            if (visualRenderers == null || visualRenderers.Length == 0)
                visualRenderers = GetComponentsInChildren<Renderer>();
            if (collidersToDisable == null || collidersToDisable.Length == 0)
                collidersToDisable = GetComponentsInChildren<Collider>();
            SetStatusColour(activeColour);
        }

        public void ReceiveResonance(Vector3 sourcePosition)
        {
            if (IsDisabled) return;
            ResonanceHits++;
            if (ResonanceHits >= resonanceHitsRequired)
                StartCoroutine(DisableSequence());
            else
                SetStatusColour(Color.Lerp(activeColour, Color.white, 0.35f));
        }

        private IEnumerator DisableSequence()
        {
            IsDisabled = true;
            float elapsed = 0f;
            Color start = activeColour;
            while (elapsed < disableAnimationDuration)
            {
                elapsed += Time.deltaTime;
                SetStatusColour(Color.Lerp(start, disabledColour,
                    Mathf.Clamp01(elapsed / disableAnimationDuration)));
                yield return null;
            }

            for (int i = 0; i < collidersToDisable.Length; i++)
                if (collidersToDisable[i] != null) collidersToDisable[i].enabled = false;
            Disabled?.Invoke(this);
        }

        private void SetStatusColour(Color colour)
        {
            if (statusLight != null) statusLight.color = colour;
            for (int i = 0; i < visualRenderers.Length; i++)
            {
                Renderer r = visualRenderers[i];
                if (r == null) continue;
                if (r.material.HasProperty("_EmissionColor"))
                {
                    r.material.EnableKeyword("_EMISSION");
                    r.material.SetColor("_EmissionColor", colour * 1.4f);
                }
            }
        }
    }
}
