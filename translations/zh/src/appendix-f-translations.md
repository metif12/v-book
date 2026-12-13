# 附录 F：翻译

本书提供 16 种语言版本。英文源是权威版本：其他每种语言都是镜像 `src/` 的
Markdown 目录树，并由同一份目录构建。

| 代码 | 语言 | 方向 | 状态 |
|------|----------|-----------|-------|
| en | English | LTR | 权威版本 |
| de | Deutsch | LTR | 落后于英文版 |
| es | Español | LTR | 落后于英文版 |
| fr | Français | LTR | 落后于英文版 |
| zh | 简体中文 | LTR | 落后于英文版 |
| ru | Русский | LTR | 落后于英文版 |
| ja | 日本語 | LTR | 落后于英文版 |
| ko | 한국어 | LTR | 落后于英文版 |
| pt | Português | LTR | 落后于英文版 |
| it | Italiano | LTR | 落后于英文版 |
| ar | العربية | RTL | 落后于英文版 |
| fa | فارسی | RTL | 落后于英文版 |
| hi | हिन्दी | LTR | 落后于英文版 |
| bn | বাংলা | LTR | 落后于英文版 |
| ur | اردو | RTL | 落后于英文版 |
| id | Bahasa Indonesia | LTR | 落后于英文版 |
| tr | Türkçe | LTR | 落后于英文版 |

修改站点外壳时，要注意这三种从右到左的语言：`book.css` 携带 RTL 规则，
而页面的 `dir` 属性决定侧边栏、分页器和阅读栏的方向。

## “落后”意味着什么

每个语言都有全部页面，但它们译自较早的版本。当前英文大约有 430 个 V 代码块；
每个翻译大约有 166 个。描述旧版本的翻译仍然有用，
但它的文字可能与旁边的代码不一致。

两条规则让更新保持安全：

- **永远不要翻译代码。** V 代码块从英文原样复制，
  包括围栏（`v`、`v ignore`、`v no_run`）及其下方的任何 `output` 围栏。
- **只翻译周围的文字。** 标题、段落、表格和
  链接文本——代码本身就承载了含义。

## 构建一种语言

每种语言都是相同形状的目录：

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md` 驱动构建：不在其中的页面不会出现在该语言的站点中。
`tools/validate.vsh` 检查每个翻译是否列出了英文源列出的每一页，
并报告没有列出的。

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## 更新一页

1. 并排阅读英文页和现有翻译。
2. 原样复制英文中的每个代码围栏，包括 `output` 围栏。
3. 翻译它们周围的文字。
4. 运行 `v run tools/code_check.vsh translations/<code>/src`，证明代码与其展示的输出仍然一致。
5. 用 `v run site` 构建，并用你的语言阅读该页面。

## 贡献

工作流程以及如何添加新语言，请参见 [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md)。
