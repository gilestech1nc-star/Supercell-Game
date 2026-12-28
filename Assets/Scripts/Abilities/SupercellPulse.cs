using System;
using System.Collections.Generic;
using UnityEngine;

namespace Supercell.Abilities
{
    public interface ISupercellReactive
    {
        void OnSupercellPulse(Vector3 origin);
    }

    /// <summary>Non-combat energy scan that reveals nearby environmental clues.</summary>
    public sealed class SupercellPulse : MonoBehaviour
    {
        [SerializeField, Min(0.5f)] private float radius = 7f;
        [SerializeField, Min(0f)] private float cooldown = 4f;
        [SerializeField, Range(1f, 100f)] private float maximumCharge = 100f;
        [SerializeField, Range(1f, 100f)] private float chargeCost = 25f;
        [SerializeField] private LayerMask receiverLayers = ~0;
        [SerializeField] private Animator animator;
        [SerializeField] private string pulseTrigger = "Pulse";

        public event Action<float, float> ChargeChanged;
        public event Action<Vector3, float> PulseFired;

        private float currentCharge;
        private float nextUseTime;
        private int pulseHash;

        public float CurrentCharge => currentCharge;
        public float MaximumCharge => maximumCharge;
        public bool IsReady => currentCharge >= chargeCost && Time.time >= nextUseTime;

        private void Awake()
        {
            currentCharge = maximumCharge;
            if (animator == null) animator = GetComponentInChildren<Animator>();
            pulseHash = Animator.StringToHash(pulseTrigger);
        }

        // The shared mobile ability input is routed by ResonanceCombatController.
        // Keeping input ownership in one component prevents two systems consuming
        // the same one-frame button press in an order-dependent race.

        public bool TryPulse()
        {
            if (!IsReady) return false;

            currentCharge = Mathf.Max(0f, currentCharge - chargeCost);
            nextUseTime = Time.time + cooldown;
            if (animator != null) animator.SetTrigger(pulseHash);

            Collider[] hits = Physics.OverlapSphere(transform.position, radius, receiverLayers,
                QueryTriggerInteraction.Collide);
            HashSet<MonoBehaviour> notified = new HashSet<MonoBehaviour>();
            for (int i = 0; i < hits.Length; i++)
            {
                MonoBehaviour[] behaviours = hits[i].GetComponentsInParent<MonoBehaviour>();
                for (int j = 0; j < behaviours.Length; j++)
                {
                    MonoBehaviour behaviour = behaviours[j];
                    ISupercellReactive receiver = behaviour as ISupercellReactive;
                    if (receiver != null && notified.Add(behaviour))
                        receiver.OnSupercellPulse(transform.position);
                }
            }

            ChargeChanged?.Invoke(currentCharge, maximumCharge);
            PulseFired?.Invoke(transform.position, radius);
            return true;
        }

        public void RestoreCharge(float amount)
        {
            if (amount <= 0f) return;
            currentCharge = Mathf.Min(maximumCharge, currentCharge + amount);
            ChargeChanged?.Invoke(currentCharge, maximumCharge);
        }

        private void OnValidate()
        {
            maximumCharge = Mathf.Max(1f, maximumCharge);
            chargeCost = Mathf.Clamp(chargeCost, 1f, maximumCharge);
            radius = Mathf.Max(0.5f, radius);
        }
    }
}