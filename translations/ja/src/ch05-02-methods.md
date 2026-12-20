# メソッド

メソッドはレシーバ - 呼び出される対象の値 - を持つ関数です。レシーバは名前の前に丸括弧で書きます：

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()`は特別です：型が定義していれば`println`と文字列補間がそれを呼ぶので、structは生のフィールドではなく`(10, 20)`と表示されます。

## 値レシーバはコピーに対して働く

`mut`のないレシーバは値のコピーです。メソッドはそれを読めますが、変更してもコピーが変わるだけです：

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc`は`mut`レシーバを持ちます：元を変更するので、呼び出し側で変数を`mut`で宣言する必要があります。`peek`は何も変更できません。

## ポインタレシーバ

レシーバとしての`&T`は値ではなくアドレスを渡します - 読みたいだけの大きなstructに便利です：

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## エイリアスのメソッド

型エイリアスもメソッドを持てます。プリミティブに振る舞いを加える方法です：

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

キャスト`f64(c)`が必要です：エイリアスは別の型で、Vは明示的に変換します。

## チェーン

値を返すメソッドはチェーンできます：

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## さらに深く

- メソッドは型の名前空間に住みます：`Point.str`と`Vec.str`は衝突しませんが、同じ型の同じ名前に異なるパラメータ型でオーバーロードすることはできません。
- `mut`レシーバは参照で渡されます - `mut`関数引数と同じルールです（[関数](ch03-03-functions.md)）。
- インターフェースのメソッド集合はメソッドでできているので、型は正しいメソッドを持つことでインターフェースを「実装」します（[高度な機能](ch12-advanced-features.md)を参照）。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `mut`でない値に`mut`メソッドを呼ぶ | コンパイルエラー | 変数を`mut`で宣言する |
| 値レシーバが変更すると思う | コピーが変わるだけ | `mut`レシーバを使う |
| レシーバなしの`fn str() string` | メソッドではなく普通の関数になる | `(p Point)`を加える |
| レシーバの型を忘れる | コンパイルエラー | レシーバを明示的に書く |

## 演習

1. `Rectangle` structに`area()`と`scale(factor int)`メソッドを与えてください。
2. `Money` structに`str()`を定義し、`12.50 USD`と表示されるようにしてください。
3. `Celsius`エイリアスを追加し、`fahrenheit()`と`kelvin()`両方のメソッドを書いてください。

## 次へ

[埋め込みstruct](ch05-03-embedded-structs.md)
