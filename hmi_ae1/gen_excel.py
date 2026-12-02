# -*- coding: utf-8 -*-
"""由 model.json 產生 EBPro 建置表 Excel、Address Tag CSV、巨集文字檔。"""
import json, os, csv
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.drawing.image import Image as XImg

OUT = os.path.dirname(os.path.abspath(__file__))
M = json.load(open(os.path.join(OUT, "model.json"), encoding="utf-8"))
FN = "Microsoft JhengHei"
HDR = PatternFill("solid", fgColor="1F3864")
YEL = PatternFill("solid", fgColor="FFF2CC")
ORG = PatternFill("solid", fgColor="FCE4D6")
thin = Side(style="thin", color="BFBFBF")
BD = Border(left=thin, right=thin, top=thin, bottom=thin)


def disp(o):
    if o["dev"] == "D_Bit":
        return f"D{o['addr'][:-2]} b{int(o['addr'][-2:], 16)}"
    if o["dev"] in ("", None):
        return ""
    return f"{o['dev']}{o['addr']}"


def header(ws, cols, widths, row=1):
    for i, (c, w) in enumerate(zip(cols, widths), 1):
        cell = ws.cell(row=row, column=i, value=c)
        cell.font = Font(name=FN, bold=True, color="FFFFFF")
        cell.fill = HDR
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        cell.border = BD
        ws.column_dimensions[cell.column_letter].width = w
    ws.freeze_panes = ws.cell(row=row + 1, column=1)


def body(ws, r, vals, fill=None):
    for i, v in enumerate(vals, 1):
        c = ws.cell(row=r, column=i, value=v)
        c.font = Font(name=FN, size=10)
        c.alignment = Alignment(vertical="top", wrap_text=True)
        c.border = BD
        if fill:
            c.fill = fill


wb = Workbook()
# ---------- 1. 說明 ----------
ws = wb.active
ws.title = "說明"
ws.column_dimensions["A"].width = 22
ws.column_dimensions["B"].width = 100
info = [
    ("專案", "AE-1 防忘監控　主控台 9.7 吋 HMI　第一頁「監控」（WD10）"),
    ("依據", "AE-1 防忘監控畫面 PDF p.1 畫面、p.2 PLC 位址對照（主站位址配置表 v1.6，2026-11-27）"),
    ("HMI 機型", "Weintek cMT3092X（9.7 吋 1024×768，橫式）；EasyBuilder Pro 6.10"),
    ("PLC", "三菱 FX5S（iQ-F）乙太網路。EBPro：系統參數 ▸ 裝置清單 ▸ 新增 ▸ 名稱「FX5S」、製造商 Mitsubishi Electric、驅動「Mitsubishi FX5U Binary Mode (Ethernet)」、PLC IP＝FX5S 的 IP、埠 4999、站號 255"),
    ("GX Works3 設定", "參數 ▸ FX5SCPU ▸ 模組參數 ▸ 乙太網路埠 ▸ 通訊資料代碼＝二進位；對象裝置連接配置 ▸ 拖入「SLMP 連接模組」、協定 TCP、埠號 4999（與 HMI 相同）→ 反映設定並關閉 → 寫入 PLC 後重新上電。HMI 與 PLC 同網段"),
    ("視窗編號", "WD10 監控（本頁）、WD11 機種設定、WD12 訊號分配、WD13 停線紀錄、WD14 單站明細；開機視窗＝WD10"),
    ("背景", "視窗背景色 #161B22（暗色）；字型建議 微軟正黑體，數值字型用同一套避免高度不齊"),
    ("物件數", f"{len(M['objs'])} 個（含靜態文字／矩形）；Address Tag {len(M['tags'])} 筆"),
    ("建置步驟", "1) 新專案選機型與 PLC → 2) Library ▸ Address Tag 匯入「AddressTag_W10.csv」（先匯出一份空白範本對欄位）→ "
              "3) 新增巨集「STOP_TIME」（巨集.txt），設週期執行 1 s → 4) 依「物件建置表」X/Y/W/H 擺放（可把 W10_bg.png 放底層當對位參考，完成後刪除）→ "
              "5) 先做一個站別方塊（LR7 共 8~10 個物件），群組後複製 22 次，再逐站改位址（站別位址偏移不同：N、20N、100k，不能用多重複製一次遞增）"),
    ("疊放順序", "同位置多個物件：下層在前、上層在後（表中順序即建立順序）。Combo Button（#38）一定放在每個站別方塊最上層，透明無外框"),
    ("D_Bit 位址", "表中「EBPro 輸入」欄＝字位址＋2 位 16 進位位元號（例 D2354 b1 → 235401）。請以 EBPro 位址輸入框的格式提示為準"),
    ("狀態欄", "已寫＝PLC 程式已產生；待寫＝位址已配置、程式未寫；待定＝位址未配置（黃底）"),
    ("限制說明", "EBPro 專案檔（.emtp/.cmtp）為專有格式，無法由外部直接產生；本檔提供可直接照表建置的完整物件規格、Tag 匯入檔與巨集"),
]
for i, (a, b) in enumerate(info, 1):
    ws.cell(row=i, column=1, value=a).font = Font(name=FN, bold=True)
    c = ws.cell(row=i, column=2, value=b)
    c.font = Font(name=FN)
    c.alignment = Alignment(wrap_text=True, vertical="top")
    ws.row_dimensions[i].height = 48 if len(b) > 90 else 20

# ---------- 2. 畫面預覽 ----------
ws = wb.create_sheet("畫面預覽")
ws["A1"] = "示意狀態（與 PDF p.1 相同）"
ws["A1"].font = Font(name=FN, bold=True, size=12)
img = XImg(os.path.join(OUT, "W10_sim.png")); img.width, img.height = 1024, 768
ws.add_image(img, "A3")
ws["Q1"] = "物件編號疊圖（黃色編號＝物件建置表「物件ID」後 3 碼）"
ws["Q1"].font = Font(name=FN, bold=True, size=12)
img2 = XImg(os.path.join(OUT, "W10_ids.png")); img2.width, img2.height = 1024, 768
ws.add_image(img2, "Q3")

# ---------- 3. 物件建置表 ----------
ws = wb.create_sheet("物件建置表")
cols = ["物件ID", "PDF#", "區域", "EBPro 物件", "X", "Y", "W", "H", "PLC/HMI", "讀寫位址", "EBPro 裝置", "EBPro 輸入",
        "資料類型", "R/W", "顯示條件（Visibility）", "狀態／文字／動作", "格式", "備註", "程式狀態"]
header(ws, cols, [9, 5, 13, 24, 5, 5, 5, 5, 9, 12, 8, 9, 16, 5, 26, 44, 22, 30, 8])
for r, o in enumerate(M["objs"], 2):
    plc = "" if not o["dev"] else ("Local HMI" if o["dev"] in ("LW", "LB") else "FX5S")
    fill = YEL if o["status"] == "待定" else (ORG if o["status"] == "待寫" and o["dev"] else None)
    body(ws, r, [o["oid"], o["no"], o["area"], o["type"], o["x"], o["y"], o["w"], o["h"], plc, disp(o), o["dev"], o["addr"],
                 o["dtype"], o["rw"] if o["dev"] or o["type"].startswith("Function") else "", o["vis"],
                 "\n".join(o["states"]) if o["states"] else o["sim"], o["fmt"], o["note"],
                 o["status"] if o["dev"] else ""], fill)
ws.auto_filter.ref = f"A1:S{len(M['objs'])+1}"

# ---------- 4. Address Tag ----------
ws = wb.create_sheet("Address Tag")
tcols = ["Tag 名稱", "PLC 名稱", "裝置", "位址", "資料類型", "說明", "程式狀態"]
header(ws, tcols, [20, 12, 8, 10, 22, 30, 9])
rows = sorted(M["tags"], key=lambda t: (t["dev"], int(t["addr"], 16) if t["dev"] == "D_Bit" else int(t["addr"])))
for r, t in enumerate(rows, 2):
    body(ws, r, [t["name"], t["plc"], t["dev"], t["addr"], t["dtype"], t["comment"], t["status"]],
         YEL if t["status"] == "待定" else None)
with open(os.path.join(OUT, "AddressTag_W10.csv"), "w", encoding="utf-8-sig", newline="") as f:
    w = csv.writer(f)
    w.writerow(["Name", "PLC", "Device", "Address", "DataType", "Comment"])
    for t in rows:
        w.writerow([t["name"], t["plc"], t["dev"], t["addr"], t["dtype"], t["comment"]])

# ---------- 5. 巨集 ----------
MACRO = """// 巨集名稱：STOP_TIME　（Macro ▸ 新增；勾「週期執行」1000 ms，或由 PLC 觸發）
// 功能：D8912 已停線秒數 → LW100 分、LW101 秒，給 #7「已停線 mm:ss」兩個 Numeric 顯示
macro_command main()
short sec, mm, ss
GetData(sec, "FX5S", D, 8912, 1)
if sec < 0 then
    sec = 0          // 超過 32767 秒（9 小時）視為異常，顯示 00:00
end if
mm = sec / 60
ss = sec % 60
if mm > 99 then
    mm = 99
end if
SetData(mm, "Local HMI", LW, 100, 1)
SetData(ss, "Local HMI", LW, 101, 1)
end macro_command
"""
open(os.path.join(OUT, "Macro_STOP_TIME.txt"), "w", encoding="utf-8").write(MACRO)
ws = wb.create_sheet("巨集")
ws.column_dimensions["A"].width = 100
for i, line in enumerate(MACRO.splitlines(), 1):
    ws.cell(row=i, column=1, value=line).font = Font(name="Consolas", size=10)

# ---------- 6. 待確認 ----------
ws = wb.create_sheet("待確認")
header(ws, ["#", "項目", "說明／建議", "負責"], [5, 22, 90, 10])
todo = [
    ("D 暫存器範圍（重要）", "D8910~D8912 已超過 iQ-F 預設 D0~D7999；請在 GX Works3 ▸ CPU 參數 ▸ 記憶體／軟元件設定確認 D 點數已擴充（FX5S 能否擴充請查手冊）。否則 HMI 會出現位址錯誤", "PLC"),
    ("PLC 驅動／埠號", "EBPro 驅動名稱以 6.10 清單為準（FX5U Binary Mode (Ethernet)，iQ-F 共用）；埠 4999 須與 GX Works3 SLMP 模組一致；多台 HMI 每台一個埠", "電控"),
    ("#10 治具編號切換", "D2950（暫存）/ D2954（到位）切換條件暫用 M1007（LR7 有引擎），請確認", "PLC"),
    ("#15/#16 等待上線 0＝無", "Numeric 無法顯示「無」，建議疊一顆 Word Lamp（值 0 顯示「無」、其他透明）", "HMI"),
    ("#17 線上機種卡", "PLC 未整理；暫用 LW110~LW151 保留，建議功能 11 產生機種名、長短、台數、站別起訖", "PLC"),
    ("#20 站別機種名稱", "PLC 只有機種代碼 D2200+20N+1；需提供代碼→名稱對照表（Word Lamp 狀態文字），或功能 11 產生 ASCII", "業主/PLC"),
    ("#8 治具讀碼器 M24", "第一階段不產生，物件保留但隱藏（顯示條件接常 OFF 的 LB9000）", "—"),
    ("#18 站別狀態 D2840+N", "功能 11 產生（待寫）；PLC 未完成前畫面外框全為「無引擎」", "PLC"),
    ("#22~#37 子站資料", "功能 08 心跳、扭控／氣密／加油資料皆待寫；上線前逐項點檢", "PLC"),
    ("#7 已停時間", "巨集換算 mm:ss；若 PLC 可直接給分／秒兩個字，可省巨集", "PLC"),
    ("D_Bit 位址格式", "依 EBPro 該驅動的位址提示確認（字位址＋位元號的位數與進制）", "HMI"),
    ("M5 副線 REMOTE", "標題只顯示主線速度 M4；副線 M5 是否顯示請確認", "業主"),
]
for r, (a, b, c) in enumerate(todo, 2):
    body(ws, r, [r - 1, a, b, c])
ws.cell(row=len(todo) + 3, column=2, value="來源").font = Font(name=FN, bold=True)
ws.cell(row=len(todo) + 3, column=3, value="AE-1 防忘監控畫面（主控台 9.7 吋 HMI）PDF p.1~2；主站位址配置表 v1.6（2026-11-27）").font = Font(name=FN)


# ---------- 7. 匯入入口 ----------
ws = wb.create_sheet("匯入入口", 1)
header(ws, ["步驟", "要匯入的檔案", "EBPro 6.10 入口（英文介面／中文介面）", "操作", "備註"], [6, 24, 46, 60, 34])
imp = [
    ("1", "（無，先建裝置）", "Project ▸ System Parameters ▸ Device ▸ New Device/Server\n專案 ▸ 系統參數 ▸ 裝置清單 ▸ 新增", "名稱 FX5S；Mitsubishi FX5U Binary Mode (Ethernet)；IP、埠 4999、站號 255", "名稱必須是 FX5S，Tag 與巨集才對得上"),
    ("2", "AddressTag_W10.csv", "Project ▸ Address（Address Tag Library）▸ Import CSV…\n專案 ▸ 位址標籤庫 ▸ 匯入 CSV", "選檔 → 選「取代既有標籤」→ 確定", "欄位格式待 6.10 匯出範本核對"),
    ("2'", "GX Works3 全域標籤 XML（選用）", "System Parameters ▸ Device ▸ 選 FX5S ▸ Settings ▸ Import Tags\n系統參數 ▸ 裝置 ▸ FX5S ▸ 設定 ▸ 匯入標籤", "GX Works3 匯出全域標籤 XML 後選檔、勾選要用的標籤", "只有 PLC 程式用標籤（Label）時才需要"),
    ("3", "Macro_STOP_TIME.txt", "Project ▸ Macro ▸ New\n專案 ▸ 巨集 ▸ 新增", "名稱 STOP_TIME → 整段貼上 → Compile 0 錯誤 → 勾「週期執行」1000 ms", "巨集不能匯入檔案，只能貼上"),
    ("4", "W10_bg.png（對位用）", "Library ▸ Picture ▸ Import\n資料庫 ▸ 圖片庫 ▸ 匯入", "放 WD10 最底層、X0 Y0 1024×768，物件擺完後刪除", ""),
    ("5", "畫面物件 323 個", "（無匯入入口）", "照「物件建置表」X/Y/W/H 擺放；Object ▸ Bit Lamp / Word Lamp / Numeric / ASCII / Combo Button…", "EBPro 不支援外部檔案匯入物件或視窗"),
    ("6", "編譯／模擬", "Project ▸ Compile、Offline Simulation / Online Simulation", "Online Simulation 可直接連 FX5S 測試位址", ""),
    ("7", "下載到 cMT3092X", "Project ▸ Download (PC→HMI)", "乙太網路，填 HMI IP", ""),
]
for r, row in enumerate(imp, 2):
    body(ws, r, list(row))
    ws.row_dimensions[r].height = 36

wb.save(os.path.join(OUT, "AE-1_HMI_WD10_監控_EBPro建置表.xlsx"))
print("saved")
