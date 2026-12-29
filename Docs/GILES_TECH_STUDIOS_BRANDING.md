# GILES TECH STUDIOS brand asset integration

Project: SUPERCELL / AFTER THE SIRENS
Studio: GILES TECH STUDIOS
Owner and creative lead: Giles Emerson

## Master artwork
- `Assets/Art/Branding/GilesTechStudios_Logo.svg` is the scalable transparent vector master.
- Palette: silver/white, signal red `#E10600`, charcoal `#0B0D12`.
- The artwork is a geometric GT ring/shield with broadcast tower, three paired red signal-wave arcs and lightning detail.
- Wordmark spelling: GILES TECH / STUDIOS.

## Typography and licensing
The current SVG uses the DejaVu Sans family as its text fallback. DejaVu fonts are distributed under the permissive DejaVu Fonts License (based on the Bitstream Vera license); verify and bundle the actual font file separately if embedding it in a shipped build. The SVG is vector artwork; its wordmark remains SVG text rather than outlined glyph paths in this first master, so rendering can vary if a platform substitutes the fallback font.

## Runtime placement
- Intro: studio logo fades in on charcoal-black, then AFTER THE SIRENS title appears.
- Main menu: small studio logo sits in a reserved footer region below the menu buttons.
- App icon: use the GT-only square export when packaged. Adaptive icon background target: `#0B0D12`.
- Loading: use the same icon as a small centered brand mark; no dedicated loading scene currently exists, so this is not claimed as a live in-game screen yet.

## Unity import guidance
For PNG exports, use Texture Type = Sprite (2D and UI), Sprite Mode = Single, Alpha Is Transparency = enabled, Compression = None, Max Size = 4096 for the full logo and 1024 for the icon, Filter Mode = Bilinear, and pivot = Center. Keep the background transparent. Unity .meta files should be generated/verified by the Unity Editor to avoid duplicate GUIDs and importer-version mismatches.

## Attribution
Concept, identity direction and brand ownership: Giles Emerson, GILES TECH STUDIOS. This is a newly generated first-pass identity, not a verified reproduction of a previously supplied official logo.
