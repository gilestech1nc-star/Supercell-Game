using System.Collections;
using UnityEngine;

namespace Supercell.World
{
    public enum CalderWeather
    {
        Clear,
        Overcast,
        LightRain
    }

    /// <summary>Inspector-authored, lightweight atmosphere presets for Calder locations.</summary>
    public sealed class WorldAtmosphereController : MonoBehaviour
    {
        [System.Serializable]
        private struct WeatherPreset
        {
            public CalderWeather weather;
            public Color ambientLight;
            [Range(0f, 2f)] public float ambientIntensity;
            public Color fogColor;
            [Range(0f, 0.08f)] public float fogDensity;
            [Range(0f, 2f)] public float sunIntensity;
            public bool enableRain;
        }

        [SerializeField] private WeatherPreset[] presets;
        [SerializeField] private Light sun;
        [SerializeField] private ParticleSystem rainParticles;
        [SerializeField, Min(0f)] private float transitionDuration = 3f;

        private Coroutine transition;

        public CalderWeather CurrentWeather { get; private set; }

        private void Start()
        {
            if (presets != null && presets.Length > 0)
                ApplyWeather(presets[0].weather, true);
        }

        public bool ApplyWeather(CalderWeather weather, bool instant = false)
        {
            if (presets == null) return false;

            for (int i = 0; i < presets.Length; i++)
            {
                if (presets[i].weather != weather) continue;

                CurrentWeather = weather;
                if (transition != null) StopCoroutine(transition);
                transition = StartCoroutine(TransitionTo(presets[i], instant));
                return true;
            }

            Debug.LogWarning("No atmosphere preset configured for " + weather + ".", this);
            return false;
        }

        private IEnumerator TransitionTo(WeatherPreset preset, bool instant)
        {
            Color startAmbient = RenderSettings.ambientLight;
            float startAmbientIntensity = RenderSettings.ambientIntensity;
            Color startFog = RenderSettings.fogColor;
            float startFogDensity = RenderSettings.fogDensity;
            float startSun = sun != null ? sun.intensity : 0f;

            if (preset.fogDensity > 0f) RenderSettings.fog = true;

            float elapsed = 0f;
            while (instant || elapsed < transitionDuration)
            {
                float t = instant || transitionDuration <= 0f ? 1f : Mathf.Clamp01(elapsed / transitionDuration);
                RenderSettings.ambientLight = Color.Lerp(startAmbient, preset.ambientLight, t);
                RenderSettings.ambientIntensity = Mathf.Lerp(startAmbientIntensity, preset.ambientIntensity, t);
                RenderSettings.fogColor = Color.Lerp(startFog, preset.fogColor, t);
                RenderSettings.fogDensity = Mathf.Lerp(startFogDensity, preset.fogDensity, t);
                if (sun != null) sun.intensity = Mathf.Lerp(startSun, preset.sunIntensity, t);

                if (t >= 1f) break;
                elapsed += Time.deltaTime;
                yield return null;
            }

            RenderSettings.ambientLight = preset.ambientLight;
            RenderSettings.ambientIntensity = preset.ambientIntensity;
            RenderSettings.fogColor = preset.fogColor;
            RenderSettings.fogDensity = preset.fogDensity;
            RenderSettings.fog = preset.fogDensity > 0f;
            if (sun != null) sun.intensity = preset.sunIntensity;

            if (rainParticles != null)
            {
                if (preset.enableRain && !rainParticles.isPlaying) rainParticles.Play();
                else if (!preset.enableRain && rainParticles.isPlaying) rainParticles.Stop(true, ParticleSystemStopBehavior.StopEmitting);
            }

            transition = null;
        }
    }
}
