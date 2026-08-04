"""Sequential batch generation of all sprite sheets via WeGame LLM API.

Each call takes minutes (large base64 responses), so this runs in background
and leaves one PNG per character under work/wegame-imagegen/raw/.
"""
import base64
import json
import sys
import urllib.request
from pathlib import Path

ROOT = Path(r"C:\Users\Danielrjsu\Documents\Codex\2026-07-29\e-ai-mod-example-tmodloaderpack-gamegenagent-2\MyTowerDefense")
REQS = ROOT / "work" / "wegame-imagegen" / "reqs"
RAW = ROOT / "work" / "wegame-imagegen" / "raw"
RAW.mkdir(parents=True, exist_ok=True)

API = "https://llm-api-na.wegame.com.cn/chat/completions"
KEY = sys.argv[1]

def generate(name: str) -> bool:
    out = RAW / f"{name}.png"
    if out.exists():
        print(f"skip {name} (exists)", flush=True)
        return True
    payload = json.loads((REQS / f"{name}.json").read_text(encoding="utf-8"))
    req = urllib.request.Request(
        API,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {KEY}"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=560) as resp:
            body = json.loads(resp.read().decode("utf-8"))
    except Exception as exc:
        print(f"FAIL {name}: {exc}", flush=True)
        return False
    images = body.get("images") or (body.get("choices", [{}])[0].get("message", {}).get("images") or [])
    if not images:
        print(f"FAIL {name}: no images in response", flush=True)
        return False
    raw = base64.b64decode(images[0]["image_url"]["url"].split(",", 1)[1])
    out.write_bytes(raw)
    print(f"OK {name}: {len(raw)} bytes", flush=True)
    return True

def main() -> None:
    names = [p.stem for p in sorted(REQS.glob("*.json"))]
    failures = []
    for name in names:
        if not generate(name):
            failures.append(name)
    print("BATCH DONE, failures:", failures, flush=True)

if __name__ == "__main__":
    main()
