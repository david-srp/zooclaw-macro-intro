# 企业 Agent 宏观 Deck

中欧 CEIBS CEO 专场主题演讲《AGI 已经到来 — AI 行业方向与企业应用前瞻》的可发布版本。
主讲：胡宁 · ZooClaw.AI。23 页静态键控幻灯片（左右方向键 / 点击翻页）。

## 源文件

`~/Library/Mobile Documents/com~apple~CloudDocs/icloud下载/AGI 已经到来 · CEIBS（白底·离线版）.html`（21 MB）

## 为什么原文件 21 MB

原文件是一个"离线自包含"导出版：所有素材被 base64 编码塞进一个 JSON manifest
（`<script type="__bundler/manifest">`，单行 21.5 MB），运行时由一段 loader 脚本解码成
blob URL 再渲染。体积分布：

| 素材 | 解码后大小 | 占比 |
|---|---|---|
| 1 个 MP4 视频（结尾 "One More Thing" 彩蛋） | ~15 MB | **~95%** |
| 4 张 PNG（2 个校友会 logo + 中欧校徽 + 背景图） | ~0.19 MB | ~1% |
| 14 个 IBM Plex Mono woff2 字体子集 | ~0.12 MB | ~1% |
| 实际幻灯片标记（纯 HTML/CSS，无 React） | ~0.056 MB | <1% |

> 一句话：体积几乎全部来自那一个内联的 15 MB 彩蛋视频（base64 还额外 +33% 开销）。

## 重构方式

- 剥离整套 bundler 机制（loader 脚本 + manifest + ext_resources + template 包装），
  直接用解码后的真实 HTML 作为 `index.html`。
- 视频 → 引用已上传的 R2 链接 `https://assets.yesy.site/f/videos/2026/06/qmi8muf3.mp4`
  （`<video preload="metadata">`，不播放不下载 15 MB）。
- 14 个字体 + 4 张图片 → 内联为 `data:` URI（~0.3 MB，保持单文件、像素级还原）。
- 幻灯片自带的导航脚本是独立的，不依赖任何 bundler 运行时。

**结果：21 MB → 460 KB（缩小 98%），单文件 HTML，适合发布到 page.yesy.site。**

## 已发布

**线上地址：** https://page.yesy.site/pages/AGIEnterpriseAgentMacroCEIBSobuDnGFV
（page.yesy.site key：`AGIEnterpriseAgentMacroCEIBSobuDnGFV`，更新时用
`cf-page.sh update <key> index.html "标题"` 保持同一 URL）

最终 `index.html` 仅 **47 KB**（无任何 base64），字体走 Google Fonts CDN
（IBM Plex Mono + Instrument Serif），图片/视频走 R2：

| 素材 | R2 URL |
|---|---|
| 彩蛋视频（用户预先上传） | https://assets.yesy.site/f/videos/2026/06/qmi8muf3.mp4 |
| 背景图 bg | https://assets.yesy.site/f/images/2026/06/bl39lusp.png |
| logo·中欧校友数字生态协会 | https://assets.yesy.site/f/images/2026/06/grjtlaro.png |
| logo·上海徐汇普陀分会 | https://assets.yesy.site/f/images/2026/06/8d7s12zq.png |
| 中欧校徽 schoolmark | https://assets.yesy.site/f/images/2026/06/4nceota8.png |

> CJK 标题字体（Noto Serif SC / Songti SC）沿用原文件的系统字体回退，未额外内嵌。

## 文件

- `index.html` — 最终可发布的单文件 deck（47 KB，已上线）
- `_assets/` — 从原文件解码出的 4 张 PNG（已上传 R2，留作备份）
- `_analysis/` — 解析时的中间产物（skeleton.html / template.html），可删

## 构建复现

源文件第 170 行是 manifest（UUID→{mime,compressed,data}），第 178 行是 template
（JSON 字符串字面量）。重构脚本：`json.loads` 两段 → 用 R2 URL 替换视频 UUID、用
`data:{mime};base64,{data}` 替换其余 UUID → 写出 `index.html`。
