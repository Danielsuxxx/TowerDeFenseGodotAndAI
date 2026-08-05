import base64, json, sys, time, urllib.request
from pathlib import Path

BASE_URL = "https://llm-api-na.wegame.com.cn/chat/completions"
REQ_DIR = Path("work/wegame-imagegen/requests_v2")
RAW_DIR = Path("work/wegame-imagegen/raw_v2")
RAW_DIR.mkdir(parents=True, exist_ok=True)

def call(api_key, payload):
    req = urllib.request.Request(BASE_URL, data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {api_key}"}, method="POST")
    with urllib.request.urlopen(req, timeout=570) as resp:
        return resp.read()

def extract_png(body):
    doc = json.loads(body.decode())
    images = doc.get("images") or (doc.get("choices", [{}])[0].get("message", {}).get("images") or [])
    if not images: return None
    return base64.b64decode(images[0]["image_url"]["url"].split(",", 1)[1])

api_key = sys.argv[1]
for req_file in sorted(REQ_DIR.glob("*.json")):
    name = req_file.stem
    out = RAW_DIR / f"{name}.png"
    if out.exists():
        print(f"skip {name}"); continue
    print(f"generating {name} ...", flush=True)
    try:
        png = extract_png(call(api_key, json.loads(req_file.read_text(encoding="utf-8"))))
        if png is None:
            print(f"FAIL {name}: no image"); continue
        out.write_bytes(png)
        print(f"ok {name} ({len(png)})", flush=True)
    except Exception as exc:
        print(f"FAIL {name}: {exc}", flush=True)
    time.sleep(2)
print("BATCH_V2_DONE")
