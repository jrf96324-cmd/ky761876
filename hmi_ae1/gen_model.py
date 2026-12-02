# -*- coding: utf-8 -*-
"""AE-1 防忘監控 主控台 9.7 吋 HMI（Weintek 1024x768）— 第一頁「監控」EasyBuilder Pro 物件模型。
單一資料來源：產生 model.json，供預覽 HTML、Excel 建置表、Tag CSV 共用。
位址依據：AE-1 防忘監控畫面 PDF 第 2 頁「監控＋上線刷條碼（9.7 吋）PLC 位址對照」（主站位址配置表 v1.6）。
"""
import json, os

OUT = os.path.dirname(os.path.abspath(__file__))
PLC = "FX5S"      # EBPro 系統參數 ▸ 裝置清單中的 PLC 名稱（驅動：Mitsubishi FX5U Binary Mode (Ethernet)）
LOCAL = "Local HMI"

objs = []
seq = {"n": 0}


def add(no, area, etype, x, y, w, h, *, dev="", addr="", dtype="", rw="R", vis="",
        states=None, fmt="", note="", status="已寫", sim="", css="", tag=""):
    seq["n"] += 1
    objs.append(dict(oid=f"W10-{seq['n']:03d}", no=no, area=area, type=etype, x=x, y=y, w=w, h=h,
                     dev=dev, addr=addr, dtype=dtype, rw=rw, vis=vis, states=states or [],
                     fmt=fmt, note=note, status=status, sim=sim, css=css, tag=tag))


def dbit(word, bit):
    """D 暫存器位元 → (顯示字串, EBPro 位址輸入)"""
    return f"D{word} b{bit}", f"{word}{bit:02X}"  # EBPro D_Bit：字位址＋2 位 16 進位位元號（待確認依機型提示）


# ---------------- 色彩（暗色主題，與 PDF 一致） ----------------
C = dict(bg="#161b22", panel="#1f252d", line="#3a434e", text="#e6edf3", sub="#9aa7b4",
         green="#3fb950", greenbg="#12351f", amber="#e3b341", amberbg="#3a2c0b",
         red="#f85149", redbg="#5a1518", grey="#6e7681", blue="#58a6ff", bluebg="#1c3a5e")

# ================= 1. 標題列 =================
add("", "標題列", "Text（靜態文字）", 16, 10, 210, 30, sim="AE-1 防忘監控　LR7", css="title", note="字型 24 粗體")
# 主線：M2 運轉/停止 底層，M0 停線中 疊上層（顯示條件 M0 ON）
add(1, "標題列", "Bit Lamp（位元狀態指示燈）", 236, 10, 124, 30, dev="M", addr="2", dtype="Bit",
    states=["OFF：主線 停止（灰框）", "ON：主線 運轉（綠框）"], sim="", css="pill hidden",
    note="底層；M2＝X1E 輸送帶運轉", tag="MAIN_RUN")
add(1, "標題列", "Bit Lamp（位元狀態指示燈）", 236, 10, 124, 30, dev="M", addr="0", dtype="Bit",
    vis="M0 ON 顯示", states=["OFF：（不顯示）", "ON：主線 停線中（紅框紅底）"], sim="主線　停線中", css="pill red",
    note="上層，蓋住 M2 燈", tag="MAIN_STOP")
add(2, "標題列", "Bit Lamp（位元狀態指示燈）", 368, 10, 116, 30, dev="M", addr="3", dtype="Bit",
    states=["OFF：副線 停止（灰框）", "ON：副線 運轉（綠框）"], sim="副線　運轉", css="pill green",
    note="底層；M3＝X1F", tag="SUB_RUN")
add(2, "標題列", "Bit Lamp（位元狀態指示燈）", 368, 10, 116, 30, dev="M", addr="1", dtype="Bit",
    vis="M1 ON 顯示", states=["OFF：（不顯示）", "ON：副線 停線中（紅）"], sim="", css="pill red hidden",
    note="上層；M1＝副線（LR1~6）停線", tag="SUB_STOP")
add(3, "標題列", "Bit Lamp（位元狀態指示燈）", 492, 10, 120, 30, dev="M", addr="4", dtype="Bit",
    states=["OFF：速度 LOCAL", "ON：速度 REMOTE"], sim="速度　REMOTE", css="pill",
    note="M4＝X3E（主線）。M5（副線 X3F）如需顯示另加一顆", tag="SPD_REMOTE_MAIN")
for i, (t, wn) in enumerate([("監控", 10), ("機種設定", 11), ("訊號分配", 12), ("停線紀錄", 13)]):
    add("", "標題列", "Function Key（功能鍵）", 668 + i * 86, 4, 80, 40,
        states=[f"切換基本視窗 WD{wn}"], sim=t, css="nav" + (" on" if i == 0 else ""),
        note="本頁按鈕反白（用不同底色圖片）" if i == 0 else "", rw="—")

# ================= 2. 停線紅色橫條 =================
add(4, "停線橫條", "Rectangle（矩形）", 0, 50, 1024, 38, vis="M0 ON 顯示", sim="", css="stopbar",
    note="填色 #8E1B1F；顯示條件 M0", dev="M", addr="0", dtype="Bit", tag="MAIN_STOP")
add(4, "停線橫條", "Text（靜態文字）", 16, 56, 50, 26, vis="M0 ON 顯示", sim="停線", css="bartxt b")
add(5, "停線橫條", "Text（靜態文字）", 74, 56, 22, 26, vis="M0 ON 顯示", sim="LR", css="bartxt")
add(5, "停線橫條", "Numeric（數值）", 96, 56, 32, 26, dev="D", addr="8910", dtype="16-bit Unsigned",
    vis="M0 ON 顯示", fmt="整數 2 位，不補零；0＝無（可加 Word Lamp 0→空白）", sim="18", css="bartxt", tag="STOP_ST")
add(6, "停線橫條", "Word Lamp（多狀態指示燈）", 140, 56, 560, 26, dev="D", addr="8911", dtype="16-bit Unsigned",
    vis="M0 ON 顯示",
    states=["0：（空白）", "1：停止鈕（L 側）按下，同站按綠鈕解除", "2：停止鈕（R 側）按下，同站按綠鈕解除",
            "3：未完成離站，請回站完成管控項目", "4：工具 NG，請重做後按綠鈕", "5：台車未綁定（請刷引擎號碼）",
            "6：子站斷線，請檢查 CC-Link／子站電源", "7：A/B 同站衝突，請確認治具型式"],
    sim="停止鈕（L 側）按下，同站按綠鈕解除", css="bartxt left", note="無外框、透明底、白字靠左", tag="STOP_CAUSE")
add(7, "停線橫條", "Text（靜態文字）", 806, 56, 88, 26, vis="M0 ON 顯示", sim="已停線", css="bartxt right")
add(7, "停線橫條", "Numeric（數值）", 900, 56, 22, 26, dev="LW", addr="100", dtype="16-bit Unsigned",
    vis="M0 ON 顯示", fmt="2 位補零", sim="00", css="bartxt", note="巨集由 D8912 換算 分", tag="STOP_MM")
add(7, "停線橫條", "Text（靜態文字）", 922, 56, 8, 26, vis="M0 ON 顯示", sim=":", css="bartxt")
add(7, "停線橫條", "Numeric（數值）", 930, 56, 22, 26, dev="LW", addr="101", dtype="16-bit Unsigned",
    vis="M0 ON 顯示", fmt="2 位補零", sim="42", css="bartxt", note="巨集由 D8912 換算 秒", tag="STOP_SS")

# ================= 3. 上線綁定區 =================
add("", "上線綁定", "Rectangle（矩形）", 16, 96, 500, 102, sim="", css="panel greenline", note="綠框圓角")
add("", "上線綁定", "Text（靜態文字）", 28, 102, 70, 20, sim="上線綁定", css="lbl")
add(8, "上線綁定", "Bit Lamp（位元狀態指示燈）", 98, 102, 96, 20, dev="M", addr="24", dtype="Bit",
    vis="第一階段隱藏（顯示條件設常 OFF 位元 LB9000）", states=["OFF：治具讀碼器 斷線（紅字）", "ON：治具讀碼器 連線（綠字）"],
    sim="治具讀碼器 連線", css="ok small", status="待定", tag="JIG_READER_OK")
add(9, "上線綁定", "Bit Lamp（位元狀態指示燈）", 198, 102, 90, 20, dev="M", addr="20", dtype="Bit",
    states=["OFF：條碼槍 斷線（紅字）", "ON：條碼槍 連線（綠字）"], sim="條碼槍 連線", css="ok small",
    status="待寫", note="子站 7 心跳（功能 08）", tag="SUB7_HB")
add("", "上線綁定", "Text（靜態文字）", 28, 128, 18, 34, sim="治具", css="lbl vert")
add(10, "上線綁定", "Numeric（數值）", 54, 128, 70, 26, dev="D", addr="2950", dtype="16-bit Unsigned",
    vis="M1007 OFF 顯示（台車未進 LR7）", fmt="3 位補零 001~999", sim="[025]", css="val", status="已寫",
    note="暫存；顯示切換條件待確認", tag="JIG_NO_TMP")
add(10, "上線綁定", "Numeric（數值）", 54, 128, 70, 26, dev="D", addr="2954", dtype="16-bit Unsigned",
    vis="M1007 ON 顯示（LR7 有引擎）", fmt="3 位補零 001~999", sim="", css="val hidden", status="已寫",
    note="到位；與上一個重疊", tag="JIG_NO_POS")
add("", "上線綁定", "Text（靜態文字）", 130, 128, 22, 26, sim="↔", css="lbl blue")
add("", "上線綁定", "Text（靜態文字）", 156, 128, 18, 34, sim="引擎", css="lbl vert")
add(11, "上線綁定", "ASCII（字串）", 180, 128, 170, 26, dev="D", addr="2342", dtype="ASCII 20 字（10 words）",
    fmt="長度 10 words；不勾高低位元組交換", sim="[E2026A0001]", css="val", tag="ENG_NO")
add(12, "上線綁定", "Word Lamp（多狀態指示燈）", 28, 168, 32, 22, dev="D", addr="3713", dtype="16-bit Unsigned",
    states=["0：（空白）", "1：長（藍底）", "2：短（白框）"], sim="短", css="tag short", tag="BIND_JIGTYPE")
add(13, "上線綁定", "ASCII（字串）", 66, 168, 120, 22, dev="D", addr="3720", dtype="ASCII 20 字（10 words）",
    fmt="長度 10 words", sim="[機種B]", css="val sm", tag="BIND_MODEL")
add(14, "上線綁定", "Word Lamp（多狀態指示燈）", 192, 166, 150, 26, dev="D", addr="2960", dtype="16-bit Unsigned",
    states=["0：（空白）", "1：已綁定，等待上線（綠底）", "2：已綁定未讀到治具（橘）", "3：機種判別失敗（紅）",
            "4：治具已在線上（紅）", "5：引擎號碼重複（紅）", "6：LR7／等待區已有引擎（橘）", "7：（保留）",
            "8：治具格式錯誤（紅）", "9：空台車模式（藍）"], sim="已綁定，等待上線", css="state okfill", tag="BIND_RESULT")
add("", "上線綁定", "Line（線條）", 356, 104, 1, 86, css="vline")
add("", "上線綁定", "Text（靜態文字）", 366, 102, 70, 20, sim="等待上線", css="lbl")
add(15, "上線綁定", "Text（靜態文字）", 366, 130, 24, 20, sim="長", css="tag long")
add(15, "上線綁定", "Numeric（數值）", 394, 130, 60, 20, dev="D", addr="1000", dtype="16-bit Unsigned",
    fmt="引擎序號；0 顯示「無」（疊 Word Lamp 0→無）", sim="無", css="val sm", tag="WAIT_A_ENG")
add(15, "上線綁定", "Numeric（數值）", 458, 130, 50, 20, dev="D", addr="1012", dtype="16-bit Unsigned",
    fmt="治具編號 3 位補零", sim="", css="val sm hidden", tag="WAIT_A_JIG")
add(16, "上線綁定", "Text（靜態文字）", 366, 160, 24, 20, sim="短", css="tag short")
add(16, "上線綁定", "Numeric（數值）", 394, 160, 60, 20, dev="D", addr="1600", dtype="16-bit Unsigned",
    fmt="引擎序號；0 顯示「無」", sim="", css="val sm hidden", tag="WAIT_B_ENG")
add(16, "上線綁定", "Numeric（數值）", 394, 160, 110, 20, dev="D", addr="1612", dtype="16-bit Unsigned",
    fmt="治具編號 3 位補零", sim="[治具編號]", css="val sm", tag="WAIT_B_JIG")
add("", "上線綁定", "Bit Lamp（位元狀態指示燈）", 192, 104, 160, 20, dev="L", addr="1300", dtype="Bit",
    vis="L1300 ON 顯示", states=["ON：空台車模式：刷引擎號碼即解除（藍）"], sim="", css="hidden",
    note="PDF 註記「畫面未畫」，放在綁定區右上", tag="EMPTY_CART")
add("", "上線綁定", "Bit Lamp（位元狀態指示燈）", 192, 104, 160, 20, dev="M", addr="15", dtype="Bit",
    vis="M15 ON 顯示", states=["ON：LR7 台車未綁定，30 秒後停線（紅閃）"], sim="", css="hidden",
    note="L1301＝LR7 台車未綁定；M15＝未綁定且非空台車", tag="LR7_UNBOUND")

# ================= 4. 線上機種卡（17，待定） =================
for i, (x, jig, name, cnt, rng) in enumerate([(526, "短", "[機種B]", "8 台", "LR7 – LR15"),
                                               (770, "長", "[機種A]", "13 台", "LR16 – LR29")]):
    base = 110 + i * 20
    add("", "線上機種", "Rectangle（矩形）", x, 96, 238, 102, css="panel")
    add(17, "線上機種", "Text（靜態文字）", x + 12, 102, 80, 20, sim="線上機種", css="lbl")
    add(17, "線上機種", "Word Lamp（多狀態指示燈）", x + 12, 132, 28, 22, dev="LW", addr=str(base), dtype="16-bit Unsigned",
        states=["1：長", "2：短"], sim=jig, css="tag " + ("long" if jig == "長" else "short"), status="待定",
        note="PLC 未整理，暫用 LW 保留；建議功能 11 產生", tag=f"ONLINE{i+1}_JIG")
    add(17, "線上機種", "ASCII（字串）", x + 46, 128, 180, 30, dev="LW", addr=str(base + 1), dtype="ASCII 20 字（10 words）",
        sim=name, css="val big", status="待定", tag=f"ONLINE{i+1}_NAME")
    add(17, "線上機種", "Numeric（數值）", x + 12, 168, 40, 20, dev="LW", addr=str(base + 11), dtype="16-bit Unsigned",
        fmt="台數", sim=cnt, css="sub", status="待定", tag=f"ONLINE{i+1}_CNT")
    add(17, "線上機種", "Text（靜態文字）", x + 60, 168, 150, 20, sim=rng, css="sub", status="待定",
        note="站別範圍：PLC 給起訖站號後改 Numeric")

# ================= 5. 站別方塊 LR7~LR29 =================
TOOL = {7: ("扭控", 1), 11: ("扭控", 1), 24: ("扭控", 1), 13: ("氣動", 7), 18: ("線控", 8),
        20: ("氣密", 2), 25: ("ATLAS", 3), 27: ("加油", None)}
KMAP = {7: 0, 11: 1, 20: 2, 24: 3}
SIM = {  # 示意畫面（與 PDF 第 1 頁相同狀態）
    7: ("待完成", "短", "[機種B]", {0: 0, 1: 0}), 8: ("不需管控", "短", "[機種B]", {}), 9: ("已完成", "短", "[機種B]", {0: 1}),
    10: ("不需管控", "短", "[機種B]", {}), 11: ("已完成", "短", "[機種B]", {1: 1}), 12: ("無引擎", "", "", {}),
    13: ("待完成", "短", "[機種B]", {0: 0}), 14: ("不需管控", "短", "[機種B]", {}), 15: ("不需管控", "短", "[機種B]", {}),
    16: ("已完成", "長", "[機種A]", {0: 1}), 17: ("不需管控", "長", "[機種A]", {}), 18: ("停止中", "長", "[機種A]", {0: 0}),
    19: ("不需管控", "長", "[機種A]", {}), 20: ("待完成", "長", "[機種A]", {2: 0}), 21: ("不需管控", "長", "[機種A]", {}),
    22: ("已完成", "長", "[機種A]", {0: 1}), 23: ("無引擎", "", "", {}), 24: ("待完成", "長", "[機種A]", {1: 1, 0: 0}),
    25: ("已完成", "長", "[機種A]", {3: 1}), 26: ("不需管控", "長", "[機種A]", {}), 27: ("待完成", "長", "[機種A]", {4: 0}),
    28: ("不需管控", "長", "[機種A]", {}), 29: ("已完成", "長", "[機種A]", {0: 1}),
}
ST_STATES = ["0：無引擎（灰虛框，文字「無引擎」）", "1：不需管控（灰框）", "2：待完成（橘框橘字）",
             "3：已完成（綠框深綠底）", "4：停止中（紅框紅底）", "5：異常（紅框紅底）"]
ST_CSS = {"無引擎": "s0", "不需管控": "s1", "待完成": "s2", "已完成": "s3", "停止中": "s4", "異常": "s5"}
BW, BH, GAP = 77, 124, 6


def station(n, x, y):
    area = f"站別 LR{n}"
    st, jig, name, items = SIM[n]
    add(18, area, "Word Lamp（多狀態指示燈）", x, y, BW, BH, dev="D", addr=str(2840 + n), dtype="16-bit Unsigned",
        states=ST_STATES, sim=st, css="station " + ST_CSS[st], status="待寫",
        fmt="形狀＝圓角框，狀態文字靠左下", note="外框色＋狀態文字同一顆（功能 11 產生）", tag=f"LR{n}_STATE")
    add("", area, "Text（靜態文字）", x + 6, y + 4, 44, 20, sim=f"LR{n}", css="stname" + (" dim" if st == "無引擎" else ""))
    add(19, area, "Bit Lamp（位元狀態指示燈）", x + 50, y + 5, 22, 18, dev="M", addr=str(1080 + n), dtype="Bit",
        vis=f"M{1000+n} ON 顯示（有引擎）", states=["OFF：短（白框）", "ON：長（藍底）"],
        sim=jig, css="tag " + ("long" if jig == "長" else "short") + ("" if jig else " hidden"), tag=f"LR{n}_LONG")
    add(20, area, "Word Lamp（多狀態指示燈）", x + 6, y + 25, 66, 16, dev="D", addr=str(2200 + 20 * n + 1),
        dtype="16-bit Unsigned", vis=f"M{1000+n} ON 顯示", states=["機種代碼 1~100 → 機種名稱（對照表待提供）"],
        sim=name, css="mname" + ("" if name else " hidden"), status="待定", tag=f"LR{n}_MODEL")
    req, done = 2800 + n, 2200 + 20 * n + 14

    def item(slot, label, bit, extra=""):
        rd, ra = dbit(done, bit)
        vd, _ = dbit(req, bit)
        simv = items.get(bit, None)
        css = "item " + ("hidden" if simv is None else ("done" if simv else "todo"))
        add(21, area, "Bit Lamp（位元狀態指示燈）", x + 5, y + 44 + slot * 20, 67, 18, dev="D_Bit", addr=ra,
            dtype="Word 位元（D_Bit）", vis=f"{vd} ON 顯示（需求位元）",
            states=[f"OFF：{label}（橘虛框）", f"ON：✓ {label}（綠底）"],
            sim=("✓ " if simv else "") + label + extra, css=css, note=f"讀 {rd}", tag=f"LR{n}_DONE_B{bit}")

    item(0, "綠鈕", 0)
    if n in TOOL:
        t, b = TOOL[n]
        if t == "扭控":
            k = KMAP[n]
            done_tq = items.get(1)
            item(1, "扭控", 1, " 4/4" if done_tq else (" 2/4" if done_tq is not None else ""))
            vd, _ = dbit(req, 1)
            add(22, area, "Numeric（數值）", x + 44, y + 65, 12, 16, dev="D", addr=str(6000 + 100 * k + 20),
                dtype="16-bit Unsigned", vis=f"{vd} ON 顯示", fmt="1 位", sim="", css="hidden", status="待寫",
                note="已 OK 顆數；疊在扭控燈右側（燈文字只放「扭控」）", tag=f"TQ{k}_OKCNT")
            add(22, area, "Numeric（數值）", x + 58, y + 65, 12, 16, dev="D", addr=str(6000 + 100 * k + 21),
                dtype="16-bit Unsigned", vis=f"{vd} ON 顯示", fmt="1 位，前置文字「/」", sim="", css="hidden",
                status="待寫", note="要求顆數", tag=f"TQ{k}_REQCNT")
        elif t == "加油":
            for j, (lb, bb) in enumerate([("#90", 4), ("#30", 5), ("寒帶", 6)]):
                rd, ra = dbit(done, bb)
                vd, _ = dbit(req, bb)
                simv = items.get(bb)
                add(21, area, "Bit Lamp（位元狀態指示燈）", x + 5 + j * 23, y + 64, 21, 18, dev="D_Bit", addr=ra,
                    dtype="Word 位元（D_Bit）", vis=f"{vd} ON 顯示", states=[f"OFF：{lb}（橘）", f"ON：✓{lb}（綠）"],
                    sim=lb, css="item " + ("hidden" if simv is None else ("done" if simv else "todo")) + " tiny",
                    note=f"讀 {rd}", status="待寫", tag=f"LR{n}_DONE_B{bb}")
        else:
            item(1, t, b)
    add(23, area, "Word Lamp（多狀態指示燈）", x + 5, y + 86, 67, 16, dev="D", addr=str(3140 + n), dtype="16-bit Unsigned",
        vis=f"L{1240+n} ON 顯示（本站停止中）", states=["0：（空白）", "1：停止鈕 L（紅字）", "2：停止鈕 R（紅字）"],
        sim="停止鈕 L" if n == 18 else "", css="stoptxt" + ("" if n == 18 else " hidden"), tag=f"LR{n}_STOPSIDE")
    add(38, area, "Combo Button（組合按鈕）", x, y, BW, BH, dev="D", addr="3080", dtype="16-bit Unsigned", rw="W",
        states=[f"動作 1：Set Word D3080 ← {n}", "動作 2：切換基本視窗 WD14（單站明細）"], sim="", css="touch",
        note="透明、無外框，放在本站所有物件最上層", tag="DETAIL_ST")


for i, n in enumerate(range(7, 19)):
    station(n, 16 + i * (BW + GAP), 206)
for i, n in enumerate(range(19, 30)):
    station(n, 16 + i * (BW + GAP), 338)
# 圖例（靜態）
for j, (t, c) in enumerate([("已完成", "s3"), ("待完成", "s2"), ("不需管控", "s1"), ("停止 / 異常", "s4"), ("無引擎", "s0")]):
    add("", "圖例", "Rectangle（矩形）", 932, 350 + j * 20, 12, 12, css="legend " + c)
    add("", "圖例", "Text（靜態文字）", 948, 346 + j * 20, 70, 20, sim=t, css="sub")

# ================= 6. 工具卡 =================
CW, CH = 324, 100
cards = [(16, 470), (350, 470), (684, 470), (16, 578), (350, 578), (684, 578)]


def card_frame(x, y, title, conn_addr=None, conn_no=None, conn_sim="連線正常", conn_status="待寫"):
    area = title
    add("", area, "Rectangle（矩形）", x, y, CW, CH, css="panel card")
    add("", area, "Text（靜態文字）", x + 12, y + 8, 180, 22, sim=title, css="ctitle")
    if conn_addr is not None:
        add(conn_no, area, "Bit Lamp（位元狀態指示燈）", x + CW - 110, y + 8, 100, 20, dev="M", addr=conn_addr,
            dtype="Bit", states=["OFF：斷線（紅字）", "ON：" + conn_sim + "（綠字）"], sim=conn_sim, css="ok small right",
            status=conn_status, tag=f"HB_M{conn_addr}")


def model_line(x, y, n, area, sub, chaddr=None, no_ch=None):
    add("", area, "Text（靜態文字）", x + 12, y + 34, 96, 20, sim=sub, css="sub")
    add(19, area, "Bit Lamp（位元狀態指示燈）", x + 110, y + 34, 22, 18, dev="M", addr=str(1080 + n), dtype="Bit",
        states=["OFF：短", "ON：長"], sim="短" if n in (7, 11) else "長", css="tag " + ("short" if n in (7, 11) else "long"),
        tag=f"LR{n}_LONG")
    add(20, area, "Word Lamp（多狀態指示燈）", x + 136, y + 34, 70, 18, dev="D", addr=str(2200 + 20 * n + 1),
        dtype="16-bit Unsigned", states=["機種代碼 → 名稱"], sim="[機種B]" if n in (7, 11) else "[機種A]",
        css="mname", status="待定", tag=f"LR{n}_MODEL")
    if chaddr:
        add(no_ch, area, "Text（靜態文字）", x + 214, y + 34, 44, 20, sim="程式 Ch.", css="sub")
        add(no_ch, area, "Numeric（數值）", x + 258, y + 34, 30, 20, dev="D", addr=str(chaddr), dtype="16-bit Unsigned",
            fmt="2 位補零", sim="[03]" if n == 7 else ("[05]" if n == 11 else "[08]"), css="val sm", status="待寫",
            tag=f"LR{n}_TQ_CH")


def torque_card(x, y, n, k, conn, simcnt, done, last):
    area = f"扭控機 LR{n}"
    card_frame(x, y, f"扭控機　LR{n}", conn, 24)
    model_line(x, y, n, area, "Handy 2000", 7100 + 20 * k + 3, 25)
    add(26, area, "Numeric（數值）", x + 12, y + 62, 22, 30, dev="D", addr=str(6000 + 100 * k + 20), dtype="16-bit Unsigned",
        fmt="1 位，字高 24", sim=simcnt[0], css="big", status="待寫", tag=f"TQ{k}_OKCNT")
    add(26, area, "Text（靜態文字）", x + 34, y + 62, 12, 30, sim="/", css="big")
    add(26, area, "Numeric（數值）", x + 46, y + 62, 22, 30, dev="D", addr=str(6000 + 100 * k + 21), dtype="16-bit Unsigned",
        fmt="1 位，字高 24", sim=simcnt[1], css="big", status="待寫", tag=f"TQ{k}_REQCNT")
    rd, ra = dbit(2200 + 20 * n + 14, 1)
    add(27, area, "Bit Lamp（位元狀態指示燈）", x + 76, y + 66, 46, 24, dev="D_Bit", addr=ra, dtype="Word 位元（D_Bit）",
        vis=f"D{2800+n} b01 ON 顯示（需求）", states=["OFF：鎖付中（橘虛框）", "ON：OK（綠底）"],
        sim="OK" if done else "鎖付中", css="state " + ("okfill" if done else "todo"), status="待寫", note=f"讀 {rd}",
        tag=f"LR{n}_DONE_B1")
    add(28, area, "Text（靜態文字）", x + 126, y + 68, 40, 20, sim="上一顆", css="sub")
    add(28, area, "Numeric（數值）", x + 164, y + 68, 64, 20, dev="D", addr=str(6000 + 100 * k + 22), dtype="16-bit Signed",
        fmt="小數 1 位（×10），後置 N·m", sim=last[0], css="val sm", status="待寫", tag=f"TQ{k}_LAST_T")
    add(28, area, "Numeric（數值）", x + 230, y + 68, 44, 20, dev="D", addr=str(6000 + 100 * k + 23), dtype="16-bit Unsigned",
        fmt="整數，後置 °", sim=last[1], css="val sm", status="待寫", tag=f"TQ{k}_LAST_A")
    add(28, area, "Word Lamp（多狀態指示燈）", x + 278, y + 68, 36, 20, dev="D", addr=str(6000 + 100 * k + 24),
        dtype="16-bit Unsigned", states=["0：OK（綠字）", "1：TH（紅）", "2：TL（紅）", "3：AH（紅）", "4：AL（紅）"],
        sim="OK", css="ok", status="待寫", tag=f"TQ{k}_LAST_J")


torque_card(*cards[0], 7, 0, "20", ("2", "4"), False, ("[12.5] N·m", "[145]°"))
torque_card(*cards[1], 11, 1, "21", ("4", "4"), True, ("[24.8] N·m", "[92]°"))
torque_card(*cards[3], 24, 3, "23", ("4", "4"), True, ("[45.1] N·m", "[110]°"))

# 氣密 LR20
x, y = cards[2]
area = "氣密機 LR20"
card_frame(x, y, "氣密機　LR20", "22", 32)
model_line(x, y, 20, area, "LS-1866")
add(29, area, "Word Lamp（多狀態指示燈）", x + 12, y + 62, 100, 30, dev="D", addr="6210", dtype="16-bit Unsigned",
    states=["0：—（未判定）", "1：OK（綠底）", "2：NG（紅底）", "3：測試中（橘虛框）"], sim="測試中", css="state todo",
    status="待寫", tag="LEAK_STATE")
add(30, area, "Text（靜態文字）", x + 124, y + 58, 80, 18, sim="上一台 洩漏量", css="sub")
add(30, area, "Numeric（數值）", x + 206, y + 58, 80, 18, dev="D", addr="6220", dtype="32-bit Signed",
    fmt="小數 3 位（×1000），顯示正負號", sim="[+0.012]", css="val sm", status="待寫", tag="LEAK_VAL")
add(31, area, "Word Lamp（多狀態指示燈）", x + 124, y + 78, 100, 18, dev="D", addr="6222", dtype="16-bit Unsigned",
    states=["2：GOOD（綠）", "1：Lo NG（紅）", "4：Hi NG（紅）", "9：LL（紅）", "12：HH（紅）", "13：ERROR（紅）",
            "其他：—"], sim="GOOD", css="ok", status="待寫", note="Word Lamp 模式用「數值」對應狀態", tag="LEAK_JUDGE")

# ATLAS LR25
x, y = cards[4]
area = "ATLAS 扭控 LR25"
card_frame(x, y, "ATLAS 扭控　LR25")
add("", area, "Text（靜態文字）", x + CW - 80, y + 8, 70, 20, sim="接點訊號", css="sub right")
model_line(x, y, 25, area, "CC-Link 輸入")
rd, ra = dbit(2714, 3)
add(33, area, "Bit Lamp（位元狀態指示燈）", x + 12, y + 62, 120, 30, dev="D_Bit", addr=ra, dtype="Word 位元（D_Bit）",
    vis="D2825 b03 ON 顯示（需求）", states=["OFF：等待（橘框）", "ON：完成 OK（綠底）"], sim="完成　OK", css="state okfill big",
    status="待寫", note="讀 D2714 b3", tag="LR25_DONE_B3")
add(33, area, "Text（靜態文字）", x + 140, y + 68, 170, 20, sim="只有 OK 接點，無數值", css="sub")

# 加油 LR27
x, y = cards[5]
area = "加油機 LR27"
card_frame(x, y, "加油機　LR27", "23", 34, conn_sim="子站 24 連線")
model_line(x, y, 27, area, "#90／#30／寒帶")
for j, (lb, b) in enumerate([("#90", 0), ("#30", 1), ("寒帶", 2)]):
    add(35, area, "Bit Lamp（位元狀態指示燈）", x + 12 + j * 70, y + 62, 64, 30, dev="D_Bit", addr=dbit(7167, b)[1],
        dtype="Word 位元（D_Bit）", states=[f"OFF：{lb} —（灰）", f"ON：{lb} 要加（橘底亮燈）"],
        sim=lb + (" 要加" if b == 0 else " —"), css="state " + ("todo" if b == 0 else "off"), status="待寫",
        note=f"燈號要求 D7167 b{b}", tag=f"OIL_REQ_B{b}")
    add(36, area, "Bit Lamp（位元狀態指示燈）", x + 12 + j * 70, y + 62, 64, 30, dev="D_Bit", addr=dbit(6350, b)[1],
        dtype="Word 位元（D_Bit）", vis=f"D6350 b{b:02d} ON 顯示", states=["ON：加油中（閃爍）"], sim="", css="hidden",
        status="待寫", note="疊在對應 #35 燈上層，ON 時顯示「加油中」閃爍", tag=f"OIL_RUN_B{b}")
    add(37, area, "Bit Lamp（位元狀態指示燈）", x + 222, y + 60 + j * 12, 92, 12, dev="D_Bit", addr=dbit(2754, 4 + b)[1],
        dtype="Word 位元（D_Bit）", states=[f"OFF：{lb} 未完成", f"ON：{lb} 加完熄燈（綠）"],
        sim=f"{lb} " + ("加油中" if b == 0 else "—"), css="sub", status="待寫", tag=f"LR27_DONE_B{4+b}")

# 頁尾
add("", "頁尾", "Text（靜態文字）", 16, 738, 300, 20, sim="點站別方塊可看該站明細", css="sub")

# ---------------- Tag 彙整 ----------------
tags = {}
for o in objs:
    if o["tag"] and o["dev"]:
        key = (o["dev"], o["addr"])
        if key not in tags:
            tags[key] = dict(name=o["tag"], plc=LOCAL if o["dev"] in ("LW", "LB") else PLC, dev=o["dev"], addr=o["addr"],
                             dtype=o["dtype"], comment=f"#{o['no']} {o['area']}", status=o["status"])

json.dump(dict(objs=objs, tags=list(tags.values()), colors=C), open(os.path.join(OUT, "model.json"), "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)
print(len(objs), "objects,", len(tags), "tags")
