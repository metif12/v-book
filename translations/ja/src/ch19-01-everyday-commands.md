# Everyday Commands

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

## v doc

docコメントからモジュールのドキュメントを生成します。モジュールは指し示すのではなく名指します：

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs`はすべての標準ライブラリのモジュールのドキュメントを一度にレンダリングします。`-all`は非公開の宣言を含め、`-os cross`はすべてのプラットフォームのシンボルをドキュメント化し、`-check-examples`はdocコメントの例を実行せずにコンパイルします。
