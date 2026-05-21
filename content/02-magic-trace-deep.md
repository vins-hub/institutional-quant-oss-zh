[← 回 README](../README.md) · [← Ch 01](01-why-institutions-open-source.md)

# 第 02 章：magic-trace 深解 — Jane Street 的奈秒級 profiler

> **核心句**：magic-trace 是 Jane Street 把 Intel Processor Trace 包裝成「**ctrl+c 就拿 trace**」的奇蹟工具。普通 profiler 看不到的延遲源，它能精確到單一函數呼叫的 40ns 級。本章把官方 README + 原理 + 使用流程 + production 應用一次完整中文化。

---

## TL;DR

```
傳統 profiler（gprof、perf）= 隨機取樣
   每 1ms 拍照一次，「**這個瞬間在哪個 function**」

magic-trace = 完整記錄
   每一條 CPU 指令、每一個 call、每一個 return
   ~40ns 解析度
   ~10ms ring buffer 長度
   2%-10% overhead
```

**差別**：
- 傳統 profiler 看到「**70% 時間在 foo()**」
- magic-trace 看到「**foo() 在第 47 次被呼叫時花了 5.7us，因為 page fault**」

---

## 原文翻譯：Overview 段

> **原文**：*magic-trace collects and displays high-resolution traces of what a process is doing. People have used it to:*
>
> *- figure out why an application running in production handles some requests slowly while simultaneously handling a sea of uninteresting requests,*
> *- look at what their code is actually doing instead of what they think it's doing,*
> *- get a history of what their application was doing before it crashed, instead of a mere stacktrace at that final instant,*
> *- ...and much more!*

**繁中**：

> magic-trace 收集並顯示「**進程在做什麼**」的高解析度追蹤。人們用它做過：
>
> - 搞清楚為什麼 production 應用在處理一堆無聊請求時，會有某些請求慢到不正常
> - 看代碼**實際**在做什麼，而不是你**以為**它在做什麼
> - 拿到應用 crash 前的歷史，而不只是 crash 那一瞬間的 stacktrace
> - ……以及更多場景

### 註解：3 個案例的深意

#### 案例 1：「**處理一堆無聊請求時，某些請求慢到不正常**」

這是 **tail latency** 問題——平均很快，但 P99 / P99.9 慢。

**傳統 profiler 抓不到**，因為：
- 1ms 取樣對 100ms 慢請求只取到 100 次
- 100 次取樣 noise 很大
- 看不到「**這次慢是因為哪個 call**」

**magic-trace 抓得到**，因為：
- 整個請求每一條指令都記
- 你直接看到「**這次卡 30ms 在 lock acquire**」
- 對比正常請求「**lock acquire 只花 100us**」

**這就是 Jane Street 寫 magic-trace 的核心動機**——他們 production 有大量這種 tail latency 偵測需求。

#### 案例 2：「**代碼實際在做什麼 vs 你以為**」

```python
# 你以為：
def process():
    parse()    # 快
    compute()  # 慢
    return result

# magic-trace 顯示：
def process():
    parse()    # 慢！因為 GIL 競爭
    compute()  # 快
    return result
```

人類腦中模型常常錯。**這個工具讓你「**看到**」程式真實行為**。

#### 案例 3：「**Crash 前的歷史**」

普通 crash dump = 那一瞬間的 stack
magic-trace = crash 前 ~10ms 所有 control flow

**這對「**間歇性 crash**」尤其關鍵**——你看到「**crash 前 8ms 拋了一個 exception，被 catch 後 5ms 進入某個分支才 crash**」。

---

## 4 個核心特性

> **原文**：
> *- has 2%-10% overhead,*
> *- doesn't require application changes to use,*
> *- traces every function call with ~40ns resolution, and*
> *- renders a timeline of call stacks going back (a configurable) ~10ms.*

**繁中 + 註解**：

| 特性 | 數值 | 意義 |
|---|---|---|
| Overhead | 2%-10% | 可以**開在 production**，不會明顯影響服務 |
| 應用改動 | 0 | **attach 任何 running process**，不用 recompile |
| 解析度 | ~40ns | 比 1 個 CPU cycle 還細（Intel CPU @ 3GHz 一個 cycle = 0.33ns，~120 cycles）|
| Ring buffer 長度 | ~10ms | 可調，「**最近 10ms 全紀錄**」|

### 為什麼是 ~40ns 而不是更細？

Intel PT 本身的限制：CPU 把指令序列壓縮編碼後寫進 ring buffer，**解碼後重建 timing 的精度受 Intel PT timestamping 機制影響**。實務上 ~40ns 已經是 production 用得到的最細粒度。

### 為什麼是 ~10ms 而不是更長？

Ring buffer 寫入速度約 50-200 MB/s。10ms 對應 500KB-2MB，**夠抓「**某個慢請求發生時**」的 context**。
更長 = 寫得更慢，**對 overhead 不利**。

---

## 跟 `perf` 的核心差別

> **原文**：*You use it like perf. The key difference from perf is that instead of sampling call stacks throughout time, magic-trace uses Intel Processor Trace to snapshot a ring buffer of all control flow leading up to a chosen point in time.*

**繁中**：

```
perf:
   時間軸: ──*────*────*────*────*────*──
              ↑                        ↑
              取樣點                    取樣點
              （只看到「這一瞬間」）

magic-trace:
   時間軸: ──████████████████████████──
            完整記錄 → 在某個觸發點 snapshot ring buffer
            → 你拿到那個觸發點之前 10ms 的全部
```

**註解**：
- perf 是「**統計**」（aggregate）
- magic-trace 是「**敘事**」（narrative）

對「**為什麼這次慢**」這種**單次事件**問題，magic-trace 完勝。

---

## 安裝（README 完整步驟翻譯）

### 系統要求

> *Make sure the system you want to trace is supported. The constraints that most commonly trip people up are: VMs are mostly not supported, Intel only (Skylake or later), Linux only.*

繁中：

| 要求 | 內容 |
|---|---|
| OS | Linux only（不支援 Mac / Windows）|
| CPU | Intel 處理器（Skylake 或更新）|
| 環境 | 大多數 VM 不支援（裸機或 KVM 大型主機可）|

**幾個 catch**：
- **AMD CPU 不行**（沒 Intel PT）
- **Mac M1/M2 不行**（ARM）
- **AWS EC2 部分支援**（看實例類型，Intel + dedicated host 可）
- **Docker 容器內**：要看宿主機，通常可

### 安裝步驟

```bash
# 1. 從 release 頁下載 prebuilt binary
wget https://github.com/janestreet/magic-trace/releases/latest/download/magic-trace
chmod +x magic-trace

# 或下載 deb package
sudo dpkg -i magic-trace*.deb

# 2. 測試
./magic-trace -help
```

**版本檢查**：定期查 https://github.com/janestreet/magic-trace/releases 看新版。

---

## Hands-on：5 步驟教學（README 完整翻譯）

> **原文 Step 1**：*Here's a sample C program to try out. It's a slightly modified version of the example in `man 3 dlopen`. Download that, build it with `gcc demo.c -ldl -o demo`, then leave it running `./demo`. We're going to use that program to learn how `dlopen` works.*

**繁中 Step 1**：

```bash
# 拿官方 demo.c
wget https://raw.githubusercontent.com/janestreet/magic-trace/master/demo/demo.c

# 編譯
gcc demo.c -ldl -o demo

# 跑起來
./demo
```

`demo.c` 是 `dlopen` 的 demo：載入 `libm.so`，呼叫 `cos`，輸出結果，反覆。

**用途**：學 magic-trace 工作流。

---

> **Step 2**：*Run `magic-trace attach -pid $(pidof demo)`. When you see the message that it's successfully attached, wait a couple seconds and Ctrl+C magic-trace. It will output a file called `trace.fxt.gz` in your working directory.*

**繁中 Step 2**：

```bash
# 在另一個 terminal
magic-trace attach -pid $(pidof demo)
# 看到 "attached" 訊息後等幾秒
# Ctrl+C
# 工作目錄產生 trace.fxt.gz
```

**註**：`Ctrl+C` 不是中斷 demo，是中斷 magic-trace。magic-trace 看到 SIGINT 後**才**從 ring buffer dump 出 trace。

---

> **Step 3**：*Open magic-trace.org, click "Open trace file" in the top-left-hand and give it the trace file generated in the previous step.*

**繁中 Step 3**：
- 瀏覽器打開 https://magic-trace.org（這是 Jane Street 提供的 viewer）
- 左上角 "Open trace file"
- 選 `trace.fxt.gz`

**註**：viewer 是 Perfetto 的 fork，**全部在你 browser 跑，不上傳**（README 明說了 privacy）。

---

> **Step 4**：*That should have expanded into a trace. Zoom in until you can see an individual loop through dlopen/dlsym/cos/printf/dlclose.*
>
> *- W zooms into wherever your mouse cursor is pointed,*
> *- S zooms out,*
> *- A moves left,*
> *- D moves right, and*
> *- scroll wheel moves your viewport up and down the stack.*

**繁中 Step 4**：

操作：

| 鍵 | 動作 |
|---|---|
| W | 放大（zoom in），對準滑鼠位置 |
| S | 縮小（zoom out） |
| A | 左移 |
| D | 右移 |
| 滾輪 | 上下移（看 stack 深度）|

zoom in 找到一個 loop：`dlopen → dlsym → cos → printf → dlclose`

---

> **Step 5**：*Click and drag on the white space around the call stacks to measure. Plant flags by clicking in the timeline along the top. Using the measurement tool, measure how long it takes to run `cos`. On my screen it takes ~5.7us.*

**繁中 Step 5**：

操作：
- 在 call stack 旁的空白處 click+drag → **量測 duration**
- 在頂部時間軸點擊 → **插旗子**

實測：`cos` 大約 5.7us。

### 進階：發現 page fault

> **原文後段**：*you might notice that taking 6us to run cos is a really long time! If you zoom in even more, you'll see that there's actually five pink "[untraced]" cells in there. If you re-run magic-trace with root and pass it -trace-include-kernel, you'll see stacktraces for those. They're page fault handlers! The demo program actually calls cos twice. If you zoom in even more near the end of the 6us cos call, you'll see that the second call takes far less time and does not page fault.*

**繁中翻譯與註解**：

「**6us 跑一個 `cos` 太久了**」——這是直覺。zoom in 更細看到 **5 個粉紅色 `[untraced]` cell**。

**第一個發現**：那 5 個 untraced 是 **page fault handler**。

```bash
# 加 root + kernel trace 看
sudo magic-trace attach -pid $(pidof demo) -trace-include-kernel
```

**第二個發現**：demo 程式呼叫 `cos` **兩次**。第二次只花 **遠少於 6us**——因為已經 page in 了，**沒有 page fault**。

**這就是 magic-trace 的價值**：
1. 看到 「**6us 太慢**」 → 提出假設「**有 page fault**」
2. 用 kernel trace 驗證 → **是 page fault handler**
3. 看到第二次呼叫快很多 → **驗證假設**

**這個工作流：觀察 → 假設 → 驗證**，magic-trace 是**假設生成神器**。

---

## 進階使用：Trigger 觸發

> **原文**：*You can also trigger snapshots when the application calls a function. To do so, pass magic-trace the -trigger flag.*

**繁中**：

3 種 trigger：

```bash
# 1. 互動式 fuzzy finder 選 symbol
magic-trace attach -pid $(pidof demo) -trigger '?'

# 2. 指定 fully-mangled symbol
magic-trace attach -pid $(pidof demo) -trigger _ZN3foo3barEv

# 3. 預設的 stop indicator
magic-trace attach -pid $(pidof demo) -trigger .
# 預設 symbol 是 magic_trace_stop_indicator
```

### Stop indicator 神奇用法

> **原文**：*Stop indicators are powerful. Here are some ideas for where you might want to place one:*
>
> *- If you're using an asynchronous runtime, any time a scheduler cycle takes too long.*
> *- In a server, when a request takes a surprisingly long time.*
> *- After the garbage collector runs, to see what it's doing and what it interrupted.*
> *- After a compiler pass has completed.*

**繁中**：

把 stop indicator 函數**留在 production code 裡**，**它不需要做事**，只要存在：

```c
// 在你的服務裡
__attribute__((noinline))
void magic_trace_stop_indicator() {
    // 故意空的，沒事做
    // 但 magic-trace 看得到它被呼叫
}

void handle_request(Request* req) {
    long start = now_us();
    process(req);
    long elapsed = now_us() - start;
    if (elapsed > 100000) {  // > 100ms 算超慢
        magic_trace_stop_indicator();  // ← 觸發 snapshot
    }
}
```

**結果**：
- 平時：什麼都不發生
- magic-trace attach 時：**只有慢請求觸發 snapshot**
- 你拿到的 trace **全部是慢請求 case**

**生產 debug 神器**。

> **原文補充**：*You may leave the stop indicator in production code. It doesn't need to do anything in particular, magic-trace just needs the name. It is just an empty, but not inlined, function. It will cost ~10us to call, but only when magic-trace actually uses it to take a snapshot.*

**註**：stop indicator **沒被 attach 時 cost 是 0**（編譯器當作普通空函數）。**被 attach 時 ~10us 一次**——這是 Intel PT 啟動 snapshot 的硬體成本。

---

## Testimonials（README 提供，附中文解讀）

> *"Magic-trace is one of the simplest command-line debugging tools I have ever used."* — Francis Ricci, Jane Street

「**Magic-trace 是我用過最簡單的命令列除錯工具之一**」——Francis Ricci, Jane Street

> *"Magic-trace is not just for performance. The tool gives insight directly into what happens in your program, when, and why. Consider using it for all your introspective goals!"* — Andrew Hunter, Jane Street

「**Magic-trace 不只是 performance 工具。它直接告訴你程式做了什麼、何時、為何。考慮把它用在所有的內省目的**」——Andrew Hunter, Jane Street

> *"I use perf a ton, and I think that both perf and magic-trace give perspectives that the other doesn't. The benefit I got from magic-trace was entirely based on the fact that it works in slices at any zoom level, so I was able to see all the function calls that a 70ns function was performing, which was invisible in perf."* — Doug Patti, Jane Street

「**我用 perf 用得很多，我覺得 perf 跟 magic-trace 各自有對方看不到的視角。我從 magic-trace 拿到的價值完全在於它能在任何 zoom level 切片，所以我能看到 70ns 函數內部的所有 call，這在 perf 是看不到的**」——Doug Patti, Jane Street

**關鍵 insight**：「**70ns 函數內部**」——這個 scale perf 完全看不到，magic-trace 看得到。

---

## Privacy（README 確認）

> **原文**：*magic-trace does not send your code or derivatives of your code (including traces) anywhere.*
>
> *magic-trace.org is a lightly modified fork of Perfetto, and runs entirely in your browser. As far as we can tell, it does not send your trace anywhere. If you're worried about that changing one day, set up your own local copy of the Perfetto UI and use that instead.*

**繁中**：
- magic-trace CLI **不傳任何東西**
- magic-trace.org viewer **全在 browser 跑**，不上傳
- 怕未來變了，可以**自架 Perfetto UI** 本地用

**對機構 / 商業 production debug 很重要**：你可以放心把 production trace 用這個 viewer 看，沒 IP 外洩風險。

---

## 致謝（README）

> *Tristan Hume is the original author of magic-trace. He wrote it while working at Jane Street, who currently maintains it.*

「**原作者是 Tristan Hume，在 Jane Street 工作時寫的，目前由 Jane Street 維護**」

[Tristan Hume](https://thume.ca/) 是知名性能工程師，他的 [博客](https://thume.ca/) 有大量 systems performance 文章值得讀。

> *Intel PT is the foundational technology upon which magic-trace rests.*

「**Intel PT 是 magic-trace 的基礎技術**」

> *magic-trace would not be possible without perf's extensive support for Intel PT.*

「**沒有 perf 對 Intel PT 的支援，magic-trace 不可能存在**」

`perf` 是 Linux 內建的 profiler。magic-trace 在底層**用 `perf` 跑 Intel PT**，再自己包 UX。

> *magic-trace.org is a fork of Perfetto, with minor modifications.*

「**magic-trace.org 是 Perfetto 的 fork**」

[Perfetto](https://perfetto.dev/) 是 Google 開發的 trace viewer。magic-trace 改了一點 UX，再 host 自己的版本。

---

## 真實 production 應用場景（推測）

Jane Street 內部怎麼用 magic-trace？（從 testimonials + public talks 推測）

### 場景 1：交易系統 tail latency
```c
// 在 order placement 處理函數加 stop indicator
void place_order(Order* order) {
    long start = rdtsc();
    do_place(order);
    long elapsed = rdtsc() - start;
    if (elapsed > 100us) {
        magic_trace_stop_indicator();  // tail latency！
    }
}
```

### 場景 2：GC pause 分析
```ocaml
(* OCaml 程式，在 GC 結束時觸發 *)
let after_gc () =
  magic_trace_stop_indicator ()  (* GC 剛跑完，看它打斷了什麼 *)
```

### 場景 3：Crash 前 history
```c
// signal handler 裡呼叫
void on_sigsegv(int sig) {
    magic_trace_stop_indicator();  // snapshot 過去 10ms
    // ...
}
```

---

## 對你的具體建議

### 你能用的場景
- 寫 Rust / C / C++ 高性能服務的 latency optimization
- 寫 Python C extension 想看「**Python 跟 C 的邊界發生什麼**」
- Linux server tail latency 偵測
- Crash forensics（特別是 production crash）

### 你不能用的場景
- Mac M1/M2 dev（要找 Linux + Intel 機器）
- Pure interpreted Python（看不到內部 Python 操作細節，因為 Python 用 syscalls 多）
- iOS / Android dev

### 學習路徑

```
Day 1: 跑 demo.c 範例（README 5 步驟）
Day 2: 跑你自己的 C/Rust 程式
Day 3: 加 stop indicator 觸發 slow path
Week 1: 學 magic-trace.org viewer 進階操作
Week 2: 看 [Tristan Hume 博客](https://thume.ca/) 寫的 magic-trace 進階文章
Month 1: 用在 production debug（在批准的環境）
```

---

## 本章小結

| 觀念 | 為何重要 |
|---|---|
| Intel PT 是硬體級指令追蹤 | 比 sampling profiler 細百萬倍 |
| ~40ns / ~10ms ring buffer | 適合「**某次慢的 root cause**」 |
| 0 應用改動 | attach running process 即可 |
| Stop indicator pattern | production debug 最佳實踐 |
| Privacy 保證 | 機構 / 商業 production 可用 |
| 限制：Linux + Intel + 多數 VM 不行 | dev machine 配備限制 |

---

## 接下來

➡️ [Ch 03: gs-quant 深解](03-gs-quant-deep.md) — 高盛交易員每天用的衍生品定價庫
