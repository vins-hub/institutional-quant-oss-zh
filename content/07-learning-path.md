[← 回 README](../README.md) · [← Ch 06](06-comparison-with-jasonzhu-stack.md)

# 第 07 章：4 週學習路線圖 — 從 install 到 production

> **核心句**：給「**真的想學起來**」的讀者一個有節奏的 4 週計劃。每週 5-10 小時，第 4 週末你會有：（1）真實跑過 3 個工具的 demo（2）自己寫過簡單整合（3）對機構級 quant 工程有實感。

---

## 適用對象

| 你是 | 推薦 |
|---|---|
| 完全沒寫過 trading code | ⚠️ 先讀 [Jason Ch 05 學習路線](https://github.com/vins-hub/algo-trading-oss-stack-zh/blob/master/content/05-learning-path.md) 12 週版 |
| 寫過 1-2 個 Python crypto bot | ✅ 適合本 4 週計劃 |
| 已在 quant team 工作 | ✅ 這 4 週是 onboarding 補強 |
| 純 backend dev 想轉 quant | ✅ 適合，但要補金融基礎 |

---

## 環境 prerequisites

### 必備
- Python 3.9+
- pip 或 poetry
- Jupyter Lab
- Git

### 建議
- macOS / Linux（Windows 也行但 magic-trace 跑不了）
- Linux + Intel 機器（為了 magic-trace）—— 可用 EC2 c5n.large

### 預算
```
個人學習：$0（純本機）
+ EC2 instance for magic-trace：~$0.1/hr ✕ 20hr = $2
+ (可選) GS Marquee：需機構，不適用
總計：< $10
```

---

## Week 1：環境 + magic-trace

### Day 1-2：安裝環境

```bash
# 建議用 conda / poetry / venv 隔離
python -m venv ~/venv/quant-stack
source ~/venv/quant-stack/bin/activate

# 安裝 3 個工具
pip install gs-quant perspective-python jupyterlab pandas pyarrow

# magic-trace（Linux + Intel only）
# 若 Mac M1/M2，跳過或開 Linux EC2
ssh ec2-user@your-linux-intel-server
wget https://github.com/janestreet/magic-trace/releases/latest/download/magic-trace
chmod +x magic-trace
./magic-trace -help
```

**完成 checkpoint**：
- [ ] `python -c "import gs_quant, perspective; print('OK')"` 跑出 OK
- [ ] `./magic-trace -help` 顯示幫助
- [ ] `jupyter lab` 啟動瀏覽器

### Day 3-4：magic-trace demo

跟 [Ch 02](02-magic-trace-deep.md) 的 5 步驟教學：

```bash
# 1. 拿 demo.c
wget https://raw.githubusercontent.com/janestreet/magic-trace/master/demo/demo.c

# 2. 編譯
gcc demo.c -ldl -o demo

# 3. 跑
./demo &
DEMO_PID=$!

# 4. attach
magic-trace attach -pid $DEMO_PID

# 5. 等 5 秒 Ctrl+C
# 6. 拿 trace.fxt.gz
ls trace.fxt.gz
```

打開 https://magic-trace.org，load trace 檔，跟 [Ch 02 Step 4-5](02-magic-trace-deep.md) 的操作 zoom in 看 cos function 細節。

**完成 checkpoint**：
- [ ] 看到 dlopen → dlsym → cos → printf 一個 loop
- [ ] 量到 cos ~5.7us
- [ ] 看到 5 個 page fault `[untraced]` cell
- [ ] 加 -trace-include-kernel 看到 page fault handler

### Day 5：trace 自己的程式

寫一個 C / Rust 簡單程式，trace 它：

```c
// fizzbuzz.c
#include <stdio.h>
#include <stdlib.h>

int is_div(int n, int d) { return n % d == 0; }

void process(int n) {
    if (is_div(n, 15)) printf("FizzBuzz\n");
    else if (is_div(n, 3)) printf("Fizz\n");
    else if (is_div(n, 5)) printf("Buzz\n");
    else printf("%d\n", n);
}

int main() {
    for (int i = 1; i <= 100; i++) {
        process(i);
        usleep(50000);  // 50ms
    }
    return 0;
}
```

```bash
gcc fizzbuzz.c -o fizzbuzz
./fizzbuzz &
magic-trace attach -pid $(pidof fizzbuzz)
# Ctrl+C 後看 trace
```

**目標**：習慣「**自己的 code → trace → 探索**」工作流。

### Day 6-7：Week 1 review

寫 200 字 markdown 紀錄：
- magic-trace 解決什麼問題？
- 它跟 perf 差別在哪？
- 你還想 trace 什麼？

**這篇短文是 [Garry Tan Ratchet](https://github.com/vins-hub/garrytan-complexity-ratchet-zh) 的「**documentation**」**——強迫你 sediment 學習。

---

## Week 2：gs-quant 衍生品定價

### Day 8：基礎安裝 + 文檔

```bash
pip install gs-quant
```

讀官方教學：https://developer.gs.com/docs/gsquant/

**重點章節**：
- Getting Started
- Tutorials > Pricing
- Tutorials > Risk

### Day 9-10：第一個 IR Swap

```python
from gs_quant.instrument import IRSwap
from gs_quant.session import GsSession, Environment

# Session（不接 Marquee，本機 mock）
GsSession.use(Environment.PROD, client_id=None, client_secret=None)

# 10 年 USD IR Swap，pay fixed
swap = IRSwap('Pay', '10y', 'USD', fixed_rate='atm')

# 定價
price = swap.price()
print(f"NPV: {price:.4f}")

# Greeks
delta = swap.calc(...) # IRDelta
print(f"DV01: {delta}")
```

**目標**：跑通一個 swap pricing，看到 number。

### Day 11-12：Eq Option Greeks

```python
from gs_quant.instrument import EqOption, OptionType
from gs_quant.risk import EqDelta, EqGamma, EqVega

opt = EqOption(
    underlier='.SPX', 
    strike='ATM',
    expiration_date='6m',
    option_type=OptionType.Call
)

print(f"Price: {opt.price()}")
print(f"Delta: {opt.calc(EqDelta)}")
print(f"Gamma: {opt.calc(EqGamma)}")
print(f"Vega:  {opt.calc(EqVega)}")
```

**理解每個 Greek 的意義**——回 [Ch 03](03-gs-quant-deep.md) 看註解。

### Day 13：Portfolio + Risk

```python
from gs_quant.markets.portfolio import Portfolio

portfolio = Portfolio([
    IRSwap('Pay', '5y', 'USD', notional_amount=10_000_000),
    IRSwap('Receive', '10y', 'USD', notional_amount=5_000_000),
])

print(f"NPV: {portfolio.price()}")
```

### Day 14：Week 2 review

寫短文：
- gs-quant 解決什麼問題？
- 它跟你自己寫的 Black-Scholes 差別在哪？
- 為什麼機構願意開源？（回 [Ch 01](01-why-institutions-open-source.md)）

---

## Week 3：Perspective 視覺化

### Day 15-16：Jupyter widget

```bash
pip install perspective-python ipywidgets
jupyter lab
```

```python
# Notebook cell
import pandas as pd
import perspective

# 隨便產生資料
df = pd.DataFrame({
    'symbol': ['BTC']*1000,
    'price': [68000 + i*10 for i in range(1000)],
    'volume': [1000 + i for i in range(1000)],
    'ts': pd.date_range('2026-05-21', periods=1000, freq='1min')
})

# Perspective widget
table = perspective.Table(df)
perspective.PerspectiveWidget(table)
```

**目標**：在 Jupyter 看到 dashboard。試 grid / line / bar / heatmap。

### Day 17-18：流式更新

```python
# Notebook cell 1
table = perspective.Table({
    'ts': [],
    'price': [],
    'volume': []
})
perspective.PerspectiveWidget(table)
```

```python
# Notebook cell 2 — 模擬即時 feed
import time
import random
for i in range(100):
    table.update([{
        'ts': time.time(),
        'price': 68000 + random.uniform(-100, 100),
        'volume': random.randint(50, 200)
    }])
    time.sleep(0.5)
```

**目標**：看到 dashboard 即時更新。

### Day 19-20：純 HTML viewer

```html
<!-- index.html -->
<!DOCTYPE html>
<html>
<head>
<script type="module" src="https://cdn.jsdelivr.net/npm/@perspective-dev/viewer/dist/cdn/perspective-viewer.js"></script>
<script type="module" src="https://cdn.jsdelivr.net/npm/@perspective-dev/viewer-datagrid/dist/cdn/perspective-viewer-datagrid.js"></script>
<script type="module" src="https://cdn.jsdelivr.net/npm/@perspective-dev/viewer-d3fc/dist/cdn/perspective-viewer-d3fc.js"></script>
<style>perspective-viewer { height: 600px; }</style>
</head>
<body>
<perspective-viewer></perspective-viewer>
<script type="module">
import perspective from "https://cdn.jsdelivr.net/npm/@perspective-dev/client/dist/cdn/perspective.js";

const worker = await perspective.worker();
const table = await worker.table({
    'symbol': ['BTC', 'ETH', 'SOL'],
    'price': [68000, 3500, 145],
    'volume': [1.2e9, 8e8, 2e8]
});

document.querySelector('perspective-viewer').load(table);
</script>
</body>
</html>
```

```bash
python -m http.server 8000
# 瀏覽器訪問 localhost:8000
```

**目標**：純 HTML 環境跑 Perspective。

### Day 21：Week 3 review

寫短文：
- Perspective 比 matplotlib 強在哪？比 Bloomberg Terminal 強在哪？弱在哪？
- 你會用 Perspective 在你接下來的 project 嗎？

---

## Week 4：整合 + production-grade

### Day 22-23：3 工具整合 mini-project

寫一個小 demo：
- gs-quant 算一組期權 fair value
- 即時跑 valuation loop（每秒 1 次）
- 結果推到 Perspective dashboard
- 如果 valuation 慢，用 magic-trace 看哪裡慢

```python
# valuation_loop.py
import asyncio
import perspective
from gs_quant.instrument import EqOption, OptionType

# 建立 options
options = [
    EqOption(underlier='.SPX', strike=k, expiration_date='3m', option_type=OptionType.Call)
    for k in [4500, 4600, 4700, 4800, 4900, 5000]
]

# Perspective table
table = perspective.Table({
    'strike': [],
    'fair_value': [],
    'delta': [],
    'ts': []
})

async def update_loop():
    while True:
        rows = []
        for opt in options:
            rows.append({
                'strike': opt.strike,
                'fair_value': opt.price(),
                'delta': opt.calc(EqDelta),
                'ts': time.time()
            })
        table.update(rows)
        await asyncio.sleep(1)

asyncio.run(update_loop())
```

```python
# dashboard 在 Jupyter
perspective.PerspectiveWidget(table)
```

**目標**：3 工具搭起來跑通。

### Day 24-25：magic-trace tune 你的 loop

如果上面 valuation_loop 慢，attach magic-trace 看哪裡慢：

```bash
magic-trace attach -pid $(pidof python) -trigger '?'
# 選 update_loop 或 price 函數
```

打開 trace 看哪個 call 慢。

**典型發現**：gs-quant 跑 6 個 options 約 6 秒 → 1 秒 1 個。如果你希望 0.1 秒一輪，要：
- 減少 options 數量
- async parallel calculations
- 用 Rust / C++ 重寫 hotpath

### Day 26-27：寫一個 production-grade dashboard

```python
# server.py
from starlette.applications import Starlette
from starlette.routing import WebSocketRoute, Route
from starlette.responses import FileResponse
import perspective
from perspective.handlers import starlette as perspective_starlette

table = perspective.Table({...})

# 推進來的 worker
async def market_data_worker():
    while True:
        # 從你的 valuation_loop 推資料
        table.update([...])
        await asyncio.sleep(0.5)

app = Starlette(routes=[
    Route('/', lambda req: FileResponse('index.html')),
    WebSocketRoute('/ws', perspective_starlette.handler(table))
])

@app.on_event('startup')
async def startup():
    asyncio.create_task(market_data_worker())
```

```bash
uvicorn server:app --reload --port 8000
# 瀏覽器訪問 localhost:8000
```

**目標**：有後端推送 + 前端 viewer，**完整 self-hosted dashboard**。

### Day 28：Week 4 review + 自我評估

寫長文 review（500-1000 字）：
- 4 週你學到什麼？
- 3 工具你會在 production 用嗎？
- 跟你預期一致嗎？
- 下一步呢？

---

## 4 週完成 checklist

| 項目 | 完成 |
|---|---|
| 跑通 magic-trace demo.c | [ ] |
| trace 自己寫的 C/Rust 程式 | [ ] |
| gs-quant 跑通 IRSwap 定價 | [ ] |
| gs-quant 跑通 EqOption + Greeks | [ ] |
| gs-quant Portfolio aggregation | [ ] |
| Perspective Jupyter widget | [ ] |
| Perspective 流式更新 | [ ] |
| Perspective 純 HTML viewer | [ ] |
| 3 工具整合 mini-project | [ ] |
| magic-trace tune Python loop | [ ] |
| Production-grade WebSocket dashboard | [ ] |
| 4 篇 review 短文 | [ ] |

---

## 進階：Week 5+ 持續學習

完成 4 週後，分支路徑：

### Track A：性能工程師
- 學 Rust（[Rust Book](https://doc.rust-lang.org/book/)）
- 寫 HFT loop in Rust
- magic-trace tune 到 sub-millisecond
- 學 Linux kernel tuning（CPU isolation, NUMA, isolcpus）

### Track B：衍生品量化
- 讀 John Hull《Options, Futures, and Other Derivatives》
- 學 stochastic vol (Heston model)
- 用 gs-quant 跑 exotic options
- 學 PFE / CVA calculation

### Track C：Dashboard 工程師
- 學 React + Web Components
- 寫客製 Perspective plugin
- 接 multi-data-source dashboard
- 部署 Kubernetes

### Track D：完整 trading bot
- 結合 [Jason 12 週量化路線](https://github.com/vins-hub/algo-trading-oss-stack-zh/blob/master/content/05-learning-path.md)
- 接 CCXT + Hummingbot
- 加 gs-quant pricing 作 reference
- 加 magic-trace + Perspective 作監控

---

## 給時間有限的人：Minimum 1 天 sprint

如果你只有 1 天 8 小時，**只跑這個**：

```
Hour 1: pip install gs-quant perspective-python jupyter
Hour 2: Jupyter notebook 跑 gs-quant 第一個 swap
Hour 3: Jupyter 跑 perspective widget
Hour 4: 整合：gs-quant 算 → perspective 顯示
Hour 5-6: 寫一個自己的小範例
Hour 7: 讀 [Ch 03](03-gs-quant-deep.md) + [Ch 04](04-perspective-deep.md)
Hour 8: 寫 100 字 review
```

**1 天版**省略 magic-trace（需 Linux 環境，setup 太久），但 80% 學到 gs-quant + Perspective 核心。

---

## 給時間充裕的人：3 個月深度

```
Month 1: 4 週 plan + 補金融基礎（Hull options 前 10 章）
Month 2: 整合 [Jason 12 週量化路線](https://github.com/vins-hub/algo-trading-oss-stack-zh/blob/master/content/05-learning-path.md) + 寫一個 strategy
Month 3: 跑 paper trade + 加 production-grade 監控（Perspective + magic-trace）
```

3 個月底你能：
- ✅ 看懂機構級量化邏輯
- ✅ 自己跑 backtest + paper trade
- ✅ 維運 self-hosted dashboard
- ✅ Production debug C/Rust hot path

---

## 本章小結

| Week | 目標 | 工具 |
|---|---|---|
| 1 | 環境 + magic-trace 上手 | magic-trace |
| 2 | gs-quant 衍生品定價 | gs-quant |
| 3 | Perspective 視覺化 | Perspective |
| 4 | 3 工具整合 production-grade | 全部 |

---

## 接下來

➡️ [Ch 08: 跟 vinshub 方法論的關聯](08-relation-to-vinshub-methodology.md) — 6 個 repo 構成完整體系
