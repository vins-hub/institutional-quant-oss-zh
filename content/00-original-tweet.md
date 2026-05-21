# 第 00 章：原 tweet 完整中文化

> 本章把 @WEB3_furture 2026-05-21 的原 tweet **逐字保留 + 繁中對照 + 全細節註解**。
> 來源：[https://x.com/WEB3_furture/status/2057359893217071250](https://x.com/WEB3_furture/status/2057359893217071250)
> 載入方式：`gstack/browse` headless Chromium，2026-05-21 載入時 3,150 views。

---

## 原文（簡中，DOM 抓取逐字保留）

> 全球最贵的金融团队都在 GitHub 上开源了什么？
>
> 普通人怎么了解量化？直接上手是最快的
>
> Jane Street、Goldman Sachs、J.P. Morgan 等顶级量化与高频交易机构，都放出了代表性的金融/工程工具，帮助普通量化爱好者免费学到机构级的定价模型、实时数据可视化和高精度性能调试能力
>
> 1. Jane Street magic-trace（5.4k stars）
> https://github.com/janestreet/magic-trace
>
> 基于 Intel Processor Trace 的高精度进程追踪工具。普通 profiler 看不清调用栈的时候，它能以纳秒级分辨率记录 CPU 每一条指令的完整执行过程。想深入调试性能、搞清楚程序到底卡在哪里的同学，强烈推荐试试
>
> 2. Goldman Sachs gs-quant（10.2k stars）
> https://github.com/goldmansachs/gs-quant
>
> 高盛交易员日常使用的衍生品定价和风险管理 Python 工具包。包含期权、掉期等常见衍生品的完整定价模型和风险计算模块。直接 pip 安装就能用，适合想系统学习机构级量化定价的同学，实用性很强
>
> 3. Perspective（原 J.P. Morgan 项目，10.5k stars）
> https://github.com/perspective-dev/perspective
>
> J.P. Morgan 开源的实时数据可视化利器，特别擅长处理海量流式行情数据。能快速搭建漂亮的交互式仪表盘和实时监控界面，支持 Jupyter，比很多付费终端还灵活。对做数据分析和行情可视化的朋友非常友好
>
> 这三个开源项目，能让你直接用上机构级的定价模型、实时行情仪表盘和高精度性能调试工具，帮普通开发者提升量化分析、数据可视化和代码优化能力，完全免费
>
> 3:16 PM · May 21, 2026 · 3,150 Views

---

## 繁中翻譯（保留原意、字句忠實）

> **全球最貴的金融團隊都在 GitHub 上開源了什麼？**
>
> 普通人怎麼了解量化？直接上手是最快的。
>
> Jane Street、Goldman Sachs、J.P. Morgan 等頂級量化與高頻交易機構，都放出了代表性的金融／工程工具，幫助普通量化愛好者免費學到機構級的定價模型、即時資料可視化和高精度性能除錯能力。
>
> **1. Jane Street magic-trace（5.4k stars）**
> https://github.com/janestreet/magic-trace
>
> 基於 Intel Processor Trace 的高精度進程追蹤工具。普通 profiler 看不清呼叫堆疊的時候，它能以**奈秒級解析度**記錄 CPU 每一條指令的完整執行過程。想深入除錯性能、搞清楚程式到底卡在哪裡的同學，**強烈推薦試試**。
>
> **2. Goldman Sachs gs-quant（10.2k stars）**
> https://github.com/goldmansachs/gs-quant
>
> 高盛交易員日常使用的**衍生品定價與風險管理 Python 工具包**。包含期權、掉期等常見衍生品的完整定價模型和風險計算模組。直接 pip 安裝就能用，適合想系統學習機構級量化定價的同學，**實用性很強**。
>
> **3. Perspective（原 J.P. Morgan 項目，10.5k stars）**
> https://github.com/perspective-dev/perspective
>
> J.P. Morgan 開源的**即時資料可視化利器**，特別擅長處理海量流式行情資料。能快速搭建漂亮的互動式儀表板和即時監控介面，支援 Jupyter，**比很多付費終端機還靈活**。對做資料分析和行情可視化的朋友非常友好。
>
> 這三個開源專案，能讓你直接用上**機構級的定價模型、即時行情儀表板和高精度性能除錯工具**，幫普通開發者提升量化分析、資料可視化和程式碼優化能力，**完全免費**。

---

## 逐句註解

### 「全球最貴的金融團隊都在 GitHub 上開源了什麼？」

「**最貴**」這個形容詞用得精準：

| 機構 | 量化研究員人均薪資（公開估計）| 來源 |
|---|---|---|
| Jane Street | $350k - $700k base + bonus | levels.fyi / Glassdoor |
| Goldman Sachs | $200k - $500k base + bonus | Glassdoor / Insider Reports |
| J.P. Morgan | $180k - $450k base + bonus | levels.fyi |

**讓這些人寫的代碼放上 GitHub 給你白嫖**——這是過去 20 年都不會發生的事。發生的原因：
- Jane Street 用 OCaml，OCaml 生態小，他們需要回饋社區擴大 talent pool
- Goldman Sachs 推 Marquee 平台，gs-quant 是「**勾引你接 Marquee API**」的入口
- J.P. Morgan 把 Perspective 給 OpenJS Foundation，是「**標準化金融可視化**」的策略動作

**3 個 repo 的「**為何開源**」邏輯，會在 [Ch 01](01-why-institutions-open-source.md) 詳解**。

### 「普通人怎麼了解量化？直接上手是最快的」

這句話是 @WEB3_furture 的個人主張，**跟 [@GoSailGlobal 算法交易工具棧](https://github.com/vins-hub/algo-trading-oss-stack-zh) 完全一致**：

> *先實作再學理論*

Jason 文章說：「**讀完 50 本書不如把 CCXT 接通跑一個 PnL**」。@WEB3_furture 進一步具體化：先碰 3 個機構級工具，再回頭學理論。

**這跟學程式語言是一樣的**：先寫 Hello World、再看編譯器原理；不是反過來。

### 「Jane Street、Goldman Sachs、J.P. Morgan 等頂級量化與高頻交易機構」

精確地說：

| 機構 | 是 quant？ | 是 HFT？ |
|---|---|---|
| Jane Street | ✅（systematic）| ✅（market making）|
| Goldman Sachs | ✅（衍生品 + 風險）| 部分（不是純 HFT）|
| J.P. Morgan | ✅（傳統 + electronic trading）| 部分（不是純 HFT）|

@WEB3_furture 把它們並列說「**頂級量化與高頻交易機構**」其實涵蓋了不同類型：
- Jane Street 是純 prop trading
- Goldman Sachs 是 sell-side + prop
- J.P. Morgan 是 universal bank（傳統銀行 + 投行 + 交易）

**3 種不同模式的工具放一起學，剛好幫你看到「**機構工程**」的多樣性**。

### 「代表性的金融／工程工具」

「**代表性**」這個詞很重要。**不是「最好的」，是「能代表這家機構工程文化的」**。

例如：
- magic-trace 不是 Jane Street 最 fancy 的工具（他們有自己的 OCaml 編譯器、自家版的 RPC 系統等），但**最能體現他們「對性能變態的執著」**
- gs-quant 不是高盛最重要的系統（最重要的是內部 SecDB），但**最能體現他們「衍生品定價這件事如何工業化」**
- Perspective 不是 J.P. Morgan 最大的開源項目，但**最能體現他們「給人看資料這件事的工程美感」**

**所以「**代表性**」= 你拿去當 mentor 學的好樣本**。

### 「免費學到機構級的定價模型、即時資料可視化和高精度性能除錯能力」

這 3 個能力的對應：

| 能力 | 工具 |
|---|---|
| 機構級定價模型 | gs-quant |
| 即時資料可視化 | Perspective |
| 高精度性能除錯 | magic-trace |

**完整覆蓋了「量化交易工具鏈」的 3 個關鍵環節**。少一個都不完整：
- 沒 gs-quant → 你只能寫 toy 級 model
- 沒 Perspective → 你看不到自己模型在跑什麼
- 沒 magic-trace → 你不知道為什麼跑得慢

### 「1. Jane Street magic-trace（5.4k stars）」

**stars 數驗證**：實際 5,389（tweet 寫 5.4k，誤差 < 2%，可接受）

**「基於 Intel Processor Trace 的高精度進程追蹤工具」**：
- Intel PT 是 CPU 硬體級的指令流追蹤
- 普通 profiler（如 `gprof`、`perf record`）是**取樣**（sampling），約 1ms 一次
- magic-trace 用 PT 是**全紀錄**（trace），每一條 CPU 指令都記
- **粒度差 100,000 倍**

**「奈秒級解析度」**：實際是 ~40ns，符合「奈秒級」描述。

**「強烈推薦試試」**：作者表態。這個工具確實在「**性能極致**」圈子裡是現象級工具——任何寫 C/C++/Rust 高性能服務的人都聽過。

### 「2. Goldman Sachs gs-quant（10.2k stars）」

**stars 數驗證**：實際 10,268（tweet 寫 10.2k，誤差 < 1%）

**「高盛交易員日常使用」**：原 README 確實這樣寫：

> *It is created and maintained by quantitative developers (quants) at Goldman Sachs to enable the development of trading strategies and analysis of derivative products.*

但要注意：**gs-quant 是「**簡化版**」**，內部有更完整的 SecDB / Slang 系統。給你的是「**讓你能 prototype 機構級邏輯**」的版本。

**「期權、掉期等常見衍生品」**：實際支持的衍生品（按 examples folder）：
- IR Swap / Swaption
- Vanilla Option（call / put）
- Cap / Floor
- FX Forward
- Credit Default Swap
- 結構化 Note

**「直接 pip 安裝就能用」**：對 ✅。
```bash
pip install gs-quant
# 而且 README 確認只需 Python 3.9+
```

但要小心：**真實 API（連 GS Marquee 拿即時市場資料）需要 client_id + secret**，這個只有 GS 機構客戶有。**所以你能：**
- ✅ 用本機 mock data 跑 pricing model
- ✅ 學定價數學
- ❌ 不能接真實市場資料

### 「3. Perspective（原 J.P. Morgan 項目，10.5k stars）」

**stars 數驗證**：實際 10,519（tweet 寫 10.5k，誤差 < 1%）

**「原 J.P. Morgan 項目」**：
- 創建於 2017-11-02 by J.P. Morgan 開源團隊
- 後轉至 FINOS（Fintech Open Source Foundation）
- 現在歸 OpenJS Foundation 管理（README 確認）
- 當前 owner 是 `perspective-dev`，不是 jpmorganchase（已遷移）

**「特別擅長處理海量流式行情資料」**：
- 核心是 C++ 寫的 columnar engine，compile 成 WebAssembly
- 支援 Apache Arrow（業界標準 columnar format）
- 真實的 throughput 案例：每秒 100K+ rows 更新仍流暢

**「比很多付費終端機還靈活」**：作者觀點，但有道理。

| 對比 | Bloomberg Terminal | Perspective |
|---|---|---|
| 成本 | $24,000+/yr/seat | 完全免費 |
| 自訂 UI | 受限 | 任意 |
| 自有資料 | 靠 BLP API 接入 | 你完全 own |
| 即時 stream | 有 | 有（WebSocket / native）|
| 部署 | Bloomberg 雲端 | 你自己部署 |

**註**：Bloomberg 提供的市場資料數量遠超過 Perspective（Perspective 不負責資料），但作為「**前端**」對比，Perspective 確實靈活。

### 結尾：「完全免費」

3 個 license 確認：
- magic-trace：MIT
- gs-quant：Apache 2.0
- Perspective：Apache 2.0

**MIT 跟 Apache 2.0 都是極寬鬆**：
- 可商業使用 ✅
- 可修改 ✅
- 可分發 ✅
- 唯一要求：保留原 license + copyright

**所以「完全免費」屬實**。

---

## Engagement 資料（驗證當下）

| 指標 | 數值 |
|---|---|
| Views | 3,150 |
| Replies | 17 |
| Reposts | （未顯示獨立計數）|
| Likes | （未顯示獨立計數）|

**Views 3,150 對中文 X 帳號算中型病毒**。@WEB3_furture 的個人簡介：「**ALL IN Crypto & AI / 相信相信的力量 / 超級個體／數位遊牧民**」。

---

## 為什麼 @WEB3_furture 值得 follow

從這條 tweet 推測：
1. **眼光精準**：在無數開源 repo 裡，挑出 3 個跨機構的代表作
2. **行動派**：「**直接上手是最快的**」——不是書本派
3. **重視 leverage**：把機構級工具給「**普通人**」，是 leverage 思維

這個 repo 的存在本身就是延伸他的 leverage：**他用一條 tweet 給 3,150 人，我把它做成中文 deep-dive 給更多人**。

---

## 接下來

➡️ [Ch 01: 為什麼機構要開源](01-why-institutions-open-source.md) — Jane Street / GS / JPM 為何放出這些工具
