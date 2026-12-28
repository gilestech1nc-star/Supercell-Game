using UnityEngine;

namespace Supercell.Audio
{
    /// <summary>
    /// Lightweight offline audio routing for music, ambience and one-shot SFX.
    /// Place one instance in the bootstrap scene and assign clips in the Inspector.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class GameAudioManager : MonoBehaviour
    {
        private const string MusicVolumeKey = "supercell_music_volume";
        private const string SfxVolumeKey = "supercell_sfx_volume";
        private const string AmbienceVolumeKey = "supercell_ambience_volume";

        [Header("Audio Sources")]
        [SerializeField] private AudioSource musicSource;
        [SerializeField] private AudioSource ambienceSource;
        [SerializeField] private AudioSource sfxSource;

        [Header("Startup")]
        [SerializeField] private AudioClip startupMusic;
        [SerializeField] private AudioClip startupAmbience;
        [SerializeField, Range(0f, 1f)] private float defaultMusicVolume = 0.65f;
        [SerializeField, Range(0f, 1f)] private float defaultSfxVolume = 0.85f;
        [SerializeField, Range(0f, 1f)] private float defaultAmbienceVolume = 0.45f;

        private static GameAudioManager instance;

        public static GameAudioManager Instance => instance;

        public float MusicVolume => musicSource != null ? musicSource.volume : 0f;
        public float SfxVolume => sfxSource != null ? sfxSource.volume : 0f;
        public float AmbienceVolume => ambienceSource != null ? ambienceSource.volume : 0f;

        private void Awake()
        {
            if (instance != null && instance != this)
            {
                Destroy(gameObject);
                return;
            }

            instance = this;
            // Unity only preserves root GameObjects across scene loads.
            if (transform.parent != null) transform.SetParent(null, true);
            DontDestroyOnLoad(gameObject);

            EnsureSources();
            SetMusicVolume(PlayerPrefs.GetFloat(MusicVolumeKey, defaultMusicVolume), false);
            SetSfxVolume(PlayerPrefs.GetFloat(SfxVolumeKey, defaultSfxVolume), false);
            SetAmbienceVolume(PlayerPrefs.GetFloat(AmbienceVolumeKey, defaultAmbienceVolume), false);

            if (startupMusic != null) PlayMusic(startupMusic, true);
            if (startupAmbience != null) PlayAmbience(startupAmbience, true);
        }

        private void OnDestroy()
        {
            if (instance == this) instance = null;
        }

        private void EnsureSources()
        {
            musicSource = EnsureSource(musicSource, "Music", true);
            ambienceSource = EnsureSource(ambienceSource, "Ambience", true);
            sfxSource = EnsureSource(sfxSource, "SFX", false);
        }

        private AudioSource EnsureSource(AudioSource source, string sourceName, bool loop)
        {
            if (source == null)
            {
                Transform child = transform.Find(sourceName);
                GameObject sourceObject = child != null ? child.gameObject : new GameObject(sourceName);
                if (sourceObject.transform.parent == null) sourceObject.transform.SetParent(transform);
                source = sourceObject.GetComponent<AudioSource>();
                if (source == null) source = sourceObject.AddComponent<AudioSource>();
            }

            source.playOnAwake = false;
            source.loop = loop;
            source.spatialBlend = 0f;
            return source;
        }

        public void PlayMusic(AudioClip clip, bool restartIfSame = false)
        {
            if (musicSource == null || clip == null) return;
            if (musicSource.clip == clip && musicSource.isPlaying && !restartIfSame) return;
            musicSource.clip = clip;
            musicSource.loop = true;
            musicSource.Play();
        }

        public void StopMusic() { if (musicSource != null) musicSource.Stop(); }

        public void PlayAmbience(AudioClip clip, bool restartIfSame = false)
        {
            if (ambienceSource == null || clip == null) return;
            if (ambienceSource.clip == clip && ambienceSource.isPlaying && !restartIfSame) return;
            ambienceSource.clip = clip;
            ambienceSource.loop = true;
            ambienceSource.Play();
        }

        public void StopAmbience() { if (ambienceSource != null) ambienceSource.Stop(); }

        public void PlaySfx(AudioClip clip, float volumeScale = 1f)
        {
            if (sfxSource == null || clip == null) return;
            sfxSource.PlayOneShot(clip, Mathf.Clamp01(volumeScale));
        }

        public void SetMusicVolume(float value) => SetMusicVolume(value, true);
        public void SetSfxVolume(float value) => SetSfxVolume(value, true);
        public void SetAmbienceVolume(float value) => SetAmbienceVolume(value, true);

        private void SetMusicVolume(float value, bool save)
        {
            if (musicSource != null) musicSource.volume = Mathf.Clamp01(value);
            if (save) SaveVolume(MusicVolumeKey, value);
        }

        private void SetSfxVolume(float value, bool save)
        {
            if (sfxSource != null) sfxSource.volume = Mathf.Clamp01(value);
            if (save) SaveVolume(SfxVolumeKey, value);
        }

        private void SetAmbienceVolume(float value, bool save)
        {
            if (ambienceSource != null) ambienceSource.volume = Mathf.Clamp01(value);
            if (save) SaveVolume(AmbienceVolumeKey, value);
        }

        private static void SaveVolume(string key, float value)
        {
            PlayerPrefs.SetFloat(key, Mathf.Clamp01(value));
            PlayerPrefs.Save();
        }
    }
}