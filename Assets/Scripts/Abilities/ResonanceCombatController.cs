using System;
using System.Collections.Generic;
using UnityEngine;
using GilesTech.Supercell.Input;

namespace Supercell.Abilities
{
    /// <summary>
    /// Fictional, non-weapon resonance abilities for scripted sci-fi encounters.
    /// This is game-only energy interaction, not a real-world fighting system.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class ResonanceCombatController : MonoBehaviour
    {
        [Header("References")]
        [SerializeField] private CharacterController characterController;
        [SerializeField] private Animator animator;
        [SerializeField] private Transform abilityOrigin;
        [SerializeField] private GameObject shieldVisual;

        [Header("Resonance Burst")]
        [SerializeField, Min(0.5f)] private float burstRadius = 4.5f;
        [SerializeField, Min(0f)] private float burstCooldown = 1.8f;
        [SerializeField, Min(1f)] private float burstChargeCost = 20f;
        [SerializeField] private LayerMask targetLayers = ~0;

        [Header("Energy Shield")]
        [SerializeField, Min(0.1f)] private float shieldDuration = 1.4f;
        [SerializeField, Min(0f)] private float shieldCooldown = 5f;

        [Header("Phase Dash")]
        [SerializeField, Min(0.1f)] private float dashDistance = 3.2f;
        [SerializeField, Min(0.05f)] private float dashDuration = 0.18f;
        [SerializeField, Min(0f)] private float dashCooldown = 2.2f;

        public event Action<float> ShieldChanged;
        public event Action<float> ChargeChanged;
        public event Action<string> AbilityFeedback;

        private float charge = 100f;
        private float shieldUntil;
        private float nextBurst;
        private float nextShield;
        private float nextDash;
        private float dashUntil;
        private Vector3 dashDirection;
        private float dashSpeed;
        private int burstHash;
        private int shieldHash;
        private int dashHash;

        public float Charge => charge;
        public bool ShieldActive => Time.time < shieldUntil;
        public bool IsDashing => Time.time < dashUntil;
        /// <summary>Horizontal dash velocity consumed by the single player movement controller.</summary>
        public Vector3 DashVelocity => IsDashing ? dashDirection * dashSpeed : Vector3.zero;

        private void Awake()
        {
            if (characterController == null) characterController = GetComponent<CharacterController>();
            if (animator == null) animator = GetComponentInChildren<Animator>();
            if (abilityOrigin == null) abilityOrigin = transform;
            burstHash = Animator.StringToHash("ResonanceBurst");
            shieldHash = Animator.StringToHash("EnergyShield");
            dashHash = Animator.StringToHash("PhaseDash");
        }

        private void Update()
        {
            if (MobileInputState.ConsumeAbility())
            {
                // The player's primary PULSE action is the signature environmental
                // scan. Resonance Burst remains a separate encounter ability and
                // can be triggered by an authored event or a future dedicated control.
                SupercellPulse pulse = GetComponent<SupercellPulse>();
                if (pulse != null) pulse.TryPulse();
                else TryResonanceBurst();
            }

            if (MobileInputState.ConsumeShield()) TryShield();
            if (MobileInputState.ConsumeDash()) TryPhaseDash();
            if (shieldVisual != null && shieldVisual.activeSelf != ShieldActive)
                shieldVisual.SetActive(ShieldActive);

        }

        public bool TryResonanceBurst()
        {
            if (Time.time < nextBurst || charge < burstChargeCost) return false;
            charge = Mathf.Max(0f, charge - burstChargeCost);
            nextBurst = Time.time + burstCooldown;
            if (animator != null) animator.SetTrigger(burstHash);

            Vector3 origin = abilityOrigin.position + transform.forward * 0.8f;
            Collider[] hits = Physics.OverlapSphere(origin, burstRadius, targetLayers, QueryTriggerInteraction.Collide);
            HashSet<MonoBehaviour> notified = new HashSet<MonoBehaviour>();
            for (int i = 0; i < hits.Length; i++)
            {
                MonoBehaviour[] behaviours = hits[i].GetComponentsInParent<MonoBehaviour>();
                for (int j = 0; j < behaviours.Length; j++)
                {
                    MonoBehaviour behaviour = behaviours[j];
                    IResonanceEncounterTarget target = behaviour as IResonanceEncounterTarget;
                    if (target != null && notified.Add(behaviour))
                        target.ReceiveResonance(transform.position);
                }
            }

            ChargeChanged?.Invoke(charge);
            AbilityFeedback?.Invoke("RESONANCE BURST");
            return true;
        }

        public bool TryShield()
        {
            if (Time.time < nextShield) return false;
            shieldUntil = Time.time + shieldDuration;
            nextShield = Time.time + shieldCooldown;
            if (animator != null) animator.SetTrigger(shieldHash);
            if (shieldVisual != null) shieldVisual.SetActive(true);
            ShieldChanged?.Invoke(shieldDuration);
            AbilityFeedback?.Invoke("ENERGY SHIELD");
            return true;
        }

        public bool TryPhaseDash()
        {
            if (Time.time < nextDash || characterController == null) return false;
            Vector3 input = new Vector3(MobileInputState.Move.x, 0f, MobileInputState.Move.y);
            dashDirection = input.sqrMagnitude > 0.04f
                ? (transform.right * input.x + transform.forward * input.z).normalized
                : transform.forward;
            dashUntil = Time.time + dashDuration;
            nextDash = Time.time + dashCooldown;
            dashSpeed = dashDistance / dashDuration;
            if (animator != null) animator.SetTrigger(dashHash);
            AbilityFeedback?.Invoke("PHASE DASH");
            return true;
        }

        public void RestoreCharge(float amount)
        {
            if (amount <= 0f) return;
            charge = Mathf.Clamp(charge + amount, 0f, 100f);
            ChargeChanged?.Invoke(charge);
        }

        private void OnDrawGizmosSelected()
        {
            Transform origin = abilityOrigin != null ? abilityOrigin : transform;
            Gizmos.color = new Color(0.1f, 0.8f, 1f, 0.25f);
            Gizmos.DrawWireSphere(origin.position + transform.forward * 0.8f, burstRadius);
        }
    }

    public interface IResonanceEncounterTarget
    {
        void ReceiveResonance(Vector3 sourcePosition);
    }
}
