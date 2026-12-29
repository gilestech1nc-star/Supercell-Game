# GILES TECH STUDIOS brand asset integration

Game: SUPERCELL
Studio / organization: GILES TECH STUDIOS

SUPERCELL is the game title. GILES TECH STUDIOS is the independent studio identity behind the game. The two names must not be combined into a game subtitle or alternate title.

## Master artwork
- `Assets/Art/Branding/GilesTechStudios_Logo.svg` is the scalable transparent vector master.
- Palette: silver/white, signal red `#E10600`, charcoal `#0B0D12`.
- The artwork is a geometric GT ring/shield with broadcast tower, signal-wave arcs and lightning detail.
- Wordmark spelling: GILES TECH / STUDIOS.

## Runtime identity
- Launch flow: GILES TECH STUDIOS logo splash -> SUPERCELL main menu -> gameplay.
- The splash renders the studio name as a native Godot label beneath the GT artwork because SVG text can be dropped by some Android SVG import paths.
- The main-menu footer must use a readable studio mark and visible GILES TECH STUDIOS text, not a tiny icon alone.
- App/game title: SUPERCELL.
- Launcher icon: GT studio mark with charcoal background and generous safe padding; the tower must remain fully inside the icon safe zone.
- The game world, mission language and user-facing title remain SUPERCELL. No unrelated title, subtitle or story branding is permitted.

## Typography and licensing
The vector master uses DejaVu Sans as its SVG text fallback. The runtime splash and menu use native Godot labels for the visible studio wordmark to avoid dependence on SVG text support.

## Unity preservation
The original Unity project and its branding/import configuration remain preserved on the Unity `main` branch. Do not migrate, overwrite or delete those assets as part of Godot work.
