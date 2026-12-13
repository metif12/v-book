# 変数と可変性

変数とは値につけた名前です。Vがデフォルトで与える変数は1種類：不変の変数です。名前が後で新しい値を指すべきなら、`mut`でそう宣言します。この単一のルール - 印を付けない限り不変 - が言語の求める習慣であり、コンパイラがそれを強制します。

## 基本

`:=`は変数を宣言し、最初の値を与えます。型はその値から推論されます：

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name`は`string`です。`'V'`が文字列リテラルだからです。

## デフォルトで不変

変更しようとするとコンパイルエラーになります：

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

メッセージは変数名と修正方法を示します。`mut`を付ければ代入が許されます：

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut`は型ではありません - `name`はやはり`string`です。コンパイル時にチェックされる許可であり、実行時のコストはありません。

## カウンタと複合代入

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## 宣言と代入は違う

`:=`は名前を宣言し、`=`はすでに存在する名前に新しい値を代入します。同じ名前を2回宣言するのはエラーで、Vは内側のブロックが外側の名前をシャドーすることも許しません：

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

別の名前を使うか、`=`で代入してください：

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## 複数の変数を一度に

`:=`も`=`も複数の名前に対して使えるので、交換は1行で書けます。変更される各名前にはそれぞれ`mut`が必要です：

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## 値を捨てる

`_`はブランク識別子です：必要のない値、たいていは複数の戻り値のうちの1つを受け取ります。

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## 推論と明示的な変換

リテラルにはデフォルトの型があります：`42`は`int`、`3.14`は`f64`、`'hi'`は`string`、`true`は`bool`。Vはそれらの間を暗黙に変換しません - 別の型が必要なときは明示的に変換します：

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int`はマシンワードです：64ビットビルドでは8バイト、32ビットでは4バイト。すべてのプリミティブ型については[データ型](ch03-02-data-types.md)を参照してください。

## 定数

`const`はコンパイル時に固定された値を名付けます。定数は関数の外で宣言し、決して可変ではありません：

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## さらに深く：変数が保持するもの

代入は2つの型のグループで異なる振る舞いをします：

- **値型** - `int`、`f64`、`bool`、`rune`、struct、固定長配列：
  `b := a`は値をコピーします。`b`を変えても`a`は変わりません。
- **参照的な型** - `string`、配列、マップ、チャネル：変数は共有データを指す
  小さなヘッダです。`b := a`はデータではなくヘッダをコピーするので、両方の名前が
  同じバッファを見ます。独立したコピーには`.clone()`を使ってください。

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

これは配列が関数に渡されるときやstructに保存されるときに重要です。Vがいつコピーし、いつ共有するかを含む全体像は[第4章：所有権とメモリ](ch04-ownership-and-memory.md)にあります。

使われていない変数は警告にすぎませんが、その警告は直す価値があります - たいていはタイプミスを意味するからです：

```v
fn main() {
    unused := 1
}
```

他の言語から来た人が驚くもう1つのこと：整数のオーバーフローはパニックせず静かにラップします。`i64`の最大値に1を足すと`i64`の最小値になります。

## よくある間違い

| 間違い | コンパイラの言うこと | 修正 |
|---|---|---|
| `mut`でない変数への代入 | `` `x` is immutable, declare it with `mut` to make it mutable `` | `mut x := ...`と書く |
| 同じ名前を2回宣言 | `` redefinition of `x` `` | `=`で代入するか、新しい名前を選ぶ |
| `int`と`f64`の混在 | 型が合わないというエラー | 明示的に変換：`f64(n)` |
| `:=`で再代入できると思う | `` redefinition of `x` `` | `=`を使う |

## 演習

1. `mut score := 10`を宣言し、5を足し、2倍にしてから表示してください。
2. 3つ目の変数を使わずに、1つの文で2つの数値を交換してください。
3. `println(int(2.9))`が何を表示するか予想してから、確認してください。

## 次へ

[データ型](ch03-02-data-types.md)
