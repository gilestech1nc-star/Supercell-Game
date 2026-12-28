using System;
using UnityEngine;

namespace Supercell.Characters
{
    /// <summary>Small offline relationship-state component for story characters.</summary>
    public sealed class CharacterRelationship : MonoBehaviour
    {
        [SerializeField] private string characterId = "diamond";
        [SerializeField, Range(0, 100)] private int startingTrust = 50;
        [SerializeField, Range(0, 100)] private int minimumTrust = 0;
        [SerializeField, Range(0, 100)] private int maximumTrust = 100;
        [SerializeField] private bool loadSavedValue = true;

        public event Action<int, int> TrustChanged;

        private int trust;
        private string SaveKey => "supercell_relationship_" + characterId;

        public int Trust => trust;
        public string CharacterId => characterId;

        private void Awake()
        {
            minimumTrust = Mathf.Clamp(minimumTrust, 0, 100);
            maximumTrust = Mathf.Clamp(maximumTrust, minimumTrust, 100);
            startingTrust = Mathf.Clamp(startingTrust, minimumTrust, maximumTrust);

            int saved = loadSavedValue ? PlayerPrefs.GetInt(SaveKey, startingTrust) : startingTrust;
            trust = Mathf.Clamp(saved, minimumTrust, maximumTrust);
        }

        public bool ChangeTrust(int amount)
        {
            if (amount == 0 || string.IsNullOrWhiteSpace(characterId)) return false;

            int next = Mathf.Clamp(trust + amount, minimumTrust, maximumTrust);
            if (next == trust) return false;

            trust = next;
            PlayerPrefs.SetInt(SaveKey, trust);
            PlayerPrefs.Save();
            TrustChanged?.Invoke(trust, amount);
            return true;
        }

        public void ResetTrust()
        {
            trust = startingTrust;
            if (!string.IsNullOrWhiteSpace(characterId))
            {
                PlayerPrefs.SetInt(SaveKey, trust);
                PlayerPrefs.Save();
            }
            TrustChanged?.Invoke(trust, 0);
        }

        private void OnValidate()
        {
            minimumTrust = Mathf.Clamp(minimumTrust, 0, 100);
            maximumTrust = Mathf.Clamp(maximumTrust, minimumTrust, 100);
            startingTrust = Mathf.Clamp(startingTrust, minimumTrust, maximumTrust);
        }
    }
}
