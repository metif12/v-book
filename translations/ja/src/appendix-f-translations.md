# 付録F：翻訳

この本は16の言語で利用可能です。英語のソースが正規で、他のすべての言語は`src/`を写したMarkdownのツリーで、同じ目次からビルドされます。

| コード | 言語 | 方向 | 状態 |
|------|----------|-----------|-------|
| en | English | LTR | 正規 |
| de | Deutsch | LTR | 英語版より遅れている |
| es | Español | LTR | 英語版より遅れている |
| fr | Français | LTR | 英語版より遅れている |
| zh | 简体中文 | LTR | 英語版より遅れている |
| ru | Русский | LTR | 英語版より遅れている |
| ja | 日本語 | LTR | 英語版より遅れている |
| ko | 한국어 | LTR | 英語版より遅れている |
| pt | Português | LTR | 英語版より遅れている |
| it | Italiano | LTR | 英語版より遅れている |
| ar | العربية | RTL | 英語版より遅れている |
| fa | فارسی | RTL | 英語版より遅れている |
| hi | हिन्दी | LTR | 英語版より遅れている |
| bn | বাংলা | LTR | 英語版より遅れている |
| ur | اردو | RTL | 英語版より遅れている |
| id | Bahasa Indonesia | LTR | 英語版より遅れている |
| tr | Türkçe | LTR | 英語版より遅れている |

右から左へ書く3つの言語は、サイトのシェルを変えるときに注意すべきものです：`book.css`がRTLのルールを持ち、ページの`dir`属性がサイドバー、ページャ、本文の段を切り替えます。

## 「遅れている」の意味

すべてのロケールにはすべてのページがありますが、それらは以前の版から翻訳されました。現在の英語にはおよそ430のVコードブロックがあり、各翻訳には約166あります。古い版を説明する翻訳も有用ですが、その文章は隣に示されたコードと矛盾することがあります。

更新を安全にする2つのルール：

- **決してコードを翻訳しない。** Vのブロックは英語からそのままコピーします。フェンス（`v`、`v ignore`、`v no_run`）と、その下の`output`フェンスも含めて。
- **周りの文章だけを翻訳する。** 見出し、段落、表、リンクのテキスト - コードが意味そのものを運びます。

## 1つの言語をビルドする

各言語は同じ形のディレクトリです：

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md`がビルドを駆動します：そこにないページはその言語のサイトにありません。`tools/validate.vsh`は、すべての翻訳が英語のソースが列挙するすべてのページを列挙しているかを確認し、そうでないものを報告します。

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## ページを更新する

1. 英語のページと既存の翻訳を並べて読む。
2. すべてのコードフェンスを英語からそのままコピーする。`output`フェンスも含めて。
3. それらの周りの文章を翻訳する。
4. `v run tools/code_check.vsh translations/<code>/src`を実行して、コードと表示される出力がまだ一致することを確かめる。
5. `v run site`でビルドし、自分の言語でページを読む。

## 貢献

ワークフローと新しいロケールの追加方法は[translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md)を参照してください。
