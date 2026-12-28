using UnityEngine;
using UnityEngine.UI;
using Supercell.Abilities;

namespace Supercell.UI
{
    /// <summary>Displays Supercell pulse charge and readiness on the gameplay HUD.</summary>
    public sealed class AbilityChargeHUD : MonoBehaviour
    {
        [SerializeField] private SupercellPulse pulse;
        [SerializeField] private Slider chargeSlider;
        [SerializeField] private Text chargeText;
        [SerializeField] private Text stateText;

        private void OnEnable()
        {
            if (pulse == null) pulse = FindObjectOfType<SupercellPulse>();
            if (pulse == null) return;
            pulse.ChargeChanged += Refresh;
            Refresh(pulse.CurrentCharge, pulse.MaximumCharge);
        }

        private void OnDisable()
        {
            if (pulse != null) pulse.ChargeChanged -= Refresh;
        }

        private void Update()
        {
            if (pulse == null || stateText == null) return;
            stateText.text = pulse.IsReady ? "READY" : "RECHARGING";
        }

        private void Refresh(float current, float maximum)
        {
            if (chargeSlider != null)
            {
                chargeSlider.minValue = 0f;
                chargeSlider.maxValue = Mathf.Max(1f, maximum);
                chargeSlider.SetValueWithoutNotify(current);
            }
            if (chargeText != null) chargeText.text = Mathf.RoundToInt(current) + "%";
        }
    }
}