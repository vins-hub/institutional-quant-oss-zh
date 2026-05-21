[← 回 README](../README.md) · [← Ch 04](04-perspective-deep.md)

# 第 05 章：3 工具整合 Stack — 從定價、執行到視覺化的完整工作流

> **核心句**：magic-trace + gs-quant + Perspective 各自獨立有用，但**搭起來**才是 @WEB3_furture 推薦的核心價值——把「**機構級量化思維**」變成「**1 個工程師也能跑的 stack**」。本章畫出 3 個工具的整合架構與真實場景。

---

## 核心架構：3 個工具的角色

```
┌────────────────────────────────────────────────────────────────┐
│  量化系統的完整 lifecycle                                       │
└────────────────────────────────────────────────────────────────┘

   1. RESEARCH 階段（研究）
      ├── gs-quant 跑 pricing model
      ├── Jupyter 內 perspective.widget 看資料
      └── 確認 alpha 假設

         ↓

   2. IMPLEMENTATION 階段（實作）
      ├── 把策略寫成 Python / Rust / C++
      ├── 用 gs-quant pricing 作為 reference
      └── Unit test + integration test

         ↓

   3. PERFORMANCE TUNING 階段（性能優化）
      ├── magic-trace 找延遲源
      ├── 看哪個函數慢、為什麼慢
      └── 優化到 production latency 標準

         ↓

   4. PRODUCTION 階段（生產）
      ├── 服務跑起來
      ├── magic-trace 在 production 監控 tail latency
      ├── Perspective dashboard 顯示即時 PnL / risk
      └── 24/7 監控

         ↓

   5. POST-TRADE 分析
      ├── Perspective 看 trade log / heatmap
      ├── gs-quant 算 ex-post risk
      └── 找 model bias、迭代
```

---

## 真實場景 1：個人 quant 寫 BTC 期權做市 bot

假設你想做 BTC 期權做市，以下是 3 工具怎麼一起用。

### Step 1：用 gs-quant prototype pricing

```python
from gs_quant.instrument import EqOption, OptionType, OptionStyle

# 雖然 gs-quant 主要 SPX / 股票，但 framework 可改用於 BTC
# 你需要替換 vol surface 為自己抓的 Deribit vol surface

option = EqOption(
    underlier='BTC',
    strike=70000,
    expiration_date='30d',
    option_type=OptionType.Call,
    option_style=OptionStyle.European
)

fair_value = option.price()
delta = option.calc(EqDelta)
vega = option.calc(EqVega)

print(f"Fair value: ${fair_value:.2f}")
print(f"Delta: {delta:.4f}, Vega: {vega:.4f}")
```

**作用**：給每個 option 一個「**理論 fair value**」，做市報價時參考。

### Step 2：在 Jupyter 用 Perspective 看 vol surface

```python
import perspective
import pandas as pd

# 從 Deribit API 抓所有 BTC option 的 IV
deribit_data = fetch_deribit_iv()  # 你寫的 helper

df = pd.DataFrame(deribit_data)
# 欄位：strike, expiry, iv, mark_price, volume

# Perspective 顯示
table = perspective.Table(df)
perspective.PerspectiveWidget(
    table,
    plugin='Heatmap',
    columns=['iv'],
    group_by=['expiry'],
    split_by=['strike']
)
# ↓ 在 Jupyter 看到 vol surface heatmap
```

**作用**：眼睛確認 vol surface 形狀，找「**fair vs market vol 偏離**」做市機會。

### Step 3：寫做市 bot（Python / Rust）

```python
async def market_make_loop():
    while True:
        for option in tracked_options:
            # gs-quant 算 fair value
            fair = option.price()
            
            # 報價 = fair ± edge
            bid = fair - edge_per_side
            ask = fair + edge_per_side
            
            # 下單到 Deribit
            await deribit.place_order(option.id, 'bid', bid)
            await deribit.place_order(option.id, 'ask', ask)
        
        await asyncio.sleep(0.1)
```

### Step 4：用 magic-trace 找延遲

```bash
# 在 Linux + Intel 機器
magic-trace attach -pid $(pidof market_maker) -trigger '?'
# 選 'place_order' 作為 trigger
```

**作用**：每次 place_order 觸發 snapshot，你看到每筆下單從 fair_value 計算到 API 回應的完整 timing。

**典型發現**：
- gs-quant `option.price()` 慢 → 30ms
- aiohttp post 慢 → 50ms
- 加總 80ms per order → 30 options × 80ms = 2.4 秒一個 cycle
- 太慢！你的做市報價會 stale

### Step 5：優化後，Perspective 顯示 production

```python
# Production 服務啟動 perspective server
from perspective.handlers import starlette as perspective_starlette

app = Starlette()
app.add_route('/ws', perspective_starlette.handler(table))

# table 是 perspective.Table，市場做市 bot 每秒推送更新
table.update([
    {'option_id': '...', 'fair': ..., 'bid': ..., 'ask': ..., 'pnl': ...},
    ...
])
```

```html
<!-- 你的 dashboard -->
<perspective-viewer
    websocket="ws://localhost:8000/ws"
    plugin="Datagrid"
    columns="option_id,fair,bid,ask,pnl"
    sort='[["pnl","desc"]]'
></perspective-viewer>
```

**作用**：團隊任何人開瀏覽器就看到即時 PnL 排序。

---

## 真實場景 2：高頻交易 latency optimization

假設你接 binance futures，目標是 < 1ms tick-to-trade latency。

### Step 1：寫 trading loop（C++ / Rust 為主）

```rust
async fn on_market_data(tick: MarketTick) -> Result<()> {
    // 1. 計算 fair value
    let fair = compute_fair_value(&tick);
    
    // 2. 比較我的 quote
    if fair > my_ask {
        // 立刻吃單
        send_order(...).await?;
    }
    
    Ok(())
}
```

### Step 2：插入 magic-trace stop indicator

```rust
#[inline(never)]
pub fn magic_trace_stop_indicator() {}

async fn on_market_data(tick: MarketTick) -> Result<()> {
    let t0 = Instant::now();
    let fair = compute_fair_value(&tick);
    
    if fair > my_ask {
        send_order(...).await?;
        let latency_us = t0.elapsed().as_micros();
        if latency_us > 500 {
            magic_trace_stop_indicator();  // ← 慢請求觸發
        }
    }
    Ok(())
}
```

### Step 3：在 production 跑 magic-trace

```bash
magic-trace attach -pid $(pidof hft_bot) -trigger magic_trace_stop_indicator
# 等到觸發 → Ctrl+C → 拿 trace.fxt.gz
```

### Step 4：viewer 分析

打開 magic-trace.org，看到：
- 第 47 微秒在 `compute_fair_value` 
- 第 200 微秒在 `serialize_order`
- 第 350 微秒在 syscall `sendto`
- 第 600 微秒 return

**發現**：`serialize_order` 花了 150 微秒——太久。

### Step 5：優化

把 `serialize_order` 改為 zero-copy struct → 150us → 5us。

**完整 latency 從 600us → 455us，improvement 24%**。

### Step 6：Perspective dashboard 監控

```python
# Backend 收每次 trade 的 latency log
table.update([
    {'ts': ..., 'symbol': 'BTC', 'latency_us': 455, 'pnl': ...}
])
```

```html
<perspective-viewer
    plugin="Y Line"
    columns="latency_us"
    group_by="ts"
></perspective-viewer>
```

**作用**：你看到「**latency over time**」線圖，**發現某個時段網路抖動 → magic-trace 重新 attach 找 root cause**。

---

## 真實場景 3：機構級 portfolio risk monitor

假設你負責一個有 100 個衍生品 position 的 portfolio。

### Step 1：每日跑 portfolio risk（gs-quant）

```python
from gs_quant.markets.portfolio import Portfolio
from gs_quant.risk import IRDelta, EqDelta, FXVar

# 100 個 instrument 構成 portfolio
portfolio = Portfolio.from_csv('positions.csv')  # IR swaps, eq options, FX forwards

# 每日 risk metric
ir_delta = portfolio.calc(IRDelta)
eq_delta = portfolio.calc(EqDelta)
var_99 = portfolio.calc(FXVar, confidence=0.99)

# 輸出 to perspective
risk_df = pd.DataFrame({
    'instrument': portfolio.instruments,
    'ir_delta': ir_delta,
    'eq_delta': eq_delta,
    'var_99': var_99,
    'concentration': portfolio.concentration_metric()
})
```

### Step 2：Perspective dashboard 顯示

```python
table = perspective.Table(risk_df)
table_widget = perspective.PerspectiveWidget(
    table,
    plugin='Treemap',
    columns=['var_99'],
    group_by=['asset_class', 'instrument']
)
```

**作用**：Risk manager 一眼看到 treemap，**最大 risk 來自哪個 asset class 的哪幾個 instrument**。

### Step 3：發現異常 → magic-trace 追蹤系統

如果 daily run 從 5 分鐘變成 30 分鐘，你需要找原因：

```bash
magic-trace attach -pid $(pidof portfolio_risk_runner)
# 等 30 分鐘跑完 → Ctrl+C
```

打開 trace，看到「**90% 時間在某個 calibration 函數**」——你發現該 calibration 用了次 cubic 內插法（過去是 linear），改回 linear 後恢復 5 分鐘。

---

## 整合架構：完整 production setup

```
┌──────────────────────────────────────────────────────────────┐
│  Trading Server (Linux + Intel, EC2 c5n.4xlarge 或 dedicated) │
│                                                                │
│   ├── trading_loop.rs                                         │
│   │   ├── 嵌入 magic_trace_stop_indicator                     │
│   │   └── 推送 trade events 到 Redis stream                   │
│   │                                                            │
│   ├── magic-trace（觸發 mode）                                │
│   │   └── Attach on demand                                    │
│   │                                                            │
│   └── pricing_service.py（gs-quant）                          │
│       └── 提供 REST endpoint: /price?option_id=...           │
└──────────────────────────────────────────────────────────────┘
                          ↓                  ↓
                          Redis              S3 (trace files)
                          ↓
┌──────────────────────────────────────────────────────────────┐
│  Dashboard Server                                            │
│                                                                │
│   ├── perspective_server.py                                   │
│   │   ├── 訂閱 Redis stream                                   │
│   │   ├── perspective.Table().update()                        │
│   │   └── WebSocket handler for browser                       │
│   │                                                            │
│   └── nginx 反向代理 + TLS                                    │
└──────────────────────────────────────────────────────────────┘
                          ↓
                  Browser <perspective-viewer>
                  ↑
                  Team 任意成員開 dashboard
```

---

## 整合的 7 個 best practice

### 1. 用 gs-quant **prototype**，production 寫自己的 model

gs-quant 跑 Python 太慢給 HFT 用。**用它確認你的 model 數學對**，然後**用 Rust / C++ 重寫**進 production。

### 2. magic-trace stop indicator **留在 production code**

不會有性能影響（除非 attach），attach 時極好用。

### 3. Perspective dashboard 用 **immutable update pattern**

```python
# 每次更新整批 row，不要逐個更新
table.update(batch_of_100_rows)
```

vs

```python
# ❌ 慢
for row in rows:
    table.update([row])
```

### 4. 訂單流用 **Arrow format 跨組件**

```python
# producer
arrow_record_batch = pa.RecordBatch.from_pandas(df)

# consumer (Perspective)
table.update(arrow_record_batch)
```

**避免** JSON 序列化開銷。

### 5. 把 magic-trace trace 上傳 S3 **保留 7 天**

```bash
# Cron: 每天清理舊 trace
find /tmp/traces -mtime +7 -delete
```

**production debug 場景**：客戶報 30 分鐘前有問題 → 你拉 trace 看 → 確認 / 排除。

### 6. Perspective server 開 **rate limit**

```python
table.update(rows, port=batch_port)
# batch_port 控制每秒幾次推送
```

**避免** 1 千個 events/s 壓死前端。

### 7. gs-quant 跑 **異步**

```python
# 別 block trading loop
async def update_pricing():
    fair = await asyncio.to_thread(lambda: option.price())
    # gs-quant call 是 sync, 用 to_thread 包
```

---

## 對 1 人團隊的 minimum setup

如果你獨自一人想用這 3 工具，最小 setup：

```bash
# 1. 本機環境
python -m venv venv
source venv/bin/activate
pip install gs-quant perspective-python jupyterlab

# 2. 跑 Jupyter
jupyter lab

# 3. (可選) Linux + Intel 機器跑 magic-trace
#    沒有的話跳過
```

**1 個人 1 個下午就能跑通**。

---

## 整合的 anti-patterns

### ❌ Anti-pattern 1：用 gs-quant 跑 HFT

gs-quant Python 一個 `option.price()` 約 10-100ms。
HFT 需要 < 1ms。**完全不適合**。

**對策**：用 gs-quant 算 reference，real-time pricing 寫 Rust。

### ❌ Anti-pattern 2：用 Perspective 顯示靜態圖表

> 「**我要一個漂亮的 marketing 圖**」

用 d3.js / Plotly / Figma。Perspective 是給「**互動 + 大資料**」用。

### ❌ Anti-pattern 3：用 magic-trace 找 Python 內部問題

magic-trace 看 C 層 syscall，看不到 Python interpreter 內部。
**對策**：用 py-spy / cProfile / Scalene。

### ❌ Anti-pattern 4：用全部 3 個工具做簡單需求

如果你只是「**寫一個下單腳本**」，**只用 CCXT + matplotlib 就好**。
**用 3 個機構級工具是過度工程**。

---

## 跟 [Jason Zhu 109 個 repo](https://github.com/vins-hub/algo-trading-oss-stack-zh) 結合

把 3 個工具放進 Jason 的 109 個 repo 生態：

| Jason 推薦 | 跟本 stack 整合方式 |
|---|---|
| CCXT | 訂單流接 → Perspective 顯示 |
| Freqtrade | Backtest → 結果丟 perspective.Table |
| Lean | 同上 |
| ta-lib / pandas-ta | 技術指標 → gs-quant 算 fair value 對比 |
| Hummingbot | 做市 bot → magic-trace 找延遲 |
| hftbacktest | Backtest 結果 → Perspective dashboard |

**3 個工具是 Jason 109 個 repo 的「**機構級補丁**」**。

---

## 本章小結

| 觀念 | 為何重要 |
|---|---|
| gs-quant for pricing, magic-trace for latency, Perspective for viz | 各司其職 |
| Production stack = research stack + 監控 | 不只是寫 strategy |
| Arrow 跨組件 | 零序列化 |
| Stop indicator pattern | production debug |
| 用 gs-quant prototype，Rust 重寫 | 設計與實作分離 |
| 1 人團隊 1 下午 setup | 不需要 50 人 quant team |

---

## 接下來

➡️ [Ch 06: 跟 Jason 109 個 repo 對比](06-comparison-with-jasonzhu-stack.md) — 怎麼結合 @GoSailGlobal 的全景地圖
