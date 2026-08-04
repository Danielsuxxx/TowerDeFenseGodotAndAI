# AI Game Evaluator Layer v1

Last updated: 2026-07-30

## 1. Purpose

This layer defines how the Game Dev Kit evaluates a game build with AI support.

It does **not** treat AI as a replacement for real players.

Instead, it treats AI as a structured evaluation accelerator that helps answer:

- Is the game behaving according to design?
- Is the runtime scene actually doing what the logic claims?
- Is the current build readable, coherent, and internally consistent?
- Which problems are technical, systemic, visual, or experiential?
- Which judgments still require human play review?

The AI evaluator layer exists to reduce false confidence, improve iteration speed, and make evaluation reusable across tasks and builds.

## 2. Core Principle

AI evaluation is strongest when it is used to verify:

- behavior
- runtime reality
- readability
- internal consistency
- likely sources of friction

AI evaluation is weaker when it is used to declare:

- final fun
- emotional resonance
- memorability
- market desirability
- long-term retention quality

Therefore:

- AI may act like a tireless structured test player
- AI may not be treated as the final authority on player enjoyment

## 3. Position in the Kit

The evaluator layer sits after implementation and before final acceptance.

Recommended order:

```text
design mapping
-> IR update
-> implementation
-> static validation
-> runtime validation
-> AI evaluator layer
-> human review where required
```

The evaluator layer complements:

- `godep-core/read-gates.md`
- runtime probes
- IR validation
- manual observation

It does not replace those systems.

## 4. Evaluation Stack

The evaluator layer is divided into six levels.

### L1. Logic Correctness Evaluation

Checks whether rules execute according to design intent.

Examples:

- state transitions
- economy updates
- deployment rules
- wave settlement rules
- win / lose condition transitions

Best input:

- IR
- test reports
- state snapshots
- deterministic runtime logs

### L2. Runtime Behavior Evaluation

Checks whether the live scene tree actually performs the expected behavior.

Examples:

- enemy nodes are instantiated
- projectiles or hit effects actually occur
- route following really advances
- anchor hits really fire events
- restart really clears runtime containers

This level is mandatory for combat-path systems.

Best input:

- headless runtime probes
- scene child counts
- event traces
- frame snapshots

### L3. Visual Readability Evaluation

Checks whether the current screen communicates what the player needs.

Examples:

- enemy / ally readability
- slot clarity
- feedback visibility
- UI blockage
- wave transition clarity
- important event salience

Best input:

- screenshots
- captured keyframes
- short gameplay clips
- HUD overlays

### L4. Consistency Evaluation

Checks whether the build feels internally unified.

Examples:

- mechanics align with theme
- feedback intensity matches event importance
- visual language matches the claimed tone
- text, art, and gameplay point in the same direction
- temporary graybox elements are still within acceptable slice boundaries

Best input:

- build captures
- style rules
- content IR
- gameplay IR
- evaluator comparison prompts

### L5. Player-Proxy Evaluation

Checks whether different player styles are likely to misunderstand, stall, or exploit the build.

Proxy types may include:

- conservative player
- aggressive player
- optimizer
- confused first-time player
- boundary-breaking tester
- readability-sensitive observer

This is useful for surfacing likely experience risks, but it is still inferential.

### L6. Human Review

Required for final judgments involving:

- fun
- emotional response
- aesthetic taste
- onboarding comfort
- frustration tolerance
- “would I play again?”

AI may recommend human review.
AI may not waive it when required.

## 5. Standard Inputs

The evaluator layer can consume five input classes.

### 5.1 Design Inputs

- GDD
- system specs
- content specs
- IR
- style rules
- approved user clarifications

### 5.2 Runtime Inputs

- probe results
- test results
- state logs
- scene-tree observations
- event traces

### 5.3 Visual Inputs

- screenshots
- short clips
- scene captures
- UI captures

### 5.4 Behavior Inputs

- scripted interaction sequences
- player-proxy interaction scripts
- restart / edge-case scripts

### 5.5 Comparison Inputs

- previous version captures
- target reference style
- baseline evaluation reports

## 6. Standard Outputs

Every evaluator report should be structured, not purely conversational.

Recommended output fields:

```json
{
  "verdict": "pass | warning | fail",
  "dimension": "logic | runtime | readability | consistency | pacing | content | learning | target",
  "severity": "low | medium | high | critical",
  "confidence": "low | medium | high",
  "evidence": [],
  "probable_cause": "",
  "suggested_fix_direction": "",
  "human_review_needed": true
}
```

At the batch level, reports should also include:

- evaluated build or commit reference
- input sources used
- evaluator scope
- unresolved uncertainty
- blocked judgments

## 7. Default Evaluation Dimensions

The kit should support at least the following dimensions:

1. logic consistency
2. runtime consistency
3. readability consistency
4. feedback consistency
5. pacing consistency
6. style consistency
7. content consistency
8. learning consistency
9. target alignment consistency

Definitions:

- logic consistency: rules and transitions behave correctly
- runtime consistency: the scene really does what logic claims
- readability consistency: players can tell what matters
- feedback consistency: important events receive proportionate response
- pacing consistency: the loop breathes correctly
- style consistency: art, text, and atmosphere align
- content consistency: units, enemies, and scenarios fit one system
- learning consistency: what players learn remains valid later
- target alignment consistency: rewarded behavior matches intended behavior

## 8. Required Runtime Skepticism

The evaluator layer must assume high risk for any chain that crosses:

```text
Dictionary
-> PackedScene instantiate
-> signal wiring
-> typed runtime collections
-> live scene behavior
```

If a system depends on this chain, static review alone is insufficient.

For those cases:

- require a headless runtime probe
- require direct evidence that runtime nodes were instantiated
- require direct evidence that the intended event occurred in-scene

This rule is especially important in Godot and GDScript projects.

## 9. GDScript-Specific Evaluation Rule

GDScript must be treated as a high-dynamic language that needs strong constraints.

Therefore, evaluator logic should pay special attention to:

- implicit dynamic assumptions
- property-style access on dictionaries
- typed-array boundaries
- weakly specified runtime data flow
- authority-layer scripts that own gameplay state

Evaluation should prefer builds whose authority-layer scripts use:

- explicit scalar typing
- explicit keyed access
- clean state ownership
- runtime probes for scene activation

## 10. Human Review Triggers

Human review is required when any of the following occurs:

1. AI flags likely fun or boredom issues
2. AI flags high-impact style inconsistency
3. AI flags likely new-player confusion
4. AI confidence is low on a severe issue
5. the build is approaching external demo, release, or public showcase

Human review is also recommended whenever a build passes logic and runtime checks but still feels “off.”

## 11. Recommended Player Proxies

Suggested proxy set:

- conservative player
- aggressive player
- optimizer
- confused novice
- boundary breaker
- readability critic

Each proxy should answer:

- what this player tries to do
- what this player misunderstands
- what this player exploits
- where this player gets stuck

## 12. Evaluator Use in a Tower Defense Project

For tower defense slices, the evaluator layer should usually inspect:

- route visibility
- deployment clarity
- enemy spawn reliability
- combat readability
- anchor threat readability
- wave transition clarity
- settlement clarity
- victory / defeat closure
- consistency between card identity and battlefield identity

## 13. Minimum Viable Evaluator Layer

If implementation time is limited, ship these first:

1. logic evaluation
2. runtime evaluation
3. visual readability evaluation
4. consistency evaluation

Player-proxy evaluation can be layered on later.

## 14. What the Evaluator Layer Must Never Claim

Without human review, the evaluator layer must not claim:

- the game is definitely fun
- the game is emotionally successful
- the art is definitely great
- players will retain well
- players will spend money
- the build is ready for release only because automation passed

## 15. Summary Rule

The evaluator layer is not the final player.

It is the system that helps the team repeatedly answer:

- does it work?
- does it really happen on screen?
- can players read it?
- is it internally coherent?
- where is the real risk?

Human review then answers:

- does it actually feel good?
