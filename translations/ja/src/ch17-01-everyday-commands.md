# 日常コマンド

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

## v vet

疑わしいコードの構文を報告します。正しさと形についてで、コンパイルについては関係しないので、`v test`の前に実行します：

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

スペースによるインデントのようなスタイルのずれも指摘するので、まだ`v fmt`を通していないファイルへの安価な第二の目になります。

## v test

ディレクトリやファイルの`_test.v`ファイルを実行します：

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_`関数は自動的に呼ばれ、その中の`assert`が失敗を場所とともに記録します。

### 特定のテストを実行する

`-run-only`はglobパターンを取り、一致する`test_`関数だけが走ります。一致する関数のないファイルはスキップされます：

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

globは`*`と`?`をサポートします - 正規表現ではありません。パターンのタイプミスは何にも一致せず、それでもVは成功を報告するので、合計を確認してください。

### その他のテストオプション

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### 追いつく：v upとv clean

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

ビルドはデフォルトでモジュールごとにキャッシュされます：変わっていないモジュールはパース済みの宣言とネイティブオブジェクトを再利用し、プロジェクトの2回目のビルドがずっと速いのはこのためです。`-nocache`は1回のビルドでそれを無効にし、キャッシュが古いと疑うときは`v wipe-cache`がキャッシュを削除します。（古い`-usecache`フラグはなくなりました：キャッシュは単にオンのままです。）

## v doc

docコメントからモジュールのドキュメントを生成します。モジュールは指し示すのではなく名指します：

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs`はすべての標準ライブラリのモジュールのドキュメントを一度にレンダリングします。`-all`は非公開の宣言を含め、`-os cross`はすべてのプラットフォームのシンボルをドキュメント化し、`-check-examples`はdocコメントの例を実行せずにコンパイルします。
## コンパイラを通してコードを読む

3つのコマンドは、すべてのファイルを読まずにコードベースについての問いに答えます：

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`-p`なしの`v ast`は表示する代わりに`site/main.json`へ書きます。`v where`は種類（`fn`、`struct`、`method`、`enum`、`const`、...）と名前を取り、`-mod main`でプロジェクトに限定しない限りvlibも検索します。`v mod why`はプロジェクトから問い合わせたモジュールまで、1行に1モジュールを表示します。何もインポートしていないモジュールにはそう言い、それが対処する価値のあるケースです。

## プロジェクトの衛生

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify`はドキュメントが欠けているとき非ゼロで終了し、それがCIの形です。`v check-md`はmarkdownファイルの中のVの例をコンパイルし - この本自身の`tools/code_check.vsh`と同じ発想 - 壊れているかフォーマットされていないブロックを報告します。`v bump`は`v.mod`（または名指したファイル）の最初のバージョンらしい行を見つけてインクリメントします。

## ファイルを埋め込む

`v bin2v`は任意のファイルをVの定数に変えるので、プログラムは画像やフォントをディスクから読む代わりに持ち運べます：

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

生成されたファイルは`logo_png`と`logo_png_len`を保持します（非公開の定数なので、それを使うモジュールへ生成してください）。`-w`なしではソースが標準出力へ行きます。1つのファイルなら`$embed_file('logo.png')`がコンパイル時に同じことをします。

## ビルドをチェックする

`-check`はビルドのフラグです：バイナリを生成せずにすべての関数をスキャン、パース、チェックします。

```bash
v -check .          # the whole project
v -check main.v     # one file
```

「これはまだコンパイルできるか」への素早い答えで、エディタが保存時に実行するものです。Cのコンパイルやリンクの間にしか現れないエラーは捕まえません - それには本当のビルドが必要です。

## クロスコンパイル

Vは1つのマシンから他のOSやアーキテクチャ向けのコードをコンパイルできます：

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[クロスコンパイルとデプロイ](ch18-cross-compilation-and-deployment.md)は本番ビルドとリリースのパイプラインを扱います。

