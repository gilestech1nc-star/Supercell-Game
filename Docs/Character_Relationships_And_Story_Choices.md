# Character Relationships and Story Choices

## Design goal

Character relationships make conversations consequential without turning the story into a simple morality meter. Trust is private story state, not a score shown after every conversation.

## Runtime component

`CharacterRelationship` stores a per-character trust value from 0 to 100 using a stable character ID. It loads and saves locally with PlayerPrefs and exposes a TrustChanged event. Place one component on each important character root.

`InteractableTarget` has optional relationship and trust-change fields. A successful interaction applies its configured change. Leave the relationship reference empty or trust change at zero for ordinary interactions.

## Suggested character IDs

- `diamond`
- `lawrencia`
- `mary_ann`
- `tony`
- `patrick`
- `patrice`
- `hubert`
- `harrison`

Use these IDs consistently across scenes and never rename them after saves have shipped without a migration.

## Choice principles

- Choices should express priorities, not label one answer as universally good.
- Give players enough context to understand the emotional stakes.
- Avoid timed dialogue choices in the opening chapter.
- Do not punish players for exploring optional dialogue.
- A relationship change should be small, authored and tied to a clear interaction.
- Avoid showing exact trust numbers in normal gameplay; use dialogue, posture and later availability to communicate changes.

## First Diamond scene example

1. Diamond asks whether Emerson wants to hear the discovery immediately or first explain the strange signal.
2. Listening carefully: trust +5.
3. Asking directly about the family records: trust +2.
4. Dismissing the discovery: trust -5.

These are illustrative design values, not final dialogue content. Each branch should reconverge on the critical mission route while allowing later lines to acknowledge the choice.

## Future branching

Use relationship thresholds sparingly:
- 0–24: guarded
- 25–49: cautious
- 50–74: open
- 75–100: deeply trusting

Thresholds should unlock additional context, not permanently block the main story. Do not implement a complex branching tree until the first vertical slice proves the core dialogue flow.

## Inspector setup

1. Add CharacterRelationship to the character root.
2. Enter a stable character ID and starting trust.
3. On an InteractableTarget, assign that relationship component.
4. Set a small trust change for the authored interaction.
5. Confirm the target is only one-shot when the interaction should not repeat.
6. Test save persistence and reset behaviour.

## Validation

- [ ] Each character has a unique stable ID.
- [ ] Trust remains within 0–100.
- [ ] Repeated interactions cannot apply a one-shot choice twice.
- [ ] Trust persists after restarting the app.
- [ ] A missing relationship reference does not break interaction.
- [ ] The main mission remains completable regardless of early choices.

## Current scope

The relationship value and optional interaction effect are implemented in source. Multi-option dialogue UI, conditional dialogue branches, relationship-aware animation and later story consequences remain future work. No Unity runtime validation has been performed.
