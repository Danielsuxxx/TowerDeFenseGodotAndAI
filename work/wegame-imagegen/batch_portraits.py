"""批量顺序调用生图 API（立绘用），响应解出 PNG 落 raw/。
与精灵表批量器同策略：570s 超时，失败留痕，落盘即所见。"""
import base64
import json
import sys
import time
import urllib.request
from pathlib import Path

BASE_URL = "https://llm-api-na.wegame.com.cn/chat/completions"
REQ_DIR = Path("work/wegame-imagegen/requests")
RAW_DIR = Path("work/wegame-imagegen/raw")
RAW_DIR.mkdir(parents=True, exist_ok=True)


def call(api_key: str, payload: dict) -> bytes:
    req = urllib.request.Request(
        BASE_URL,
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "Authorization": f"Bearer {api_key}",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=570) as resp:
        return resp.read()


def extract_png(body: bytes) -> bytes | None:
    doc = json.loads(body.decode("utf-8"))
    images = doc.get("images") or (doc.get("choices", [{}])[0].get("message", {}).get("images") or [])
    if not images:
        return None
    url = images[0]["image_url"]["url"]
    return base64.b64decode(url.split(",", 1)[1])


def main() -> None:
    api_key = sys.argv[1]
    names = sys.argv[2:] if len(sys.argv) > 2 else sorted(p.stem for p in REQ_DIR.glob("portrait_*.json"))
    for name in names:
        out_path = RAW_DIR / f"{name}.png"
        if out_path.exists():
            print(f"skip {name} (exists)")
            continue
        payload = json.loads((REQ_DIR / f"{name}.json").read_text(encoding="utf-8"))
        print(f"generating {name} ...", flush=True)
        try:
            body = call(api_key, payload)
            png = extract_png(body)
            if png is None:
                (RAW_DIR / f"{name}.error.json").write_bytes(body)
                print(f"FAIL {name}: no image in response")
                continue
            out_path.write_bytes(png)
            print(f"ok {name} ({len(png)} bytes)", flush=True)
        except Exception as exc:
            print(f"FAIL {name}: {exc}", flush=True)
        time.sleep(2)


if __name__ == "__main__":
    main()
