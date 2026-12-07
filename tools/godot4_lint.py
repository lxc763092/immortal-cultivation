#!/usr/bin/env python3
"""Godot 4 静态检查：拦截 Godot 3 遗留写法 / 非法 JSON / autoload 缺失。

用法：
    python3 tools/godot4_lint.py [项目根目录]
退出码：0 通过，1 发现问题
"""

import json
import os
import re
import sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else "."

# 命中即报错：Godot 3 写法在 Godot 4 中已移除或行为不同
FORBIDDEN = [
    (r"\bFile\.new\s*\(", "Godot 3 API：请用 FileAccess.open()"),
    (r"\bDirectory\.new\s*\(", "Godot 3 API：请用 DirAccess"),
    (r"\bFileAccess\.READ_WRITE\b", "已移除的常量"),
    (r"\bPoolStringArray\b", "Godot 3 类型：请用 PackedStringArray"),
    (r"\bPoolIntArray\b", "Godot 3 类型：请用 PackedInt32Array"),
    (r"\bPoolRealArray\b", "Godot 3 类型：请用 PackedFloat32Array"),
    (r"\bPoolByteArray\b", "Godot 3 类型：请用 PackedByteArray"),
    (r"\byield\s*\(", "Godot 3 语法：请用 await"),
    (r"\.instance\s*\(\s*\)", "Godot 3 API：请用 instantiate()"),
    (r"get_tree\(\)\.change_scene\(", "Godot 3 API：请用 change_scene_to_file()"),
    (r"\.rect_min_size\b", "Godot 3 属性：请用 custom_minimum_size"),
    (r"\.rect_position\b", "Godot 3 属性：请用 position"),
    (r"\.rect_size\b", "Godot 3 属性：请用 size"),
    (r"\bKinematicBody2D\b", "Godot 3 节点：请用 CharacterBody2D"),
    (r"\bSpatial\b", "Godot 3 节点：请用 Node3D"),
    (r"\bexport\s*\(\s*", "Godot 3 语法：请用 @export"),
    (r"^\s*export\s+var\b", "Godot 3 语法：请用 @export var"),
    (r"^\s*onready\s+var\b", "Godot 3 语法：请用 @onready var"),
    (r"^\s*tool\s*$", "Godot 3 语法：请用 @tool"),
    (r"\.empty\s*\(\s*\)", "Godot 3 API：请用 is_empty()"),
    (r"\bOS\.get_unix_time\s*\(", "Godot 3 API：请用 Time.get_unix_time_from_system()"),
    (r"\bOS\.get_ticks_msec\s*\(", "Godot 3 API：请用 Time.get_ticks_msec()"),
    (r"\.autowrap\s*=", "Godot 3 属性：请用 autowrap_mode"),
    (r"\bconnect\s*\(\s*\"[a-z_]+\"\s*,\s*self\s*,", "Godot 3 连接写法：请用 signal.connect(callable)"),
    (r"\bemit_signal\s*\(", "建议改为 signal.emit()（仍可用，但统一风格）"),
    (r"move_and_slide\s*\(\s*[A-Za-z_][\w.]*\s*\)", "Godot 4 写法：move_and_slide() 不接受参数，请先赋 velocity"),
    (r"\bVector2\(\)\s*==\s*", "建议用 Vector2.ZERO 比较"),
]

RESERVED_VARS = {"exp", "in", "is", "match", "pass", "and", "or", "not", "class", "tool", "void"}


def iter_files(ext):
    for base, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in (".git", ".godot", "build", "logs")]
        for f in files:
            if f.endswith(ext):
                yield os.path.join(base, f)


def check_gd(path, errors):
    with open(path, encoding="utf-8") as fh:
        for i, line in enumerate(fh, 1):
            stripped = line.lstrip()
            if stripped.startswith("#"):
                continue
            code = line.split("#", 1)[0]
            for pattern, msg in FORBIDDEN:
                if re.search(pattern, code):
                    errors.append(f"{path}:{i}: {msg} -> {stripped.strip()}")
            mv = re.match(r"\s*(?:@export\s+)?var\s+([A-Za-z_]\w*)", code)
            if mv and mv.group(1) in RESERVED_VARS:
                errors.append(f"{path}:{i}: 变量名 `{mv.group(1)}` 是保留字")


def check_json(path, errors):
    try:
        with open(path, encoding="utf-8") as fh:
            json.load(fh)
    except Exception as exc:  # noqa: BLE001
        errors.append(f"{path}: JSON 非法 -> {exc}")


def check_project(errors):
    path = os.path.join(ROOT, "project.godot")
    if not os.path.isfile(path):
        errors.append("缺少 project.godot")
        return
    with open(path, encoding="utf-8") as fh:
        text = fh.read()
    if "config_version=5" not in text:
        errors.append("project.godot: 期望 config_version=5（Godot 4）")
    in_autoload = False
    for line in text.splitlines():
        if line.strip() == "[autoload]":
            in_autoload = True
            continue
        if line.startswith("[") and line.strip() != "[autoload]":
            in_autoload = False
        if in_autoload and "=" in line and not line.strip().startswith(";"):
            _, _, val = line.partition("=")
            rel = val.strip().strip('"').replace("*res://", "").replace("res://", "")
            if rel and not os.path.isfile(os.path.join(ROOT, rel)):
                errors.append(f"project.godot: autoload 文件不存在 -> {rel}")


def main():
    errors = []
    for p in iter_files(".gd"):
        check_gd(p, errors)
    for p in iter_files(".json"):
        check_json(p, errors)
    check_project(errors)
    if errors:
        print(f"❌ 发现 {len(errors)} 个问题：")
        for e in errors:
            print("  - " + e)
        return 1
    print("✅ godot4 lint 通过")
    return 0


if __name__ == "__main__":
    sys.exit(main())
