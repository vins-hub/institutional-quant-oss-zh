[← 回 README](../README.md) · [← Ch 03](03-gs-quant-deep.md)

# 第 04 章：Perspective 深解 — J.P. Morgan 開源的流式可視化引擎

> **核心句**：Perspective 是 J.P. Morgan 開源、OpenJS Foundation 維護的「**前端 + columnar engine + WebAssembly + Python + Rust**」一體化可視化方案。它讓你用一個 component 取代 Bloomberg Terminal 的桌面互動表，特別擅長**海量流式行情資料**。

---

## TL;DR

```
Perspective 三層架構：

┌─────────────────────────────────────────────────┐
│  UI 層：Custom Element <perspective-viewer>    │
│  ├── 10+ 圖表類型（heatmap, candlestick, 等）  │
│  ├── 框架無關（React/Vue/Angular/裸 HTML 都行）│
│  └── 可配置 dashboard                          │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│  Engine 層：C++ → WebAssembly / Python / Rust   │
│  ├── Columnar memory（高性能 aggregation）      │
│  ├── Apache Arrow 整合                         │
│  └── ExprTK 表達式語言                          │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│  Data 層：可插拔                                 │
│  ├── 內建記憶體表                              │
│  ├── DuckDB virtual server                     │
│  └── Clickhouse virtual server                 │
└─────────────────────────────────────────────────┘
```

---

## 歷史背景（補充 README 沒講的）

| 年份 | 事件 |
|---|---|
| 2017-11 | J.P. Morgan 開源 Perspective 於 jpmorganchase/perspective |
| 2018-2019 | 加入 FINOS（Fintech Open Source Foundation）|
| 2020+ | 遷移至 OpenJS Foundation |
| 2024-2026 | 改名 perspective-dev/perspective（現在 owner）|

**核心 maintainer**（從 GitHub contributor history）：
- `@texodus` (Andrew Stein) - 創始主要 maintainer
- `@timkpaine` - Python ports
- `@timbess` - Rust ports

很多人來自 J.P. Morgan 或前 J.P. Morgan 員工，但**現在 governance 中立**。

---

## 原文翻譯：Features 段

> **原文**：*Perspective is an interactive analytics and data visualization component for large and streaming datasets. Build user-configurable reports, dashboards, notebooks, and applications with a high-performance query engine compiled to WebAssembly, Python, and Rust.*

**繁中**：

> Perspective 是適用於**大型和流式資料集**的互動式分析與資料可視化元件。用一個高性能查詢引擎（compile 到 WebAssembly、Python、Rust）建構可配置的報表、儀表板、notebook 和應用程式。

### 註解：「**大型和流式資料集**」的意義

| 資料量 | Perspective 適合？ |
|---|---|
| < 10K rows，靜態 | OK 但有點 overkill（你用 Excel 就好）|
| 10K - 1M rows，靜態 | ✅ 非常適合 |
| 1M+ rows，靜態 | ✅ 適合（其他 dashboard 工具很慢）|
| 即時 stream（< 1K rows/s）| ✅ 適合 |
| 即時 stream（10K+ rows/s）| ✅ **這是 Perspective 的 sweet spot** |

**對比**：
- Excel / Google Sheets：< 1M rows 是極限
- Tableau / PowerBI：靜態資料 OK，流式很弱
- Bloomberg Terminal：流式很強但你**沒辦法自訂**
- Perspective：流式 + 自訂 + 開源

---

## 4 個核心 Feature 詳解

> **原文 Feature 1**：*A framework-agnostic user interface packaged as a Custom Element, which connects to a Data Model in-browser (via WebAssembly) or remotely (via WebSocket, with integration in Python, Node.js and Rust). Includes a data grid, 10+ chart types line, bar, area, scatter, heatmap, treemap, sunburst, candlestick, and more.*

**繁中**：

> 框架無關的使用者介面，包裝為 Custom Element，連接到瀏覽器內（透過 WebAssembly）或遠端（透過 WebSocket，整合 Python、Node.js 和 Rust）的 Data Model。內含資料表格 + 10+ 圖表類型：折線圖、長條圖、面積圖、散點圖、熱力圖、矩形樹狀圖、旭日圖、K 線圖等。

### 註解 1：Custom Element 是什麼？

**Web Components 標準**——HTML5 原生的「**自訂標籤**」機制：

```html
<!-- 你用瀏覽器原生 element 一樣方便 -->
<perspective-viewer></perspective-viewer>

<!-- vs 你不用包進 React/Vue 任何框架 -->
```

**意義**：可在任何 framework 用，不挑食。

### 註解 2：框架無關怎麼整合

```javascript
// 純 HTML
<script type="module" src="https://unpkg.com/@perspective-dev/viewer"></script>
<perspective-viewer></perspective-viewer>

// React
import '@perspective-dev/viewer';
function App() {
  return <perspective-viewer />;
}

// Vue
<template>
  <perspective-viewer />
</template>
```

### 註解 3：10+ 圖表類型對金融的意義

| 圖表 | 金融用途 |
|---|---|
| Line | 股價時序 |
| Candlestick | K 線（OHLC）|
| Heatmap | 風險矩陣、order book depth |
| Treemap | Portfolio holdings 比例 |
| Sunburst | 多層次資產配置 |
| Scatter | Risk-return 圖 |
| Bar | Volume / PnL by category |
| Area | Cumulative PnL |

**全部開箱即用**——這跟「**自己用 d3.js 從頭寫**」的工作量差天地。

---

> **原文 Feature 2**：*A Data Model API for pluggable engines, enabling Perspective's UI to query external data sources like DuckDB while translating view configurations into native queries.*

**繁中**：

> 可插拔引擎的 Data Model API，使 Perspective 的 UI 能查詢外部資料源（如 DuckDB），同時把 view 配置翻譯成原生查詢。

### 註解：Virtual Server 概念

```
[Perspective UI]
   ↓ query "SELECT price, SUM(volume) GROUP BY symbol"
[Virtual Server]
   ↓ 翻譯成 DuckDB SQL
[DuckDB]
   ↓ 跑查詢
   ↓ 返回 Arrow
[Virtual Server]
   ↓ 餵回 UI
[Perspective UI 顯示]
```

**意義**：你不需要把資料 **load 進 Perspective**，可以**直接查 DuckDB / Clickhouse**。

**支援的 Virtual Server**（README）：
- DuckDB Virtual Server
- Clickhouse Virtual Server

---

> **原文 Feature 3**：*A fast, memory-efficient streaming Data Model built-in, written in C++ and compiled for WebAssembly, Python, and Rust. Supports read/write/streaming for Apache Arrow, with a columnar expression language based on ExprTK.*

**繁中**：

> 內建快速、記憶體效率高的流式 Data Model，用 C++ 寫，編譯為 WebAssembly、Python 和 Rust。支援 Apache Arrow 的讀寫和流式處理，**內含基於 ExprTK 的 columnar 表達式語言**。

### 註解 1：為什麼 C++ → WebAssembly 是大事

```
傳統 web dashboard：
  資料在 JS → JS engine 跑 aggregation
  → 10萬 row 就明顯卡

Perspective：
  資料在 WebAssembly C++ engine
  → JS 只負責 UI
  → 100萬 row 還流暢
```

**WebAssembly 在 browser 內跑 native code，比 JS 快 5-10 倍**。

### 註解 2：Apache Arrow 是什麼

[Apache Arrow](https://arrow.apache.org/) = 跨語言的 in-memory columnar format：
- Python（pandas, DuckDB）
- R
- JavaScript
- Java
- C++
- Rust
- Go

**意義**：你的資料用 Arrow 格式，**任何語言都能直接讀**，**0 序列化成本**。

```python
import pyarrow as pa
import perspective

# 從 pandas / DuckDB 任意拿一個 Arrow Table
arrow_table = ...

# 直接餵給 Perspective，零複製
table = perspective.Table(arrow_table)
```

### 註解 3：ExprTK 表達式語言

```python
# 在 Perspective UI 內可寫 column expressions
# 不用先在後端 transform
table.update({
    'pnl_pct': '"current_price" / "entry_price" - 1',
    'is_winner': 'if ("pnl_pct" > 0, true, false)'
})
```

**意義**：UI 用戶可以「**邊看邊算**」，不用回到後端 SQL。

---

> **原文 Feature 4**：*A JupyterLab widget and Python client library for interactive data analysis in notebooks.*

**繁中**：

> JupyterLab widget 和 Python client library，用於 notebook 內的互動式資料分析。

### Hands-on：30 秒在 Jupyter 看到

```python
import pandas as pd
import perspective

# 你的 DataFrame
df = pd.DataFrame({
    'symbol': ['BTC', 'ETH', 'SOL'],
    'price': [68000, 3500, 145],
    'volume': [1.2e9, 800e6, 200e6]
})

# 變成 Perspective widget
table = perspective.Table(df)
table_widget = perspective.PerspectiveWidget(table)

# 顯示在 Jupyter
table_widget
# ↓
# 你看到一個互動 grid，可以排序、filter、aggregate、做圖
```

**對比 `pd.DataFrame.head()`**：
- pandas display = 靜態文字
- Perspective widget = 互動 dashboard

**用 1 行 code 把你的 DataFrame 變 dashboard**。

---

## 完整 Documentation 表（README 翻譯）

> *Documentation:*

```
- Project Site: perspective-dev.github.io
- User Guide:   perspective-dev.github.io/guide/

JavaScript API:
  - @perspective-dev/client (Browser)
  - @perspective-dev/client (Node.js)
  - @perspective-dev/client (Clickhouse Virtual Server)
  - @perspective-dev/client (DuckDB Virtual Server)
  - @perspective-dev/viewer (Web Component)

Python API:
  - perspective (主庫)
  - perspective.widget (Jupyter)
  - perspective.handlers.aiohttp
  - perspective.handlers.starlette
  - perspective.handlers.tornado
  - perspective.virtual_servers.clickhouse
  - perspective.virtual_servers.duckdb

Rust API:
  - perspective (Rust 主庫)
  - perspective-client
  - perspective-server
  - perspective-python
  - perspective-js
  - perspective-viewer
```

**註解**：Perspective 在 3 個語言生態系都有完整套件：
- **JS**：browser + Node.js 整合
- **Python**：3 個 web framework handler + 2 個 virtual server
- **Rust**：完整 client / server / FFI

**這個覆蓋面對開源項目來說極罕見**。多數開源只在 1-2 個語言生態。

---

## 12 個官方範例（README 連結整理）

README 列出 12 個 demo，全在 https://perspective-dev.github.io/

| 範例 | 展示 |
|---|---|
| editable | 可編輯表格 |
| file | 從 CSV/Arrow 讀檔 |
| duckdb | 連 DuckDB virtual server |
| fractal | 數學可視化 |
| **market** | **市場資料 dashboard（金融最重要）** |
| raycasting | 3D 渲染（demo Perspective 的彈性）|
| evictions | 紐約市驅逐資料（社會議題）|
| nypd | NYPD 統計（公開資料分析）|
| **streaming** | **即時流式資料（金融關鍵）** |
| covid | COVID 病例資料 |
| webcam | 即時 webcam 處理 |
| movies | 電影資料庫 |
| superstore | 銷售資料 |
| olympics | 奧運資料 |
| dataset | 多資料集對比 |

**金融用戶必看**：`market` + `streaming` 這 2 個。

---

## 整合架構：3 種典型 deployment

### Pattern 1：Jupyter only

```
分析師
   ↓
Jupyter Notebook
   ↓
import perspective
   ↓
表格 + dashboard
```

**適合**：個人 quant research，週末 backtest。

### Pattern 2：Python backend + Web frontend

```
Database
   ↓
Python (aiohttp / starlette / tornado)
   ↓ WebSocket
Browser <perspective-viewer>
   ↓
N 個用戶同時看
```

**適合**：團隊 dashboard，N 人共享一個 stream。

### Pattern 3：純 Browser（WebAssembly only）

```
Static HTML + <perspective-viewer>
   ↓ WebAssembly runtime
資料 = JSON / CSV / Arrow 從 CDN 拉
```

**適合**：靜態網站，沒後端。資料量 < 100MB。

---

## 對比：Perspective vs 其他可視化工具

| 工具 | 流式 | 互動 | 大資料 | 開源 | 學習成本 |
|---|---|---|---|---|---|
| Excel | ❌ | ✅ | 弱 | ❌ | 低 |
| Tableau | 弱 | ✅ | ✅ | ❌ | 中 |
| PowerBI | 弱 | ✅ | ✅ | ❌ | 中 |
| Plotly Dash | 弱 | ✅ | 中 | ✅ | 中-高 |
| Streamlit | 弱 | ✅ | 中 | ✅ | 低 |
| Apache Superset | 中 | ✅ | ✅ | ✅ | 高 |
| Grafana | 中 | ✅ | ✅ | ✅ | 中 |
| Bloomberg Terminal | ✅ | ✅ | ✅ | ❌（$24K/yr）| 中 |
| **Perspective** | ✅✅ | ✅ | ✅✅ | ✅ | **中-高** |

**Perspective 的不可替代位置**：「**開源 + 大資料 + 流式 + 完整互動**」交集。

---

## 限制（誠實面對）

### 限制 1：資料來源你自己負責

Perspective 不負責「**從哪拿資料**」。它只負責「**怎麼顯示**」。

**你要自己**：
- 接 exchange API（Binance、Coinbase）
- 接 market data feed（Polygon、Refinitiv）
- 接 internal database（PostgreSQL）

### 限制 2：學習曲線中-高

- Web Component 模型對純 backend dev 來說新
- ExprTK 語法要學
- Virtual server 配置複雜
- WebSocket handler 要寫

**對「**馬上拿圖出來**」的人，Streamlit / Plotly Dash 更快**。對「**production-grade 大規模 dashboard**」，Perspective 更值得學。

### 限制 3：UI 設計受限

Perspective 提供 fixed UI（你不能自由改 sidebar / panel layout）。

**對「**完全客製化 UI**」需求，需要用 perspective-client + 自己包 React**。

---

## 學習路徑

### 第 1 週：Jupyter widget
```python
pip install perspective-python
# 跑 examples/jupyter/ 範例
```

### 第 2 週：JS frontend
```bash
npm install @perspective-dev/viewer
# 跑 examples/static/ 範例
```

### 第 3 週：流式整合
- 學 WebSocket handler（aiohttp / starlette）
- 接一個免費 crypto API（Binance WebSocket）

### 第 4 週：Virtual Server
- 試 DuckDB virtual server
- 跑大資料集（100M+ rows）

### 第 5 週+：生產部署
- 部署 Python backend
- 整合到團隊 dashboard

---

## 影音資源（README 整理）

README 列了 5 個 YouTube 影片：

| 講者 | 主題 |
|---|---|
| @timkpaine | Perspective Python 介紹 |
| @timbess | Perspective Rust |
| @sc1f | Perspective dashboard 案例 |
| @texodus (x2) | 創始 maintainer 講核心架構 |

**強烈建議看 @texodus 的兩個** —— 他是創始人，講「**為什麼這樣設計**」最深刻。

---

## 對你的具體建議

### 你能用的場景
- 量化研究 dashboard（Jupyter）
- 即時交易監控（self-hosted）
- 內部團隊報告（取代 Bloomberg + Tableau）
- 大資料探索（連 DuckDB / Clickhouse）

### 你不該用的場景
- < 10K rows 靜態資料 → 用 pandas / matplotlib 就好
- 純 backend cron job → 沒 UI 用不到 Perspective
- 客戶 facing 漂亮 marketing 圖 → 用 d3.js / Plotly 更靈活

---

## 跟其他 vinshub repo 的關聯

### 跟 [Karpathy +HTML](https://github.com/vins-hub/karpathy-structure-as-html-zh) 呼應

Karpathy 講：**「output is preferred as vision」**。Perspective 是這個方法論的工業級實踐：

```
LLM 輸出
   ↓
HTML / Markdown
   ↓
（Karpathy 4 級階梯：raw text → markdown → HTML → ...）
   ↓
Perspective（互動 dashboard）
```

### 跟 [12-factor agents](https://github.com/vins-hub/12-factor-agents-zh) 呼應

Factor 9（Compact errors into context window）：把 log 視覺化成 dashboard，agent 自己看 dashboard 比看 raw log 有效。

**Perspective 可以是 agent 的 visual feedback layer**。

### 跟 [Polymarket engine](https://github.com/vins-hub/polymarket-trading-engine-zh) 呼應

Ch 07 提到「**Claude 建議的 chart visualization tool**」——Aleiah 寫 trading bot 時，Claude 建議用 HTML 圖表 debug。**Perspective 是這個建議的最強實作**。

---

## 致謝（README）

> *Copyright OpenJS Foundation and Perspective contributors. All rights reserved.*

「**版權屬 OpenJS Foundation 與 Perspective contributors**」

**意義**：J.P. Morgan **不擁有**，但他們是大客戶 + 主要贊助者。**這就是「**設定行業標準**」策略的成果**——既開源得徹底，又能影響方向。

---

## 本章小結

| 觀念 | 為何重要 |
|---|---|
| C++ → WebAssembly engine | 比純 JS dashboard 快 5-10 倍 |
| Apache Arrow 整合 | 跨語言 0 序列化成本 |
| Custom Element | 框架無關 |
| Virtual Server | 連 DuckDB / Clickhouse 而不複製資料 |
| Jupyter widget | 1 行 code 把 DataFrame 變 dashboard |
| 3 語言完整支援 | JS / Python / Rust 開源項目少見 |
| OpenJS Foundation governance | 中立，比「**單一公司開源**」更穩定 |

---

## 接下來

➡️ [Ch 05: 3 工具整合 stack](05-three-tools-stack.md) — 怎麼把 magic-trace / gs-quant / Perspective 搭起來
