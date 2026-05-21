[← 回 README](../README.md) · [← Ch 02](02-magic-trace-deep.md)

# 第 03 章：gs-quant 深解 — Goldman Sachs 25 年衍生品定價的 Python 接口

> **核心句**：gs-quant 是 Goldman Sachs 把 25 年衍生品市場的交易策略開發與風險管理工具，壓進一個 Python package。直接 `pip install gs-quant` 就能用，是「**機構級量化思維**」的最低門檻入口。

---

## TL;DR

```
gs-quant 提供：
  ├── 期權 (Vanilla Option) 定價
  ├── 利率掉期 (IR Swap / Swaption) 定價
  ├── FX Forward / Option
  ├── Credit Default Swap
  ├── Greek 計算（Delta, Gamma, Vega, Theta, Rho）
  ├── VaR / Expected Shortfall
  ├── Portfolio aggregation
  └── 模型校準 (Calibration)

兩種模式：
  1. 本機模式：mock data 跑 pricing，學習用
  2. Marquee API 模式：接 GS 真實市場 data（需機構客戶 client_id）
```

---

## 原文翻譯：README 完整段落

> **原文**：*GS Quant is a Python toolkit for quantitative finance, created on top of one of the world's most powerful risk transfer platforms. Designed to accelerate development of quantitative trading strategies and risk management solutions, crafted over 25 years of experience navigating global markets.*

**繁中**：

> **GS Quant** 是 Python 量化金融工具包，建立在世界最強大的 risk transfer 平台之一上。設計用來加速量化交易策略和風險管理方案的開發，由 25 年航行全球市場的經驗打磨而成。

### 註解：「**world's most powerful risk transfer platforms**」是什麼？

指 Goldman Sachs 的內部系統 **SecDB** + **Slang**：
- **SecDB**（Securities Database）：1990s 由 Armen Avanessians 創建的衍生品定價系統
- **Slang**：高盛內部寫的領域特定語言（DSL），跑在 SecDB 上

**gs-quant 是 SecDB 對外的「**簡化 Python 接口**」**。內部 quant 用 Slang，外部用 gs-quant 透過 Marquee API 接 SecDB。

「**25 years**」= SecDB 從 1990s 中期開始累積至今。

---

> **原文**：*It is created and maintained by quantitative developers (quants) at Goldman Sachs to enable the development of trading strategies and analysis of derivative products. GS Quant can be used to facilitate derivative structuring, trading, and risk management, or as a set of statistical packages for data analytics applications.*

**繁中**：

> 由 Goldman Sachs 的量化開發者（quants）創建並維護，目的是讓使用者開發交易策略並分析衍生品產品。GS Quant 可用於：
> - 衍生品結構化（structuring）
> - 交易（trading）
> - 風險管理（risk management）
> - 或當作統計工具包用於數據分析

### 註解：「**quantitative developers (quants)**」是什麼角色？

「**Quant**」分幾種：

| 類型 | 工作內容 |
|---|---|
| Strat / Quant Researcher | 設計新交易策略、定價模型 |
| Quant Developer | 把 model 變成 production code |
| Quant Trader | 真的執行交易 |
| Risk Quant | 計算 portfolio 的 risk metrics |

**gs-quant 主要是 Quant Developer 寫給其他 Quants（研究員 + 交易員）用的**。所以代碼風格偏「**工程 polished**」而非「**research 原型**」。

---

> **原文**：*In order to access the APIs you will need a client id and secret. These are available to institutional clients of Goldman Sachs. Please speak to your sales coverage or Marquee Sales for further information.*

**繁中**：

> 要存取 APIs，你需要 client id 和 secret。這些只給 Goldman Sachs 的**機構客戶**。請聯絡你的銷售或 Marquee Sales 取得詳情。

### 註解：什麼能用、什麼不能用

| 功能 | 不接 Marquee | 接 Marquee |
|---|---|---|
| 衍生品定價（用你給的 vol、rate）| ✅ | ✅ |
| 計算 Greeks | ✅ | ✅ |
| Backtest 策略 | ✅（你自備 historical data） | ✅（用 GS data）|
| 拿即時 vol surface | ❌ | ✅ |
| 拿即時 rate curve | ❌ | ✅ |
| 拿即時 FX、commodity rates | ❌ | ✅ |
| 即時 portfolio risk | ❌ | ✅ |

**普通開發者能用到 80% 功能**，但「**接到真實 market data**」的最後 20% 需要 Marquee 帳號。

---

## 安裝（README）

> *Requirements:*
> *- Python 3.9 or greater*
> *- Access to PIP package manager*

```bash
pip install gs-quant
```

**就這樣**。沒有 license key、沒有 build from source、沒有 native dependency 麻煩。

---

## Hands-on：5 個範例

下面 5 個範例是基於 [Goldman Sachs Developer 文檔](https://developer.gs.com/docs/gsquant/) + gs-quant 官方 examples 整理。

### 範例 1：定價一個利率掉期（IR Swap）

```python
from gs_quant.instrument import IRSwap
from gs_quant.session import GsSession, Environment

# Session（本機 mock，不接 Marquee）
GsSession.use(Environment.PROD, client_id=None, client_secret=None)

# 建立 IR Swap
swap = IRSwap(
    'Pay',           # 我們 Pay fixed
    '10y',           # 期限 10 年
    'USD',           # 計價貨幣
    fixed_rate='atm' # 固定率 = at-the-money (current market rate)
)

# 定價（用 mock vol surface）
price = swap.price()
print(f"NPV: {price:.2f}")
```

**繁中解讀**：

| 概念 | 意義 |
|---|---|
| `IRSwap` | Interest Rate Swap = 利率掉期 |
| `'Pay'` | 你支付固定率，收浮動率 |
| `'10y'` | swap 期限 10 年 |
| `fixed_rate='atm'` | 用 at-the-money 固定率（市場常用設定）|
| `swap.price()` | NPV（Net Present Value），swap 當前理論價值 |

**意義**：機構交易員每天做這件事——快速定價一個假設 swap，決定是否報價給客戶。

---

### 範例 2：計算期權的 Greeks

```python
from gs_quant.instrument import EqOption, OptionType, OptionStyle
from gs_quant.risk import EqDelta, EqGamma, EqVega

# 建立一個 SPY call option
option = EqOption(
    underlier='.SPX',       # S&P 500
    strike='ATM',           # at the money
    expiration_date='6m',   # 6 個月後到期
    option_type=OptionType.Call,
    option_style=OptionStyle.European,
    notional_amount=1_000_000
)

# 計算 Delta（標的漲 1 點，option 漲多少）
delta = option.calc(EqDelta)

# 計算 Gamma（delta 的變化率）
gamma = option.calc(EqGamma)

# 計算 Vega（vol 漲 1%，option 漲多少）
vega = option.calc(EqVega)

print(f"Delta: {delta:.4f}")
print(f"Gamma: {gamma:.6f}")
print(f"Vega: {vega:.4f}")
```

**繁中解讀 Greeks**：

| Greek | 物理意義 | 直覺 |
|---|---|---|
| **Delta** | ∂Price/∂S | 標的價漲 1，option 漲多少 |
| **Gamma** | ∂Delta/∂S | Delta 變化速度 |
| **Vega** | ∂Price/∂σ | vol 漲 1%，option 漲多少 |
| **Theta** | -∂Price/∂t | 一天過去 option 損失多少（time decay）|
| **Rho** | ∂Price/∂r | 利率變動敏感度 |

**機構級**：他們不用「**1 個 Greek**」，是看「**Delta-hedged Gamma**」、「**Vega-hedged**」這些組合。

---

### 範例 3：跑 portfolio level risk

```python
from gs_quant.instrument import IRSwap, IRSwaption
from gs_quant.markets.portfolio import Portfolio
from gs_quant.risk import RollFwd, MarketDataPattern

# Portfolio 內 3 個 swaps
portfolio = Portfolio([
    IRSwap('Pay', '5y', 'USD', notional_amount=10_000_000),
    IRSwap('Receive', '10y', 'USD', notional_amount=5_000_000),
    IRSwaption('Pay', '1y', 'USD', notional_amount=20_000_000, strike='atm'),
])

# 整個 portfolio 的當前 NPV
npv = portfolio.price()
print(f"Portfolio NPV: {npv}")

# 跑明天的 scenario
with RollFwd(date='1b'):  # 1 business day
    tomorrow_npv = portfolio.price()
    
print(f"Tomorrow NPV (no vol change): {tomorrow_npv}")
print(f"Theta (1 day): {tomorrow_npv - npv:.2f}")
```

**繁中解讀**：

- `Portfolio` aggregates 多個衍生品
- `RollFwd` 是 scenario 工具，把日期往後 roll
- `1b` = 1 business day（跳過週末）

**機構真實 use case**：交易員把每晚 portfolio 跑 「**Theta**」，看明天會自動賺/賠多少。

---

### 範例 4：模型校準（calibration）

```python
from gs_quant.instrument import IRSwap
from gs_quant.risk import RollFwd, IRDelta
from gs_quant.markets.portfolio import Portfolio

# 假設你有 5 個市場觀察到的 swap rate
market_rates = {
    '1y': 0.0450,
    '2y': 0.0445,
    '5y': 0.0440,
    '10y': 0.0445,
    '30y': 0.0450,
}

# Calibration：找到一條 yield curve 使所有 swap 定價匹配市場
# (高盛內部的 calibration engine，你用 gs-quant 介面)
# ... (細節隨版本變)

# 然後用 calibrated curve 定價新 instrument
new_swap = IRSwap('Pay', '7y', 'USD', fixed_rate=0.0442)
fair_value = new_swap.price()  # 用剛 calibrate 的 curve
```

**繁中解讀**：

| 概念 | 意義 |
|---|---|
| Yield curve | 不同 maturity 的 rate 構成的曲線 |
| Calibration | 找出一條 curve，使它能還原所有觀察到的市場 instrument 的價格 |
| 為什麼要 calibrate | 你不知道未來 7y rate，但你用 calibrated curve 推導出來的「**fair 7y rate**」 |

**機構級 quant 一半工作是 calibration**。

---

### 範例 5：VaR (Value at Risk)

```python
from gs_quant.instrument import IRSwap
from gs_quant.risk import HistoricalSimulationVar

# Portfolio
swap = IRSwap('Pay', '10y', 'USD', notional_amount=100_000_000)

# 算 1-day 99% VaR：基於過去 250 個交易日
var_99 = swap.calc(HistoricalSimulationVar(confidence=0.99, lookback='250d'))

print(f"1-day 99% VaR: ${var_99:,.0f}")
```

**繁中解讀**：

- VaR = Value at Risk：「**99% confidence 下最大損失多少**」
- 1-day 99% VaR = 「**在 100 天裡有 1 天損失會超過這個數**」
- Historical simulation：用過去市場 movement 模擬今天 portfolio 反應

**監管要求**：Basel III / IV 要求銀行算 VaR，gs-quant 提供工業級實作。

---

## 為什麼這個庫是「**機構級**」

對比一個業餘 Python 期權定價：

```python
# 業餘：Black-Scholes 公式
import math
from scipy.stats import norm

def black_scholes_call(S, K, T, r, sigma):
    d1 = (math.log(S/K) + (r + 0.5*sigma**2)*T) / (sigma*math.sqrt(T))
    d2 = d1 - sigma*math.sqrt(T)
    return S*norm.cdf(d1) - K*math.exp(-r*T)*norm.cdf(d2)

price = black_scholes_call(100, 100, 0.5, 0.05, 0.20)
```

vs gs-quant：

```python
# 機構級
from gs_quant.instrument import EqOption, OptionType
option = EqOption(
    underlier='.SPX', strike='ATM', expiration_date='6m',
    option_type=OptionType.Call
)
price = option.price()
```

**業餘版假設**：
- 沒考慮 dividends
- 沒考慮 American style (early exercise)
- 沒考慮 vol smile
- 沒考慮 stochastic vol
- 沒考慮 jump
- 沒考慮 interest rate term structure

**gs-quant 全部考慮了**。差別不在「**幾行 code**」，在「**model assumptions**」的完備性。

---

## 跟 [Jason Zhu 109 個 repo](https://github.com/vins-hub/algo-trading-oss-stack-zh) 的對比

| 工具 | 領域 | gs-quant 強在哪 |
|---|---|---|
| QuantLib | 衍生品定價 C++ 庫 | gs-quant 介面更 pythonic，integration 更好 |
| QuantConnect Lean | Backtest 平台 | gs-quant 不做 backtest，只做 pricing/risk |
| Backtrader | Backtest 框架 | 同上 |
| zipline | Backtest 框架（已 deprecated）| 同上 |
| pyfolio | Performance analysis | gs-quant 不做 performance attribution |
| empyrical | Risk metrics | gs-quant 算的是 instrument-level risk |
| Hummingbot | 市場做市 | 完全不同領域 |

**gs-quant 的 niche**：**衍生品定價 + risk**。**不重疊**於 backtest / market making / portfolio optimization 工具。

---

## 限制（誠實面對）

### 限制 1：真實市場數據需要 Marquee

如上所述。本機你只能用：
- 自製 vol surface
- 自製 yield curve
- 自製 historical price

**對學習 OK，對 production trading 不夠**。

### 限制 2：完全依賴高盛模型

```
gs-quant 用的 model assumptions = Goldman 內部 SecDB 的 assumptions
```

**問題**：如果高盛的 model 有 systematic bias，你的 portfolio 也有同樣 bias。

**對沖**：機構通常用**多個 vendor model** cross-check（gs-quant + Bloomberg BVAL + Reuters）。

### 限制 3：學習曲線

gs-quant API 看似簡單，但**衍生品本身複雜**：
- 你要理解 ISDA 標準
- 你要理解 day count conventions（30/360, ACT/360, ACT/365）
- 你要理解 holiday calendar 對 cash flow 的影響
- 你要理解 vol smile / surface 怎麼來

**沒這些背景，gs-quant 對你沒意義**。

---

## 學習路徑建議

### 第 1 個月：基礎
- 讀 John Hull《Options, Futures, and Other Derivatives》前 10 章
- pip install gs-quant
- 跑官方 examples（github.com/goldmansachs/gs-quant/examples）

### 第 2 個月：實戰
- 用 yfinance + 你自己的 vol estimate 跑 BlackScholes / gs-quant 對比
- 試 IR Swap calibration

### 第 3 個月：進階
- 看 Goldman Sachs Quantitative Strategies Reports
- 學 stochastic vol (Heston) / local vol (Dupire)
- 用 gs-quant 跑 exotic options（barrier、Asian）

### 第 4 個月+：production
- 如果你在機構：接 Marquee
- 如果你自己 trade：用 gs-quant 跑 PnL attribution

---

## 申請 Marquee 帳號

> *Please speak to your sales coverage or Marquee Sales for further information.*

**你不是 GS 機構客戶 → 大概率拿不到**。

**replacement**：用 gs-quant 本機模式 + 自己 ingest 公開市場資料（Bloomberg academic, Yahoo Finance, FRED）。**80% 功能可用**。

---

## 致謝（README）

> *Please refer to Goldman Sachs Developer for additional information.*

[developer.gs.com/docs/gsquant](https://developer.gs.com/docs/gsquant/) 有：
- 完整 API reference
- Jupyter notebook 教學
- Marquee 整合範例
- Webinar 錄影

**這是免費的機構級 quant 教材**——比大多數大學的 derivatives 課程實用。

---

## Help

> *Please reach out to gs-quant@gs.com with any questions, comments or feedback.*

「**所有問題寄 gs-quant@gs.com**」——這是真 email，會回。

---

## 本章小結

| 觀念 | 為何重要 |
|---|---|
| gs-quant 是 SecDB 對外的 Python 介面 | 機構級 quant 思維入口 |
| 25 年衍生品市場經驗 | 跟「**業餘 Python 期權定價**」差別在 model assumptions |
| 本機模式 = 80% 功能 | 不接 Marquee 也學得到 |
| Marquee API = 真實市場資料 | 需要機構客戶 client_id |
| 與 [algo-trading stack 109 repo](https://github.com/vins-hub/algo-trading-oss-stack-zh) 不重疊 | 專注 pricing/risk，不做 backtest |
| 學習門檻不在 code，在衍生品理論 | 沒讀過 Hull 用不下去 |

---

## 接下來

➡️ [Ch 04: Perspective 深解](04-perspective-deep.md) — J.P. Morgan 開源的即時可視化引擎
