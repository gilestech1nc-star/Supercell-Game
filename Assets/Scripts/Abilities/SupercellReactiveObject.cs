using UnityEngine;

namespace Supercell.Abilities
{
    /// <summary>Simple world clue that reveals itself when reached by the Supercell pulse.</summary>
    public sealed class SupercellReactiveObject : MonoBehaviour, ISupercellReactive
    {
        [SerializeField] private Renderer[] revealRenderers;
        [SerializeField] private GameObject revealedMarker;
        [SerializeField] private AudioSource revealAudio;
        [SerializeField] private bool revealOnlyOnce = true;

        private bool revealed;

        private void Awake()
        {
            if (revealRenderers == null || revealRenderers.Length == 0)
                revealRenderers = GetComponentsInChildren<Renderer>(true);
            if (revealedMarker != null) revealedMarker.SetActive(false);
        }

        public void OnSupercellPulse(Vector3 origin)
        {
            if (revealOnlyOnce && revealed) return;
            revealed = true;

            for (int i = 0; i < revealRenderers.Length; i++)
                if (revealRenderers[i] != null) revealRenderers[i].enabled = true;

            if (revealedMarker != null) revealedMarker.SetActive(true);
            if (revealAudio != null) revealAudio.Play();
        }
    }
}