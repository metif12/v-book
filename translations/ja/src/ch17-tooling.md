# 第17章：ツール

`v`コマンドは単なるコンパイラではなく、ツールチェーンです。この章は実際に手が伸びるコマンド、それぞれが何をするか、そして何を表示するかを扱います。


## この章の内容

- [日常コマンド](ch17-01-everyday-commands.md)
- [デバッグとスクリプト](ch17-02-debugging-and-scripts.md)
- [式をダンプする](ch17-03-dumping-an-expression.md)
- [GPU シェーダ](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## パッケージとツール

モジュールは[VPM](https://vpm.url4e.com)から`~/.vmodules`へインストールされます：

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

プロジェクトのために解決された依存関係は`v.mod.lock`に記録され、`v install --locked`はそれと違う解決を拒否します。

`v link`はカレントプロジェクトを`~/.vmodules`へシンボリックリンクし、モジュールを開発しながら同時に使う方法になります。`v unlink`はそれを取り消します。

`v tool NAME`はツールモジュールを名前でビルドして実行します。インポートが解決するのと同じ方法で - 覚えておくパスはありません：

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `v fmt`を実行してファイルが変わると期待 | フォーマット済みのソースが表示されるだけ | `v fmt -w`を使う |
| `v fmt -c`を唯一のCIゲートにする | `-verify`より速いが精度が低い | CIでは`-verify`を使う |
| `-run-only`のタイプミス | 何も一致せず、Vは0テストで成功を報告する | パターンと合計を確認する |
| `v -check`がCのエラーを捕まえると思う | パースとチェックはVのコードだけ | 本当のビルドも行う |
| CIパイプラインでの`v up` | ビルドの下でコンパイラが変わる | バージョンを固定する |
| バグレポートで`v doctor`を任意とみなす | vlib/コンパイラの不一致の警告を運ぶ | そのまま貼る |
| スクリプトで`v watch`を実行 | 動き続け、変更のたびに再実行する | ターミナルで実行する |
| カバレッジのディレクトリを再利用 | カウンタが追記され、レポートが古くなる | 実行の間に削除する |
| スクリプトで色付きの診断をパースする | ANSIエスケープがテキストを汚す | `-nocolor`、構造が欲しいなら`-json-errors` |
| `v mcp install`にトークンが必要だと思う | エントリはコンパイラを名指すだけで、それ以外は何もない | 設定するものは何もない |

## リファレンス

| コマンド | 何に答えるか |
|---|---|
| `v fmt` | ソースはフォーマットされているか？（`-w`、`-diff`、`-l`、`-verify`、`-c`） |
| `v vet` | 何か疑わしく見えるか？（`-W`、`-F`、`-I`、`-r`、`-p`） |
| `v test` | テストは通るか？（`-run-only`、`-stats`、`VTEST_ONLY`） |
| `v doc` | このモジュールは何をドキュメント化しているか？（`-all`、`-f`、`-o`、`-os cross`） |
| `v ast` | このファイルの形は？（`-p`でJSONを標準出力へ） |
| `v where` | このシンボルはどこで宣言されているか？（`-mod`、`-dir`、`-vis`） |
| `v mod why` | 何がこのモジュールをインポートしているか？ |
| `v reduce` | まだ失敗する最小のソースは？ |
| `v cover` | テスト実行は何を実行したか？（`-H`、`--uncovered`、`--lcov`） |
| `v missdoc` | どの公開関数にdocコメントがないか？（`-p`、`--verify`） |
| `v check-md` | このMarkdownのVのブロックはコンパイルできるか？ |
| `v bump` | `v.mod`のバージョンを進める（`--patch`、`--minor`、`--major`） |
| `v bin2v` | これらのファイルをVの定数として埋め込む |
| `v time`、`v repeat`、`v retry` | どれくらいかかるか、不安定か？ |
| `v mcp` | コーディングエージェントはどうこのコンパイラと話すか？（`serve`、`tools`、`install`） |
| `v skills` | このコンパイラはどのエージェントスキルを同梱しているか？（`list`、`add`、`update`、`remove`、`path`） |
| `v -check` | Vのコードはまだコンパイルできるか？ |
| `v -json-errors`、`v -agent-errors` | ツールは診断をJSONとして読めるか？（エージェント形式はJSON形式を含意する） |
| `v -color`、`v -nocolor` | 診断はANSIの色を保つべきか？ |
| `v -profile` | プログラムはどこで時間を使うか？ |
| `v doctor`、`v env` | このインストールは何をしているか？ |
| `v up`、`v clean` | コンパイラを更新し、ビルドの残骸を除く |
| `v install`、`v list`、`v outdated`、`v update`、`v upgrade`、`v remove` | パッケージ管理 |
| `v link`、`v unlink` | ローカルのチェックアウトをインストール済みモジュールとして使う |
| `v tool` | ツールモジュールを名前で実行する |

## 演習

1. プロジェクトで`v fmt -l .`を実行し、挙がったファイルを1つ`-w`でフォーマットし、リストから消えることを確認してください。
2. `test_`関数を2つ加え、1つを失敗させ、`-run-only`でもう1つだけを実行してください。
3. 小さなプログラムを`-profile profile.txt`でコンパイルし、レポートを排他時間でソートして最も遅い関数を名指してください。

## 次へ

[第18章：クロスコンパイルとデプロイ](ch18-cross-compilation-and-deployment.md)
