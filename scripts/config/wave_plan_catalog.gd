class_name WavePlanCatalog
extends RefCounted

const WAVE_DEFINITIONS: Array[Dictionary] = [
	{
		"intent_id": "front_test",
		"intent_title": "锋线试探",
		"intent_hint": "开局是群怪混编少量快客。一条单薄的伤害线通常会觉得来不及。",
		"entries": [
			{"id": "fog_zombie", "count": 7, "routes": [0, 0, 1, 0, 1, 0, 1]},
			{"id": "mirror_wraith", "count": 3, "routes": [0, 0, 1]}
		]
	},
	{
		"intent_id": "flank_test",
		"intent_title": "侧翼试探",
		"intent_hint": "快速侧压这次带着一名控制手。侧路收尾和后排读局会更关键。",
		"entries": [
			{"id": "mirror_wraith", "count": 4, "routes": [0, 0, 1, 0]},
			{"id": "fog_zombie", "count": 5, "routes": [1, 0, 1, 1, 0]},
			{"id": "corruption_preacher", "count": 1, "routes": [1]}
		]
	},
	{
		"intent_id": "weave_test",
		"intent_title": "编织试探",
		"intent_hint": "中路汇合口开始要命了。别让重装压力免费合流。",
		"entries": [
			{"id": "fog_zombie", "count": 4, "routes": [0, 1, 1, 0]},
			{"id": "iron_abomination", "count": 2, "routes": [1, 1]},
			{"id": "corruption_preacher", "count": 1, "routes": [1]}
		]
	},
	{
		"intent_id": "anchor_test",
		"intent_title": "锚点终考",
		"intent_hint": "为最后这波压缩推进，留足锚点侧的控制与镇压手段。",
		"entries": [
			{"id": "fog_zombie", "count": 6, "routes": [0, 1, 0, 1, 1, 0]},
			{"id": "mirror_wraith", "count": 3, "routes": [0, 0, 1]},
			{"id": "corruption_preacher", "count": 1, "routes": [1]},
			{"id": "ritual_berserker", "count": 1, "routes": [1]}
		]
	}
]
