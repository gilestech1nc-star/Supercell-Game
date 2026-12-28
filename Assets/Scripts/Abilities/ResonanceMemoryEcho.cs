using UnityEngine;

namespace Supercell.Abilities
{
    /// <summary>
    /// Reveals a short, authored memory fragment when the Supercell pulse reaches it.
    /// This is a narrative/environmental discovery, not a combat target.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class ResonanceMemoryEcho : MonoBehaviour, ISupercellReactive
    {
        [SerializeField] private GameObject visualRoot;
        [SerializeField] private AudioSource revealAudio;
        [SerializeField] private bool revealOnlyOnce = true;

        private bool revealed;

        public bool IsRevealed => revealed;

        private void Awake()
        {
            if (visualRoot != null)
                visualRoot.SetActive(false);
        }

        public void OnSupercellPulse(Vector3 origin)
        {
            if (revealOnlyOnce && revealed)
                return;

            revealed = true;
            if (visualRoot != null)
                visualRoot.SetActive(true);

            if (revealAudio != null)
                revealAudio.Play();
        }
    }
}
