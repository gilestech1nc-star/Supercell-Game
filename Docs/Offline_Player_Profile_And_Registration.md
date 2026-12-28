# Offline Player Profile and Registration Decision

## Decision

SUPERCELL is an offline-first, single-player Android game. A mandatory online registration wall would prevent players from starting the story when they have no connection, add unnecessary personal-data handling, and introduce backend cost and account-recovery work before the first playable release.

The first release therefore uses an automatically created **local guest profile**. The player can launch the game immediately; no email, phone number, password, date of birth, or external account is requested.

## Implemented source

- `Assets/Scripts/Save/LocalPlayerProfile.cs` creates a random local identifier and a default display name using Unity PlayerPrefs.
- The display name validator accepts 3–18 letters, digits, spaces, hyphens or underscores.
- `Assets/Scripts/UI/LocalPlayerProfileBadge.cs` displays the current local profile in the generated main menu.
- The profile remains local to the device. It is not a verified online identity and does not sync across devices.
- Resetting the identity does not delete mission/checkpoint progress.

## Later online account option

Do not add a fake login form. If cross-device cloud saves, multiplayer or social features become real requirements, design an optional account system with a trusted authentication provider, secure server-side validation, account deletion, privacy disclosures, parental/age requirements where applicable, and migration from guest progress. Never store plaintext passwords or authentication secrets in PlayerPrefs or source control.

## Unity Editor integration

After importing the source into the Unity project, run **Tools → SUPERCELL → Build Main Menu**, then **Tools → SUPERCELL → Validate Main Menu**. The generated menu includes a local profile badge. Validate the profile persists after closing and reopening the app on an Android device.

## Status boundary

The C# source and scene-builder wiring are committed to GitHub. They have not yet been compiled or executed in Unity. The badge is a display element; a dedicated editable profile screen is a later UI task. No online registration service is configured.
