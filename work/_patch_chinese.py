"""Batch-Chinese localization patch for MyTowerDefense UI/advisor/wave/roster texts."""
from pathlib import Path

ROOT = Path(r"C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense")


def patch(rel: str, pairs: list[tuple[str, str]]) -> None:
    p = ROOT / rel
    t = p.read_text(encoding="utf-8-sig")
    for old, new in pairs:
        if old not in t:
            assert new in t, f"{rel}: missing: {old[:60]}"
            continue
        t = t.replace(old, new)
    p.write_text(t, encoding="utf-8")
    print("patched", rel)


patch("scripts/services/wave_preview_service.gd", [
    ('"fog_zombie": "Fog Zombies",', '"fog_zombie": "雾行尸",'),
    ('"mirror_wraith": "Mirror Wraiths",', '"mirror_wraith": "镜魅",'),
    ('"iron_abomination": "Iron Abominations",', '"iron_abomination": "铁孽",'),
    ('"corruption_preacher": "Corruption Preachers",', '"corruption_preacher": "腐蚀传教士",'),
    ('"ritual_berserker": "Ritual Berserker"', '"ritual_berserker": "仪式狂徒"'),
    ('return "%s Deploy early coverage. This wave is about handling numbers." % route_hint',
     'return "%s 尽早铺开覆盖。这一波重在处理数量。" % route_hint'),
    ('return "%s Keep focus pressure ready. Faster threats are entering the field." % route_hint',
     'return "%s 保持集火手段就绪。更快的威胁正在入场。" % route_hint'),
    ('return "%s Promote before starting if possible. Durable targets are coming." % route_hint',
     'return "%s 条件允许就先升序列。高耐久目标正在逼近。" % route_hint'),
    ('return "%s Save spirit for pressure control. A corruption threat is mixed in." % route_hint',
     'return "%s 预留灵性应对控制。这一波混着腐蚀威胁。" % route_hint'),
    ('return "%s Hold suppression spirit and finish power. A ritual berserker anchors this wave." % route_hint',
     'return "%s 留好镇压灵性和收割火力。仪式狂徒镇在这波队尾。" % route_hint'),
    ('return "%s Deploy for coverage before starting the wave." % route_hint',
     'return "%s 开波前先铺开覆盖。" % route_hint'),
    ('return "%s Prepare your board before starting the wave." % route_hint',
     'return "%s 开波前先整理好棋盘。" % route_hint'),
])

patch("scripts/services/prepare_advisor_service.gd", [
    ('"title": "Spirit reserve under pressure",\n\t\t\t"body": "Boss or control pressure is coming. A reserve for suppression may matter more than one more rushed deploy."',
     '"title": "灵性储备告急",\n\t\t\t"body": "Boss 或控制压力将至。留一笔镇压储备，可能比仓促多放一塔更救命。"'),
    ('"title": "Formation stable",\n\t\t"body": "The board is online. Use this window to read the next wave and adjust at your pace."',
     '"title": "阵型稳定",\n\t\t"body": "棋盘已铺开。利用这个窗口读懂下一波，从容调整。"'),
    ('"title": "Promotion window: %s" % String(unit.get("name", "unit")),',
     '"title": "晋升窗口：%s" % String(unit.get("name", "单位")),'),
    ('"body": "%s in %s has a timely upgrade window before %s pressure arrives." % [String(unit.get("name", "unit")), slot_id, _enemy_label(dominant_enemy_id)]',
     '"body": "%s 在 %s 有一个恰逢其时的晋升窗口，赶在%s压力到达之前。" % [String(unit.get("name", "单位")), slot_id, _enemy_label(dominant_enemy_id)]'),
    ('"title": "Intercept line looks thin",', '"title": "拦截线单薄",'),
    ('"body": "%s would reinforce the intercept ring before %s hits the board." % [String(card.get("name", "unit")), route_label]',
     '"body": "%s 可以补强拦截环，赶在%s压上棋盘之前。" % [String(card.get("name", "单位")), route_label]'),
    ('"title": "A flank angle is still open",', '"title": "侧翼空门未补",'),
    ('"body": "%s can take a side-hit lane and cash in on weakened enemies instead of standing in the plain front." % String(card.get("name", "unit"))',
     '"body": "%s 可以走侧击位收割残血，而不是站在正面硬顶。" % String(card.get("name", "单位"))'),
    ('"title": "The center weave is unused",', '"title": "中路编织位闲置",'),
    ('"body": "%s would turn the middle crossing into a real control layer instead of leaving both routes to merge for free." % String(card.get("name", "unit"))',
     '"body": "%s 能让中路汇合口变成真正的控制层，而不是放任两路免费合流。" % String(card.get("name", "单位"))'),
    ('"title": "Fast pressure incoming",', '"title": "快速压力逼近",'),
    ('"body": "%s would improve focus fire and cleanup against the next fast wave from %s." % [String(card.get("name", "unit")), route_label]',
     '"body": "%s 能提升集火与收尾效率，应对来自%s的下一波快攻。" % [String(card.get("name", "单位")), route_label]'),
    ('"title": "North pressure wants a side answer",', '"title": "北路压力需要侧翼解法",'),
    ('"body": "%s can punish the faster upper-lane merge better from a flank or weave lane than from a plain back slot." % String(card.get("name", "unit"))',
     '"body": "%s 从侧翼或编织位惩罚上路快速合流，比窝在后排更有效。" % String(card.get("name", "单位"))'),
    ('"title": "South pressure wants the center weave",', '"title": "南路压力呼唤中路编织",'),
    ('"body": "%s would matter more in the center crossing, where the heavier lower-lane push finally compresses toward the anchor." % String(card.get("name", "unit"))',
     '"body": "%s 放在中路汇合口价值更大——下路重装推进最终都会压向锚点。" % String(card.get("name", "单位"))'),
    ('"title": "Boss pressure incoming",', '"title": "Boss 压力逼近",'),
    ('"body": "%s would add finish power or control before the boss wave starts." % String(card.get("name", "unit"))',
     '"body": "%s 能在 Boss 波开之前补上收割或控制。" % String(card.get("name", "单位"))'),
    ('"title": "Anchor ward is exposed",', '"title": "锚点卫戍空虚",'),
    ('"body": "%s would stabilize the anchor side before %s pressure lands." % [String(card.get("name", "unit")), route_label]',
     '"body": "%s 能稳住锚点一侧，赶在%s压力落下之前。" % [String(card.get("name", "单位")), route_label]'),
    ('"title": "Rear support is light",', '"title": "后排支援不足",'),
    ('"body": "%s would strengthen focus, omen, or cleanup behind the intercept line." % String(card.get("name", "unit"))',
     '"body": "%s 能加强拦截线身后的集火、预兆或收尾。" % String(card.get("name", "单位"))'),
    ('"title": "Board still has unexplored shape",', '"title": "棋盘仍有未尽之形",'),
    ('"body": "You still have room to widen the board across front, flank, weave, and anchor duties before the next wave begins."',
     '"body": "下一波开始前，你在前场、侧翼、编织和锚点卫戍上都还有铺开空间。"'),
    ('"fog_zombie":\n\t\t\treturn "swarm"', '"fog_zombie":\n\t\t\treturn "群怪"'),
    ('"mirror_wraith":\n\t\t\treturn "fast"', '"mirror_wraith":\n\t\t\treturn "快速"'),
    ('"iron_abomination":\n\t\t\treturn "durable"', '"iron_abomination":\n\t\t\treturn "高耐久"'),
    ('"corruption_preacher":\n\t\t\treturn "control"', '"corruption_preacher":\n\t\t\treturn "控制"'),
    ('"ritual_berserker":\n\t\t\treturn "boss"', '"ritual_berserker":\n\t\t\treturn "Boss"'),
    ('return "enemy"', 'return "敌方"'),
])

patch("scripts/ui/main_hud_renderer.gd", [
    ('"Sequence Defense"', '"失控序列"'),
    ('"%s | %s" % [MainUiText.phase_label(session.phase), MainUiText.phase_hint(session.phase)]',
     '"%s | %s" % [MainUiText.phase_label(session.phase), MainUiText.phase_hint(session.phase)]'),
    ('"Wave %d/%d" % [session.wave, GameSession.WAVE_DEFINITIONS.size()]',
     '"波次 %d/%d" % [session.wave, GameSession.WAVE_DEFINITIONS.size()]'),
    ('"Spirit %03d" % session.current_spirit', '"灵性 %03d" % session.current_spirit'),
    ('var intro_text: String = "Incoming in %.1fs" % intro_age if intro_age > 0.0 else String(state["focus_text"])',
     'var intro_text: String = "来袭倒计时 %.1f 秒" % intro_age if intro_age > 0.0 else String(state["focus_text"])'),
    ('"Spawn %d/%d  Alive %d" % [int(state["wave_spawned"]), int(state["wave_total"]), int(state["alive"])]',
     '"现身 %d/%d  在场 %d" % [int(state["wave_spawned"]), int(state["wave_total"]), int(state["alive"])]'),
    ('"Kills %d  Leaks %d  Suppressed %d  Anchor %d/%d" % [int(state["wave_killed"]), int(state["wave_leaked"]), int(state["wave_suppressed"]), session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY]',
     '"击杀 %d  漏怪 %d  镇压 %d  锚点 %d/%d" % [int(state["wave_killed"]), int(state["wave_leaked"]), int(state["wave_suppressed"]), session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY]'),
    ('"Wave summary"', '"波次结算"'),
    ('"Anchor %d/%d" % [session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY]',
     '"锚点 %d/%d" % [session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY]'),
    ('"Hand %d/5" % session.hand.size()', '"手牌 %d/5" % session.hand.size()'),
    ('"Deploy: 30 spirit"', '"部署：30 灵性"'),
    ('"Selected"', '"已选中"'),
    ('"Anchor integrity: %d / %d" % [session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY]',
     '"锚点完整度：%d / %d" % [session.anchor_integrity, GameSession.INITIAL_ANCHOR_INTEGRITY]'),
])

patch("scripts/config/wave_plan_catalog.gd", [
    ('"intent_title": "Front test",', '"intent_title": "锋线试探",'),
    ('"intent_hint": "The opening mix pairs swarm bodies with a few fast intruders. A plain damage line will usually feel late."',
     '"intent_hint": "开局是群怪混编少量快客。一条单薄的伤害线通常会觉得来不及。"'),
    ('"intent_title": "Flank test",', '"intent_title": "侧翼试探",'),
    ('"intent_hint": "Fast flank pressure now comes with one control piece. Side cleanup and backline reading should matter more."',
     '"intent_hint": "快速侧压这次带着一名控制手。侧路收尾和后排读局会更关键。"'),
    ('"intent_title": "Weave test",', '"intent_title": "编织试探",'),
    ('"intent_hint": "The middle crossing matters now. Heavy pressure should not be allowed to merge for free."',
     '"intent_hint": "中路汇合口开始要命了。别让重装压力免费合流。"'),
    ('"intent_title": "Anchor test",', '"intent_title": "锚点终考",'),
    ('"intent_hint": "Save enough anchor-side control and suppression for the final compressing push."',
     '"intent_hint": "为最后这波压缩推进，留足锚点侧的控制与镇压手段。"'),
])

patch("scripts/config/battlefield_layout.gd", [
    ('"INTERCEPT": "FRONT",', '"INTERCEPT": "前场",'),
    ('"FLANK": "FLANK",', '"FLANK": "侧翼",'),
    ('"WEAVE": "WEAVE",', '"WEAVE": "编织",'),
    ('"REAR": "REAR",', '"REAR": "后场",'),
    ('"ANCHOR": "ANCHOR"', '"ANCHOR": "锚点"'),
    ('"ground": "GROUND",', '"ground": "地面",'),
    ('"highground": "HIGH"', '"highground": "高地"'),
    ('0: {"label": "North pressure", "kind": "north_pressure", "hint": "Upper breach turns inward before the anchor lane.", "tint": Color(0.53, 0.78, 0.84, 0.34)},',
     '0: {"label": "北路压力", "kind": "north_pressure", "hint": "上路破口在锚点巷道前向内折入。", "tint": Color(0.53, 0.78, 0.84, 0.34)},'),
    ('1: {"label": "South pressure", "kind": "south_pressure", "hint": "Lower breach mirrors the upper lane and merges late.", "tint": Color(0.72, 0.52, 0.84, 0.34)}',
     '1: {"label": "南路压力", "kind": "south_pressure", "hint": "下路破口与上路镜像，较晚才合流。", "tint": Color(0.72, 0.52, 0.84, 0.34)}'),
])

print("ALL DONE")
