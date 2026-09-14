extends RefCounted
class_name MainUiText

## 全部界面文案（中文，诡秘之主术语体系）。
## 术语口径：灵性=spirit，锚点=anchor，失控=madness，途径=pathway，序列=sequence。

static func phase_label(phase: Variant) -> String:
	match phase:
		GameSession.PREPARE:
			return "准备"
		GameSession.COMBAT:
			return "交战"
		GameSession.WAVE_CLEAR:
			return "整补"
		GameSession.VICTORY:
			return "胜利"
		GameSession.DEFEAT:
			return "败北"
	return str(phase)

static func phase_hint(phase: Variant) -> String:
	match phase:
		GameSession.PREPARE:
			return "部署非凡者，准备下一波"
		GameSession.COMBAT:
			return "锁定高威胁目标，守住锚点"
		GameSession.WAVE_CLEAR:
			return "重整防线，迎接下一次涨潮"
		GameSession.VICTORY:
			return "四波尽数平定"
		GameSession.DEFEAT:
			return "锚点已经破碎"
	return ""

static func primary_action_label(phase: Variant) -> String:
	match phase:
		GameSession.PREPARE:
			return "开始波次"
		GameSession.WAVE_CLEAR:
			return "继续"
		GameSession.VICTORY, GameSession.DEFEAT:
			return "重开"
	return "行动"

static func action_label(action_id: String) -> String:
	match action_id:
		"promote":
			return "升序列"
		"sell":
			return "卖出"
		"suppress":
			return "镇压 20"
		"restart":
			return "重开"
	return action_id

static func suppress_action_label(cost: int) -> String:
	return "镇压 %d" % cost

static func feedback_need_unit_for_promote() -> String:
	return "先选中一名已部署的非凡者，再升序列。"

static func feedback_need_unit_for_sell() -> String:
	return "先选中一名已部署的非凡者，再卖出。"

static func feedback_cannot_suppress() -> String:
	return "没有可镇压的失控体，或灵性不足。"

static func suppress_popup() -> String:
	return "镇压"

static func spawn_popup() -> String:
	return "现身"

static func restart_feedback() -> String:
	return "对局已重开。重新部署，迎战下一波。"

static func wave_start_feedback(wave: int) -> String:
	return "第 %d 波来袭。雾中的东西正逼近锚点。" % wave

static func wave_start_intent_feedback(wave: int, intent_title: String, intent_hint: String) -> String:
	if intent_title.is_empty() and intent_hint.is_empty():
		return wave_start_feedback(wave)
	if intent_hint.is_empty():
		return "第 %d 波：%s。" % [wave, intent_title]
	return "第 %d 波：%s。%s" % [wave, intent_title, intent_hint]

static func enemy_label(enemy_id: String) -> String:
	const NAMES := {
		"fog_zombie": "雾行尸",
		"mirror_wraith": "镜魅",
		"iron_abomination": "铁孽",
		"corruption_preacher": "腐蚀传教士",
		"ritual_berserker": "仪式狂徒"
	}
	if enemy_id.begins_with("madness_"):
		return "失控体"
	return String(NAMES.get(enemy_id, enemy_id))

static func focus_feedback(enemy_id: String) -> String:
	return "集火目标锁定：%s。附近非凡者将优先攻击它。" % enemy_label(enemy_id)

static func card_selected_feedback(card_name: String) -> String:
	return "已选 %s。点击空格位即可部署。" % card_name

static func hud_default_prepare_prompt() -> String:
	return "先选手牌，再点空格位。"

static func hud_default_combat_prompt() -> String:
	return "点击敌人进行集火。"

static func hud_card_brief(card: Dictionary) -> String:
	return "手牌：%s | %s | 部署 30 | %s" % [String(card.get("name", "")), pathway_label(card), role_summary(card)]

static func hud_unit_brief(unit: Dictionary, preview: Dictionary) -> String:
	var detail := "单位：%s | %s %s" % [String(unit.get("name", "")), pathway_label(unit), sequence_label(unit)]
	if not preview.is_empty():
		detail += " | 升序列 %d | 失控率 %d%%" % [int(preview.get("cost", 0)), int(round(float(preview.get("rate", 0.0)) * 100.0))]
	return detail

static func hud_focus_brief(enemy_id: String, pressure_label: String) -> String:
	if pressure_label.is_empty():
		return "集火：%s" % enemy_label(enemy_id)
	return "集火：%s | %s" % [enemy_label(enemy_id), pressure_label]

static func hud_prepare_advice(advice: Dictionary) -> String:
	var title := String(advice.get("title", "")).strip_edges()
	var body := String(advice.get("body", "")).strip_edges()
	if title.is_empty():
		return compact_hud_message(body, 78)
	if body.is_empty():
		return compact_hud_message(title, 78)
	return compact_hud_message("%s：%s" % [title, body], 78)

static func compact_hud_message(text: String, max_chars: int = 78) -> String:
	var cleaned := text.replace("\n", " ").strip_edges()
	while cleaned.find("  ") >= 0:
		cleaned = cleaned.replace("  ", " ")
	if cleaned.length() <= max_chars:
		return cleaned
	return "%s…" % cleaned.substr(0, max_chars - 1).rstrip(" ,.;:|")

static func madness_spawn_feedback(unit_name: String) -> String:
	return "%s 失控了，化为疯狂体，正朝锚点爬去。" % unit_name

static func madness_spawn_popup(pathway_label: String) -> String:
	return "%s逆转化" % pathway_label

static func promotion_feedback(from_name: String, to_name: String, risk_percent: int) -> String:
	return "%s 晋升为 %s。失控率 %d%%。" % [from_name, to_name, risk_percent]

static func promotion_popup(to_name: String) -> String:
	return "晋升：%s" % to_name

static func madness_promotion_feedback(from_name: String, to_name: String, risk_percent: int) -> String:
	return "%s 试图晋升 %s，在 %d%% 的风险下失控了。" % [from_name, to_name, risk_percent]

static func spirit_popup(reward: int) -> String:
	return "+%d 灵性" % reward

static func anchor_damage_popup() -> String:
	return "锚点 -1"

static func anchor_hit_feedback(intent_title: String) -> String:
	if intent_title.is_empty():
		return "锚点受击。当前防线正在渗漏。"
	return "锚点在「%s」中受击。当前防线正在渗漏。" % intent_title

static func anchor_label() -> String:
	return "现实锚点"

static func focus_marker() -> String:
	return "集火"

static func wave_summary(wave: int, killed: int, leaked: int, suppressed: int, spirit_gained: int, clear_reward: int) -> String:
	if suppressed > 0:
		return "第 %d 波平定：击杀 %d，漏怪 %d，镇压 %d，灵性 +%d，清波 +%d。" % [wave, killed, leaked, suppressed, spirit_gained, clear_reward]
	return "第 %d 波平定：击杀 %d，漏怪 %d，灵性 +%d，清波 +%d。" % [wave, killed, leaked, spirit_gained, clear_reward]

static func wave_preview_title(preview: Dictionary) -> String:
	return "下一波 %d | %d 个威胁 | %s" % [int(preview.get("wave", 0)), int(preview.get("total", 0)), String(preview.get("route_label", "压力"))]

static func wave_preview_body(preview: Dictionary) -> String:
	var intent_title := String(preview.get("intent_title", ""))
	var headline := String(preview.get("headline", ""))
	if intent_title.is_empty():
		return headline
	return "%s | %s" % [intent_title, headline]

static func wave_preview_hint(preview: Dictionary) -> String:
	var intent_hint := String(preview.get("intent_hint", ""))
	var pressure_hint := String(preview.get("pressure_hint", ""))
	if intent_hint.is_empty():
		return pressure_hint
	if pressure_hint.is_empty():
		return intent_hint
	return "%s %s" % [intent_hint, pressure_hint]

static func prepare_advice_title(advice: Dictionary) -> String:
	return String(advice.get("title", ""))

static func prepare_advice_body(advice: Dictionary) -> String:
	return String(advice.get("body", ""))

static func defeat_summary(wave: int, killed: int, leaked: int) -> String:
	return "第 %d 波失守：击杀 %d，漏怪 %d，锚点破碎。" % [wave, killed, leaked]

static func focus_text_none() -> String:
	return "未选定集火目标"

static func focus_text_enemy(enemy_id: String) -> String:
	return "集火目标：%s" % enemy_label(enemy_id)

static func combat_pressure_text(pressure_label: String, alive: int) -> String:
	if pressure_label.is_empty():
		return "压力读数不可用"
	return "压力：%s | 在场 %d" % [pressure_label, alive]

static func role_summary(card: Dictionary) -> String:
	return String(card.get("role_text", ""))

## 站位建议：近战/阻挡型宜低地前排，远程宜高地后排
static func surface_hint(card: Dictionary) -> String:
	var preferred := String(card.get("preferred_surface", "ground"))
	if preferred == "highground":
		return "宜放：高地（远程狙击）"
	var role := String(card.get("combat_role", ""))
	if role == "melee" or int(card.get("block_count", 0)) > 0:
		return "宜放：低地（前排拦截）"
	return "宜放：低地（近场压制）"

## 卡牌只陈述职责，不替玩家给出地形最优解。
static func combat_role_hint(card: Dictionary) -> String:
	var role := String(card.get("combat_role", ""))
	var blocks := int(card.get("block_count", 0))
	if role == "ranged":
		return "远程/阻%d" % blocks
	return "近战/阻%d" % blocks

static func pathway_label(card: Dictionary) -> String:
	return String(card.get("pathway_label", card.get("pathway", "")))

static func sequence_label(card: Dictionary) -> String:
	return "序列%d" % int(card.get("sequence", 9))

static func pathway_glyph(card: Dictionary) -> String:
	match String(card.get("pathway", "")):
		"tyrant":
			return "风暴"
		"visionary":
			return "心灵"
		"red_priest":
			return "战争"
		"justiciar":
			return "秩序"
		"fool":
			return "命运"
	return ""

static func result_title(victory: bool) -> String:
	return "守住了" if victory else "锚点破碎"

static func result_subtitle(victory: bool) -> String:
	return "四波雾潮尽数退去。" if victory else "现实锚点在雾中熄灭。"
