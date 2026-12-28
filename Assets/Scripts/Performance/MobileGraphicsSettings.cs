using UnityEngine;

namespace Supercell.Performance
{
    /// <summary>Runtime quality selector for Android; shares the saved quality-level key with GameMenuController.</summary>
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

        private const string QualityPreferenceKey = "supercell_quality";
        public Preset CurrentPreset { get; private set; } = Preset.Balanced;

        private void Awake()
        {
            int fallback = balancedQualityIndex;
            if (QualitySettings.names != null && QualitySettings.names.Length > 0)
                fallback = Mathf.Clamp(balancedQualityIndex, 0, QualitySettings.names.Length - 1);
            int savedQualityIndex = PlayerPrefs.GetInt(QualityPreferenceKey, fallback);
            ApplyQualityIndex(savedQualityIndex, false);
        }

        public void ApplyPreset(Preset preset) => ApplyPreset(preset, true);

        private void ApplyPreset(Preset preset, bool save)
        {
            int requestedIndex = preset switch
            {
                Preset.Low => lowQualityIndex,
                Preset.High => highQualityIndex,
                _ => balancedQualityIndex
            };

            if (!ApplyQualityIndex(requestedIndex, save)) return;
            CurrentPreset = preset;
            ConfigureFrameRate(preset);
        }

        private bool ApplyQualityIndex(int requestedIndex, bool save)
        {
            if (QualitySettings.names == null || QualitySettings.names.Length == 0)
            {
                Debug.LogWarning("No Unity quality levels are configured.", this);
                return false;
            }

            int safeIndex = Mathf.Clamp(requestedIndex, 0, QualitySettings.names.Length - 1);
            QualitySettings.SetQualityLevel(safeIndex, true);
            CurrentPreset = safeIndex == lowQualityIndex ? Preset.Low :
                safeIndex == highQualityIndex ? Preset.High : Preset.Balanced;

            if (save)
            {
                PlayerPrefs.SetInt(QualityPreferenceKey, safeIndex);
                PlayerPrefs.Save();
            }

            ConfigureFrameRate(CurrentPreset);
            return true;
        }

        private void ConfigureFrameRate(Preset preset)
        {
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