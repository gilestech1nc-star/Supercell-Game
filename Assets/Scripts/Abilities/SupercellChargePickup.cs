using UnityEngine;

namespace Supercell.Abilities
{
    /// <summary>Restores pulse charge when the player passes through a discovered energy cache.</summary>
    [RequireComponent(typeof(Collider))]
    public sealed class SupercellChargePickup : MonoBehaviour
    {
        [SerializeField, Min(1f)] private float chargeAmount = 25f;
        [SerializeField] private string playerTag = "Player";
        [SerializeField] private bool hideWhenChargeIsFull = false;

        private bool collected;

        private void Reset()
        {
            Collider trigger = GetComponent<Collider>();
            trigger.isTrigger = true;
        }

        private void OnTriggerEnter(Collider other)
        {
            if (collected || !other.CompareTag(playerTag)) return;

            SupercellPulse pulse = other.GetComponentInParent<SupercellPulse>();
            if (pulse == null || pulse.CurrentCharge >= pulse.MaximumCharge) return;

            float before = pulse.CurrentCharge;
            pulse.RestoreCharge(chargeAmount);
            if (pulse.CurrentCharge <= before) return;

            collected = true;
            gameObject.SetActive(false);
        }

        private void OnValidate()
        {
            chargeAmount = Mathf.Max(1f, chargeAmount);
            Collider trigger = GetComponent<Collider>();
            if (trigger != null) trigger.isTrigger = true;
        }
    }
}
