# モジュールシステム

Vのプログラムはモジュールの集合です。モジュールは1つの名前空間を共有する`.v`ファイルのディレクトリです：そのディレクトリ内のすべての宣言が、どのファイルにあるかに関係なく互いを見ます。インポートがモジュールをつなぎ、モジュール名はドットの前に書くものです。

この設計のおかげで、Vのプロジェクトは成長しても読みやすさを保ちます。コードを責任ごとにフォルダへ分け、各フォルダが1つの名前空間を持ち、ファイルは明示的な`import`を通してしか別のフォルダへ届けません。

## 基本

### プログラムはモジュール

すべての`.v`ファイルはモジュールに属します。エントリポイントは`main`モジュールの`fn main()`で、モジュール宣言のないファイルは`main`の一部です：

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

宣言を明示的に書くことも許され、ファイルが明らかにエントリポイントでないときに役立ちます：

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### モジュールのインポート

`import`は別のモジュールをファイルへ持ち込みます。その後、公開された宣言をモジュール名を通して呼びます：

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

インポートはプロジェクトごとではなくファイルごとです。同じモジュールの別のファイルも`math`を使いたければ、自分で`import`を書く必要があります。

### 自分のモジュール

モジュールはコードの隣にあるただのディレクトリです：

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v`はモジュールを宣言し、外から使ってよいものを`pub`で印します：

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v`は同じモジュールの2つ目のファイルです。名前空間を共有するので、何もインポートせずに`add`と`secret`を呼びます：

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v`はディレクトリをモジュール名でインポートします：

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### プロジェクトの実行

2つの異なるコマンドがあり、その違いは重要です：

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .`がプロジェクトのコマンドです。`main.v`が`util.v`にあるヘルパーを呼ぶなら、`v run .`だけがそれを見ます。`v run main.v`は`unknown function: helper`と報告します。複数ファイルのプログラムを開発している間は`v run .`を使ってください。

### 選択的インポートとエイリアス

完全なインポートだけが形ではありません。波括弧は特定の名前をスコープへ持ち込み、`as`はモジュールの名前を変えます：

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

選択的インポートもモジュールのインポートです - コンパイラは列挙したすべての名前が存在し公開されていることをチェックします。

### サブモジュール

モジュールのディレクトリの中のディレクトリはサブモジュールです。そのモジュール名は自分自身のディレクトリ名で、インポートパスはドットでつなぎます：

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

インポートパスは`shapes.circle`ですが、呼ぶ名前は最後のセグメントです：`shapes.circle.area`ではなく`circle.area`。

### v.mod

`v.mod`はプロジェクトのルートを印し、それを記述します：

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

普通のビルドには不要です - `v run .`はそれなしでフォルダをコンパイルします - が、VPM、`v link`、依存関係の解決がそれを読むので、共有されたりインストールされたりするプロジェクトはすべて持つべきです。`dependencies`のリストは、引数なしの`v install`がインストールするものです。

### モジュールの初期化

モジュールは`fn init()`を宣言できます。モジュールがインポートされるとき、`main`の前に1回実行されます：

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

`init`は小さく保ってください。インポートの副作用として走るので、呼び出し側が期待しないかもしれない仕事を置く場所としては貧弱です。

## さらに深く

- **モジュールごとに1つの名前空間。** ディレクトリ内のすべてのファイルがそれを共有します。
  ファイルの順序は関係なく、`calc.v`の非公開ヘルパーは`extra.v`から呼べます。
- **モジュール名はディレクトリ名と一致しなければならない。** `calc`というディレクトリの
  ファイルが`module maths`と書いていると、`bad module definition: main.v imports
  module "calc" but calc/calc.v is defined as module 'maths'`で失敗します。
- **検索パス**はプロジェクトのフォルダ、`vlib`（標準ライブラリ）、そしてグローバルの
  モジュールフォルダ（VMODULES）です。だから`import math`は標準ライブラリを見つけ、
  `import calc`はあなたのフォルダを見つけます。
- **コンパイル時の位置定数。** `@MOD`は現在のモジュール名、`@FILE`は現在のファイルパスです：

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  ライブラリのモジュールでは`@MOD`はそのモジュール名を表示し、プログラムでは`main`を表示します。
- **ドキュメントは可視性に従う。** `v doc calc`はモジュールの公開API - `pub`の定数、
  関数、型、メソッド - を表示するので、モジュールが実際に何を公開するかを見直す
  素早い方法になります。
- **標準ライブラリの名前を再利用しない。** `math`というローカルのモジュールはCのレベルで
  `vlib/math`と衝突します（`conflicting types for 'math__abs'`）。プロジェクト固有の
  名前を選んでください。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `calc`というディレクトリの`module maths` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | モジュール名をディレクトリ名に等しくする |
| ヘルパーが`util.v`にあるのに`v run main.v` | `unknown function: helper` | `v run .`を使う |
| モジュールをインポートして使わない | 警告：`module 'os' is imported but never used` | インポートを削除するか`import os as _`と書く |
| 標準ライブラリの名前でモジュールを名付ける | ビルド時のCレベルの型衝突 | 一意のモジュール名を選ぶ |
| `import shapes.circle`に対して`shapes.circle.area()`を呼ぶ | `shapes`に対する`unknown function` | `circle.area()`を呼ぶ |
| インポートする関数の`pub`を忘れる | `function ... is private` | 宣言を`pub`で印す |

## リファレンス

| 形 | 意味 |
|---|---|
| `module name` | このファイルのモジュールを宣言（`main`では任意） |
| `import m` | モジュール`m`をインポートし、`m.fn()`で呼ぶ |
| `import m { a, b }` | モジュール`m`をインポートし、`a`と`b`をスコープへ持ち込む |
| `import m as x` | モジュール`m`をインポートし、`x.fn()`で呼ぶ |
| `import parent.child` | サブモジュールをインポートし、`child.fn()`で呼ぶ |
| `pub fn f()` | 関数を他のモジュールへエクスポート |
| `pub const c = 1` | 定数をエクスポート |
| `pub struct S {}` | 型をエクスポート |
| `fn init()` | モジュールがインポートされるときに1回実行 |
| `@MOD` / `@FILE` | 現在のモジュール名／ファイルパス |
| `v run .` | カレントディレクトリのmainモジュールをビルドして実行 |
| `v run file.v` | 1つのファイルをビルドして実行 |
| `v doc m` | モジュール`m`の公開APIを表示 |

## 演習

1. `pub fn hello(name string) string`を持つ`greet`モジュールを作り、`main.v`から
   インポートし、`v run .`でプロジェクトを実行してください。
2. 1つのプログラムを同じモジュールの2つのファイルに分割してください：`main.v`が使う
   非公開ヘルパーを`util.v`に。`v run main.v`が失敗し`v run .`が成功することを確認してください。
3. `shapes/circle`サブモジュールを加え、`shapes.circle`としてインポートしてください。
   呼び出しが`shapes.circle.area(2)`ではなく`circle.area(2)`である理由を説明してください。

## 次へ

[可視性](ch07-02-visibility.md)
