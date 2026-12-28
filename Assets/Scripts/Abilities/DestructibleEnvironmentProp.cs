using UnityEngine;

namespace Supercell.Abilities
{
    /// <summary>
    /// A small environmental puzzle prop that changes to a damaged visual state
    /// after a configurable number of non-combat Supercell pulse interactions.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class DestructibleEnvironmentProp : MonoBehaviour, ISupercellReactive
    {
        [SerializeField] private Renderer intactRenderer;
        [SerializeField] private GameObject damagedVisual;
        [SerializeField] private Collider blockingCollider;
        [SerializeField, Min(1)] private int pulsesRequired = 2;
        [SerializeField] private bool oneTimeBreak = true;

        private int pulseCount;
        private bool broken;

        public int PulseCount => pulseCount;
        public bool IsBroken => broken;

        private void Awake()
        {
            if (intactRenderer == null) intactRenderer = GetComponent<Renderer>();
            if (blockingCollider == null) blockingCollider = GetComponent<Collider>();
            if (damagedVisual != null) damagedVisual.SetActive(false);
        }

        public void OnSupercellPulse(Vector3 origin)
        {
            if (oneTimeBreak && broken) return;

            pulseCount++;
            if (pulseCount >= pulsesRequired)
                BreakProp();
        }

        private void BreakProp()
        {
            if (broken) return;
            broken = true;

            if (intactRenderer != null) intactRenderer.enabled = false;
            if (damagedVisual != null) damagedVisual.SetActive(true);
            if (blockingCollider != null) blockingCollider.enabled = false;
        }

        private void OnValidate()
        {
            pulsesRequired = Mathf.Max(1, pulsesRequired);
        }
    }
}
