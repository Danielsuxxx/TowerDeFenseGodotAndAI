# 03 Pathway and Battlefield Reframe

## 1. Why this reset is necessary

The current playable slice proves that deployment, combat, promotion, madness, suppression, victory, and defeat can run end-to-end. However, its unit identities are still built from generic tower-defense role completion rather than a Lord-of-the-Mysteries-first pathway design.

This causes two problems:

1. The five starting units feel like conventional TD classes wearing a thematic skin.
2. The battlefield is over-committed to a fixed-lane prototype, which weakens the occult intrusion fantasy.

This document resets the P0 direction without discarding the already-running prototype:

- keep the playable loop;
- replace placeholder unit identities with pathway-authentic identities;
- treat fixed routes as a temporary implementation strategy, not the final fantasy;
- prepare the project to evolve from “lane defense” into “ritual-anchor defense”.

## 2. Pathway-first rule

From this point onward, pathway design must follow this order:

1. pathway fantasy
2. sequence-name progression
3. battlefield responsibility
4. promotion gain
5. madness failure mode
6. only then numerical tuning

Any future unit design that starts from “what combat role do we need?” and only later adds a pathway skin should be treated as off-direction.

## 3. P0 pathway reset for the first five starting units

These five are chosen because they stay close to the already-approved first-wave prototype roster while becoming much more faithful to the source flavor.

### 3.1 Starting roster

| Current placeholder | Reset pathway | Sequence 9 | Sequence 8 | Sequence 7 | P0 battlefield identity |
| --- | --- | --- | --- | --- | --- |
| Sailor | Tyrant pathway | Sailor | Folk of Rage | Seafarer | frontline breaker, storm pressure, anti-breach |
| Mind Reader | Visionary pathway | Spectator | Telepathist | Psychiatrist | battlefield reading, focus control, madness stabilization |
| Hunter | Red Priest pathway | Hunter | Provoker | Pyromaniac | kill pressure, escalation, finishing waves |
| Judge | Justiciar pathway | Arbiter | Sheriff | Interrogator | order zone, enemy restraint, rule-based suppression |
| Diviner | Fool pathway | Seer | Clown | Magician | prediction, trickery, displacement, emergency salvage |

Important rule: the card shown in hand should display the current Sequence name, not a generic English combat-class label.

Example:

- not “Mind Reader”
- but “Spectator”

## 3.2 Full sequence ladders (9 → 0)

P0 implementation still only needs the early playable part, but the setting baseline must be complete now. This prevents future expansion from drifting back into generic class design.

### Tyrant pathway

| Sequence | Name |
| ---: | --- |
| 9 | Sailor |
| 8 | Folk of Rage |
| 7 | Seafarer |
| 6 | Wind-blessed |
| 5 | Ocean Songster |
| 4 | Cataclysmic Interrer |
| 3 | Sea King |
| 2 | Calamity |
| 1 | Thunder God |
| 0 | Tyrant |

### Visionary pathway

| Sequence | Name |
| ---: | --- |
| 9 | Spectator |
| 8 | Telepathist |
| 7 | Psychiatrist |
| 6 | Hypnotist |
| 5 | Dreamwalker |
| 4 | Manipulator |
| 3 | Dream Weaver |
| 2 | Discerner |
| 1 | Author |
| 0 | Visionary |

### Red Priest pathway

| Sequence | Name |
| ---: | --- |
| 9 | Hunter |
| 8 | Provoker |
| 7 | Pyromaniac |
| 6 | Conspirer |
| 5 | Reaper |
| 4 | Iron-blooded Knight |
| 3 | War Bishop |
| 2 | Weather Warlock |
| 1 | Conqueror |
| 0 | Red Priest |

### Justiciar pathway

| Sequence | Name | Translation note |
| ---: | --- | --- |
| 9 | Arbiter | pathway naming root |
| 8 | Sheriff | stable |
| 7 | Interrogator | some fan sources render this as Investigator |
| 6 | Judge | stable |
| 5 | Disciplinary Paladin | also seen as Paladin of Discipline |
| 4 | Imperative Mage | also seen as Mage of the Imperative |
| 3 | Chaos Hunter | some fan sources render this as Hunter of Chaos |
| 2 | Balancer | stable |
| 1 | Hand of Order | stable |
| 0 | Justiciar | some fan sources reuse “Arbiter” here; this project will use “Justiciar” for the Sequence 0 title and “Arbiter” for Sequence 9 |

### Fool pathway

| Sequence | Name |
| ---: | --- |
| 9 | Seer |
| 8 | Clown |
| 7 | Magician |
| 6 | Faceless |
| 5 | Marionettist |
| 4 | Bizarro Sorcerer |
| 3 | Scholar of Yore |
| 2 | Miracle Invoker |
| 1 | Attendant of Mysteries |
| 0 | Fool |

## 3.3 Scope rule

The project now distinguishes between:

- **setting-complete**: every chosen pathway has its full 9 → 0 sequence ladder defined;
- **playable-now**: only the sequences required by the current slice are implemented in runtime logic and UI.

That means we are not allowed to leave the higher sequences blank in design, even when they are not playable yet.

## 3.4 Current implementation target

For this project phase:

- the **setting baseline** is complete from 9 → 0 for all five chosen pathways;
- the **first runtime implementation target** remains 9 → 8 → 7;
- sequence 6 and above should influence:
  - future skill direction,
  - art silhouette planning,
  - madness inversion planning,
  - later expansion of battlefield mechanics.

## 4. Pathway identity design

### 4.1 Tyrant pathway: Sailor → Folk of Rage → Seafarer

Core fantasy:

- storm
- pressure
- physical confrontation
- breaking a breach before it opens wider

P0 role:

- closest thing to a hard frontline defender
- punishes enemies that enter anchor-adjacent danger space
- becomes more explosive after promotion instead of merely “faster DPS”

P0 kit direction:

- Sequence 9 Sailor: basic melee strike with short knockback or impact stagger
- Sequence 8 Folk of Rage: gains rage stacks when enemies pass nearby or when allies fall; damage and impact rise sharply for a short time
- Sequence 7 Seafarer: gains a storm line / lightning lash that can hit through a narrow area instead of only single-target trades

Madness expression:

- becomes a violent breach-maker
- prioritizes rushing anchor perimeter
- leaves a “storm scar” zone that makes nearby defense less stable

What this replaces:

- not “slow bot”
- but “volatile storm vanguard”

### 4.2 Visionary pathway: Spectator → Telepathist → Psychiatrist

Core fantasy:

- observation
- reading hearts
- psychological interference
- keeping the team mentally stable

P0 role:

- the best battlefield information unit
- strongest madness-risk stabilizer
- creates focus windows for the rest of the roster

P0 kit direction:

- Sequence 9 Spectator: marks the most dangerous enemy, exposing intent and increasing allied hit priority
- Sequence 8 Telepathist: forms a temporary mental link; nearby allies inherit stronger target focus or faster retargeting
- Sequence 7 Psychiatrist: can soothe one ally cluster to reduce promotion madness risk, or destabilize one enemy cluster to make them easier to burst

Madness expression:

- battlefield hallucination source
- false threat markers
- target-priority confusion

What this replaces:

- not “focus-fire archer”
- but “mental-control support and stability core”

### 4.3 Red Priest pathway: Hunter → Provoker → Pyromaniac

Core fantasy:

- war
- provocation
- escalation
- turning local conflict into larger destruction

P0 role:

- best wave snowballer
- strongest finisher once the field is unstable
- converts controlled pressure into sudden clear power

P0 kit direction:

- Sequence 9 Hunter: excels at finishing wounded targets and gains bonus on isolated enemies
- Sequence 8 Provoker: taunts or agitates enemies, pulling part of the wave into bad spacing
- Sequence 7 Pyromaniac: converts kills or provoked clusters into flame bursts or burning zones

Madness expression:

- actively spreads chaos
- accelerates nearby enemies instead of merely attacking them
- can cause wave shape collapse if ignored

What this replaces:

- not “plain ranged finisher”
- but “escalation and battlefield-chaos engine”

### 4.4 Justiciar pathway: Arbiter → Sheriff → Interrogator

Core fantasy:

- order
- prohibition
- command
- forcing enemies to obey hostile rules

P0 role:

- defensive law-setter
- best at pinning dangerous elites or madness bodies
- converts a battlefield area into a “forbidden zone”

P0 kit direction:

- Sequence 9 Arbiter: basic verdict attack that weakens enemy momentum inside a small rule radius
- Sequence 8 Sheriff: can tag a target as wanted; allies gain stronger pursuit on that target and it suffers movement restriction
- Sequence 7 Interrogator: forces “confession”; enemy resistances or concealment break open, and madness targets become much easier to suppress

Madness expression:

- twisted law-enforcer
- imposes hostile rules on allies instead of enemies
- can silence or lock key defenders briefly

What this replaces:

- not “anti-madness splash tower”
- but “order authority and suppression specialist”

### 4.5 Fool pathway: Seer → Clown → Magician

Core fantasy:

- divination
- deception
- contingency
- surviving catastrophe with tricks

P0 role:

- tactical salvage unit
- best for correcting mistakes
- less raw damage, more emergency control and redirection

P0 kit direction:

- Sequence 9 Seer: predicts the next threatening approach and lightly improves allied response against it
- Sequence 8 Clown: gains abnormal survivability / evasion-style trick effects; can drop a decoy or briefly misdirect enemy attention
- Sequence 7 Magician: gains a true trick-action, such as instant reposition within a short bound, paper substitute survival, or tactical swap with a prepared nearby slot

Madness expression:

- false images and fake positions
- makes threat-reading unreliable
- creates “wrong choice” pressure rather than pure raw DPS

What this replaces:

- not “generic omen caster”
- but “trickster contingency operator”

## 5. Promotion should change shape, not only numbers

The current implementation mainly increases attack and attack speed while applying madness risk. That is acceptable for a prototype, but it is not enough for the intended fantasy.

From this reset onward, each promotion step must grant one visible qualitative shift:

| Pathway | 9 → 8 shift | 8 → 7 shift |
| --- | --- | --- |
| Tyrant | gains rage-state pressure | gains line or storm-area threat |
| Visionary | gains mental-link support | gains stabilization / destabilization choice |
| Red Priest | gains provocation control | gains ignition or flame conversion |
| Justiciar | gains wanted / restraint | gains confession / exposure control |
| Fool | gains decoy / trick defense | gains reposition or substitution trick |

This means promotion should read as “the unit has changed how it solves problems”, not “the number got bigger”.

For later milestones, the higher sequence fantasy should already be reserved:

| Pathway | Sequence 6+ long-term direction |
| --- | --- |
| Tyrant | weather field control, maritime authority, catastrophe pressure |
| Visionary | dream entry, layered manipulation, authored reality |
| Red Priest | war orchestration, campaign-level escalation, conquest auras |
| Justiciar | area law, procedural contracts, battlefield balance and order authority |
| Fool | disguise, marionettes, historical projection, miracle and mystery authority |

## 6. Madness should preserve pathway identity

Madness bodies should not be generic pink corrupted enemies.

They should remain legible as broken forms of their own pathways:

| Pathway | Friendly fantasy | Madness inversion |
| --- | --- | --- |
| Tyrant | holds the breach | tears the breach open |
| Visionary | clarifies minds | causes confusion and false readings |
| Red Priest | controls escalation | spreads uncontrolled conflict |
| Justiciar | imposes order | imposes hostile law |
| Fool | creates controlled tricks | creates fatal misdirection |

This is critical for player drama. The most memorable failures in this game should feel like:

“I knew what I was trying to force, and the thing that came back was its corrupted opposite.”

## 7. Battlefield reset: from lane defense to ritual-anchor defense

### 7.1 Current battlefield truth

The current project uses authored fixed waypoints. That is valid as a prototype because it let us finish:

- enemy spawn
- route movement
- anchor settlement
- combat probes

But it should now be treated as:

- an implementation scaffold
- not the final battlefield fantasy

### 7.2 Recommended long-term battlefield identity

Target fantasy:

- the player is not guarding a “road”
- the player is guarding reality’s boundary
- enemies do not simply queue through lanes
- they intrude through polluted openings, ritual fractures, and unstable approach vectors

Recommended final direction:

**ritual-anchor defense with guided dynamic approach**

That means:

- the anchor remains the core lose-condition object
- enemies come from multiple intrusion points
- movement is shaped by approach networks, pressure zones, and partial path choice
- the player controls the field through sequence units, sealing effects, and local rule changes

### 7.3 Three battlefield stages

| Stage | Strategy | Why it exists |
| --- | --- | --- |
| Stage A | fixed waypoints | fastest way to validate core loop |
| Stage B | node-network approach field | better occult intrusion feel without full pathfinding chaos |
| Stage C | dynamic route recomputation with sealing/obstruction rules | only if later design truly needs map-reactive path change |

### 7.4 Recommended next technical route

Do **not** jump directly from Stage A to full freeform dynamic pathfinding.

Recommended transition:

1. keep current fixed-waypoint slice as the playable baseline
2. replace “two explicit lanes” with “multiple ingress nodes feeding an anchor network”
3. let enemies choose from a constrained set of approach branches
4. only introduce full grid recomputation if sealing, blocking, or terrain mutation becomes a core mechanic

This is a better fit for both:

- the game fantasy
- current AI implementation reliability

## 8. Immediate implementation consequences

### 8.1 What must change next

1. `game_session.gd` card definitions must be renamed and rebuilt around pathway/sequence identity.
2. HUD text must show pathway and current sequence title instead of generic placeholder combat labels.
3. promotion results must gain one qualitative ability shift per pathway.
4. madness spawn presentation must vary by pathway identity.
5. `scene-ir.json` must stop implying that `fixed_waypoints` is the intended final direction; it should be marked as the current prototype path strategy.

### 8.2 What should not change in the same pass

- do not rewrite the full movement architecture in the same task as pathway reset
- do not start formal art production before the pathway identity pass is stable
- do not retune all waves before the new pathway kits exist

## 9. Decision

Approved new direction for this project:

- pathway authenticity first
- fixed-route TD as prototype only
- evolve toward ritual-anchor defense
- sequence promotions must visibly change play patterns
- madness results must preserve pathway-specific inversion

## 10. Suggested next execution order

1. rewrite the five starting unit definitions and UI naming
2. implement one qualitative promotion trait per pathway
3. implement pathway-specific madness identity
4. update IR language from “final fixed route” to “current prototype route strategy”
5. then design the Stage B battlefield structure
