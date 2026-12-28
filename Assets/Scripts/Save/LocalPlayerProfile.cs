using System;
using UnityEngine;

namespace Supercell.Save
{
    /// <summary>
    /// Privacy-friendly offline player identity. No email, password, network account,
    /// analytics identifier or personal information is collected.
    /// </summary>
    public static class LocalPlayerProfile
    {
        private const string IdKey = "supercell.profile.local_id";
        private const string NameKey = "supercell.profile.display_name";
        private const int MaxNameLength = 18;

        public static string LocalId
        {
            get
            {
                EnsureCreated();
                return PlayerPrefs.GetString(IdKey, string.Empty);
            }
        }

        public static string DisplayName
        {
            get
            {
                EnsureCreated();
                return PlayerPrefs.GetString(NameKey, "Guest Player");
            }
        }

        public static bool IsGuest => true;

        public static void EnsureCreated()
        {
            if (string.IsNullOrWhiteSpace(PlayerPrefs.GetString(IdKey, string.Empty)))
                PlayerPrefs.SetString(IdKey, Guid.NewGuid().ToString("N"));

            if (string.IsNullOrWhiteSpace(PlayerPrefs.GetString(NameKey, string.Empty)))
                PlayerPrefs.SetString(NameKey, "Guest Player");

            PlayerPrefs.Save();
        }

        public static bool SetDisplayName(string value, out string error)
        {
            string cleaned = (value ?? string.Empty).Trim();
            if (cleaned.Length < 3 || cleaned.Length > MaxNameLength)
            {
                error = "Choose a name between 3 and 18 characters.";
                return false;
            }

            foreach (char character in cleaned)
            {
                if (!char.IsLetterOrDigit(character) && character != ' ' && character != '_' && character != '-')
                {
                    error = "Use letters, numbers, spaces, hyphens or underscores only.";
                    return false;
                }
            }

            PlayerPrefs.SetString(NameKey, cleaned);
            PlayerPrefs.Save();
            error = string.Empty;
            return true;
        }

        /// <summary>Clears only the local profile name and ID; game progress is untouched.</summary>
        public static void ResetIdentity()
        {
            PlayerPrefs.DeleteKey(IdKey);
            PlayerPrefs.DeleteKey(NameKey);
            EnsureCreated();
        }
    }
}
