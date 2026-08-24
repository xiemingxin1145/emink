#!/usr/bin/env python3
"""Check the distributable Godot project and its embedded character asset."""
import json
import re
import struct
from pathlib import Path


root = Path(__file__).resolve().parents[1]
project = root / "project.godot"
assert project.exists(), "Missing Godot project descriptor"
project_text = project.read_text(encoding="utf-8")
assert 'run/main_scene="res://scenes/Main.tscn"' in project_text
assert 'renderer/rendering_method.mobile="gl_compatibility"' in project_text
assert "真三维" in project_text

resources = set()
for source in [project, *root.glob("**/*.gd"), *root.glob("**/*.tscn"), *root.glob("data/*.json")]:
    text = source.read_text(encoding="utf-8")
    for relative in re.findall(r"res://([\w./-]+\.(?:gd|tscn|glb|webp|json|cfg))", text):
        resource = root / relative
        assert resource.exists(), f"Missing resource referenced by {source.relative_to(root)}: {relative}"
        resources.add(relative)

for configuration in root.glob("data/*.json"):
    json.loads(configuration.read_text(encoding="utf-8"))

world = json.loads((root / "data/world_config.json").read_text(encoding="utf-8"))
assert world["camera"]["projection"] == "perspective", "Default camera must use a real 3D perspective projection"
assert world["camera"]["default_mode"] == "third_person", "Third-person 3D mode must be the default"
main_script = (root / "scripts/Main.gd").read_text(encoding="utf-8")
assert "Camera3D.PROJECTION_PERSPECTIVE" in main_script
assert "func _rotate_camera" in main_script
assert (root / "web/Shen_Jinghong_3D_Viewer.html").exists()

binary = (root / "assets/models/shen_jinghong.glb").read_bytes()
magic, version, size = struct.unpack_from("<III", binary, 0)
assert magic == 0x46546C67 and version == 2 and size == len(binary)
json_size = struct.unpack_from("<I", binary, 12)[0]
scene = json.loads(binary[20 : 20 + json_size])
assert len(scene["animations"]) == 3

demo = root / "web/剑仙传_立即试玩.html"
assert demo.exists(), "Offline playable demo has not been generated"
html = demo.read_text(encoding="utf-8")
for placeholder in ["__PORTRAITS_JSON__", "__CHARACTERS_JSON__", "__CHAPTER_JSON__"]:
    assert placeholder not in html, "Browser game still contains an unfilled placeholder"
assert html.count("data:image/webp;base64,") == 6

print(json.dumps({
    "valid": True,
    "godot_project": str(project.relative_to(root)),
    "gdscript_files": len(list(root.glob("**/*.gd"))),
    "validated_resource_references": len(resources),
    "character_portraits": len(list((root / "assets/portraits").glob("*.webp"))),
    "embedded_glb_animations": [item["name"] for item in scene["animations"]],
    "default_camera": world["camera"]["default_mode"],
    "camera_projection": world["camera"]["projection"],
    "offline_demo_bytes": demo.stat().st_size,
    "main_quest_steps": len(json.loads((root / "data/story_chapter_01.json").read_text(encoding="utf-8"))["quests"])
}, ensure_ascii=False, indent=2))
