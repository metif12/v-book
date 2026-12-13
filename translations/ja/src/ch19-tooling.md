# 第19章：ツール

`v`コマンドは単なるコンパイラではなく、ツールチェーンです。この章は実際に手が伸びるコマンド、それぞれが何をするか、そして何を表示するかを扱います。

## 基本

### v fmt

Vのソースコードをフォーマットします。`v fmt`はフォーマット済みのソースを標準出力へ書くので、ファイルを変えるのは`-w`です：

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify`と`-c`はどちらもチェックし、`-c`が2つの中で速く、`-verify`がより正確です。保存時に欲しいのは`-w`です。コードのブロックを書かれたままにしたいときは、`// vfmt off`と`// vfmt on`で囲んでください。

デフォルトでは`v fmt`は削除された`json`モジュールを`json2`へ移行もします。インポートをそのままにしたいときは`-no-migrate-json2`を渡してください。

### v vet

疑わしいコードの構文を報告します。正しさと形についてで、コンパイルについては関係しないので、`v test`の前に実行します：

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

スペースによるインデントのようなスタイルのずれも指摘するので、まだ`v fmt`を通していないファイルへの安価な第二の目になります。

### v test

ディレクトリやファイルの`_test.v`ファイルを実行します：

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_`関数は自動的に呼ばれ、その中の`assert`が失敗を場所とともに記録します。

#### 特定のテストを実行する

`-run-only`はglobパターンを取り、一致する`test_`関数だけが走ります。一致する関数のないファイルはスキップされます：

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

globは`*`と`?`をサポートします - 正規表現ではありません。パターンのタイプミスは何にも一致せず、それでもVは成功を報告するので、合計を確認してください。

#### その他のテストオプション

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

docコメントからモジュールのドキュメントを生成します。モジュールは指し示すのではなく名指します：

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs`はすべての標準ライブラリのモジュールのドキュメントを一度にレンダリングします。`-all`は非公開の宣言を含め、`-os cross`はすべてのプラットフォームのシンボルをドキュメント化し、`-check-examples`はdocコメントの例を実行せずにコンパイルします。

## さらに深く

### コンパイラを通してコードを読む

3つのコマンドは、すべてのファイルを読まずにコードベースについての問いに答えます：

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`-p`なしの`v ast`は表示する代わりに`site/main.json`へ書きます。`v where`は種類（`fn`、`struct`、`method`、`enum`、`const`、...）と名前を取り、`-mod main`でプロジェクトに限定しない限りvlibも検索します。`v mod why`はプロジェクトから問い合わせたモジュールまで、1行に1モジュールを表示します。何もインポートしていないモジュールにはそう言い、それが対処する価値のあるケースです。

### カバレッジ

カバレッジは2段階のプロセスです：`-coverage`でコンパイルし、実行し、カウンタを読みます。

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

実行の間にカバレッジのディレクトリを削除してください：カウンタは追記されるので、古いものはもう存在しないカバレッジを報告します。リフレクションを通してしか到達できない関数をコンパイルさせて数えたいときは、`-no-skip-unused`が時々必要です。

### コンパイラのエラーを小さくする

`v reduce`は失敗するプログラムを、まだエラーを再現する最小のソースへ最小化します：

```bash
v reduce -m 'unknown function' bad.v
```

`-m`がなければCコンパイルのエラーだけを探すので、チェッカのエラーにはそのテキストを渡す必要があります。結果はカレントフォルダの`rpdc_<file>.v`に置かれます。`v bug`と組み合わせるとGitHubに見込み済みのissueが開かれ、レポートは編集中のファイルではなく最小の再現器を運びます。

### プロジェクトの衛生

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify`はドキュメントが欠けているとき非ゼロで終了し、それがCIの形です。`v check-md`はmarkdownファイルの中のVの例をコンパイルし - この本自身の`tools/code_check.vsh`と同じ発想 - 壊れているかフォーマットされていないブロックを報告します。`v bump`は`v.mod`（または名指したファイル）の最初のバージョンらしい行を見つけてインクリメントします。

### ファイルを埋め込む

`v bin2v`は任意のファイルをVの定数に変えるので、プログラムは画像やフォントをディスクから読む代わりに持ち運べます：

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

生成されたファイルは`logo_png`と`logo_png_len`を保持します（非公開の定数なので、それを使うモジュールへ生成してください）。`-w`なしではソースが標準出力へ行きます。1つのファイルなら`$embed_file('logo.png')`がコンパイル時に同じことをします。

### 計測と繰り返し

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

2つのコマンドのどちらが実際に安いか気になったときの答えが`v time`です。`v repeat`はコマンドを数回実行し、平均とばらつきを報告します。`-w`はウォームアップの実行、`-s`はシリーズ、`-m`/`-f`はCIのための回帰の上限です。`v retry`は不安定なネットワーク呼び出しや塞がったポートのためで、`-r`と`-t`が上限を変え、コマンドの前の`--`がコマンド自身のフラグをVのパーサから守ります。

### コーディングエージェントと話す：v mcp

Vはコンパイラ自身をツールとして公開するModel Context Protocolのサーバーを同梱しています：

```bash
v mcp tools                     # what it offers, and exit
v mcp serve                     # serve over stdio
v mcp install opencode          # write the client configuration
```

ツールはコンパイラにしか答えられない問いに答えます：ファイルが何を宣言するか（`v_symbols`）、シンボルがどこで使われるか（`v_references`）、コードが型チェックを通るか（`v_check`）、標準ライブラリの関数のシグネチャ（`v_stdlib_doc`）、さらにフォーマッタ、リネーム、ガード付き編集のツール。`v mcp serve --read-only`は書き込みのツールを一切登録せず、`v mcp install --print`は設定を書かずにエントリを表示します。対応クライアント：opencode、claude-code、cursor、vscode、zed、gemini。

### コンパイラに同梱されたスキル

コンパイラはエージェント向けのスキル - よくあるタスクの短い指示セット - も運びます：

```bash
v skills list              # what is bundled and what is installed
v skills add v-tools       # install one for this project
v skills update            # refresh installed skills
v skills remove v-tools    # uninstall one
```

### ビルドをチェックする

`-check`はビルドのフラグです：バイナリを生成せずにすべての関数をスキャン、パース、チェックします。

```bash
v -check .          # the whole project
v -check main.v     # one file
```

「これはまだコンパイルできるか」への素早い答えで、エディタが保存時に実行するものです。Cのコンパイルやリンクの間にしか現れないエラーは捕まえません - それには本当のビルドが必要です。

### クロスコンパイル

Vは1つのマシンから他のOSやアーキテクチャ向けのコードをコンパイルできます：

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[クロスコンパイルとデプロイ](ch21-cross-compilation-and-deployment.md)は本番ビルドとリリースのパイプラインを扱います。

### プロファイリング

プロファイリングはコマンドではなくビルドのフラグです。`-profile`はプログラムを計測し、終了時にプロファイルを書き、`-prof`は短い綴りです：

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

レポートには5つの列があります：呼び出し回数、合計時間、排他時間、平均時間、関数名。プログラムが実際にどこで時間を使うかを示すのは排他時間の列で、並べ替えるならこれです：

```bash
sort -n -k3 profile.txt | tail
```

便利な相棒：

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

素早い計測にはプログラム内のストップウォッチでしばしば十分です -
[パフォーマンスとベンチマーク](ch22-performance-and-benchmarking.md)にそのパターンがあります。

### 診断：v doctorとv env

`v doctor`はバグレポートが必要とする詳細を表示します：コンパイラのバージョン、gitの状態、環境、見つけたCツールチェーン。`v`実行ファイルに属さない`vlib`や、Vがビルドされたコミットにないチェックアウトも指摘します。

```bash
v doctor
```

`v env`はコンパイラが使う設定を1行に1つ表示し、変数が設定されていないときにVがフォールバックする値も添えます - `VEXE`、`VROOT`、`VOS`、`VARCH`、`VMODULES`、`VTMP`。名前を1つだけ渡すとその値だけが得られ、シェルの置換が欲しがるのはそれです。`-json`はすべてを1つのオブジェクトで与えます：

```bash
v env
v env VMODULES
v env -json
```

### 追いつく：v upとv clean

`v up`はGitHubからVコンパイラを更新し、その後同梱のTinyCCの更新を確認し、何かが変わったときに古いキャッシュを消します：

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

ビルドは実行ファイルをソースの隣に、ソースの名前で残します。`v clean`はちょうどその名前だけを取り除き、それ以外は何もしません：

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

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
| `v skills` | このコンパイラはどのエージェントスキルを同梱しているか？（`list`、`add`、`update`） |
| `v -check` | Vのコードはまだコンパイルできるか？ |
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

[第20章：最終プロジェクト：Webアプリケーション](ch20-final-project.md)
