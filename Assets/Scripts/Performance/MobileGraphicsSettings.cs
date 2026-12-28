using UnityEngine;

namespace Supercell.Performance
{
    /// <summary>
    /// Runtime quality selector for Android. Configure quality indices to match
    /// the project's Quality Settings after the Unity project is created.
    /// </summary>
    public sealed class MobileGraphicsSettings : MonoBehaviour
    {
        public enum Preset { Low, Balanced, High }

        [Header("Quality level indices — configure in Unity")]
        [SerializeField, Min(0)] private int lowQualityIndex = 0;
        [SerializeField, Min(0)] private int balancedQualityIndex = 1;
        [SerializeField, Min(0)] private int highQualityIndex = 2;

        [Header("Frame rate")]
        [SerializeField] private int mobileTargetFrameRate = 30;
        [SerializeField] private bool allowHighFrameRateOnPowerfulDevices;
        [SerializeField] private int highFrameRateTarget = 60;

        public Preset CurrentPreset { get; private set; } = Preset.Balanced;

        private void Awake()
        {
            Application.targetFrameRate = Mathf.Clamp(mobileTargetFrameRate, 24, 60);
            ApplyPreset(CurrentPreset);
        }

        public void ApplyPreset(Preset preset)
        {
            int requestedIndex = preset switch
            {
                Preset.Low => lowQualityIndex,
                Preset.High => highQualityIndex,
                _ => balancedQualityIndex
            };

            if (QualitySettings.names == null || QualitySettings.names.Length == 0)
            {
                Debug.LogWarning("No Unity quality levels are configured.", this);
                return;
            }

            int safeIndex = Mathf.Clamp(requestedIndex, 0, QualitySettings.names.Length - 1);
            QualitySettings.SetQualityLevel(safeIndex, true);
            CurrentPreset = preset;

            int target = mobileTargetFrameRate;
            if (allowHighFrameRateOnPowerfulDevices && preset == Preset.High)
                target = highFrameRateTarget;

            Application.targetFrameRate = Mathf.Clamp(target, 24, 120);
        }

        public void SetLow() => ApplyPreset(Preset.Low);
        public void SetBalanced() => ApplyPreset(Preset.Balanced);
        public void SetHigh() => ApplyPreset(Preset.High);
    }
}