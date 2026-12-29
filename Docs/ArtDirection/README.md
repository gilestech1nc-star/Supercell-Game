# SUPERCELL — approved visual direction

**Game:** SUPERCELL  
**Subtitle:** CALDER • 2038  
**Tagline:** One discovery will connect two families.  
**Studio:** GILES TECH STUDIOS (separate identity from the game)

This document records the four visual references approved on 2026-12-29. They are art-direction references, not finished game assets and not permission to copy the reference characters or UI artwork pixel-for-pixel.

## Reference set

| Reference | Uploaded source | Dimensions | Approved use |
|---|---|---:|---|
| GilesTech Studios logo | `145891.jpg` (uploaded WEBP) | 1536×1536 | Studio identity on splash, main menu and credits |
| Calder street/gameplay | `145889.jpg` (uploaded WEBP) | 1536×864 | Young-adult cast, Ghanaian visual identity, lively warm-daylight Calder streets |
| HUD/controller layout | `145888.jpg` (uploaded WEBP) | 1536×864 | HUD hierarchy and mobile control placement |
| SUPERCELL game icon/key art | `145887.jpg` (uploaded WEBP) | 1536×1536 | Game icon, title/menu direction and key art |

## Art direction

### World and characters
- Warm daylight, lively Ghanaian urban neighbourhood, shops, roads, trees, planters and believable traffic.
- Young-adult characters. Do not reproduce the childlike/chibi player shown in the HUD reference.
- Ghanaian cast identity, including a considered range of skin tones and natural hair styles.
- Cyan/teal clothing accents form a recognizable visual identity, without forcing every character into the same outfit.
- Use the approved Downtown, Stylized Nature and selected vehicle packs as source material; adapt materials, composition, lighting and set dressing to reach the target quality.
- The images are a quality and composition target, not evidence that the current Godot scene already matches it.

### HUD and mobile controls
- Dark graphite panels with restrained cyan highlights and clear contrast.
- Objective card at upper-left.
- Compass across the upper area.
- Circular minimap at upper-right.
- Virtual joystick at bottom-left.
- Round Interact, Pulse and Jump controls at bottom-right.
- Keep controls readable and appropriately spaced on phone aspect ratios. Pulse is an original ability effect.

### Studio and game identity
- Keep GILES TECH STUDIOS branding distinct from SUPERCELL.
- SUPERCELL icon/key art is the game identity; GilesTech logo is the studio identity.
- Use a dark graphite presentation for the studio logo on splash/menu/credits. Preserve its metallic dark lettering and cyan/red details.

## Logo file verification — important

The uploaded GilesTech logo source was inspected. Although the request describes it as a transparent PNG, the supplied file is actually a **1536×1536 RGB WEBP with no alpha channel**. It has a black background. It must **not** be described as transparent, and a naive black-to-transparent conversion would damage the dark metallic lettering and emblem.

For now, retain it as a visual reference and use a dark graphite presentation only if the background can blend cleanly. Before embedding as a truly transparent logo asset, provide/export a transparent PNG (RGBA) or approve a carefully hand-masked version for visual review. Do not add a white or black rectangular box.

## Implementation requirements

- Build the menu, splash, credits, HUD and mobile controls as native Godot UI/scene elements; do not place a screenshot of the reference over the game.
- The reference layout is a target. Implement responsive anchors/margins and test on a phone-shaped viewport.
- Use actual approved pack assets and real character models; do not substitute placeholder boxes or the unapproved procedural starter characters.
- Capture real Godot import/runtime screenshots before claiming visual parity. A reference image is not a build screenshot.
- Keep this work on the Godot review branch until review and CI evidence are complete. Do not merge the review PR or unlock Gate 2 based only on these references.

## Source-image status

This commit records the source identities and requirements. The uploaded image payloads have not yet been added as binary files in this directory; the GitHub file-writing interface used for this commit accepts UTF-8 text only. Add the four original image files as binary assets in a follow-up repository upload, preserving the original visual content. Suggested filenames:

- `giles-tech-studios-logo-source.webp`
- `calder-gameplay-direction.webp`
- `supercell-hud-direction.webp`
- `supercell-icon-key-art.webp`
