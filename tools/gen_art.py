#!/usr/bin/env python3
"""项目自有像素美术生成器（无第三方素材，输出 CC0-1.0）。

用法: python3 tools/gen_art.py
产物: assets/sprites/actor/*.png, assets/sprites/tile/*.png

设计约束：
- 24x24 角色，16 色调色板，1px 描边
- 每个方向 2 帧走路；侧向帧由右侧镜像得到
- 地形 32x32 无缝瓦片
"""

import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
ACTOR = os.path.join(SPR, "actor")
TILE = os.path.join(SPR, "tile")

# 调色板：单字符 -> (r,g,b,a)
P = {
    ".": (0, 0, 0, 0),
    "o": (16, 19, 26, 255),      # 描边
    "s": (232, 201, 160, 255),    # 肤色
    "S": (198, 162, 122, 255),    # 肤色暗
    "h": (32, 36, 46, 255),       # 发/冠
    "r": (47, 111, 143, 255),     # 袍主色（会被替换）
    "l": (86, 158, 190, 255),     # 袍亮部（会被替换）
    "R": (30, 74, 98, 255),       # 袍暗部（会被替换）
    "b": (220, 184, 98, 255),     # 腰带/金属
    "f": (24, 28, 36, 255),       # 鞋
    "e": (240, 240, 240, 255),    # 眼白
    "p": (20, 20, 20, 255),       # 瞳孔
}

def write_png(path, pixels, w, h):
    raw = b""
    for y in range(h):
        raw += b"\x00"
        for x in range(w):
            raw += bytes(pixels[y][x])
    def chunk(tag, data):
        return (struct.pack(">I", len(data)) + tag + data
                + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))
    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def mirror(px, w, h):
    return [[px[y][w - 1 - x] for x in range(w)] for y in range(h)]


# ---- 程序化角色合成（比 ASCII 模板更好控制轮廓与四肢）----

OUTLINE = (16, 19, 26, 255)


def blank(w, h):
    return [[(0, 0, 0, 0) for _ in range(w)] for _ in range(h)]


def rect(px, x0, y0, x1, y1, color):
    h, w = len(px), len(px[0])
    for y in range(max(0, y0), min(h, y1 + 1)):
        for x in range(max(0, x0), min(w, x1 + 1)):
            px[y][x] = color


def outline_pass(px):
    h, w = len(px), len(px[0])
    src = [row[:] for row in px]
    for y in range(h):
        for x in range(w):
            if src[y][x][3] != 0:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[ny][nx][3] != 0:
                    px[y][x] = OUTLINE
                    break


def compose_actor(robe, light, dark, direction, frame):
    """direction: down/up/side；frame: 0/1"""
    px = blank(24, 24)
    skin = (232, 201, 160, 255)
    skin_dark = (198, 162, 122, 255)
    hat = (32, 36, 46, 255)
    gold = (220, 184, 98, 255)
    boot = (24, 28, 36, 255)

    swing = 1 if frame == 1 else 0

    # 帽子：顶 + 帽檐
    rect(px, 8, 2, 15, 3, hat)
    rect(px, 6, 4, 17, 4, hat)

    # 头
    rect(px, 8, 5, 15, 10, skin)
    rect(px, 8, 9, 15, 10, skin_dark)
    if direction == "down":
        rect(px, 9, 7, 9, 7, (20, 20, 20, 255))
        rect(px, 14, 7, 14, 7, (20, 20, 20, 255))
    elif direction == "side":
        rect(px, 13, 7, 13, 7, (20, 20, 20, 255))
    # up: 后脑，无眼

    # 躯干
    rect(px, 7, 11, 16, 18, robe)
    rect(px, 7, 11, 9, 17, light)          # 受光面
    rect(px, 15, 11, 16, 18, dark)         # 背光面
    rect(px, 7, 14, 16, 15, gold)          # 腰带
    rect(px, 7, 19, 16, 19, dark)

    # 手臂
    if direction == "side":
        rect(px, 11, 12, 12, 17, dark)
    else:
        rect(px, 5, 12 + swing, 6, 17, dark)
        rect(px, 17, 12 + (1 - swing), 18, 17, dark)

    # 腿（两帧交替）
    rect(px, 8, 20, 11, 21 + swing, dark)
    rect(px, 12, 20, 15, 21 + (1 - swing), dark)
    # 鞋
    rect(px, 8, 22 + swing, 11, 22 + swing, boot)
    rect(px, 12, 22 + (1 - swing), 15, 22 + (1 - swing), boot)

    outline_pass(px)
    return px



def compose_actor32(robe, light, dark, direction, frame):
    """32x32 角色，调色板与 CC0 角色包对齐（暖肤/棕发/深描边）"""
    px = blank(32, 32)
    skin = (206, 160, 120, 255)
    skin_dark = (170, 126, 92, 255)
    hair = (74, 52, 40, 255)
    boot = (42, 36, 34, 255)
    swing = 1 if frame == 1 else 0

    # 头发/冠
    rect(px, 10, 4, 21, 8, hair)
    if direction == "up":
        rect(px, 10, 9, 21, 13, hair)
    else:
        rect(px, 11, 9, 20, 13, skin)          # 脸
        rect(px, 11, 12, 20, 13, skin_dark)    # 下巴阴影
        if direction == "down":
            rect(px, 13, 10, 13, 10, (24, 22, 22, 255))
            rect(px, 18, 10, 18, 10, (24, 22, 22, 255))
        else:
            rect(px, 18, 10, 18, 10, (24, 22, 22, 255))

    # 躯干
    rect(px, 10, 14, 21, 23, robe)
    rect(px, 10, 14, 13, 22, light)
    rect(px, 19, 14, 21, 23, dark)
    rect(px, 10, 19, 21, 20, dark)             # 腰带

    # 手臂
    if direction == "side":
        rect(px, 15, 15, 16, 21, dark)
    else:
        rect(px, 7, 15 + swing, 9, 21, dark)
        rect(px, 22, 15 + (1 - swing), 24, 21, dark)

    # 腿
    rect(px, 11, 24, 15, 26 + swing, dark)
    rect(px, 16, 24, 20, 26 + (1 - swing), dark)
    rect(px, 11, 27 + swing, 15, 28 + swing, boot)
    rect(px, 16, 27 + (1 - swing), 20, 28 + (1 - swing), boot)

    outline_pass(px)
    return px

def save_actor32(name, robe, light, dark):
    for direction in ("down", "up", "side"):
        for i in (0, 1):
            px = compose_actor32(robe, light, dark, direction, i)
            if direction == "side":
                write_png(os.path.join(ACTOR, f"{name}_side_right_{i}.png"), px, 32, 32)
                write_png(os.path.join(ACTOR, f"{name}_side_left_{i}.png"), mirror(px, 32, 32), 32, 32)
            else:
                write_png(os.path.join(ACTOR, f"{name}_{direction}_{i}.png"), px, 32, 32)


def save_actor(name, robe, light, dark):
    for direction in ("down", "up", "side"):
        for i in (0, 1):
            px = compose_actor(robe, light, dark, direction, i)
            if direction == "side":
                write_png(os.path.join(ACTOR, f"{name}_side_right_{i}.png"), px, 24, 24)
                write_png(os.path.join(ACTOR, f"{name}_side_left_{i}.png"), mirror(px, 24, 24), 24, 24)
            else:
                write_png(os.path.join(ACTOR, f"{name}_{direction}_{i}.png"), px, 24, 24)


def tile_base(rgb):
    return [[(rgb[0], rgb[1], rgb[2], 255) for _ in range(32)] for _ in range(32)]


def save_tiles():
    # 草地
    px = tile_base((34, 48, 31))
    for (x, y) in [(4, 6), (9, 11), (14, 3), (20, 9), (26, 14), (7, 22), (17, 19), (23, 27), (12, 28), (29, 4)]:
        for dx in range(2):
            for dy in range(2):
                px[(y + dy) % 32][(x + dx) % 32] = (42, 60, 37, 255)
    write_png(os.path.join(TILE, "grass.png"), px, 32, 32)

    # 土路
    px = tile_base((59, 51, 36))
    for (x, y) in [(3, 5), (11, 8), (19, 2), (24, 16), (8, 21), (15, 26), (27, 29)]:
        px[y][x] = (70, 60, 42, 255)
        px[(y + 1) % 32][x] = (48, 41, 29, 255)
    write_png(os.path.join(TILE, "path.png"), px, 32, 32)

    # 石地
    px = tile_base((46, 49, 56))
    for row in range(0, 32, 8):
        for x in range(32):
            px[row][x] = (34, 37, 43, 255)
        for col in range((row // 8) % 2 * 8, 32, 16):
            for y in range(row, min(row + 8, 32)):
                px[y][col] = (34, 37, 43, 255)
    write_png(os.path.join(TILE, "stone.png"), px, 32, 32)

    # 水面
    px = tile_base((31, 58, 78))
    for y in range(32):
        for x in range(32):
            if (x + y * 2) % 16 < 3:
                px[y][x] = (46, 82, 106, 255)
    write_png(os.path.join(TILE, "water.png"), px, 32, 32)


def compose_slime(frame):
    px = blank(32, 32)
    body = (150, 46, 54, 255)
    lite = (196, 76, 84, 255)
    squash = 2 if frame == 1 else 0
    # 椭圆身体
    for y in range(10, 26 - squash):
        half = int((1 - ((y - (18 - squash / 2)) / (8 - squash / 2)) ** 2) ** 0.5 * 12) if abs((y - (18 - squash / 2)) / (8 - squash / 2)) < 1 else 0
        rect(px, 16 - half, y, 15 + half, y, body)
    rect(px, 10, 12, 21, 14, lite)
    # 眼睛与嘴
    rect(px, 11, 17, 12, 18, (245, 245, 245, 255))
    rect(px, 19, 17, 20, 18, (245, 245, 245, 255))
    rect(px, 12, 18, 12, 18, (20, 20, 20, 255))
    rect(px, 19, 18, 19, 18, (20, 20, 20, 255))
    rect(px, 14, 21, 17, 21, (80, 20, 24, 255))
    outline_pass(px)
    return px


def main():
    os.makedirs(ACTOR, exist_ok=True)
    os.makedirs(TILE, exist_ok=True)
    save_actor32("player", (74, 143, 138, 255), (104, 176, 170, 255), (46, 98, 94, 255))
    save_actor32("npc_zhang", (96, 104, 116, 255), (126, 136, 150, 255), (62, 68, 78, 255))
    save_actor32("npc_dan", (140, 108, 68, 255), (176, 142, 96, 255), (96, 72, 44, 255))

    write_png(os.path.join(SPR, "enemy_slime_0.png"), compose_slime(0), 32, 32)
    write_png(os.path.join(SPR, "enemy_slime_1.png"), compose_slime(1), 32, 32)

    save_tiles()
    print("生成完成：角色 24 帧、敌人 2 帧、地形 4 张")


if __name__ == "__main__":
    main()
