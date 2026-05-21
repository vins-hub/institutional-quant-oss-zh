# 三大投行開源量化工具精解（繁中）

> Jane Street magic-trace · Goldman Sachs gs-quant · J.P. Morgan Perspective
> — 「**全球最貴金融團隊**」放在 GitHub 給你免費用的工具
> 來源：[@WEB3_furture · 2026-05-21](https://x.com/WEB3_furture/status/2057359893217071250)

---

## 為什麼這 3 個 repo 值得讀

「**全球最貴的金融團隊都在 GitHub 上開源了什麼？普通人怎麼了解量化？直接上手是最快的**」
—— @WEB3_furture，2026-05-21 3:16 PM

機構級量化團隊的人均年薪 50 萬美元起跳，他們的工具放出來給你白嫖。**這不是教學書、不是 LeetCode 題、不是培訓班——是真的在 Jane Street 交易室、高盛交易檯、摩根 dashboard 跑的程式碼**。

| Repo | 機構 | Stars | 領域 | 你能拿來做什麼 |
|---|---|---|---|---|
| [janestreet/magic-trace](https://github.com/janestreet/magic-trace) | Jane Street | 5,389 | 性能追蹤 | 抓出延遲源 / 看 CPU 一條指令做什麼 |
| [goldmansachs/gs-quant](https://github.com/goldmansachs/gs-quant) | Goldman Sachs | 10,268 | 衍生品定價 | Options / Swaps 機構級定價 + 風險管理 |
| [perspective-dev/perspective](https://github.com/perspective-dev/perspective) | J.P. Morgan（原） | 10,519 | 流式可視化 | 即時行情儀表盤、海量數據互動表 |

**3 個加起來 26,176 stars**——這是「**機構級工具 + 開放原始碼 + 立刻可用**」的稀有交集。

---

## 30 秒理解這 3 個工具的角色

```
┌─────────────────────────────────────────────────────────────┐
│  量化交易完整 stack（從程式碼到圖表）                       │
└─────────────────────────────────────────────────────────────┘

    Strategy code (你寫)
       ↓
    [gs-quant]   ← Goldman Sachs：定價 + 風險計算
       ↓ (Python lib)
       ↓ 衍生品 fair value、greeks、PnL
       ↓
    Execution / Backtest
       ↓
    [magic-trace] ← Jane Street：哪裡卡？
       ↓ (Intel PT trace)
       ↓ 函數 call 級 40ns 解析度
       ↓
    [perspective] ← J.P. Morgan：給人看
       ↓ (WebAssembly + Rust)
       ↓ 即時 dashboard、流式表格
       ↓
    👀 你 / 你的老闆 / 你的客戶
```

**用一句話**：**寫代碼用 gs-quant、debug 用 magic-trace、給人看用 perspective**。

---

## 30 秒上手包（每個工具最短啟動路徑）

### Jane Street magic-trace（性能追蹤）

```bash
# Linux + Intel CPU (Skylake+) 必備
wget https://github.com/janestreet/magic-trace/releases/latest/download/magic-trace
chmod +x magic-trace
./magic-trace attach -pid $(pidof your-program)
# Ctrl+C 後拿 trace.fxt.gz 到 magic-trace.org 打開
```

### Goldman Sachs gs-quant（量化定價）

```bash
pip install gs-quant
```

```python
from gs_quant.instrument import IRSwap
swap = IRSwap('Pay', '10y', 'USD', fixed_rate='atm+50')
swap.price()  # ← 高盛真的會這樣 price swap
```

### J.P. Morgan Perspective（流式可視化）

```bash
# Python（Jupyter / FastAPI）
pip install perspective-python

# JavaScript（網頁）
npm install @perspective-dev/client @perspective-dev/viewer
```

```python
import perspective
table = perspective.Table({"price": [100, 102], "volume": [50, 75]})
# 在 Jupyter 顯示為互動表格 + 即時 stream
```

---

## 學習路徑

### Track 1：性能 / 系統工程師路徑

```
Week 1: 讀 [Ch 02 magic-trace 深解]
Week 2: 跑 demo.c 範例，看 dlopen 追蹤
Week 3: trace 自己的 Python / Rust 程式
Week 4: 應用到 production：trigger 設在請求慢時 snapshot
```

### Track 2：衍生品 / 量化研究路徑

```
Week 1: 讀 [Ch 03 gs-quant 深解]
Week 2: 跑 Jupyter notebook 範例（github.com/goldmansachs/gs-quant/examples）
Week 3: pricing IR Swap、Vanilla Option
Week 4: 接 Marquee API（需 GS 客戶帳號）跑真實 risk
```

### Track 3：Dashboard / 前端工程師路徑

```
Week 1: 讀 [Ch 04 Perspective 深解]
Week 2: 在 Jupyter 跑 perspective.widget
Week 3: 自己接 WebSocket 串流即時行情 → perspective viewer
Week 4: 部署 perspective server 給團隊用
```

---

## 為什麼這個 repo 存在

**問題**：3 個 repo 的 README 各自精彩，但你需要的是：

1. **完整中文化** —— 不要每個 README 邊讀邊查
2. **架構理解** —— 為什麼是這 3 個？整合起來能做什麼？
3. **實際路徑** —— 從 `git clone` 到 production
4. **跟其他 OSS stack 對比** —— 和 @GoSailGlobal 的 109 個 repo 怎麼搭

這個 repo 解決上述 4 點，**並把 @WEB3_furture 的原 tweet 完整保留 + 翻譯 + 深度註解**。

---

## 為什麼 @WEB3_furture 挑這 3 個

不是隨便挑的。**這 3 個工具各自代表「**機構級工程能力**」的不同切面**：

| 工具 | 機構級稀有性 |
|---|---|
| magic-trace | Intel PT 用法極少在 production 出現，Jane Street 把它工具化 |
| gs-quant | 衍生品定價庫多到爆，但**真正交易員每天用的**只有少數，gs-quant 是其一 |
| Perspective | 流式可視化大多是商業產品（Bloomberg Terminal），開源做到這水準的極罕見 |

**3 個都是「**用一個小範圍但達到行業頂級**」的開源樣本**。學它們不只是學工具，是學「**機構工程師怎麼打磨一個小領域的工具到極致**」。

---

## 跟 vinshub 其他 repo 的關聯

這是 vinshub 學習資源的第 **6** 個 repo。前 5 個：

| Repo | 角色 |
|---|---|
| [12-factor agents](https://github.com/vins-hub/12-factor-agents-zh) | 怎麼**建造**可控 AI 應用 |
| [+HTML output](https://github.com/vins-hub/karpathy-structure-as-html-zh) | 怎麼**呈現** LLM 輸出 |
| [Complexity Ratchet](https://github.com/vins-hub/garrytan-complexity-ratchet-zh) | 怎麼**驗證** AI 產出 |
| [量化開源工具棧](https://github.com/vins-hub/algo-trading-oss-stack-zh) | 量化交易**生態**全景（109 repo）|
| [Polymarket engine](https://github.com/vins-hub/polymarket-trading-engine-zh) | 預測市場交易**引擎**實踐 |
| **本 repo：機構級量化開源** | 機構工具**深度**：拿來真的用 |

跟 [量化開源工具棧](https://github.com/vins-hub/algo-trading-oss-stack-zh) 互補：
- Jason 那篇是「**地圖**」（109 個 repo 全景）
- 本 repo 是「**3 個指南**」（其中 3 個深挖到能上手）

---

## 目錄

| # | 標題 | 你會學到 |
|---|---|---|
| 00 | [原 tweet 完整中文化](content/00-original-tweet.md) | 一字不漏的原文 + 翻譯 + 註解 |
| 01 | [為什麼機構要開源](content/01-why-institutions-open-source.md) | Jane Street / GS / JPM 開源策略邏輯 |
| 02 | [magic-trace 深解](content/02-magic-trace-deep.md) | Intel PT 原理、安裝、實戰、testimonials |
| 03 | [gs-quant 深解](content/03-gs-quant-deep.md) | 衍生品定價、Marquee API、安裝、範例 |
| 04 | [Perspective 深解](content/04-perspective-deep.md) | WebAssembly viz、流式架構、Jupyter / 網頁部署 |
| 05 | [3 工具整合 stack](content/05-three-tools-stack.md) | 怎麼搭起完整工作流 |
| 06 | [跟 Jason 109 個 repo 對比](content/06-comparison-with-jasonzhu-stack.md) | 怎麼跟 algo-trading-oss-stack 互補 |
| 07 | [4 週學習路線圖](content/07-learning-path.md) | 從 install 到 production |
| 08 | [跟 vinshub 方法論的關聯](content/08-relation-to-vinshub-methodology.md) | 6 個 repo 完整體系 |

---

## Self-Validation

[SELF-VALIDATION.md](SELF-VALIDATION.md) 記錄：
- 原 tweet 透過 gstack/browse 完整載入確認
- 3 個 GitHub repo 透過 `gh api` 確認 stars / 描述 / license
- 數字（5.4k / 10.2k / 10.5k stars）與實測（5,389 / 10,268 / 10,519）一致
- README 內容透過 `gh api repos/.../readme` 抓取，不是憑記憶

---

## License

- 內容（本 repo 撰寫的中文翻譯與註解）：CC BY-SA 4.0
- 引用的 README 內容：各原 repo 授權（magic-trace MIT、gs-quant Apache 2.0、perspective Apache 2.0）
- 代碼範例：Apache 2.0

---

> 「**普通人怎麼了解量化？直接上手是最快的**」
> —— @WEB3_furture
>
> 這個 repo 把「**直接上手**」翻譯成可執行的 3 條路徑。

— vinshub · 2026-05-21
