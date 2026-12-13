# Option型

optionは存在しないかもしれない値です：`?T`は`T`か`none`のどちらかです。Vには`null`がないので、「ここには何もない」はコンパイラが扱わせる型になります。見つからなかったマップの検索や、何も見つけられなかった探索はoptionを返します。

## 基本

`?T`を返す関数は値か`none`を返します：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

`or`ブロックは結果が`none`のときだけ走り、その最後の式がフォールバックです。optionを直接表示するとラッパーが見えます：`Option(5)`。

## optionを作る

任意の式はキャストでoptionに変えられ、いくつかの標準の操作はすでにoptionを返します - たとえばマップの検索：

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

structのフィールドもoptionalにでき、設定が「未設定」を表現する方法になります：

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## 展開

4つの形でほとんどのコードをカバーできます。1つ目はデフォルトです：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

2つ目は関数を抜けます - `main`では`or { return }`、別のoption関数では`or { return none }`：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

3つ目は`if`ガードで、成功の分岐の中だけで展開します：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

4つ目は`?`で`none`を呼び出し側へ伝播します：

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?`はそれ自身optionを返す関数の中でだけ許されます。

## さらに深く

**`or`は値の型を生成するか、抜けなければならない。** `x or { none }`はコンパイルエラーです：ブロックは`int`を提供しなければならず、`none`ではいけません。伝播したいときは`or { return none }`と書いてください。

**optionは真偽値ではない。** `x`が`?int`のとき`if x`は「non-bool type `?int` used as if condition」で失敗します。`if x != none`、`if`ガード、`or`を使ってください。

**`if x != none`は分岐の中だけで展開する。** 外では`x`は再びoptionです：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

最初の行は`6`を表示し、2行目は`Option(5)`を表示します。チェックは変数を変えなかったからです。

**`match`も展開しない。** `none`の腕は動きますが、`else`分岐はやはりoptionを受け取ります：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

`some Option(5)`と表示されます。展開された値が欲しいときは`or`か`if`ガードを優先してください。

**optionは値で比較される。** `==`と`!=`は同じ型の2つのoptionの間でも、`none`との間でも働きます：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?`と`!`は交換できない。** `?`はoptionだけを伝播します。resultの呼び出しに使うと非推奨です（"propagating a Result like an Option is deprecated, use `r(n)!`"）。optionの呼び出しへの`!`はコンパイルエラーです。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `f`が`?T`を返すのに`x := f()` | コンパイルエラー：呼び出しには`or`ブロックか`?`が必要 | `or { ... }`を加えるか伝播する |
| `x`が`?int`なのに`if x` | コンパイルエラー：非bool型 | `if x != none`か`if`ガード |
| `or { none }` | コンパイルエラー：ブロックは`T`を提供しなければならない | `or { return none }` |
| option関数への`f()!` | コンパイルエラー：`!`はResultを伝播する | `f()?`か`or` |
| result関数への`r()?` | 非推奨エラー | `r()!` |
| `if x != none`の後に`x`を`int`として使う | まだoptionである | 使用を分岐の中に保つ |
| `match`の`else`が展開すると思う | まだoptionを保持している | `or`かガードを使う |

## リファレンス

| 形 | 意味 |
|---|---|
| `?T` | `T`か`none` |
| `none` | 不在の値 |
| `?int(x)` | 明示的なoptionの値 |
| `x or { fallback }` | 展開するか、フォールバックを使う |
| `x or { return none }` | 展開するか、伝播する |
| `x or { panic('message') }` | 展開するか、中断する |
| `x?` | `none`を伝播する（呼び出し側は`?T`を返す） |
| `if x := f() { } else { }` | 成功の分岐で展開する |
| `if x != none { }` | チェックし、分岐の中で展開される |
| `m[key]` | マップの検索、すでにoption |
| `x == y`, `x == none` | optionの等価 |

## 演習

1. 最初の偶数を返す`first_even(items []int) ?int`を書いてください（なければ`none`）。
   デフォルト付きと`?`伝播付きの両方で呼んでください。
2. structにoptionalのフィールドを与えてください。`or`で読み、`none`を代入し、もう一度読んで、
   2つの出力を説明してください。
3. `!int`関数の中から`?int`関数を呼んでください。エラーを読み、エラーを返す`or`ブロックで
   直してください。

## 次へ

[Result型](ch09-02-result-type.md)
