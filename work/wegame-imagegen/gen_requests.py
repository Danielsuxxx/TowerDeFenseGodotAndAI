"""Generate the 10 sprite-sheet request payloads (4 units + 6 enemies).

One shared template keeps style consistent; each character swaps in its own
silhouette/palette description. All sheets are 8x4 (walk cycle x 4 facings).
"""
import json
from pathlib import Path

OUT = Path(r"C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense\work\wegame-imagegen\reqs")
OUT.mkdir(parents=True, exist_ok=True)

STYLE = (
    "Chibi top-down character for a low-saturation occult-fantasy harbor tower defense game. "
    "Palette discipline: coal black, blue-grey, muted teal, cold brass, pale mist green; no bright saturated colors; "
    "consistent top-down light; crisp clean edges suitable for downscaling to 96px. "
    "GRID LAYOUT (STRICT): exactly 8 columns x 4 rows of equal square cells on a plain WHITE background, "
    "clear empty space between cells, no text, no borders, no scenery, no ground shadow. "
    "Row 1 = facing DOWN (toward viewer), 8 walk-cycle frames left to right. "
    "Row 2 = facing LEFT, 8 walk frames. Row 3 = facing RIGHT, 8 walk frames. Row 4 = facing UP (back view), 8 walk frames. "
    "Same character, consistent size and silhouette in every cell; feet near the bottom of each cell."
)

CHARACTERS = {
    "unit_spectator": "A pale slender scholar-mystic (Spectator): oversized hooded teal-white robe, a closed third-eye motif on the forehead, holding ONE crystal orb in the right hand (never two items), calm knowing expression.",
    "unit_hunter": "A weathered occult hunter (Hunter): dark red-brown hunting coat, wide-brim hat, brass buckles, holding ONE flintlock pistol lowered in the right hand (never dual-wield), sharp focused expression.",
    "unit_arbiter": "A stern order-keeper judge (Arbiter): gold-and-ivory heavy robe with brass shoulder plates, short ceremonial hair, holding ONE wooden gavel in the right hand (never two items), severe just expression.",
    "unit_seer": "A whimsical wandering diviner (Seer): muted purple-grey patched robe, fool's crescent pendant, messy pale hair, ONE tarot card floating above the open right palm (never two cards), dreamy mysterious smile.",
    "enemy_fog_zombie": "A drowned harbor zombie: bloated pale grey-green corpse in rotted sailor rags, dripping seawater, slack jaw, hollow glowing pale-blue eyes, slow shuffling posture, no weapon.",
    "enemy_mirror_wraith": "A translucent wraith made of floating mirror shards: violet-grey spectral body, face is a cracked mirror, jagged glass fragments orbiting the shoulders, eerie weightless glide posture, no weapon.",
    "enemy_iron_abomination": "A hulking rusted iron abomination: massive riveted scrap-metal body, one oversized piston arm, furnace glow inside the chest grate, heavy lumbering posture, no weapon.",
    "enemy_corruption_preacher": "A gaunt corruption preacher: tattered dark-crimson vestments, tall cracked mitre, sunken fanatic eyes, holding ONE smoking thurible (censer) on a chain in the right hand, no other items.",
    "enemy_ritual_berserker": "A massive ritual berserker boss: crimson muscle-bound body wrapped in occult bandages, horned bone ritual mask, brass ritual rings piercing the shoulders, fists empty, menacing forward lean.",
    "enemy_madness_unit": "A fallen transcendent gone mad: former noble sailor silhouette warped and twitching, teal coat torn and leaking pink-violet corruption mist, cracked glowing eyes, unstable jittery posture, no weapon.",
}


def main() -> None:
    for name, subject in CHARACTERS.items():
        payload = {
            "model": "gemini-3-pro-image-preview",
            "stream": False,
            "messages": [{"role": "user", "content": f"Generate a game sprite sheet. {STYLE} Character: {subject}"}],
        }
        (OUT / f"{name}.json").write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
        print("wrote", name)


if __name__ == "__main__":
    main()
