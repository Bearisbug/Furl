"""Furl 应用图标的生成脚本：输出矢量母版 master/furl-icon.svg。

用法（在 release 根目录执行）：
    python3 source/make_icon.py      # 只用标准库
    rsvg-convert -w <尺寸> master/furl-icon.svg -o png/furl-icon-<尺寸>.png

构图来自 r1 候选 F04：左边三个窗口按钮色圆点，最右边的绿点一半藏到竖线后面，竖线右边是收起箭头。
几何按 macOS 图标网格：1024 画布，主体 824 居中、四周留 100，圆角用超椭圆（n=4，按 F04 拟合）。
"""
import math
import pathlib

CANVAS = 1024
BODY = (100, 100, 824, 824)  # x, y, 宽, 高
FACE_LIFT = 32               # 蓝色面板相对主体上移的距离，露出底部一道石墨底座
N = 4.0                      # 超椭圆指数，按 F04 的圆角拟合


def squircle(x, y, w, h, dy=0.0, steps=1024):
    cx, cy, a, b = x + w / 2, y + h / 2 + dy, w / 2, h / 2
    pts = []
    for i in range(steps):
        t = 2 * math.pi * i / steps
        c, s = math.cos(t), math.sin(t)
        px = cx + a * math.copysign(abs(c) ** (2 / N), c)
        py = cy + b * math.copysign(abs(s) ** (2 / N), s)
        pts.append(f"{px:.2f},{py:.2f}")
    return "M" + " L".join(pts) + " Z"


body = squircle(*BODY)
face = squircle(*BODY, dy=-FACE_LIFT)

# 内容以蓝色面板中心为基准，比例照 F04 量取后按 824 主体换算
cx, cy = CANVAS / 2, CANVAS / 2 - FACE_LIFT / 2
r = 44            # 圆点半径
gap = 123         # 圆点圆心间距
rim = 3           # 圆点描边
div_offset = 32   # 第三个圆点圆心到竖线
div_half, div_w = 168, 15
tip_offset = 98   # 竖线到箭头尖
chev_w, chev_half, chev_stroke = 143, 113, 44

# 整组内容水平居中：左沿是第一个圆点左边，右沿是箭头两臂末端的圆头
span_left = -r
span_right = 2 * gap + div_offset + tip_offset + chev_w + chev_stroke / 2
x0 = cx - (span_left + span_right) / 2
dots_x = [x0, x0 + gap, x0 + 2 * gap]
div_x = dots_x[2] + div_offset
tip_x = div_x + tip_offset
arm_x = tip_x + chev_w

# macOS 窗口按钮的红、黄、绿：填充, 描边
dots = [("#FC424E", "#EB0016"), ("#F7BE09", "#EAA000"), ("#30BF47", "#00A200")]

dot_svg = []
for i, ((fill, stroke), x) in enumerate(zip(dots, dots_x)):
    clip = ' clip-path="url(#behind-divider)"' if i == 2 else ""
    dot_svg.append(f'    <circle cx="{x:.2f}" cy="{cy:.2f}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{rim}"{clip}/>')

svg = f"""<svg xmlns="http://www.w3.org/2000/svg" width="{CANVAS}" height="{CANVAS}" viewBox="0 0 {CANVAS} {CANVAS}">
  <defs>
    <linearGradient id="face-fill" gradientUnits="userSpaceOnUse" x1="380" y1="70" x2="640" y2="900">
      <stop offset="0" stop-color="#1DDDFD"/>
      <stop offset="0.16" stop-color="#0AB4FE"/>
      <stop offset="0.5" stop-color="#0270F5"/>
      <stop offset="0.85" stop-color="#0144E8"/>
      <stop offset="1" stop-color="#0136E3"/>
    </linearGradient>
    <linearGradient id="face-gloss" gradientUnits="userSpaceOnUse" x1="0" y1="70" x2="0" y2="470">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity="0.14"/>
      <stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="base-fill" gradientUnits="userSpaceOnUse" x1="0" y1="100" x2="0" y2="924">
      <stop offset="0" stop-color="#3A3D44"/>
      <stop offset="1" stop-color="#2E3137"/>
    </linearGradient>
    <clipPath id="body-clip"><path d="{body}"/></clipPath>
    <clipPath id="behind-divider"><rect x="0" y="0" width="{div_x:.2f}" height="{CANVAS}"/></clipPath>
    <filter id="icon-shadow" x="-10%" y="-10%" width="120%" height="125%">
      <feGaussianBlur stdDeviation="14"/>
    </filter>
    <filter id="glyph-shadow" x="-20%" y="-20%" width="140%" height="160%">
      <feGaussianBlur in="SourceAlpha" stdDeviation="7"/>
      <feOffset dy="6" result="blur"/>
      <feFlood flood-color="#001A70" flood-opacity="0.35"/>
      <feComposite in2="blur" operator="in"/>
      <feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge>
    </filter>
  </defs>
  <path d="{body}" fill="#000000" opacity="0.3" transform="translate(0 12)" filter="url(#icon-shadow)"/>
  <path d="{body}" fill="url(#base-fill)"/>
  <g clip-path="url(#body-clip)">
    <path d="{face}" fill="url(#face-fill)"/>
    <path d="{face}" fill="url(#face-gloss)"/>
  </g>
  <g filter="url(#glyph-shadow)">
{chr(10).join(dot_svg)}
    <line x1="{div_x:.2f}" y1="{cy - div_half:.2f}" x2="{div_x:.2f}" y2="{cy + div_half:.2f}" stroke="#FFFFFF" stroke-width="{div_w}" stroke-linecap="round"/>
    <polyline points="{arm_x:.2f},{cy - chev_half:.2f} {tip_x:.2f},{cy:.2f} {arm_x:.2f},{cy + chev_half:.2f}" fill="none" stroke="#FFFFFF" stroke-width="{chev_stroke}" stroke-linecap="round" stroke-linejoin="round"/>
  </g>
</svg>
"""

out = pathlib.Path(__file__).resolve().parent.parent / "master" / "furl-icon.svg"
out.write_text(svg)
print(out)
