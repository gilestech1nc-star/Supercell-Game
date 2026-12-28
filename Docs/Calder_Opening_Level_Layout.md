# Calder Opening Level Layout

## Level identity

**Level:** Calder — The First Signal  
**Playable mission:** Chapter 1, Find Diamond  
**Time:** Late afternoon into blue hour, 2038  
**Playable space:** Emerson's apartment, residential corridor, courtyard, street corner and a small public transit forecourt.

The first level should feel like a believable, lived-in near-future African city. Avoid generic cyberpunk overload. Use warm concrete, painted metal, local street signage, rooftop water tanks, overhead cables, planted courtyards, distant traffic, restrained solar infrastructure and selective modern technology. Calder is fictional; visual references should be researched and licensed rather than copying a real neighbourhood one-to-one.

## Player journey

### Zone A — Emerson's apartment

Purpose: establish character, mood and the first strange signal without combat.

- Compact apartment with a desk, family keepsake, charging phone, window and a visible city skyline.
- Phone message from Diamond: “I found something about our families.”
- A nearby light subtly flickers once; a small electronic device briefly wakes.
- Player learns movement, camera orbit and the interact button.
- Optional inspectables: a framed family photograph, a handwritten note and a powered-off radio. Each provides one short optional line, never blocks progress.

Exit gate: the apartment door interaction advances `leave_home`.

### Zone B — Residential corridor and stair landing

Purpose: introduce exploration and environmental storytelling.

- Narrow corridor opens to a stair landing with daylight from a high window.
- Ambient city sound grows as the player approaches the exit.
- A single environmental clue reacts faintly to the signal; no jump scare.
- Keep navigation readable with a pool of warm light at the exit.

Exit gate: reaching the exterior trigger advances `reach_signal`.

### Zone C — Courtyard and street edge

Purpose: reveal the city and teach the player to follow a subtle clue.

- Courtyard contains plants, laundry lines, benches, utility boxes and a clear path to the street.
- Distant pedestrians can be static silhouettes for the first prototype; later replace with lightweight NPCs.
- A short energy shimmer appears on one utility cabinet. It is a visual clue, not an instruction to touch real electrical equipment.
- Optional pulse tutorial appears only after the player reaches the clue. The pulse reveals a fictional signature trace and has a cooldown.

Exit gate: the signal trail leads to the street corner and advances the investigation objective.

### Zone D — Street corner / Diamond meeting point

Purpose: bring Diamond into the story and end the first playable beat.

- Framing landmark: a small transit shelter with a distinctive blue route panel and a broken public display.
- Diamond stands in a sheltered, well-lit area, visible from the approach.
- Dialogue reveals that both families appear in an old research record.
- The public display briefly shows the same symbol found in Emerson's apartment.
- A distant unmarked vehicle is only a quiet story detail; no confrontation or combat in the opening slice.

Exit gate: Diamond's conversation completes `find_diamond` and unlocks `investigate_signal`.

## Camera and composition

- Apartment: shoulder-height camera, intimate framing, controlled depth and warm practical lights.
- Corridor: slightly wider framing to preserve orientation.
- Courtyard: reveal the skyline gradually as the player exits.
- Street: keep Diamond in the player's forward view and reserve negative space for subtitles.
- Cinematic beats may temporarily guide the camera, but return control cleanly and never fight active touch input.

## Art and performance priorities

1. Build a small, coherent modular environment before expanding the city.
2. Use a strong silhouette and material contrast rather than dense geometry.
3. Bake or precompute static lighting where practical; keep real-time shadow casters limited.
4. Use LODs, occlusion and sensible texture sizes.
5. Keep VFX short, readable and inexpensive on mobile.
6. Use one distinctive landmark per zone so players remember the route.
7. Maintain a 30 FPS baseline on the agreed mid-range Android target; validate with profiling rather than assumptions.

## Vertical-slice acceptance

- [ ] Player can move from apartment to Diamond without getting lost.
- [ ] Each mission objective advances exactly once at its intended gate.
- [ ] Optional inspectables never block the critical path.
- [ ] Dialogue remains readable over bright and dark backgrounds.
- [ ] The camera does not clip through the apartment, corridor or street geometry.
- [ ] Pulse clue is visible without obscuring the player or objective.
- [ ] The level can be completed offline.
- [ ] Performance is profiled on a physical target device.

## Production boundary

This document is a level-design blueprint. It does not represent a created Unity scene, finished environment art, NPC system or playable mission. Build the blockout in Unity, validate navigation, then replace blockout geometry with licensed or original art.
