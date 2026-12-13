# enum

enumは決まった名前付きの値の集合を持つ型です。定数の集まりをコンパイラがチェックできる型に変えるので、`Color`を受け取る関数に曜日を渡すことはできません。各バリアントは内部に整数の値を持つので、enumは安価で、ハッシュ可能で、変換も容易です。

## enumの宣言

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

`match`の分岐の中では、`.up`は`Direction.up`を意味します - 型はマッチ対象の値からすでに分かっているからです。省略形は、対象の型が分かっている代入（`steps = .left`）でも動きます。

## 値と変換

デフォルトでは最初のバリアントが`0`で、その次が1つずつ増えるので、enumは`int`に変換できます：

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

明示的な値の後は、そこから番号が続きます：

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b`は`0`（`-1`の次）、`d`は`11`（`10`の次）です。

`E.from(n)`は逆方向で、すべての整数がバリアントとは限らないのでresultを返します：

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

範囲外の数では`from`は`invalid value`で失敗します。

## `str()`とカスタム名

`str()`はバリアントの識別子を文字列で返し、`println`はそれを使います：

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

自分で`str()`メソッドを定義するとそのデフォルトが置き換わります：

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## 基底の整数型

デフォルトの基底型は`int`です。`as`でより狭いものを選ぶと、値のサイズが小さくなります：

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## フラグenum

`@[flag]`はバリアントをビットフラグ - 値`1`、`2`、`4`、... - にするので、`|`で組み合わせ、`&`や`.has()`でテストできます：

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

フラグは1つの整数として運ばれるオプション集合に最適です。

## マップのキーとしてのenum

enumはハッシュ可能なので、マップのキーとしてよく働きます - 状態の表や、オプションごとのラベル：

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## さらに深く

### 値は一意でなければならない

同じ値を持つ2つのバリアントはコンパイルエラーです：

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

重複が意図的なとき - たとえば同じ状態のエイリアス - コンパイラは`@[_allow_multiple_values]`を提案しますが、控えめに使ってください。`str()`と`from()`は重複の1つしか名指せないからです。

### 定義されているのは等価だけ

`==`と`!=`はenumに働きますが、順序はありません：

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

比較や算術が必要なときは`int()`で変換してください。

### 整数からenumへのキャストは安全ではない

`E.from(n)`はチェックされますが、生のキャストはチェックされず、Vはその旨を書くことを要求します：

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### enumへのmatchは網羅性がチェックされない

sum型へのmatchと違い、enumへのmatchはすべてのバリアントをカバーしなくてもかまいません。値がどの分岐にも当たらなければ結果は未定義です - しばしばゼロ値、ときにはもっと悪いものです。常にすべてのバリアントをカバーするか、`else`を加えてください。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| 同じ値を持つ2つのバリアント | `` enum value `1` already exists `` | それぞれに一意の値を与えるか、`@[_allow_multiple_values]`で許可する |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | `int(a) < int(b)`で比較する |
| `unsafe`なしの`Color(2)` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)`を使う |
| enumへの網羅的でない`match` | コンパイルは通るが、合わなかった値が未定義の結果を生む | すべてのバリアントを列挙するか`else`を加える |
| `str()`がカスタムラベルを返すと思う | 上書きしない限り識別子を返す | `fn (e E) str() string`を定義する |

## リファレンス

| 形 | 意味 |
|---|---|
| `enum E { a b c }` | 値`0`、`1`、`2`のバリアント |
| `enum E { a = 10 b }` | 明示的な値と続きの値 |
| `enum E as u8` | より狭い基底の整数型 |
| `@[flag] enum E` | ビットフラグ：`1`、`2`、`4`、... |
| `E.a` / `.a` | 修飾された／省略形のバリアント |
| `int(e)` | 基底の整数 |
| `e.str()` | バリアント名、またはあなたの上書き |
| `E.from(n)` | 整数からの`!E` |
| `unsafe { E(n) }` | 整数からの未チェックのキャスト |

## 演習

1. 信号機を、赤・緑・黄を巡回する`next()`メソッド付きのenumとしてモデル化してください。
2. 曜日のenumを書き、`is_weekend() bool`メソッドを付けてください。
3. 権限（`read`、`write`、`exec`）の`@[flag]` enumを作り、2つを組み合わせてそれぞれを`has()`でテストしてください。

## 次へ

[sum型](ch06-02-sum-types.md)
