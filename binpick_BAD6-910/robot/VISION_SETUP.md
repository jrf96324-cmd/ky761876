# iRVision 3D 設定清單：Vision Process `BP_3D_GEAR`

> 選單名稱依控制器軟體版本（V9.x／V10.x）略有差異，請以實機 iRVision 設定畫面為準。

## A. 事前準備
1. 確認選配：iRVision 3D Area Sensor（或 3DV Sensor）、3D 干涉迴避（Interference Avoidance）、中文顯示（TP 註解使用中文時需要；沒有就把 `!` 註解改成英文）。
2. 系統變數 `$UALRM_MSG[1..5]` 設定使用者警報文字：
   | UALM | 內容 |
   |---|---|
   | 1 | BIN EMPTY - REFILL |
   | 2 | FLIP A NOT READY |
   | 3 | FLIP B GRIP NG |
   | 4 | GRIPPER TIMEOUT |
   | 5 | OUTFEED NOT READY |
3. `$WAITTMOUT` 的單位請在實機確認後調整 BP_GRIP／BP_FLIP／BP_PLACE 內的數值。

## B. 座標與校正
1. Tool Frame 1：撐爪中心，深入內孔 5 mm 處（6 點法＋實際插入孔確認）。
2. User Frame 1：料箱底面（三點法），**視覺補正基準與取料教點都使用 UF1**。
3. Camera Calibration：3D 感測器以校正板校正，殘差目標 ≤ 0.3 mm。

## C. Vision Process 建立
1. 新增 **3D Area Sensor Vision Process**，名稱 `BP_3D_GEAR`，Offset Mode＝Found Position（User），Application UF＝1。
2. 取像：開啟多段曝光（HDR）；投影亮度調到軸套亮面不飽和。
3. 主工具：**3D Plane Locator**（或 3D Blob Locator）
   - 找齒盤平面，面積限制約 3000～4500 mm²（依實際外徑換算）。
   - 輸出：XYZ＋法向量（W/P）。
4. 子工具 1：**2D GPM Locator**（在主工具找到的區域內）
   - Model 1：A 面（凸台朝上）。以軸套頂面圓環、大孔、2 小孔作強調區。
   - Model 2：B 面（刻字＋焊道環）。
   - 分數門檻 ≥ 70，角度搜尋 ±180°（取得 R 相位）。
5. 子工具 2：**3D 高度量測**（以軸套中心 Ø10 圓區域的高度減去齒盤平面高度）
   - 輸出到 Measurement Output：`MES[1]`＝高度差（mm）、`MES[2]`＝平面傾斜角（deg）、`MES[3]`＝GPM 分數。
6. 干涉迴避：
   - 料箱模型：輸入內尺寸與壁高。
   - 夾爪模型：撐爪圓柱 Ø14×L40＋夾爪本體 Ø60×L80。
   - 勾選「剔除干涉候選」。
7. 排序：依 Z 由高到低；最多輸出 10 筆。
8. 為 Model 1、Model 2 各設 Reference Position，並在 TP 教點 P[10]（A 面）、P[11]（B 面）。

## D. 驗收測試
| 測試 | 次數 | 標準 |
|---|---|---|
| 單件 A 面平放 | 50 | 辨識 100%、面別正確 100% |
| 單件 B 面平放 | 50 | 辨識 100%、面別正確 100% |
| 傾斜 15°／30° | 各 30 | 取料成功 ≥ 98% |
| 滿箱亂堆，連續取到空 | 3 箱 | 平均重取率 ≤ 5%、面別誤判 0 |
| 高度門檻驗證 | — | 記錄 MES[1] 分佈；A/B 兩群間隔 ≥ 4 mm |
