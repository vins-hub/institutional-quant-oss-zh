[← 回 README](../README.md) · [← Ch 05](05-three-tools-stack.md)

# 第 06 章：跟 Jason Zhu 109 個 repo 對比 — 地圖 vs 指南

> **核心句**：[@GoSailGlobal 的 109 個量化開源 repo](https://github.com/vins-hub/algo-trading-oss-stack-zh) 是**地圖**——告訴你「**整個生態長什麼樣**」。@WEB3_furture 的 3 個機構級 repo 是**指南**——告訴你「**這 3 個值得真的學**」。兩者完美互補。

---

## 兩個來源的本質差別

| 維度 | @GoSailGlobal | @WEB3_furture |
|---|---|---|
| 廣度 | 109 個 repo | 3 個 repo |
| 深度 | 每個 1 段話 | 每個一大段 + GitHub link |
| 目標 | 「**你知道有什麼**」 | 「**你直接上手**」 |
| 風格 | Map / Index | Curated picks |
| 適合 | 找具體工具 | 找重點工具 |

**用一句話**：Jason 給你 109 個選項，@WEB3_furture 告訴你「**這 3 個最值得**」。

---

## 109 個 repo 中有沒有提到這 3 個？

Jason 的 109 個 repo 列表（按 [Ch 03 of algo-trading-oss-stack-zh](https://github.com/vins-hub/algo-trading-oss-stack-zh/blob/master/content/03-top-projects.md)）涵蓋：

| 類型 | Jason 列出範例 |
|---|---|
| CEX integration | CCXT |
| 技術指標 | ta-lib, pandas-ta |
| Backtest framework | Backtrader, zipline, vectorbt |
| Live trading | Freqtrade, Hummingbot, Jesse |
| Institutional | QuantLib, QuantConnect Lean |
| Microstructure | hftbacktest |
| Performance | pyfolio, empyrical |
| Data | Polygon Python, yfinance |

**注意**：
- ✅ Jason 有提到 **QuantLib**（衍生品定價 C++ 庫），跟 gs-quant 部分重疊
- ❌ Jason **沒提到 magic-trace**（Jason 的 109 個 repo 主要是 Python 庫，magic-trace 是 OCaml 系統工具）
- ❌ Jason **沒提到 Perspective**（Jason 的列表偏 trading-specific，Perspective 是 generic viz）

**結論**：@WEB3_furture 推薦的 3 個工具**填補了 Jason 109 個 repo 的盲點**：
- gs-quant 是 QuantLib 的「**Python 替代品 + 機構血統**」
- magic-trace 是「**性能除錯**」這個被忽略的層
- Perspective 是「**dashboard / viz**」這個被忽略的層

---

## 完整生態圖：109 + 3

```
┌──────────────────────────────────────────────────────────────┐
│ 完整量化開源 stack（Jason 109 + @WEB3_furture 3）            │
└──────────────────────────────────────────────────────────────┘

[1] Data Layer
   ├── CCXT (Jason)
   ├── yfinance (Jason)
   ├── Polygon Python (Jason)
   ├── ...

[2] Indicator / Math Layer
   ├── ta-lib (Jason)
   ├── pandas-ta (Jason)
   ├── empyrical (Jason)
   ├── QuantLib (Jason)
   ├── **gs-quant (@WEB3_furture)** ← 衍生品 niche
   ├── ...

[3] Strategy Framework Layer
   ├── Backtrader (Jason)
   ├── zipline (Jason)
   ├── vectorbt (Jason)
   ├── ...

[4] Live Execution Layer
   ├── Freqtrade (Jason)
   ├── Hummingbot (Jason)
   ├── Jesse (Jason)
   ├── ...

[5] Microstructure Layer
   ├── hftbacktest (Jason)
   ├── ...

[6] Performance Profiling Layer  ← 機構通常有，OSS 少
   ├── **magic-trace (@WEB3_furture)** ← 新增！
   ├── py-spy
   ├── scalene
   ├── ...

[7] Visualization Layer  ← Jason 109 個沒專注
   ├── **Perspective (@WEB3_furture)** ← 新增！
   ├── Plotly
   ├── Bokeh
   ├── matplotlib
   ├── ...

[8] Risk / Portfolio Layer
   ├── pyfolio (Jason)
   ├── empyrical (Jason)
   ├── **gs-quant portfolio APIs (@WEB3_furture)** ← 機構 niche
   ├── ...
```

**新增了 3 個 layer**：
- gs-quant 補強 Indicator/Math 的「**機構衍生品定價**」深度
- magic-trace 新增「**Performance Profiling**」層
- Perspective 新增「**Visualization**」層

---

## QuantLib vs gs-quant：兩個衍生品定價庫的選擇

Jason 提到 **QuantLib** 是「**衍生品定價聖經**」。@WEB3_furture 推 **gs-quant**。哪個用？

### 對比表

| 維度 | QuantLib | gs-quant |
|---|---|---|
| 語言 | C++ + Python binding | Python only |
| 維護者 | 開源社區（Luigi Ballabio）| Goldman Sachs |
| 歷史 | 2000+，22 年沉澱 | 2018+，較新 |
| 涵蓋範圍 | 極廣（所有 asset class）| 偏 IR / Eq / FX 衍生品 |
| 學習成本 | 高（C++ + 文檔散）| 中（Python lib，文檔好）|
| 真實機構用？ | 部分小機構用 | 高盛**真的**用簡化版 |
| 速度 | C++ 快 | Python 慢，但夠 research |
| 整合 Marquee API | ❌ | ✅ |

### 推薦選擇

```
你是 quant researcher 學定價數學
   → 用 QuantLib（更廣）

你是 trader 想跑 GS 真實 model
   → 用 gs-quant（機構 alignment）

你想 deploy production HFT
   → 兩個都不適合，自己寫 Rust/C++

你是 教學 / 學習
   → 用 gs-quant（文檔好太多）
```

**兩個其實沒衝突**——學 gs-quant 學 API + 機構思維，學 QuantLib 學數學深度。

---

## magic-trace vs Jason 提到的 Python profiler

Jason 文章沒專門列 profiler，但他有提到「**性能優化**」相關。對比：

| Profiler | 領域 | 跟 magic-trace 對比 |
|---|---|---|
| **cProfile** | Python 內建 | sample-based，慢 |
| **py-spy** | Python | 不停應用就能 attach，但 Python 層 |
| **Scalene** | Python + 細到 line | Python 層極強，看不到 C |
| **perf** | Linux 系統 | sample-based，類似 magic-trace |
| **magic-trace** | Linux C/C++/Rust | **full trace**，唯一 nanosec 級 |
| **Tracy** | Game / C++ | 類似 magic-trace 但需 instrument |

**選擇**：

```
Python only optimization
   → Scalene 或 py-spy

Python + C extension 邊界問題
   → py-spy --native + magic-trace

Pure C/C++/Rust HFT loop
   → magic-trace

Production tail latency
   → magic-trace + stop indicator
```

---

## Perspective vs Jason 提到的 viz / dashboard

Jason 文章主要不講 viz（109 repo 主要是 trading logic）。但量化常用：

| 工具 | 領域 | 跟 Perspective 對比 |
|---|---|---|
| **matplotlib** | Python 靜態圖 | Perspective 是互動，matplotlib 是出版品 |
| **Plotly** | Python / JS 互動 | Plotly 易上手，Perspective 性能更強 |
| **Bokeh** | Python 互動 | Bokeh 似 Plotly，Perspective 流式更強 |
| **Streamlit** | Python web app | Streamlit 整體應用，Perspective 是 component |
| **Plotly Dash** | Python web app | 同上 |
| **Grafana** | 監控 dashboard | Grafana time-series 為主，Perspective 多元 |
| **Bloomberg Terminal** | 商業 | $24K/yr，Perspective 0 |

**選擇**：

```
寫 paper / report
   → matplotlib

Quick interactive notebook
   → Plotly / Perspective widget

Streaming dashboard for team
   → Perspective

Personal monitoring dashboard
   → Grafana 接 InfluxDB

Replicating Bloomberg in-house
   → Perspective
```

---

## Jason 沒提但這 3 個工具能補的場景

### 場景 A：你 prototype 一個 BTC 期權做市策略

Jason 109 個 repo 給你：
- CCXT 連 Deribit
- ta-lib / pandas-ta 算指標
- Backtrader / vectorbt backtest
- pyfolio 分析

**缺什麼？**
- 沒有「**理論 option pricing**」工具 → **gs-quant** 補
- 沒有「**自己寫 IV calibration**」 → gs-quant 補
- 沒有「**性能除錯**」 → magic-trace 補（如果寫 Rust）
- 沒有「**self-hosted dashboard**」 → Perspective 補

**完整 stack（補 3 個）**：

```
1. CCXT 拉 Deribit IV
2. gs-quant 算 fair value + Greeks
3. Backtest with vectorbt
4. Live trade Hummingbot 或自寫
5. magic-trace 抓延遲（Rust 寫的 hotpath）
6. Perspective dashboard 顯示 production
```

### 場景 B：你做機構級 portfolio risk management

Jason 109 給你：
- pyfolio
- empyrical
- VaR via自己用 numpy

**缺什麼？**
- 沒有「**機構級 portfolio aggregation**」 → **gs-quant Portfolio API** 補
- 沒有「**衍生品 Greeks aggregation**」 → gs-quant 補
- 沒有「**stress test**」 → gs-quant 補
- 沒有「**risk dashboard**」 → Perspective 補

### 場景 C：你做 HFT execution research

Jason 109 給你：
- hftbacktest
- CCXT
- pandas-ta

**缺什麼？**
- 沒有「**production C++/Rust profiling**」 → **magic-trace** 補
- 沒有「**tick-level monitoring dashboard**」 → Perspective 補

---

## Jason vs @WEB3_furture：兩種推薦哲學

### Jason 哲學：「**有什麼，全列出來**」

- 重廣度
- 不太分排名（讓你自己挑）
- 列 109 個讓你看到生態
- 較中性的描述

### @WEB3_furture 哲學：「**挑 3 個最好的**」

- 重深度
- 強推薦
- 列 3 個讓你直接上
- 有明確 endorsement（「**強烈推薦試試**」）

**兩種哲學都對**：

```
你是新手 → @WEB3_furture 風格，先跑通 3 個
你是進階 → Jason 風格，自己選工具搭 stack
你是 expert → 兩個都當參考，按需深入
```

---

## 12 週學習計劃：整合兩個來源

把兩個 source 整合進完整學習路徑：

### 第 1-4 週：基礎 + 機構工具
- Week 1：Jason Ch 03 - 讀 109 個 repo 概覽
- Week 2：本 repo Ch 02 - magic-trace 上手
- Week 3：本 repo Ch 03 - gs-quant 上手
- Week 4：本 repo Ch 04 - Perspective 上手

### 第 5-8 週：核心 trading 工具
- Week 5：CCXT + Binance 連通（Jason 推薦）
- Week 6：Backtrader / vectorbt（Jason 推薦）
- Week 7：自己 backtest 一個簡單策略
- Week 8：跑 paper trade 7 天

### 第 9-12 週：production 級
- Week 9：把 backtest 邏輯改成 live（用 Hummingbot 或 Freqtrade）
- Week 10：磚接 Perspective dashboard（本 repo Ch 04）
- Week 11：上 EC2，加 magic-trace 監控 latency
- Week 12：跑 production 100 美元小資金，觀察

**12 週完整 stack 上線**——這比一般 quant 學 1 年還快。

---

## 對讀者的具體建議

### 你應該先讀 Jason 還是先讀本 repo？

```
你對「**有什麼工具**」沒概念
   → 先讀 Jason（地圖）

你已經知道大概有什麼，想知道「**該 deep dive 哪個**」
   → 先讀本 repo（指南）

你在做機構或 quasi-機構 trading
   → 兩個並讀
```

### 你應該裝哪些工具？

**Minimum starter pack**（1 人，1 下午）：
```bash
pip install ccxt pandas-ta backtrader pyfolio gs-quant perspective-python
```

5 個庫，**前 3 個是 Jason 推薦**，**後 2 個是 @WEB3_furture 推薦**，**1 個重疊（gs-quant 對應 Jason 提到的 QuantLib 角色）**。

加 magic-trace（需 Linux + Intel）：
```bash
wget https://github.com/janestreet/magic-trace/releases/latest/download/magic-trace
chmod +x magic-trace
```

**6 個工具 = 完整 stack**。

---

## 本章小結

| 觀念 | 為何重要 |
|---|---|
| Jason = 地圖，@WEB3_furture = 指南 | 兩種推薦哲學互補 |
| 109 個 repo 漏了 3 個 layer | Profiling、Viz、機構 derivatives |
| QuantLib vs gs-quant | 同領域不同流派 |
| 12 週整合學習計劃 | 兩個 source 一起走 |
| 6 個工具 = minimum stack | 1 人 1 下午搭建 |

---

## 接下來

➡️ [Ch 07: 4 週學習路線圖](07-learning-path.md) — 從 install 到 production 的完整 timeline
