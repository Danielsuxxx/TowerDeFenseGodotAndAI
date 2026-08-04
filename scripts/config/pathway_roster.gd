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
		"name": "水手",
		"pathway": "tyrant",
		"pathway_label": "暴君",
		"silhouette": "sailor",
		"color": Color("#3d8fad"),
		"sequence_names": {9: "水手", 8: "暴怒之民", 7: "航海家", 6: "风眷者", 5: "海洋歌者", 4: "灾难主祭", 3: "海王", 2: "天灾", 1: "雷神", 0: "暴君"},
		"role_texts": {
			9: "风暴淬炼的守卫，在锚点附近拖慢来犯者的节奏。",
			8: "暴怒加身的破阵者，将近身压力化为更重的钳制。",
			7: "远航风暴卫，以风暴之势鞭打聚集的来犯者。"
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
		"role_text": "风暴淬炼的守卫，在锚点附近拖慢来犯者的节奏。"
	},
	{
		"id": "CARD_MINDREADER_S9",
		"name": "观众",
		"pathway": "visionary",
		"pathway_label": "空想家",
		"silhouette": "reader",
		"color": Color("#80c6c6"),
		"sequence_names": {9: "观众", 8: "读心者", 7: "心理医生", 6: "催眠师", 5: "梦境行者", 4: "操纵师", 3: "织梦人", 2: "洞察者", 1: "作家", 0: "空想家"},
		"role_texts": {
			9: "读取威胁意图，引导同伴痛击最危险的目标。",
			8: "联结心智，让同伴更快转向、集火更深。",
			7: "稳住同伴心神，降低镇压失控的代价。"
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
		"role_text": "读取威胁意图，引导同伴痛击最危险的目标。"
	},
	{
		"id": "CARD_HUNTER_S9",
		"name": "猎人",
		"pathway": "red_priest",
		"pathway_label": "红祭司",
		"silhouette": "hunter",
		"color": Color("#c86f58"),
		"sequence_names": {9: "猎人", 8: "挑衅者", 7: "纵火家", 6: "阴谋家", 5: "收割者", 4: "铁血骑士", 3: "战争主教", 2: "天气术士", 1: "征服者", 0: "红祭司"},
		"role_texts": {
			9: "伏击收割者，在来犯者突破前处决残血。",
			8: "挑衅全场自乱阵脚，专吃走散的猎物。",
			7: "将击杀与压迫化作飞溅的爆焰清场。"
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
		"role_text": "伏击收割者，在来犯者突破前处决残血。"
	},
	{
		"id": "CARD_JUDGE_S9",
		"name": "仲裁人",
		"pathway": "justiciar",
		"pathway_label": "审判者",
		"silhouette": "judge",
		"color": Color("#dec67a"),
		"sequence_names": {9: "仲裁人", 8: "治安官", 7: "审讯者", 6: "法官", 5: "惩戒骑士", 4: "律令法师", 3: "混乱猎手", 2: "平衡者", 1: "秩序之手", 0: "审判者"},
		"role_texts": {
			9: "维系锚点秩序，对失控者痛加惩处。",
			8: "标记违法者，让同伴的追猎与揭露更可靠。",
			7: "逼迫招供，揭露集群并荡开裁决余波。"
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
		"role_text": "维系锚点秩序，对失控者痛加惩处。"
	},
	{
		"id": "CARD_DIVINER_S9",
		"name": "占卜家",
		"pathway": "fool",
		"pathway_label": "愚者",
		"silhouette": "diviner",
		"color": Color("#aa91d1"),
		"sequence_names": {9: "占卜家", 8: "小丑", 7: "魔术师", 6: "无面人", 5: "秘偶大师", 4: "诡法师", 3: "古代学者", 2: "奇迹师", 1: "诡秘侍者", 0: "愚者"},
		"role_texts": {
			9: "占卜下一条危险的来路，标记它以利了断。",
			8: "以误导与从容防止防线在恐慌中崩溃。",
			7: "把读兆化为真实的战场戏法与扭转命运的布置。"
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
		"role_text": "占卜下一条危险的来路，标记它以利了断。"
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
