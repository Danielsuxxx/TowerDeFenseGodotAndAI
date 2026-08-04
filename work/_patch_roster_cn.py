"""Localize pathway_roster (cards) and add enemy display names."""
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


patch("scripts/config/pathway_roster.gd", [
    ('"name": "Sailor",', '"name": "水手",'),
    ('"pathway_label": "Tyrant",', '"pathway_label": "暴君",'),
    ('"sequence_names": {9: "Sailor", 8: "Folk of Rage", 7: "Seafarer", 6: "Wind-blessed", 5: "Ocean Songster", 4: "Cataclysmic Interrer", 3: "Sea King", 2: "Calamity", 1: "Thunder God", 0: "Tyrant"}',
     '"sequence_names": {9: "水手", 8: "暴怒之民", 7: "航海家", 6: "风眷者", 5: "海洋歌者", 4: "灾难主祭", 3: "海王", 2: "天灾", 1: "雷神", 0: "暴君"}'),
    ('9: "Storm-hardened defender that drags intruders off tempo near the anchor.",',
     '9: "风暴淬炼的守卫，在锚点附近拖慢来犯者的节奏。",'),
    ('8: "Rage-charged breaker that turns close pressure into heavier control.",',
     '8: "暴怒加身的破阵者，将近身压力化为更重的钳制。",'),
    ('7: "Seafaring stormguard that lashes clustered intruders with storm pressure."',
     '7: "远航风暴卫，以风暴之势鞭打聚集的来犯者。"'),
    ('"role_text": "Storm-hardened defender that drags intruders off tempo near the anchor."',
     '"role_text": "风暴淬炼的守卫，在锚点附近拖慢来犯者的节奏。"'),

    ('"name": "Spectator",', '"name": "观众",'),
    ('"pathway_label": "Visionary",', '"pathway_label": "空想家",'),
    ('"sequence_names": {9: "Spectator", 8: "Telepathist", 7: "Psychiatrist", 6: "Hypnotist", 5: "Dreamwalker", 4: "Manipulator", 3: "Dream Weaver", 2: "Discerner", 1: "Author", 0: "Visionary"}',
     '"sequence_names": {9: "观众", 8: "读心者", 7: "心理医生", 6: "催眠师", 5: "梦境行者", 4: "操纵师", 3: "织梦人", 2: "洞察者", 1: "作家", 0: "空想家"}'),
    ('9: "Reads threat intent and helps allies punish the most dangerous target.",',
     '9: "读取威胁意图，引导同伴痛击最危险的目标。",'),
    ('8: "Links minds so allies retarget faster and focus pressure deepens.",',
     '8: "联结心智，让同伴更快转向、集火更深。",'),
    ('7: "Steadies allied minds and lowers the cost of suppressing madness."',
     '7: "稳住同伴心神，降低镇压失控的代价。"'),
    ('"role_text": "Reads threat intent and helps allies punish the most dangerous target."',
     '"role_text": "读取威胁意图，引导同伴痛击最危险的目标。"'),

    ('"name": "Hunter",', '"name": "猎人",'),
    ('"pathway_label": "Red Priest",', '"pathway_label": "红祭司",'),
    ('"sequence_names": {9: "Hunter", 8: "Provoker", 7: "Pyromaniac", 6: "Conspirer", 5: "Reaper", 4: "Iron-blooded Knight", 3: "War Bishop", 2: "Weather Warlock", 1: "Conqueror", 0: "Red Priest"}',
     '"sequence_names": {9: "猎人", 8: "挑衅者", 7: "纵火家", 6: "阴谋家", 5: "收割者", 4: "铁血骑士", 3: "战争主教", 2: "天气术士", 1: "征服者", 0: "红祭司"}'),
    ('9: "Ambush finisher that executes weakened intruders before they break through.",',
     '9: "伏击收割者，在来犯者突破前处决残血。",'),
    ('8: "Provokes the field into worse spacing and capitalizes on staggered prey.",',
     '8: "挑衅全场自乱阵脚，专吃走散的猎物。",'),
    ('7: "Turns kills and pressure into splashing fireburst clear."',
     '7: "将击杀与压迫化作飞溅的爆焰清场。"'),
    ('"role_text": "Ambush finisher that executes weakened intruders before they break through."',
     '"role_text": "伏击收割者，在来犯者突破前处决残血。"'),

    ('"name": "Arbiter",', '"name": "仲裁人",'),
    ('"pathway_label": "Justiciar",', '"pathway_label": "审判者",'),
    ('"sequence_names": {9: "Arbiter", 8: "Sheriff", 7: "Interrogator", 6: "Judge", 5: "Disciplinary Paladin", 4: "Imperative Mage", 3: "Chaos Hunter", 2: "Balancer", 1: "Hand of Order", 0: "Justiciar"}',
     '"sequence_names": {9: "仲裁人", 8: "治安官", 7: "审讯者", 6: "法官", 5: "惩戒骑士", 4: "律令法师", 3: "混乱猎手", 2: "平衡者", 1: "秩序之手", 0: "审判者"}'),
    ('9: "Maintains order around the anchor and punishes madness intruders harder.",',
     '9: "维系锚点秩序，对失控者痛加惩处。",'),
    ('8: "Tags lawbreakers so allied pursuit and exposure become more reliable.",',
     '8: "标记违法者，让同伴的追猎与揭露更可靠。",'),
    ('7: "Forces confessions that expose clusters and ripple verdict damage."',
     '7: "逼迫招供，揭露集群并荡开裁决余波。"'),
    ('"role_text": "Maintains order around the anchor and punishes madness intruders harder."',
     '"role_text": "维系锚点秩序，对失控者痛加惩处。"'),

    ('"name": "Seer",', '"name": "占卜家",'),
    ('"pathway_label": "Fool",', '"pathway_label": "愚者",'),
    ('"sequence_names": {9: "Seer", 8: "Clown", 7: "Magician", 6: "Faceless", 5: "Marionettist", 4: "Bizarro Sorcerer", 3: "Scholar of Yore", 2: "Miracle Invoker", 1: "Attendant of Mysteries", 0: "Fool"}',
     '"sequence_names": {9: "占卜家", 8: "小丑", 7: "魔术师", 6: "无面人", 5: "秘偶大师", 4: "诡法师", 3: "古代学者", 2: "奇迹师", 1: "诡秘侍者", 0: "愚者"}'),
    ('9: "Divines the next dangerous approach and marks it for cleaner answers.",',
     '9: "占卜下一条危险的来路，标记它以利了断。",'),
    ('8: "Uses misdirection and poise to keep the line from collapsing under panic.",',
     '8: "以误导与从容防止防线在恐慌中崩溃。",'),
    ('7: "Turns omen-reading into real battlefield tricks and fate-twisting setup."',
     '7: "把读兆化为真实的战场戏法与扭转命运的布置。"'),
    ('"role_text": "Divines the next dangerous approach and marks it for cleaner answers."',
     '"role_text": "占卜下一条危险的来路，标记它以利了断。"'),
])

patch("scripts/ui/main_ui_text.gd", [
    ('static func focus_feedback(enemy_id: String) -> String:\n\treturn "集火目标锁定：%s。附近非凡者将优先攻击它。" % enemy_id',
     'static func enemy_label(enemy_id: String) -> String:\n\tconst NAMES := {\n\t\t"fog_zombie": "雾行尸",\n\t\t"mirror_wraith": "镜魅",\n\t\t"iron_abomination": "铁孽",\n\t\t"corruption_preacher": "腐蚀传教士",\n\t\t"ritual_berserker": "仪式狂徒"\n\t}\n\tif enemy_id.begins_with("madness_"):\n\t\treturn "失控体"\n\treturn String(NAMES.get(enemy_id, enemy_id))\n\nstatic func focus_feedback(enemy_id: String) -> String:\n\treturn "集火目标锁定：%s。附近非凡者将优先攻击它。" % enemy_label(enemy_id)'),
    ('static func hud_focus_brief(enemy_id: String, pressure_label: String) -> String:\n\tif pressure_label.is_empty():\n\t\treturn "集火：%s" % enemy_id\n\treturn "集火：%s | %s" % [enemy_id, pressure_label]',
     'static func hud_focus_brief(enemy_id: String, pressure_label: String) -> String:\n\tif pressure_label.is_empty():\n\t\treturn "集火：%s" % enemy_label(enemy_id)\n\treturn "集火：%s | %s" % [enemy_label(enemy_id), pressure_label]'),
    ('static func focus_text_enemy(enemy_id: String) -> String:\n\treturn "集火目标：%s" % enemy_id',
     'static func focus_text_enemy(enemy_id: String) -> String:\n\treturn "集火目标：%s" % enemy_label(enemy_id)'),
])

print("ALL DONE")
