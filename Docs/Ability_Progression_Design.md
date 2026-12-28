# Supercell Ability Progression

## Design pillars

Abilities should support exploration, traversal and dramatic story moments. The opening slice is not a combat arena. Powers are fictional manifestations of the Supercell phenomenon and are unrelated to real medical conditions.

## Ability set

| Ability | First role | Limitation |
|---|---|---|
| Energy Pulse | Reveals nearby signal traces and reactive clues | Charge cost and cooldown |
| Enhanced Reflexes | Short traversal / precision moments | Brief duration and recovery |
| Energy Shield | Protects during selected story hazards | Limited energy and recharge |
| Enhanced Strength | Moves clearly marked fictional obstacles | Contextual use and fatigue |
| Signature Sense | Highlights traces and linked objects | Short range and concentration |
| Supercell Surge | Late-game combined state | Rare, short and story-gated |

## Progression phases

1. Awakening — learn the pulse and sense the signal.
2. Discovery — identify traces and understand reactive objects.
3. Evolution — unlock one additional ability through a story milestone.
4. Synchronisation — combine abilities in authored traversal and investigation moments.
5. Ultimate Supercell — late-story mastery with meaningful cost and consequence.

## Unlock rules

- Unlocks are story milestones, not paid upgrades.
- Do not add premium currency, loot boxes or random power rolls.
- Keep the first chapter focused on a single reliable ability.
- New abilities should have a short safe tutorial and a clear visual/audio cue.
- The player should always retain a way to complete required objectives.

## Charge and cooldown feedback

- Show a clear charge ring around the ability icon.
- Use shape, fill and a short label so status is not colour-only.
- Give a restrained sound cue when ready.
- Do not flash continuously or shake the camera by default.
- Reduced screen shake and subtitle accessibility preferences must remain respected.

## Implementation order

1. Finish pulse readability and environmental receiver interactions.
2. Add a story unlock service only when a second ability is ready.
3. Implement each ability as a separate testable component.
4. Add save migration/versioning before storing unlock collections.
5. Add ability-specific tutorials and accessibility settings.
6. Profile VFX and physics queries on a physical Android device.

## Current boundary

The pulse foundation exists. The full ability roster, unlock UI, progression save model and other ability implementations are design-stage work, not claimed as implemented.
