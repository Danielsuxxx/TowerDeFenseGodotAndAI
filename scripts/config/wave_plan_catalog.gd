class_name WavePlanCatalog
extends RefCounted

const WAVE_DEFINITIONS: Array[Dictionary] = [
	{
		"intent_id": "front_test",
		"intent_title": "Front test",
		"intent_hint": "The opening mix pairs swarm bodies with a few fast intruders. A plain damage line will usually feel late.",
		"entries": [
			{"id": "fog_zombie", "count": 7, "routes": [0, 0, 1, 0, 1, 0, 1]},
			{"id": "mirror_wraith", "count": 3, "routes": [0, 0, 1]}
		]
	},
	{
		"intent_id": "flank_test",
		"intent_title": "Flank test",
		"intent_hint": "Fast flank pressure now comes with one control piece. Side cleanup and backline reading should matter more.",
		"entries": [
			{"id": "mirror_wraith", "count": 4, "routes": [0, 0, 1, 0]},
			{"id": "fog_zombie", "count": 5, "routes": [1, 0, 1, 1, 0]},
			{"id": "corruption_preacher", "count": 1, "routes": [1]}
		]
	},
	{
		"intent_id": "weave_test",
		"intent_title": "Weave test",
		"intent_hint": "The middle crossing matters now. Heavy pressure should not be allowed to merge for free.",
		"entries": [
			{"id": "fog_zombie", "count": 4, "routes": [0, 1, 1, 0]},
			{"id": "iron_abomination", "count": 2, "routes": [1, 1]},
			{"id": "corruption_preacher", "count": 1, "routes": [1]}
		]
	},
	{
		"intent_id": "anchor_test",
		"intent_title": "Anchor test",
		"intent_hint": "Save enough anchor-side control and suppression for the final compressing push.",
		"entries": [
			{"id": "fog_zombie", "count": 6, "routes": [0, 1, 0, 1, 1, 0]},
			{"id": "mirror_wraith", "count": 3, "routes": [0, 0, 1]},
			{"id": "corruption_preacher", "count": 1, "routes": [1]},
			{"id": "ritual_berserker", "count": 1, "routes": [1]}
		]
	}
]
