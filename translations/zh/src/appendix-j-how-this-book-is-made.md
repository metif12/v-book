# 附录 J：本书是如何制作的

本附录写给想了解本书背后故事的读者——你正在阅读的这些页面是如何构建、测试和翻译的。学习 V 并不需要它。

## 源码

本书是 Markdown，保存在一个仓库中：[`metif12/v-book`](https://github.com/metif12/v-book)：

| 目录 | 里面有什么 |
|---|---|
| `src/` | 英文书稿：每页一个 Markdown 文件，外加 `SUMMARY.md` |
| `listings/` | 按章组织的较长 V 示例 |
| `translations/<code>/src/` | 每种语言一份镜像目录树 |
| `site/` | 用 V 编写的网站生成器 |
| `static/` | CSS、JavaScript、字体、图标和离线外壳 |
| `tools/` | 代码测试器和结构校验器 |

`SUMMARY.md` 既是目录*也是*构建输入：没有列在其中的页面不会被发布。每种译文都有自己的 `SUMMARY.md`，所以一种语言可以一页一页地落后于英文。

## 网站构建器

网站由 V 本身生成——`site/` 是一个使用 `veb` Web 框架的 V 程序，工具链中没有 mdBook、Rust 或 Node。它把 Markdown 渲染为 HTML，构建左侧边栏和浏览器内搜索索引，写出站点地图、404 页面和 Web 应用清单，并把 `static/` 复制到输出目录。英文发布在根目录，每种译文发布在各自的语言目录下。

生成器需要 **V 0.5.3+**，因为它使用了当前的 `$tmpl('file.html', data)` API 和 veb 的静态压缩。用以下命令构建整本书：

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

网站通过 `.github/workflows/` 中的工作流部署到 GitHub Pages：[metif12.github.io/v-book](https://metif12.github.io/v-book/)。

## 经过测试的代码

本书中的每个 `v` 代码块都是一个程序，CI 也这样对待它：

- `tools/code_check.vsh` 提取每个代码块，写入各自的临时 `main.v`，并用 `v run` 运行。有代码块失败，构建就失败。
- `v no_run` 代码块用 `v -check` 编译，但不执行。
- `v ignore` 代码块会被跳过。
- 当代码块后面跟着 `output` 围栏时，打印的文本必须与它完全一致。`tools/show_outputs.v` 负责写入这些围栏：只有当代码块两次打印相同内容时才保留输出，因此时间、映射顺序和地址永远不会出现在书中。
- `tools/validate.vsh` 检查结构：每个 SUMMARY 链接都存在，每个页面都可到达，并且每种译文都有与英文相同的页面。

GitHub Actions 工作流会运行代码测试器，用 `v -check site` 检查网站构建器，构建网站并运行校验器。

## 翻译

英文源稿是权威版本；`translations/<code>/src/` 为每种语言镜像它，散文被翻译，而每个代码块都与英文完全一致——测试器在每种语言中运行相同的程序。`ar`、`fa` 和 `ur` 目录树是从右到左的文字，网站外壳通过 `dir` 和 `book.css` 中的 RTL 规则来处理。

关于如何贡献译文，请参见 [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md)。

## 贡献

欢迎在 [`metif12/v-book`](https://github.com/metif12/v-book) 提交 issue、更正和 pull request。如果你发现示例中有错误，编译器是最终权威——运行该示例并对照。
