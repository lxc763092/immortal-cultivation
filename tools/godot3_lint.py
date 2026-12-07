#!/usr/bin/env python3
"""Godot 3 静态检查：拦截 Godot 4 API / 非法语法 / 数据文件损坏。

用法：
    python3 tools/godot3_lint.py [项目根目录]
退出码：0 通过，1 发现问题
"""

import json
import os
import re
import sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else "."

# (正则, 说明) —— 命中即报错：这些写法在 Godot 3.2 GDScript 中非法
FORBIDDEN = [
    (r"\bFileAccess\s*\.", "Godot 4 API：FileAccess 不存在，请用 File.new()"),
    (r"\bJSON\.parse_string\s*\(", "Godot 4 API：请用 JSON.parse()"),
    (r"\b@export\b", "Godot 4 注解：请用 export var"),
    (r"\b@onready\b", "Godot 4 注解：请用 onready var"),
    (r"\b@tool\b", "Godot 4 注解：请用 tool"),
    (r"\bawait\b", "Godot 4 语法：请用 yield()"),
    (r"^\s*func\s+\w+\s*\([^)]*\)\s*->", "Godot 4 返回类型标注：Godot 3 不支持"),
    (r"^\s*del\s+\w+", "Godot 4 语法：删除字典键请用 erase()"),
    (r"\bStringName\b", "Godot 4 类型：Godot 3 无 StringName"),
    (r"\bCallable\b", "Godot 4 类型：Godot 3 无 Callable"),
    (r"\bPackedStringArray\b", "Godot 4 类型：请用 PoolStringArray"),
    (r"\bPackedInt32Array\b", "Godot 4 类型：请用 PoolIntArray"),
    (r"\bPackedFloat32Array\b", "Godot 4 类型：请用 PoolRealArray"),
    (r"\bTime\.get_ticks", "Godot 4 API：请用 OS.get_ticks_msec()"),
]

# 成员判定 `x in dict`：Godot 3 不支持，需改为 dict.has(x)
MEMBER_IN = re.compile(r"\b(?:not\s+)?\(?\s*\w+(?:\.\w+)*\s+in\s+[A-Za-z_]\w*\s*\)?\s*(?:and|or|:|\))")

RESERVED_VARS = {"exp", "in", "is", "match", "pass", "and", "or", "not", "class", "tool"}


def iter_files(ext):
    for base, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in (".git", ".import", "build", "logs")]
        for f in files:
            if f.endswith(ext):
                yield os.path.join(base, f)


def check_gd(path, errors):
    with open(path, encoding="utf-8") as fh:
        lines = fh.readlines()
    for i, line in enumerate(lines, 1):
        code = line.split("#", 1)[0] if not line.lstrip().startswith("#") else ""
        for pattern, msg in FORBIDDEN:
            if re.search(pattern, code):
                errors.append(f"{path}:{i}: {msg} -> {line.strip()}")
        is_for = re.match(r"\s*for\b", code) is not None
        if is_for:
            continue
        for m in MEMBER_IN.finditer(code):
            snippet = m.group(0)
            # 排除 `in [...]` 字面数组（同样非法，也要报）
            errors.append(f"{path}:{i}: 成员判定 `in` 在 Godot 3 非法，请用 has() -> {line.strip()}")
        mv = re.match(r"\s*(?:export\s+)?var\s+([A-Za-z_]\w*)", code)
        if mv and mv.group(1) in RESERVED_VARS:
            errors.append(f"{path}:{i}: 变量名 `{mv.group(1)}` 是 Godot 3 保留字")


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
    if "config_version=3" not in text:
        errors.append("project.godot: 期望 config_version=3（Godot 3）")
    # autoload 必须存在且文件存在
    in_autoload = False
    for line in text.splitlines():
        if line.strip() == "[autoload]":
            in_autoload = True
            continue
        if line.startswith("[") and line.strip() != "[autoload]":
            in_autoload = False
        if in_autoload and "=" in line and not line.startswith(";"):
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
    print("✅ godot3 lint 通过")
    return 0


if __name__ == "__main__":
    sys.exit(main())
