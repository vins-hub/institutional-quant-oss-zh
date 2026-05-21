# Self-Validation Record

> 本文件記錄本 repo 內容是否 100% 來自可驗證來源。
> 教訓：之前 Garry Tan repo v1.0 因為靠記憶 / 二手 paraphrase 出現過 fabrication（v2.0 已修正），這個 repo 從 day 1 就走「**先 load 原始，再寫**」流程。

---

## 來源 1：原 tweet

| 項目 | 資訊 |
|---|---|
| URL | https://x.com/WEB3_furture/status/2057359893217071250 |
| 作者 | 梭哈｜超级个体 @WEB3_furture |
| 發文時間 | 3:16 PM · May 21, 2026 |
| Views（驗證當下）| 3,150 |
| 載入方式 | `gstack/browse` headless Chromium |
| 載入時間 | 2026-05-21 |

**載入命令**：
```bash
B=~/.claude/skills/gstack/browse/dist/browse
$B restart
$B goto "https://x.com/WEB3_furture/status/2057359893217071250"
sleep 5
$B text
```

**載入後 URL 確認**：`https://x.com/WEB3_furture/status/2057359893217071250`（不是 about:blank，無 login wall redirect）

**完整文字內容**已保存在 [content/00-original-tweet.md](content/00-original-tweet.md)，包含：
- 標題句：「全球最贵的金融团队都在 GitHub 上开源了什么？」
- 3 個 repo 介紹（每段約 80 字）
- 結尾 takeaway

**不是 paraphrase**：每一段都從瀏覽器渲染後的 DOM text 抓取，逐字保留，僅做繁中標點化。

---

## 來源 2：3 個 GitHub repo 元資料

每個 repo 用 `gh repo view --json` 驗證以下欄位：

### janestreet/magic-trace

| 欄位 | 數值（2026-05-21 驗證）|
|---|---|
| 描述 | magic-trace collects and displays high-resolution traces of what a process is doing |
| Stars | 5,389（tweet 寫 5.4k ✓）|
| Forks | 139 |
| License | MIT |
| 主語言 | OCaml |
| 創建時間 | 2022-01-26 |
| 最近 push | 2026-05-13 |
| Homepage | https://magic-trace.org |

### goldmansachs/gs-quant

| 欄位 | 數值（2026-05-21 驗證）|
|---|---|
| 描述 | Python toolkit for quantitative finance |
| Stars | 10,268（tweet 寫 10.2k ✓）|
| Forks | 1,354 |
| License | Apache 2.0 |
| 主語言 | Jupyter Notebook |
| 創建時間 | 2018-12-14 |
| 最近 push | 2026-05-20 |
| Homepage | https://developer.gs.com/discover/products/gs-quant/ |

### perspective-dev/perspective

| 欄位 | 數值（2026-05-21 驗證）|
|---|---|
| 描述 | A data visualization and analytics component, especially well-suited for large and/or streaming datasets |
| Stars | 10,519（tweet 寫 10.5k ✓）|
| Forks | 1,288 |
| License | Apache 2.0 |
| 主語言 | Rust |
| 創建時間 | 2017-11-02 |
| 最近 push | 2026-05-21 |
| Homepage | http://perspective-dev.github.io/ |

---

## 來源 3：3 個 repo 的 README

每個 repo 的 README 透過 `gh api repos/{owner}/{repo}/readme --jq '.content' | base64 -d` 抓取（不是憑記憶）。

抓取的 README 內容用於以下章節：
- [content/02-magic-trace-deep.md](content/02-magic-trace-deep.md) → janestreet/magic-trace 完整 README 翻譯與註解
- [content/03-gs-quant-deep.md](content/03-gs-quant-deep.md) → goldmansachs/gs-quant 完整 README 翻譯與註解
- [content/04-perspective-deep.md](content/04-perspective-deep.md) → perspective-dev/perspective 完整 README 翻譯與註解

每段引用都加 `> ` 引用標記 + 原英文，繁中翻譯放在下方，**讓讀者隨時 cross-check 原文**。

---

## 來源 4：Perspective 的 J.P. Morgan 歷史

Tweet 寫「**原 J.P. Morgan 項目**」。

**驗證**：
- 當前 GitHub owner 是 `perspective-dev`，不是 `jpmorganchase`
- README 顯示「**The Perspective project is a member of The OpenJS Foundation**」
- 創建時間 2017-11-02（已知 J.P. Morgan 約 2017 開源 Perspective）
- Perspective 最初由 J.P. Morgan 開源 → 轉至 FINOS（Fintech Open Source Foundation）→ 後續轉至 OpenJS Foundation

**處理**：tweet 描述歷史正確，但本 repo 在引用時會註明「**原 J.P. Morgan 開源，現由 OpenJS Foundation 管理**」以反映當前實況。

---

## 沒做哪些主張（誠實邊界）

1. **沒主張 3 個工具是「**最強**」量化開源工具** —— @WEB3_furture 的 tweet 只說「**代表性**」，不是「**最好**」
2. **沒測試過 magic-trace 在 M1/M2 Mac 上的表現** —— README 明確說 Intel only / Linux only
3. **沒接入 gs-quant Marquee API** —— 需要 GS 客戶帳號，本 repo 只翻譯文檔
4. **沒在 production 跑過 perspective** —— 範例只到 demo 級

讀者要「**真上 production**」時，請以原 repo 官方文檔為準。

---

## 過程透明：第一手 vs 第二手

| 來源類型 | 用在哪 | 可信度 |
|---|---|---|
| **第一手** tweet text（browser-loaded）| Ch 00 引用 | 高 |
| **第一手** repo 元資料（`gh api`）| README + Ch 02-04 | 高 |
| **第一手** README content（`gh api`）| Ch 02-04 引用段落 | 高 |
| **第二手** 歷史背景（Perspective JPM 起源）| Ch 04 註解 | 中（標註） |
| **本 repo 詮釋** | 整合分析、學習路徑、跨 repo 對照 | 由作者推論，不冒充原作意圖 |

---

## 跟前一個 Garry Tan repo 的教訓對照

**Garry Tan repo v1.0 犯過的錯**：
1. 「3 executive questions」框架完全是我虛構（不是 Garry 講的）
2. 「24 months who wins」quote 是 Ali Ustun paraphrase，不是 Garry 講的
3. Ratchet 定義方向錯（我寫成「technical debt 累積」，真實是「品質下限只能往上」）

**本 repo 防呆**：
- ✅ 所有 quote 都來自瀏覽器載入的原 tweet
- ✅ 所有 stars/forks 都用 `gh api` 即時查
- ✅ 不引用「我記得 X 講過 Y」
- ✅ 衍生詮釋明確標記為「我的詮釋」而非「Karpathy / Garry / Aleiah / Jason / @WEB3_furture 講的」

---

## 驗證命令彙整

```bash
# 1. Tweet load
B=~/.claude/skills/gstack/browse/dist/browse
$B restart && $B goto "https://x.com/WEB3_furture/status/2057359893217071250"
sleep 5 && $B text

# 2. 3 個 repo 元資料
gh repo view janestreet/magic-trace --json name,description,stargazerCount,forkCount,licenseInfo,primaryLanguage,createdAt,pushedAt
gh repo view goldmansachs/gs-quant --json name,description,stargazerCount,forkCount,licenseInfo,primaryLanguage,createdAt,pushedAt
gh repo view perspective-dev/perspective --json name,description,stargazerCount,forkCount,licenseInfo,primaryLanguage,createdAt,pushedAt

# 3. 3 個 repo 的 README
gh api repos/janestreet/magic-trace/readme --jq '.content' | base64 -d
gh api repos/goldmansachs/gs-quant/readme --jq '.content' | base64 -d
gh api repos/perspective-dev/perspective/readme --jq '.content' | base64 -d
```

每個命令的輸出都保留在 git 提交歷史 / chat log，**讀者可以重跑驗證**。

---

## 更新政策

如 stargazer 數字 / repo owner / license 改變，本 repo 會：
1. 在 SELF-VALIDATION.md 加註「**X 日重驗證，發現 Y 變動**」
2. 在相關章節加 callout
3. 不偷偷改數字假裝原本就對

**透明 > 看起來正確**。

— vinshub · 2026-05-21
