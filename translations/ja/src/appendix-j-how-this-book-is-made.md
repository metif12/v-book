# 付録J：この本の作られ方

この付録は、この本の裏側 - あなたが読んでいるページがどう作られ、テストされ、翻訳されるのか - を知りたい読者のためのものです。Vを学ぶのに必要ではありません。

## ソース

この本はMarkdownで、1つのリポジトリ[`metif12/v-book`](https://github.com/metif12/v-book)に置かれています：

| ディレクトリ | 何があるか |
|---|---|
| `src/` | 英語の本：1ページにつき1つのMarkdownファイル、それに`SUMMARY.md` |
| `listings/` | 章ごとに整理された、より長いVの例 |
| `translations/<code>/src/` | 言語ごとに1つの、写し取られたツリー |
| `site/` | Vで書かれたサイト生成器 |
| `static/` | CSS、JavaScript、フォント、アイコン、オフラインのシェル |
| `tools/` | コードテスターと構造バリデータ |

`SUMMARY.md`は目次*かつ*ビルドの入力です：そこに載っていないページは公開されません。各翻訳は独自の`SUMMARY.md`を持つので、言語は英語にページ単位で遅れることがあります。

## サイトビルダー

サイトはV自身によって生成されます - `site/`は`veb` Webフレームワークを使うVのプログラムで、ツールチェーンにmdBook、Rust、Nodeはありません。MarkdownをHTMLに変換し、左のサイドバーとブラウザ内の検索インデックスを組み立て、サイトマップ、404ページ、Webアプリのマニフェストを書き出し、`static/`を出力へコピーします。英語はルートに公開され、各翻訳はそれぞれの言語ディレクトリの下に公開されます。

生成器は**V 0.5.3+**を必要とします。現在の`$tmpl('file.html', data)` APIとvebの静的圧縮を使うからです。本全体をビルドするには：

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

サイトは`.github/workflows/`のワークフローを通して[metif12.github.io/v-book](https://metif12.github.io/v-book/)のGitHub Pagesへデプロイされます。

## テストされるコード

この本のすべての`v`コードブロックは1つのプログラムで、CIもそう扱います：

- `tools/code_check.vsh`は各ブロックを取り出し、それ専用の一時的な`main.v`に書き、`v run`で実行します。失敗するブロックはビルドを失敗させます。
- `v no_run`ブロックは`v -check`でコンパイルされますが、実行はされません。
- `v ignore`ブロックは飛ばされます。
- `output`フェンスがブロックの後に続くとき、出力されたテキストはそれと正確に一致しなければなりません。`tools/show_outputs.v`がそれらのフェンスを書き、ブロックが2回同じものを出力したときにだけ出力を残すので、時間、マップの順序、アドレスが本に紛れ込むことはありません。
- `tools/validate.vsh`は構造をチェックします：すべてのSUMMARYのリンクが存在し、すべてのページに到達でき、すべての翻訳が英語と同じページを持ちます。

GitHub Actionsのワークフローはコードテスターを実行し、`v -check site`でサイトビルダーをチェックし、サイトをビルドしてバリデータを実行します。

## 翻訳

英語のソースが正規で、`translations/<code>/src/`が言語ごとにそれを写し、文章は翻訳されますが、すべてのコードブロックは英語のままです - テスターはどの言語でも同じプログラムを実行します。`ar`、`fa`、`ur`のツリーは右から左へ書くので、サイトのシェルが`dir`と`book.css`のRTLのルールで扱います。

翻訳への貢献方法は[`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md)を参照してください。

## 貢献

issue、訂正、プルリクエストは[`metif12/v-book`](https://github.com/metif12/v-book)で歓迎します。例に間違いを見つけたら、コンパイラが最終的な権威です - 例を実行して比べてください。
