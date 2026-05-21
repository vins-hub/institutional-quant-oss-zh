[← 回 README](../README.md) · [← Ch 00](00-original-tweet.md)

# 第 01 章：為什麼機構要開源

> **核心句**：頂級金融機構開源不是慈善，是**戰略**。理解他們的開源動機，你就理解這些工具的設計取捨、哪些功能完整、哪些功能會永遠不開源。

---

## 反直覺：機構開源是**自利**行為

很多人想：「**Jane Street / Goldman Sachs / J.P. Morgan 員工年薪幾十萬美元，怎麼會把工具白送？**」

答案：**他們不是白送，是用 OSS 換取更大的東西**。

3 種典型動機：

| 動機 | 機構案例 | 機構獲得 |
|---|---|---|
| **吸引人才** | Jane Street | 招到頂級工程師 |
| **平台導流** | Goldman Sachs | 推銷 Marquee API（付費）|
| **設定標準** | J.P. Morgan | 行業可視化標準化 = 自家後端可接 |

---

## Jane Street：用 OCaml 開源 hire talent

### 困境：OCaml 是冷門語言

Jane Street 全公司用 OCaml 寫交易系統，這在華爾街是**極異類**：

| 語言 | 華爾街主流度 |
|---|---|
| Python | 極主流 |
| Java | 主流 |
| C++ | 主流 |
| Rust | 上升中 |
| **OCaml** | **僅 Jane Street + 少數研究所** |

**問題**：你 hire 不到「**現成的**」OCaml 工程師——市場上幾乎沒有。

### 解法：建造 OCaml 生態系，把人才導進來

Jane Street 開源策略：
1. 開源大量 OCaml 庫（Core、Async、Base、ppx_jane...）
2. 開源工具（magic-trace、Hardcaml、Bonsai...）
3. 贊助大學 OCaml 課程
4. 在 conference 講「**OCaml at scale**」

**結果**：
- OCaml 社群 80% 重要 commits 來自 Jane Street 或他們贊助的
- 想學「**business OCaml**」的人都會接觸他們的庫
- Jane Street 開放 internship → 大學生先學 Jane Street OCaml stack → 畢業直接 onboard

**這就是 magic-trace 存在的原因之一**：給整個 OCaml + 系統工程社區用 → 增加 Jane Street 在這個生態的話語權 → hire 到「**已經懂 Jane Street stack**」的人。

### 為什麼 magic-trace 不是 Python？

如果 Jane Street 寫 Python 版 magic-trace，會吸引 Python 工程師。但他們**不要**——他們要 OCaml 工程師。

```
magic-trace 用 OCaml 寫
  ↓
OCaml 工程師上手快
  ↓
他們看到 magic-trace 是 Jane Street 出品
  ↓
被 Jane Street 招聘吸引
```

**這是 hire funnel，不是 community service**。

---

## Goldman Sachs：用 gs-quant 推 Marquee 平台

### 困境：高盛是 sell-side，需要客戶用他們的衍生品

高盛賺錢主要靠**賣衍生品**給機構客戶。問題：

| 客戶痛點 | 後果 |
|---|---|
| 「**我看不懂這個 swaption 怎麼定價**」 | 拒絕買 |
| 「**我不知道 risk 怎麼算**」 | 拒絕買 |
| 「**我團隊沒 quant，沒辦法 model**」 | 拒絕買 |

### 解法：給客戶免費的 pricing tool，順帶推 Marquee API

策略：
```
[免費 gs-quant Python lib] ← 你 pip install 就能用
  ↓
你跑通本地定價 model
  ↓
你想要：「**真實市場 data 接進來**」
  ↓
[Marquee API：付費，但便宜] ← 提供即時 vol surface、rate curve、term structure
  ↓
你開始用 Marquee API
  ↓
高盛持續收 API 費 + 看到你的偏好 → 對你 cross-sell 衍生品
```

**這就是 gs-quant 存在的原因**：**API marketing 的入口**。

### 證據：README 明確說了

> *In order to access the APIs you will need a client id and secret. These are available to institutional clients of Goldman Sachs. Please speak to your sales coverage or Marquee Sales for further information.*

「**Marquee Sales**」——是的，有專門的 Marquee 銷售團隊。**這不是純技術項目，是 sales funnel**。

### 那免費的部分有什麼價值？

**Real value，不是空殼**：
- 完整的衍生品定價數學
- 期權 greeks（Delta、Gamma、Vega、Theta、Rho）
- VaR / Expected Shortfall 計算
- Stress testing
- Portfolio aggregation

**你即使不接 Marquee 也能學到「**機構級量化怎麼想 pricing**」**。這就是 @WEB3_furture 推薦的核心價值。

---

## J.P. Morgan：用 Perspective 設定行業標準

### 困境：金融可視化是 fragmented market

各機構自己寫 dashboard：
- Bloomberg Terminal（商業）
- Refinitiv（商業）
- 自家 React + d3 + 公司內部 lib
- 自家 Java Swing（古早）

**沒有 open standard**——每家後端都接不同前端。

### 解法：開源 Perspective，搶占「**金融資料 viz 標準**」位置

策略邏輯：
```
[J.P. Morgan 開源 Perspective]
  ↓
其他銀行 / fintech / 創業公司用
  ↓
Perspective 成為「**default 金融 viz 元件**」
  ↓
J.P. Morgan 後端產品（資料 feed、analytics API）天然兼容 Perspective
  ↓
客戶選 J.P. Morgan 後端 = 直接接到他們慣用的 Perspective 前端
```

**這跟 Google 開源 Kubernetes 一樣**——設定標準，主場優勢。

### 證據：捐給 OpenJS Foundation 是關鍵動作

如果 J.P. Morgan 想「**獨占**」Perspective，會留在 jpmorganchase/perspective。

但他們**捐給 OpenJS Foundation**（先 FINOS、後 OpenJS）：
- 表態「這是中立的開源項目」
- 鼓勵競爭對手用
- 讓所有人放心 contribute

**結果**：Perspective 在 fintech viz 圈成為 **de facto standard**。J.P. Morgan 不擁有它，但**早就 hired 90% 的 maintainer + 整合自家系統**——他們**事實上**控制方向。

---

## 機構開源的 4 個常見模式

從上面 3 個案例 generalize：

### 模式 1：Talent Funnel
**做法**：用獨特技術 stack（OCaml / Erlang / Clojure）開源工具
**目的**：吸引「想學這 stack」的工程師
**例子**：Jane Street、WhatsApp（過去 Erlang）、CCP Games（Stackless Python）

### 模式 2：API Marketing
**做法**：開源輕量 SDK，付費接後端 data
**目的**：把開發者引導去付費 API
**例子**：Goldman Sachs（gs-quant + Marquee）、Stripe（CLI 開源 + API 付費）

### 模式 3：Standard Setting
**做法**：捐給 foundation，做行業標準
**目的**：主場優勢
**例子**：J.P. Morgan（Perspective）、Google（Kubernetes）、Facebook（React）

### 模式 4：PR / Brand
**做法**：開源「看起來很酷」的小工具
**目的**：招聘廣告
**例子**：Netflix Chaos Monkey、Airbnb design system

---

## 對讀者的 implications

理解動機後，你會知道：

### 對 magic-trace
- **可信度高**：Jane Street 真的在 production 用，工具非常 polish
- **限制**：只有 Linux + Intel，因為 Jane Street 就只用 Linux + Intel
- **能信任 future**：Jane Street 不會 abandon，這是他們 hire funnel 的一部分

### 對 gs-quant
- **可信度中-高**：高盛真的用，但是**簡化版**
- **限制**：真實市場資料需要 Marquee API（需 GS 客戶帳號）
- **能信任 future**：高盛會持續維護，因為這是 Marquee 入口

### 對 Perspective
- **可信度高**：J.P. Morgan 在用、Bloomberg 也接過、無數 fintech 用
- **限制**：viz only，不負責資料源（你要自己 ingest）
- **能信任 future**：在 OpenJS Foundation 下 governed，**比某些「**單一公司開源**」更穩定**

---

## 反面：什麼工具**不會**開源

機構開源是「**有條件**」的。**核心競爭力工具不會開源**：

### Jane Street 不會開源
- 他們的真實交易策略
- Order routing algorithms
- Market making algorithms
- Latency-critical infrastructure（除非已過時）

### Goldman Sachs 不會開源
- SecDB（內部 derivatives system）
- 真實的 vol surface 演算法
- Order management system
- Customer relationship 數據

### J.P. Morgan 不會開源
- 真實的 risk engine
- Compliance / regulatory tooling
- 交易執行細節

**所以你看到的 OSS 都是「**外圍工具**」**，不是「**alpha 工具**」。但**這正是你能學的**——核心 alpha 不會公開，但**機構級工程範本**完全公開。

---

## 跟 [Garry Tan 護城河被填平](https://github.com/vins-hub/garrytan-complexity-ratchet-zh) 呼應

Garry Tan 講：

> *護城河被 AI 填平，剩下的優勢是 distribution + community*

**3 大投行的開源就是 distribution 戰略**：
- Jane Street 用開源 distribute talent acquisition
- Goldman Sachs 用開源 distribute API marketing
- J.P. Morgan 用開源 distribute industry standard

**Code 不是護城河，distribution 才是**。這也是為什麼 @WEB3_furture 講「**普通人也能用**」——機構**故意**讓你能用，因為這幫他們達成上述策略目的。

---

## 對你的 implication

```
你不需要為這些工具「**付出**」什麼
  ↓
但你 know they don't owe you anything
  ↓
所以你「**用得越早、越深**」對你越有利
  ↓
別等到 GS 改成 paid SDK 才哭
```

**有些工具會持續免費（magic-trace、Perspective）**——因為「**免費**」就是他們的目的。

**有些工具會逐漸 paywall（gs-quant 的 Marquee 部分）**——因為這是 marketing funnel。

理解這層，**你不會被「**機構慷慨**」的幻覺欺騙，你看到的是「**精明的戰略**」**——而戰略對讀者 still net positive。

---

## 本章小結

| 觀念 | 為何重要 |
|---|---|
| 機構開源是戰略 not 慈善 | 別有 entitlement 心態 |
| 4 種開源模式：Talent / API / Standard / PR | 識別任何 OSS 的真實動機 |
| 核心 alpha 不會公開 | 你能學工程範本，不能直接 copy alpha |
| Distribution = 護城河 | Garry Tan 觀察的具體案例 |
| 「**免費**」是手段不是目的 | 但對讀者 still net positive |

---

## 接下來

➡️ [Ch 02: magic-trace 深解](02-magic-trace-deep.md) — Intel PT 原理、安裝、實戰
