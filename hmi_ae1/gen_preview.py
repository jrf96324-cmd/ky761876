# -*- coding: utf-8 -*-
"""由 model.json 產生 1024x768 預覽 HTML：sim（示意狀態）、ids（物件編號疊圖）、bg（只有靜態底圖）。"""
import json, os, html, sys

OUT = os.path.dirname(os.path.abspath(__file__))
M = json.load(open(os.path.join(OUT, "model.json"), encoding="utf-8"))
C = M["colors"]

CSS = f"""
*{{box-sizing:border-box;margin:0;padding:0}}
body{{width:1024px;height:768px;background:{C['bg']};font-family:'Noto Sans CJK TC','Microsoft JhengHei',sans-serif;
 color:{C['text']};position:relative;overflow:hidden}}
.o{{position:absolute;display:flex;align-items:center;white-space:nowrap;overflow:hidden;font-size:13px}}
.title{{font-size:21px;font-weight:700}}
.pill{{border:1.5px solid {C['line']};border-radius:15px;justify-content:center;font-size:13px}}
.pill.red{{border-color:{C['red']};background:{C['redbg']};color:#ffd7d5;font-weight:700}}
.pill.green{{border-color:{C['green']};color:#b8f0c2}}
.nav{{justify-content:center;border:1px solid {C['line']};border-radius:6px;background:#252c35;font-size:14px}}
.nav.on{{background:#e6edf3;color:#111;font-weight:700}}
.stopbar{{background:#8e1b1f}}
.bartxt{{color:#fff;font-size:15px}} .bartxt.b{{font-weight:700;font-size:16px}} .right{{justify-content:flex-end}}
.panel{{border:1px solid {C['line']};border-radius:8px;background:{C['panel']}}}
.panel.greenline{{border-color:{C['green']}}}
.panel.card{{border-color:{C['amber']}}}
.lbl{{color:{C['sub']};font-size:12px}} .lbl.blue{{color:{C['blue']};font-size:18px;justify-content:center}}
.lbl.vert{{writing-mode:vertical-rl;font-size:11px}}
.ok{{color:{C['green']};font-size:12px}} .small{{font-size:11.5px}}
.val{{font-size:16px;font-weight:700}} .val.sm{{font-size:13px;font-weight:500}} .val.big{{font-size:20px}}
.sub{{color:{C['sub']};font-size:12px}}
.tag{{justify-content:center;border-radius:3px;font-size:12px;font-weight:700}}
.tag.long{{background:{C['bluebg']};color:#cfe4ff;border:1px solid {C['blue']}}}
.tag.short{{border:1px solid #c9d1d9;color:#e6edf3}}
.state{{justify-content:center;border-radius:4px;font-weight:700;font-size:13px}}
.okfill{{background:{C['greenbg']};border:1px solid {C['green']};color:#c6f6d0}}
.todo{{border:1px dashed {C['amber']};color:{C['amber']};background:{C['amberbg']}}}
.off{{border:1px solid {C['line']};color:{C['grey']}}}
.state.big{{font-size:18px}}
.vline{{background:{C['line']}}}
.station{{border-radius:6px;align-items:flex-end;padding:0 0 4px 6px;font-size:12px;font-weight:700}}
.s0{{border:1.5px dashed {C['grey']};color:{C['grey']}}}
.s1{{border:1.5px solid {C['line']};color:{C['sub']};font-weight:400}}
.s2{{border:2px solid {C['amber']};background:#211a0c;color:{C['amber']}}}
.s3{{border:2px solid {C['green']};background:#10241a;color:{C['green']}}}
.s4,.s5{{border:2px solid {C['red']};background:{C['redbg']};color:#ffd7d5}}
.legend{{border-radius:2px}}
.stname{{font-size:15px;font-weight:700}} .stname.dim{{color:{C['grey']}}}
.mname{{color:{C['sub']};font-size:11.5px}}
.item{{border-radius:3px;font-size:11.5px;padding-left:4px}}
.item.done{{background:#1f6f33;color:#eafff0;font-weight:700}}
.item.todo{{border:1px dashed {C['amber']};color:{C['amber']}}}
.item.tiny{{padding-left:1px;font-size:10px;justify-content:center}}
.stoptxt{{color:#ffd7d5;font-weight:700;font-size:12px}}
.ctitle{{font-size:15px;font-weight:700}}
.big{{font-size:26px;font-weight:700;justify-content:center}}
.hidden{{visibility:hidden}}
.touch{{}}
.id{{position:absolute;font:9px/1 monospace;color:#000;background:#ffe14d;padding:1px 2px;border-radius:2px;z-index:9}}
.box{{position:absolute;outline:1px solid rgba(255,225,77,.55);z-index:8}}
"""

STATIC = ("Text", "Rectangle", "Line")


def render(mode):
    out = []
    for o in M["objs"]:
        css = o["css"]
        is_static = o["type"].startswith(STATIC)
        if mode == "bg" and not is_static:
            continue
        if mode == "bg" and o["vis"]:
            continue  # 有顯示條件的靜態物件不放底圖
        if o["type"].startswith("Combo"):
            if mode != "ids":
                continue
        text = html.escape(o["sim"]) if mode != "bg" or is_static else ""
        out.append(f'<div class="o {css}" style="left:{o["x"]}px;top:{o["y"]}px;width:{o["w"]}px;height:{o["h"]}px">{text}</div>')
        if mode == "ids" and not is_static and not o["type"].startswith("Combo"):
            out.append(f'<div class="box" style="left:{o["x"]}px;top:{o["y"]}px;width:{o["w"]}px;height:{max(o["h"],2)}px"></div>')
            out.append(f'<div class="id" style="left:{o["x"]}px;top:{o["y"]}px">{o["oid"][4:]}</div>')
    return f'<!doctype html><html><head><meta charset="utf-8"><style>{CSS}</style></head><body>{"".join(out)}</body></html>'


for m in ("sim", "ids", "bg"):
    open(os.path.join(OUT, f"preview_{m}.html"), "w", encoding="utf-8").write(render(m))
print("ok")
