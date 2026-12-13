# プロジェクト構造

Vプロジェクトは1つのディレクトリです。Vはその中の`.v`ファイルをコンパイルし、サブディレクトリからモジュールを見つけ、プロジェクトの名前と依存関係を知る必要があるときにはルートの`v.mod`を読みます。

## 最小のプロジェクト

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main`はこのファイルが実行可能モジュールの一部であることを宣言し、`fn main()`がエントリポイントです。フォルダの中から`v run .`でビルドして実行できます。

## モジュールはディレクトリ

サブディレクトリは1つのモジュールで、`module <name>`はディレクトリ名と一致しなければなりません：

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

V自身の標準ライブラリも同じルールに従います：`vlib/os/`は`module os`です。モジュールの検索パスはプロジェクトのフォルダが最初で、次に`vlib`、その後にグローバルのモジュールフォルダです - だからローカルのモジュールが同名のインストール済みパッケージを隠すのです。

## v.mod

ルートに置くマニフェストです。単一ファイルなら任意で、公開するものやパッケージに依存するものには便利です - [v.mod](ch02-02-vmod.md)を参照してください。

## テストはコードの隣に住む

`_test.v`で終わるファイルは同じモジュールに属し、`v test .`で実行されます：

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## プロジェクトの作成

```bash
v init
```

`v init`はカレントディレクトリにプロジェクトの骨組みを作ります（いくつか質問されます）：Hello Worldの`main.v`、フォルダ名を名前にした`v.mod`、そして`.gitignore`。`v new my_project`は新しいフォルダで同じことをします。AIコーディングエージェント用の`AGENTS.md`も欲しければ`--agents-md`を付けてください。

## 実例：この本

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site`は`site/`のジェネレータを実行します。`site/`も、他の実行可能なプロジェクトと同じく`main.v`を持つフォルダです。

## さらに深く

- `v run <dir>`はディレクトリの`main.v`を実行します - カレントなら`v run .`。
- 同じディレクトリのファイルだけがモジュールを共有します。インポートはディレクトリをまたぎます。
- プラットフォーム固有のコードは`*_windows.v`、`*_linux.v`ファイルに置きます - Vが自動的に適切なものを選びます。
- `.vsh`拡張子のスクリプトは実行可能なツールで、プロジェクトのモジュールではありません - `tools/code_check.vsh`はそうやって動いています。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `bar`という名前のディレクトリに`module foo` | インポートが何にも解決されない | ディレクトリかモジュールの名前を変える |
| 1つのモジュールに2つの`main`関数 | コンパイルエラー | プログラムごとにエントリポイントは1つ |
| サブディレクトリの中で`v run`を実行 | そのフォルダだけをビルドし、エントリポイントがなければ失敗する | プロジェクトのルートから実行する |

## 演習

1. `v init`でプロジェクトを作り、`greet/`モジュールを追加して`main.v`からインポートしてください。
2. ルートから`v run .`を実行し、次に`greet/`の中で実行して比較してください。
3. `v test .`はどこでテストを探しますか？

## 次へ

[v.mod](ch02-02-vmod.md)
