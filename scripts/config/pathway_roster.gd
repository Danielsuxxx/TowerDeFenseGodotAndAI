class_name PathwayRoster
extends RefCounted

const PROMOTION_COSTS := {
	9: 40, 8: 70, 7: 110, 6: 160, 5: 230, 4: 320, 3: 440, 2: 600
}

const MADNESS_RATES := {
	8: 0.02, 7: 0.05, 6: 0.10, 5: 0.20, 4: 0.35, 3: 0.45, 2: 0.60, 1: 0.80
}

const CARD_DEFINITIONS: Array[Dictionary] = [
	{
		"id": "CARD_SAILOR_S9",
		"name": "Sailor",
		"pathway": "tyrant",
		"pathway_label": "Tyrant",
		"silhouette": "sailor",
		"color": Color("#3d8fad"),
		"sequence_names": {9: "Sailor", 8: "Folk of Rage", 7: "Seafarer", 6: "Wind-blessed", 5: "Ocean Songster", 4: "Cataclysmic Interrer", 3: "Sea King", 2: "Calamity", 1: "Thunder God", 0: "Tyrant"},
		"role_texts": {
			9: "Storm-hardened defender that drags intruders off tempo near the anchor.",
			8: "Rage-charged breaker that turns close pressure into heavier control.",
			7: "Seafaring stormguard that lashes clustered intruders with storm pressure."
		},
		"base_attack": 18.0,
		"base_range_tiles": 1.2,
		"base_attacks_per_second": 0.85,
		"attack": 18.0,
		"range_tiles": 1.2,
		"attacks_per_second": 0.85,
		"slows": true,
		"slow_strength": 0.82,
		"slow_duration": 0.85,
		"preferred_surface": "ground",
		"combat_role": "melee",
		"block_count": 2,
		"storm_bounce_ratio": 0.0,
		"storm_bounce_radius": 0.0,
		"role_text": "Storm-hardened defender that drags intruders off tempo near the anchor."
	},
	{
		"id": "CARD_MINDREADER_S9",
		"name": "Spectator",
		"pathway": "visionary",
		"pathway_label": "Visionary",
		"silhouette": "reader",
		"color": Color("#80c6c6"),
		"sequence_names": {9: "Spectator", 8: "Telepathist", 7: "Psychiatrist", 6: "Hypnotist", 5: "Dreamwalker", 4: "Manipulator", 3: "Dream Weaver", 2: "Discerner", 1: "Author", 0: "Visionary"},
		"role_texts": {
			9: "Reads threat intent and helps allies punish the most dangerous target.",
			8: "Links minds so allies retarget faster and focus pressure deepens.",
			7: "Steadies allied minds and lowers the cost of suppressing madness."
		},
		"base_attack": 14.0,
		"base_range_tiles": 3.0,
		"base_attacks_per_second": 0.75,
		"attack": 14.0,
		"range_tiles": 3.0,
		"attacks_per_second": 0.75,
		"slows": false,
		"preferred_surface": "highground",
		"combat_role": "ranged",
		"block_count": 0,
		"focus_bonus": 1.15,
		"focus_exposure": 1.10,
		"focus_exposure_duration": 0.9,
		"calm_aura": 0.04,
		"suppression_discount": 0,
		"role_text": "Reads threat intent and helps allies punish the most dangerous target."
	},
	{
		"id": "CARD_HUNTER_S9",
		"name": "Hunter",
		"pathway": "red_priest",
		"pathway_label": "Red Priest",
		"silhouette": "hunter",
		"color": Color("#c86f58"),
		"sequence_names": {9: "Hunter", 8: "Provoker", 7: "Pyromaniac", 6: "Conspirer", 5: "Reaper", 4: "Iron-blooded Knight", 3: "War Bishop", 2: "Weather Warlock", 1: "Conqueror", 0: "Red Priest"},
		"role_texts": {
			9: "Ambush finisher that executes weakened intruders before they break through.",
			8: "Provokes the field into worse spacing and capitalizes on staggered prey.",
			7: "Turns kills and pressure into splashing fireburst clear."
		},
		"base_attack": 28.0,
		"base_range_tiles": 3.5,
		"base_attacks_per_second": 0.60,
		"attack": 28.0,
		"range_tiles": 3.5,
		"attacks_per_second": 0.60,
		"slows": false,
		"preferred_surface": "ground",
		"combat_role": "melee",
		"block_count": 1,
		"execute_threshold": 0.35,
		"execute_bonus": 1.75,
		"flame_burst_ratio": 0.0,
		"flame_burst_radius": 0.0,
		"role_text": "Ambush finisher that executes weakened intruders before they break through."
	},
	{
		"id": "CARD_JUDGE_S9",
		"name": "Arbiter",
		"pathway": "justiciar",
		"pathway_label": "Justiciar",
		"silhouette": "judge",
		"color": Color("#dec67a"),
		"sequence_names": {9: "Arbiter", 8: "Sheriff", 7: "Interrogator", 6: "Judge", 5: "Disciplinary Paladin", 4: "Imperative Mage", 3: "Chaos Hunter", 2: "Balancer", 1: "Hand of Order", 0: "Justiciar"},
		"role_texts": {
			9: "Maintains order around the anchor and punishes madness intruders harder.",
			8: "Tags lawbreakers so allied pursuit and exposure become more reliable.",
			7: "Forces confessions that expose clusters and ripple verdict damage."
		},
		"base_attack": 20.0,
		"base_range_tiles": 2.5,
		"base_attacks_per_second": 0.70,
		"attack": 20.0,
		"range_tiles": 2.5,
		"attacks_per_second": 0.70,
		"slows": false,
		"preferred_surface": "ground",
		"combat_role": "melee",
		"block_count": 2,
		"madness_bonus": 1.35,
		"verdict_exposure": 1.08,
		"verdict_exposure_duration": 0.9,
		"splash_ratio": 0.0,
		"splash_radius": 0.0,
		"role_text": "Maintains order around the anchor and punishes madness intruders harder."
	},
	{
		"id": "CARD_DIVINER_S9",
		"name": "Seer",
		"pathway": "fool",
		"pathway_label": "Fool",
		"silhouette": "diviner",
		"color": Color("#aa91d1"),
		"sequence_names": {9: "Seer", 8: "Clown", 7: "Magician", 6: "Faceless", 5: "Marionettist", 4: "Bizarro Sorcerer", 3: "Scholar of Yore", 2: "Miracle Invoker", 1: "Attendant of Mysteries", 0: "Fool"},
		"role_texts": {
			9: "Divines the next dangerous approach and marks it for cleaner answers.",
			8: "Uses misdirection and poise to keep the line from collapsing under panic.",
			7: "Turns omen-reading into real battlefield tricks and fate-twisting setup."
		},
		"base_attack": 16.0,
		"base_range_tiles": 3.0,
		"base_attacks_per_second": 0.80,
		"attack": 16.0,
		"range_tiles": 3.0,
		"attacks_per_second": 0.80,
		"slows": false,
		"preferred_surface": "highground",
		"combat_role": "ranged",
		"block_count": 0,
		"omen_multiplier": 1.18,
		"omen_duration": 0.9,
		"fate_bonus": 1.0,
		"fate_guard": 0.0,
		"role_text": "Divines the next dangerous approach and marks it for cleaner answers."
	}
]

static func apply_sequence_state(unit: Dictionary, sequence: int) -> void:
	unit["sequence"] = sequence
	var sequence_names: Dictionary = unit.get("sequence_names", {})
	if sequence_names.has(sequence):
		unit["name"] = String(sequence_names[sequence])
	var role_texts: Dictionary = unit.get("role_texts", {})
	if role_texts.has(sequence):
		unit["role_text"] = String(role_texts[sequence])
	var depth: int = max(0, 9 - sequence)
	unit["attack"] = round(float(unit.get("base_attack", unit.get("attack", 0.0))) * pow(1.6, depth))
	unit["attacks_per_second"] = float(unit.get("base_attacks_per_second", unit.get("attacks_per_second", 0.0))) * pow(1.2, depth)
	unit["range_tiles"] = float(unit.get("base_range_tiles", unit.get("range_tiles", 0.0)))
	unit["preferred_surface"] = String(unit.get("preferred_surface", "ground"))
	unit["combat_role"] = String(unit.get("combat_role", "melee"))
	unit["block_count"] = int(unit.get("block_count", 0))
	unit["focus_bonus"] = 1.0
	unit["focus_exposure"] = 1.0
	unit["focus_exposure_duration"] = 0.0
	unit["calm_aura"] = 0.0
	unit["suppression_discount"] = 0
	unit["execute_threshold"] = 0.0
	unit["execute_bonus"] = 1.0
	unit["flame_burst_ratio"] = 0.0
	unit["flame_burst_radius"] = 0.0
	unit["madness_bonus"] = 1.0
	unit["verdict_exposure"] = 1.0
	unit["verdict_exposure_duration"] = 0.0
	unit["omen_multiplier"] = 1.0
	unit["omen_duration"] = 0.0
	unit["fate_bonus"] = 1.0
	unit["fate_guard"] = 0.0
	unit["storm_bounce_ratio"] = 0.0
	unit["storm_bounce_radius"] = 0.0
	match String(unit.get("pathway", "")):
		"tyrant":
			unit["slows"] = true
			unit["slow_strength"] = 0.82 if sequence >= 9 else (0.76 if sequence >= 8 else 0.70)
			unit["slow_duration"] = 0.85 if sequence >= 9 else (0.95 if sequence >= 8 else 1.10)
			if sequence <= 7:
				unit["storm_bounce_ratio"] = 0.30
				unit["storm_bounce_radius"] = 50.0
				unit["range_tiles"] = 1.4
		"visionary":
			unit["slows"] = false
			unit["focus_bonus"] = 1.15 if sequence >= 9 else (1.35 if sequence >= 8 else 1.55)
			unit["focus_exposure"] = 1.10 if sequence >= 9 else (1.18 if sequence >= 8 else 1.25)
			unit["focus_exposure_duration"] = 0.9 if sequence >= 9 else (1.0 if sequence >= 8 else 1.2)
			unit["calm_aura"] = 0.04 if sequence >= 9 else (0.08 if sequence >= 8 else 0.12)
			unit["suppression_discount"] = 0 if sequence >= 9 else (2 if sequence >= 8 else 4)
		"red_priest":
			unit["slows"] = false
			unit["execute_threshold"] = 0.35 if sequence >= 9 else (0.42 if sequence >= 8 else 0.50)
			unit["execute_bonus"] = 1.75 if sequence >= 9 else (1.85 if sequence >= 8 else 2.00)
			if sequence <= 7:
				unit["flame_burst_ratio"] = 0.35
				unit["flame_burst_radius"] = 52.0
		"justiciar":
			unit["slows"] = false
			unit["madness_bonus"] = 1.35 if sequence >= 9 else (1.50 if sequence >= 8 else 1.65)
			unit["verdict_exposure"] = 1.08 if sequence >= 9 else (1.14 if sequence >= 8 else 1.20)
			unit["verdict_exposure_duration"] = 0.9 if sequence >= 9 else (1.0 if sequence >= 8 else 1.2)
			if sequence <= 7:
				unit["splash_ratio"] = 0.35
				unit["splash_radius"] = 54.0
			else:
				unit["splash_ratio"] = 0.0
				unit["splash_radius"] = 0.0
		"fool":
			unit["slows"] = false
			unit["omen_multiplier"] = 1.18 if sequence >= 9 else (1.28 if sequence >= 8 else 1.38)
			unit["omen_duration"] = 0.9 if sequence >= 9 else (1.05 if sequence >= 8 else 1.20)
			unit["fate_bonus"] = 1.0 if sequence >= 9 else (1.08 if sequence >= 8 else 1.18)
			unit["fate_guard"] = 0.0 if sequence >= 9 else (0.02 if sequence >= 8 else 0.04)
