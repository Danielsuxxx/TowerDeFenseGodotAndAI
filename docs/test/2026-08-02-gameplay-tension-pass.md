# Gameplay Tension Pass

Date: 2026-08-02

Status: implemented and awaiting runtime verification in this pass.

## Intent

Push the minimum slice from merely runnable toward more legible combat identity without starting formal art production.

## Changes introduced

- Sailor now slows enemies on hit and gets stronger slow output when adjacent Hermit cooperation is active.
- Mind Reader now gains a meaningful focus-fire bonus against the selected enemy.
- Hunter now acts more clearly as a finisher through execute damage against weakened targets.
- Judge now deals extra damage to madness enemies and splashes nearby targets during cleanup.
- Diviner now applies omen exposure on hit, reduces suppression cost, and lowers nearby promotion madness risk.
- Promotion feedback now reports visible madness-risk percentages.
- Selected-unit detail now shows promotion cost and risk, making the pressure loop easier to read.
- Suppression cost is now surfaced in the HUD instead of staying implicit.

## Lightweight experience note

This pass is still logic-first. The goal is not final balance or final feel, only to make role identity and the promote-madness-suppress loop more perceptible during graybox play.
