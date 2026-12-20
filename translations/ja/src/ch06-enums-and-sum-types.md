# 第6章：enumとsum型

「決まった集合のうちの1つ」を表す2つの型です。enumは決まった名前付き定数のうちの1つ - 色、状態、方向。sum型は決まった*型*の集合のうちの1つ - 円か矩形のどちらかである図形、intかstringのどちらかである値。どちらもチェックされる型で、どちらもVのパターンマッチ構文である`match`と自然に組み合わさります。

## enum

enumは一連のバリアントを宣言します。各バリアントには整数の値があり、コンパイラはenum型の値がそのどれかであることをチェックします：

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

`match`の分岐の中では、`.red`は`Color.red`の省略形です。enumは明示的な値（`ok = 200`）を持て、より狭い整数の基底型（`enum Code as u8`）を使え、`@[flag]`でビットフラグとして働け、`int`との相互変換もできます。それらはすべて[enum](ch06-01-enums.md)にあります。

## sum型

sum型は既存の型の和集合に名前を付けます：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

`Circle`の分岐の中では、コンパイラは`s`が`Circle`だと知っているので`s.radius`は合法です。この絞り込みが要点です：matchはすべてのバリアントを扱い、各分岐は正しい型を見ます。`is`チェックや`as`キャストを含む全体像は[sum型](ch06-02-sum-types.md)にあります。

## パターンマッチング

`match`は値を分岐と比較し、最初に合うものを実行します。式でもあるので、値を生成できます：

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x`は値があるときだけoptionalを展開します - [パターンマッチング](ch06-03-pattern-matching.md)で扱ういくつかのパターン形の1つです。

## さらに深く：網羅性は一様ではない

sum型に対するmatchはすべてのバリアントをカバーしなければならず、さもなければコンパイラが拒否します。enumに対するmatchは同じようにはチェックされません：バリアントを省いてもコンパイルでき、合わなかった値は未定義の結果に落ちます。常にすべてのenumバリアントを列挙するか、`else`を加えてください。この非対称性は見落としやすく、覚えておく価値があります。[パターンマッチング](ch06-03-pattern-matching.md)で実演されています。

## この章の中身

| ページ | 扱う内容 |
|---|---|
| [enum](ch06-01-enums.md) | バリアント、値、`from`、フラグ、基底型 |
| [sum型](ch06-02-sum-types.md) | 型の和集合、`is`、`as`、メソッド、網羅性 |
| [パターンマッチング](ch06-03-pattern-matching.md) | `match`の形、範囲、option、`match true`によるガード |
| [struct、enum、match](ch06-04-by-example-structs-and-enums.md) | |

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `else`なしでバリアントを欠いたenumへの`match` | コンパイルは通るが、合わなかった値が未定義の結果を生む | すべてのバリアントをカバーするか`else`を加える |
| `else`なしでバリアントを欠いたsum型への`match` | `` match must be exhaustive `` | 分岐か`else`を加える |
| `Circle`分岐の外での`s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | 先に`match`か`is`で絞り込む |
| intからの`Color(2)`キャスト | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)`を使う |
| optionを値と比較する`match` | `` only checks against none `` | 先に展開：`if v := x { ... }` |

## 演習

1. 信号機を`next()`メソッド付きのenumとしてモデル化し、それに対してmatchしてください。
2. `type Expr = int | string`を定義し、`describe(e Expr) string`を書いてください。
3. バリアントを省略したenumへのmatchを書き、それから`else`を加えて違いを説明してください。

## 次へ

[第7章：モジュールとパッケージ](ch07-modules-and-packages.md)
