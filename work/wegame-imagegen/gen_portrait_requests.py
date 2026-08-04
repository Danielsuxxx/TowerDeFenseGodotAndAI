"""生成 5 张卡牌立绘的请求文件：诡秘卡牌插画风格，半身像，与战场精灵同角色设定。"""
import json
from pathlib import Path

OUT = Path("work/wegame-imagegen/requests")
OUT.mkdir(parents=True, exist_ok=True)

STYLE = (
    "Occult tarot card illustration, bust portrait, dark moody palette, "
    "muted brass and deep teal rim light, swirling grey mist in background, "
    "painterly with pixel-art friendly clean shapes, no text, no border frame, "
    "square 1:1 composition, character centered, shoulders up."
)

SPECS = {
    "portrait_sailor": "A weathered young sailor of the Tyrant pathway, teal-blue coat, short grey-blue hair, holding a harpoon over his shoulder, stubborn expression.",
    "portrait_spectator": "A pale blonde spectator of the Visionary pathway, long white hair, violet eyes, elegant dark coat, calm knowing smile, one finger raised to lips.",
    "portrait_hunter": "A hunter of the Red Priest pathway, wide-brimmed black hat, dark red coat, sharp mocking grin, a flintlock pistol at his hip.",
    "portrait_arbiter": "An arbiter of the Justiciar pathway, silver-white hair, golden eyes, white-gold formal uniform, holding a balanced scale emblem, stern dignified face.",
    "portrait_seer": "A seer of the Fool pathway, black curly hair, deep blue-gray eyes, dark gray robe with silver threads, holding a crystal ball, mysterious gentle smile.",
}

for name, desc in SPECS.items():
    payload = {
        "model": "gemini-3-pro-image-preview",
        "messages": [{"role": "user", "content": f"{STYLE} {desc}"}],
        "modalities": ["image", "text"],
    }
    (OUT / f"{name}.json").write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
    print("wrote", name)
