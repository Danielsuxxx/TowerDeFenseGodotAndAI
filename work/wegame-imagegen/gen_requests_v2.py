"""v2 精灵表请求：品红纯色背景（chroma-key 友好），替代假透明底。"""
import json
from pathlib import Path

OUT = Path("work/wegame-imagegen/requests_v2")
OUT.mkdir(parents=True, exist_ok=True)

STYLE = (
    "Pixel art character sprite sheet, 8 columns x 4 rows grid, each cell shows the same character "
    "in a walking animation cycle for one direction (row 1: facing down, row 2: facing left, "
    "row 3: facing right, row 4: facing up). 32x32 pixel art style scaled up, clean readable silhouette, "
    "dark occult fantasy, muted palette with brass and teal accents. "
    "CRITICAL: every cell has a SOLID FLAT VIVID MAGENTA background, uniform color #FF00FF, "
    "no gradient, no shadow cast on the background, no border lines between cells. "
    "Character must not contain any magenta or pink-magenta colors."
)

CHARACTERS = {
    "unit_sailor": "A weathered young sailor: teal-blue coat, short grey-blue hair, single harpoon in hand, stubborn stance.",
    "unit_spectator": "A pale spectator: long white hair, violet eyes, dark elegant coat, calm observing pose, one hand raised with faint violet psy glow.",
    "unit_hunter": "A hunter: wide-brimmed black hat, dark red coat, flintlock pistol in hand, mocking confident stance.",
    "unit_arbiter": "An arbiter: silver-white hair, golden eyes, white-gold formal uniform, holding a small balanced scale, stern posture.",
    "unit_seer": "A seer: black curly hair, dark gray robe with silver threads, holding a glowing crystal ball, mysterious poise.",
    "enemy_fog_zombie": "A shambling fog zombie: pale grey-green skin, tattered grey clothes, hollow eyes, arms hanging low, slow undead walk.",
    "enemy_mirror_wraith": "A mirror wraith: floating ghostly figure, body of cracked mirror shards and white mist, no legs, eerie glow.",
    "enemy_iron_abomination": "An iron abomination: hulking construct of rusted iron plates and rivets, furnace glow in chest cavity, heavy slow steps.",
    "enemy_corruption_preacher": "A corruption preacher: tall figure in deep crimson-black robe, cracked tall mitre, holding a smoking censer, gliding walk.",
    "enemy_ritual_berserker": "A ritual berserker: massive muscular figure with bone mask and red war paint, huge cleaver dragged behind, menacing stomp.",
    "enemy_madness_unit": "A corrupted beyonderspawn: twisted humanoid of dark violet flesh with glowing cyan cracks, spasming unnatural movement.",
}

for name, desc in CHARACTERS.items():
    payload = {
        "model": "gemini-3-pro-image-preview",
        "messages": [{"role": "user", "content": f"{STYLE} {desc}"}],
        "modalities": ["image", "text"],
    }
    (OUT / f"{name}.json").write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
    print("wrote", name)
