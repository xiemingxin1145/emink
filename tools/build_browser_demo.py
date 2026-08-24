#!/usr/bin/env python3
"""Build an entirely offline playable preview, embedding its six portraits."""
import base64
import json
from pathlib import Path


root = Path(__file__).resolve().parents[1]
template = (root / "web" / "demo_template.html").read_text(encoding="utf-8")
portraits = {}
for image_path in sorted((root / "assets" / "portraits").glob("*.webp")):
    encoded = base64.b64encode(image_path.read_bytes()).decode("ascii")
    portraits[image_path.stem.replace("-", "_")] = "data:image/webp;base64," + encoded

characters = json.loads((root / "data" / "characters.json").read_text(encoding="utf-8"))
chapter = json.loads((root / "data" / "story_chapter_01.json").read_text(encoding="utf-8"))
output = template.replace("__PORTRAITS_JSON__", json.dumps(portraits, ensure_ascii=False))
output = output.replace("__CHARACTERS_JSON__", json.dumps(characters, ensure_ascii=False))
output = output.replace("__CHAPTER_JSON__", json.dumps(chapter, ensure_ascii=False))
target = root / "web" / "剑仙传_立即试玩.html"
target.write_text(output, encoding="utf-8")
print(json.dumps({"offline_demo": str(target), "portraits": len(portraits), "size_bytes": target.stat().st_size}, ensure_ascii=False))
