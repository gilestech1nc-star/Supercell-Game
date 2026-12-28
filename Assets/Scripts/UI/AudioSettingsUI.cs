using UnityEngine;
using UnityEngine.UI;

namespace Supercell.UI
{
    /// <summary>
    /// Connects optional settings sliders to the persistent audio manager.
    /// Attach to the settings panel and assign the three channel sliders.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class AudioSettingsUI : MonoBehaviour
    {
        private const string MusicKey = "supercell_music_volume";
        private const string SfxKey = "supercell_sfx_volume";
        private const string AmbienceKey = "supercell_ambience_volume";

        [Header("Optional channel sliders")]
        [SerializeField] private Slider musicSlider;
        [SerializeField] private Slider effectsSlider;
        [SerializeField] private Slider ambienceSlider;

        [Header("Fallback defaults")]
        [SerializeField, Range(0f, 1f)] private float defaultMusic = 0.65f;
        [SerializeField, Range(0f, 1f)] private float defaultEffects = 0.85f;
        [SerializeField, Range(0f, 1f)] private float defaultAmbience = 0.45f;

        private Supercell.Audio.GameAudioManager audioManager;

        private void OnEnable()
        {
            audioManager = Supercell.Audio.GameAudioManager.Instance;
            BindSlider(musicSlider, MusicKey, defaultMusic, SetMusic);
            BindSlider(effectsSlider, SfxKey, defaultEffects, SetEffects);
            BindSlider(ambienceSlider, AmbienceKey, defaultAmbience, SetAmbience);
        }

        private void OnDisable()
        {
            UnbindSlider(musicSlider, SetMusic);
            UnbindSlider(effectsSlider, SetEffects);
            UnbindSlider(ambienceSlider, SetAmbience);
        }

        private void BindSlider(Slider slider, string key, float fallback, UnityEngine.Events.UnityAction<float> callback)
        {
            if (slider == null) return;
            slider.minValue = 0f;
            slider.maxValue = 1f;
            float saved = Mathf.Clamp01(PlayerPrefs.GetFloat(key, fallback));
            slider.SetValueWithoutNotify(saved);
            slider.onValueChanged.RemoveListener(callback);
            slider.onValueChanged.AddListener(callback);
            callback(saved);
        }

        private static void UnbindSlider(Slider slider, UnityEngine.Events.UnityAction<float> callback)
        {
            if (slider != null) slider.onValueChanged.RemoveListener(callback);
        }

        public void SetMusic(float value)
        {
            if (audioManager == null) audioManager = Supercell.Audio.GameAudioManager.Instance;
            if (audioManager != null) audioManager.SetMusicVolume(value);
            else SaveFallback(MusicKey, value);
        }

        public void SetEffects(float value)
        {
            if (audioManager == null) audioManager = Supercell.Audio.GameAudioManager.Instance;
            if (audioManager != null) audioManager.SetSfxVolume(value);
            else SaveFallback(SfxKey, value);
        }

        public void SetAmbience(float value)
        {
            if (audioManager == null) audioManager = Supercell.Audio.GameAudioManager.Instance;
            if (audioManager != null) audioManager.SetAmbienceVolume(value);
            else SaveFallback(AmbienceKey, value);
        }

        private static void SaveFallback(string key, float value)
        {
            PlayerPrefs.SetFloat(key, Mathf.Clamp01(value));
            PlayerPrefs.Save();
        }
    }
}