using UnityEngine;

namespace Supercell.Abilities
{
    /// <summary>Plays a configured particle effect when the Supercell pulse fires.</summary>
    public sealed class SupercellPulseVFX : MonoBehaviour
    {
        [SerializeField] private SupercellPulse pulse;
        [SerializeField] private ParticleSystem pulseEffect;
        [SerializeField] private Transform effectOrigin;

        private void OnEnable()
        {
            if (pulse == null) pulse = GetComponent<SupercellPulse>();
            if (pulse != null) pulse.PulseFired += PlayEffect;
        }

        private void OnDisable()
        {
            if (pulse != null) pulse.PulseFired -= PlayEffect;
        }

        private void PlayEffect(Vector3 origin, float radius)
        {
            if (pulseEffect == null) return;
            Transform source = effectOrigin != null ? effectOrigin : transform;
            pulseEffect.transform.position = source.position;
            pulseEffect.transform.localScale = Vector3.one * Mathf.Max(0.1f, radius / 7f);
            pulseEffect.Play(true);
        }
    }
}